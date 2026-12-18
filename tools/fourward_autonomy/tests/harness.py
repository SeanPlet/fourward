"""Test harness: temp repository + local bare remote, simulated clock, scripted mock workers, fake probes.

Nothing here calls Claude, GitHub or Godot. FOURWARD_MOCK_ONLY=1 makes any real worker launch raise.
"""
from __future__ import annotations

import copy
import datetime as dt
import json
import os
import shutil
import subprocess
import tempfile

os.environ["FOURWARD_MOCK_ONLY"] = "1"

from fwa.clock import SimClock  # noqa: E402
from fwa.config import Paths, load_config  # noqa: E402
from fwa.gitops import Git  # noqa: E402
from fwa.mockworker import MockProcess  # noqa: E402
from fwa.supervisor import Supervisor  # noqa: E402
from fwa.util import atomic_write_json, iso, read_json  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
TOOL = os.path.dirname(HERE)
REAL_REPO = os.path.dirname(os.path.dirname(TOOL))
REAL_CONFIG = os.path.join(REAL_REPO, "development", "autonomy", "config.json")
REAL_SCHEMAS = os.path.join(REAL_REPO, "development", "autonomy", "schemas")
START = dt.datetime(2026, 12, 20, 6, 0, tzinfo=dt.timezone.utc)
F = "claude-fable-5-2"
PNG = (b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15\xc4\x89"
       b"\x00\x00\x00\rIDATx\x9cc\xf8\x0f\x00\x00\x01\x01\x00\x05\x18\xd8N\x00\x00\x00\x00IEND\xaeB`\x82")


def git(cwd, *args, check=True):
    p = subprocess.run(["git", "-C", cwd, *args], capture_output=True, text=True, encoding="utf-8", errors="replace",
                       env={**os.environ, "GIT_TERMINAL_PROMPT": "0", "LC_ALL": "C"})
    if check and p.returncode != 0:
        raise RuntimeError(f"git {args}: {p.stderr}")
    return p.stdout.strip()


def epoch(t: dt.datetime) -> int:
    return int(t.timestamp())


class FakeProbes:
    def __init__(self):
        self.auth_ok = True
        self.auth_detail = "loggedIn=True authMethod=oauth_token"
        self.godot = "4.8.stable.steam.6b1d9928d"
        self.disk = 100.0
        self.network = True
        self.claude_error = None
        self.email = None

    def claude(self):
        if self.claude_error:
            from fwa.config import ConfigError
            raise ConfigError(self.claude_error)
        return "C:/fake/claude.exe", "2.1.352"

    def auth(self, token):
        return self.auth_ok, self.auth_detail

    def godot_version(self):
        return self.godot

    def free_disk_gb(self, path):
        return self.disk

    def network_ok(self):
        return self.network


