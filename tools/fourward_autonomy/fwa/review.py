"""Independent review verdicts: validation, repair scheduling and bounded escalation."""
from __future__ import annotations

import datetime as dt
import os
import re

from . import schema as jschema
from .util import iso, matches_any, norm_rel

PACK_REF = "Fourward_Development_Pack_V5_3/"
IMG_EXT = (".png", ".jpg", ".jpeg", ".webp")


def norm_fp(s: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", (s or "").lower()).strip("-")[:80] or "unspecified"


def _looks_like_path(s: str) -> bool:
    s = s.strip()
    if not s or " " in s or s.startswith(("http://", "https://")) or s.startswith("$"):
        return False
    return "/" in s or bool(re.search(r"\.[A-Za-z0-9]{1,5}$", s))


def validate_verdict(v: dict, task: dict, *, expected_sha: str, expected_reviewed_id: str, repo: str,
                     verdict_schema: dict, fresh_after: dt.datetime | None, deferred_ok: bool = False) -> list[str]:
    """deferred_ok: the work under review carries deferred items (owner decision D-030), so a criterion that only
    such an item leaves unmet may be marked DEFERRED instead of failing."""
    errs = jschema.validate(v, verdict_schema)
    if errs:
        return errs
    if v["task_id"] != task["id"]:
        errs.append(f"task_id {v['task_id']!r} != {task['id']!r}")
    if v["reviewed_task_id"] != expected_reviewed_id:
        errs.append(f"reviewed_task_id {v['reviewed_task_id']!r} != {expected_reviewed_id!r}")
    if v["reviewed_sha"] != expected_sha:
        errs.append(f"reviewed_sha {v['reviewed_sha']!r} is not the snapshot under review ({expected_sha})")
    crits = v["criteria"]
    acc = list(task.get("acceptance") or [])
    if len(crits) < max(1, len(acc)):
        errs.append(f"only {len(crits)} criteria for {len(acc)} acceptance items")
    ids = {str(c["id"]).strip().upper() for c in crits}
    missing = [f"AC{i}" for i in range(1, len(acc) + 1) if f"AC{i}" not in ids]
    if missing:
        errs.append(f"no verdict entry for acceptance criteria {missing}")
    ext_list = list(task.get("external_criteria") or [])
    ext_ids = external_ids(acc, ext_list)
    for c in crits:
        st = c["status"]
        if st == "EXTERNAL_UNVERIFIED" and str(c["id"]).strip().upper() not in ext_ids:
            errs.append(f"criterion {c['id']} marked EXTERNAL_UNVERIFIED but is not an external criterion")
        if st == "N/A" and len(c["notes"].strip()) < 12:
            errs.append(f"criterion {c['id']} N/A without justification")
        if st == "DEFERRED":
            if not deferred_ok:
                errs.append(f"criterion {c['id']} marked DEFERRED but the work under review has no deferred item")
            elif len(c["notes"].strip()) < 12 or not c["evidence"]:
                errs.append(f"criterion {c['id']} DEFERRED without the measured gap in notes and evidence")
        if st in ("PASS", "DEFERRED"):
            if st == "PASS" and not c["evidence"]:
                errs.append(f"criterion {c['id']} PASS without evidence")
            for e in c["evidence"]:
                if _looks_like_path(e) and not os.path.exists(os.path.join(repo, norm_rel(e))):
                    errs.append(f"criterion {c['id']} cites missing evidence {e}")
    verdict = v["verdict"]
    if verdict == "PASS":
        bad = [c["id"] for c in crits if c["status"] not in ("PASS", "N/A", "EXTERNAL_UNVERIFIED", "DEFERRED")]
        if bad:
            errs.append(f"PASS verdict with non-passing criteria {bad}")
        if any(i["severity"] in ("critical", "major") for i in v["issues"]):
            errs.append("PASS verdict with open critical/major issues")
    elif verdict == "NEEDS_FIX":
        if not v["issues"]:
            errs.append("NEEDS_FIX without issues")
    elif verdict == "BLOCKED":
        if len((v.get("blocked_reason") or "").strip()) < 10:
            errs.append("BLOCKED without blocked_reason")
    if task.get("visual") and verdict == "PASS":
        imgs = [norm_rel(i) for i in v["images_inspected"]]
        if not imgs:
            errs.append("visual review inspected no images")
        refs = [i for i in imgs if i.startswith(PACK_REF)]
        caps = [i for i in imgs if not i.startswith(PACK_REF)]
        if not refs:
            errs.append("visual review did not inspect any approved reference image")
        if not caps:
            errs.append("visual review did not inspect any in-engine capture")
        for i in imgs:
            full = os.path.join(repo, i)
            if not os.path.exists(full):
                errs.append(f"inspected image missing: {i}")
            elif not i.lower().endswith(IMG_EXT):
                errs.append(f"inspected file is not an image: {i}")
        if fresh_after is not None:
            for i in caps:
                full = os.path.join(repo, i)
                if os.path.exists(full):
                    mt = dt.datetime.fromtimestamp(os.path.getmtime(full), dt.timezone.utc)
                    if mt < fresh_after:
                        errs.append(f"stale capture {i} (older than the work under review)")
    return errs


def external_ids(acceptance: list[str], external: list[str]) -> set[str]:
    """Criterion ids that may be EXTERNAL_UNVERIFIED: ACn whose text is listed as external, and EXTn."""
    ext = set(external)
    out = {f"AC{i}" for i, a in enumerate(acceptance, 1) if a in ext}
    out |= {f"EXT{i}" for i in range(1, len(external) + 1)}
    return out


def repair_tasks_for(store, review_task: dict, verdict: dict, cfg: dict, now, protected: list[str]) -> dict:
    """Apply a NEEDS_FIX verdict: create repair (or diagnose) tasks, or block the lineage. Returns action dict."""
    root = store.require(review_task["root"])
    wcfg = cfg["worker"]
    max_cycles = int(wcfg.get("max_repair_cycles", 3))
    fps = root.setdefault("fingerprints", {})
    recurring = []
    for issue in verdict["issues"]:
        fp = "review:" + norm_fp(issue.get("fingerprint") or issue.get("id"))
        fps[fp] = fps.get(fp, 0) + 1
        if fps[fp] >= max_cycles:
            recurring.append(fp)
    cycle = review_task.get("repair_cycle", 0) + 1
    review_task["repair_cycle"] = cycle
    if recurring and root.get("diagnosed") and any(fps[f] > max_cycles for f in recurring):
        return {"action": "block", "reason": f"recurring defects after diagnosis and a different repair plan: {recurring}"}
    new_ids: list[str] = []
    prereq_for_repairs: list[str] = []
    if recurring and not root.get("diagnosed"):
        d = store.add({
            "id": store.unique_id(f"{root['id']}-diagnose"), "kind": "diagnose", "phase": root["phase"],
            "class": "F0", "title": f"Root-cause triage for recurring defects in {root['id']}",
            "description": "Recurring review defects (>= %d cycles): %s. Determine the root cause and write a "
                           "substantially different repair plan to your evidence folder as DIAGNOSIS.md. Do not "
                           "modify game files." % (max_cycles, ", ".join(recurring)),
            "acceptance": ["DIAGNOSIS.md explains the root cause with evidence",
                           "DIAGNOSIS.md gives a substantially different, concrete repair plan"],
            "scope": [], "spec_refs": root.get("spec_refs", []), "root": root["id"], "major": False,
            "issues": verdict["issues"], "created_by": f"review:{review_task['id']}", "checks": [],
            "evidence": [], "priority": 10})
        root["diagnosed"] = True
        root["diagnosis_task"] = d["id"]
        new_ids.append(d["id"])
        prereq_for_repairs = [d["id"]]
    issues = verdict["issues"]
    chunks = [issues[i:i + 5] for i in range(0, len(issues), 5)] or [[]]
    fable = root["class"].startswith("F") or any(i["severity"] == "critical" for i in issues)
    for n, chunk in enumerate(chunks, 1):
        files = sorted({norm_rel(f) for i in chunk for f in i.get("files", []) if f})
        files = [f for f in files if not matches_any(f, protected)]
        scope = list(dict.fromkeys(list(root.get("scope") or []) + files))
        if root["kind"] == "gate":
            scope = list(dict.fromkeys(scope + _phase_scopes(store, root["phase"])))
        rid = store.unique_id(f"{root['id']}-fix{cycle}-{n}")
        store.add({
            "id": rid, "kind": "repair", "phase": root["phase"], "class": "F2" if fable else root["class"],
            "title": f"Repair review findings for {root['id']} (cycle {cycle})",
            "description": f"Fix the defects found by independent review {review_task['id']} of {root['id']}. "
                           f"Original objective: {root.get('description') or root['title']}",
            "acceptance": list(root.get("acceptance") or []) + ["All listed defects are fixed with fresh evidence"],
            "scope": scope, "spec_refs": root.get("spec_refs", []), "root": root["id"], "major": False,
            "visual": root.get("visual", False), "issues": chunk, "prereqs": list(prereq_for_repairs),
            "created_by": f"review:{review_task['id']}", "checks": root.get("checks", []),
            "evidence": [], "priority": 9})
        new_ids.append(rid)
    review_task["prereqs"] = list(dict.fromkeys(list(review_task["prereqs"]) + new_ids))
    return {"action": "repair", "tasks": new_ids, "cycle": cycle}


def _phase_scopes(store, phase: str) -> list[str]:
    out: list[str] = []
    for t in store.tasks:
        if t["phase"] == phase and t["kind"] in ("build", "plan"):
            out.extend(t.get("scope") or [])
    return list(dict.fromkeys(out))


def issue_ledger_entries(review_task: dict, verdict: dict, now) -> list[dict]:
    out = []
    for i in verdict.get("issues", []):
        out.append({"review": review_task["id"], "root": review_task["root"], "phase": review_task["phase"],
                    "id": i.get("id"), "fingerprint": norm_fp(i.get("fingerprint")), "severity": i.get("severity"),
                    "requirement": i.get("requirement"), "reference": i.get("reference"),
                    "actual_evidence": i.get("actual_evidence"), "expected": i.get("expected"),
                    "fix_hypothesis": i.get("fix_hypothesis"), "files": i.get("files"), "status": "OPEN",
                    "recorded_at": iso(now)})
    return out
