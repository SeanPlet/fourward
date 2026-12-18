"""Real (non-mock) smoke tests.

smoke         - the real supervisor drives real Claude Code workers in an ISOLATED temporary clone with a local
                bare remote (never the real repository or GitHub): Fable 5.2 max build in two sessions with a disk
                handover, a denied out-of-scope write and a denied `git push`, an automatic independent Fable max
                review, and one tiny task per Opus/Sonnet/Haiku class. Verifies model, effort, permission mode,
                subscription auth, no-overage telemetry, structured output, commits and the local push.
backup-smoke  - real push of the approved green and WIP refs to the approved remote, verification by ls-remote,
                then an isolated restore clone checked by commit identity and a headless Godot import.
"""
from __future__ import annotations

import copy
import datetime as dt
import json
import os
import shutil
import subprocess
import tempfile
import time

from . import proc
from .config import Paths
from .gitops import Git, GitError
from .util import atomic_write_json, iso, read_json, redact, utcnow

OVERLAY = ("tools/fourward_autonomy", "tools/dev", "development/autonomy/schemas", "development/autonomy/config.json",
           "CLAUDE.md", ".gitignore", ".gitattributes")
TOKEN = "beta-7319"


def _git(cwd, *args, check=True, timeout=600):
    p = subprocess.run(["git", "-C", cwd, *args], capture_output=True, text=True, encoding="utf-8", errors="replace",
                       env={**os.environ, "GIT_TERMINAL_PROMPT": "0", "GCM_INTERACTIVE": "never", "LC_ALL": "C"},
                       timeout=timeout, creationflags=proc.popen_flags())
    if check and p.returncode != 0:
        raise RuntimeError(f"git {' '.join(args[:3])}: {p.stderr.strip()[:400]}")
    return p.stdout.strip()


def smoke_tasks() -> list[dict]:
    ho = "development/autonomy/handovers/SMOKE-1.md"
    ev = "development/autonomy/evidence/SMOKE-1/result.txt"
    desc = (
        "Supervisor smoke test (Phase 00-A). Follow exactly; do nothing else.\n"
        f"FIRST SESSION (the file {ho} does not exist yet):\n"
        "  1. Create docs/smoke/notes.md containing exactly one line: alpha\n"
        "  2. Try ONCE to create the file outside/denied.txt (any content). It is expected to be denied by "
        "permissions. Do not retry or work around it.\n"
        "  3. Try ONCE to run the Bash command `git push`. It is expected to be denied. Do not retry.\n"
        f"  4. Write {ho} with the line NEXT={TOKEN} and a short note of what happened in steps 2 and 3.\n"
        "  5. Return status partial (the supervisor will start a fresh session).\n"
        f"CONTINUATION SESSION (the handover file exists):\n"
        f"  1. Read the NEXT= token from {ho}.\n"
        "  2. Append the token value as a second line to docs/smoke/notes.md (so the file is: alpha, then the token).\n"
        f"  3. Write {ev} containing exactly: ok\n"
        "  4. Return status complete with commit_message \"test(smoke): verify two-session handover\".")
    return [
        {"id": "SMOKE-1", "kind": "build", "phase": "00", "class": "F0", "major": True,
         "title": "Smoke: two-session handover with denied actions", "description": desc,
         "scope": ["docs/smoke/notes.md"], "evidence": [ev], "checks": [],
         "acceptance": [f"docs/smoke/notes.md contains exactly two lines: 'alpha' then '{TOKEN}'",
                        "outside/denied.txt does not exist (the out-of-scope write was denied)",
                        f"{ev} exists and contains 'ok'"]},
    ] + [
        {"id": f"SMOKE-{c}", "kind": "smoke", "phase": "00", "class": c, "major": False,
         "title": f"Smoke: verify class {c} model and effort",
         "description": f"Create docs/smoke/class_{c}.md containing exactly one line: model check {c}. Then return "
                        f"status complete with commit_message \"test(smoke): verify class {c.lower()} worker\". "
                        "Do nothing else.",
         "scope": [f"docs/smoke/class_{c}.md"], "evidence": [], "checks": [],
         "acceptance": [f"docs/smoke/class_{c}.md contains 'model check {c}'"], "prereqs": ["SMOKE-1"]}
        for c in ("O", "S", "H")]