class Env:
    """One isolated mission: repo, bare remote, config, tasks, sim clock, scripted workers."""

    def __init__(self, tasks: list[dict], *, phases=("00", "01"), cfg_patch=None, start=START,
                 expiry_hours: float = 24 * 10, arm=True, install_hook=True):
        self.tmp = tempfile.mkdtemp(prefix="fwa-test-")
        self.remote = os.path.join(self.tmp, "remote.git").replace("\\", "/")
        self.repo = os.path.join(self.tmp, "repo")
        os.makedirs(self.repo)
        subprocess.run(["git", "init", "-q", "--bare", self.remote], check=True)
        git(self.repo, "init", "-q", "-b", "main")
        git(self.repo, "config", "user.name", "Test")
        git(self.repo, "config", "user.email", "test@example.invalid")
        git(self.repo, "config", "core.autocrlf", "false")
        git(self.repo, "config", "push.default", "nothing")
        self._seed_files()
        git(self.repo, "add", "-A")
        git(self.repo, "commit", "-q", "-m", "chore: initial project")
        git(self.repo, "remote", "add", "origin", self.remote)
        git(self.repo, "push", "-q", "origin", "main")
        self.main_sha = git(self.repo, "rev-parse", "main")
        git(self.repo, "switch", "-q", "-c", "dev/fourward-autonomy")
        self.paths = Paths(self.repo)
        cfg = copy.deepcopy(load_config(REAL_CONFIG))
        cfg["repo_root"] = self.repo
        cfg["expiry"] = iso(start + dt.timedelta(hours=expiry_hours))
        cfg["git"]["remote_url"] = self.remote
        cfg["phases"] = list(phases)
        cfg["checks"] = [
            {"id": "godot_import", "required": True, "argv": ["IMPORT"], "fail_on_output": ["SCRIPT ERROR:"]},
            {"id": "godot_tests", "required": True, "required_if_exists": "tests/run_all.gd", "argv": ["TESTS"]},
        ]
        for patch in (cfg_patch or []):
            patch(cfg)
        self.cfg = cfg
        os.makedirs(self.paths.autonomy, exist_ok=True)
        atomic_write_json(self.paths.config, cfg)
        shutil.copytree(REAL_SCHEMAS, self.paths.a("schemas"))
        atomic_write_json(self.paths.tasks, {"schema": 1, "tasks": tasks, "phases": {}})
        # commit the controller files (as the real baseline commit does)
        git(self.repo, "add", "-A")
        git(self.repo, "commit", "-q", "-m", "chore(autonomy): add supervisor baseline")
        self.clock = SimClock(start)
        self.probes = FakeProbes()
        self.scripts: dict[str, list] = {}     # task id -> list of session scripts (or callables)
        self.launched: list[dict] = []
        self.procs: list[MockProcess] = []
        self.check_results: dict[str, tuple[int, str]] = {"IMPORT": (0, "import ok"), "TESTS": (0, "tests ok")}
        self.check_calls: list[list[str]] = []
        self.out: list[str] = []
        self.push_override = None              # callable(branch) -> PushResult | None
        if install_hook:
            Git(self.repo, cfg["git"], self.paths.r("git")).install_pre_push_hook()
        if arm:
            self.arm()

    # ------------------------------------------------------------------ setup helpers
    def _seed_files(self):
        files = {
            "project.godot": "config_version=5\n[application]\nconfig/name=\"Fourward\"\n",
            "CLAUDE.md": "# rules\n",
            ".gitignore": ".godot/\ndevelopment/autonomy/runtime/\ndevelopment/autonomy/state.json\n"
                          "development/autonomy/*.bak\n__pycache__/\n",
            "Fourward_Development_Pack_V5_3/MASTER_PROMPT.md": "# pack\n",
            "Fourward_Development_Pack_V5_3/13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md": "# 13\n",
            "tools/fourward_autonomy/marker.txt": "controller\n",
            "tools/dev/godot": "#!/bin/sh\n",
            "src/existing.gd": "extends Node\n",
        }
        for rel, text in files.items():
            full = os.path.join(self.repo, rel)
            os.makedirs(os.path.dirname(full), exist_ok=True)
            with open(full, "w", encoding="utf-8", newline="\n") as f:
                f.write(text)
        ref = os.path.join(self.repo, "Fourward_Development_Pack_V5_3", "references", "approved_pitch", "page_04.png")
        os.makedirs(os.path.dirname(ref), exist_ok=True)
        with open(ref, "wb") as f:
            f.write(PNG)

    def arm(self, **over):
        sup = self.make(require_arm=False)
        hashes = sup.integrity_hashes()
        arm = {"status": "armed", "arm_id": "test", "armed_at": iso(self.clock.now()), "expiry": self.cfg["expiry"],
               **hashes}
        arm.update(over)
        atomic_write_json(self.paths.arm, arm)

    def fake_stale_lock(self):
        """What a crashed/powered-off supervisor leaves behind: a lock naming a dead process."""
        os.makedirs(os.path.dirname(self.paths.lock), exist_ok=True)
        with open(self.paths.lock, "w") as f:
            json.dump({"pid": 999999, "create_time": 1}, f)

    # ------------------------------------------------------------------ factory
    def _factory(self, inv, task, run_dir, model, effort):
        seq = self.scripts.get(task["id"])
        if not seq:
            raise AssertionError(f"no mock script left for {task['id']} (session {task['sessions']})")
        item = seq.pop(0)
        script = item(task, inv) if callable(item) else item
        self.launched.append({"task": task["id"], "model": model, "effort": effort, "argv": list(inv.argv),
                              "env": dict(inv.env), "session": task["sessions"], "at": self.clock.now(),
                              "settings": json.load(open(inv.settings_path, encoding="utf-8"))})
        tools = inv.argv[inv.argv.index("--tools") + 1].split(",")
        p = MockProcess(copy.deepcopy(script), self.repo, run_dir, self.clock, model, effort, inv.hooks_path,
                        inv.session_id, tools=tools)
        self.procs.append(p)
        return p

    def _check_runner(self, argv, cwd, timeout):
        self.check_calls.append(list(argv))
        return self.check_results.get(argv[0], (0, "ok"))

    def make(self, require_arm=True, git_obj=None) -> Supervisor:
        g = git_obj or Git(self.repo, self.cfg["git"], self.paths.r("git"), sleep=lambda s: None)
        if self.push_override is not None:
            real = g.push
            env = self

            def push(branch):
                r = env.push_override(branch)
                return r if r is not None else real(branch)
            g.push = push
        sup = Supervisor(self.paths, self.cfg, self.clock, git=g, worker_factory=self._factory, probes=self.probes,
                         check_runner=self._check_runner, oauth_token="sk-ant-" + "oat01-TESTTOKENVALUE0123456789",
                         out=self.out.append, poll_s=1.0, wait_step_s=300.0, require_arm=require_arm)
        self.sup = sup
        return sup

    def run(self, require_arm=True) -> str:
        return self.make(require_arm=require_arm).run()

    # ------------------------------------------------------------------ inspection
    def tasks(self) -> dict:
        return {t["id"]: t for t in read_json(self.paths.tasks)["tasks"]}

    def state(self) -> dict:
        return read_json(self.paths.state)

    def events(self, kind=None) -> list[dict]:
        out = []
        if os.path.exists(self.paths.run_log):
            with open(self.paths.run_log, encoding="utf-8") as f:
                for line in f:
                    e = json.loads(line)
                    if kind is None or e["event"] == kind:
                        out.append(e)
        return out

    def remote_sha(self, branch):
        out = git(self.remote, "rev-parse", "--verify", "-q", f"refs/heads/{branch}", check=False)
        return out or None

    def log_subjects(self, ref="dev/fourward-autonomy") -> list[str]:
        return git(self.repo, "log", "--format=%s", ref).splitlines()

    def file(self, rel) -> str | None:
        full = os.path.join(self.repo, rel)
        return open(full, encoding="utf-8").read() if os.path.exists(full) else None

    def cleanup(self):
        shutil.rmtree(self.tmp, ignore_errors=True)


