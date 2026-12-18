"""Command-line entry: preflight, test, smoke, backup-smoke, token-*, arm, run, status, stop, resume, dry-run."""
from __future__ import annotations

import argparse
import copy
import datetime as dt
import csv
import getpass
import json
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import time
import uuid

from . import VERSION, dpapi, proc, report
from .clock import RealClock
from .config import ConfigError, Paths, load_config, resolve_claude, validate_config
from .gitops import Git, GitError
from .lock import SupervisorLock
from .supervisor import LEDGER_GLOBS, Supervisor
from . import checks as chk
from .util import (atomic_write_json, combined_hash, hash_tree, iso, local_str, matches_any, parse_iso, read_json, redact,
                   sha256_file, utcnow)
from .worker import ClaudeProcess, sanitized_env

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # tools/fourward_autonomy
REPO = os.path.dirname(os.path.dirname(HERE))


# ============================================================================ probes
class RealProbes:
    def __init__(self, cfg: dict):
        self.cfg = cfg
        self._auth_cache: tuple[float, tuple[bool, str], dict] | None = None
        self._godot_cache: tuple[float, str] | None = None
        self.email: str | None = None

    def claude(self):
        return resolve_claude(self.cfg)

    def auth_status(self, token: str | None) -> dict:
        path, _v = resolve_claude(self.cfg)
        env = sanitized_env()
        if token:
            env["CLAUDE_CODE_OAUTH_TOKEN"] = token
        p = subprocess.run([path, "auth", "status"], capture_output=True, text=True, encoding="utf-8",
                           errors="replace", env=env, timeout=60, creationflags=proc.popen_flags())
        try:
            return json.loads(p.stdout)
        except ValueError:
            return {"loggedIn": False, "error": (p.stdout + p.stderr).strip()[:300]}

    def auth(self, token: str | None):
        now = time.monotonic()
        if self._auth_cache and now - self._auth_cache[0] < 1800:
            return self._auth_cache[1]
        d = self.auth_status(token)
        self.email = d.get("email") or self.email
        method = str(d.get("authMethod") or "")
        # subscription login (claude.ai) or the setup-token OAuth token; never an API key / third-party provider
        ok = bool(d.get("loggedIn")) and "api" not in method.lower() and method != "" \
            and d.get("apiProvider", "firstParty") == "firstParty"
        detail = f"loggedIn={d.get('loggedIn')} authMethod={d.get('authMethod')} provider={d.get('apiProvider')}"
        if ok and d.get("loginExpiresAt") and not token:
            exp = parse_iso(d["loginExpiresAt"])
            if exp and exp < utcnow() + dt.timedelta(hours=2):
                ok, detail = False, f"stored login expires {d['loginExpiresAt']}"
        self._auth_cache = (now, (ok, detail), d)
        return ok, detail

    def godot_version(self) -> str:
        now = time.monotonic()
        if self._godot_cache and now - self._godot_cache[0] < 3600:
            return self._godot_cache[1]
        p = subprocess.run([self.cfg["tools"]["godot"], "--version"], capture_output=True, text=True, timeout=60,
                           creationflags=proc.popen_flags())
        v = (p.stdout or "").strip().splitlines()[-1] if p.stdout.strip() else "unknown"
        self._godot_cache = (now, v)
        return v

    def free_disk_gb(self, path: str) -> float:
        return proc.free_disk_gb(path)

    def network_ok(self) -> bool:
        try:
            socket.create_connection(("api.anthropic.com", 443), timeout=8).close()
            return True
        except OSError:
            return False


def real_worker_factory(cfg):
    max_bytes = int(cfg["limits"]["max_stream_mb"]) * 1024 * 1024

    def factory(inv, task, run_dir, model, effort):
        return ClaudeProcess(inv, run_dir, max_bytes)
    return factory


