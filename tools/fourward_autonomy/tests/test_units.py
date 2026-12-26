"""Unit tests: globbing, commit messages, telemetry classification, quotas, verdicts, task DAG, locks, process control."""
from __future__ import annotations

import datetime as dt
import json
import os
import subprocess
import sys
import tempfile
import time
import unittest

from harness import F, START, epoch, task  # noqa: F401  (sets FOURWARD_MOCK_ONLY)

from fwa import proc
from fwa.clock import SimClock
from fwa.gitops import validate_commit_message
from fwa.lock import LockHeld, SupervisorLock
from fwa.review import validate_verdict
from fwa.schema import validate as schema_validate
from fwa.tasks import TaskStore
from fwa.telemetry import RunTelemetry, classify
from fwa.util import (append_jsonl, glob_to_regex, matches_any, read_json, read_json_with_backup, redact,
                      secret_hits, atomic_write_json)
from fwa.worker import ClaudeProcess, Invocation, build_invocation, sanitized_env

SCHEMAS = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))),
                       "development", "autonomy", "schemas")
WORKER_SCHEMA = json.load(open(os.path.join(SCHEMAS, "worker_result.schema.json")))
VERDICT_SCHEMA = json.load(open(os.path.join(SCHEMAS, "review_verdict.schema.json")))


def tel_with(*events, hooks=()):
    t = RunTelemetry()
    for e in events:
        t.feed(e)
    for h in hooks:
        t.feed_hook(h)
    return t


def init(model=F, **kw):
    return {"type": "system", "subtype": "init", "model": model, "permissionMode": "default", "tools": [],
            "mcp_servers": [], "apiKeySource": "none", **kw}


def result(so=None, **kw):
    r = {"type": "result", "subtype": "success", "is_error": False, "usage": {"fallback_credit": None}}
    if so is not None:
        r["structured_output"] = so
    r.update(kw)
    return r


def stop_hook(model=F, effort="max"):
    return {"input": {"hook_event_name": "Stop", "model": model, "effort": {"level": effort},
                      "context_window": {"context_window_size": 1000000}}}


SO = {"task_id": "T", "status": "complete", "summary": "s", "changed_files": [], "tests": [], "evidence": [],
      "commit_message": "feat: x", "next_action": "none"}


class GlobAndRedaction(unittest.TestCase):
    def test_globs(self):
        self.assertTrue(matches_any("src/core/a.gd", ["src/**"]))
        self.assertTrue(matches_any("a.import", ["**/*.import"]))
        self.assertTrue(matches_any("x/y/a.import", ["**/*.import"]))
        self.assertFalse(matches_any("src/a.gd", ["src/*/a.gd"]))
        self.assertTrue(matches_any(".gitignore", [".gitignore"]))
        self.assertTrue(matches_any("SRC/A.GD", ["src/*.gd"]))  # Windows: case-insensitive
        self.assertFalse(matches_any("srcx/a.gd", ["src/**"]))
        self.assertTrue(glob_to_regex("tools/dev/**").match("tools/dev/godot"))

    def test_redaction_and_secret_hits(self):
        tok = "sk-ant-oat01-" + "A" * 40
        self.assertNotIn(tok, redact(f"token={tok}"))
        self.assertTrue(secret_hits(f"x {tok} y"))
        self.assertTrue(secret_hits("ghp_" + "a" * 36))
        self.assertTrue(secret_hits("-----BEGIN OPENSSH " + "PRIVATE KEY-----"))
        self.assertTrue(secret_hits("owner is someone@example.com", ["someone@example.com"]))
        self.assertFalse(secret_hits("extends Node\nvar speed := 10.0\n"))
        self.assertNotIn(os.path.expanduser("~"), redact(os.path.expanduser("~") + "\\x"))

    def test_atomic_json_backup_recovery(self):
        d = tempfile.mkdtemp()
        p = os.path.join(d, "s.json")
        atomic_write_json(p, {"v": 1}, keep_backup=True)
        atomic_write_json(p, {"v": 2}, keep_backup=True)
        with open(p, "w") as f:
            f.write("{corrupt")  # power loss mid-write of a non-atomic writer
        data, src = read_json_with_backup(p)
        self.assertEqual((data, src), ({"v": 1}, "backup"))

    def test_log_rotation_cap(self):
        d = tempfile.mkdtemp()
        p = os.path.join(d, "log.jsonl")
        for i in range(400):
            append_jsonl(p, {"i": i, "pad": "x" * 100}, max_bytes=10_000)
        self.assertLessEqual(os.path.getsize(p), 10_000 + 200)
        self.assertTrue(os.path.exists(p + ".1"))


