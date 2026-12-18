"""Git durability: scoped commits, temp-index WIP snapshots, guarded pushes, remote verification.

Never: force push, '+' refspecs, pushes outside the approved refs, stash/reset/checkout of user
work, deleting other processes' index.lock, or `git add -A`.
"""
from __future__ import annotations

import os
import re
import subprocess
import tempfile
import time
from dataclasses import dataclass

ZERO = "0" * 40
TYPES = "feat|fix|perf|refactor|test|docs|chore|build|ci|style|revert"
HEADER_RX = re.compile(rf"^(?P<type>{TYPES})(?:\((?P<scope>[a-z0-9][a-z0-9._/-]*)\))?(?P<bang>!)?: (?P<summary>\S.*)$")
PAST_TENSE_RX = re.compile(r"^(added|fixed|updated|changed|removed|implemented|created|refactored|improved|"
                           r"deleted|moved|renamed|made|wrote)\b", re.I)


def validate_commit_message(msg: str) -> list[str]:
    errs: list[str] = []
    lines = msg.replace("\r\n", "\n").split("\n")
    header = lines[0]
    m = HEADER_RX.match(header)
    if not m:
        return [f"header is not a Conventional Commit: {header!r}"]
    if len(header) > 100:
        errs.append("header longer than 100 characters")
    summary = m.group("summary")
    if summary.endswith("."):
        errs.append("summary must not end with a period")
    if PAST_TENSE_RX.match(summary):
        errs.append("summary must be imperative (e.g. 'add', not 'added')")
    if len(lines) > 1 and lines[1].strip() != "":
        errs.append("blank line required between header and body")
    if m.group("bang") is None and any(l.startswith("BREAKING CHANGE:") for l in lines[1:]):
        pass  # footer alone is valid per the spec
    return errs


class GitError(RuntimeError):
    def __init__(self, kind: str, detail: str):
        super().__init__(f"{kind}: {detail}")
        self.kind = kind
        self.detail = detail


@dataclass
class PushResult:
    ok: bool
    kind: str  # ok network auth diverged rejected forbidden other
    detail: str = ""
    sha: str | None = None


PRE_PUSH_HOOK = """#!/bin/sh
# Fourward autonomy guard (installed by tools/fourward_autonomy). Only approved refs,
# fast-forward only, no deletions. Owner may bypass deliberately with --no-verify.
z=0000000000000000000000000000000000000000
while read local_ref local_sha remote_ref remote_sha; do
  case "$remote_ref" in
    {allowed_cases}) ;;
    *) echo "fourward pre-push guard: push to $remote_ref is not approved" >&2; exit 1;;
  esac
  if [ "$local_sha" = "$z" ]; then echo "fourward pre-push guard: deletion refused" >&2; exit 1; fi
  if [ "$remote_sha" != "$z" ]; then
    if ! git merge-base --is-ancestor "$remote_sha" "$local_sha" 2>/dev/null; then
      echo "fourward pre-push guard: non-fast-forward push refused" >&2; exit 1
    fi
  fi
done
exit 0
"""