def make_supervisor(paths: Paths, cfg: dict, require_arm: bool = True, **kw) -> Supervisor:
    clock = RealClock()
    git = Git(paths.repo, cfg["git"], paths.r("git"))
    probes = kw.pop("probes", None) or RealProbes(cfg)
    token = kw.pop("oauth_token", "auto")
    if token == "auto":
        token = dpapi.load_token() if cfg.get("auth", {}).get("mode") == "oauth_token" else None
    extra = []
    try:
        probes.auth(token)
        if getattr(probes, "email", None):
            extra.append(probes.email)
    except Exception:  # noqa: BLE001
        pass
    return Supervisor(paths, cfg, clock, git=git, worker_factory=kw.pop("worker_factory", None) or real_worker_factory(cfg),
                      probes=probes, oauth_token=token, require_arm=require_arm, extra_secrets=extra, **kw)


# ============================================================================ helpers
def paths_and_cfg() -> tuple[Paths, dict]:
    paths = Paths(REPO)
    cfg = load_config(paths.config)
    if os.path.normcase(os.path.abspath(cfg["repo_root"])) != os.path.normcase(os.path.abspath(REPO)):
        raise ConfigError(f"config repo_root {cfg['repo_root']} != this checkout {REPO}")
    return paths, cfg


def code_hash() -> str:
    h = {}
    for rel in ("tools/fourward_autonomy", "tools/dev", "development/autonomy/schemas"):
        if os.path.isdir(os.path.join(REPO, rel)):
            h.update(hash_tree(REPO, rel))
    if os.path.exists(os.path.join(REPO, "CLAUDE.md")):
        h["CLAUDE.md"] = sha256_file(os.path.join(REPO, "CLAUDE.md"))
    return combined_hash(h)


def record(paths: Paths, name: str, data: dict) -> str:
    os.makedirs(paths.records, exist_ok=True)
    path = os.path.join(paths.records, f"{name}.json")
    atomic_write_json(path, data)
    return path


def say(msg: str = "") -> None:
    print(msg, flush=True)


# ============================================================================ commands
def cmd_status(args) -> int:
    paths, cfg = paths_and_cfg()
    if args.json:
        say(json.dumps(report.status_dict(paths, cfg, utcnow()), indent=2, default=str))
    else:
        say(report.status_text(paths, cfg, utcnow()))
    return 0


def cmd_test(args) -> int:
    import unittest
    paths, _cfg = paths_and_cfg()
    os.environ["FOURWARD_MOCK_ONLY"] = "1"
    tests_dir = os.path.join(HERE, "tests")
    if tests_dir not in sys.path:
        sys.path.insert(0, tests_dir)
    suite = unittest.defaultTestLoader.discover(tests_dir, pattern=args.pattern or "test_*.py", top_level_dir=tests_dir)
    stream = _Tee()
    runner = unittest.TextTestRunner(stream=stream, verbosity=2)
    t0 = time.time()
    result = runner.run(suite)
    out = stream.getvalue()
    rec = {"at": iso(utcnow()), "code_hash": code_hash(), "tests_run": result.testsRun,
           "failures": len(result.failures), "errors": len(result.errors), "skipped": len(result.skipped),
           "ok": result.wasSuccessful(), "seconds": round(time.time() - t0, 1), "pattern": args.pattern or "test_*.py"}
    if not args.pattern:
        record(paths, "mock_tests", rec)
        ev = os.path.join(paths.autonomy, "evidence", "00A-supervisor")
        os.makedirs(ev, exist_ok=True)
        with open(os.path.join(ev, "mock_tests.txt"), "w", encoding="utf-8", newline="\n") as f:
            f.write(redact(out))
            f.write("\n" + json.dumps(rec, indent=2) + "\n")
    say(json.dumps(rec, indent=2))
    return 0 if result.wasSuccessful() else 1


class _Tee:
    def __init__(self):
        self.parts = []

    def write(self, s):
        self.parts.append(s)
        sys.stdout.write(s)

    def flush(self):
        sys.stdout.flush()

    def getvalue(self):
        return "".join(self.parts)