class CommitMessages(unittest.TestCase):
    def test_valid(self):
        for m in ("feat(movement): implement lane switching", "fix: correct drift", "chore(wip): checkpoint T1 x",
                  "docs(autonomy): accept phase 00 gate\n\nbody", "feat(net)!: change protocol"):
            self.assertEqual(validate_commit_message(m), [], m)

    def test_invalid(self):
        for m in ("Added stuff", "feat: added lanes", "feat: add lanes.", "update: x", "feat(x): y\nno blank",
                  "feat: " + "x" * 120):
            self.assertTrue(validate_commit_message(m), m)


class Classification(unittest.TestCase):
    def c(self, tel, code=0, killed=None, model=F, effort="max", req=True, validator=None):
        return classify(tel, code, killed, model, effort, req, validator)

    def test_success_requires_verified_effort(self):
        self.assertEqual(self.c(tel_with(init(), result(SO), hooks=[stop_hook()])).kind, "success")
        self.assertEqual(self.c(tel_with(init(), result(SO))).kind, "effort_unverified")
        self.assertEqual(self.c(tel_with(init(model="claude-sonnet-5-5"), result(SO)), model="claude-sonnet-5-5",
                                effort="high", req=False).kind, "success")

    def test_model_and_effort_mismatch(self):
        self.assertEqual(self.c(tel_with(init(model="claude-opus-5-5"), result(SO), hooks=[stop_hook()])).kind,
                         "model_mismatch")
        asst = {"type": "assistant", "parent_tool_use_id": None, "message": {"model": "claude-opus-5-5", "usage": {}}}
        self.assertEqual(self.c(tel_with(init(), asst, result(SO), hooks=[stop_hook()])).kind, "model_mismatch")
        sub = {"type": "assistant", "parent_tool_use_id": "toolu_1", "message": {"model": "claude-haiku-5-5"}}
        self.assertEqual(self.c(tel_with(init(), sub, result(SO), hooks=[stop_hook()])).kind, "success")
        self.assertEqual(self.c(tel_with(init(), result(SO), hooks=[stop_hook(effort="high")])).kind,
                         "effort_mismatch")

    def test_model_unavailable_auth_billing(self):
        err = result(None, is_error=True, result="API Error: model claude-fable-5-2 is not available on your plan")
        self.assertEqual(self.c(tel_with(init(), err)).kind, "model_unavailable")
        err = result(None, is_error=True, result="OAuth token has expired. Please run /login", api_error_status=401)
        self.assertEqual(self.c(tel_with(init(), err)).kind, "auth")
        err = result(None, is_error=True, result="Insufficient credit balance; purchase credits")
        self.assertEqual(self.c(tel_with(init(), err)).kind, "billing")
        self.assertEqual(self.c(tel_with(init(apiKeySource="ANTHROPIC_API_KEY"), result(SO))).kind, "billing")
        fc = result(SO, usage={"fallback_credit": {"amount": 1}})
        self.assertEqual(self.c(tel_with(init(), fc, hooks=[stop_hook()])).kind, "billing")
        rl = {"type": "rate_limit_event", "rate_limit_info": {"status": "allowed", "isUsingOverage": True}}
        self.assertEqual(self.c(tel_with(init(), rl, result(SO), hooks=[stop_hook()])).kind, "billing")

    def test_quota_variants(self):
        reset = START + dt.timedelta(hours=3)
        rl = {"type": "rate_limit_event", "rate_limit_info": {"status": "rejected", "resetsAt": epoch(reset),
                                                              "rateLimitType": "five_hour"}}
        o = self.c(tel_with(init(), rl), code=1, killed="quota")
        self.assertEqual((o.kind, o.reset_at), ("quota", reset))
        self.assertIn("five_hour", o.scopes)
        # overlapping windows: later reset wins
        r2 = START + dt.timedelta(hours=30)
        rl2 = {"type": "rate_limit_event", "rate_limit_info": {"status": "allowed", "unifiedWindows": {
            "five_hour": {"status": "rejected", "resetsAt": epoch(reset)},
            "seven_day": {"status": "rejected", "resetsAt": epoch(r2)},
            "seven_day_overage_included": {"status": "rejected", "resetsAt": epoch(r2 + dt.timedelta(days=9))}}}}
        o = self.c(tel_with(init(), rl2), code=1, killed="quota")
        self.assertEqual(o.reset_at, r2)  # overage window is ignored
        # model-scope (Fable weekly) exhaustion
        rl3 = {"type": "rate_limit_event", "rate_limit_info": {"status": "allowed", "usageScopes": {
            "claimed": {"usage_scope": "264d05e766ec", "at_limit": True, "resets_at": epoch(reset)}}}}
        o = self.c(tel_with(init(), rl3), code=1, killed="quota")
        self.assertIn("scope:264d05e766ec", o.scopes)
        # api_retry watchdog
        ar = {"type": "system", "subtype": "api_retry", "error": "rate_limit",
              "usage_limit": {"resets_at": epoch(reset), "rate_limit_type": "seven_day"}}
        self.assertEqual(self.c(tel_with(init(), ar), code=1).kind, "quota")
        # unknown reset from result text
        err = result(None, is_error=True, result="Claude AI usage limit reached")
        o = self.c(tel_with(init(), err))
        self.assertEqual((o.kind, o.reset_at), ("quota", None))
        err = result(None, is_error=True, result=f"Claude AI usage limit reached|{epoch(reset)}")
        self.assertEqual(self.c(tel_with(init(), err)).reset_at, reset)

    def test_crash_transient_malformed(self):
        self.assertEqual(self.c(tel_with(init()), code=3).kind, "crash")
        err = result(None, is_error=True, result="API Error: 529 overloaded")
        self.assertEqual(self.c(tel_with(init(), err)).kind, "transient")
        self.assertEqual(self.c(tel_with(init(), result(None), hooks=[stop_hook()])).kind, "malformed")
        v = lambda so: schema_validate(so, WORKER_SCHEMA)  # noqa: E731
        bad = dict(SO)
        del bad["summary"]
        self.assertEqual(self.c(tel_with(init(), result(bad), hooks=[stop_hook()]), validator=v).kind, "malformed")
        self.assertEqual(self.c(tel_with(init(), result(SO), hooks=[stop_hook()]), validator=v).kind, "success")

    def test_stop_and_timeouts(self):
        self.assertEqual(self.c(tel_with(init()), code=1, killed="stop").kind, "stopped")
        self.assertEqual(self.c(tel_with(init()), code=1, killed="expiry").kind, "expired")
        self.assertEqual(self.c(tel_with(init()), code=1, killed="idle_timeout").kind, "timeout")
        self.assertEqual(self.c(tel_with(init()), code=1, killed="context").kind, "context_exhausted")

    def test_context_pct(self):
        a = {"type": "assistant", "parent_tool_use_id": None,
             "message": {"model": F, "usage": {"input_tokens": 10, "cache_creation_input_tokens": 90,
                                               "cache_read_input_tokens": 299900}}}
        t = tel_with(a)
        self.assertAlmostEqual(t.context_pct(400000), 75.0)


