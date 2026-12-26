"""Human-readable status, handover, manifest, daily/final reports and ledgers."""
from __future__ import annotations

import json
import os

from .util import atomic_write_json, atomic_write_text, iso, local_str, parse_iso, read_json, read_json_with_backup


def _l(sup, t):
    return local_str(t, sup.cfg.get("utc_offset_hours", 2), sup.cfg.get("timezone_label", "SAST"))


def status_dict(paths, cfg, clock_now) -> dict:
    st, _ = read_json_with_backup(paths.state, default={})
    st = st or {}
    tasks, _ = read_json_with_backup(paths.tasks, default={"tasks": []})
    arm = read_json(paths.arm, default={}) or {}
    lock = None
    try:
        lock = read_json(paths.lock, default=None)
    except ValueError:
        lock = {"unreadable": True}
    counts: dict[str, int] = {}
    for t in (tasks or {}).get("tasks", []):
        counts[t.get("status", "PENDING")] = counts.get(t.get("status", "PENDING"), 0) + 1
    w = st.get("worker") or {}
    b = st.get("backup") or {}
    u = st.get("usage") or {}
    info = u.get("last_info") or {}
    windows = {k: {"used_pct": round(100 * float(v.get("utilization") or 0), 1), "status": v.get("status"),
                   "resets": iso(_ep(v.get("resetsAt")))}
               for k, v in (info.get("unifiedWindows") or {}).items() if isinstance(v, dict)}
    since = parse_iso(b.get("unbacked_since"))
    lag = (clock_now - since).total_seconds() / 60 if since else 0.0
    waits = [(t["id"], t.get("wait_until")) for t in (tasks or {}).get("tasks", [])
             if t.get("status") in ("WAITING_USAGE", "RETRY_WAIT")]
    blocked = [(t["id"], (t.get("blocker") or {}).get("detail", "")[:160]) for t in (tasks or {}).get("tasks", [])
               if t.get("status") == "BLOCKED"]
    deferred = [(t["id"], (t.get("deferred") or {}).get("detail", "")[:160]) for t in (tasks or {}).get("tasks", [])
                if (t.get("deferred") or {}).get("status") == "OPEN"]
    return {"deferred": deferred[:20], "now": iso(clock_now), "mission_status": st.get("mission_status", "DISARMED"),
            "reason": st.get("status_reason"), "arm": {k: arm.get(k) for k in ("status", "armed_at", "expiry", "arm_id")},
            "supervisor_lock": lock, "current_task": st.get("current_task"),
            "worker": {k: w.get(k) for k in ("task", "requested_model", "requested_effort", "session_id", "started_at", "pid")} if w else None,
            "task_counts": counts, "waits": waits, "blocked": blocked[:20],
            "mission_block": st.get("mission_block"), "model_block": st.get("model_block"),
            "last_green_commit": st.get("last_green_commit"),
            "backup": {"green_verified": b.get("green_verified"), "green_verified_at": b.get("green_verified_at"),
                       "wip_verified": b.get("wip_verified"), "wip_verified_at": b.get("wip_verified_at"),
                       "lag_minutes": round(lag, 1), "next_push_at": b.get("next_push_at"), "block": b.get("block")},
            "usage": {"observed_at": u.get("observed_at"), "windows": windows, "overageStatus": info.get("overageStatus"),
                      "isUsingOverage": info.get("isUsingOverage"), "exhausted_until": u.get("exhausted")},
            "last_checks": st.get("last_checks"), "notes": (st.get("notes") or [])[-5:],
            "phases": (tasks or {}).get("phases", {})}


def _ep(v):
    from .util import from_epoch
    return from_epoch(v) if v else None