def export_templates_dir(cfg: dict) -> str:
    """Where the configured engine looks for its templates: editor_data/ beside a self-contained binary (._sc_ or
    _sc_ file), else %APPDATA%/Godot. Version folder = '<major>.<minor>[.<patch>].<status>' of the pinned build."""
    exe = cfg["tools"]["godot"]
    here = os.path.dirname(exe)
    sc = any(os.path.exists(os.path.join(here, n)) for n in ("._sc_", "_sc_"))
    base = os.path.join(here, "editor_data") if sc else os.path.join(os.environ.get("APPDATA", ""), "Godot")
    parts = str(cfg["tools"].get("godot_expected_version", "")).split(".")
    ver = ".".join(parts[:2] if len(parts) > 2 and parts[2] in ("stable", "dev", "beta", "rc") else parts[:3]) \
        if parts else ""
    status = next((p for p in parts if p in ("stable", "dev", "beta", "rc") or p.startswith(("dev", "beta", "rc"))),
                  "stable")
    return os.path.join(base, "export_templates", f"{ver}.{status}")


def unexplained_progress(repo: str, state: dict, dirty) -> list[str]:
    """For a keep-progress re-arm: dirty paths NOT explained by the stopped mission's own record.

    The supervisor refreshes state['expected_dirty'] (path -> sha) after every session, so an in-progress task's
    partial files match it exactly. Ledger files (rewritten by the supervisor itself) and paths it already excluded
    as owner changes are ignored. Anything else (including uncommitted controller edits) is unexplained."""
    exp = state.get("expected_dirty") or {}
    cur = chk.file_states(repo, list(dirty))
    excluded = set(state.get("excluded_paths") or [])
    return [p for p in chk.attribute_changes(exp, cur)
            if p not in excluded and not matches_any(p, LEDGER_GLOBS)]


