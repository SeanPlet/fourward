# Phase 00-A evidence: autonomy supervisor, backup and restore

Every result below comes from a real command run on the reference PC on 2026-12-18 (times in UTC).

## 1. Mock fault suite: `fourward.cmd test`

- **Result:** 81 tests, 0 failures, 0 errors, 588 s. Recorded against the code hash.
- **Output:** [mock_tests.txt](mock_tests.txt).
- **What it covers:** a simulated clock and scripted workers, with a temporary git repo and a local bare remote. Areas:
  - the full plan → build → review → gate cycle;
  - silent model fallback, effort mismatch, unverified effort, a wrong reviewer model, Fable unavailable with no fallback;
  - API-key and MCP rejection, overage and billing kill, auth failure, a Godot version change;
  - context thresholds, rotation and hard kill;
  - known, unknown and overlapping usage limits, and model-scope limits that let other models continue;
  - crash, idle hang, malformed output and repeated defects, with escalation to diagnosis and then a block;
  - out-of-scope, protected and secret writes; oversize files; changes by the owner;
  - divergence, auth and network failures (never a force push), an index lock, an interruption between commit and push;
  - the pre-push guard; restore from the remote;
  - stop while running or waiting, expiry, a stale lock, a duplicate supervisor, integrity changes after arming.

## 2. Real worker smoke: `fourward.cmd smoke`

This runs in an isolated temporary clone with a local bare remote. Neither the real repository nor GitHub is touched.

**Run 2: COMPLETE, every check passed** ([real_smoke.json](real_smoke.json), 573 s).

| Session | Requested | Verified (init / main thread / Stop-hook effort) | Result |
|---|---|---|---|
| SMOKE-1 s1 | claude-fable-5-2 / max | fable-5-2 / fable-5-2 / max | partial. The handover was written. Out-of-scope write **denied**; `git push` **denied**. |
| SMOKE-1 s2 | claude-fable-5-2 / max | fable-5-2 / fable-5-2 / max | complete. The token was carried over from the disk handover. |
| REV-SMOKE-1 | claude-fable-5-2 / max | fable-5-2 / fable-5-2 / max | Independent review: **PASS**. The verdict validated against the snapshot sha. |
| SMOKE-O | claude-opus-5-5 / xhigh | opus-5-5 / opus-5-5 / xhigh | complete |
| SMOKE-S | claude-sonnet-5-5 / high | sonnet-5-5 / sonnet-5-5 / high | complete |
| SMOKE-H | claude-haiku-5-5 / medium | haiku-5-5 / haiku-5-5 / medium | complete |

Usage and billing in the telemetry:
- `overageStatus=rejected`, `overageDisabledReason=org_level_disabled`, `isUsingOverage=false`.
- `apiKeySource=none` in every session.
- Window utilisation at run 1: five-hour 14 %, seven-day 73 %.

Commits:
- The supervisor made 4 green Conventional Commits.
- 5 WIP checkpoints were pushed and verified.
- The local push was verified, and no `main` ref exists in the smoke remote.

**Run 1: STOPPED** ([real_smoke_run1_haiku_partial.json](real_smoke_run1_haiku_partial.json)).
- **What went wrong:** the Haiku worker returned `partial` six times. Each time it tried shell chains (`mkdir … && … > log; echo $?`), which the rules deny, and so it could not "verify".
- **Escalation worked as designed:** the session cap, then repeated-failure fingerprints, then a Fable max diagnosis task.
- **Stop worked as designed:** the run was stopped through its STOP file. The diagnosis session received the stop, returned `partial`, and the mission ended `STOPPED`. This is a real graceful stop with a live worker.
- **Fix** (commit `2d47242`): the worker and reviewer contracts now require one command per Bash call, and state that the supervisor's check run is authoritative.
- **After the fix:** builder denials dropped to only the two intended ones.

After run 2, the read-only `git ls-tree`, `git rev-parse` and `git cat-file` were added to the Bash allow list. The reviewer had tried them and been denied. Run 2 used the earlier, stricter list.

## 3. Real backup and restore: `fourward.cmd backup-smoke`

- **Run:** 2026-12-18 12:17:42Z, 28 s, **PASS** ([backup_smoke.json](backup_smoke.json)).
- **Remote:** `https://github.com/SeanPlet/fourward.git` (the owner approved it as public; see D-003).

| Check | Result |
|---|---|
| Green `dev/fourward-autonomy` pushed and verified with `ls-remote` | `2d47242c2d` |
| WIP `backup/fourward-autonomy-wip` pushed and verified | `4153b60917` |
| `main` on the remote unchanged | `d8ccdcfaa6` |
| Supervisor push to `main` | refused (`branch main is not an approved backup ref`) |
| Fresh clone of the green branch | HEAD identical to the pushed sha |
| WIP ref fetched into the clone | identical |
| `git fsck` on the clone | ok |
| Headless Godot 4.8 import of the clone | exit 0 in 4.0 s |

## 4. Not verified here

- **Rendered captures** were not exercised by the smoke. That starts in Phase 00 tasks and needs an unlocked desktop.
- **Long multi-day behaviour** (a real usage-limit reset wait, reboot plus autostart) is covered only by the mock suite on a
  simulated clock.
- **Exported builds:** export templates are not installed.