class Verdicts(unittest.TestCase):
    def setUp(self):
        self.repo = tempfile.mkdtemp()
        os.makedirs(os.path.join(self.repo, "ev"))
        open(os.path.join(self.repo, "ev", "log.txt"), "w").close()
        self.t = {"id": "REV-A", "kind": "review", "review_of": "A", "acceptance": ["a works", "b works"],
                  "external_criteria": ["steam verified"], "visual": False}

    def v(self, **kw):
        crit = [{"id": "AC1", "requirement": "a", "status": "PASS", "evidence": ["ev/log.txt"], "notes": "ok"},
                {"id": "AC2", "requirement": "b", "status": "PASS", "evidence": ["ev/log.txt"], "notes": "ok"}]
        v = {"task_id": "REV-A", "reviewed_task_id": "A", "reviewed_sha": "abc", "verdict": "PASS", "criteria": crit,
             "issues": [], "images_inspected": [], "commands_run": [], "reason": "r", "next_action": "n"}
        v.update(kw)
        return v

    def check(self, v, task=None):
        return validate_verdict(v, task or self.t, expected_sha="abc", expected_reviewed_id="A", repo=self.repo,
                                verdict_schema=VERDICT_SCHEMA, fresh_after=None)

    def test_valid_pass(self):
        self.assertEqual(self.check(self.v()), [])

    def test_rejections(self):
        self.assertTrue(self.check(self.v(reviewed_sha="zzz")))
        self.assertTrue(self.check(self.v(criteria=self.v()["criteria"][:1])))
        c = self.v()["criteria"]
        c[1]["status"] = "FAIL"
        self.assertTrue(self.check(self.v(criteria=c)))  # PASS with failing criterion
        c = self.v()["criteria"]
        c[1]["evidence"] = ["ev/missing.txt"]
        self.assertTrue(self.check(self.v(criteria=c)))  # missing evidence file
        c = self.v()["criteria"]
        c[1]["status"] = "EXTERNAL_UNVERIFIED"
        self.assertTrue(self.check(self.v(criteria=c)))  # not an external criterion
        c = self.v()["criteria"] + [{"id": "EXT1", "requirement": "steam", "status": "EXTERNAL_UNVERIFIED",
                                     "evidence": [], "notes": "needs real accounts"}]
        self.assertEqual(self.check(self.v(criteria=c)), [])
        self.assertTrue(self.check(self.v(verdict="NEEDS_FIX")))  # NEEDS_FIX without issues
        bad = self.v()
        del bad["reason"]
        self.assertTrue(self.check(bad))

    def test_deferred_criterion_needs_a_deferred_item_and_the_gap(self):
        c = self.v()["criteria"]
        c[1].update(status="DEFERRED", notes="p99 4.221 ms against 4.165 ms (D-030)")
        self.assertTrue(any("no deferred item" in e for e in self.check(self.v(criteria=c))))
        ok = validate_verdict(self.v(criteria=c), self.t, expected_sha="abc", expected_reviewed_id="A", repo=self.repo,
                              verdict_schema=VERDICT_SCHEMA, fresh_after=None, deferred_ok=True)
        self.assertEqual(ok, [])
        c[1].update(notes="later", evidence=[])
        bad = validate_verdict(self.v(criteria=c), self.t, expected_sha="abc", expected_reviewed_id="A", repo=self.repo,
                               verdict_schema=VERDICT_SCHEMA, fresh_after=None, deferred_ok=True)
        self.assertTrue(any("without the measured gap" in e for e in bad))

    def test_visual_requires_reference_and_fresh_capture(self):
        vt = dict(self.t, visual=True)
        self.assertTrue(self.check(self.v(), vt))
        ref = "Fourward_Development_Pack_V5_3/references/p.png"
        os.makedirs(os.path.join(self.repo, os.path.dirname(ref)))
        open(os.path.join(self.repo, ref), "wb").write(b"x")
        open(os.path.join(self.repo, "ev", "cap.png"), "wb").write(b"x")
        self.assertEqual(self.check(self.v(images_inspected=[ref, "ev/cap.png"]), vt), [])
        self.assertTrue(self.check(self.v(images_inspected=[ref]), vt))                       # no capture
        self.assertTrue(self.check(self.v(images_inspected=[ref, "ev/nope.png"]), vt))       # missing capture
        future = dt.datetime.now(dt.timezone.utc) + dt.timedelta(hours=1)
        errs = validate_verdict(self.v(images_inspected=[ref, "ev/cap.png"]), vt, expected_sha="abc",
                                expected_reviewed_id="A", repo=self.repo, verdict_schema=VERDICT_SCHEMA,
                                fresh_after=future)
        self.assertTrue(any("stale" in e for e in errs))