def cmd_preflight(args) -> int:
    paths, cfg = paths_and_cfg()
    probes = RealProbes(cfg)
    checks = []

    def add(name, ok, detail, blocking=True):
        checks.append({"check": name, "ok": bool(ok), "blocking": blocking, "detail": detail})

    try:
        validate_config(cfg, check_paths=True)
        add("config", True, "valid")
    except ConfigError as e:
        add("config", False, str(e))
    try:
        path, ver = probes.claude()
        add("claude_cli", True, f"{ver} at {path}")
    except ConfigError as e:
        add("claude_cli", False, str(e))
    token = dpapi.load_token() if cfg.get("auth", {}).get("mode") == "oauth_token" else None
    if cfg.get("auth", {}).get("mode") == "oauth_token":
        add("oauth_token_stored", token is not None, dpapi.token_path() if token else "run: fourward token-store")
    ok, detail = probes.auth(token)
    st = probes._auth_cache[2] if probes._auth_cache else {}
    add("auth", ok, detail + (f"; subscriptionType={st.get('subscriptionType')}; loginExpiresAt={st.get('loginExpiresAt')}"))
    for var in ("ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN", "ANTHROPIC_BASE_URL"):
        add(f"env_{var}", var not in os.environ, "absent" if var not in os.environ else "present (stripped from workers)", blocking=False)
    gv = probes.godot_version()
    add("godot", gv == cfg["tools"]["godot_expected_version"], gv)
    add("blender", os.path.isfile(cfg["tools"].get("blender", "")), cfg["tools"].get("blender"), blocking=False)
    tmpl = export_templates_dir(cfg)
    has_tmpl = os.path.isfile(os.path.join(tmpl, "version.txt")) and any(
        n.startswith("windows_release_x86_64") for n in os.listdir(tmpl))
    add("godot_export_templates", has_tmpl, tmpl if has_tmpl else "not installed: exported-build benchmarks will be BLOCKED", blocking=False)
    gb = proc.free_disk_gb(REPO)
    add("disk", gb >= cfg["limits"]["min_free_disk_gb"], f"{gb:.1f} GB free")
    git = Git(REPO, cfg["git"], paths.r("git"))
    try:
        add("git_branch", git.branch() == cfg["git"]["green_branch"], git.branch())
        add("git_remote_url", git.remote_url() == cfg["git"]["remote_url"], git.remote_url())
        dirty = git.dirty()
        if getattr(args, "keep_progress", False):
            st = read_json(paths.state, default=None) or {}
            bad = unexplained_progress(REPO, st, dirty)
            add("git_clean", not bad, f"only the stopped mission's own in-progress work ({len(dirty)} paths)" if not bad
                else f"{len(bad)} changes not recorded by the stopped mission: {sorted(bad)[:5]}")
        else:
            add("git_clean", not dirty, "clean" if not dirty else f"{len(dirty)} uncommitted paths: {sorted(dirty)[:5]}")
        add("git_push_default", git.out("config", "--get", "push.default") == "nothing", "push.default=nothing")
        hook = os.path.join(REPO, ".git", "hooks", "pre-push")
        add("git_pre_push_guard", os.path.exists(hook) and "fourward pre-push guard" in open(hook, encoding="utf-8").read(), hook)
        for br in (cfg["git"]["green_branch"], cfg["git"]["wip_branch"]):
            try:
                add(f"remote_{br}", True, str(git.remote_sha(br)), blocking=False)
            except GitError as e:
                add(f"remote_{br}", False, f"{e.kind}: {e.detail}")
    except GitError as e:
        add("git", False, str(e))
    godot_running = _process_running(os.path.basename(cfg["tools"]["godot"]))
    add("godot_editor_closed", not godot_running, "running: close the editor before arming" if godot_running else "not running")
    for name, label in (("mock_tests", "mock fault tests"), ("smoke", "real worker smoke"), ("backup_smoke", "real push+restore")):
        r = read_json(os.path.join(paths.records, f"{name}.json"), default=None)
        okr = bool(r and r.get("ok"))
        if name == "mock_tests" and okr:
            okr = r.get("code_hash") == code_hash()
            detail = f"{r.get('tests_run')} tests at {r.get('at')}" + ("" if okr else " (code changed since: re-run)")
        else:
            detail = (r or {}).get("at", "not run")
        add(name, okr, f"{label}: {detail}")
    sm = read_json(os.path.join(paths.records, "smoke.json"), default={}) or {}
    rl = sm.get("rate_limit") or {}
    add("billing_overage_rejected", rl.get("overageStatus") == "rejected" and rl.get("isUsingOverage") is False,
        f"overageStatus={rl.get('overageStatus')} isUsingOverage={rl.get('isUsingOverage')} "
        f"reason={rl.get('overageDisabledReason')}")
    out = {"at": iso(utcnow()), "supervisor_version": VERSION, "code_hash": code_hash(), "checks": checks}
    record(paths, "preflight", out)
    for c in checks:
        say(f"[{'PASS' if c['ok'] else ('FAIL' if c['blocking'] else 'WARN')}] {c['check']}: {c['detail']}")
    blocking = [c for c in checks if c["blocking"] and not c["ok"]]
    say(f"\npreflight: {'READY TO ARM' if not blocking else str(len(blocking)) + ' blocking item(s)'}")
    return 0 if not blocking else 1


def _process_running(image: str) -> bool:
    """True if a process with exactly this image name runs. CSV output: the table form truncates names to 25 chars."""
    p = subprocess.run(["tasklist", "/FI", f"IMAGENAME eq {image}", "/FO", "CSV", "/NH"], capture_output=True,
                       text=True, errors="replace", creationflags=proc.popen_flags())
    names = [row[0] for row in csv.reader((p.stdout or "").splitlines()) if row]
    return any(n.lower() == image.lower() for n in names)


def cmd_token_store(args) -> int:
    say("Paste the token printed by `claude setup-token` (input hidden), then press Enter:")
    tok = getpass.getpass("token: ")
    path = dpapi.store_token(tok)
    paths, cfg = paths_and_cfg()
    ok, detail = RealProbes(cfg).auth(tok)
    say(f"stored DPAPI-encrypted at {path}; auth check with token: {'OK' if ok else 'FAILED'} ({detail})")
    return 0 if ok else 1


