"""Parse Claude Code stream-json events and hook captures; classify a worker run.

Event shapes were captured from the installed CLI (2.1.352) during Phase 00-A probes:
system/init, rate_limit_event, assistant (message.usage), user (tool results),
system/api_retry (usage_limit with CLAUDE_CODE_RETRY_WATCHDOG), result, and the Stop hook
input (model, effort.level, context_window).
"""
from __future__ import annotations

import datetime as dt
import re
from dataclasses import dataclass, field
from typing import Any

from .util import from_epoch

QUOTA_TEXT = re.compile(r"usage limit|rate[ _-]?limit|limit reached|limit will reset|out of (?:extra )?usage|"
                        r"weekly limit|5-hour limit|session limit", re.I)
AUTH_TEXT = re.compile(r"/login|log ?in again|not logged in|authenticat|oauth token|token (?:has )?expired|"
                       r"invalid api key|unauthori[sz]ed|invalid bearer|credentials", re.I)
BILLING_TEXT = re.compile(r"usage credits|credit balance|insufficient credit|purchase credits|extra usage (?:is )?(?:on|enabled)", re.I)
MODEL_TEXT = re.compile(r"model[^.\n]{0,60}(?:not found|not available|unavailable|does not exist|not supported)|"
                        r"(?:no|not have) access to (?:the )?model|not available on your plan|invalid model", re.I)
TRANSIENT_TEXT = re.compile(r"overloaded|econnreset|econnrefused|etimedout|enotfound|socket hang up|network|"
                            r"fetch failed|timed? ?out|temporarily unavailable|internal server error|bad gateway|"
                            r"service unavailable|\b5\d\d\b|connection (?:reset|refused|error)", re.I)
EPOCH_IN_TEXT = re.compile(r"\|(\d{10})\b")


