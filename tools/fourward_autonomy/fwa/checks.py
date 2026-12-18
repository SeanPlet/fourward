"""Independent deterministic checks run by the supervisor after every worker session."""
from __future__ import annotations

import os
import subprocess
import time
from dataclasses import dataclass, field

from .config import expand_argv
from .util import matches_any, norm_rel, redact, secret_hits, sha256_file

TEXT_EXT = {".gd", ".gdshader", ".tscn", ".tres", ".godot", ".cfg", ".md", ".txt", ".json", ".jsonl", ".py",
            ".cmd", ".ps1", ".sh", ".yml", ".yaml", ".toml", ".ini", ".csv", ".import", ".uid", ".svg",
            ".gitignore", ".gitattributes", ".editorconfig", ".html", ".xml", ""}
FORBIDDEN_NAMES = (".credentials.json", ".git-credentials", "id_rsa", "id_ed25519", ".env", ".npmrc", ".pypirc")
FORBIDDEN_EXT = (".pem", ".key", ".pfx", ".p12", ".dpapi", ".kdbx")


def file_states(repo: str, paths) -> dict[str, str | None]:
    out: dict[str, str | None] = {}
    for p in paths:
        full = os.path.join(repo, p)
        try:
            out[p] = sha256_file(full) if os.path.isfile(full) else None
        except OSError:
            out[p] = "unreadable"
    return out


def attribute_changes(before: dict[str, str | None], after: dict[str, str | None]) -> list[str]:
    """Paths whose content changed between two {path: sha|None} snapshots of dirty files."""
    changed = []
    for p in set(before) | set(after):
        if before.get(p, "__absent__") != after.get(p, "__absent__"):
            changed.append(p)
    return sorted(changed)


@dataclass
class ScopeResult:
    in_scope: list = field(default_factory=list)
    out_of_scope: list = field(default_factory=list)
    protected: list = field(default_factory=list)


def scope_check(changed: list[str], scope: list[str], protected: list[str]) -> ScopeResult:
    r = ScopeResult()
    for p in changed:
        rel = norm_rel(p)
        if matches_any(rel, protected):
            r.protected.append(rel)
        elif matches_any(rel, scope):
            r.in_scope.append(rel)
        else:
            r.out_of_scope.append(rel)
    return r


def content_scan(repo: str, paths: list[str], secrets: list[str], max_mb: float) -> list[dict]:
    """Secret patterns, forbidden credential files and oversize files. Returns findings (empty = clean)."""
    findings = []
    for p in paths:
        full = os.path.join(repo, p)
        name = os.path.basename(p).lower()
        if name in FORBIDDEN_NAMES or name.endswith(FORBIDDEN_EXT):
            findings.append({"path": p, "kind": "credential_file"})
            continue
        if not os.path.isfile(full):
            continue
        size = os.path.getsize(full)
        if size > max_mb * 1024 * 1024:
            findings.append({"path": p, "kind": "too_large", "bytes": size})
            continue
        ext = os.path.splitext(name)[1]
        if ext in TEXT_EXT and size < 8 * 1024 * 1024:
            try:
                with open(full, "r", encoding="utf-8", errors="ignore") as f:
                    text = f.read()
            except OSError:
                continue
            hits = secret_hits(text, secrets)
            if hits:
                findings.append({"path": p, "kind": "secret", "patterns": sorted(set(hits))})
    return findings


@dataclass
class CheckRun:
    id: str
    argv: list
    exit: int | None
    seconds: float
    log: str
    passed: bool
    skipped: str = ""


def run_checks(cfg: dict, repo: str, ids: list[str], log_dir: str, runner=None) -> list[CheckRun]:
    """Run configured checks (never arbitrary worker-proposed commands)."""
    runner = runner or _default_runner
    os.makedirs(log_dir, exist_ok=True)
    results = []
    by_id = {c["id"]: c for c in cfg["checks"]}
    wanted = [c for c in cfg["checks"] if c.get("required")] + [by_id[i] for i in ids if i in by_id]
    seen = set()
    for c in wanted:
        if c["id"] in seen:
            continue
        seen.add(c["id"])
        rif = c.get("required_if_exists")
        if rif and not os.path.exists(os.path.join(repo, rif)):
            results.append(CheckRun(c["id"], [], None, 0.0, "", True, skipped=f"{rif} not present"))
            continue
        argv = expand_argv(c["argv"], cfg, repo)
        log = os.path.join(log_dir, f"check-{c['id']}.log")
        t0 = time.monotonic()
        code, output = runner(argv, repo, int(c.get("timeout_s", 900)))
        dt = time.monotonic() - t0
        with open(log, "w", encoding="utf-8", newline="\n") as f:
            f.write(redact(output))
        fail_markers = c.get("fail_on_output", [])
        bad = [m for m in fail_markers if m in output]
        results.append(CheckRun(c["id"], argv, code, dt, log, code == 0 and not bad,
                                skipped="" if not bad else f"output contained {bad}"))
    return results


def _default_runner(argv: list[str], cwd: str, timeout: int) -> tuple[int | None, str]:
    try:
        p = subprocess.run(argv, cwd=cwd, capture_output=True, text=True, encoding="utf-8", errors="replace",
                           timeout=timeout, creationflags=0x08000000 if os.name == "nt" else 0)
        return p.returncode, (p.stdout or "") + "\n--- stderr ---\n" + (p.stderr or "")
    except subprocess.TimeoutExpired as e:
        return None, f"TIMEOUT after {timeout}s\n{e.stdout or ''}"
    except OSError as e:
        return None, f"OSError: {e}"