# ====================================================================== task + script builders
def task(id, kind="build", phase="00", cls="F0", **kw) -> dict:
    t = {"id": id, "kind": kind, "phase": phase, "class": cls, "title": kw.pop("title", f"Task {id}"),
         "description": kw.pop("description", f"Do {id}"), "acceptance": kw.pop("acceptance", [f"{id} works"]),
         "scope": kw.pop("scope", [f"src/{id.lower()}/**"]), "major": kw.pop("major", True),
         "checks": kw.pop("checks", [])}
    t.update(kw)
    return t


def plan_task(phase="00", prereqs=None):
    return task(f"PLAN-{phase}", kind="plan", phase=phase, cls="F0", major=False,
                scope=[f"docs/plans/PHASE_{phase}.md"], evidence=[f"docs/plans/PHASE_{phase}.md"],
                acceptance=["plan written", "tasks proposed"], prereqs=prereqs or [])


def gate_task(phase="00", prereqs=None, visual=False, external=None, acceptance=None):
    return task(f"GATE-{phase}", kind="gate", phase=phase, cls="F2", major=False, scope=[], visual=visual,
                prereqs=prereqs if prereqs is not None else [f"PLAN-{phase}"],
                acceptance=acceptance or [f"phase {phase} gate holds"], external_criteria=external or [])


