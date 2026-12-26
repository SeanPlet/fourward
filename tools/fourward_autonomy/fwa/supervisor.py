"""Deterministic supervisor control loop (see 11_AUTONOMOUS_DEVELOPMENT.md section B)."""
from __future__ import annotations

import datetime as dt
import json
import os
import re
import shutil
import uuid

from . import checks as chk
from . import prompts, report
from .config import FABLE_CLASSES, Paths
from .gitops import Git, GitError, validate_commit_message
from .lock import LockHeld, SupervisorLock
from .review import issue_ledger_entries, norm_fp, repair_tasks_for, validate_verdict
from .schema import validate as schema_validate
from .tasks import TaskStore
from .telemetry import RunTelemetry, classify
from .util import (append_jsonl, atomic_write_json, combined_hash, hash_tree, iso, local_str, matches_any,
                   norm_rel, parse_iso, read_json, read_json_with_backup, read_text, redact, sha256_file)
from .worker import build_invocation

TERMINAL = ("COMPLETE", "BLOCKED", "STOPPED", "EXPIRED")
LEDGER_GLOBS = ["development/autonomy/**", "docs/DEVELOPMENT_STATUS.md"]
GLOBAL_LIMIT_KEYS = ("global", "unknown", "five_hour", "seven_day")
BOOKKEEPING_EVENTS = ("wip_commit", "push_verified", "push_failed", "wait", "wip_excluded_unsafe", "usage_gate")


def default_state() -> dict:
    return {
        "schema": 1, "run_id": None, "mission_status": "DISARMED", "status_reason": "", "current_task": None,
        "worker": None,
        "usage": {"last_info": None, "observed_at": None, "exhausted": {}, "model_scopes": {}},
        "backup": {"green_verified": None, "green_verified_at": None, "wip_verified": None, "wip_verified_at": None,
                   "wip_tree": None, "unbacked_since": None, "push_failures": 0, "next_push_at": None,
                   "block": None, "last_tick": None},
        "mission_block": None, "model_block": {}, "expected_dirty": {}, "excluded_paths": [], "last_checks": [],
        "last_daily_report": None, "last_green_commit": None, "updated_at": None, "notes": [],
    }