@dataclass
class RunTelemetry:
    init: dict | None = None
    result: dict | None = None
    main_models: set = field(default_factory=set)
    assistant_turns: int = 0
    last_ctx_tokens: int = 0
    max_ctx_tokens: int = 0
    context_window: int | None = None
    rate_limits: list = field(default_factory=list)
    api_retries: list = field(default_factory=list)
    stop_hooks: list = field(default_factory=list)
    compactions: int = 0
    raw_errors: list = field(default_factory=list)
    events: int = 0

    # ------------------------------------------------------------------ feeding
    def feed(self, ev: dict) -> None:
        self.events += 1
        t = ev.get("type")
        if t == "system":
            st = ev.get("subtype")
            if st == "init":
                self.init = ev
            elif st == "api_retry":
                self.api_retries.append(ev)
            elif st in ("compact_boundary", "compaction"):
                self.compactions += 1
        elif t == "rate_limit_event":
            info = ev.get("rate_limit_info") or {}
            self.rate_limits.append(info)
        elif t == "assistant":
            msg = ev.get("message") or {}
            if ev.get("parent_tool_use_id") is None:
                if msg.get("model"):
                    self.main_models.add(msg["model"])
                u = msg.get("usage") or {}
                ctx = int(u.get("input_tokens") or 0) + int(u.get("cache_creation_input_tokens") or 0) + \
                    int(u.get("cache_read_input_tokens") or 0)
                if ctx:
                    self.last_ctx_tokens = ctx
                    self.max_ctx_tokens = max(self.max_ctx_tokens, ctx)
                self.assistant_turns += 1
        elif t == "result":
            self.result = ev
            for mu in (ev.get("modelUsage") or {}).values():
                if mu.get("contextWindow"):
                    self.context_window = self.context_window or int(mu["contextWindow"])
        elif t == "_raw":
            line = str(ev.get("line", ""))[:500]
            if line.strip():
                self.raw_errors.append(line)

    def feed_hook(self, rec: dict) -> None:
        inp = rec.get("input") if isinstance(rec.get("input"), dict) else rec
        if not isinstance(inp, dict):
            return
        ev = inp.get("hook_event_name") or rec.get("tag")
        if ev == "Stop":
            self.stop_hooks.append({"model": inp.get("model"), "effort": (inp.get("effort") or {}).get("level"),
                                    "context_window": (inp.get("context_window") or {}).get("context_window_size")})
            cw = (inp.get("context_window") or {}).get("context_window_size")
            if cw:
                self.context_window = int(cw)
        elif ev == "PreCompact":
            self.compactions += 1

    # ------------------------------------------------------------------ derived
    def context_pct(self, effective_window: int) -> float:
        window = min(x for x in (effective_window, self.context_window or effective_window) if x)
        return 100.0 * self.last_ctx_tokens / window if window else 0.0

    @property
    def last_rate_limit(self) -> dict | None:
        return self.rate_limits[-1] if self.rate_limits else None

    def overage_violation(self) -> str | None:
        for info in self.rate_limits:
            if info.get("isUsingOverage") is True:
                return "rate_limit_event.isUsingOverage=true"
            if info.get("overageStatus") not in (None, "rejected"):
                # Paid extra usage became available: the next limit hit would bill credits. Stop before that.
                return f"overageStatus={info.get('overageStatus')} (extra usage enabled)"
        if self.result:
            fc = (self.result.get("usage") or {}).get("fallback_credit")
            if fc not in (None, {}, 0):
                return "result.usage.fallback_credit present"
        if self.init and self.init.get("apiKeySource") not in (None, "none"):
            return f"apiKeySource={self.init.get('apiKeySource')}"
        return None

    def quota_exhaustion(self) -> dict | None:
        """Return {'reset_at': datetime|None, 'scopes': {...}, 'source': str} if a usage limit was hit."""
        resets: list[dt.datetime] = []
        scopes: dict[str, Any] = {}
        hit = False
        source = ""
        for info in self.rate_limits:
            if info.get("status") == "rejected":
                hit, source = True, "rate_limit_event"
                r = from_epoch(info.get("resetsAt"))
                if r:
                    resets.append(r)
                    scopes[str(info.get("rateLimitType") or "global")] = r
            for name, w in (info.get("unifiedWindows") or {}).items():
                if "overage" in name.lower():
                    continue  # paid-overage availability is not a plan-usage window (and must stay off)
                if isinstance(w, dict) and w.get("status") == "rejected":
                    hit, source = True, "rate_limit_event.window"
                    r = from_epoch(w.get("resetsAt"))
                    if r:
                        resets.append(r)
                        scopes[name] = r
            claimed = (info.get("usageScopes") or {}).get("claimed") or {}
            if claimed.get("at_limit"):
                hit, source = True, "usage_scope"
                r = from_epoch(claimed.get("resets_at"))
                scopes["scope:" + str(claimed.get("usage_scope"))] = r
                if r:
                    resets.append(r)
        for ev in self.api_retries:
            err = str(ev.get("error", ""))
            ul = ev.get("usage_limit") or {}
            if "rate_limit" in err and ul:
                hit, source = True, "api_retry.usage_limit"
                r = from_epoch(ul.get("resets_at"))
                if r:
                    resets.append(r)
                    if ul.get("rate_limit_type"):
                        scopes[str(ul["rate_limit_type"])] = r
        res = self.result or {}
        text = str(res.get("result", "")) + " " + " ".join(self.raw_errors[-5:])
        if res.get("is_error") and (res.get("api_error_status") == 429 or QUOTA_TEXT.search(text)):
            hit, source = True, source or "result_error"
            m = EPOCH_IN_TEXT.search(text)
            if m:
                r = from_epoch(int(m.group(1)))
                if r:
                    resets.append(r)
        if not hit:
            return None
        return {"reset_at": max(resets) if resets else None, "scopes": scopes, "source": source}

    def near_limit(self, fraction: float) -> bool:
        info = self.last_rate_limit or {}
        for name, w in (info.get("unifiedWindows") or {}).items():
            if "overage" not in name.lower() and isinstance(w, dict) and float(w.get("utilization") or 0) >= fraction:
                return True
        return False


