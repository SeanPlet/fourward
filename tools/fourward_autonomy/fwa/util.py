"""Small shared helpers: time, atomic JSON, hashing, globbing and redaction."""
from __future__ import annotations

import datetime as dt
import hashlib
import json
import os
import re
import tempfile
import time
from typing import Any, Iterable

UTC = dt.timezone.utc


# ----------------------------------------------------------------------------- time
def utcnow() -> dt.datetime:
    return dt.datetime.now(UTC)


def iso(t: dt.datetime | None) -> str | None:
    if t is None:
        return None
    return t.astimezone(UTC).isoformat(timespec="seconds").replace("+00:00", "Z")


def parse_iso(s: str | None) -> dt.datetime | None:
    if not s:
        return None
    t = dt.datetime.fromisoformat(s.replace("Z", "+00:00"))
    if t.tzinfo is None:
        raise ValueError(f"timestamp without timezone: {s!r}")
    return t.astimezone(UTC)


def from_epoch(seconds: float | int | None) -> dt.datetime | None:
    if seconds is None:
        return None
    try:
        return dt.datetime.fromtimestamp(float(seconds), UTC)
    except (TypeError, ValueError, OverflowError, OSError):
        return None


def local_str(t: dt.datetime | None, offset_hours: float = 2.0, label: str = "SAST") -> str:
    if t is None:
        return "-"
    tz = dt.timezone(dt.timedelta(hours=offset_hours))
    return t.astimezone(tz).strftime("%Y-%m-%d %H:%M:%S ") + label


# ----------------------------------------------------------------------------- files
def ensure_dir(path: str) -> None:
    os.makedirs(path, exist_ok=True)


def atomic_write_text(path: str, text: str) -> None:
    """Write via temp file + fsync + os.replace (atomic on the same volume)."""
    d = os.path.dirname(os.path.abspath(path))
    ensure_dir(d)
    fd, tmp = tempfile.mkstemp(dir=d, prefix=".tmp-", suffix=".part")
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
            f.flush()
            os.fsync(f.fileno())
        last_err: Exception | None = None
        for i in range(40):  # Windows: a reader may briefly hold the target open
            try:
                os.replace(tmp, path)
                return
            except PermissionError as e:
                last_err = e
                time.sleep(0.05 * (i + 1))
        raise last_err  # type: ignore[misc]
    finally:
        if os.path.exists(tmp):
            try:
                os.remove(tmp)
            except OSError:
                pass


def dumps(obj: Any) -> str:
    return json.dumps(obj, indent=2, ensure_ascii=False) + "\n"


def atomic_write_json(path: str, obj: Any, keep_backup: bool = False) -> None:
    if keep_backup and os.path.exists(path):
        try:
            with open(path, "r", encoding="utf-8") as f:
                current = f.read()
            json.loads(current)  # only back up a parseable (last good) version
            atomic_write_text(path + ".bak", current)
        except (OSError, ValueError):
            pass
    atomic_write_text(path, dumps(obj))


def read_json(path: str, default: Any = None) -> Any:
    try:
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f)
    except FileNotFoundError:
        return default


def read_json_with_backup(path: str, default: Any = None) -> tuple[Any, str]:
    """Return (data, source) where source is 'main', 'backup' or 'default'."""
    for candidate, label in ((path, "main"), (path + ".bak", "backup")):
        if os.path.exists(candidate):
            try:
                with open(candidate, "r", encoding="utf-8") as f:
                    return json.load(f), label
            except (ValueError, OSError):
                continue
    return default, "default"


def append_jsonl(path: str, obj: Any, max_bytes: int | None = None) -> None:
    ensure_dir(os.path.dirname(os.path.abspath(path)))
    line = json.dumps(obj, ensure_ascii=False) + "\n"
    if max_bytes is not None and os.path.exists(path) and os.path.getsize(path) + len(line) > max_bytes:
        rotated = path + ".1"
        if os.path.exists(rotated):
            os.remove(rotated)
        os.replace(path, rotated)
    with open(path, "a", encoding="utf-8", newline="\n") as f:
        f.write(line)
        f.flush()
        os.fsync(f.fileno())


def read_text(path: str, default: str = "") -> str:
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as f:
            return f.read()
    except FileNotFoundError:
        return default


def sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def sha256_text(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def hash_tree(root: str, rel_dir: str) -> dict[str, str]:
    """sha256 of every file below root/rel_dir, keyed by repo-relative posix path."""
    out: dict[str, str] = {}
    base = os.path.join(root, rel_dir)
    for dirpath, dirnames, filenames in os.walk(base):
        dirnames[:] = sorted(d for d in dirnames if d not in ("__pycache__",))
        for name in sorted(filenames):
            if name.endswith(".pyc"):
                continue
            full = os.path.join(dirpath, name)
            rel = os.path.relpath(full, root).replace("\\", "/")
            out[rel] = sha256_file(full)
    return out


def combined_hash(mapping: dict[str, str]) -> str:
    return sha256_text("\n".join(f"{k}={mapping[k]}" for k in sorted(mapping)))


def dir_size_bytes(path: str) -> int:
    total = 0
    for dirpath, _d, filenames in os.walk(path):
        for n in filenames:
            try:
                total += os.path.getsize(os.path.join(dirpath, n))
            except OSError:
                pass
    return total


# ----------------------------------------------------------------------------- globs
_glob_cache: dict[str, re.Pattern[str]] = {}


def glob_to_regex(pattern: str) -> re.Pattern[str]:
    """Repo-relative glob: '**' crosses directories, '*' and '?' do not. Case-insensitive."""
    if pattern in _glob_cache:
        return _glob_cache[pattern]
    p = norm_rel(pattern)
    i, out = 0, ["^"]
    while i < len(p):
        c = p[i]
        if p.startswith("**/", i):
            out.append("(?:.*/)?")
            i += 3
        elif p.startswith("**", i):
            out.append(".*")
            i += 2
        elif c == "*":
            out.append("[^/]*")
            i += 1
        elif c == "?":
            out.append("[^/]")
            i += 1
        else:
            out.append(re.escape(c))
            i += 1
    out.append("$")
    rx = re.compile("".join(out), re.IGNORECASE)
    _glob_cache[pattern] = rx
    return rx


def norm_rel(path: str) -> str:
    p = path.replace("\\", "/")
    while p.startswith("./"):
        p = p[2:]
    return p


def matches_any(path: str, patterns: Iterable[str]) -> bool:
    rel = norm_rel(path)
    return any(glob_to_regex(norm_rel(p)).match(rel) for p in patterns)


def is_safe_rel_path(path: str) -> bool:
    rel = norm_rel(path)
    if not rel or rel.startswith("/") or re.match(r"^[A-Za-z]:", rel):
        return False
    return ".." not in rel.split("/")


# ----------------------------------------------------------------------------- redaction
_HOME = os.path.expanduser("~")
_TOKEN_PATTERNS = [
    re.compile(r"sk-ant-[A-Za-z0-9_\-]{10,}"),
    re.compile(r"gh[pousr]_[A-Za-z0-9]{20,}"),
    re.compile(r"github_pat_[A-Za-z0-9_]{20,}"),
    re.compile(r"AKIA[0-9A-Z]{16}"),
    re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----"),
    re.compile(r"(?i)(?:authorization|bearer)\s*[:=]\s*[A-Za-z0-9._\-]{20,}"),
    re.compile(r"(?i)CLAUDE_CODE_OAUTH_TOKEN\s*=\s*\S+"),
]


def redact(text: str, secrets: Iterable[str] = ()) -> str:
    for s in secrets:
        if s and len(s) >= 6:
            text = text.replace(s, "<redacted-secret>")
    for rx in _TOKEN_PATTERNS:
        text = rx.sub("<redacted-token>", text)
    for variant in {_HOME, _HOME.replace("\\", "/"), _HOME.replace("\\", "\\\\")}:
        if variant and len(variant) > 3:
            text = re.sub(re.escape(variant), "~", text, flags=re.IGNORECASE)
    return text


def secret_hits(text: str, secrets: Iterable[str] = ()) -> list[str]:
    hits = []
    for s in secrets:
        if s and len(s) >= 6 and s in text:
            hits.append("exact-secret")
    for rx in _TOKEN_PATTERNS:
        if rx.search(text):
            hits.append(rx.pattern[:40])
    return hits