class Supervisor:
    def __init__(self, paths: Paths, cfg: dict, clock, *, git: Git, worker_factory, probes, check_runner=None,
                 oauth_token: str | None = None, out=print, poll_s: float = 1.0, wait_step_s: float = 30.0,
                 require_arm: bool = True, schemas: dict | None = None, extra_secrets: list | None = None):
        self.p = paths
        self.cfg = cfg
        self.clock = clock
        self.git = git
        self.worker_factory = worker_factory
        self.probes = probes
        self.check_runner = check_runner
        self.oauth_token = oauth_token
        self.out = out
        self.poll_s = poll_s
        self.wait_step_s = wait_step_s
        self.require_arm = require_arm
        self.secrets = [s for s in ([oauth_token] + list(extra_secrets or [])) if s]
        self.tasks = TaskStore(paths.tasks)
        st, src = read_json_with_backup(paths.state, default=None)
        self.st = st or default_state()
        for k, v in default_state().items():
            self.st.setdefault(k, v)
        if src == "backup":
            self.note("state.json was unreadable; recovered from last-good backup")
        self.arm = read_json(paths.arm, default=None) or {}
        sch = schemas or {}
        self.worker_schema = sch.get("worker") or read_json(paths.a("schemas", "worker_result.schema.json"))
        self.verdict_schema = sch.get("verdict") or read_json(paths.a("schemas", "review_verdict.schema.json"))
        self.lock = SupervisorLock(paths.lock, clock)
        self._last_backup_tick = None
        self.launches: list[dict] = []  # invocation audit (tests)
        self.session_routes: dict[str, tuple[str, str]] = {}  # task id -> (model, effort) of its latest launch
        self.ledger_globs = list(LEDGER_GLOBS)
        self._activity = 0          # meaningful events (not backup bookkeeping) since start
        self._activity_at_wip = -1  # activity count at the last periodic recovery checkpoint

    # ================================================================== logging / persistence
    def log(self, msg: str) -> None:
        line = f"{iso(self.clock.now())} {msg}"
        self.out(line)
        try:
            os.makedirs(self.p.runtime, exist_ok=True)
            with open(self.p.supervisor_log, "a", encoding="utf-8", newline="\n") as f:
                f.write(redact(line, self.secrets) + "\n")
            if os.path.getsize(self.p.supervisor_log) > self.cfg["limits"].get("max_run_log_mb", 20) * 1024 * 1024:
                os.replace(self.p.supervisor_log, self.p.supervisor_log + ".1")
        except OSError:
            pass

    def event(self, event_name: str, /, **fields) -> None:
        if event_name not in BOOKKEEPING_EVENTS:
            self._activity += 1
        rec = {"at": iso(self.clock.now()), "event": event_name, **fields}
        rec = json.loads(redact(json.dumps(rec, default=str), self.secrets))
        append_jsonl(self.p.run_log, rec, max_bytes=int(self.cfg["limits"].get("max_run_log_mb", 20) * 1024 * 1024))

    def note(self, msg: str) -> None:
        self.st.setdefault("notes", []).append({"at": iso(self.clock.now()), "note": msg})
        self.st["notes"] = self.st["notes"][-50:]

    def save(self) -> None:
        self.st["updated_at"] = iso(self.clock.now())
        atomic_write_json(self.p.state, self.st, keep_backup=True)
        self.tasks.save()

    # ================================================================== arming / integrity
    def expiry(self) -> dt.datetime:
        return parse_iso(self.arm.get("expiry") or self.cfg["expiry"])

    def stop_requested(self) -> bool:
        return os.path.exists(self.p.stop_file)

    def integrity_hashes(self) -> dict:
        repo = self.p.repo
        code = {}
        for rel in ("tools/fourward_autonomy", "tools/dev", "development/autonomy/schemas"):
            if os.path.isdir(os.path.join(repo, rel)):
                code.update(hash_tree(repo, rel))
        for f in ("CLAUDE.md",):
            if os.path.exists(os.path.join(repo, f)):
                code[f] = sha256_file(os.path.join(repo, f))
        pack = hash_tree(repo, "Fourward_Development_Pack_V5_3")
        return {"config_sha": sha256_file(self.p.config), "code_sha": combined_hash(code), "pack_sha": combined_hash(pack),
                "pack_files": len(pack)}

    def integrity_problem(self) -> str | None:
        if not self.require_arm:
            return None
        cur = self.integrity_hashes()
        for k, label in (("config_sha", "supervisor configuration"), ("code_sha", "supervisor code/tools/CLAUDE.md"),
                         ("pack_sha", "approved design pack / references")):
            if self.arm.get(k) and self.arm[k] != cur[k]:
                return f"{label} changed after arming (expected {self.arm[k][:12]}, now {cur[k][:12]}); owner re-arm required"
        return None

    def arm_problem(self) -> str | None:
        if not self.require_arm:
            return None
        if self.arm.get("status") != "armed":
            return f"mission is not armed (arm status: {self.arm.get('status') or 'none'})"
        if self.clock.now() >= self.expiry():
            return "mission expiry has passed"
        if self.stop_requested():
            return "explicit stop is in effect; use the resume command"
        return None

    # ================================================================== main loop
    def run(self) -> str:
        try:
            how = self.lock.acquire()
        except LockHeld as e:
            self.out(f"another supervisor is running: {e}")
            return "LOCKED"
        if how == "recovered_stale":
            self.note(f"recovered stale lock {self.lock.recovered_stale}")
        from . import proc
        proc.keep_awake(True)
        try:
            prob = self.arm_problem()
            if prob:
                self.log(f"refusing to run: {prob}")
                return "REFUSED"
            prob = self.integrity_problem()
            if prob:
                return self.finish("BLOCKED", "critical: " + prob)
            self.st["run_id"] = self.st.get("run_id") or uuid.uuid4().hex[:12]
            self.st["mission_status"] = "RUNNING"
            self.save()
            self.event("supervisor_start", run_id=self.st["run_id"], expiry=self.arm.get("expiry"))
            self.reconcile()
            spins = 0
            while True:
                t0, n0 = self.clock.now(), len(self.launches)
                r = self.iteration()
                if r is not None:
                    return r
                progressed = len(self.launches) != n0 or (self.clock.now() - t0).total_seconds() >= 1.0
                spins = 0 if progressed else spins + 1
                if spins >= 500:  # defensive: never busy-loop unattended
                    return self.finish("BLOCKED", "internal error: supervisor loop made no progress (see RUN_LOG)")
        finally:
            proc.keep_awake(False)
            self.lock.release()

    def iteration(self) -> str | None:
        now = self.clock.now()
        if self.stop_requested():
            return self.finish("STOPPED", "explicit stop requested")
        if self.require_arm and now >= self.expiry():
            return self.finish("EXPIRED", "mission expiry reached")
        prob = self.integrity_problem()
        if prob:
            return self.finish("BLOCKED", "critical: " + prob)
        if self.st.get("mission_block"):
            return self.finish("BLOCKED", "mission blocker: " + json.dumps(self.st["mission_block"]))
        self.daily_report_tick()
        self.backup_tick()
        if self.backup_lag_exceeded():
            self.st["mission_status"] = "WAITING_BACKUP"
            self.st["status_reason"] = "remote backup lag exceeds limit; new mutating work paused"
            self.save()
            self.wait_until(now + dt.timedelta(seconds=300), "backup lag")
            return None
        gb = self.probes.free_disk_gb(self.p.repo)
        if gb < self.cfg["limits"]["min_free_disk_gb"]:
            return self.finish("BLOCKED", f"disk space low: {gb:.1f} GB free")
        self.enforce_runtime_caps()
        user = self.unexpected_changes()
        if user:
            self.handle_unexpected_changes(user)
        eligible = [t for t in self.tasks.eligible(now, self.cfg["phases"]) if not self.class_blocked(t)]
        if not eligible:
            # Only future waits of tasks that could actually run count (a class-blocked task never will).
            waits = [parse_iso(t.get("wait_until")) for t in self.tasks.tasks
                     if t["status"] in ("WAITING_USAGE", "RETRY_WAIT") and not self.class_blocked(t)]
            waits = [x for x in waits if x is not None and x > now]
            w = min(waits) if waits else None
            if w is not None:
                waiting = [t for t in self.tasks.tasks if t["status"] in ("WAITING_USAGE", "RETRY_WAIT")
                           and parse_iso(t.get("wait_until")) == w]
                usage = any(t["status"] == "WAITING_USAGE" for t in waiting)
                self.st["mission_status"] = "WAITING_USAGE" if usage else "RETRY_WAIT"
                self.st["status_reason"] = (f"{'usage limit' if usage else 'retry backoff'}: "
                                            f"{', '.join(t['id'] for t in waiting[:3])} resumes {local_str(w)}")
                self.checkpoint_wip("before waiting")
                self.wait_until(w, "usage reset" if usage else "task retry backoff")
                return None
            blocked = [t["id"] for t in self.tasks.tasks if t["status"] == "BLOCKED"]
            if not self.tasks.unfinished() and not blocked:
                return self.finish("COMPLETE", "all authorized tasks passed")
            return self.finish("BLOCKED", "no eligible task: remaining work is blocked or depends on blocked work "
                                          f"(blocked: {', '.join(blocked[:8]) or 'none'}; see BLOCKERS.md)")
        task = eligible[0]
        gate = self.usage_gate(task)
        if gate is not None and gate > now:
            # Park this task until its limit resets; tasks on other (non-exhausted) usage scopes may still run.
            why = "weekly reserve cap" if gate == self.weekly_cap_until() else "usage limit"
            self.tasks.set_status(task, "WAITING_USAGE", now, f"{why}; retry at {iso(gate)}")
            task["wait_until"] = iso(gate)
            self.event("usage_gate", task=task["id"], until=iso(gate), reason=why)
            self.save()
            return None
        problem = self.prelaunch(task)
        if problem:
            kind, detail = problem
            if kind in ("auth", "billing", "cli", "godot"):
                self.st["mission_block"] = {"kind": kind, "detail": detail, "at": iso(now)}
                self.save()
                return self.finish("BLOCKED", f"{kind}: {detail}")
            self.schedule_retry(task, "transient", detail)
            return None
        self.execute(task)
        return None

    # ================================================================== waiting
    def wait_until(self, deadline: dt.datetime, reason: str) -> None:
        expiry = self.expiry() if self.require_arm else deadline
        deadline = min(deadline, expiry)
        self.log(f"waiting until {iso(deadline)} ({local_str(deadline)}): {reason}")
        self.event("wait", until=iso(deadline), reason=reason)
        self.save()
        report.write_status(self)
        while True:
            now = self.clock.now()
            if now >= deadline or self.stop_requested():
                return
            self.backup_tick()
            self.daily_report_tick()
            remaining = (deadline - now).total_seconds()
            self.clock.sleep(min(remaining, self.wait_step_s))

    # ================================================================== usage
    def record_usage(self, tel: RunTelemetry, model: str) -> None:
        info = tel.last_rate_limit
        if not info:
            return
        u = self.st["usage"]
        u["last_info"] = info
        u["observed_at"] = iso(self.clock.now())
        scopes = info.get("usageScopes") or {}
        claimed = scopes.get("claimed") or {}
        if claimed.get("usage_scope"):
            u["model_scopes"][model] = "scope:" + str(claimed["usage_scope"])
        # Per-scope readings (D-028): a session on another model still reports the Fable scope under "others", so
        # the fallback decision stays current without spending a Fable request.
        seen = u.setdefault("scope_usage", {})
        entries = [(claimed.get("usage_scope"), claimed)] if claimed.get("usage_scope") else []
        entries += [(k, v) for k, v in (scopes.get("others") or {}).items() if isinstance(v, dict)]
        for sid, rec in entries:
            try:
                reset = dt.datetime.fromtimestamp(float(rec["resets_at"]), dt.timezone.utc)
                util = float(rec.get("utilization") or 0)
            except (KeyError, TypeError, ValueError, OverflowError, OSError):
                continue
            seen["scope:" + str(sid)] = {"utilization": util, "resets_at": iso(reset),
                                         "at_limit": bool(rec.get("at_limit")), "observed_at": u["observed_at"]}

    def scope_capped(self, model: str) -> bool:
        """True while the model's own usage scope (e.g. the Fable weekly allowance) is exhausted, or was last observed
        at or above usage.weekly_launch_cap_fraction (the owner reserve of D-021) and has not reset yet (D-028)."""
        u = self.st["usage"]
        scope = (u.get("model_scopes") or {}).get(model)
        if not scope:
            return False
        now = self.clock.now()
        until = parse_iso((u.get("exhausted") or {}).get(scope))
        if until and until > now:
            return True
        obs = (u.get("scope_usage") or {}).get(scope) or {}
        reset = parse_iso(obs.get("resets_at"))
        if not reset or reset <= now:
            return False
        cap = float(self.cfg["usage"].get("weekly_launch_cap_fraction", 1.0))
        return bool(obs.get("at_limit")) or float(obs.get("utilization") or 0) >= cap

    def usage_gate(self, task: dict) -> dt.datetime | None:
        now = self.clock.now()
        u = self.st["usage"]
        ex = u.get("exhausted", {})
        for k in [k for k, v in ex.items() if parse_iso(v) and parse_iso(v) <= now]:
            ex.pop(k, None)
        model = self.route_for(task)[0]
        keys = set(k for k in ex if k in GLOBAL_LIMIT_KEYS or not k.startswith("scope:"))
        if u["model_scopes"].get(model) in ex:
            keys.add(u["model_scopes"][model])
        resets = [parse_iso(ex[k]) for k in keys]
        resets = [r for r in resets if r]
        cap = self.weekly_cap_until()
        if cap:
            resets.append(cap)
        return max(resets) if resets else None

    def weekly_cap_until(self) -> dt.datetime | None:
        """Owner-set reserve: launch no new session while the global seven-day window is at or above
        usage.weekly_launch_cap_fraction (D-021). The window is not exhausted, so a running session may finish.
        Returns the window reset (+ safety margin) while the cap holds, else None."""
        cap = float(self.cfg["usage"].get("weekly_launch_cap_fraction", 1.0))
        if cap >= 1.0:
            return None
        now = self.clock.now()
        w = ((self.st["usage"].get("last_info") or {}).get("unifiedWindows") or {}).get("seven_day")
        if not isinstance(w, dict):
            return None
        try:
            util = float(w.get("utilization") or 0)
            reset = dt.datetime.fromtimestamp(float(w["resetsAt"]), dt.timezone.utc)
        except (KeyError, TypeError, ValueError, OverflowError, OSError):
            return None
        if util < cap or reset <= now:
            return None
        return reset + dt.timedelta(seconds=float(self.cfg["usage"]["safety_margin_s"]))

    # ================================================================== pre-launch
    def class_blocked(self, task: dict) -> bool:
        """A class is blocked if any blocked class uses the same model (e.g. Fable unavailable blocks F0/F1/F2)."""
        blocked = self.st.get("model_block") or {}
        model = self.cfg["models"][task["class"]]["model"]
        return any(self.cfg["models"][c]["model"] == model for c in blocked if c in self.cfg["models"])

    def prelaunch(self, task: dict) -> tuple[str, str] | None:
        try:
            self.claude_path, self.claude_version = self.probes.claude()
        except Exception as e:  # noqa: BLE001
            return ("cli", str(e))
        ok, detail = self.probes.auth(self.oauth_token)
        if not ok:
            return ("auth", detail)
        gv = self.probes.godot_version()
        exp = self.cfg["tools"].get("godot_expected_version")
        if exp and gv != exp:
            return ("godot", f"Godot version changed: {gv!r} != expected {exp!r}")
        info = self.st["usage"].get("last_info") or {}
        if info.get("isUsingOverage") is True:
            return ("billing", "last observed rate-limit info reports overage usage")
        if info and info.get("overageStatus") not in (None, "rejected"):
            return ("billing", f"overage is not rejected (overageStatus={info.get('overageStatus')}); paid extra "
                               "usage may be enabled")
        return None

    # ================================================================== execution
    def route_for(self, task: dict) -> tuple[str, str]:
        """Model and effort for the NEXT session of this task. A class runs on its pinned model; only while that
        model's own usage scope is capped (scope_capped) and the class declares an owner-approved fallback that is
        itself not capped does it run on the fallback (D-028). It returns to the pinned model after the reset."""
        m = self.cfg["models"][task["class"]]
        fb = m.get("fallback")
        if fb and self.scope_capped(m["model"]) and not self.scope_capped(fb["model"]):
            return fb["model"], fb["effort"]
        return m["model"], m["effort"]

    def model_for(self, task: dict) -> tuple[str, str]:
        """Model and effort of the session launched (or last launched) for this task by this process."""
        return self.session_routes.get(task["id"]) or self.route_for(task)

    def family(self, task: dict) -> str:
        return "F" if task["class"] in FABLE_CLASSES else task["class"]

    def protected_globs(self) -> list[str]:
        return list(self.cfg["protected_paths"])

    def task_scope(self, task: dict) -> list[str]:
        base = [] if task["kind"] in ("review", "gate", "diagnose") else list(task.get("scope") or [])
        return base + [f"development/autonomy/handovers/{task['id']}.md", f"development/autonomy/evidence/{task['id']}/**"]

    def permission_rules(self, task: dict) -> tuple[list[str], list[str]]:
        perms = self.cfg["permissions"]
        allow = list(perms["bash_allow"])
        for g in self.task_scope(task):
            allow.append(f"Edit(./{norm_rel(g)})")
        deny = list(perms["deny"])
        for g in self.protected_globs():
            deny.append(f"Edit(./{norm_rel(g)})")
        return allow, deny

    def handover_path(self, task: dict) -> str:
        return f"development/autonomy/handovers/{task['id']}.md"

    def evidence_dir(self, task: dict) -> str:
        return f"development/autonomy/evidence/{task['id']}"

    def execute(self, task: dict) -> None:
        now = self.clock.now()
        model, effort = self.route_for(task)
        self.session_routes[task["id"]] = (model, effort)
        fallback = model != self.cfg["models"][task["class"]]["model"]
        task["sessions"] += 1
        session_id = str(uuid.uuid4())
        run_id = f"{now.strftime('%Y%m%dT%H%M%SZ')}-{task['id']}-s{task['sessions']}"
        run_dir = os.path.join(self.p.workers, run_id)
        os.makedirs(run_dir, exist_ok=True)
        root = self.tasks.require(task["root"])
        root.setdefault("lineage_started_at", iso(now))
        if task["kind"] == "plan" and not self.tasks.phase(task["phase"]).get("started_at"):
            self.tasks.phase(task["phase"])["started_at"] = iso(now)
        ctx = self.prompt_context(task, model, effort)
        if task["kind"] in ("review", "gate"):
            sha, tree = self.snapshot_for_review(task)
            task["under_review_sha"] = sha
            task["under_review_tree"] = tree
            ctx["reviewed_sha"] = sha
            ctx["reviewed_task_id"] = task["review_of"] if task["kind"] == "review" else task["id"]
        prompt = prompts.task_prompt(task, ctx)
        with open(os.path.join(run_dir, "prompt.md"), "w", encoding="utf-8", newline="\n") as f:
            f.write(prompt)
        dirty_before = self.git.dirty()
        baseline = chk.file_states(self.p.repo, dirty_before.keys())
        prot_before = self.protected_snapshot()
        self.save_pre_content(run_dir, baseline)
        with open(os.path.join(run_dir, "baseline.json"), "w", encoding="utf-8") as f:
            json.dump({"dirty": baseline, "protected": prot_before}, f)
        allow, deny = self.permission_rules(task)
        schema = self.verdict_schema if task["kind"] in ("review", "gate") else self.worker_schema
        tools = self.cfg["permissions"]["tools_reviewer" if task["kind"] in ("review", "gate") else "tools_builder"]
        inv = build_invocation(cfg=self.cfg, repo=self.p.repo, run_dir=run_dir, claude_path=self.claude_path,
                               model=model, effort=effort, session_id=session_id, task_id=task["id"], tools=tools,
                               allow=allow, deny=deny, schema=schema, role_text=prompts.role_for(task),
                               budget_usd=float(self.cfg["budget_guard_usd"][self.family(task)]),
                               oauth_token=self.oauth_token)
        self.launches.append({"task": task["id"], "argv": list(inv.argv), "env_keys": sorted(inv.env),
                              "effort_env": inv.env.get("CLAUDE_CODE_EFFORT_LEVEL"), "session_id": session_id})
        self.tasks.set_status(task, "RUNNING", now, f"session {task['sessions']} {model}/{effort}")
        self.st["current_task"] = task["id"]
        self.st["mission_status"] = "RUNNING"
        self.st["status_reason"] = f"{task['id']} session {task['sessions']}"
        self.st["worker"] = {"task": task["id"], "run_id": run_id, "run_dir": run_dir, "session_id": session_id,
                             "requested_model": model, "requested_effort": effort, "started_at": iso(now),
                             "pid": None, "create_time": None, "claude_version": getattr(self, "claude_version", None)}
        self.save()
        self.event("launch", task=task["id"], run=run_id, model=model, effort=effort, session_id=session_id,
                   kind=task["kind"], cls=task["class"], claude_version=getattr(self, "claude_version", None),
                   fallback=fallback)
        self.log(f"launch {task['id']} ({task['kind']}, {model}/{effort}) session {task['sessions']}"
                 + (f" [fallback for class {task['class']}: its own model's usage scope is capped]" if fallback else ""))
        w = self.worker_factory(inv, task, run_dir, model, effort)
        w.start(prompt)
        self.st["worker"]["pid"] = getattr(w, "pid", None)
        self.st["worker"]["create_time"] = getattr(w, "create_time", None)
        self.save()
        tel, code, killed = self.monitor(w, task, run_dir)
        require_effort = task["class"] in FABLE_CLASSES or task["kind"] in ("review", "gate")
        validator = (lambda so: self.validate_structured(task, so))
        outcome = classify(tel, code, killed, model, effort, require_effort, validator)
        verified = {"init_model": (tel.init or {}).get("model"),
                    "hook_efforts": sorted({h.get("effort") for h in tel.stop_hooks if h.get("effort")}),
                    "hook_models": sorted({h.get("model") for h in tel.stop_hooks if h.get("model")}),
                    "main_models": sorted(tel.main_models), "max_ctx_tokens": tel.max_ctx_tokens,
                    "context_window": tel.context_window, "compactions": tel.compactions,
                    "permission_mode": (tel.init or {}).get("permissionMode"),
                    "permission_denials": len((tel.result or {}).get("permission_denials") or []),
                    "cost_estimate_usd": (tel.result or {}).get("total_cost_usd"),
                    "rate_limit": tel.last_rate_limit}
        self.record_usage(tel, model)
        self.st["worker"] = None
        self.st["current_task"] = None
        after = chk.file_states(self.p.repo, set(self.git.dirty().keys()) | set(baseline.keys()))
        attributed = chk.attribute_changes(baseline, after)
        self.event("session_end", task=task["id"], run=run_id, outcome=outcome.kind, detail=outcome.detail[:400],
                   exit=code, killed=killed, verified=verified, changed=attributed[:200])
        self.log(f"{task['id']} session {task['sessions']} -> {outcome.kind} {outcome.detail[:160]}")
        self.handle_outcome(task, outcome, tel, attributed, prot_before, run_dir)
        self.expected_dirty_refresh()
        self.save()
        report.write_status(self)
        report.write_handover(self)

    # ------------------------------------------------------------------ monitoring
    def monitor(self, w, task: dict, run_dir: str):
        c = self.cfg
        tel = RunTelemetry()
        t0 = self.clock.monotonic()
        last_ev = t0
        last_ckpt = t0
        injected: set[str] = set()
        stop_sent_at = None
        ctx_stop_at = None
        result_at = None
        killed = None
        code = None
        wall = float(c["worker"]["max_wall_s"][self.family(task)])
        window = int(c["context"]["window_tokens"])
        interval = float(c["git"]["backup_interval_s"])
        handover = self.handover_path(task)
        while True:
            evs = w.read_events(self.poll_s)
            for ev in evs:
                if ev.get("type") == "_eof":
                    continue
                tel.feed(ev)
                last_ev = self.clock.monotonic()
            for h in w.read_hooks():
                tel.feed_hook(h)
            mono = self.clock.monotonic()
            if tel.overage_violation():
                killed = "billing"
                w.terminate()
                break
            if tel.quota_exhaustion() and tel.result is None:
                killed = "quota"
                w.terminate()
                break
            if tel.main_models - {self.model_for(task)[0]}:
                killed = "model"  # silent fallback: stop before more work is done by the wrong model
                w.terminate()
                break
            if tel.init is not None and "init_checked" not in injected:
                injected.add("init_checked")
                bad = self.init_problem(tel.init, task)
                if bad:
                    self.event("init_rejected", task=task["id"], detail=bad)
                    killed = "init:" + bad
                    w.terminate()
                    break
            if tel.result is not None and result_at is None:
                result_at = mono
                w.close_input()
            code = w.poll()
            if code is not None:
                for _ in range(5):
                    for ev in w.read_events(0.05):
                        if ev.get("type") != "_eof":
                            tel.feed(ev)
                    for h in w.read_hooks():
                        tel.feed_hook(h)
                break
            if result_at is not None and mono - result_at > 120:
                w.terminate()
                code = w.poll()
                break
            reason = None
            if self.stop_requested():
                reason = "stop"
            elif self.require_arm and self.clock.now() >= self.expiry():
                reason = "expiry"
            if reason and result_at is None:
                if stop_sent_at is None:
                    w.send(prompts.SUP_STOP.format(reason="the owner requested a stop" if reason == "stop"
                                                   else "the mission expiry time has been reached"))
                    stop_sent_at = mono
                    self.event("stop_signal", task=task["id"], reason=reason)
                elif mono - stop_sent_at > float(c["worker"]["graceful_stop_s"]):
                    killed = reason
                    w.terminate()
                    break
            pct = tel.context_pct(window)
            cx = c["context"]
            if pct >= cx["kill_pct"] or (ctx_stop_at is not None and mono - ctx_stop_at > float(c["worker"]["graceful_stop_s"])):
                if result_at is None:
                    killed = "context"
                    w.terminate()
                    break
            elif pct >= cx["stop_pct"] and "ctx_stop" not in injected:
                injected.add("ctx_stop")
                ctx_stop_at = mono
                w.send(prompts.SUP_STOP_CTX.format(pct=pct))
                self.event("context_signal", task=task["id"], level="stop", pct=round(pct, 1))
            elif pct >= cx["rotate_pct"] and "ctx_rotate" not in injected:
                injected.add("ctx_rotate")
                w.send(prompts.SUP_ROTATE.format(pct=pct))
                self.event("context_signal", task=task["id"], level="rotate", pct=round(pct, 1))
            elif pct >= cx["handover_pct"] and "ctx_handover" not in injected:
                injected.add("ctx_handover")
                w.send(prompts.SUP_HANDOVER.format(pct=pct, handover=handover))
                self.event("context_signal", task=task["id"], level="handover", pct=round(pct, 1))
            if mono - last_ckpt >= interval and result_at is None:
                last_ckpt = mono
                w.send(prompts.SUP_CHECKPOINT)
                self.checkpoint_wip(f"periodic checkpoint during {task['id']}", quiescent_only=True)
            if mono - t0 > wall * 0.9 and "wall" not in injected and result_at is None:
                injected.add("wall")
                w.send(prompts.SUP_STOP.format(reason="the session wall-clock budget is nearly used"))
            if mono - t0 > wall:
                killed = "wall_timeout"
                w.terminate()
                break
            if mono - last_ev > float(c["worker"]["idle_timeout_s"]):
                killed = "idle_timeout"
                w.terminate()
                break
        try:
            w.cleanup()
        except Exception:  # noqa: BLE001
            pass
        return tel, code, killed

    def init_problem(self, init: dict, task: dict) -> str | None:
        model, _effort = self.model_for(task)
        if init.get("model") != model:
            return f"init model {init.get('model')} != {model}"
        if init.get("permissionMode") not in ("dontAsk", "default"):
            return f"unexpected permission mode {init.get('permissionMode')}"
        if init.get("mcp_servers"):
            return "MCP servers present despite --strict-mcp-config"
        if init.get("apiKeySource") not in (None, "none"):
            return f"API key auth in use ({init.get('apiKeySource')}); subscription auth required"
        allowed = set(self.cfg["permissions"]["tools_reviewer" if task["kind"] in ("review", "gate") else "tools_builder"].split(","))
        allowed |= {"StructuredOutput"}
        extra = [t for t in (init.get("tools") or []) if t not in allowed and t != "Agent" and t != "Task"]
        if extra:
            return f"unexpected tools available: {extra[:8]}"
        return None

    def validate_structured(self, task: dict, so: dict) -> list[str]:
        if task["kind"] in ("review", "gate"):
            return schema_validate(so, self.verdict_schema)
        errs = schema_validate(so, self.worker_schema)
        if not errs and so.get("task_id") != task["id"]:
            errs.append(f"task_id {so.get('task_id')!r} != {task['id']!r}")
        return errs

    # ================================================================== outcomes
    def handle_outcome(self, task: dict, outcome, tel, attributed: list[str], prot_before: dict, run_dir: str) -> None:
        now = self.clock.now()
        k = outcome.kind
        violated = self.guard_protected(task, prot_before, attributed, run_dir)
        scope_all = self.task_scope(task) + self.lineage_scope(task["root"]) + list(self.cfg.get("engine_generated_globs", []))
        prot = self.protected_globs()
        inscope = [p for p in attributed if matches_any(p, scope_all) and not matches_any(p, prot)]
        excluded = set(self.st.get("excluded_paths") or [])
        outscope = [p for p in attributed if not matches_any(p, scope_all) and not matches_any(p, prot)
                    and not p.startswith("development/autonomy/") and p not in excluded]
        unverified_model = k in ("model_mismatch", "effort_mismatch", "effort_unverified")
        if unverified_model and inscope:
            # Work produced by an unverified model/effort is never accepted: revert this session's edits exactly
            # to their pre-session content (copies kept in runtime/quarantine), so the right model redoes them.
            self.restore_paths(inscope, run_dir, f"unverified {k}")
        else:
            task["changed_files"] = sorted(set(task.get("changed_files") or []) | set(inscope))
        if outscope:
            self.quarantine(outscope, run_dir)
        if k == "crash" and outcome.detail.startswith("killed: init:") and "model" not in outcome.detail:
            self.st["mission_block"] = {"kind": "cli", "detail": outcome.detail, "at": iso(now)}
            self.tasks.set_status(task, "CHECKPOINTED", now, "worker configuration rejected at init")
            return
        if k not in ("billing", "auth", "quota", "stopped", "expired") and (violated or outscope):
            self.checkpoint_wip(f"policy violation in {task['id']}")
            if violated:
                self.record_failure(task, "protected-path-modified", f"protected files were modified and restored: {violated[:10]}")
            else:
                self.record_failure(task, "scope-violation", f"changes outside the permitted scope were quarantined: {outscope[:10]}")
            return
        if k == "billing":
            self.st["mission_block"] = {"kind": "billing", "detail": outcome.detail, "at": iso(now)}
            self.tasks.set_status(task, "CHECKPOINTED", now, "billing guard stop")
            self.checkpoint_wip(f"billing guard stop during {task['id']}")
            return
        if k == "auth":
            self.st["mission_block"] = {"kind": "auth", "detail": outcome.detail, "at": iso(now)}
            self.tasks.set_status(task, "CHECKPOINTED", now, "auth failure")
            self.checkpoint_wip(f"auth failure during {task['id']}")
            return
        if k in ("model_unavailable", "model_mismatch", "effort_mismatch", "effort_unverified") or \
                (k == "crash" and outcome.detail.startswith("killed: init:")):
            cls = task["class"]
            model = self.model_for(task)[0]
            mb = self.st.setdefault("model_fail_counts", {})
            mb[model] = mb.get(model, 0) + 1  # per model: Fable failures in F0/F1/F2 add up
            self.checkpoint_wip(f"unaccepted {k} session of {task['id']}")
            if mb[model] >= 2:
                self.st["model_block"][cls] = {"kind": k, "detail": outcome.detail, "at": iso(now)}
                self.record_blocker(task, f"model/effort verification failed for class {cls}: {outcome.detail}",
                                    task_status=None)
                self.tasks.set_status(task, "CHECKPOINTED", now, f"class {cls} blocked: {k}")
            else:
                self.schedule_retry(task, k, outcome.detail,
                                    delay=float(self.cfg["worker"].get("model_retry_delay_s", 1800)))
            return
        self.st.setdefault("model_fail_counts", {})[self.model_for(task)[0]] = 0
        if k == "quota":
            self.handle_quota(task, outcome)
            return
        if k in ("stopped", "expired"):
            self.tasks.set_status(task, "STOPPED", now, k)
            self.checkpoint_wip(f"{k} during {task['id']}")
            return
        if k in ("transient", "crash"):
            self.checkpoint_wip(f"interrupted session of {task['id']}")
            self.schedule_retry(task, k, outcome.detail)
            return
        if k in ("timeout", "context_exhausted"):
            self.checkpoint_wip(f"{k} in {task['id']}")
            self.partial(task, f"{k}: {outcome.detail}")
            return
        if k == "malformed":
            self.checkpoint_wip(f"malformed output from {task['id']}")
            self.record_failure(task, "malformed-output", outcome.detail)
            return
        so = outcome.structured or {}
        task["last_result"] = {k2: so.get(k2) for k2 in ("status", "summary", "tests", "self_check", "next_action",
                                                         "commit_message", "evidence", "blocker", "verdict", "reason")}
        if k == "partial":
            self.checkpoint_wip(f"partial progress on {task['id']}")
            self.partial(task, so.get("next_action", ""))
            return
        if k == "blocked" and (so.get("blocker") or {}).get("kind") in (self.cfg.get("defer_blocker_kinds") or []) \
                and task["kind"] in ("build", "repair"):
            self.defer(task, so, run_dir)
            return
        if k == "blocked":
            self.checkpoint_wip(f"blocked state of {task['id']}")
            self.record_blocker(task, json.dumps(so.get("blocker") or {"detail": so.get("summary")}))
            return
        if k == "failed":
            self.checkpoint_wip(f"failed attempt on {task['id']}")
            self.record_failure(task, "worker-failed:" + norm_fp(so.get("summary", ""))[:40], so.get("summary", ""))
            return
        if task["kind"] in ("review", "gate"):
            self.handle_verdict(task, so)
        else:
            self.complete_builder(task, so, run_dir)

    def handle_quota(self, task: dict, outcome) -> None:
        now = self.clock.now()
        u = self.st["usage"]
        margin = dt.timedelta(seconds=float(self.cfg["usage"]["safety_margin_s"]))
        if outcome.reset_at:
            task["unknown_waits"] = 0
            entries = dict(outcome.scopes) if outcome.scopes else {"global": outcome.reset_at}
            claimed = [k for k in entries if k.startswith("scope:")]
            if len(claimed) == 1:
                # The session's own model scope is at its limit: a model-specific limit type reported with it (e.g.
                # the Fable weekly allowance) is that same scope, not a shared cap (D-028). Shared windows stay global.
                for k in [k for k in entries if not k.startswith("scope:") and k not in GLOBAL_LIMIT_KEYS]:
                    r = entries.pop(k)
                    if r and (entries[claimed[0]] is None or r > entries[claimed[0]]):
                        entries[claimed[0]] = r
            for key, r in entries.items():
                val = (r or outcome.reset_at) + margin
                prev = parse_iso(u["exhausted"].get(key))
                if prev is None or val > prev:
                    u["exhausted"][key] = iso(val)
            until = max([parse_iso(u["exhausted"][k]) for k in entries] + [outcome.reset_at + margin])
            if self.cfg["models"][task["class"]].get("fallback"):
                # With an owner-approved fallback the task need not sit out its own model's scope reset.
                gate = self.usage_gate(task)
                until = gate if gate is not None and gate > now else now
        else:
            n = task.get("unknown_waits", 0)
            seq = self.cfg["usage"]["unknown_reset_backoff_s"]
            if n >= int(self.cfg["usage"]["max_unknown_reset_waits"]):
                self.record_blocker(task, "usage limit with unknown reset persisted beyond the bounded probe schedule")
                return
            until = now + dt.timedelta(seconds=float(seq[min(n, len(seq) - 1)]))
            task["unknown_waits"] = n + 1
            u["exhausted"]["unknown"] = iso(until)
        self.tasks.set_status(task, "WAITING_USAGE", now, f"usage limit ({outcome.detail}); retry {iso(until)}")
        task["wait_until"] = iso(until)
        self.st["mission_status"] = "WAITING_USAGE"
        self.st["status_reason"] = f"usage limit; {task['id']} resumes {local_str(until)}"
        self.event("usage_wait", task=task["id"], until=iso(until), source=outcome.detail,
                   reset_known=outcome.reset_at is not None)
        self.checkpoint_wip(f"usage wait during {task['id']}")

    def schedule_retry(self, task: dict, kind: str, detail: str, delay: float | None = None) -> None:
        now = self.clock.now()
        seq = self.cfg["transient"]["backoff_s"]
        n = task.get("transient_retries", 0)
        if delay is None:
            if n >= int(self.cfg["transient"]["max_retries"]):
                if self.probes.network_ok():
                    if n >= int(self.cfg["transient"]["max_retries"]) + 2:
                        self.record_failure(task, f"{kind}:{norm_fp(detail)[:40]}", detail)
                        task["transient_retries"] = 0
                        return
                    delay = float(seq[-1])
                else:
                    waited = task.get("network_wait_s", 0)
                    if waited >= float(self.cfg["transient"]["max_network_wait_s"]):
                        self.record_blocker(task, f"network unavailable for over {waited/3600:.0f} h: {detail}")
                        return
                    delay = float(self.cfg["transient"]["network_probe_interval_s"])
                    task["network_wait_s"] = waited + delay
            else:
                delay = float(seq[min(n, len(seq) - 1)])
        task["transient_retries"] = n + 1
        until = now + dt.timedelta(seconds=delay)
        self.tasks.set_status(task, "RETRY_WAIT", now, f"{kind}: {detail[:200]}")
        task["wait_until"] = iso(until)
        task["last_failure"] = {"kind": kind, "detail": detail[:600], "at": iso(now)}
        self.event("retry_wait", task=task["id"], kind=kind, until=iso(until))

    def partial(self, task: dict, note: str) -> None:
        now = self.clock.now()
        if task["sessions"] >= int(self.cfg["worker"]["max_sessions_per_task"]):
            self.record_failure(task, "too-many-sessions", f"{task['sessions']} sessions without completion; {note}")
            return
        task["transient_retries"] = 0
        self.tasks.set_status(task, "CHECKPOINTED", now, f"partial: {note[:200]}")

    def record_failure(self, task: dict, fp: str, detail: str) -> None:
        now = self.clock.now()
        fp = fp[:120]
        task["failures"] += 1
        fps = task.setdefault("fingerprints", {})
        fps[fp] = fps.get(fp, 0) + 1
        task["last_failure"] = {"fingerprint": fp, "detail": str(detail)[:1500], "at": iso(now)}
        limit = int(self.cfg["worker"]["max_failures_same_fingerprint"])
        self.event("failure", task=task["id"], fingerprint=fp, count=fps[fp], detail=str(detail)[:300])
        if fps[fp] >= limit and not task.get("diagnosed") and task["kind"] not in ("diagnose",):
            d = self.tasks.add({
                "id": self.tasks.unique_id(f"{task['id']}-diagnose"), "kind": "diagnose", "phase": task["phase"],
                "class": "F0", "title": f"Root-cause triage: {task['id']} failing repeatedly ({fp})",
                "description": f"Task {task['id']} failed {fps[fp]} times with fingerprint {fp}. Last detail: "
                               f"{str(detail)[:800]}. Find the root cause and write DIAGNOSIS.md in your evidence "
                               f"folder with a substantially different, concrete approach. Do not modify game files.",
                "acceptance": ["DIAGNOSIS.md states the root cause with evidence",
                               "DIAGNOSIS.md gives a substantially different concrete plan"],
                "scope": [], "root": task["root"], "major": False, "checks": [], "priority": 10,
                "created_by": f"failure:{task['id']}"})
            task["diagnosed"] = True
            task["diagnosis_task"] = d["id"]
            task["prereqs"] = list(dict.fromkeys(list(task["prereqs"]) + [d["id"]]))
            self.tasks.set_status(task, "READY", now, f"diagnosis scheduled after repeated {fp}")
            return
        if fps[fp] > limit and task.get("diagnosed"):
            self.record_blocker(task, f"repeated failure {fp} persists after diagnosis: {str(detail)[:400]}")
            return
        self.tasks.set_status(task, "READY", now, f"retry after failure {fp}")

    def defer(self, task: dict, so: dict, run_dir: str) -> None:
        """Owner decision D-030: an internal measured target the task could not meet in scope does not stop the
        mission. The finished work goes through the normal checks and independent review; the gap is recorded as an
        OPEN deferred item (DEFERRED.md, status, handover, later prompts) to come back to later. Never a pass."""
        detail = str((so.get("blocker") or {}).get("detail") or so.get("summary") or "")[:1500]
        failures = task["failures"]
        self.complete_builder(task, so, run_dir)
        if task["failures"] != failures:
            return  # checks or content scan failed: an ordinary failure, retried; nothing is deferred
        now = self.clock.now()
        task["deferred"] = {"detail": detail, "at": iso(now), "status": "OPEN", "decision": "D-030"}
        report.append_deferred(self, task, detail)
        self.event("deferred", task=task["id"], root=task["root"], detail=detail[:400])
        self.note(f"{task['id']}: target gap deferred (D-030), work continues: {detail[:160]}")

    def review_deferrals(self, task: dict) -> list[dict]:
        """Open deferred items a review may mark DEFERRED: its lineage's, or for a gate its phase's."""
        if task["kind"] == "gate":
            return self.deferred_items(phase=task["phase"])
        if task["kind"] == "review":
            return self.deferred_items(root=task["root"])
        return []

    def deferred_items(self, *, root: str | None = None, phase: str | None = None) -> list[dict]:
        out = []
        for t in self.tasks.tasks:
            d = t.get("deferred")
            if not d or d.get("status") != "OPEN":
                continue
            if (root is None or t["root"] == root) and (phase is None or t["phase"] == phase):
                out.append({"task": t["id"], "phase": t["phase"], "detail": d.get("detail", ""), "at": d.get("at")})
        return out

    def record_blocker(self, task: dict, detail: str, task_status: str | None = "BLOCKED") -> None:
        now = self.clock.now()
        if task_status:
            task["blocker"] = {"detail": detail[:1500], "at": iso(now)}
            self.tasks.set_status(task, task_status, now, detail[:200])
            root = self.tasks.get(task["root"])
            if root and root is not task and root["status"] == "REVIEW":
                root["blocker"] = {"detail": f"lineage blocked via {task['id']}: {detail[:600]}", "at": iso(now)}
                self.tasks.set_status(root, "BLOCKED", now, f"blocked via {task['id']}")
        deps = [t["id"] for t in self.tasks.dependents_of(task["id"])]
        report.append_blocker(self, task, detail, deps)
        self.event("blocked", task=task["id"], detail=detail[:400], dependents=deps[:50])

    # ------------------------------------------------------------------ protected paths
    def protected_snapshot(self) -> dict:
        out = {}
        for rel in ("tools/fourward_autonomy", "tools/dev", "Fourward_Development_Pack_V5_3", "development/autonomy/schemas"):
            if os.path.isdir(os.path.join(self.p.repo, rel)):
                out.update(hash_tree(self.p.repo, rel))
        for f in ("CLAUDE.md", ".gitignore", ".gitattributes", "development/autonomy/config.json"):
            fp = os.path.join(self.p.repo, f)
            if os.path.exists(fp):
                out[f] = sha256_file(fp)
        return out

    def guard_protected(self, task: dict, before: dict, attributed: list[str], run_dir: str) -> list[str]:
        after = self.protected_snapshot()
        changed = sorted(p for p in set(before) | set(after) if before.get(p) != after.get(p))
        changed += [p for p in attributed if matches_any(p, self.protected_globs()) and p not in changed
                    and not p.startswith("development/autonomy/")]
        if not changed:
            return []
        self.restore_paths(changed, run_dir, "protected path modified")
        critical = any(p.startswith("Fourward_Development_Pack_V5_3/") for p in changed)
        self.event("protected_violation", task=task["id"], paths=changed[:50], critical=critical)
        self.note(f"protected paths modified during {task['id']} restored: {changed[:10]}")
        if critical:
            after2 = self.protected_snapshot()
            still = [p for p in changed if p.startswith("Fourward_Development_Pack_V5_3/") and before.get(p) != after2.get(p)]
            if still:  # approved references could not be restored: stop all work (critical design conflict)
                self.st["mission_block"] = {"kind": "approved_reference_altered", "detail": str(still[:10]),
                                            "at": iso(self.clock.now())}
        return changed

    # ------------------------------------------------------------------ builder completion
    def complete_builder(self, task: dict, so: dict, run_dir: str) -> None:
        now = self.clock.now()
        for p in so.get("delete_files") or []:
            rel = norm_rel(p)
            if matches_any(rel, task.get("scope") or []) and not matches_any(rel, self.protected_globs()) \
                    and self.git.tracked(rel) and os.path.exists(os.path.join(self.p.repo, rel)):
                os.remove(os.path.join(self.p.repo, rel))
                task["changed_files"] = sorted(set(task["changed_files"]) | {rel})
        dirty = set(self.git.dirty().keys())
        lineage = sorted(p for p in self.lineage_paths(task["root"]) | set(task["changed_files"]) if p in dirty)
        findings = chk.content_scan(self.p.repo, lineage, self.secrets, float(self.cfg["git"]["max_file_mb"]))
        if findings:
            # secrets / oversize files: drop the lineage version entirely (back to HEAD), keep a quarantine copy
            self.restore_paths([f["path"] for f in findings], run_dir, "unsafe content", to_head=True)
            self.record_failure(task, "content-" + findings[0]["kind"], json.dumps(findings[:5]))
            return
        results = chk.run_checks(self.cfg, self.p.repo, list(task.get("checks") or []),
                                 os.path.join(run_dir, "checks"), runner=self.check_runner)
        self.st["last_checks"] = [{"id": r.id, "passed": r.passed, "exit": r.exit, "seconds": round(r.seconds, 1),
                                   "skipped": r.skipped, "at": iso(now), "task": task["id"]} for r in results]
        failed = [r for r in results if not r.passed]
        if failed:
            r = failed[0]
            first = _first_error_line(read_text(r.log))
            self.record_failure(task, f"check:{r.id}:{norm_fp(first)[:40]}",
                                f"supervisor check {r.id} failed (exit {r.exit}): {first} | log {r.log}")
            return
        post = set(self.git.dirty().keys()) - dirty
        gen = [p for p in post if matches_any(p, self.task_scope(task) + self.lineage_scope(task["root"])
                                              + list(self.cfg.get("engine_generated_globs", [])))]
        task["changed_files"] = sorted(set(task["changed_files"]) | set(gen))
        missing = [e for e in task.get("evidence") or [] if "*" not in e and not os.path.exists(os.path.join(self.p.repo, e))]
        if missing:
            self.record_failure(task, "missing-evidence", f"expected evidence not produced: {missing[:10]}")
            return
        if task["kind"] == "plan":
            errs = self.apply_plan(task, so.get("proposed_tasks") or [])
            if errs:
                self.record_failure(task, "invalid-plan", "; ".join(errs)[:1500])
                return
        root = self.tasks.require(task["root"])
        if task["kind"] in ("repair", "diagnose") or (root is not task and root["status"] in ("REVIEW",)):
            self.tasks.set_status(task, "PASSED", now, "checks passed; awaiting lineage re-review")
            self.checkpoint_wip(f"{task['kind']} {task['id']} complete")
            return
        needs_review = task["kind"] == "build" and (task.get("major") or task["class"] in ("O", "S"))
        if needs_review:
            sha = self.checkpoint_wip(f"review snapshot of {task['id']}", force=True)
            task["snapshot"] = sha
            self.tasks.set_status(task, "REVIEW", now, "awaiting independent review")
            rid = self.tasks.unique_id(f"REV-{task['id']}")
            self.tasks.add({
                "id": rid, "kind": "review", "phase": task["phase"], "class": "F2",
                "title": f"Independent review of {task['id']}", "review_of": task["id"], "root": task["root"],
                "acceptance": list(task.get("acceptance") or []), "visual": task.get("visual", False),
                "spec_refs": task.get("spec_refs", []), "external_criteria": task.get("external_criteria", []),
                "scope": [], "major": False, "created_by": f"supervisor:{task['id']}", "priority": 8})
            self.event("review_scheduled", task=task["id"], review=rid, snapshot=sha)
            return
        self.accept_lineage(task["root"], so.get("commit_message"), task)

    def apply_plan(self, plan: dict, proposed: list[dict]) -> list[str]:
        errs: list[str] = []
        phase = plan["phase"]
        mx = int(self.cfg["worker"].get("max_plan_tasks", 12))
        if not 1 <= len(proposed) <= mx:
            return [f"plan must propose 1..{mx} tasks (got {len(proposed)})"]
        gate = self.tasks.get(f"GATE-{phase}")
        if gate is None:
            return [f"no gate task GATE-{phase}"]
        ids = {}
        for p in proposed:
            slug = norm_fp(p.get("id_suffix", ""))[:40]
            tid = f"{phase}-{slug}"
            if tid in ids.values() or self.tasks.get(tid):
                errs.append(f"duplicate task id {tid}")
            ids[p.get("id_suffix")] = tid
        fable_scopes = self.cfg.get("fable_required_scopes", [])
        for p in proposed:
            tid = ids[p.get("id_suffix")]
            if p.get("class") not in ("F0", "F1", "F2", "O", "S", "H"):
                errs.append(f"{tid}: invalid class")
            if not p.get("scope"):
                errs.append(f"{tid}: empty scope")
            if not p.get("acceptance"):
                errs.append(f"{tid}: no acceptance criteria")
            for g in p.get("scope") or []:
                gg = norm_rel(g)
                sample = gg.replace("**", "x").replace("*", "x")
                if ".." in gg.split("/") or re.match(r"^[A-Za-z]:|^/", gg):
                    errs.append(f"{tid}: unsafe scope {g}")
                if matches_any(sample, self.protected_globs()) or gg.startswith(("development/autonomy", "tools/")):
                    errs.append(f"{tid}: scope {g} touches protected paths")
                if matches_any(sample, fable_scopes) and p.get("class") not in FABLE_CLASSES:
                    errs.append(f"{tid}: scope {g} requires a Fable (F-class) task")
            for ref in p.get("spec_refs") or []:
                if "10_FUTURE_BACKLOG" in ref:
                    errs.append(f"{tid}: future backlog is not an authorized requirement source")
            for pre in p.get("prereqs") or []:
                if pre not in ids and not self.tasks.get(pre):
                    errs.append(f"{tid}: unknown prereq {pre}")
        if errs:
            return errs
        new_ids = []
        for p in proposed:
            tid = ids[p["id_suffix"]]
            pre = [ids.get(x, x) for x in p.get("prereqs") or []] or [plan["id"]]
            self.tasks.add({
                "id": tid, "kind": "build", "phase": phase, "class": p["class"], "title": p["title"],
                "description": p["description"], "prereqs": pre, "scope": p["scope"],
                "spec_refs": p.get("spec_refs") or [], "acceptance": p["acceptance"], "evidence": p.get("evidence") or [],
                "major": bool(p.get("major")), "visual": bool(p.get("visual")), "checks": ["godot_tests"],
                "created_by": f"plan:{plan['id']}"})
            new_ids.append(tid)
        gate["prereqs"] = list(dict.fromkeys(list(gate["prereqs"]) + new_ids))
        try:
            self.tasks._check_acyclic()
        except ValueError as e:
            return [str(e)]
        self.event("plan_applied", plan=plan["id"], tasks=new_ids)
        return []

    # ------------------------------------------------------------------ reviews
    def review_paths(self, task: dict) -> list[str]:
        """Paths under review: the lineage's changes, excluding the reviewer's own evidence/handover output."""
        root = task["root"] if task["kind"] == "review" else task["id"]
        own = self.task_scope(task)
        return sorted(p for p in self.lineage_paths(root) if not matches_any(p, own))

    def snapshot_for_review(self, task: dict) -> tuple[str, str]:
        paths = self.review_paths(task)
        dirty = set(self.git.dirty().keys())
        live = [p for p in paths if p in dirty]
        if live:
            sha = self.checkpoint_wip(f"snapshot for {task['id']}", force=True, extra_paths=live)
        else:
            sha = self.git.head()
        tree = self.git.snapshot_tree(paths) if paths else self.git.out("rev-parse", "HEAD^{tree}")
        return sha, tree

    def handle_verdict(self, task: dict, v: dict) -> None:
        now = self.clock.now()
        reviewed_id = task["review_of"] if task["kind"] == "review" else task["id"]
        root = self.tasks.require(task["root"])
        fresh = parse_iso(root.get("lineage_started_at")) if task["kind"] == "review" else \
            parse_iso(self.tasks.phase(task["phase"]).get("started_at"))
        errs = validate_verdict(v, task, expected_sha=task.get("under_review_sha") or "", expected_reviewed_id=reviewed_id,
                                repo=self.p.repo, verdict_schema=self.verdict_schema, fresh_after=fresh,
                                deferred_ok=bool(self.review_deferrals(task)))
        paths = self.review_paths(task)
        if not errs and paths:
            tree_now = self.git.snapshot_tree(paths)
            if task.get("under_review_tree") and tree_now != task["under_review_tree"]:
                errs.append("working tree changed after the review snapshot (stale verdict)")
        n = len(task.get("verdicts") or []) + 1
        rec_path = self.p.a("reviews", f"{task['id']}-{n}.json")
        atomic_write_json(rec_path, {"recorded_at": iso(now), "valid": not errs, "validation_errors": errs,
                                     "verdict": v, "reviewer": {"model": self.model_for(task)[0],
                                                                "effort": self.model_for(task)[1]}})
        task.setdefault("verdicts", []).append({"n": n, "verdict": v.get("verdict"), "valid": not errs, "at": iso(now),
                                                "sha": v.get("reviewed_sha"), "record": os.path.relpath(rec_path, self.p.repo).replace("\\", "/")})
        if errs:
            self.event("verdict_rejected", task=task["id"], errors=errs[:10])
            self.record_failure(task, "invalid-verdict", "; ".join(errs)[:1500])
            return
        report.append_quality(self, issue_ledger_entries(task, v, now), task, v)
        verdict = v["verdict"]
        self.event("verdict", task=task["id"], verdict=verdict, issues=len(v["issues"]), sha=v["reviewed_sha"])
        if verdict == "PASS":
            report.close_issues(self, task["root"])
            if task["kind"] == "gate":
                ph = self.tasks.phase(task["phase"])
                self.tasks.set_status(task, "PASSED", now, "phase gate PASS")
                sha = self.accept_lineage(task["id"], f"docs(autonomy): accept phase {task['phase']} gate", task)
                ph.update({"status": "ACCEPTED", "accepted_at": iso(now), "gate_sha": sha,
                           "deferred_open": [d["task"] for d in self.deferred_items(phase=task["phase"])]})
                self.save()
            else:
                self.tasks.set_status(task, "PASSED", now, "review PASS")
                self.accept_lineage(task["root"], (root.get("last_result") or {}).get("commit_message"), root)
            return
        if verdict == "BLOCKED":
            self.tasks.set_status(task, "BLOCKED", now, "reviewer: blocked prerequisite")
            target = root if task["kind"] == "review" else task
            target["blocker"] = {"detail": v.get("blocked_reason", ""), "at": iso(now)}
            if target is not task:
                self.tasks.set_status(target, "BLOCKED", now, "review BLOCKED")
            self.record_blocker(task, f"review BLOCKED: {v.get('blocked_reason', '')}", task_status=None)
            self.checkpoint_wip(f"blocked review {task['id']}")
            return
        act = repair_tasks_for(self.tasks, task, v, self.cfg, now, self.protected_globs())
        if act["action"] == "block":
            self.record_blocker(task, act["reason"])
            if root is not task:
                self.tasks.set_status(root, "BLOCKED", now, act["reason"][:200])
            self.checkpoint_wip(f"blocked lineage {task['root']}")
            return
        self.tasks.set_status(task, "PENDING", now, f"NEEDS_FIX: repairs {act['tasks']}")
        self.event("repairs_scheduled", review=task["id"], tasks=act["tasks"], cycle=act["cycle"])
        self.checkpoint_wip(f"review findings for {task['root']}")

    # ------------------------------------------------------------------ lineage acceptance
    def lineage_paths(self, root_id: str) -> set[str]:
        out: set[str] = set()
        for t in self.tasks.tasks:
            if t["root"] == root_id or t["id"] == root_id:
                out |= set(t.get("changed_files") or [])
        return out

    def lineage_scope(self, root_id: str) -> list[str]:
        out: list[str] = []
        for t in self.tasks.tasks:
            if t["root"] == root_id or t["id"] == root_id:
                out.extend(t.get("scope") or [])
        return out

    def ledger_dirty(self) -> list[str]:
        excluded = set(self.st.get("excluded_paths") or [])
        return sorted(p for p in self.git.dirty() if matches_any(p, self.ledger_globs) and p not in excluded)

    def accept_lineage(self, root_id: str, proposed_msg: str | None, task: dict) -> str | None:
        now = self.clock.now()
        dirty = set(self.git.dirty().keys())
        lineage = sorted(p for p in self.lineage_paths(root_id) if p in dirty)
        if task["kind"] == "gate":
            code = [p for p in lineage if not matches_any(p, self.ledger_globs)]
            proposed_msg = (f"fix(phase-{task['phase']}): resolve phase {task['phase']} gate findings" if code
                            else f"docs(autonomy): accept phase {task['phase']} gate")
        msg = self.commit_message(task, proposed_msg)
        root = self.tasks.get(root_id)
        for t in (root, task):
            if t and t["kind"] not in ("review", "gate") and t["status"] != "PASSED":
                self.tasks.set_status(t, "PASSED", now, "accepted")
        report.write_handover(self)
        report.write_manifest(self)
        self.tasks.save()
        paths = sorted(set(lineage) | set(self.ledger_dirty()))
        try:
            sha = self.git.commit_green(paths, msg)
        except GitError as e:
            self.event("green_commit_failed", task=task["id"], error=str(e))
            self.note(f"green commit failed for {root_id}: {e}")
            self.st["backup"]["block"] = {"kind": e.kind, "detail": e.detail, "at": iso(now)}
            return None
        if sha:
            root = self.tasks.get(root_id)
            if root:
                root["commit"] = sha
            self.st["last_green_commit"] = {"sha": sha, "task": task["id"], "at": iso(now), "message": msg.split("\n")[0]}
            self.event("green_commit", task=task["id"], sha=sha, files=len(paths), message=msg.split("\n")[0])
            self.log(f"green commit {sha[:10]} {msg.splitlines()[0]}")
            self.push_branch(self.cfg["git"]["green_branch"])
        return sha

    def commit_message(self, task: dict, proposed: str | None) -> str:
        header = (proposed or "").strip().splitlines()[0] if proposed else ""
        if not header or validate_commit_message(header):
            typ = {"plan": "docs", "build": "feat", "repair": "fix", "gate": "docs", "review": "docs",
                   "diagnose": "docs", "smoke": "test"}.get(task["kind"], "chore")
            title = re.sub(r"[^a-z0-9 _/.-]+", "", (task.get("title") or task["id"]).lower()).strip()[:70] or task["id"].lower()
            title = re.sub(r"^(added|fixed|updated|implemented|created)\b", "implement", title)
            header = f"{typ}(phase-{task['phase']}): {title}".rstrip(".")
        checks = ", ".join("%s=%s" % (c["id"], "pass" if c["passed"] else "FAIL")
                           for c in self.st.get("last_checks") or []) or "n/a"
        model, effort = self.model_for(task)
        trailer = self.cfg["git"].get("commit_trailer", "Co-Authored-By: Claude <noreply@anthropic.com>")
        body = (f"\n\nTask: {task['id']} ({task['kind']}, class {task['class']})\n"
                f"Model: {model} effort {effort}\nChecks: {checks}\n\n{trailer}")
        return header + body

    # ================================================================== backups
    def checkpoint_wip(self, reason: str, force: bool = False, quiescent_only: bool = False,
                       extra_paths: list[str] | None = None) -> str | None:
        """Snapshot attributed work + ledger to the WIP ref (no index/worktree changes) and push it."""
        try:
            dirty = self.git.dirty()
        except GitError as e:
            self.note(f"git status failed: {e}")
            return None
        attributed: set[str] = set()
        for t in self.tasks.tasks:
            attributed |= set(t.get("changed_files") or [])
        w = self.st.get("worker")
        if w and w.get("run_dir"):
            base = (read_json(os.path.join(w["run_dir"], "baseline.json"), default={}) or {}).get("dirty", {})
            t = self.tasks.get(w["task"])
            cur = chk.file_states(self.p.repo, set(dirty) | set(base))
            for p in chk.attribute_changes(base, cur):
                if t and matches_any(p, self.task_scope(t) + self.lineage_scope(t["root"])):
                    attributed.add(p)
        excluded = set(self.st.get("excluded_paths") or [])
        paths = sorted(p for p in (attributed | set(extra_paths or []))
                       if (p in dirty or p in attributed) and p not in excluded
                       and not matches_any(p, self.protected_globs()))
        paths = sorted(set(paths) | set(self.ledger_dirty()))
        paths = [p for p in paths if p in dirty]
        if quiescent_only:
            now_ts = self.clock.now().timestamp()
            for p in paths:
                full = os.path.join(self.p.repo, p)
                if os.path.exists(full) and now_ts - os.path.getmtime(full) < 10 and not self.clock.simulated:
                    return None  # a worker is writing right now; try again at the next boundary
        findings = chk.content_scan(self.p.repo, paths, self.secrets, float(self.cfg["git"]["max_file_mb"]))
        bad = {f["path"] for f in findings}
        if bad:
            self.event("wip_excluded_unsafe", paths=sorted(bad)[:20])
            paths = [p for p in paths if p not in bad]
        if not paths and not force:
            return None
        try:
            tree = self.git.snapshot_tree(paths)
        except GitError as e:
            self.note(f"snapshot failed: {e}")
            return None
        b = self.st["backup"]
        if tree == b.get("wip_tree") and not force:
            return b.get("wip_local")
        if tree == self.git.out("rev-parse", "HEAD^{tree}") and not force:
            b["wip_tree"] = tree
            return None
        task_id = (w or {}).get("task") or self.st.get("current_task") or "mission"
        why = re.sub(r"\s+", " ", re.sub(r"[^A-Za-z0-9 _.-]+", " ", reason))[:60].strip().rstrip(".-_ ")
        msg = (f"chore(wip): checkpoint {task_id} {why}".rstrip() + "\n\n"
               f"WIP checkpoint - not reviewed, not accepted. Tests: see RUN_LOG.jsonl.\n"
               f"Files: {len(paths)}\n")
        try:
            sha = self.git.commit_wip(paths, msg)
        except GitError as e:
            self.note(f"WIP commit failed: {e}")
            return None
        b["wip_local"] = sha
        b["wip_tree"] = tree
        if not b.get("unbacked_since"):
            b["unbacked_since"] = iso(self.clock.now())
        self.event("wip_commit", sha=sha, reason=reason, files=len(paths))
        self.push_branch(self.cfg["git"]["wip_branch"])
        return sha

    def push_branch(self, branch: str) -> bool:
        now = self.clock.now()
        b = self.st["backup"]
        nxt = parse_iso(b.get("next_push_at"))
        if nxt and now < nxt:
            return False
        res = self.git.push(branch)
        key = "green" if branch == self.cfg["git"]["green_branch"] else "wip"
        if res.ok:
            b[f"{key}_verified"] = res.sha
            b[f"{key}_verified_at"] = iso(now)
            b["push_failures"] = 0
            b["next_push_at"] = None
            if (b.get("block") or {}).get("branch") in (None, branch):
                b["block"] = None  # only a success on the blocked branch clears its block
            if self.all_backed_up():
                b["unbacked_since"] = None
            self.event("push_verified", branch=branch, sha=res.sha)
            return True
        b["push_failures"] = b.get("push_failures", 0) + 1
        seq = self.cfg["git"]["push_backoff_s"]
        delay = seq[min(b["push_failures"] - 1, len(seq) - 1)] if res.kind == "network" else 3600
        b["next_push_at"] = iso(now + dt.timedelta(seconds=float(delay)))
        if res.kind != "network":
            b["block"] = {"kind": res.kind, "branch": branch, "detail": res.detail[:400], "at": iso(now)}
        if not b.get("unbacked_since"):
            b["unbacked_since"] = iso(now)
        self.event("push_failed", branch=branch, kind=res.kind, detail=res.detail[:300], retry_at=b["next_push_at"])
        self.log(f"push of {branch} failed ({res.kind}); retry {b['next_push_at']}")
        return False

    def all_backed_up(self) -> bool:
        b = self.st["backup"]
        green_local = self.git.ref_sha("refs/heads/" + self.cfg["git"]["green_branch"])
        wip_local = self.git.ref_sha("refs/heads/" + self.cfg["git"]["wip_branch"])
        return (green_local in (None, b.get("green_verified"))) and (wip_local in (None, b.get("wip_verified")))

    def backup_tick(self) -> None:
        now = self.clock.now()
        last = parse_iso(self._last_backup_tick)
        if last and (now - last).total_seconds() < min(300.0, float(self.cfg["git"]["backup_interval_s"])):
            return
        self._last_backup_tick = iso(now)
        b = self.st["backup"]
        for branch, key in ((self.cfg["git"]["green_branch"], "green"), (self.cfg["git"]["wip_branch"], "wip")):
            local = self.git.ref_sha("refs/heads/" + branch)
            if local and local != b.get(f"{key}_verified"):
                self.push_branch(branch)
        if self.st.get("worker") is None and self._activity != self._activity_at_wip:
            wip_at = parse_iso(b.get("wip_verified_at"))
            if wip_at is None or (now - wip_at).total_seconds() >= float(self.cfg["git"]["backup_interval_s"]):
                self._activity_at_wip = self._activity  # idle waits produce no new WIP commits
                self.checkpoint_wip("periodic recovery checkpoint")

    def backup_lag_exceeded(self) -> bool:
        b = self.st["backup"]
        since = parse_iso(b.get("unbacked_since"))
        if since is None:
            return False
        if self.all_backed_up():
            b["unbacked_since"] = None
            return False
        return (self.clock.now() - since).total_seconds() > float(self.cfg["git"]["max_backup_lag_s"])

    # ================================================================== reconcile / user changes
    def reconcile(self) -> None:
        """After crash/reboot: stop leftover worker, attribute partial edits, verify Git and remote state."""
        now = self.clock.now()
        w = self.st.get("worker")
        if w:
            from . import proc
            if w.get("pid") and proc.kill_tree(int(w["pid"]), w.get("create_time")):
                self.note(f"terminated leftover worker pid {w['pid']} from interrupted run")
            t = self.tasks.get(w["task"])
            base = (read_json(os.path.join(w["run_dir"], "baseline.json"), default={}) or {}).get("dirty", {})
            cur = chk.file_states(self.p.repo, set(self.git.dirty()) | set(base))
            changed = chk.attribute_changes(base, cur)
            inscope = [p for p in changed if t and matches_any(p, self.task_scope(t) + self.lineage_scope(t["root"]))
                       and not matches_any(p, self.protected_globs())]
            # The interrupted session's in-scope edits are the worker's, not the owner's: expect them. Anything
            # else that changed while the supervisor was down stays unexpected (excluded, never overwritten).
            exp = self.st.get("expected_dirty") or {}
            exp.update(chk.file_states(self.p.repo, inscope))
            self.st["expected_dirty"] = exp
            if t and t["status"] == "RUNNING":  # interrupted mid-session (not after its outcome was recorded)
                t["changed_files"] = sorted(set(t.get("changed_files") or []) | set(inscope))
                self.tasks.set_status(t, "CHECKPOINTED", now, "interrupted (crash/power loss); resuming in fresh session")
                t["last_failure"] = {"kind": "interrupted", "detail": "previous session was interrupted; verify partial "
                                     "edits before continuing", "at": iso(now)}
            self.event("reconcile_interrupted", task=w.get("task"), run=w.get("run_id"), changed=changed[:100])
            self.checkpoint_wip(f"recovered interrupted session of {w.get('task')}")
            self.st["worker"] = None
        for t in self.tasks.tasks:
            if t["status"] == "RUNNING":
                self.tasks.set_status(t, "CHECKPOINTED", now, "found RUNNING at startup")
        branch = self.git.branch()
        if branch != self.cfg["git"]["green_branch"]:
            self.st["mission_block"] = {"kind": "repository", "detail": f"checked-out branch is {branch!r}", "at": iso(now)}
        exp_head = (self.st.get("last_green_commit") or {}).get("sha")
        head = self.git.head()
        if exp_head and head != exp_head and not self.git.is_ancestor(exp_head, head or exp_head):
            self.st["mission_block"] = {"kind": "repository", "detail": f"HEAD {head} diverged from last green {exp_head}",
                                        "at": iso(now)}
        b = self.st["backup"]
        for branch_name, key in ((self.cfg["git"]["green_branch"], "green"), (self.cfg["git"]["wip_branch"], "wip")):
            try:
                remote = self.git.remote_sha(branch_name)
            except GitError as e:
                self.note(f"remote check for {branch_name} failed: {e.kind}")
                continue
            local = self.git.ref_sha("refs/heads/" + branch_name)
            if remote and local and remote == local:
                b[f"{key}_verified"] = remote
                b[f"{key}_verified_at"] = b.get(f"{key}_verified_at") or iso(now)
            elif remote and local and not self.git.is_ancestor(remote, local):
                self.git.run("fetch", "-q", self.cfg["git"]["remote"], f"refs/heads/{branch_name}", check=False)
                if not self.git.is_ancestor(remote, local):
                    b["block"] = {"kind": "diverged", "branch": branch_name, "detail": f"remote {branch_name} "
                                  f"{remote[:10]} is not an ancestor of local {local[:10]}", "at": iso(now)}
            elif remote and not local and key == "wip":
                self.git.run("fetch", "-q", self.cfg["git"]["remote"], f"refs/heads/{branch_name}:refs/heads/{branch_name}",
                             check=False)
        if self.all_backed_up():
            b["unbacked_since"] = None
        self.save()

    def expected_dirty_refresh(self) -> None:
        try:
            d = self.git.dirty()
        except GitError:
            return
        self.st["expected_dirty"] = chk.file_states(self.p.repo, d.keys())

    def unexpected_changes(self) -> list[str]:
        exp = self.st.get("expected_dirty")
        if exp is None or self.st.get("worker"):
            return []
        cur = chk.file_states(self.p.repo, self.git.dirty().keys())
        changed = chk.attribute_changes(exp, cur)
        excluded = set(self.st.get("excluded_paths") or [])
        return [p for p in changed if p not in excluded and not matches_any(p, self.ledger_globs)]

    def handle_unexpected_changes(self, paths: list[str]) -> None:
        now = self.clock.now()
        self.st.setdefault("excluded_paths", [])
        self.st["excluded_paths"] = sorted(set(self.st["excluded_paths"]) | set(paths))
        blocked = []
        for t in self.tasks.unfinished():
            scope = self.task_scope(t) + self.lineage_scope(t["root"])
            if any(matches_any(p, scope) for p in paths) and t["status"] not in ("PASSED", "BLOCKED"):
                self.record_blocker(t, f"unexpected (owner?) changes in task scope, never overwritten: {paths[:10]}")
                blocked.append(t["id"])
        self.event("unexpected_changes", paths=paths[:50], blocked=blocked)
        self.note(f"unexpected working-tree changes excluded from commits: {paths[:10]}")
        self.expected_dirty_refresh()
        self.st["excluded_paths"] = sorted(set(self.st["excluded_paths"]) | set(paths))

    # ================================================================== misc
    def quarantine(self, paths: list[str], run_dir: str) -> None:
        self.restore_paths(paths, run_dir, "quarantined")

    PRE_CONTENT_MAX = 64 * 1024 * 1024

    def save_pre_content(self, run_dir: str, baseline: dict) -> None:
        """Copy every dirty file's pre-session bytes into run_dir/pre so a session's edits can be undone exactly."""
        pre = os.path.join(run_dir, "pre")
        for p, sha in baseline.items():
            full = os.path.join(self.p.repo, p)
            if sha and os.path.isfile(full) and os.path.getsize(full) <= self.PRE_CONTENT_MAX:
                dest = os.path.join(pre, p)
                os.makedirs(os.path.dirname(dest), exist_ok=True)
                shutil.copy2(full, dest)

    def restore_paths(self, paths: list[str], run_dir: str, reason: str, to_head: bool = False) -> None:
        """Undo a session's changes to paths: keep a quarantine copy, then restore the exact pre-session bytes
        (dirty-at-start files from run_dir/pre, clean files from HEAD, new files removed). Never touches others."""
        q = os.path.join(self.p.runtime, "quarantine", os.path.basename(run_dir))
        base = (read_json(os.path.join(run_dir, "baseline.json"), default={}) or {}).get("dirty", {})
        done = []
        for p in paths:
            full = os.path.join(self.p.repo, p)
            if os.path.isfile(full):
                dest = os.path.join(q, p)
                os.makedirs(os.path.dirname(dest), exist_ok=True)
                shutil.copy2(full, dest)
            data: bytes | None
            if p in base and not to_head:
                pre = os.path.join(run_dir, "pre", p)
                data = open(pre, "rb").read() if base[p] and os.path.isfile(pre) else None
                if base[p] and data is None:
                    self.note(f"cannot restore {p}: pre-session copy unavailable; left as is (quarantine has a copy)")
                    continue
            else:
                data = self.git.head_blob(p)
            if data is None:
                if os.path.isfile(full):
                    os.remove(full)
            else:
                os.makedirs(os.path.dirname(full) or ".", exist_ok=True)
                with open(full, "wb") as f:
                    f.write(data)
            done.append(p)
        self.event("restored", reason=reason, paths=done[:50], quarantine=q)

    def enforce_runtime_caps(self) -> None:
        lim = self.cfg["limits"]
        wd = self.p.workers
        if not os.path.isdir(wd):
            return
        runs = sorted(os.listdir(wd))
        cur = (self.st.get("worker") or {}).get("run_id")
        keep = int(lim.get("keep_runs", 300))
        for r in runs[:-keep] if len(runs) > keep else []:
            if r != cur:
                shutil.rmtree(os.path.join(wd, r), ignore_errors=True)

    def daily_report_tick(self) -> None:
        now = self.clock.now()
        day = local_str(now).split(" ")[0]
        if self.st.get("last_daily_report") != day:
            report.write_daily(self, day)
            self.st["last_daily_report"] = day

    def prompt_context(self, task: dict, model: str, effort: str) -> dict:
        ho = self.handover_path(task)
        ctx = {"model": model, "effort": effort, "session": task["sessions"],
               "max_sessions": self.cfg["worker"]["max_sessions_per_task"], "head": (self.git.head() or "")[:12],
               "branch": self.git.branch(), "expiry": local_str(self.expiry()), "handover": ho,
               "handover_exists": os.path.exists(os.path.join(self.p.repo, ho)),
               "evidence_dir": self.evidence_dir(task), "checks": [c["id"] for c in self.cfg["checks"]
                                                                    if c.get("required") or c["id"] in (task.get("checks") or [])],
               "near_limit": self._near_limit(), "max_plan_tasks": self.cfg["worker"].get("max_plan_tasks", 12),
               "fable_scopes": self.cfg.get("fable_required_scopes", [])}
        dtid = (self.tasks.get(task["root"]) or {}).get("diagnosis_task") or task.get("diagnosis_task")
        if dtid:
            diag = read_text(os.path.join(self.p.repo, f"development/autonomy/evidence/{dtid}/DIAGNOSIS.md"))
            ctx["diagnosis"] = diag[:6000]
        if task["kind"] == "review":
            rt = self.tasks.require(task["review_of"])
            ctx["reviewed_title"] = rt["title"]
            ctx["changed_files"] = sorted(self.lineage_paths(task["root"]))
            claims = [json.dumps({"task": t["id"], "result": t.get("last_result")}, ensure_ascii=False)
                      for t in self.tasks.tasks if t["root"] == task["root"] and t.get("last_result")
                      and t["kind"] not in ("review",)]
            ctx["builder_claims"] = "\n".join(claims)
        if task["kind"] == "gate":
            lines = [f"- {t['id']} [{t['status']}] {t['title']} commit={str(t.get('commit'))[:10]} "
                     f"summary={str((t.get('last_result') or {}).get('summary'))[:300]}"
                     for t in self.tasks.tasks if t["phase"] == task["phase"] and t["id"] != task["id"]]
            ctx["phase_tasks"] = "\n".join(lines)
            ctx["changed_files"] = sorted(self.lineage_paths(task["id"]))
        if task["kind"] in ("review", "gate"):
            ctx["deferred"] = self.review_deferrals(task)
        elif task["kind"] == "plan":
            ctx["deferred"] = self.deferred_items()
        else:
            ctx["deferred"] = self.deferred_items(root=task["root"])
        return ctx

    def _near_limit(self) -> bool:
        info = self.st["usage"].get("last_info") or {}
        frac = float(self.cfg["usage"].get("near_limit_fraction", 0.9))
        for name, w in (info.get("unifiedWindows") or {}).items():
            if "overage" not in name.lower() and isinstance(w, dict) and float(w.get("utilization") or 0) >= frac:
                return True
        return False

    def finish(self, status: str, reason: str) -> str:
        now = self.clock.now()
        self.log(f"mission {status}: {reason}")
        self.st["mission_status"] = status
        self.st["status_reason"] = reason
        self.event("mission_end", status=status, reason=reason)
        if status in ("STOPPED", "EXPIRED", "COMPLETE") and self.require_arm:
            self.arm["status"] = status.lower()
            self.arm["ended_at"] = iso(now)
            atomic_write_json(self.p.arm, self.arm)
        report.write_final(self, status, reason)
        report.write_handover(self)
        report.write_manifest(self)
        self.save()
        self.checkpoint_wip(f"final checkpoint ({status.lower()})", force=False)
        for branch in (self.cfg["git"]["green_branch"], self.cfg["git"]["wip_branch"]):
            local = self.git.ref_sha("refs/heads/" + branch)
            key = "green" if branch == self.cfg["git"]["green_branch"] else "wip"
            if local and local != self.st["backup"].get(f"{key}_verified"):
                self.st["backup"]["next_push_at"] = None
                self.push_branch(branch)
        self.save()
        report.write_status(self)
        return status


def _first_error_line(text: str) -> str:
    for line in text.splitlines():
        l = line.strip()
        if re.search(r"error|fail|exception|assert", l, re.I) and len(l) > 3:
            return l[:200]
    return (text.strip().splitlines() or ["(no output)"])[0][:200]