class TaskGraph(unittest.TestCase):
    def store(self, tasks):
        p = os.path.join(tempfile.mkdtemp(), "tasks.json")
        atomic_write_json(p, {"schema": 1, "tasks": tasks, "phases": {}})
        return TaskStore(p)

    def test_dependencies_and_order(self):
        s = self.store([task("A"), task("B", prereqs=["A"]), task("C", phase="01")])
        self.assertEqual([t["id"] for t in s.eligible(START, ["00", "01"])], ["A", "C"])
        s.set_status(s.get("A"), "BLOCKED", START)
        self.assertEqual(s.deps_state(s.get("B")), "blocked")
        self.assertEqual([t["id"] for t in s.eligible(START, ["00", "01"])], ["C"])

    def test_cycle_rejected(self):
        s = self.store([task("A")])
        with self.assertRaises(ValueError):
            s.add(task("B", prereqs=["C"]) | {"prereqs": ["B"]})

    def test_lineage_reservation(self):
        s = self.store([task("A"), task("B")])
        s.set_status(s.get("A"), "CHECKPOINTED", START)
        self.assertEqual([t["id"] for t in s.eligible(START, ["00"])], ["A", "B"])  # no partial work: not reserved
        s.get("A").update(sessions=1, changed_files=["src/a/x.gd"])
        self.assertEqual([t["id"] for t in s.eligible(START, ["00"])], ["A"])  # partial work in tree: reserved
        s.set_status(s.get("A"), "REVIEW", START)
        s.add(task("REV-A", kind="review", cls="F2", root="A", review_of="A"))
        self.assertEqual([t["id"] for t in s.eligible(START, ["00"])], ["REV-A"])

    def test_waiting(self):
        s = self.store([task("A")])
        a = s.get("A")
        s.set_status(a, "WAITING_USAGE", START)
        a["wait_until"] = "2026-12-20T09:00:00Z"
        self.assertEqual(s.eligible(START, ["00"]), [])
        self.assertEqual(len(s.eligible(START + dt.timedelta(hours=4), ["00"])), 1)