def status_text(paths, cfg, clock_now) -> str:
    d = status_dict(paths, cfg, clock_now)
    off, lab = cfg.get("utc_offset_hours", 2), cfg.get("timezone_label", "SAST")

    def L(s):
        return local_str(parse_iso(s), off, lab) if s else "-"

    lines = [f"Fourward supervisor status @ {L(d['now'])}",
             f"  mission: {d['mission_status']}  ({d['reason'] or ''})",
             f"  arm: {d['arm'].get('status') or 'not armed'}; expiry {L(d['arm'].get('expiry') or cfg.get('expiry'))}",
             f"  supervisor process: {'running (pid %s)' % d['supervisor_lock'].get('pid') if d['supervisor_lock'] else 'not running'}"]
    if d["worker"]:
        w = d["worker"]
        lines.append(f"  worker: {w['task']} {w['requested_model']}/{w['requested_effort']} since {L(w['started_at'])} (session {w['session_id']})")
    lines.append(f"  tasks: {json.dumps(d['task_counts'])}")
    for tid, wu in d["waits"]:
        lines.append(f"  waiting: {tid} until {L(wu)}")
    for tid, why in d["blocked"]:
        lines.append(f"  BLOCKED: {tid}: {why}")
    for tid, why in d["deferred"]:
        lines.append(f"  DEFERRED (open, D-030): {tid}: {why}")
    if d["mission_block"]:
        lines.append(f"  MISSION BLOCK: {d['mission_block']}")
    g = d["last_green_commit"] or {}
    lines.append(f"  last green commit: {str(g.get('sha'))[:12]} {g.get('message', '')}")
    b = d["backup"]
    lines.append(f"  remote green: {str(b['green_verified'])[:12]} at {L(b['green_verified_at'])}; "
                 f"WIP: {str(b['wip_verified'])[:12]} at {L(b['wip_verified_at'])}; backup lag {b['lag_minutes']} min"
                 + (f"; BACKUP BLOCK {b['block']}" if b.get("block") else ""))
    u = d["usage"]
    win = ", ".join(f"{k} {v['used_pct']}% (resets {L(v['resets'])})" for k, v in u["windows"].items()) or "no data yet"
    lines.append(f"  usage (observed {L(u['observed_at'])}): {win}; overage={u['overageStatus']} using={u['isUsingOverage']}")
    if u.get("exhausted_until"):
        lines.append(f"  usage waits: {u['exhausted_until']}")
    for c in d["last_checks"] or []:
        lines.append(f"  check {c['id']}: {'pass' if c['passed'] else 'FAIL'} (exit {c['exit']}, {c['seconds']}s) [{c.get('task')}]")
    for ph, info in sorted((d["phases"] or {}).items()):
        lines.append(f"  phase {ph}: {info.get('status')} accepted {L(info.get('accepted_at'))}"
                     + (f" with deferred items {info['deferred_open']}" if info.get("deferred_open") else ""))
    return "\n".join(lines)


def write_status(sup) -> None:
    try:
        atomic_write_text(sup.p.r("STATUS.txt"), status_text(sup.p, sup.cfg, sup.clock.now()) + "\n")
    except OSError:
        pass


def write_handover(sup) -> None:
    st = sup.st
    cur = st.get("current_task")
    nxt = [t for t in sup.tasks.eligible(sup.clock.now(), sup.cfg["phases"])][:3]
    lines = ["# Autonomy handover (generated by the supervisor)", "",
             f"Updated: {_l(sup, sup.clock.now())}  |  mission: {st.get('mission_status')}  ({st.get('status_reason') or ''})",
             f"Expiry: {_l(sup, sup.expiry())}", ""]
    lines.append("## Current / next")
    if cur:
        lines.append(f"- running: {cur}")
    for t in nxt:
        lines.append(f"- next eligible: {t['id']} ({t['kind']}, {t['class']}) {t['title']}")
    lines.append("")
    lines.append("## Recently finished")
    done = [t for t in sup.tasks.tasks if t["status"] == "PASSED"][-8:]
    for t in done:
        lr = t.get("last_result") or {}
        lines.append(f"- {t['id']}: {str(lr.get('summary') or t['title'])[:200]} (commit {str(t.get('commit'))[:10]})")
    lines.append("")
    lines.append("## Open problems")
    for t in sup.tasks.tasks:
        if t["status"] == "BLOCKED":
            lines.append(f"- BLOCKED {t['id']}: {(t.get('blocker') or {}).get('detail', '')[:300]}")
        elif t.get("last_failure") and t["status"] not in ("PASSED",):
            lines.append(f"- {t['id']} last problem: {json.dumps(t['last_failure'])[:300]}")
        if (t.get("deferred") or {}).get("status") == "OPEN":
            lines.append(f"- DEFERRED (open, D-030) {t['id']}: {t['deferred'].get('detail', '')[:300]}")
    if st.get("mission_block"):
        lines.append(f"- MISSION BLOCK: {st['mission_block']}")
    lines.append("")
    lines.append("Per-task handovers: development/autonomy/handovers/<task-id>.md. Ledger: tasks.json, RUN_LOG.jsonl.")
    atomic_write_text(sup.p.a("HANDOVER.md"), "\n".join(lines) + "\n")


def write_manifest(sup) -> None:
    st = sup.st
    atomic_write_json(sup.p.a("RECOVERY_MANIFEST.json"), {
        "schema": 1, "written_at": iso(sup.clock.now()), "mission_status": st.get("mission_status"),
        "expiry": iso(sup.expiry()), "current_task": st.get("current_task"),
        "pending": [{"id": t["id"], "status": t["status"], "wait_until": t.get("wait_until")}
                    for t in sup.tasks.unfinished()][:100],
        "next_eligible": [t["id"] for t in sup.tasks.eligible(sup.clock.now(), sup.cfg["phases"])][:5],
        "usage_exhausted": st["usage"].get("exhausted"),
        "previous_green_commit": (st.get("last_green_commit") or {}).get("sha"),
        "remote_verified": {"green": st["backup"].get("green_verified"), "wip": st["backup"].get("wip_verified")},
        "config_ref": "development/autonomy/config.json",
        "note": "Sanitized recovery manifest. Runtime state (state.json, runtime/) is local-only and not committed."})