def cmd_token_remove(args) -> int:
    say("removed" if dpapi.remove_token() else "no stored token")
    return 0


def cmd_dry_run(args) -> int:
    paths, cfg = paths_and_cfg()
    sup = make_supervisor(paths, cfg, require_arm=False, oauth_token=None)
    now = sup.clock.now()
    el = sup.tasks.eligible(now, cfg["phases"])
    if not el:
        say("no eligible task")
        return 0
    t = el[0]
    model, effort = sup.model_for(t)
    say(f"next task: {t['id']} ({t['kind']}, class {t['class']}) -> {model} / {effort}")
    say(f"usage gate: {sup.usage_gate(t)}")
    sup.claude_path, sup.claude_version = resolve_claude(cfg)
    from .worker import build_invocation
    from . import prompts
    allow, deny = sup.permission_rules(t)
    tmp = tempfile.mkdtemp(prefix="fourward-dry-")
    inv = build_invocation(cfg=cfg, repo=REPO, run_dir=tmp, claude_path=sup.claude_path, model=model, effort=effort,
                           session_id=str(uuid.uuid4()), task_id=t["id"],
                           tools=cfg["permissions"]["tools_reviewer" if t["kind"] in ("review", "gate") else "tools_builder"],
                           allow=allow, deny=deny, schema=sup.worker_schema, role_text=prompts.role_for(t),
                           budget_usd=float(cfg["budget_guard_usd"][sup.family(t)]), oauth_token=None)
    shown = [a if len(a) < 200 else a[:120] + f"...<{len(a)} chars>" for a in inv.argv]
    say("argv: " + json.dumps(shown, indent=1))
    say("env keys: " + ", ".join(sorted(inv.env)))
    say(f"settings: {inv.settings_path}")
    ctx = sup.prompt_context(t, model, effort)
    ctx.setdefault("reviewed_sha", "<snapshot>")
    ctx.setdefault("reviewed_task_id", t.get("review_of") or t["id"])
    say("\n--- prompt preview ---\n" + prompts.task_prompt(t, ctx)[:3000])
    return 0


def cmd_arm(args) -> int:
    paths, cfg = paths_and_cfg()
    until = parse_iso(args.until)
    if until != parse_iso(cfg["expiry"]):
        say(f"--until {iso(until)} does not match config expiry {cfg['expiry']}; edit config.json deliberately first")
        return 2
    if until <= utcnow():
        say("expiry is in the past")
        return 2
    if until - utcnow() > dt.timedelta(days=60):
        say("expiry more than 60 days away is not allowed")
        return 2
    if not args.confirm_billing:
        say("--confirm-billing is required: confirm claude.ai Settings > Usage shows extra usage OFF and no "
            "usage-credit balance/auto-reload, and that the /model picker does not mark Fable 'Requires usage credits'.")
        return 2
    if args.confirm_remote != cfg["git"]["remote_url"]:
        say(f"--confirm-remote must equal the approved remote {cfg['git']['remote_url']}")
        return 2
    lk = SupervisorLock.peek(paths.lock)
    if lk and proc.is_same_process_alive(lk.get("pid"), lk.get("create_time")):
        say(f"a supervisor is already running (pid {lk.get('pid')})")
        return 2
    old_arm = read_json(paths.arm, default=None) or {}
    if args.keep_progress:
        st0 = read_json(paths.state, default=None) or {}
        if not old_arm or st0.get("mission_status") not in ("STOPPED", "BLOCKED", "WAITING_USAGE", "RETRY_WAIT", "ARMED"):
            say("--keep-progress continues a stopped mission: stop it first (status must be STOPPED)")
            return 2
    git = Git(REPO, cfg["git"], paths.r("git"))
    git.install_pre_push_hook()
    rc = cmd_preflight(args)
    if rc != 0 and not args.force_warnings:
        say("arming refused: fix the blocking preflight items above")
        return 1
    hashes = Supervisor.integrity_hashes(_HashOnly(paths))
    arm = {"status": "armed", "arm_id": uuid.uuid4().hex[:12], "armed_at": iso(utcnow()), "expiry": iso(until),
           "expiry_local": local_str(until), "remote": cfg["git"]["remote_url"],
           "branches": [cfg["git"]["green_branch"], cfg["git"]["wip_branch"]], **hashes,
           "owner_confirmed": {"billing": True, "remote": args.confirm_remote}}
    if args.keep_progress:
        arm["keep_progress"] = True
        arm["previous_arm"] = {k: old_arm.get(k) for k in ("arm_id", "armed_at", "status", "code_sha", "config_sha")}
    atomic_write_json(paths.arm, arm)
    if os.path.exists(paths.stop_file):
        os.remove(paths.stop_file)
    st = read_json(paths.state, default=None) or {}
    if not args.keep_progress:  # a fresh mission starts from a clean tree; a continued one keeps its record
        st["expected_dirty"] = {}
    st["mission_status"] = "ARMED"
    atomic_write_json(paths.state, st)
    say(f"ARMED until {local_str(until)} (arm id {arm['arm_id']}). Starting supervisor in this window; "
        "leave it open. Stop with: tools\\fourward_autonomy\\fourward.cmd stop")
    if args.no_start:
        return 0
    return _run_loop(paths, cfg)