class Locks(unittest.TestCase):
    def test_duplicate_and_stale(self):
        d = tempfile.mkdtemp()
        p = os.path.join(d, "lock")
        clock = SimClock(START)
        a = SupervisorLock(p, clock)
        self.assertEqual(a.acquire(), "acquired")
        b = SupervisorLock(p, clock)
        with self.assertRaises(LockHeld):
            b.acquire()  # live owner (this process): duplicate refused
        a.release()
        self.assertFalse(os.path.exists(p))
        with open(p, "w") as f:  # stale: dead pid / wrong create time
            json.dump({"pid": 999999, "create_time": 1, "host": "x"}, f)
        c = SupervisorLock(p, clock)
        self.assertEqual(c.acquire(), "recovered_stale")
        c.release()


class ProcessControl(unittest.TestCase):
    def test_job_object_kills_whole_tree(self):
        code = ("import subprocess,sys,time;"
                "c=subprocess.Popen([sys.executable,'-c','import time;time.sleep(60)']);"
                "print(c.pid,flush=True);time.sleep(60)")
        job = proc.Job()
        p = subprocess.Popen([sys.executable, "-c", code], stdout=subprocess.PIPE, text=True,
                             creationflags=proc.popen_flags())
        job.assign(p)
        child = int(p.stdout.readline().strip())
        ct = proc.create_time(child)
        self.assertTrue(proc.is_same_process_alive(child, ct))
        job.terminate()
        for _ in range(50):
            if p.poll() is not None and not proc.is_same_process_alive(child, ct):
                break
            time.sleep(0.1)
        self.assertIsNotNone(p.poll())
        self.assertFalse(proc.is_same_process_alive(child, ct))
        job.close()

    def test_identity_checked_kill_never_hits_reused_pid(self):
        me = os.getpid()
        self.assertFalse(proc.kill_tree(me, 12345))  # wrong create time: refuses
        self.assertTrue(proc.is_same_process_alive(me, proc.create_time(me)))

    def test_no_live_claude_in_tests(self):
        inv = Invocation(["claude"], {}, ".", "", "", "", "s")
        with self.assertRaises(RuntimeError):
            ClaudeProcess(inv, tempfile.mkdtemp(), 1000)


