"""Configuration loading, validation and repository path layout."""
from __future__ import annotations

import glob
import os
import re
from dataclasses import dataclass
from typing import Any

from .util import parse_iso, read_json, sha256_file

MODEL_CLASSES = ("F0", "F1", "F2", "O", "S", "H")
FABLE_CLASSES = ("F0", "F1", "F2")
EFFORTS = ("low", "medium", "high", "xhigh", "max")
DEFERRABLE_KINDS = frozenset({"deferrable"})


class ConfigError(ValueError):
    pass


@dataclass
class Paths:
    repo: str

    @property
    def autonomy(self) -> str:
        return os.path.join(self.repo, "development", "autonomy")

    @property
    def runtime(self) -> str:
        return os.path.join(self.autonomy, "runtime")

    def a(self, *parts: str) -> str:
        return os.path.join(self.autonomy, *parts)

    def r(self, *parts: str) -> str:
        return os.path.join(self.runtime, *parts)

    @property
    def config(self) -> str:
        return self.a("config.json")

    @property
    def tasks(self) -> str:
        return self.a("tasks.json")

    @property
    def state(self) -> str:
        return self.a("state.json")  # gitignored runtime state (spec path)

    @property
    def lock(self) -> str:
        return self.r("supervisor.lock")

    @property
    def stop_file(self) -> str:
        return self.r("STOP")

    @property
    def arm(self) -> str:
        return self.r("arm.json")

    @property
    def run_log(self) -> str:
        return self.a("RUN_LOG.jsonl")

    @property
    def supervisor_log(self) -> str:
        return self.r("supervisor.log")

    @property
    def workers(self) -> str:
        return self.r("workers")

    @property
    def records(self) -> str:
        return self.r("records")  # test/smoke/backup records bound to code hashes


def version_tuple(v: str) -> tuple[int, ...]:
    return tuple(int(x) for x in re.findall(r"\d+", v)[:4])


def resolve_claude(cfg: dict) -> tuple[str, str]:
    """Newest installed claude.exe matching claude_glob with version >= claude_min_version."""
    candidates = []
    for p in glob.glob(cfg["tools"]["claude_glob"]):
        m = re.search(r"claude-code-(\d+\.\d+\.\d+)", p.replace("\\", "/"))
        if m and os.path.isfile(p):
            candidates.append((version_tuple(m.group(1)), m.group(1), p))
    if not candidates:
        raise ConfigError("no Claude Code binary found for tools.claude_glob")
    candidates.sort()
    _vt, ver, path = candidates[-1]
    if version_tuple(ver) < version_tuple(cfg["tools"]["claude_min_version"]):
        raise ConfigError(f"Claude Code {ver} is older than required {cfg['tools']['claude_min_version']}")
    return path, ver


def expand_argv(argv: list[str], cfg: dict, repo: str) -> list[str]:
    subs = {"{repo}": repo, "{godot}": cfg["tools"].get("godot", ""), "{blender}": cfg["tools"].get("blender", ""),
            "{python}": cfg["tools"].get("python", "")}
    out = []
    for a in argv:
        for k, v in subs.items():
            a = a.replace(k, v)
        out.append(a)
    return out


def load_config(path: str) -> dict:
    cfg = read_json(path)
    if cfg is None:
        raise ConfigError(f"missing config: {path}")
    # Paths are stored with %USERPROFILE% / %APPDATA% / %LOCALAPPDATA% so no personal path is committed.
    cfg["repo_root"] = os.path.expandvars(cfg.get("repo_root", ""))
    for k, v in list((cfg.get("tools") or {}).items()):
        if isinstance(v, str):
            cfg["tools"][k] = os.path.expandvars(v)
    validate_config(cfg)
    return cfg


def config_hash(path: str) -> str:
    return sha256_file(path)


