"""Real Claude Code worker: argument/settings construction and a stream-json process wrapper."""
from __future__ import annotations

import json
import os
import queue
import subprocess
import threading
from dataclasses import dataclass

from . import proc

SAFE_ENV_KEYS = ("SYSTEMROOT", "SYSTEMDRIVE", "WINDIR", "COMSPEC", "PATHEXT", "PATH", "TEMP", "TMP", "USERPROFILE",
                 "USERNAME", "USERDOMAIN", "HOMEDRIVE", "HOMEPATH", "APPDATA", "LOCALAPPDATA", "PROGRAMDATA",
                 "PROGRAMFILES", "PROGRAMFILES(X86)", "PROGRAMW6432", "COMMONPROGRAMFILES", "NUMBER_OF_PROCESSORS",
                 "PROCESSOR_ARCHITECTURE", "OS", "COMPUTERNAME", "PUBLIC", "ALLUSERSPROFILE", "HOME",
                 "CLAUDE_CODE_GIT_BASH_PATH")


@dataclass
class Invocation:
    argv: list
    env: dict
    cwd: str
    settings_path: str
    hooks_path: str
    role_path: str
    session_id: str


def worker_settings(allow: list[str], deny: list[str], hook_cmd: str) -> dict:
    hook = [{"hooks": [{"type": "command", "command": hook_cmd, "timeout": 30}]}]
    return {
        "permissions": {"allow": allow, "deny": deny, "defaultMode": "dontAsk"},
        "hooks": {"Stop": hook, "PreCompact": hook, "SessionStart": hook},
        "cleanupPeriodDays": 60,
    }


def sanitized_env(base: dict | None = None) -> dict:
    base = dict(os.environ if base is None else base)
    env = {k: v for k, v in base.items() if k.upper() in SAFE_ENV_KEYS}
    return env