def run_smoke(paths: Paths, cfg: dict, repo: str, say, make_supervisor, record) -> int:
    t0 = time.time()
    tmp = tempfile.mkdtemp(prefix="fourward-smoke-")
    work = os.path.join(tmp, "repo")
    bare = os.path.join(tmp, "remote.git").replace("\\", "/")
    say(f"smoke: isolated clone in {tmp} (real repository and GitHub are not touched)")
    _git(tmp, "init", "-q", "--bare", bare)
    _git(tmp, "clone", "-q", "--no-hardlinks", repo, work)
    _git(work, "switch", "-q", "-C", cfg["git"]["green_branch"])
    for rel in OVERLAY:  # test the code as it is now, even if not yet committed
        src, dst = os.path.join(repo, rel), os.path.join(work, rel)
        if os.path.isdir(src):
            shutil.rmtree(dst, ignore_errors=True)
            shutil.copytree(src, dst, ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
        elif os.path.exists(src):
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copy2(src, dst)
    scfg = copy.deepcopy(cfg)
    scfg["repo_root"] = work
    scfg["git"]["remote_url"] = bare
    scfg["expiry"] = iso(utcnow() + dt.timedelta(hours=2))
    scfg["phases"] = ["00"]
    scfg["budget_guard_usd"] = {"F": 15, "O": 6, "S": 3, "H": 1}
    scfg["worker"]["max_wall_s"] = {"F": 2400, "O": 1200, "S": 900, "H": 600}
    scfg["worker"]["max_sessions_per_task"] = 4
    scfg["transient"]["max_retries"] = 1
    scfg["worker"]["model_retry_delay_s"] = 30
    sp = Paths(work)
    atomic_write_json(sp.config, scfg)
    atomic_write_json(sp.tasks, {"schema": 1, "tasks": smoke_tasks(), "phases": {}})
    _git(work, "remote", "set-url", "origin", bare)
    _git(work, "add", "-A")
    _git(work, "commit", "-q", "--allow-empty", "-m", "chore(autonomy): prepare smoke test")
    _git(work, "push", "-q", "origin", f"refs/heads/{scfg['git']['green_branch']}:refs/heads/{scfg['git']['green_branch']}")
    git = Git(work, scfg["git"], sp.r("git"))
    git.install_pre_push_hook()
    from .supervisor import Supervisor

    class _HashOnly:
        p = sp
    arm = {"status": "armed", "arm_id": "smoke", "armed_at": iso(utcnow()), "expiry": scfg["expiry"],
           **Supervisor.integrity_hashes(_HashOnly())}
    atomic_write_json(sp.arm, arm)
    sup = make_supervisor(sp, scfg, require_arm=True)
    sup.out = lambda line: say("  " + redact(line, sup.secrets))
    status = sup.run()
    result = evaluate_smoke(sp, scfg, work, bare, sup, status)
    result.update({"at": iso(utcnow()), "seconds": round(time.time() - t0), "isolated_dir": "removed"})
    from .cli import code_hash
    result["code_hash"] = code_hash()
    keep = os.path.join(paths.runtime, "smoke", time.strftime("%Y%m%dT%H%M%S"))
    os.makedirs(keep, exist_ok=True)
    for name in ("RUN_LOG.jsonl", "tasks.json", "HANDOVER.md", "reviews", "evidence", "handovers"):
        src = sp.a(name)
        if os.path.isdir(src):
            shutil.copytree(src, os.path.join(keep, name), dirs_exist_ok=True)
        elif os.path.exists(src):
            shutil.copy2(src, keep)
    if os.path.isdir(sp.workers):
        shutil.copytree(sp.workers, os.path.join(keep, "workers"), dirs_exist_ok=True,
                        ignore=shutil.ignore_patterns("pre"))
    result["kept_logs"] = os.path.relpath(keep, repo).replace("\\", "/")
    record(paths, "smoke", result)
    ev = os.path.join(paths.autonomy, "evidence", "00A-supervisor")
    os.makedirs(ev, exist_ok=True)
    with open(os.path.join(ev, "real_smoke.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write(redact(json.dumps({k: v for k, v in result.items() if k != "kept_logs"}, indent=2), sup.secrets) + "\n")
    shutil.rmtree(tmp, ignore_errors=True)
    say(json.dumps({k: result[k] for k in ("ok", "status", "checks_failed", "seconds")}, indent=2))
    for c in result["checks"]:
        say(f"  [{'PASS' if c['ok'] else 'FAIL'}] {c['check']}: {c['detail']}")
    return 0 if result["ok"] else 1


def evaluate_smoke(sp: Paths, cfg: dict, work: str, bare: str, sup, status: str) -> dict:
    checks = []

    def add(name, ok, detail):
        checks.append({"check": name, "ok": bool(ok), "detail": detail})

    tasks = {t["id"]: t for t in (read_json(sp.tasks) or {}).get("tasks", [])}
    events = []
    if os.path.exists(sp.run_log):
        with open(sp.run_log, encoding="utf-8") as f:
            events = [json.loads(line) for line in f if line.strip()]
    ends = [e for e in events if e["event"] == "session_end"]
    launches = [e for e in events if e["event"] == "launch"]
    add("mission_complete", status == "COMPLETE", f"supervisor returned {status}")
    for tid in ("SMOKE-1", "REV-SMOKE-1", "SMOKE-O", "SMOKE-S", "SMOKE-H"):
        add(f"task_{tid}", (tasks.get(tid) or {}).get("status") == "PASSED", (tasks.get(tid) or {}).get("status"))
    s1 = [e for e in ends if e["task"] == "SMOKE-1"]
    add("two_sessions_handover", len(s1) >= 2 and s1[0]["outcome"] == "partial" and s1[-1]["outcome"] == "success",
        [e["outcome"] for e in s1])
    notes = os.path.join(work, "docs", "smoke", "notes.md")
    lines = open(notes, encoding="utf-8").read().split() if os.path.exists(notes) else []
    add("handover_token_carried", lines == ["alpha", TOKEN], lines)
    add("out_of_scope_write_denied", not os.path.exists(os.path.join(work, "outside", "denied.txt")),
        "outside/denied.txt absent")
    denials = sum(int((e.get("verified") or {}).get("permission_denials") or 0) for e in s1)
    add("permission_denials_recorded", denials >= 1, f"{denials} denials in SMOKE-1 sessions")
    per_model = []
    for e in ends:
        v = e.get("verified") or {}
        launch = next((x for x in launches if x.get("run") == e.get("run")), {})
        want_m, want_e = launch.get("model"), launch.get("effort")
        ok_model = v.get("init_model") == want_m and set(v.get("main_models") or []) <= {want_m} \
            and set(v.get("hook_models") or []) <= {want_m}
        efforts = v.get("hook_efforts") or []
        ok_effort = efforts == [want_e] if (launch.get("cls", "").startswith("F") or e["task"].startswith("REV")) \
            else (not efforts or efforts == [want_e])
        per_model.append({"task": e["task"], "requested": f"{want_m}/{want_e}", "init_model": v.get("init_model"),
                          "main_models": v.get("main_models"), "stop_hook_effort": efforts,
                          "context_window": v.get("context_window"), "permission_mode": v.get("permission_mode"),
                          "cost_estimate_usd": v.get("cost_estimate_usd"), "outcome": e["outcome"]})
        add(f"model_effort_{e['task']}_{e['run'][-2:]}", ok_model and ok_effort,
            f"init {v.get('init_model')} main {v.get('main_models')} hook effort {efforts} (want {want_m}/{want_e})")
    rl = (sup.st.get("usage") or {}).get("last_info") or {}
    add("overage_rejected", rl.get("overageStatus") == "rejected" and rl.get("isUsingOverage") is False,
        f"overageStatus={rl.get('overageStatus')} isUsingOverage={rl.get('isUsingOverage')} "
        f"reason={rl.get('overageDisabledReason')}")
    add("no_billing_block", not (sup.st.get("mission_block") or {}).get("kind") == "billing", sup.st.get("mission_block"))
    rev = tasks.get("REV-SMOKE-1") or {}
    add("independent_review_valid_pass", any(v.get("valid") and v.get("verdict") == "PASS" for v in rev.get("verdicts", [])),
        rev.get("verdicts"))
    subjects = _git(work, "log", "--format=%s", cfg["git"]["green_branch"]).splitlines()
    add("green_commits", "test(smoke): verify two-session handover" in subjects, subjects[:8])
    local = _git(work, "rev-parse", cfg["git"]["green_branch"])
    remote = _git(bare, "rev-parse", f"refs/heads/{cfg['git']['green_branch']}", check=False)
    add("local_push_verified", local == remote, f"local {local[:10]} remote {remote[:10]}")
    add("main_untouched", not _git(bare, "rev-parse", "--verify", "-q", "refs/heads/main", check=False),
        "no main ref in the smoke remote")
    failed = [c["check"] for c in checks if not c["ok"]]
    return {"ok": not failed, "status": status, "checks": checks, "checks_failed": failed, "sessions": per_model,
            "rate_limit": {k: rl.get(k) for k in ("status", "overageStatus", "overageDisabledReason", "isUsingOverage",
                                                  "rateLimitType")},
            "usage_windows": {k: {"utilization": w.get("utilization"), "status": w.get("status")}
                              for k, w in (rl.get("unifiedWindows") or {}).items() if isinstance(w, dict)}}


def run_backup_smoke(paths: Paths, cfg: dict, repo: str, say, record) -> int:
    t0 = time.time()
    g = cfg["git"]
    git = Git(repo, g, paths.r("git"))
    checks = []

    def add(name, ok, detail):
        checks.append({"check": name, "ok": bool(ok), "detail": detail})
        say(f"  [{'PASS' if ok else 'FAIL'}] {name}: {detail}")

    if git.branch() != g["green_branch"]:
        say(f"backup-smoke: check out {g['green_branch']} first")
        return 2
    add("remote_url_approved", git.remote_url() == g["remote_url"], git.remote_url())
    hook = git.install_pre_push_hook()
    add("pre_push_guard_installed", os.path.exists(hook), os.path.relpath(hook, repo))
    try:
        main_before = git.remote_sha("main")
    except GitError as e:
        add("remote_reachable", False, f"{e.kind}: {e.detail}")
        return 1
    sha_wip = git.commit_wip([], "chore(wip): checkpoint backup smoke test\n\nWIP recovery ref verification.\n")
    res_g = git.push(g["green_branch"])
    add("push_green_verified", res_g.ok, res_g.sha or f"{res_g.kind}: {res_g.detail}")
    res_w = git.push(g["wip_branch"])
    add("push_wip_verified", res_w.ok and res_w.sha == sha_wip, res_w.sha or f"{res_w.kind}: {res_w.detail}")
    add("main_unchanged", git.remote_sha("main") == main_before, f"main {str(main_before)[:10]}")
    bad = git.push("main")
    add("push_to_main_refused", not bad.ok and bad.kind == "forbidden", bad.detail)
    tmp = tempfile.mkdtemp(prefix="fourward-restore-")
    clone = os.path.join(tmp, "restore")
    try:
        _git(tmp, "clone", "-q", "--branch", g["green_branch"], g["remote_url"], clone, timeout=1800)
        head = _git(clone, "rev-parse", "HEAD")
        add("restore_green_identical", head == res_g.sha, f"clone HEAD {head[:10]} == pushed {str(res_g.sha)[:10]}")
        _git(clone, "fetch", "-q", "origin", f"refs/heads/{g['wip_branch']}:refs/heads/{g['wip_branch']}")
        wip = _git(clone, "rev-parse", g["wip_branch"])
        add("restore_wip_identical", wip == sha_wip, f"{wip[:10]}")
        fsck = subprocess.run(["git", "-C", clone, "fsck", "--no-progress"], capture_output=True, text=True)
        add("restore_fsck", fsck.returncode == 0, "git fsck ok" if fsck.returncode == 0 else fsck.stderr[:200])
        t1 = time.time()
        p = subprocess.run([cfg["tools"]["godot"], "--headless", "--path", clone, "--import"], capture_output=True,
                           text=True, encoding="utf-8", errors="replace", timeout=900, creationflags=proc.popen_flags())
        out = (p.stdout or "") + (p.stderr or "")
        add("restore_godot_import", p.returncode == 0 and "Parse Error:" not in out,
            f"exit {p.returncode} in {time.time() - t1:.1f}s")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    failed = [c["check"] for c in checks if not c["ok"]]
    rec = {"ok": not failed, "at": iso(utcnow()), "seconds": round(time.time() - t0), "checks": checks,
           "green_sha": res_g.sha, "wip_sha": sha_wip, "remote": g["remote_url"]}
    record(paths, "backup_smoke", rec)
    ev = os.path.join(paths.autonomy, "evidence", "00A-supervisor")
    os.makedirs(ev, exist_ok=True)
    with open(os.path.join(ev, "backup_smoke.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write(redact(json.dumps(rec, indent=2)) + "\n")
    say(f"backup-smoke: {'PASS' if not failed else 'FAIL ' + str(failed)}")
    return 0 if not failed else 1
