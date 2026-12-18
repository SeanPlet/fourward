"""Durable task DAG (development/autonomy/tasks.json)."""
from __future__ import annotations

import copy
import re
from typing import Any, Iterable

from .util import atomic_write_json, iso, parse_iso, read_json_with_backup

STATUSES = ("PENDING", "READY", "RUNNING", "CHECKPOINTED", "WAITING_USAGE", "RETRY_WAIT",
            "REVIEW", "PASSED", "BLOCKED", "STOPPED")
KINDS = ("plan", "build", "repair", "review", "gate", "diagnose", "smoke")
RUNNABLE = ("PENDING", "READY", "CHECKPOINTED", "STOPPED")
WAITING = ("WAITING_USAGE", "RETRY_WAIT")
REVIEW_KINDS = ("review", "gate")

TASK_DEFAULTS: dict[str, Any] = {
    "kind": "build", "title": "", "description": "", "class": "F0", "prereqs": [], "scope": [],
    "spec_refs": [], "acceptance": [], "checks": [], "evidence": [], "major": True, "visual": False,
    "external_criteria": [], "review_of": None, "root": None, "issues": [], "status": "PENDING",
    "sessions": 0, "failures": 0, "fingerprints": {}, "wait_until": None, "unknown_waits": 0,
    "transient_retries": 0, "blocker": None, "commit": None, "snapshot": None, "verdicts": [],
    "history": [], "created_by": "seed", "priority": 0, "repair_cycle": 0, "diagnosed": False,
    "last_failure": None, "changed_files": [],
}

ID_RX = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]{1,80}$")


class TaskStore:
    def __init__(self, path: str):
        self.path = path
        data, self.loaded_from = read_json_with_backup(path, default=None)
        if data is None:
            data = {"schema": 1, "tasks": [], "phases": {}}
        self.data = data
        self.data.setdefault("phases", {})
        for t in self.data["tasks"]:
            for k, v in TASK_DEFAULTS.items():
                t.setdefault(k, copy.deepcopy(v))
            if not t.get("root"):
                t["root"] = t["id"]

    # ------------------------------------------------------------------ persistence
    def save(self) -> None:
        atomic_write_json(self.path, self.data, keep_backup=True)

    # ------------------------------------------------------------------ access
    @property
    def tasks(self) -> list[dict]:
        return self.data["tasks"]

    def get(self, task_id: str) -> dict | None:
        for t in self.tasks:
            if t["id"] == task_id:
                return t
        return None

    def require(self, task_id: str) -> dict:
        t = self.get(task_id)
        if t is None:
            raise KeyError(task_id)
        return t

    def add(self, task: dict) -> dict:
        if not ID_RX.match(task.get("id", "")):
            raise ValueError(f"invalid task id {task.get('id')!r}")
        if self.get(task["id"]):
            raise ValueError(f"duplicate task id {task['id']}")
        full = copy.deepcopy(TASK_DEFAULTS)
        full.update(copy.deepcopy(task))
        if full["kind"] not in KINDS:
            raise ValueError(f"invalid kind {full['kind']}")
        if full["status"] not in STATUSES:
            raise ValueError(f"invalid status {full['status']}")
        if full["root"] is None:
            full["root"] = full["id"]
        self.tasks.append(full)
        self._check_acyclic()
        return full

    def unique_id(self, base: str) -> str:
        if not self.get(base):
            return base
        n = 2
        while self.get(f"{base}-{n}"):
            n += 1
        return f"{base}-{n}"

    def set_status(self, task: dict, status: str, now, note: str = "") -> None:
        if status not in STATUSES:
            raise ValueError(status)
        task["history"].append({"at": iso(now), "from": task["status"], "to": status, "note": note[:400]})
        task["history"] = task["history"][-60:]
        task["status"] = status

    def phase(self, pid: str) -> dict:
        return self.data["phases"].setdefault(pid, {"status": "OPEN", "accepted_at": None, "gate_sha": None})

    # ------------------------------------------------------------------ graph
    def _check_acyclic(self) -> None:
        graph = {t["id"]: list(t["prereqs"]) for t in self.tasks}
        seen: dict[str, int] = {}

        def visit(n: str) -> None:
            if seen.get(n) == 1:
                raise ValueError(f"dependency cycle at {n}")
            if seen.get(n) == 2:
                return
            seen[n] = 1
            for p in graph.get(n, []):
                visit(p)
            seen[n] = 2

        for n in graph:
            visit(n)

    def deps_state(self, task: dict) -> str:
        """'ok' when every prerequisite PASSED, 'blocked' when any is BLOCKED (transitively), else 'pending'."""
        state = "ok"
        for pid in task["prereqs"]:
            p = self.get(pid)
            if p is None or p["status"] == "BLOCKED":
                return "blocked"
            if p["status"] != "PASSED":
                sub = self.deps_state(p)
                if sub == "blocked":
                    return "blocked"
                state = "pending"
        return state

    def lineage_in_review(self) -> str | None:
        """Root id of a build lineage whose changes await independent review (working tree is reserved)."""
        for t in self.tasks:
            if t["status"] == "REVIEW" and t["kind"] not in REVIEW_KINDS:
                return t["root"]
        return None

    def active_lineage(self) -> str | None:
        """Root of a builder lineage with partial work in the tree (started and not finished): reserved."""
        for t in self.tasks:
            if t["kind"] in REVIEW_KINDS:
                continue
            if t["status"] == "RUNNING":
                return t["root"]
            started = t.get("sessions", 0) > 0 and bool(t.get("changed_files"))
            if started and t["status"] in ("CHECKPOINTED", "STOPPED", "READY") + WAITING:
                return t["root"]
        return None

    def eligible(self, now, phase_order: Iterable[str]) -> list[dict]:
        order = {p: i for i, p in enumerate(phase_order)}
        reserved = self.lineage_in_review() or self.active_lineage()
        out = []
        for t in self.tasks:
            st = t["status"]
            if st in WAITING:
                wu = parse_iso(t.get("wait_until"))
                if wu is not None and wu > now:
                    continue
            elif st not in RUNNABLE:
                continue
            if self.deps_state(t) != "ok":
                continue
            if reserved and t["root"] != reserved:
                continue
            out.append(t)
        out.sort(key=lambda t: (0 if t["status"] == "CHECKPOINTED" else 1, order.get(t["phase"], 999),
                                -t.get("priority", 0), self.tasks.index(t)))
        return out

    def earliest_wait(self) -> Any:
        waits = [parse_iso(t["wait_until"]) for t in self.tasks if t["status"] in WAITING and t.get("wait_until")]
        waits = [w for w in waits if w is not None]
        return min(waits) if waits else None

    def dependents_of(self, task_id: str) -> list[dict]:
        out, frontier = [], [task_id]
        while frontier:
            cur = frontier.pop()
            for t in self.tasks:
                if cur in t["prereqs"] and t not in out:
                    out.append(t)
                    frontier.append(t["id"])
        return out

    def counts(self) -> dict[str, int]:
        c: dict[str, int] = {}
        for t in self.tasks:
            c[t["status"]] = c.get(t["status"], 0) + 1
        return c

    def unfinished(self) -> list[dict]:
        return [t for t in self.tasks if t["status"] not in ("PASSED", "BLOCKED")]