def write_daily(sup, day: str) -> None:
    path = sup.p.a("reports", f"DAILY-{day}.md")
    if os.path.exists(path):
        return
    d = status_text(sup.p, sup.cfg, sup.clock.now())
    passed = [t["id"] for t in sup.tasks.tasks if t["status"] == "PASSED"]
    atomic_write_text(path, f"# Daily progress {day}\n\n```\n{d}\n```\n\nPassed tasks so far: {', '.join(passed) or 'none'}\n")


def write_final(sup, status: str, reason: str) -> None:
    lines = [f"# Final mission report ({status})", "", f"Written: {_l(sup, sup.clock.now())}", f"Reason: {reason}", "",
             "```", status_text(sup.p, sup.cfg, sup.clock.now()), "```", "", "## Tasks"]
    for t in sup.tasks.tasks:
        lr = t.get("last_result") or {}
        lines.append(f"- {t['id']} [{t['status']}] {t['title']} | commit {str(t.get('commit'))[:10]} | "
                     f"{str(lr.get('summary') or (t.get('blocker') or {}).get('detail') or '')[:200]}")
    lines += ["", "## Restore", f"git clone --branch {sup.cfg['git']['green_branch']} {sup.cfg['git']['remote_url']}",
              f"WIP (unreviewed) work: branch {sup.cfg['git']['wip_branch']}",
              "", "Unverified items (Steam, human playtest, unavailable hardware) are listed as BLOCKED/EXTERNAL in reviews/.",
              "Open deferred targets (owner decision D-030) are listed in DEFERRED.md and are not passed."]
    atomic_write_text(sup.p.a("reports", "FINAL_REPORT.md"), "\n".join(lines) + "\n")


def append_blocker(sup, task: dict, detail: str, dependents: list[str]) -> None:
    path = sup.p.a("BLOCKERS.md")
    head = "" if os.path.exists(path) else "# Blockers (append-only)\n\n"
    with open(path, "a", encoding="utf-8", newline="\n") as f:
        f.write(head + f"- {iso(sup.clock.now())} **{task['id']}** ({task['kind']}, phase {task['phase']}): "
                f"{detail[:800]}\n  - dependent tasks stopped: {', '.join(dependents[:30]) or 'none'}\n")


def append_deferred(sup, task: dict, detail: str) -> None:
    path = sup.p.a("DEFERRED.md")
    head = "" if os.path.exists(path) else (
        "# Deferred items (append-only, owner decision D-030)\n\n"
        "Internal measured targets a task could not meet within its scope. The work went on through checks and "
        "independent review; each item stays OPEN until it is fixed and re-measured. None of them counts as passed.\n\n")
    with open(path, "a", encoding="utf-8", newline="\n") as f:
        f.write(head + f"- {iso(sup.clock.now())} **{task['id']}** ({task['kind']}, phase {task['phase']}, lineage "
                f"{task['root']}): OPEN - {detail[:1200]}\n")


def append_quality(sup, entries: list[dict], task: dict, verdict: dict) -> None:
    path = sup.p.a("QUALITY_ISSUES.json")
    data = read_json(path, default=None) or {"schema": 1, "issues": []}
    data["issues"].extend(entries)
    atomic_write_json(path, data)
    if task.get("visual") or task["kind"] == "gate":
        vpath = sup.p.a("VISUAL_REVIEW.md")
        head = "" if os.path.exists(vpath) else "# Visual / gate review log (append-only)\n\n"
        crit = "; ".join(f"{c['id']}={c['status']}" for c in verdict.get("criteria", []))[:1500]
        with open(vpath, "a", encoding="utf-8", newline="\n") as f:
            f.write(head + f"- {iso(sup.clock.now())} {task['id']} on {verdict.get('reviewed_sha', '')[:10]}: "
                    f"**{verdict.get('verdict')}** - {verdict.get('reason', '')[:300]}\n  - criteria: {crit}\n"
                    f"  - images: {', '.join(verdict.get('images_inspected', [])[:12])}\n")


def close_issues(sup, root: str) -> None:
    path = sup.p.a("QUALITY_ISSUES.json")
    data = read_json(path, default=None)
    if not data:
        return
    for i in data["issues"]:
        if i.get("root") == root and i.get("status") == "OPEN":
            i["status"] = "CLOSED_BY_PASSING_REVIEW"
            i["closed_at"] = iso(sup.clock.now())
    atomic_write_json(path, data)