def validate_config(cfg: dict[str, Any], check_paths: bool = False) -> None:
    def need(obj: dict, key: str, typ, where: str):
        if key not in obj or not isinstance(obj[key], typ):
            raise ConfigError(f"config {where}.{key} missing or wrong type")
        return obj[key]

    if cfg.get("schema") != 1:
        raise ConfigError("unsupported config schema")
    need(cfg, "repo_root", str, "")
    exp = need(cfg, "expiry", str, "")
    try:
        parse_iso(exp)
    except ValueError as e:
        raise ConfigError(f"expiry must be ISO-8601 with timezone: {e}")
    g = need(cfg, "git", dict, "")
    for k in ("remote", "remote_url", "green_branch", "wip_branch"):
        need(g, k, str, "git")
    forbidden = need(g, "forbidden_refs", list, "git")
    for br in (g["green_branch"], g["wip_branch"]):
        if br in ("main", "master") or any(re.fullmatch(f.replace("*", ".*"), br) for f in forbidden):
            raise ConfigError(f"branch {br} is a forbidden/protected ref")
    if g["green_branch"] == g["wip_branch"]:
        raise ConfigError("green and WIP branches must differ")
    for k in ("backup_interval_s", "max_backup_lag_s", "max_file_mb"):
        need(g, k, (int, float), "git")
    models = need(cfg, "models", dict, "")
    for cls in MODEL_CLASSES:
        m = need(models, cls, dict, "models")
        need(m, "model", str, f"models.{cls}")
        if m.get("effort") not in EFFORTS:
            raise ConfigError(f"models.{cls}.effort invalid")
        fb = m.get("fallback")
        if fb is not None:  # owner-approved fallback while the class model's own usage scope is capped (D-028)
            if not isinstance(fb, dict) or not isinstance(fb.get("model"), str) or fb.get("effort") not in EFFORTS:
                raise ConfigError(f"models.{cls}.fallback needs a model and a valid effort")
            if fb["model"] == m["model"]:
                raise ConfigError(f"models.{cls}.fallback must name a different model")
    for cls in FABLE_CLASSES:
        if not models[cls]["model"].startswith("claude-fable-5-2") or models[cls]["effort"] != "max":
            raise ConfigError(f"{cls} must be pinned to claude-fable-5-2 at max effort")
        fb = models[cls].get("fallback")
        if fb is not None and fb["effort"] != "max":
            raise ConfigError(f"{cls} fallback must run at max effort")
    dk = cfg.get("defer_blocker_kinds", [])
    if not isinstance(dk, list) or any(k not in DEFERRABLE_KINDS for k in dk):
        # Owner decision D-030: only an internal measured gap may be deferred; permission, external, scope and
        # spec-conflict blockers always stop the work that depends on them.
        raise ConfigError(f"defer_blocker_kinds may only list {sorted(DEFERRABLE_KINDS)}")
    c = need(cfg, "context", dict, "")
    if not (0 < c["handover_pct"] < c["rotate_pct"] < c["stop_pct"] < c["kill_pct"] <= 100):
        raise ConfigError("context thresholds must be increasing")
    need(cfg, "worker", dict, "")
    need(cfg, "usage", dict, "")
    need(cfg, "transient", dict, "")
    need(cfg, "limits", dict, "")
    need(cfg, "checks", list, "")
    need(cfg, "protected_paths", list, "")
    perms = need(cfg, "permissions", dict, "")
    for k in ("bash_allow", "deny"):
        need(perms, k, list, "permissions")
    for rule in perms["bash_allow"]:
        if rule.strip() in ("Bash", "Bash(*)", "Bash(**)"):
            raise ConfigError("blanket Bash approval is not allowed")
    need(cfg, "phases", list, "")
    if check_paths:
        if not os.path.isdir(cfg["repo_root"]):
            raise ConfigError("repo_root does not exist")
        for key in ("python", "godot"):
            if not os.path.isfile(cfg["tools"][key]):
                raise ConfigError(f"tools.{key} not found: {cfg['tools'][key]}")