class Invocations(unittest.TestCase):
    def test_argv_env_and_settings(self):
        from fwa.config import load_config
        cfg = load_config(os.path.join(os.path.dirname(SCHEMAS), "config.json"))
        d = tempfile.mkdtemp()
        base = {"PATH": "x", "ANTHROPIC_API_KEY": "sk-ant-api03-zzz", "AWS_SECRET_ACCESS_KEY": "s",
                "GITHUB_TOKEN": "g", "CLAUDE_CODE_EFFORT_LEVEL": "low", "SYSTEMROOT": "C:\\Windows"}
        inv = build_invocation(cfg=cfg, repo=d, run_dir=os.path.join(d, "run"), claude_path="claude.exe",
                               model=F, effort="max", session_id="sid", task_id="T1", tools="Bash,Read",
                               allow=["Bash(tools/dev/godot *)", "Edit(./src/**)"], deny=["Bash(rm *)"],
                               schema=WORKER_SCHEMA, role_text="role", budget_usd=60, oauth_token="tok",
                               base_env=base)
        a = inv.argv
        self.assertEqual(a[a.index("--model") + 1], F)
        self.assertEqual(a[a.index("--effort") + 1], "max")
        self.assertEqual(a[a.index("--permission-mode") + 1], "dontAsk")
        self.assertEqual(a[a.index("--session-id") + 1], "sid")
        for bad in ("--dangerously-skip-permissions", "--resume", "--continue", "--fallback-model"):
            self.assertNotIn(bad, a)
        self.assertNotIn("ANTHROPIC_API_KEY", inv.env)
        self.assertNotIn("AWS_SECRET_ACCESS_KEY", inv.env)
        self.assertNotIn("GITHUB_TOKEN", inv.env)
        self.assertEqual(inv.env["CLAUDE_CODE_EFFORT_LEVEL"], "max")
        self.assertEqual(inv.env["CLAUDE_CODE_OAUTH_TOKEN"], "tok")
        self.assertEqual(inv.env["CLAUDE_CODE_SUBPROCESS_ENV_SCRUB"], "1")
        s = json.load(open(inv.settings_path))
        self.assertEqual(s["permissions"]["defaultMode"], "dontAsk")
        self.assertNotIn("Bash", s["permissions"]["allow"])
        self.assertIn("Stop", s["hooks"])

    def test_blanket_bash_rejected(self):
        from fwa.config import ConfigError, load_config, validate_config
        cfg = load_config(os.path.join(os.path.dirname(SCHEMAS), "config.json"))
        cfg["permissions"]["bash_allow"].append("Bash(*)")
        with self.assertRaises(ConfigError):
            validate_config(cfg)
        cfg = load_config(os.path.join(os.path.dirname(SCHEMAS), "config.json"))
        cfg["models"]["F2"]["model"] = "claude-opus-5-5"
        with self.assertRaises(ConfigError):
            validate_config(cfg)
        cfg = load_config(os.path.join(os.path.dirname(SCHEMAS), "config.json"))
        cfg["git"]["green_branch"] = "main"
        with self.assertRaises(ConfigError):
            validate_config(cfg)
        cfg = load_config(os.path.join(os.path.dirname(SCHEMAS), "config.json"))
        cfg["models"]["F2"]["fallback"] = {"model": "claude-opus-5-5", "effort": "xhigh"}  # F work stays at max
        with self.assertRaises(ConfigError):
            validate_config(cfg)
        cfg = load_config(os.path.join(os.path.dirname(SCHEMAS), "config.json"))
        cfg["models"]["F0"]["fallback"] = {"model": "claude-fable-5-2", "effort": "max"}
        with self.assertRaises(ConfigError):
            validate_config(cfg)
        for kinds in (["permission"], ["external"], ["deferrable", "scope"], "deferrable"):  # D-030: internal gaps only
            cfg = load_config(os.path.join(os.path.dirname(SCHEMAS), "config.json"))
            cfg["defer_blocker_kinds"] = kinds
            with self.assertRaises(ConfigError):
                validate_config(cfg)


