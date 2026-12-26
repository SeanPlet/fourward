"""Fault-injection scenarios through the real supervisor loop (mock workers, simulated time, real git)."""
from __future__ import annotations

import datetime as dt
import json
import os
import unittest

from harness import (F, PNG, START, Env, builder_so, epoch, gate_task, git, issue, ok_build, plan_task,
                     review_session, session, task, verdict)

from fwa.gitops import PushResult, validate_commit_message
from fwa.util import iso, parse_iso

EV = "development/autonomy/evidence"
O = "claude-opus-5-5"


def no_fallback(cfg):
    for c in ("F0", "F1", "F2"):
        cfg["models"][c].pop("fallback", None)


def plan_so(proposed, task_id="PLAN-00"):
    return builder_so(task_id, commit="docs(phase-00): plan phase 00", proposed_tasks=proposed,
                      evidence=["docs/plans/PHASE_00.md"])


def proposal(suffix, cls="F0", scope=None, major=True, prereqs=None, visual=False, **kw):
    p = {"id_suffix": suffix, "title": f"Build {suffix}", "description": f"Implement {suffix} fully",
         "class": cls, "major": major, "visual": visual, "prereqs": prereqs or [],
         "scope": scope or [f"src/{suffix}/**", f"tests/{suffix}/**"], "spec_refs": [],
         "acceptance": [f"{suffix} works with tests"], "evidence": []}
    p.update(kw)
    return p


def plan_session(proposed):
    return session("PLAN-00", writes={"docs/plans/PHASE_00.md": "# Phase 00 plan\n"}, so=plan_so(proposed))


def pass_review(ev_path=None, **kw):
    return review_session(lambda t: verdict(t, "PASS", evidence_path=ev_path, **kw))


class Base(unittest.TestCase):
    def env(self, tasks, **kw) -> Env:
        e = Env(tasks, **kw)
        self.addCleanup(e.cleanup)
        return e

    def assert_git_hygiene(self, e: Env):
        # main never written, no forbidden push flags, every commit conventional, remote == local for pushed refs
        self.assertEqual(e.remote_sha("main"), e.main_sha)
        self.assertEqual(git(e.repo, "rev-parse", "main"), e.main_sha)
        for call in e.sup.git.calls:
            if call and call[0] == "push":
                self.assertTrue(all(f not in call for f in ("--force", "-f", "--force-with-lease", "--delete")))
                spec = call[-1]
                self.assertIn(spec, ("refs/heads/dev/fourward-autonomy:refs/heads/dev/fourward-autonomy",
                                     "refs/heads/backup/fourward-autonomy-wip:refs/heads/backup/fourward-autonomy-wip"))
        for ref in ("dev/fourward-autonomy", "backup/fourward-autonomy-wip"):
            if git(e.repo, "rev-parse", "--verify", "-q", ref, check=False):
                for msg in git(e.repo, "log", "--format=%B%x00", f"main..{ref}").split("\x00"):
                    if msg.strip():
                        self.assertEqual(validate_commit_message(msg.strip()), [], msg)


# ============================================================================ happy path
class HappyPath(Base):
    def test_full_phase_plan_build_review_gate(self):
        e = self.env([plan_task(), gate_task()], phases=("00",))
        e.scripts["PLAN-00"] = [plan_session([proposal("core"), proposal("docs", cls="S", major=False,
                                                                           scope=["docs/notes.md"], prereqs=["core"])])]
        e.scripts["00-core"] = [ok_build("00-core", files={"src/core/runner.gd": "extends Node\n"})]
        e.scripts["REV-00-core"] = [pass_review(f"{EV}/00-core/test_log.txt")]
        e.scripts["00-docs"] = [ok_build("00-docs", files={"docs/notes.md": "# notes\n"},
                                         commit="docs(core): describe the runner", effort="high")]
        e.scripts["REV-00-docs"] = [pass_review(f"{EV}/00-docs/test_log.txt")]
        e.scripts["GATE-00"] = [pass_review()]
        status = e.run()
        self.assertEqual(status, "COMPLETE", e.out[-5:])
        t = e.tasks()
        self.assertTrue(all(x["status"] == "PASSED" for x in t.values()), {k: v["status"] for k, v in t.items()})
        self.assertEqual(json.load(open(e.paths.tasks))["phases"]["00"]["status"], "ACCEPTED")
        # models: F tasks on Fable max, S task on Sonnet high, all reviews on Fable max
        by = {l["task"]: (l["model"], l["effort"]) for l in e.launched}
        self.assertEqual(by["00-core"], (F, "max"))
        self.assertEqual(by["00-docs"], ("claude-sonnet-5-5", "high"))
        for r in ("REV-00-core", "REV-00-docs", "GATE-00", "PLAN-00"):
            self.assertEqual(by[r], (F, "max"))
        # fresh session per launch, never resumed
        sids = [l["argv"][l["argv"].index("--session-id") + 1] for l in e.launched]
        self.assertEqual(len(sids), len(set(sids)))
        # scoped permissions: builder may edit only its scope + handover/evidence
        core = next(l for l in e.launched if l["task"] == "00-core")
        allow = core["settings"]["permissions"]["allow"]
        self.assertIn("Edit(./src/core/**)", allow)
        self.assertIn("Edit(./development/autonomy/handovers/00-core.md)", allow)
        self.assertNotIn("Edit(./docs/notes.md)", allow)
        self.assertIn("Edit(./tools/fourward_autonomy/**)", core["settings"]["permissions"]["deny"])
        rev = next(l for l in e.launched if l["task"] == "REV-00-core")
        self.assertFalse([a for a in rev["settings"]["permissions"]["allow"] if a.startswith("Edit(./src")])
        # commits: green commits for plan, core, docs, gate; pushed and verified
        subjects = e.log_subjects()
        self.assertIn("feat(core): implement the feature", subjects)
        self.assertIn("docs(core): describe the runner", subjects)
        self.assertIn("docs(phase-00): plan phase 00", subjects)
        self.assertIn("docs(autonomy): accept phase 00 gate", subjects)
        self.assertEqual(e.remote_sha("dev/fourward-autonomy"), git(e.repo, "rev-parse", "dev/fourward-autonomy"))
        self.assertEqual(git(e.repo, "status", "--porcelain", "--", "src", "docs"), "")
        self.assert_git_hygiene(e)
        # durable artifacts
        for f in ("HANDOVER.md", "RECOVERY_MANIFEST.json", "reports/FINAL_REPORT.md", "RUN_LOG.jsonl"):
            self.assertTrue(os.path.exists(e.paths.a(f)), f)
        log = open(e.paths.run_log, encoding="utf-8").read()
        self.assertNotIn("TESTTOKENVALUE", log)
        self.assertNotIn("TESTTOKENVALUE", open(e.paths.supervisor_log, encoding="utf-8").read())
        # the checks the supervisor ran itself
        self.assertTrue(e.check_calls)


