"""Single-instance supervisor lock with stale-lock verification (pid + creation time + host)."""
from __future__ import annotations

import json
import os
import socket

from . import proc
from .util import iso, read_json


class LockHeld(RuntimeError):
    def __init__(self, info: dict):
        super().__init__(f"supervisor lock held by pid {info.get('pid')} since {info.get('acquired_at')}")
        self.info = info


class SupervisorLock:
    def __init__(self, path: str, clock, identity=None, alive_check=None):
        self.path = path
        self.clock = clock
        self.identity = identity or proc.current_identity
        self.alive_check = alive_check or proc.is_same_process_alive
        self.held = False
        self.recovered_stale: dict | None = None

    def _write_new(self) -> None:
        pid, ct = self.identity()
        info = {"pid": pid, "create_time": ct, "host": socket.gethostname(), "acquired_at": iso(self.clock.now())}
        fd = os.open(self.path, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(info, f)
            f.flush()
            os.fsync(f.fileno())

    def acquire(self) -> str:
        os.makedirs(os.path.dirname(self.path), exist_ok=True)
        for _attempt in range(3):
            try:
                self._write_new()
                self.held = True
                return "recovered_stale" if self.recovered_stale else "acquired"
            except FileExistsError:
                try:
                    info = read_json(self.path, default=None) or {}
                except ValueError:
                    info = {}
                same_host = info.get("host") in (None, socket.gethostname())
                if info and same_host and self.alive_check(info.get("pid"), info.get("create_time")):
                    raise LockHeld(info)
                # Stale (dead pid, reused pid with other creation time, or unreadable): move aside.
                stale = self.path + ".stale"
                try:
                    os.replace(self.path, stale)
                    self.recovered_stale = info or {"unreadable": True}
                except FileNotFoundError:
                    pass  # another contender moved it; retry O_EXCL
        raise LockHeld(read_json(self.path, default={}) or {})

    def release(self) -> None:
        if not self.held:
            return
        try:
            info = read_json(self.path, default={}) or {}
            pid, _ct = self.identity()
            if info.get("pid") == pid:
                os.remove(self.path)
        except (OSError, ValueError):
            pass
        self.held = False

    @staticmethod
    def peek(path: str) -> dict | None:
        try:
            return read_json(path, default=None)
        except ValueError:
            return {"unreadable": True}