class RestoreBytes(unittest.TestCase):
    def test_head_blob_matches_checkout_bytes(self):
        """Restoring a protected file must reproduce the working-tree bytes (eol rules, binary files)."""
        from fwa.gitops import Git
        repo = tempfile.mkdtemp()
        g = ["git", "-C", repo, "-c", "core.autocrlf=true", "-c", "user.name=t", "-c", "user.email=t@example.invalid"]
        subprocess.run(["git", "init", "-q", repo], check=True)
        files = {".gitattributes": b"* text=auto eol=lf\n*.cmd text eol=crlf\n*.pdf binary\n",
                 "run.cmd": b"@echo off\r\necho hi\r\n",
                 "doc.pdf": b"%PDF-1.7\r\n1 0 obj\r\nno nul bytes here\r\n",
                 "a.md": b"line1\nline2\n"}
        for name, data in files.items():
            with open(os.path.join(repo, name), "wb") as f:
                f.write(data)
        subprocess.run(g + ["add", "-A"], check=True)
        subprocess.run(g + ["commit", "-q", "-m", "chore: base"], check=True)
        git = Git(repo, {}, tempfile.mkdtemp())
        for name, data in files.items():
            self.assertEqual(git.head_blob(name), data, name)
        self.assertIsNone(git.head_blob("missing.txt"))


class KeepProgressRearm(unittest.TestCase):
    def test_only_the_stopped_missions_own_work_is_accepted(self):
        from fwa import checks as chk
        from fwa.cli import unexplained_progress
        repo = tempfile.mkdtemp()
        os.makedirs(os.path.join(repo, "docs"))
        os.makedirs(os.path.join(repo, "development", "autonomy"))

        def put(rel, text):
            with open(os.path.join(repo, *rel.split("/")), "w", encoding="utf-8") as f:
                f.write(text)
        put("docs/partial.md", "worker partial work\n")
        put("development/autonomy/tasks.json", "{}\n")
        state = {"expected_dirty": chk.file_states(repo, ["docs/partial.md"]), "excluded_paths": ["docs/owner.md"]}
        put("development/autonomy/tasks.json", '{"changed": true}\n')  # ledger rewritten by the supervisor
        put("docs/owner.md", "known owner change\n")
        dirty = ["docs/partial.md", "development/autonomy/tasks.json", "docs/owner.md"]
        self.assertEqual(unexplained_progress(repo, state, dirty), [])
        put("docs/partial.md", "edited after the stop\n")
        put("tools_change.py", "x = 1\n")
        self.assertEqual(unexplained_progress(repo, state, dirty + ["tools_change.py"]),
                         ["docs/partial.md", "tools_change.py"])


class TemplatesDir(unittest.TestCase):
    def test_self_contained_and_appdata_lookup(self):
        from fwa.cli import export_templates_dir
        d = tempfile.mkdtemp()
        exe = os.path.join(d, "godot.exe")
        cfg = {"tools": {"godot": exe, "godot_expected_version": "4.8.stable.steam.6b1d9928d"}}
        self.assertEqual(export_templates_dir(cfg),
                         os.path.join(os.environ.get("APPDATA", ""), "Godot", "export_templates", "4.8.stable"))
        open(os.path.join(d, "._sc_"), "w").close()
        self.assertEqual(export_templates_dir(cfg), os.path.join(d, "editor_data", "export_templates", "4.8.stable"))
        cfg["tools"]["godot_expected_version"] = "4.8.1.stable.official.abc"
        self.assertTrue(export_templates_dir(cfg).endswith(os.path.join("export_templates", "4.8.1.stable")))


class EditorCheck(unittest.TestCase):
    def test_process_running_exact_full_image_name(self):
        from fwa.cli import _process_running
        me = os.path.basename(sys.executable)
        self.assertTrue(_process_running(me))
        self.assertFalse(_process_running("no-such-image-name-for-fourward-tests-0123456789.exe"))
        self.assertFalse(_process_running(me[:-4] + "x.exe"))


class Dpapi(unittest.TestCase):
    def test_roundtrip_current_user(self):
        from fwa import dpapi
        blob = dpapi._crypt("CryptProtectData", b"secret-value")
        self.assertNotIn(b"secret-value", blob)
        self.assertEqual(dpapi._crypt("CryptUnprotectData", blob), b"secret-value")


if __name__ == "__main__":
    unittest.main()