class Git:
    def __init__(self, repo: str, gcfg: dict, scratch_dir: str, sleep=time.sleep):
        self.repo = repo
        self.cfg = gcfg
        self.scratch = scratch_dir
        self.sleep = sleep
        self.calls: list[list[str]] = []  # audit trail (tests assert no force pushes)

    # ------------------------------------------------------------------ plumbing
    def _env(self, extra: dict | None = None) -> dict:
        env = dict(os.environ)
        env.update({"GIT_TERMINAL_PROMPT": "0", "GCM_INTERACTIVE": "never", "LC_ALL": "C", "LANG": "C",
                    "GIT_OPTIONAL_LOCKS": "0"})
        if extra:
            env.update(extra)
        return env

    def run(self, *args: str, check: bool = True, env: dict | None = None, timeout: int = 300,
            input_text: str | None = None) -> subprocess.CompletedProcess:
        argv = ["git", "-C", self.repo, *args]
        for bad in ("--force", "-f", "--force-with-lease", "--mirror", "--delete", "--prune"):
            if args and args[0] == "push" and bad in args:
                raise GitError("forbidden", f"refused git push flag {bad}")
        self.calls.append(list(args))
        for attempt in range(15):
            p = subprocess.run(argv, capture_output=True, text=True, encoding="utf-8", errors="replace",
                               env=self._env(env), timeout=timeout, input=input_text)
            if p.returncode != 0 and "index.lock" in (p.stderr or ""):
                self.sleep(2)  # another git process (e.g. owner's client) is active: wait, never delete
                continue
            break
        else:
            raise GitError("index_locked", "index.lock held by another process")
        if check and p.returncode != 0:
            raise GitError("git_failed", f"git {' '.join(args[:3])}: {p.stderr.strip()[:500]}")
        return p

    def out(self, *args: str, **kw) -> str:
        return self.run(*args, **kw).stdout.strip()

    # ------------------------------------------------------------------ state
    def head(self) -> str | None:
        p = self.run("rev-parse", "--verify", "-q", "HEAD", check=False)
        return p.stdout.strip() or None

    def branch(self) -> str:
        return self.out("branch", "--show-current")

    def ref_sha(self, ref: str) -> str | None:
        if ref.startswith("refs/heads/"):
            fast = self._read_ref_file(ref)
            if fast is not None:
                return fast or None
        p = self.run("rev-parse", "--verify", "-q", ref, check=False)
        return p.stdout.strip() or None

    def _read_ref_file(self, ref: str) -> str | None:
        """Branch tip straight from .git (loose ref, then packed-refs). '' = absent, None = cannot tell."""
        gd = os.path.join(self.repo, ".git")
        if not os.path.isdir(gd):
            return None
        try:
            with open(os.path.join(gd, *ref.split("/")), "r", encoding="ascii") as f:
                sha = f.read().strip()
            return sha if re.fullmatch(r"[0-9a-f]{40}", sha) else None
        except FileNotFoundError:
            pass
        except OSError:
            return None
        try:
            with open(os.path.join(gd, "packed-refs"), "r", encoding="utf-8") as f:
                for line in f:
                    parts = line.strip().split(" ")
                    if len(parts) == 2 and parts[1] == ref and re.fullmatch(r"[0-9a-f]{40}", parts[0]):
                        return parts[0]
        except FileNotFoundError:
            pass
        return ""

    def remote_url(self) -> str:
        return self.out("remote", "get-url", self.cfg["remote"])

    def is_ancestor(self, a: str, b: str) -> bool:
        return self.run("merge-base", "--is-ancestor", a, b, check=False).returncode == 0

    def dirty(self) -> dict[str, str]:
        """path -> porcelain XY for every changed/untracked (non-ignored) path."""
        raw = self.run("status", "--porcelain=v1", "-z", "--untracked-files=all").stdout
        out: dict[str, str] = {}
        parts = raw.split("\0")
        i = 0
        while i < len(parts):
            entry = parts[i]
            if not entry:
                i += 1
                continue
            xy, path = entry[:2], entry[3:]
            out[path] = xy
            if xy[0] in "RC":  # rename/copy: next field is the source path
                i += 1
                if i < len(parts) and parts[i]:
                    out[parts[i]] = "D "
            i += 1
        return out

    def staged(self) -> list[str]:
        return [p for p in self.out("diff", "--cached", "--name-only", "-z").split("\0") if p]

    def tracked(self, path: str) -> bool:
        return self.run("ls-files", "--error-unmatch", "--", path, check=False).returncode == 0

    def head_blob(self, path: str) -> bytes | None:
        """Bytes of path at HEAD exactly as a checkout would write them (.gitattributes eol/binary rules
        applied, binary-safe), or None if absent there."""
        p = subprocess.run(["git", "-C", self.repo, "cat-file", "--filters", f"HEAD:{path}"], capture_output=True,
                           env=self._env())
        return p.stdout if p.returncode == 0 else None

    # ------------------------------------------------------------------ snapshots
    def snapshot_tree(self, paths: list[str]) -> str:
        """Tree of HEAD plus the given working-tree paths, built in a private index (no side effects)."""
        os.makedirs(self.scratch, exist_ok=True)
        fd, idx = tempfile.mkstemp(dir=self.scratch, prefix="index-", suffix=".tmp")
        os.close(fd)
        os.remove(idx)
        env = {"GIT_INDEX_FILE": idx}
        try:
            if self.head():
                self.run("read-tree", "HEAD", env=env)
            present = [p for p in paths if os.path.exists(os.path.join(self.repo, p))]
            absent = [p for p in paths if p not in present]
            for chunk in _chunks(present, 100):
                self.run("add", "--", *chunk, env=env)
            for chunk in _chunks(absent, 100):
                self.run("rm", "--cached", "-q", "--ignore-unmatch", "--", *chunk, env=env)
            return self.out("write-tree", env=env)
        finally:
            for f in (idx, idx + ".lock"):
                if os.path.exists(f):
                    os.remove(f)

    def commit_wip(self, paths: list[str], message: str) -> str:
        errs = validate_commit_message(message)
        if errs:
            raise GitError("bad_message", "; ".join(errs))
        wip_ref = "refs/heads/" + self.cfg["wip_branch"]
        tree = self.snapshot_tree(paths)
        wip_tip = self.ref_sha(wip_ref)
        head = self.head()
        parents: list[str] = []
        if wip_tip:
            parents.append(wip_tip)
        if head and head != wip_tip and not (wip_tip and self.is_ancestor(head, wip_tip)):
            parents.append(head)
        args = ["commit-tree", tree]
        for p in parents:
            args += ["-p", p]
        sha = self.run(*args, input_text=message + "\n").stdout.strip()
        upd = ["update-ref", wip_ref, sha] + ([wip_tip] if wip_tip else [])
        self.run(*upd)
        return sha

    def commit_green(self, paths: list[str], message: str) -> str | None:
        errs = validate_commit_message(message)
        if errs:
            raise GitError("bad_message", "; ".join(errs))
        if self.branch() != self.cfg["green_branch"]:
            raise GitError("wrong_branch", f"on {self.branch()!r}, expected {self.cfg['green_branch']!r}")
        pre = self.staged()
        if pre:
            raise GitError("unexpected_staged", f"index already has staged changes: {pre[:5]}")
        present = [p for p in paths if os.path.exists(os.path.join(self.repo, p))]
        absent = [p for p in paths if p not in present]
        for chunk in _chunks(present, 100):
            self.run("add", "--", *chunk)
        for chunk in _chunks(absent, 100):
            self.run("rm", "--cached", "-q", "--ignore-unmatch", "--", *chunk)
        staged = self.staged()
        allowed = {p.replace("\\", "/") for p in paths}
        extra = [s for s in staged if s not in allowed]
        if extra:
            self.run("reset", "-q", "--", *extra)  # unstage only what we staged by accident; worktree untouched
        if not self.staged():
            return None
        msg_file = os.path.join(self.scratch, "COMMIT_MSG.txt")
        os.makedirs(self.scratch, exist_ok=True)
        with open(msg_file, "w", encoding="utf-8", newline="\n") as f:
            f.write(message + "\n")
        self.run("commit", "-q", "--no-verify", "-F", msg_file)
        return self.head()

    # ------------------------------------------------------------------ remote
    def allowed_remote_branch(self, branch: str) -> bool:
        if branch not in (self.cfg["green_branch"], self.cfg["wip_branch"]):
            return False
        for pat in self.cfg.get("forbidden_refs", []):
            if re.fullmatch(pat.replace("*", ".*"), branch):
                return False
        return True

    def remote_sha(self, branch: str) -> str | None:
        p = self.run("ls-remote", "--heads", self.cfg["remote"], "refs/heads/" + branch, check=False, timeout=120)
        if p.returncode != 0:
            raise GitError(_classify_push_error(p.stderr), p.stderr.strip()[:300])
        line = p.stdout.strip().splitlines()
        return line[0].split()[0] if line else None

    def push(self, branch: str) -> PushResult:
        if not self.allowed_remote_branch(branch):
            return PushResult(False, "forbidden", f"branch {branch} is not an approved backup ref")
        if self.remote_url() != self.cfg["remote_url"]:
            return PushResult(False, "forbidden", "remote URL differs from the approved URL")
        local = self.ref_sha("refs/heads/" + branch)
        if not local:
            return PushResult(False, "other", f"no local ref {branch}")
        spec = f"refs/heads/{branch}:refs/heads/{branch}"
        p = self.run("push", "--porcelain", self.cfg["remote"], spec, check=False, timeout=600)
        if p.returncode != 0:
            return PushResult(False, _classify_push_error(p.stderr + p.stdout), (p.stderr or p.stdout).strip()[:500])
        try:
            remote = self.remote_sha(branch)
        except GitError as e:
            return PushResult(False, e.kind, "push ok but verification failed: " + e.detail)
        if remote != local:
            return PushResult(False, "other", f"remote {remote} != local {local} after push")
        return PushResult(True, "ok", "", local)

    def install_pre_push_hook(self) -> str:
        cases = "|".join("refs/heads/" + b for b in (self.cfg["green_branch"], self.cfg["wip_branch"]))
        hooks_dir = self.out("rev-parse", "--git-path", "hooks")
        hooks_dir = hooks_dir if os.path.isabs(hooks_dir) else os.path.join(self.repo, hooks_dir)
        os.makedirs(hooks_dir, exist_ok=True)
        path = os.path.join(hooks_dir, "pre-push")
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(PRE_PUSH_HOOK.replace("{allowed_cases}", cases))
        return path


def _classify_push_error(text: str) -> str:
    t = text.lower()
    if "pre-push" in t or "fourward pre-push guard" in t:
        return "forbidden"
    if "non-fast-forward" in t or "fetch first" in t or "rejected" in t and "stale info" in t:
        return "diverged"
    if "gh013" in t or "push protection" in t or "secret" in t or "gh001" in t or "large file" in t or "exceeds" in t:
        return "rejected"
    if "authentication failed" in t or "could not read username" in t or "permission to" in t or " 403" in t \
            or "access denied" in t or "repository not found" in t:
        return "auth"
    if "could not resolve host" in t or "unable to access" in t or "timed out" in t or "failed to connect" in t \
            or "connection" in t or "network" in t or "ssl" in t:
        return "network"
    if "rejected" in t:
        return "rejected"
    return "other"


def _chunks(seq: list, n: int):
    for i in range(0, len(seq), n):
        yield seq[i:i + n]