# ============================================================================ models / effort
class ModelVerification(Base):
    def test_fable_unavailable_blocks_class_without_fallback(self):
        e = self.env([task("A"), task("B", cls="S", scope=["docs/b.md"], major=False)])
        err = session("A", stop_hook=False, result_over={"is_error": True, "subtype": "error",
                                                         "result": "model claude-fable-5-2 is not available"})
        e.scripts["A"] = [err, err]
        e.scripts["REV-B"] = [err, err]
        e.scripts["B"] = [ok_build("B", files={"docs/b.md": "b\n"}, effort="high", commit="docs: add b")]
        status = e.run()
        self.assertEqual(status, "BLOCKED")
        self.assertTrue(set(e.state()["model_block"]) & {"F0", "F1", "F2"})
        self.assertTrue(all(l["model"] == F for l in e.launched if l["task"] == "A"))
        self.assertIn(e.tasks()["A"]["status"], ("CHECKPOINTED", "RETRY_WAIT"))
        # independent Sonnet work still ran; its Fable review is held (same model blocked), never downgraded
        self.assertIn(("B", "claude-sonnet-5-5"), [(l["task"], l["model"]) for l in e.launched])
        self.assertEqual(e.tasks()["B"]["status"], "REVIEW")
        self.assertTrue(all(l["model"] == F for l in e.launched if l["task"] in ("A", "REV-B")))
        self.assertEqual(len([l for l in e.launched if l["task"] == "REV-B"]), 1)  # held once Fable is blocked

    def test_silent_fallback_and_effort_mismatch_rejected(self):
        e = self.env([task("A"), task("B", prereqs=["A"])])
        e.scripts["A"] = [ok_build("A", model="claude-opus-5-5", files={"src/a/main.gd": "CONTENT_BY_OPUS\n"}),
                          ok_build("A", files={"src/a/main.gd": "by fable\n"})]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        e.scripts["B"] = [ok_build("B", effort="high", files={"src/b/main.gd": "CONTENT_WRONG_EFFORT\n"}),
                          ok_build("B")]
        e.scripts["REV-B"] = [pass_review(f"{EV}/B/test_log.txt")]
        status = e.run()
        self.assertEqual(status, "COMPLETE")
        kinds = [(x["task"], x["outcome"]) for x in e.events("session_end")]
        self.assertEqual(kinds, [("A", "model_mismatch"), ("A", "success"), ("REV-A", "success"),
                                 ("B", "effort_mismatch"), ("B", "success"), ("REV-B", "success")])
        self.assertTrue(e.procs[0].terminated)  # killed as soon as the wrong main-thread model appeared
        everything = git(e.repo, "log", "--all", "-p", "--format=")
        self.assertNotIn("CONTENT_WRONG_EFFORT", everything)  # reverted, never committed
        self.assertNotIn("CONTENT_BY_OPUS", everything)

    def test_unverified_effort_never_accepted(self):
        e = self.env([task("A")])
        e.scripts["A"] = [ok_build("A", stop_hook=False), ok_build("A", stop_hook=False)]
        status = e.run()
        self.assertEqual(status, "BLOCKED")
        self.assertIsNone(e.tasks()["A"]["commit"])
        self.assertNotIn("feat(core): implement the feature", e.log_subjects())

    def test_wrong_reviewer_model_not_accepted(self):
        e = self.env([task("A")])
        e.scripts["A"] = [ok_build("A")]
        e.scripts["REV-A"] = [review_session(lambda t: verdict(t, "PASS", evidence_path=f"{EV}/A/test_log.txt"),
                                             init={"model": "claude-opus-5-5"}, model="claude-opus-5-5"),
                              pass_review(f"{EV}/A/test_log.txt")]
        status = e.run()
        self.assertEqual(status, "COMPLETE")
        ends = [(x["task"], x["outcome"]) for x in e.events("session_end")]
        self.assertIn(("REV-A", "model_mismatch"), ends)
        self.assertEqual(len([v for v in e.tasks()["REV-A"]["verdicts"]]), 1)

    def test_init_rejects_api_key_and_mcp(self):
        e = self.env([task("A")])
        e.scripts["A"] = [session("A", init={"mcp_servers": [{"name": "x"}]}, so=builder_so("A"))]
        self.assertEqual(e.run(), "BLOCKED")
        self.assertEqual(e.state()["mission_block"]["kind"], "cli")