class _HashOnly:
    def __init__(self, paths):
        self.p = paths


def _run_loop(paths, cfg) -> int:
    sup = make_supervisor(paths, cfg)
    status = sup.run()
    say(f"supervisor exited: {status}")
    return 0 if status in ("COMPLETE", "STOPPED", "EXPIRED") else 1


def cmd_run(args) -> int:
    paths, cfg = paths_and_cfg()
    arm = read_json(paths.arm, default={}) or {}
    if args.autostart:
        if arm.get("status") != "armed" or parse_iso(arm.get("expiry")) is None or parse_iso(arm["expiry"]) <= utcnow() \
                or os.path.exists(paths.stop_file):
            say("autostart: mission not armed / expired / stopped - nothing to do")
            return 0
        lk = SupervisorLock.peek(paths.lock)
        if lk and proc.is_same_process_alive(lk.get("pid"), lk.get("create_time")):
            say("autostart: supervisor already running")
            return 0
    return _run_loop(paths, cfg)


def cmd_stop(args) -> int:
    paths, cfg = paths_and_cfg()
    os.makedirs(paths.runtime, exist_ok=True)
    with open(paths.stop_file, "w", encoding="utf-8") as f:
        json.dump({"requested_at": iso(utcnow()), "reason": args.reason or "owner stop"}, f)
    lk = SupervisorLock.peek(paths.lock)
    running = bool(lk and proc.is_same_process_alive(lk.get("pid"), lk.get("create_time")))
    if not running:
        arm = read_json(paths.arm, default={}) or {}
        if arm:
            arm["status"] = "stopped"
            arm["ended_at"] = iso(utcnow())
            atomic_write_json(paths.arm, arm)
    say("stop requested: " + ("the running supervisor will checkpoint the worker and exit (allow a few minutes)"
                              if running else "no supervisor running; mission marked stopped"))
    return 0


def cmd_resume(args) -> int:
    paths, cfg = paths_and_cfg()
    arm = read_json(paths.arm, default=None)
    if not arm:
        say("never armed: use arm")
        return 2
    if parse_iso(arm["expiry"]) <= utcnow():
        say("mission expired; re-arm with a new end date (edit config.json expiry, then arm)")
        return 2
    hashes = Supervisor.integrity_hashes(_HashOnly(paths))
    changed = [k for k in ("config_sha", "code_sha", "pack_sha") if arm.get(k) != hashes[k]]
    if changed:
        say(f"controller/config/pack changed since arming ({changed}); a new arm is required")
        return 2
    if os.path.exists(paths.stop_file):
        os.remove(paths.stop_file)
    arm["status"] = "armed"
    arm.setdefault("resumes", []).append(iso(utcnow()))
    atomic_write_json(paths.arm, arm)
    if args.clear_blockers:
        st = read_json(paths.state, default={}) or {}
        st["mission_block"] = None
        st["model_block"] = {}
        st.setdefault("backup", {})["block"] = None
        atomic_write_json(paths.state, st)
        say("cleared mission/model/backup blockers (task-level BLOCKED states are kept)")
    say(f"resuming (expiry {local_str(parse_iso(arm['expiry']))})")
    if args.no_start:
        return 0
    return _run_loop(paths, cfg)