def builder_so(task_id, status="complete", commit="feat(core): implement the feature", **kw) -> dict:
    so = {"task_id": task_id, "status": status, "summary": kw.pop("summary", f"{task_id} {status}"),
          "changed_files": kw.pop("changed_files", []),
          "tests": kw.pop("tests", [{"command": "tools/dev/run_tests", "result": "pass"}]),
          "evidence": kw.pop("evidence", []), "commit_message": commit, "next_action": kw.pop("next_action", "none")}
    so.update(kw)
    return so


def session(task_id, *, writes=None, so=None, ctx=20000, effort="max", model=None, init=None, pre=None, post=None,
            stop_hook=True, exit_code=None, result_over=None) -> list[dict]:
    s: list[dict] = [{"init": init or {}}]
    s += pre or []
    s.append({"assistant": {"ctx": ctx, **({"model": model} if model else {})}})
    for rel, text in (writes or {}).items():
        s.append({"write": {"path": rel, "content": text}})
    s += post or []
    if stop_hook:
        s.append({"stop_hook": {"effort": effort, **({"model": model} if model else {})}})
    if so is not None or result_over is not None:
        r = {"structured_output": so} if so is not None else {}
        r.update(result_over or {})
        s.append({"result": r})
    if exit_code is not None:
        s.append({"exit": exit_code})
    return s


def ok_build(task_id, files=None, status="complete", commit="feat(core): implement the feature", evidence=True,
             **kw) -> list[dict]:
    files = dict(files or {f"src/{task_id.lower()}/main.gd": f"extends Node\n# {task_id}\n"})
    ev = f"development/autonomy/evidence/{task_id}/test_log.txt"
    if evidence:
        files[ev] = "tests: 12 passed, 0 failed\n"
    return session(task_id, writes=files, so=builder_so(task_id, status, commit, evidence=[ev] if evidence else []),
                   **kw)


def verdict(task, verdict="PASS", issues=None, criteria=None, images=None, reason="evidence reviewed", **kw) -> dict:
    """Builds a structurally valid verdict for the review task dict passed at launch time."""
    reviewed = task["review_of"] if task["kind"] == "review" else task["id"]
    ev = kw.pop("evidence_path", None)
    acc = task.get("acceptance") or ["x"]
    if criteria is None:
        st = "PASS" if verdict == "PASS" else "FAIL"
        criteria = [{"id": f"AC{i}", "requirement": a, "status": st,
                     "evidence": [ev] if ev else ["tools/dev/run_tests exit 0"], "notes": "checked"}
                    for i, a in enumerate(acc, 1)]
    v = {"task_id": task["id"], "reviewed_task_id": reviewed, "reviewed_sha": task.get("under_review_sha") or "",
         "verdict": verdict, "criteria": criteria, "issues": issues or [], "images_inspected": images or [],
         "commands_run": [{"command": "git diff HEAD", "outcome": "inspected"},
                          {"command": "tools/dev/run_tests", "outcome": "exit 0"}], "reason": reason, "next_action": "none"}
    v.update(kw)
    return v


def issue(fp, severity="major", files=None) -> dict:
    return {"id": f"I-{fp}", "severity": severity, "fingerprint": fp, "requirement": "AC1",
            "reference": "Fourward_Development_Pack_V5_3/references/approved_pitch/page_04.png",
            "actual_evidence": "capture shows a generic HUD", "expected": "pitch-style sports HUD",
            "fix_hypothesis": "rebuild layout per 08", "files": files or []}


def review_session(make_verdict, **kw):
    """Callable script: builds the verdict at launch time (needs the snapshot sha)."""
    def build(task, inv):
        v = make_verdict(task)
        return session(task["id"], so=v, **kw)
    return build