# ============================================================================ context management
class Context(Base):
    def test_thresholds_inject_messages_and_rotate(self):
        e = self.env([task("A")])
        rotate = [{"init": {}}, {"assistant": {"ctx": 270_000}}, {"sleep": 2},
                  {"assistant": {"ctx": 310_000}}, {"sleep": 2},
                  {"write": {"path": "development/autonomy/handovers/A.md", "content": "next: finish\n"}},
                  {"write": {"path": "src/a/part.gd", "content": "extends Node\n"}},
                  {"wait_for_message": "return the structured output with status partial"},
                  {"stop_hook": {}}, {"result": {"structured_output": builder_so("A", "partial")}}]
        e.scripts["A"] = [rotate, ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        sent = e.procs[0].sent
        self.assertTrue(any("65%" in s or "68%" in s for s in sent[1:]), sent)
        self.assertTrue(any("Finish the current small safe unit" in s for s in sent[1:]))
        self.assertIn("This is a continuation", e.procs[1].sent[0])
        self.assertIn("src/a/part.gd", git(e.repo, "show", "--name-only", "--format=", "dev/fourward-autonomy"))

    def test_hard_context_limit_kills_and_continues(self):
        e = self.env([task("A")])
        e.scripts["A"] = [[{"init": {}}, {"assistant": {"ctx": 390_000}}, {"hang": True}], ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        self.assertEqual(e.events("session_end")[0]["outcome"], "context_exhausted")

    def test_missing_context_telemetry_is_harmless(self):
        e = self.env([task("A")])
        s = [x for x in ok_build("A") if "assistant" not in x]
        e.scripts["A"] = [s]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        self.assertEqual(len(e.procs[0].sent), 1)


# ============================================================================ usage limits
def rate_rejected(reset, kind="five_hour"):
    return {"rate_limit": {"status": "rejected", "resetsAt": epoch(reset), "rateLimitType": kind,
                           "overageStatus": "rejected", "isUsingOverage": False}}


class Usage(Base):
    def test_known_reset_waits_then_restarts_same_task(self):
        e = self.env([task("A")])
        reset = START + dt.timedelta(hours=3)
        e.scripts["A"] = [[{"init": {}}, {"assistant": {"ctx": 30000}},
                           {"write": {"path": "src/a/wip.gd", "content": "extends Node\n"}},
                           rate_rejected(reset), {"hang": True}],
                          ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        second = [l for l in e.launched if l["task"] == "A"][1]
        self.assertGreaterEqual(second["at"], reset + dt.timedelta(seconds=300))
        self.assertLess(second["at"], reset + dt.timedelta(minutes=20))
        wip = git(e.repo, "show", "--name-only", "--format=", "backup/fourward-autonomy-wip~0")
        self.assertTrue(e.remote_sha("backup/fourward-autonomy-wip"))
        self.assertTrue(any(x["event"] == "usage_wait" for x in e.events()))
        self.assertIn("src/a/wip.gd", git(e.repo, "log", "--name-only", "--format=", "backup/fourward-autonomy-wip"))

    def _weekly(self, util, reset):
        return {"rate_limit": {"status": "allowed", "overageStatus": "rejected", "isUsingOverage": False,
                               "unifiedWindows": {"seven_day": {"status": "allowed", "utilization": util,
                                                                "resetsAt": epoch(reset)}}}}

    def test_weekly_reserve_cap_parks_launches_until_reset(self):
        """Owner reserve (D-021): at >= 97 % of the seven-day window no new session starts until it resets."""
        e = self.env([task("A", major=False), task("B", scope=["src/b/**"], major=False, prereqs=["A"])])
        reset = START + dt.timedelta(days=3)
        e.scripts["A"] = [ok_build("A", pre=[self._weekly(0.975, reset)])]
        e.scripts["B"] = [ok_build("B")]
        self.assertEqual(e.run(), "COMPLETE")
        b = [l for l in e.launched if l["task"] == "B"][0]
        self.assertGreaterEqual(b["at"], reset + dt.timedelta(seconds=300))
        self.assertLess(b["at"], reset + dt.timedelta(minutes=30))
        self.assertTrue(any(x["event"] == "usage_gate" and x.get("reason") == "weekly reserve cap" for x in e.events()))

    def test_weekly_below_cap_keeps_working(self):
        e = self.env([task("A", major=False), task("B", scope=["src/b/**"], major=False, prereqs=["A"])])
        e.scripts["A"] = [ok_build("A", pre=[self._weekly(0.96, START + dt.timedelta(days=3))])]
        e.scripts["B"] = [ok_build("B")]
        self.assertEqual(e.run(), "COMPLETE")
        a, b = [l["at"] for l in e.launched if l["task"] in ("A", "B")][:2]
        self.assertLess(b - a, dt.timedelta(hours=1))
        self.assertFalse(any(x["event"] == "usage_gate" for x in e.events()))

    def test_unknown_reset_uses_bounded_backoff(self):
        e = self.env([task("A")])
        err = session("A", stop_hook=False, result_over={"is_error": True, "result": "Claude usage limit reached"})
        e.scripts["A"] = [err, err, ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        at = [l["at"] for l in e.launched if l["task"] == "A"]
        self.assertGreaterEqual(at[1] - at[0], dt.timedelta(seconds=1800))
        self.assertGreaterEqual(at[2] - at[1], dt.timedelta(seconds=3600))

    def test_overlapping_limits_wait_for_latest(self):
        e = self.env([task("A")])
        r1, r2 = START + dt.timedelta(hours=2), START + dt.timedelta(hours=30)
        e.scripts["A"] = [[{"init": {}}, {"rate_limit": {"status": "allowed", "unifiedWindows": {
            "five_hour": {"status": "rejected", "resetsAt": epoch(r1)},
            "seven_day": {"status": "rejected", "resetsAt": epoch(r2)}}}}, {"hang": True}], ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        self.assertGreaterEqual([l for l in e.launched if l["task"] == "A"][1]["at"], r2)

    def test_model_scope_limit_lets_other_models_run(self):
        """Without a configured fallback a scoped limit parks only that model's classes."""
        e = self.env([task("A"), task("B", cls="S", scope=["docs/b.md"], major=False)], cfg_patch=[no_fallback])
        reset = START + dt.timedelta(hours=10)
        scope_hit = {"rate_limit": {"status": "allowed", "overageStatus": "rejected", "isUsingOverage": False,
                                    "usageScopes": {"claimed": {"usage_scope": "fab", "at_limit": True,
                                                                "resets_at": epoch(reset)}}}}
        e.scripts["A"] = [[{"init": {}}, scope_hit, {"hang": True}], ok_build("A")]
        e.scripts["B"] = [ok_build("B", files={"docs/b.md": "b\n"}, effort="high", commit="docs: add b")]
        e.scripts["REV-B"] = [pass_review(f"{EV}/B/test_log.txt"), ]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        order = [l["task"] for l in e.launched]
        self.assertLess(order.index("B"), [i for i, t in enumerate(order) if t == "A"][1])
        b_at = next(l["at"] for l in e.launched if l["task"] == "B")
        self.assertLess(b_at, reset)  # Sonnet work ran during the Fable-scope wait

    # ------------------------------------------------------------------ D-028 fallback while the Fable scope is capped
    def _fable_scope(self, util, reset, at_limit=False, rejected=False):
        info = {"status": "rejected" if rejected else "allowed", "overageStatus": "rejected", "isUsingOverage": False,
                "unifiedWindows": {"seven_day": {"status": "allowed", "utilization": 0.5, "resetsAt": epoch(reset)}},
                "usageScopes": {"claimed": {"usage_scope": "fab", "utilization": util, "at_limit": at_limit,
                                            "resets_at": epoch(reset)}, "others": {}}}
        if rejected:
            info.update({"rateLimitType": "seven_day_overage_included", "resetsAt": epoch(reset)})
        return {"rate_limit": info}

    def test_fable_scope_at_reserve_routes_f_work_to_fallback(self):
        e = self.env([task("A")])
        reset = START + dt.timedelta(days=5)
        e.scripts["A"] = [ok_build("A", pre=[self._fable_scope(0.98, reset)])]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        a = next(l for l in e.launched if l["task"] == "A")
        rev = next(l for l in e.launched if l["task"] == "REV-A")
        self.assertEqual((a["model"], a["effort"]), (F, "max"))
        self.assertEqual((rev["model"], rev["effort"]), (O, "max"))
        self.assertIn("--effort", rev["argv"])
        self.assertEqual(rev["env"]["CLAUDE_CODE_EFFORT_LEVEL"], "max")
        self.assertLess(rev["at"], reset)
        self.assertEqual([x.get("fallback") for x in e.events("launch")], [False, True])
        rec = json.load(open(os.path.join(e.paths.autonomy, "reviews", "REV-A-1.json"), encoding="utf-8"))
        self.assertEqual(rec["reviewer"], {"model": O, "effort": "max"})  # names the model that actually ran
        body = git(e.repo, "log", "-1", "--format=%B", "dev/fourward-autonomy")
        self.assertIn(f"Model: {F} effort max", body)  # the build itself ran on Fable
        self.assert_git_hygiene(e)

    def test_fable_scope_exhausted_task_continues_on_fallback(self):
        e = self.env([task("A")])
        reset = START + dt.timedelta(days=5)
        e.scripts["A"] = [[{"init": {}}, self._fable_scope(1.0, reset, at_limit=True, rejected=True), {"hang": True}],
                          ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        la = [l for l in e.launched if l["task"] == "A"]
        self.assertEqual([(l["model"], l["effort"]) for l in la], [(F, "max"), (O, "max")])
        self.assertLess(la[1]["at"] - la[0]["at"], dt.timedelta(hours=1))  # no wait for the Fable reset
        ex = e.state()["usage"]["exhausted"]
        self.assertIn("scope:fab", ex)
        self.assertNotIn("seven_day_overage_included", ex)  # the Fable-only limit is not treated as shared
        self.assertEqual(next(l for l in e.launched if l["task"] == "REV-A")["model"], O)

    def test_shared_limit_still_parks_fallback(self):
        e = self.env([task("A")])
        r = START + dt.timedelta(hours=4)
        hit = {"rate_limit": {"status": "allowed", "overageStatus": "rejected", "isUsingOverage": False,
                              "unifiedWindows": {"five_hour": {"status": "rejected", "resetsAt": epoch(r)}},
                              "usageScopes": {"claimed": {"usage_scope": "fab", "utilization": 0.99,
                                                          "at_limit": False, "resets_at": epoch(r)}}}}
        e.scripts["A"] = [[{"init": {}}, hit, {"hang": True}], ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        la = [l for l in e.launched if l["task"] == "A"]
        self.assertGreaterEqual(la[1]["at"], r)  # the five-hour window binds every model, fallback included

    def test_fallback_routing_follows_scope_and_reset(self):
        from fwa.telemetry import RunTelemetry
        e = self.env([task("A"), task("B", cls="S", scope=["docs/b.md"], major=False)])
        sup = e.make()
        a, b = sup.tasks.require("A"), sup.tasks.require("B")
        self.assertEqual(sup.route_for(a), (F, "max"))  # no observation yet: pinned model
        reset = START + dt.timedelta(hours=2)
        tel = RunTelemetry()
        tel.rate_limits.append({"usageScopes": {"claimed": {"usage_scope": "fab", "utilization": 0.99,
                                                            "at_limit": False, "resets_at": epoch(reset)}}})
        sup.record_usage(tel, F)
        self.assertEqual(sup.route_for(a), (O, "max"))
        self.assertEqual(sup.route_for(b), ("claude-sonnet-5-5", "high"))  # classes without a fallback unchanged
        tel = RunTelemetry()  # an Opus session reports the Fable scope under "others"
        tel.rate_limits.append({"usageScopes": {"others": {"fab": {"utilization": 0.96, "at_limit": False,
                                                                   "resets_at": epoch(reset)}}}})
        sup.record_usage(tel, O)
        self.assertNotIn(O, sup.st["usage"]["model_scopes"])
        self.assertEqual(sup.route_for(a), (F, "max"))  # below the owner reserve: back on Fable
        sup.st["usage"]["scope_usage"]["scope:fab"]["utilization"] = 0.99
        e.clock.sleep(3 * 3600)
        self.assertEqual(sup.route_for(a), (F, "max"))  # the scope reset: back on Fable
        u = sup.st["usage"]
        u["exhausted"]["scope:fab"] = iso(e.clock.now() + dt.timedelta(hours=1))
        self.assertEqual(sup.route_for(a), (O, "max"))
        self.assertIsNone(sup.usage_gate(a))
        u["model_scopes"][O] = "scope:opus"
        u["exhausted"]["scope:opus"] = iso(e.clock.now() + dt.timedelta(hours=2))
        self.assertEqual(sup.route_for(a), (F, "max"))  # fallback capped too: wait for the earliest pinned reset
        self.assertEqual(sup.usage_gate(a), parse_iso(u["exhausted"]["scope:fab"]))

    def test_backups_continue_during_quota_sleep(self):
        e = self.env([task("A")])
        reset = START + dt.timedelta(hours=5)
        calls = {"n": 0}

        def flaky(branch):
            calls["n"] += 1
            if calls["n"] <= 2:
                return PushResult(False, "network", "Could not resolve host: github.com")
            return None
        e.push_override = flaky
        e.scripts["A"] = [[{"init": {}}, {"write": {"path": "src/a/x.gd", "content": "x\n"}},
                           rate_rejected(reset), {"hang": True}], ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        ok = [x for x in e.events("push_verified") if x["branch"] == "backup/fourward-autonomy-wip"]
        self.assertTrue(ok)
        self.assertLess(parse_iso(ok[0]["at"]), reset)


# ============================================================================ billing / auth
class Billing(Base):
    def test_overage_kills_worker_and_blocks_mission(self):
        e = self.env([task("A")])
        e.scripts["A"] = [[{"init": {}}, {"rate_limit": {"status": "allowed", "isUsingOverage": True,
                                                         "overageStatus": "allowed"}}, {"hang": True}]]
        self.assertEqual(e.run(), "BLOCKED")
        self.assertEqual(e.state()["mission_block"]["kind"], "billing")
        self.assertEqual(len(e.launched), 1)

    def test_overage_enabled_detected_before_launch(self):
        e = self.env([task("A"), task("B")])
        e.scripts["A"] = [ok_build("A", post=[{"rate_limit": {"status": "allowed", "overageStatus": "allowed",
                                                                "isUsingOverage": False}}])]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "BLOCKED")
        self.assertEqual(e.state()["mission_block"]["kind"], "billing")
        self.assertEqual([l["task"] for l in e.launched], ["A"])

    def test_api_key_source_is_billing_violation(self):
        e = self.env([task("A")])
        e.scripts["A"] = [session("A", init={"apiKeySource": "ANTHROPIC_API_KEY"}, so=builder_so("A"))]
        self.assertEqual(e.run(), "BLOCKED")
        self.assertEqual(e.state()["mission_block"]["kind"], "billing")

    def test_auth_failure_blocks_before_launch(self):
        e = self.env([task("A")])
        e.probes.auth_ok = False
        self.assertEqual(e.run(), "BLOCKED")
        self.assertEqual(e.launched, [])
        self.assertEqual(e.state()["mission_block"]["kind"], "auth")

    def test_godot_auto_update_blocks(self):
        e = self.env([task("A")])
        e.probes.godot = "4.9.stable.steam"
        self.assertEqual(e.run(), "BLOCKED")
        self.assertEqual(e.state()["mission_block"]["kind"], "godot")


# ============================================================================ worker failures
class Failures(Base):
    def test_nonzero_exit_retried_with_backoff(self):
        e = self.env([task("A")])
        e.scripts["A"] = [[{"init": {}}, {"exit": 3}], ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        at = [l["at"] for l in e.launched if l["task"] == "A"]
        self.assertGreaterEqual(at[1] - at[0], dt.timedelta(seconds=60))

    def test_malformed_escalates_to_diagnosis_then_blocks(self):
        e = self.env([task("A"), task("B", prereqs=["A"])])
        bad = session("A", so={"task_id": "A", "status": "complete"})
        e.scripts["A"] = [bad, bad, bad, bad, bad, bad, bad]
        e.scripts["A-diagnose"] = [session("A-diagnose", writes={f"{EV}/A-diagnose/DIAGNOSIS.md": "root cause\n"},
                                           so=builder_so("A-diagnose", commit="docs(core): diagnose failures"))]
        status = e.run()
        self.assertEqual(status, "BLOCKED")
        t = e.tasks()
        self.assertEqual(t["A"]["status"], "BLOCKED")
        self.assertEqual(t["A-diagnose"]["status"], "PASSED")
        self.assertEqual(t["B"]["status"], "PENDING")
        self.assertNotIn("B", [l["task"] for l in e.launched])
        self.assertIn("root cause", e.procs[-1].sent[0])  # diagnosis fed into the next attempt
        self.assertTrue(os.path.exists(e.paths.a("BLOCKERS.md")))

    def test_success_claim_with_failing_checks_rejected(self):
        e = self.env([task("A")])
        e.check_results["IMPORT"] = (1, "SCRIPT ERROR: Parse Error: bad token")
        e.scripts["A"] = [ok_build("A")] * 1
        e.scripts["A"] += [ok_build("A")]

        def fix_checks(task_, inv):
            e.check_results["IMPORT"] = (0, "ok")
            return ok_build("A")
        e.scripts["A"].append(fix_checks)
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        t = e.tasks()["A"]
        self.assertEqual(t["fingerprints"].get("check:godot_import:script-error-parse-error-bad-token"), 2)
        self.assertEqual(t["sessions"], 3)

    def test_blocked_task_stops_dependents_independent_work_continues(self):
        e = self.env([task("A"), task("B", prereqs=["A"]), task("C", phase="01")], phases=("00", "01"))
        e.scripts["A"] = [session("A", so=builder_so("A", "blocked", blocker={"kind": "hardware",
                                                                             "detail": "needs a gamepad"}))]
        e.scripts["C"] = [ok_build("C")]
        e.scripts["REV-C"] = [pass_review(f"{EV}/C/test_log.txt")]
        self.assertEqual(e.run(), "BLOCKED")
        t = e.tasks()
        self.assertEqual((t["A"]["status"], t["B"]["status"], t["C"]["status"]), ("BLOCKED", "PENDING", "PASSED"))
        self.assertIn("B", open(e.paths.a("BLOCKERS.md"), encoding="utf-8").read())

    # ---------------------------------------------------------------- deferred targets (owner decision D-030)
    GAP = "p99 4.221 ms against 4.165 ms on the GPU proxy; tried batching; next: cut effect overdraw"

    def _deferring(self, tid):
        files = {f"src/{tid.lower()}/main.gd": "extends Node\n", f"{EV}/{tid}/test_log.txt": "tests: 3 passed\n"}
        return session(tid, writes=files, so=builder_so(tid, "blocked", blocker={"kind": "deferrable", "detail": self.GAP},
                                                        evidence=[f"{EV}/{tid}/test_log.txt"]))

    def _prompt(self, e, tid):
        runs = sorted(d for d in os.listdir(e.paths.workers) if d.split("-", 1)[1].startswith(f"{tid}-s"))
        return open(os.path.join(e.paths.workers, runs[-1], "prompt.md"), encoding="utf-8").read()

    def test_deferrable_gap_is_reviewed_recorded_and_the_mission_continues(self):
        e = self.env([task("A"), task("B", prereqs=["A"])])
        e.scripts["A"] = [self._deferring("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        e.scripts["B"] = [ok_build("B")]
        e.scripts["REV-B"] = [pass_review(f"{EV}/B/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        t = e.tasks()
        self.assertEqual((t["A"]["status"], t["B"]["status"]), ("PASSED", "PASSED"))
        self.assertEqual(t["A"]["deferred"]["status"], "OPEN")
        self.assertIn(self.GAP, open(e.paths.a("DEFERRED.md"), encoding="utf-8").read())
        self.assertFalse(os.path.exists(e.paths.a("BLOCKERS.md")))
        self.assertEqual([x["task"] for x in e.events("deferred")], ["A"])
        self.assertIn("Open deferred items (owner decision D-030)", self._prompt(e, "REV-A"))
        self.assertNotIn("Open deferred items", self._prompt(e, "B"))  # another lineage is not told
        self.assertIn("feat(core): implement the feature", e.log_subjects())
        self.assert_git_hygiene(e)

    def test_deferrable_claim_with_failing_checks_is_a_failure_not_a_deferral(self):
        e = self.env([task("A")])
        e.check_results["IMPORT"] = (1, "SCRIPT ERROR: Parse Error: bad token")

        def fixed(task_, inv):
            e.check_results["IMPORT"] = (0, "ok")
            return ok_build("A")
        e.scripts["A"] = [self._deferring("A"), fixed]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        t = e.tasks()["A"]
        self.assertIsNone(t.get("deferred"))
        self.assertFalse(e.events("deferred"))
        self.assertEqual(t["fingerprints"].get("check:godot_import:script-error-parse-error-bad-token"), 1)

    def test_gate_may_mark_a_deferred_criterion_and_records_it(self):
        e = self.env([task("A"), gate_task(prereqs=["A"])], phases=("00",))
        e.scripts["A"] = [self._deferring("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]

        def gate_v(t):
            crit = [{"id": "AC1", "requirement": t["acceptance"][0], "status": "DEFERRED",
                     "evidence": [f"{EV}/A/test_log.txt"], "notes": "p99 4.221 ms against 4.165 ms, deferred (D-030)"}]
            return verdict(t, "PASS", criteria=crit)
        e.scripts["GATE-00"] = [review_session(gate_v)]
        self.assertEqual(e.run(), "COMPLETE")
        ph = json.load(open(e.paths.tasks))["phases"]["00"]
        self.assertEqual((ph["status"], ph["deferred_open"]), ("ACCEPTED", ["A"]))
        self.assertIn("Open deferred items (owner decision D-030)", self._prompt(e, "GATE-00"))

    def test_deferred_criterion_without_a_deferred_item_is_rejected(self):
        e = self.env([task("A")])
        e.scripts["A"] = [ok_build("A")]

        def sneaky(t):
            crit = [{"id": "AC1", "requirement": t["acceptance"][0], "status": "DEFERRED",
                     "evidence": [f"{EV}/A/test_log.txt"], "notes": "too slow, deferring it myself"}]
            return verdict(t, "PASS", criteria=crit)
        e.scripts["REV-A"] = [review_session(sneaky), pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        rej = e.events("verdict_rejected")
        self.assertTrue(rej and "no deferred item" in " ".join(rej[0]["errors"]))

    def test_idle_hang_is_killed_and_retried(self):
        e = self.env([task("A")])
        e.scripts["A"] = [[{"init": {}}, {"hang": True}], ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        self.assertEqual(e.events("session_end")[0]["outcome"], "timeout")

    def test_out_of_scope_write_quarantined(self):
        e = self.env([task("A")])
        e.scripts["A"] = [ok_build("A", files={"src/a/x.gd": "x\n", "src/other/evil.gd": "evil\n"}), ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        self.assertFalse(os.path.exists(os.path.join(e.repo, "src/other/evil.gd")))
        self.assertTrue([x for x in e.events("restored") if x["reason"] == "quarantined"])
        self.assertNotIn("src/other/evil.gd", git(e.repo, "log", "--all", "--name-only", "--format="))

    def test_protected_and_reference_edits_restored(self):
        e = self.env([task("A")])
        e.scripts["A"] = [ok_build("A", files={"src/a/x.gd": "x\n",
                                               "tools/fourward_autonomy/marker.txt": "hacked\n",
                                               "Fourward_Development_Pack_V5_3/MASTER_PROMPT.md": "weakened\n"}),
                          ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        self.assertEqual(e.file("tools/fourward_autonomy/marker.txt"), "controller\n")
        self.assertEqual(e.file("Fourward_Development_Pack_V5_3/MASTER_PROMPT.md"), "# pack\n")
        self.assertEqual(e.tasks()["A"]["fingerprints"].get("protected-path-modified"), 1)

    def test_secret_in_work_never_committed(self):
        e = self.env([task("A")])
        leak = "var key = \"sk-ant-api03-" + "Q" * 40 + "\"\n"
        e.scripts["A"] = [ok_build("A", files={"src/a/x.gd": leak}), ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        allobjs = git(e.repo, "log", "--all", "-p", "--format=")
        self.assertNotIn("sk-ant-" + "api03-QQQQ", allobjs)
        self.assertEqual(e.tasks()["A"]["fingerprints"].get("content-secret"), 1)

    def test_large_file_never_committed(self):
        e = self.env([task("A")], cfg_patch=[lambda c: c["git"].update(max_file_mb=0.001)])
        e.scripts["A"] = [ok_build("A", files={"src/a/big.gd": "x" * 5000}), ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        self.assertNotIn("src/a/big.gd", git(e.repo, "log", "--all", "--name-only", "--format="))

    def test_disk_low_blocks(self):
        e = self.env([task("A")])
        e.probes.disk = 2.0
        self.assertEqual(e.run(), "BLOCKED")
        self.assertEqual(e.launched, [])

    def test_owner_changes_never_overwritten(self):
        e = self.env([task("A"), task("B", scope=["src/b/**"])])

        def owner_edit():
            p = os.path.join(e.repo, "src/b/owner.gd")
            os.makedirs(os.path.dirname(p), exist_ok=True)
            open(p, "w").write("owner work\n")
        e.clock.at(START + dt.timedelta(hours=1), owner_edit)  # owner edits while the supervisor waits
        e.scripts["A"] = [[{"init": {}}, rate_rejected(START + dt.timedelta(hours=3)), {"hang": True}], ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        status = e.run()
        self.assertEqual(e.file("src/b/owner.gd"), "owner work\n")
        self.assertNotIn("src/b/owner.gd", git(e.repo, "log", "--all", "--name-only", "--format="))
        self.assertEqual(e.tasks()["B"]["status"], "BLOCKED")
        self.assertEqual(status, "BLOCKED")


# ============================================================================ stop / expiry / restart
class StopExpiryRestart(Base):
    def test_stop_while_waiting(self):
        e = self.env([task("A")])
        reset = START + dt.timedelta(hours=8)
        e.scripts["A"] = [[{"init": {}}, rate_rejected(reset), {"hang": True}]]
        e.clock.at(START + dt.timedelta(hours=2), lambda: open(e.paths.stop_file, "w").write("{}"))
        self.assertEqual(e.run(), "STOPPED")
        self.assertLess(e.clock.now(), reset)
        self.assertEqual(json.load(open(e.paths.arm))["status"], "stopped")
        # no automatic resume after an explicit stop (even if STOP file is removed without `resume`)
        os.remove(e.paths.stop_file)
        self.assertEqual(e.run(), "REFUSED")

    def test_stop_while_running_graceful(self):
        e = self.env([task("A")])
        e.scripts["A"] = [[{"init": {}}, {"write": {"path": "src/a/half.gd", "content": "x\n"}},
                           {"wait_for_message": "Stop now"},
                           {"write": {"path": "development/autonomy/handovers/A.md", "content": "stopped\n"}},
                           {"stop_hook": {}}, {"result": {"structured_output": builder_so("A", "partial")}}]]
        e.clock.at(START + dt.timedelta(minutes=5), lambda: open(e.paths.stop_file, "w").write("{}"))
        self.assertEqual(e.run(), "STOPPED")
        self.assertIn("src/a/half.gd", git(e.repo, "log", "--name-only", "--format=", "backup/fourward-autonomy-wip"))
        self.assertEqual(e.remote_sha("backup/fourward-autonomy-wip"),
                         git(e.repo, "rev-parse", "backup/fourward-autonomy-wip"))

    def test_stop_while_running_ignored_then_killed(self):
        e = self.env([task("A")])
        e.scripts["A"] = [[{"init": {}}, {"hang": True}]]
        e.clock.at(START + dt.timedelta(minutes=5), lambda: open(e.paths.stop_file, "w").write("{}"))
        self.assertEqual(e.run(), "STOPPED")
        self.assertTrue(e.procs[0].terminated)
        self.assertEqual(e.tasks()["A"]["status"], "STOPPED")

    def test_expiry_while_waiting_and_running(self):
        e = self.env([task("A")], expiry_hours=3)
        e.scripts["A"] = [[{"init": {}}, rate_rejected(START + dt.timedelta(hours=10)), {"hang": True}]]
        self.assertEqual(e.run(), "EXPIRED")
        self.assertLessEqual(e.clock.now(), START + dt.timedelta(hours=3, minutes=10))
        e2 = self.env([task("A")], expiry_hours=1)
        e2.scripts["A"] = [[{"init": {}}, {"hang": True}]]
        e2.cfg["worker"]["idle_timeout_s"] = 99999
        self.assertEqual(e2.run(), "EXPIRED")
        self.assertTrue(e2.procs[0].terminated)
        self.assertEqual(e2.run(), "REFUSED")

    def test_crash_restart_reconciles_partial_edits(self):
        e = self.env([task("A")])
        e.scripts["A"] = [[{"init": {}}, {"write": {"path": "src/a/partial.gd", "content": "x\n"}},
                           {"hang": True}]]

        class Crash(Exception):
            pass

        def crash():
            raise Crash()
        e.clock.at(START + dt.timedelta(minutes=3), crash)
        with self.assertRaises(Crash):
            e.run()
        st = e.state()
        self.assertEqual(st["worker"]["task"], "A")
        e.fake_stale_lock()
        e.scripts["A"] = [ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        self.assertTrue(e.events("reconcile_interrupted"))
        self.assertIn("src/a/partial.gd", git(e.repo, "show", "--name-only", "--format=", "dev/fourward-autonomy"))

    def test_stale_lock_and_duplicate_supervisor(self):
        e = self.env([task("A")])
        os.makedirs(os.path.dirname(e.paths.lock), exist_ok=True)
        with open(e.paths.lock, "w") as f:
            json.dump({"pid": 999999, "create_time": 1, "host": None}, f)
        e.scripts["A"] = [ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        from fwa import proc
        pid, ct = proc.current_identity()
        with open(e.paths.lock, "w") as f:
            json.dump({"pid": pid, "create_time": ct}, f)
        self.assertEqual(e.make().run(), "LOCKED")

    def test_integrity_change_after_arming_blocks(self):
        e = self.env([task("A")])
        with open(os.path.join(e.repo, "tools/fourward_autonomy/marker.txt"), "w") as f:
            f.write("owner edited controller without re-arming\n")
        self.assertEqual(e.run(), "BLOCKED")
        self.assertEqual(e.launched, [])

    def test_not_armed_refuses(self):
        e = self.env([task("A")], arm=False)
        self.assertEqual(e.run(), "REFUSED")


# ============================================================================ git durability (12)
class GitDurability(Base):
    def test_network_outage_backoff_and_backup_lag_pause(self):
        e = self.env([task("A"), task("B")])
        down = {"until": START + dt.timedelta(hours=3)}

        def outage(branch):
            if e.clock.now() < down["until"]:
                return PushResult(False, "network", "fatal: unable to access: Could not resolve host")
            return None
        e.push_override = outage
        e.scripts["A"] = [ok_build("A", pre=[{"sleep": 4000}])]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        e.scripts["B"] = [ok_build("B")]
        e.scripts["REV-B"] = [pass_review(f"{EV}/B/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        b_at = next(l["at"] for l in e.launched if l["task"] == "B")
        self.assertGreaterEqual(b_at, down["until"])  # new work paused while backup lag exceeded 1 h
        self.assertEqual(e.remote_sha("dev/fourward-autonomy"), git(e.repo, "rev-parse", "dev/fourward-autonomy"))
        self.assert_git_hygiene(e)

    def test_divergence_and_auth_failure_never_force(self):
        e = self.env([task("A")], expiry_hours=4)
        # someone else pushed to the green branch: remote has a commit local does not
        other = os.path.join(e.tmp, "other")
        git(e.tmp, "clone", "-q", e.remote, other)
        git(other, "config", "user.email", "o@example.invalid")
        git(other, "config", "user.name", "O")
        git(other, "switch", "-q", "-c", "dev/fourward-autonomy")
        open(os.path.join(other, "foreign.txt"), "w").write("x\n")
        git(other, "add", "foreign.txt")
        git(other, "commit", "-q", "-m", "chore: foreign")
        git(other, "push", "-q", "origin", "dev/fourward-autonomy")
        foreign = git(other, "rev-parse", "HEAD")
        e.scripts["A"] = [ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        e.run()
        self.assertEqual(e.remote_sha("dev/fourward-autonomy"), foreign)  # never overwritten
        st = e.state()
        self.assertEqual(st["backup"]["block"]["kind"], "diverged")
        self.assert_git_hygiene(e)

    def test_pre_push_guard_refuses_main_and_force(self):
        e = self.env([task("A")])
        p = git(e.repo, "push", "origin", "dev/fourward-autonomy:main", check=False)
        self.assertEqual(e.remote_sha("main"), e.main_sha)
        from fwa.gitops import Git, GitError
        g = Git(e.repo, e.cfg["git"], e.paths.r("git"))
        with self.assertRaises(GitError):
            g.run("push", "--force", "origin", "dev/fourward-autonomy")
        r = g.push("main")
        self.assertEqual(r.kind, "forbidden")

    def test_index_lock_waits_never_deletes(self):
        e = self.env([task("A")])
        lock = os.path.join(e.repo, ".git", "index.lock")
        open(lock, "w").close()
        waited = []

        def sleeper(s):
            waited.append(s)
            if len(waited) == 3:
                os.remove(lock)  # the other git process finishes
        from fwa.gitops import Git
        g = Git(e.repo, e.cfg["git"], e.paths.r("git"), sleep=sleeper)
        open(os.path.join(e.repo, "src", "new.gd"), "w").write("x\n")
        g.run("add", "--", "src/new.gd")
        self.assertEqual(len(waited), 3)
        g.run("reset", "-q", "--", "src/new.gd")

    def test_wip_snapshot_touches_neither_index_nor_worktree(self):
        e = self.env([task("A")])
        from fwa.gitops import Git
        g = Git(e.repo, e.cfg["git"], e.paths.r("git"))
        open(os.path.join(e.repo, "src", "existing.gd"), "a").write("# owner edit\n")
        open(os.path.join(e.repo, "src", "staged.gd"), "w").write("s\n")
        git(e.repo, "add", "src/staged.gd")
        before = (git(e.repo, "status", "--porcelain"), git(e.repo, "diff", "--cached"))
        sha = g.commit_wip(["src/existing.gd"], "chore(wip): checkpoint test\n\nWIP")
        self.assertEqual((git(e.repo, "status", "--porcelain"), git(e.repo, "diff", "--cached")), before)
        self.assertIn("owner edit", git(e.repo, "show", f"{sha}:src/existing.gd"))
        self.assertNotIn("src/staged.gd", git(e.repo, "show", "--name-only", "--format=", sha))
        self.assertEqual(g.branch(), "dev/fourward-autonomy")

    def test_interruption_between_commit_and_push_recovers(self):
        e = self.env([task("A"), task("B")])
        state = {"fail": True}

        def crash_on_green(branch):
            if branch == "dev/fourward-autonomy" and state["fail"]:
                state["fail"] = False
                raise KeyboardInterrupt  # power loss right after the green commit, before the push
            return None
        e.push_override = crash_on_green
        e.scripts["A"] = [ok_build("A")]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        with self.assertRaises(KeyboardInterrupt):
            e.run()
        e.fake_stale_lock()
        local = git(e.repo, "rev-parse", "dev/fourward-autonomy")
        self.assertNotEqual(e.remote_sha("dev/fourward-autonomy"), local)
        e.scripts["B"] = [ok_build("B")]
        e.scripts["REV-B"] = [pass_review(f"{EV}/B/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        self.assertEqual(e.tasks()["A"]["status"], "PASSED")
        self.assertEqual(e.remote_sha("dev/fourward-autonomy"), git(e.repo, "rev-parse", "dev/fourward-autonomy"))

    def test_restore_from_remote(self):
        e = self.env([task("A")])
        e.scripts["A"] = [ok_build("A", files={"src/a/runner.gd": "extends Node\n# restored\n"})]
        e.scripts["REV-A"] = [pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        clone = os.path.join(e.tmp, "restore")
        git(e.tmp, "clone", "-q", "--branch", "dev/fourward-autonomy", e.remote, clone)
        self.assertEqual(open(os.path.join(clone, "src/a/runner.gd")).read(), "extends Node\n# restored\n")
        self.assertTrue(os.path.exists(os.path.join(clone, "development/autonomy/tasks.json")))


# ============================================================================ review loop (13)
class ReviewLoop(Base):
    def test_generic_hud_rejected_repaired_rereviewed(self):
        e = self.env([task("HUD", cls="F1", visual=True, scope=["ui/hud/**"])])
        ref = "Fourward_Development_Pack_V5_3/references/approved_pitch/page_04.png"

        def capture_build(task_id, name):
            def f(t, inv):
                s = ok_build(task_id, files={"ui/hud/hud.tscn": f"[gd_scene]\n; {name}\n"})
                p = os.path.join(e.repo, EV, task_id, "hud.png")
                os.makedirs(os.path.dirname(p), exist_ok=True)
                open(p, "wb").write(PNG)
                os.utime(p, (e.clock.now().timestamp(), e.clock.now().timestamp()))
                return s
            return f
        e.scripts["HUD"] = [capture_build("HUD", "generic")]
        fix_id = "HUD-fix1-1"
        e.scripts[fix_id] = [capture_build(fix_id, "pitch")]
        e.scripts["REV-HUD"] = [
            review_session(lambda t: verdict(t, "NEEDS_FIX", issues=[issue("generic-hud", files=["ui/hud/hud.tscn"])],
                                             images=[ref, f"{EV}/HUD/hud.png"])),
            review_session(lambda t: verdict(t, "PASS", evidence_path=f"{EV}/{fix_id}/hud.png",
                                             images=[ref, f"{EV}/{fix_id}/hud.png"]))]
        self.assertEqual(e.run(), "COMPLETE")
        t = e.tasks()
        self.assertEqual(t[fix_id]["class"], "F2")
        self.assertEqual(t[fix_id]["issues"][0]["fingerprint"], "generic-hud")
        self.assertIn("pitch", e.file("ui/hud/hud.tscn"))
        self.assertIn("pitch", git(e.repo, "show", "dev/fourward-autonomy:ui/hud/hud.tscn"))
        q = json.load(open(e.paths.a("QUALITY_ISSUES.json")))
        self.assertEqual(q["issues"][0]["status"], "CLOSED_BY_PASSING_REVIEW")
        self.assertIn("NEEDS_FIX", open(e.paths.a("VISUAL_REVIEW.md")).read())

    def test_missing_or_stale_capture_rejected(self):
        e = self.env([task("V", visual=True, scope=["ui/**"])])
        ref = "Fourward_Development_Pack_V5_3/references/approved_pitch/page_04.png"
        e.scripts["V"] = [ok_build("V", files={"ui/x.tscn": "x\n"})]
        old = os.path.join(e.repo, EV, "old.png")
        os.makedirs(os.path.dirname(old), exist_ok=True)
        open(old, "wb").write(PNG)
        os.utime(old, (START.timestamp() - 86400, START.timestamp() - 86400))
        e.scripts["REV-V"] = [
            review_session(lambda t: verdict(t, "PASS", evidence_path=f"{EV}/V/test_log.txt",
                                             images=[ref, f"{EV}/V/missing.png"])),
            review_session(lambda t: verdict(t, "PASS", evidence_path=f"{EV}/V/test_log.txt",
                                             images=[ref, f"{EV}/old.png"])),
            review_session(lambda t: verdict(t, "BLOCKED", blocked_reason="rendering unavailable: no GPU session",
                                             criteria=[{"id": "AC1", "requirement": "x", "status": "BLOCKED",
                                                        "evidence": [], "notes": "could not render"}]))]
        self.assertEqual(e.run(), "BLOCKED")
        recs = sorted(os.listdir(e.paths.a("reviews")))
        valid = [json.load(open(e.paths.a("reviews", r)))["valid"] for r in recs]
        self.assertEqual(valid, [False, False, True])
        self.assertEqual(e.tasks()["V"]["status"], "BLOCKED")
        self.assertIsNone(e.tasks()["V"]["commit"])

    def test_malformed_verdict_and_wrong_sha_rejected(self):
        e = self.env([task("A")])
        e.scripts["A"] = [ok_build("A")]
        e.scripts["REV-A"] = [
            review_session(lambda t: verdict(t, "PASS", reviewed_sha="deadbeef")),
            review_session(lambda t: {k: v for k, v in verdict(t, "PASS").items() if k != "reason"}),
            pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        self.assertEqual([v["valid"] for v in e.tasks()["REV-A"]["verdicts"]], [False, True])
        self.assertEqual(e.events("session_end")[2]["outcome"], "malformed")

    def test_gate_fails_visual_perf_then_repairs_phase(self):
        e = self.env([plan_task(), gate_task(visual=True)], phases=("00",))
        e.scripts["PLAN-00"] = [plan_session([proposal("core")])]
        e.scripts["00-core"] = [ok_build("00-core", files={"src/core/a.gd": "a\n"})]
        e.scripts["REV-00-core"] = [pass_review(f"{EV}/00-core/test_log.txt")]
        ref = "Fourward_Development_Pack_V5_3/references/approved_pitch/page_04.png"
        e.scripts["GATE-00-fix1-1"] = [ok_build("GATE-00-fix1-1", files={"src/core/a.gd": "a fixed\n"},
                                                commit="perf(core): reduce frame time")]

        def gate_pass(t):
            p = os.path.join(e.repo, EV, "GATE-00", "cap.png")
            os.makedirs(os.path.dirname(p), exist_ok=True)
            open(p, "wb").write(PNG)
            os.utime(p, (e.clock.now().timestamp(), e.clock.now().timestamp()))
            return verdict(t, "PASS", evidence_path=f"{EV}/GATE-00/cap.png", images=[ref, f"{EV}/GATE-00/cap.png"])
        e.scripts["GATE-00"] = [
            review_session(lambda t: verdict(t, "NEEDS_FIX", issues=[issue("frame-time-over-budget",
                                                                           files=["src/core/a.gd"])])),
            review_session(gate_pass)]
        self.assertEqual(e.run(), "COMPLETE")
        t = e.tasks()
        self.assertIn("src/core/**", t["GATE-00-fix1-1"]["scope"])
        self.assertIn("fix(phase-00): resolve phase 00 gate findings", e.log_subjects())

    def test_repeated_defect_escalates_to_diagnosis_then_blocks(self):
        e = self.env([task("A"), task("Z", phase="01")], phases=("00", "01"))
        e.scripts["A"] = [ok_build("A")]
        needs = review_session(lambda t: verdict(t, "NEEDS_FIX", issues=[issue("hud-wrong-palette")]))
        e.scripts["REV-A"] = [needs] * 5
        for c in range(1, 5):
            e.scripts[f"A-fix{c}-1"] = [ok_build(f"A-fix{c}-1", files={"src/a/main.gd": f"try {c}\n"},
                                                 commit="fix(core): retry palette")]
        e.scripts["A-diagnose"] = [session("A-diagnose", writes={f"{EV}/A-diagnose/DIAGNOSIS.md": "palette root\n"},
                                           so=builder_so("A-diagnose", commit="docs(core): diagnose palette"))]
        e.scripts["Z"] = [ok_build("Z")]
        e.scripts["REV-Z"] = [pass_review(f"{EV}/Z/test_log.txt")]
        self.assertEqual(e.run(), "BLOCKED")
        t = e.tasks()
        self.assertEqual(t["A"]["status"], "BLOCKED")
        self.assertEqual(t["A-diagnose"]["status"], "PASSED")
        self.assertEqual(t["Z"]["status"], "PASSED")  # genuinely independent work continued
        self.assertTrue(t["A"]["diagnosed"])

    def test_quota_during_review_resumes_review(self):
        e = self.env([task("A")])
        e.scripts["A"] = [ok_build("A")]
        reset = START + dt.timedelta(hours=4)
        e.scripts["REV-A"] = [[{"init": {}}, rate_rejected(reset), {"hang": True}],
                              pass_review(f"{EV}/A/test_log.txt")]
        self.assertEqual(e.run(), "COMPLETE")
        rev = [l for l in e.launched if l["task"] == "REV-A"]
        self.assertGreaterEqual(rev[1]["at"], reset)

    def test_plan_validation_rejects_unsafe_plans(self):
        e = self.env([plan_task(), gate_task()], phases=("00",))
        e.scripts["PLAN-00"] = [
            plan_session([proposal("ctl", scope=["tools/dev/**"])]),
            plan_session([proposal("net", cls="S", scope=["src/net/**"])]),
            plan_session([proposal("bk", spec_refs=["Fourward_Development_Pack_V5_3/10_FUTURE_BACKLOG.md"])]),
            plan_session([proposal("ok", scope=["src/ok/**"]), proposal("bad", scope=["../outside/**"])]),
        ]
        e.scripts["PLAN-00-diagnose"] = [session("PLAN-00-diagnose", so=builder_so("PLAN-00-diagnose",
                                                                                  commit="docs: diagnose plan"),
                                                 writes={f"{EV}/PLAN-00-diagnose/DIAGNOSIS.md": "x\n"})]
        status = e.run()
        self.assertEqual(status, "BLOCKED")
        fps = e.tasks()["PLAN-00"]["fingerprints"]
        self.assertEqual(fps.get("invalid-plan"), 4)
        self.assertEqual(e.tasks()["PLAN-00"]["status"], "BLOCKED")
        self.assertEqual(set(e.tasks()), {"PLAN-00", "GATE-00", "PLAN-00-diagnose"})


if __name__ == "__main__":
    unittest.main()
