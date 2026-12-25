# Review notes: REV-02-perfect-dodge-slide

Reviewer session: claude-opus-5-5, effort max, fresh context. Reviewed snapshot
`6412db154279f9fbe4f9d3fec2ec1650e21be1d6` (working tree on HEAD `cbc269f`). Verdict: **PASS**.

## Commands run by the reviewer (repository root, one command per call)

| # | Command | Outcome |
|---|---|---|
| 1 | `git status`; `git rev-parse HEAD`; `git cat-file -t 6412db15...`; `git log -1 6412db15...` | Tree has the task files; HEAD cbc269f; snapshot is a commit (WIP checkpoint, parent 4eda431) |
| 2 | `git diff --stat 6412db15...` | Tracked differences only in the supervisor's `RUN_LOG.jsonl` and `tasks.json` (untracked task files appear as deletions, an artefact) |
| 3 | `git ls-tree -r 6412db15... -- <task paths>` | Every task file is in the snapshot |
| 4 | `git hash-object <files>` | Denied (no approval surface); not retried |
| 5 | `git diff HEAD --stat` and per-file diffs | 28 tracked files changed; none in `scripts/movement` or `tests/movement` |
| 6 | `tools/dev/import` | exit 0; every step `[ DONE ]`; no `SCRIPT ERROR:` / `Parse Error:` |
| 7 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=96 tests=766 failed=0`; `TESTS_LONG held_back=7 included=0`; `TESTS_DURATION run_msec=59189`; only the 3 expected probe `ERROR:` lines |
| 8 | `tools/dev/run_tests -- --long --filter=tests/flow/` | exit 0; suites=9 tests=50 failed=0; `included=2` (`test_perfect_windows.gd` tests=3, every tick of every window) |
| 9 | `tools/dev/godot --headless -s res://tests/flow/windows_tool.gd -- --out=res://development/autonomy/evidence/REV-02-perfect-dodge-slide/WINDOWS_rerun.md` | exit 0; `WINDOWS_RATE rate=60 ... rows=156 holds=156`, `rate=120 ... rows=156 holds=156`, `WINDOWS_SUMMARY rows=312 holds=312` |
| 10 | `tools/dev/godot --headless -s res://tests/flow/script_flow.gd -- --out=res://development/autonomy/evidence/REV-02-perfect-dodge-slide/script_flow_rerun.log` | exit 0; `SCRIPT_FLOW_SUMMARY runs=28 same_finish=28 flow_earned_total=0` |

## Independent checks by reading

- Hazards counted from `row_cells` of `resources/maps/greybox_course.tres`: 70 proxies = 22 signs (slides) + 19 blockers
  with a free neighbour lane (dodges, 202 included) + 29 excluded (24 low barricades, gap 142, blockers 110, 124, 290,
  294 without a free neighbour). The exclusion reason for low barricades matches the Phase 01 authored safe option
  (jump) in `tests/race/test_course_safe_options.gd`.
- Finish ticks and fractions pinned in `FINISHES` equal Phase 01 evidence: GATE-01 `finish_runs_gate.jsonl` (clean at
  60: 3794 / 0.537312303970785), 01-race-simulation `finish_runs_120.jsonl` (clean at 120: 7589 / 0.0652886996249287),
  01-race-simulation COMMANDS lines 74-77 (clean_18 2594/5189, recovery_minor 3801/7603, recovery_major 3881/7762,
  recovery_fall 3942/7884).
- Old/new race pins in COMMANDS 3.6 match the old/new literals of the diff of `test_race_determinism.gd`,
  `test_recorded_scripts.gd`, `test_scripted_race_runs.gd`.
- Scheduled blocker 202: reach 399.5 to 424.5 m (s -0.5..0.5 at 424, delta_s -24), approach 387.5 m, so the train
  never comes nearer than 12 m to the trigger and every phase leaves the window after the approach (closing speed is
  bounded by the 18 m/s cap; the train stops at 399.5).
- Edge cases: the integrator never reverses a running lane change (a press is queued, `_press_lane`), so a fresh
  `LANE_CHANGE_STARTED` is always from a lane centre, as the validator's dodge profile assumes; a turn-back exists
  only inside `_stumble` (a minor hit), whose tick carries `HIT_MINOR` and is ignored by the validator. A judgement
  costs about one full sweep plus a few early-exit sweeps (the loop stops at the last safe start), not a quadratic
  scan.

## Risks noted (no criterion fails)

- Default run 59189 ms in this review (builder 58403 to 58850): under 60 s with 0.8 s left. Recorded as KI-066; the
  next Phase 02 task that adds tests must save time first.
- Respawn and recovery re-approaches are exercised by placing the racer back through a state write that keeps FLOW and
  attempts, not by a real fall respawn; the rule (one attempt per opportunity per race, attempts and ledger in the
  canonical state) makes the result hold for any re-approach.
- Windows are checked against each opportunity's own proxies and one schedule phase per speed for 202; the
  consolidated greybox-course G1 suites belong to task `02-skill-gate-suites`.