def build_invocation(*, cfg: dict, repo: str, run_dir: str, claude_path: str, model: str, effort: str,
                     session_id: str, task_id: str, tools: str, allow: list[str], deny: list[str],
                     schema: dict, role_text: str, budget_usd: float, oauth_token: str | None,
                     base_env: dict | None = None) -> Invocation:
    os.makedirs(run_dir, exist_ok=True)
    py = cfg["tools"]["python"].replace("\\", "/")
    hooks_path = os.path.join(run_dir, "hooks.jsonl")
    capture = os.path.join(repo, "tools", "fourward_autonomy", "hook_capture.py").replace("\\", "/")
    hook_cmd = f'"{py}" -I "{capture}" "{hooks_path.replace(chr(92), "/")}"'
    settings_path = os.path.join(run_dir, "settings.json")
    with open(settings_path, "w", encoding="utf-8") as f:
        json.dump(worker_settings(allow, deny, hook_cmd), f, indent=2)
    mcp_path = os.path.join(run_dir, "mcp.json")
    with open(mcp_path, "w", encoding="utf-8") as f:
        json.dump({"mcpServers": {}}, f)
    role_path = os.path.join(run_dir, "role.md")
    with open(role_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(role_text)
    ctx = cfg["context"]
    argv = [
        claude_path, "-p",
        "--model", model,
        "--effort", effort,
        "--input-format", "stream-json",
        "--output-format", "stream-json",
        "--verbose",
        "--permission-mode", "dontAsk",
        "--permission-prompts", "none",
        "--setting-sources", "project,local",
        "--settings", settings_path,
        "--strict-mcp-config", "--mcp-config", mcp_path,
        "--disable-slash-commands",
        "--session-id", session_id,
        "--name", f"fourward-{task_id}",
        "--json-schema", json.dumps(schema, separators=(",", ":")),
        "--append-system-prompt-file", role_path,
        "--max-budget-usd", f"{budget_usd:.2f}",
        "--autocompact", str(int(ctx["autocompact_tokens"])),
        "--tools", tools,
        "--allowedTools", ",".join(allow),
    ]
    for bad in ("--dangerously-skip-permissions", "--allow-dangerously-skip-permissions", "bypassPermissions",
                "--continue", "-c", "--resume", "-r", "--fallback-model"):
        assert bad not in argv, bad
    env = sanitized_env(base_env)
    env.update({
        "CLAUDE_CODE_EFFORT_LEVEL": effort,          # highest-precedence effort source; no inherited default
        "CLAUDE_CODE_RETRY_WATCHDOG": "1",           # usage_limit.resets_at on api_retry events
        "CLAUDE_CODE_SUBPROCESS_ENV_SCRUB": "1",     # strip credentials from Bash/hook subprocesses
        "CLAUDE_CODE_DISABLE_AUTO_MEMORY": "1",      # durable memory lives in the repository
        "DISABLE_AUTOUPDATER": "1",
        "FOURWARD_TASK_ID": task_id,
    })
    if oauth_token:
        env["CLAUDE_CODE_OAUTH_TOKEN"] = oauth_token
    return Invocation(argv, env, repo, settings_path, hooks_path, role_path, session_id)


def user_message(text: str) -> str:
    return json.dumps({"type": "user", "message": {"role": "user", "content": [{"type": "text", "text": text}]}}) + "\n"


class ClaudeProcess:
    """Runs one worker session. stdout events -> queue; raw stream persisted (bounded)."""

    def __init__(self, inv: Invocation, run_dir: str, max_stream_bytes: int):
        if os.environ.get("FOURWARD_MOCK_ONLY") == "1":
            raise RuntimeError("live Claude invocation attempted in mock-only mode")
        self.inv = inv
        self.run_dir = run_dir
        self.max_stream_bytes = max_stream_bytes
        self.q: queue.Queue = queue.Queue()
        self.popen: subprocess.Popen | None = None
        self.job: proc.Job | None = None
        self.pid: int | None = None
        self.create_time: int | None = None
        self._stream_bytes = 0
        self._stdin_open = False
        self._hooks_pos = 0

    def start(self, first_message: str) -> None:
        self.job = proc.Job()
        self.popen = subprocess.Popen(self.inv.argv, cwd=self.inv.cwd, env=self.inv.env, stdin=subprocess.PIPE,
                                      stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                      creationflags=proc.popen_flags())
        self.job.assign(self.popen)
        self.pid = self.popen.pid
        self.create_time = proc.create_time(self.pid)
        self._stdin_open = True
        threading.Thread(target=self._pump, args=(self.popen.stdout, "stream.jsonl", False), daemon=True).start()
        threading.Thread(target=self._pump, args=(self.popen.stderr, "stderr.txt", True), daemon=True).start()
        self.send(first_message)

    def _pump(self, pipe, name: str, is_err: bool) -> None:
        path = os.path.join(self.run_dir, name)
        with open(path, "ab") as f:
            for raw in iter(pipe.readline, b""):
                if self._stream_bytes < self.max_stream_bytes:
                    f.write(raw)
                    self._stream_bytes += len(raw)
                line = raw.decode("utf-8", errors="replace").strip()
                if not line:
                    continue
                if is_err:
                    self.q.put({"type": "_raw", "line": line, "stderr": True})
                    continue
                try:
                    self.q.put(json.loads(line))
                except ValueError:
                    self.q.put({"type": "_raw", "line": line})
        self.q.put({"type": "_eof", "stderr": is_err})

    def send(self, text: str) -> bool:
        if not self._stdin_open or not self.popen or not self.popen.stdin:
            return False
        try:
            self.popen.stdin.write(user_message(text).encode("utf-8"))
            self.popen.stdin.flush()
            return True
        except (OSError, ValueError):
            return False

    def close_input(self) -> None:
        if self._stdin_open and self.popen and self.popen.stdin:
            try:
                self.popen.stdin.close()
            except OSError:
                pass
        self._stdin_open = False

    def read_events(self, timeout: float) -> list[dict]:
        out = []
        try:
            out.append(self.q.get(timeout=timeout))
            while True:
                out.append(self.q.get_nowait())
        except queue.Empty:
            pass
        return out

    def read_hooks(self) -> list[dict]:
        out = []
        try:
            with open(self.inv.hooks_path, "r", encoding="utf-8") as f:
                f.seek(self._hooks_pos)
                for line in f:
                    if line.endswith("\n"):
                        self._hooks_pos += len(line.encode("utf-8"))
                        try:
                            out.append(json.loads(line))
                        except ValueError:
                            pass
        except FileNotFoundError:
            pass
        return out

    def poll(self) -> int | None:
        return self.popen.poll() if self.popen else None

    def terminate(self) -> None:
        self.close_input()
        if self.job:
            self.job.terminate()
        elif self.pid:
            proc.kill_tree(self.pid, self.create_time)

    def cleanup(self) -> None:
        if self.job:
            self.job.close()
