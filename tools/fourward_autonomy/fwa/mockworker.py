"""Scripted mock worker for fault-injection tests (no provider calls, simulated time only).

A script is a list of steps executed in order:
  {"init": {...overrides}}           system/init event (model defaults to the requested model)
  {"assistant": {"ctx": N, "model": m, "text": t}}
  {"rate_limit": {...rate_limit_info}}
  {"api_retry": {...}}
  {"stop_hook": {"model": m, "effort": e}}    appended to hooks.jsonl (as the real hook does)
  {"write": {"path": p, "content": c}}  {"delete": p}
  {"sleep": seconds}                  advance SimClock
  {"wait_for_message": "substr"}      block until supervisor sends a matching message
  {"hang": true}                      never finish (until terminated)
  {"result": {...}}                   result event (structured_output etc.)
  {"exit": code}                      process exits
"""
from __future__ import annotations

import json
import os


class MockProcess:
    def __init__(self, script: list[dict], repo: str, run_dir: str, clock, model: str, effort: str,
                 hooks_path: str, session_id: str, tools: list[str] | None = None):
        self.script = list(script)
        self.repo = repo
        self.run_dir = run_dir
        self.clock = clock
        self.model = model
        self.effort = effort
        self.hooks_path = hooks_path
        self.session_id = session_id
        self.tools = tools or ["Bash", "Read", "Edit", "Write", "Glob", "Grep"]
        self.sent: list[str] = []
        self.terminated = False
        self.exit_code: int | None = None
        self.pid = 999999
        self.create_time = 1
        self._hooks_pos = 0
        self._waiting_for: str | None = None
        self._hang = False
        self.input_closed = False

    def start(self, first_message: str) -> None:
        self.sent.append(first_message)

    def send(self, text: str) -> bool:
        if self.exit_code is not None or self.input_closed:
            return False
        self.sent.append(text)
        if self._waiting_for and self._waiting_for in text:
            self._waiting_for = None
        return True

    def close_input(self) -> None:
        self.input_closed = True
        if self.exit_code is None and not self.script and not self._hang:
            self.exit_code = 0

    def _event(self, step: dict) -> list[dict]:
        k, v = next(iter(step.items()))
        sid = self.session_id
        if k == "init":
            ev = {"type": "system", "subtype": "init", "session_id": sid, "model": self.model,
                  "permissionMode": "default", "tools": list(self.tools) + ["StructuredOutput"],
                  "mcp_servers": [], "apiKeySource": "none", "claude_code_version": "2.1.352"}
            ev.update(v or {})
            return [ev]
        if k == "assistant":
            usage = {"input_tokens": 1, "cache_creation_input_tokens": 0,
                     "cache_read_input_tokens": int(v.get("ctx", 10000)) - 1, "output_tokens": 10}
            return [{"type": "assistant", "parent_tool_use_id": None, "session_id": sid,
                     "message": {"model": v.get("model", self.model), "usage": usage,
                                 "content": [{"type": "text", "text": v.get("text", "")}]}}]
        if k == "rate_limit":
            return [{"type": "rate_limit_event", "rate_limit_info": v}]
        if k == "api_retry":
            ev = {"type": "system", "subtype": "api_retry"}
            ev.update(v)
            return [ev]
        if k == "stop_hook":
            rec = {"input": {"hook_event_name": "Stop", "session_id": sid, "model": v.get("model", self.model),
                             "effort": {"level": v.get("effort", self.effort)},
                             "context_window": {"context_window_size": v.get("context_window", 1000000)}}}
            with open(self.hooks_path, "a", encoding="utf-8") as f:
                f.write(json.dumps(rec) + "\n")
            return []
        if k == "write":
            full = os.path.join(self.repo, v["path"])
            os.makedirs(os.path.dirname(full), exist_ok=True)
            with open(full, "w", encoding="utf-8", newline="\n") as f:
                f.write(v["content"])
            return []
        if k == "delete":
            full = os.path.join(self.repo, v)
            if os.path.exists(full):
                os.remove(full)
            return []
        if k == "sleep":
            self.clock.sleep(float(v))
            return []
        if k == "wait_for_message":
            if any(v in s for s in self.sent[1:]):
                return []
            self._waiting_for = v
            return []
        if k == "hang":
            self._hang = True
            return []
        if k == "result":
            ev = {"type": "result", "subtype": "success", "is_error": False, "session_id": sid,
                  "num_turns": 3, "total_cost_usd": 0.01, "permission_denials": [],
                  "usage": {"fallback_credit": None},
                  "modelUsage": {self.model: {"contextWindow": 1000000, "canonicalModel": self.model}}}
            ev.update(v)
            return [ev]
        if k == "exit":
            self.exit_code = int(v)
            return []
        raise ValueError(f"unknown mock step {k}")

    def read_events(self, timeout: float) -> list[dict]:
        if self.terminated or self.exit_code is not None:
            return []
        out: list[dict] = []
        while self.script and not out:
            if self._waiting_for or self._hang:
                break
            step = self.script.pop(0)
            out.extend(self._event(step))
            if self.exit_code is not None:
                break
        if not out:
            self.clock.sleep(timeout)  # nothing to emit this poll: simulated time passes
        if not self.script and not self._hang and not self._waiting_for and self.exit_code is None \
                and self.input_closed:
            self.exit_code = 0
        return out

    def read_hooks(self) -> list[dict]:
        out = []
        if not os.path.exists(self.hooks_path):
            return out
        with open(self.hooks_path, "r", encoding="utf-8") as f:
            f.seek(self._hooks_pos)
            data = f.read()
            self._hooks_pos += len(data)
        for line in data.splitlines():
            if line.strip():
                out.append(json.loads(line))
        return out

    def poll(self) -> int | None:
        if self.terminated:
            return self.exit_code if self.exit_code is not None else 1
        return self.exit_code

    def terminate(self) -> None:
        self.terminated = True
        if self.exit_code is None:
            self.exit_code = 1

    def cleanup(self) -> None:
        pass