@dataclass
class Outcome:
    kind: str  # success partial blocked failed quota auth billing model_mismatch effort_mismatch effort_unverified
    #            model_unavailable transient crash malformed stopped expired timeout context_exhausted
    detail: str = ""
    reset_at: dt.datetime | None = None
    scopes: dict = field(default_factory=dict)
    structured: dict | None = None


def classify(tel: RunTelemetry, exit_code: int | None, killed_reason: str | None, expected_model: str,
             expected_effort: str, require_verified_effort: bool, structured_validator=None) -> Outcome:
    ov = tel.overage_violation()
    if ov:
        return Outcome("billing", ov)
    q = tel.quota_exhaustion()
    if killed_reason in ("stop", "expiry"):
        return Outcome("stopped" if killed_reason == "stop" else "expired", killed_reason)
    if q:
        return Outcome("quota", q["source"], reset_at=q["reset_at"], scopes=q["scopes"])
    res = tel.result or {}
    text = str(res.get("result", "")) + " " + " ".join(tel.raw_errors[-8:])
    if res.get("is_error") or (not res and exit_code not in (0, None)):
        status = res.get("api_error_status")
        if BILLING_TEXT.search(text):
            return Outcome("billing", "billing/credit error text")
        if status in (401, 403) or AUTH_TEXT.search(text):
            return Outcome("auth", text.strip()[:300])
        if status == 404 or MODEL_TEXT.search(text):
            return Outcome("model_unavailable", text.strip()[:300])
    if tel.init is not None and tel.init.get("model") != expected_model:
        return Outcome("model_mismatch", f"init model {tel.init.get('model')} != {expected_model}")
    wrong = sorted(m for m in tel.main_models if m != expected_model)
    if wrong:
        return Outcome("model_mismatch", f"main-thread messages from {wrong} (silent fallback?)")
    for h in tel.stop_hooks:
        if h.get("model") and h["model"] != expected_model:
            return Outcome("model_mismatch", f"Stop hook model {h['model']}")
        if h.get("effort") and h["effort"] != expected_effort:
            return Outcome("effort_mismatch", f"Stop hook effort {h['effort']} != {expected_effort}")
    if killed_reason in ("wall_timeout", "idle_timeout"):
        return Outcome("timeout", killed_reason)
    if killed_reason == "context":
        return Outcome("context_exhausted", "context hard limit")
    if not res:
        if killed_reason:
            return Outcome("crash", f"killed: {killed_reason}")
        return Outcome("crash", f"no result; exit={exit_code}; {' | '.join(tel.raw_errors[-3:])[:300]}")
    if res.get("is_error"):
        if TRANSIENT_TEXT.search(text) or (isinstance(res.get("api_error_status"), int) and res["api_error_status"] >= 500):
            return Outcome("transient", text.strip()[:300])
        return Outcome("crash", f"error result: {text.strip()[:300]}")
    if require_verified_effort and not any(h.get("effort") == expected_effort for h in tel.stop_hooks):
        return Outcome("effort_unverified", "no Stop-hook effort telemetry for this session")
    so = res.get("structured_output")
    if not isinstance(so, dict):
        return Outcome("malformed", "missing structured_output")
    if structured_validator:
        errs = structured_validator(so)
        if errs:
            return Outcome("malformed", "; ".join(errs)[:400], structured=so)
    st = so.get("status") or so.get("verdict")
    mapping = {"complete": "success", "partial": "partial", "blocked": "blocked", "failed": "failed",
               "PASS": "success", "NEEDS_FIX": "success", "BLOCKED": "success"}
    return Outcome(mapping.get(st, "malformed"), str(st), structured=so)