def cmd_autostart(args) -> int:
    startup = os.path.join(os.environ["APPDATA"], "Microsoft", "Windows", "Start Menu", "Programs", "Startup")
    target = os.path.join(startup, "FourwardSupervisor.cmd")
    if args.action == "remove":
        if os.path.exists(target):
            os.remove(target)
            say(f"removed {target}")
        else:
            say("not installed")
        return 0
    launcher = os.path.join(HERE, "fourward.cmd")
    with open(target, "w", encoding="utf-8", newline="\r\n") as f:
        f.write("@echo off\r\nrem Fourward supervisor autostart (owner-approved). Only resumes an armed, unexpired,\r\n"
                "rem un-stopped mission after reboot/logon. Remove with: fourward.cmd autostart remove\r\n"
                f'start "Fourward Supervisor" /min cmd /k ""{launcher}" run --autostart"\r\n')
    say(f"installed {target}")
    return 0


def cmd_smoke(args) -> int:
    from .smoke import run_smoke
    paths, cfg = paths_and_cfg()
    return run_smoke(paths, cfg, REPO, say, make_supervisor, record)


def cmd_backup_smoke(args) -> int:
    from .smoke import run_backup_smoke
    paths, cfg = paths_and_cfg()
    return run_backup_smoke(paths, cfg, REPO, say, record)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="fourward", description="Fourward autonomous development supervisor")
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("status"); s.add_argument("--json", action="store_true"); s.set_defaults(fn=cmd_status)
    s = sub.add_parser("preflight"); s.set_defaults(fn=cmd_preflight)
    s = sub.add_parser("test"); s.add_argument("--pattern"); s.set_defaults(fn=cmd_test)
    s = sub.add_parser("smoke"); s.set_defaults(fn=cmd_smoke)
    s = sub.add_parser("backup-smoke"); s.set_defaults(fn=cmd_backup_smoke)
    s = sub.add_parser("token-store"); s.set_defaults(fn=cmd_token_store)
    s = sub.add_parser("token-remove"); s.set_defaults(fn=cmd_token_remove)
    s = sub.add_parser("dry-run"); s.set_defaults(fn=cmd_dry_run)
    s = sub.add_parser("arm")
    s.add_argument("--until", required=True)
    s.add_argument("--confirm-remote", required=True)
    s.add_argument("--confirm-billing", action="store_true")
    s.add_argument("--force-warnings", action="store_true", help=argparse.SUPPRESS)
    s.add_argument("--no-start", action="store_true")
    s.add_argument("--keep-progress", action="store_true",
                   help="re-arm a stopped mission after an owner-approved controller change, keeping its in-progress work")
    s.set_defaults(fn=cmd_arm)
    s = sub.add_parser("run"); s.add_argument("--autostart", action="store_true"); s.set_defaults(fn=cmd_run)
    s = sub.add_parser("stop"); s.add_argument("--reason"); s.set_defaults(fn=cmd_stop)
    s = sub.add_parser("resume"); s.add_argument("--clear-blockers", action="store_true")
    s.add_argument("--no-start", action="store_true"); s.set_defaults(fn=cmd_resume)
    s = sub.add_parser("autostart"); s.add_argument("action", choices=["install", "remove"]); s.set_defaults(fn=cmd_autostart)
    args = ap.parse_args(argv)
    try:
        return args.fn(args)
    except ConfigError as e:
        say(f"configuration error: {e}")
        return 2
