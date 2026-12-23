# Handover: REV-01-collision-recovery (independent review of 01-collision-recovery)

_Session 1, 2026-12-23, reviewer `claude-fable-5-2` (effort max). Repository HEAD `bbde8013160e` on
`dev/fourward-autonomy`; reviewed snapshot `09675829fcb014cc5582a799deda8f6cabc674c9`; reviewed task id
`01-collision-recovery`. Updated at the supervisor's 78 % context message._

## STATE AT THE END OF SESSION 1: THE REVIEW IS COMPLETE (read this first)

**Every acceptance criterion AC1 to AC11 was checked with evidence of this session, and the structured
verdict PASS was returned with this handover.** Nothing of the review is open. The supervisor's 78 % message
asked for a partial status; the verdict schema has no such status, and when the message arrived only one
command of the last unit (the reviewer's own probe) was left, which has since run. So the output is the
final verdict and not a partial one.

**If a fresh session is started all the same**, it needs about five minutes: run `tools/dev/import` and
`tools/dev/run_tests` (expect exit 0, `suites=46 tests=417 failed=0`, about 27 s), run the probe command
below (expect `PROBE_RESULT failures=0`), and return the same verdict unless one of them differs. It does
not need to re-read the scripts or the suites.

## What this session wrote (the review itself is read-only)

- `development/autonomy/handovers/REV-01-collision-recovery.md`: this file, on the supervisor's instruction.
- `development/autonomy/evidence/REV-01-collision-recovery/reviewer_probe.gd`: the reviewer's own probe
  (the engine may have put a `.uid` file beside it). No other file was created or changed.

## Commands run by the reviewer, with their real outcomes

| Command | Outcome |
|---|---|
| `git status --short`, `git rev-parse HEAD`, `git diff HEAD --stat`, `git diff HEAD -- <files>` | HEAD `bbde8013160e68111fa1ebef306fb0ef8cd03edc`; 22 tracked files changed, the new files untracked; all inside the builder's scope or the supervisor's own files |
| `tools/dev/import` | exit 0; no `SCRIPT ERROR:` and no `Parse Error:` line |
| `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=46 tests=417 failed=0`, `engine_warnings=0`, `run_msec=26577` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-01-collision-recovery/reviewer_probe.gd` | exit 0; `PROBE_RESULT failures=0` (details below) |
| `tools/dev/run_tests -- --filter=tests/hygiene` | exit 0; 7 tests, 0 failed (with the probe file in the tree) |
| `tools/dev/run_tests -- --filter=tests/project` | exit 0; 8 tests, 0 failed (with the probe file in the tree) |

**Probe output (verbatim lines):**
- `PROBE sweep rate=60 cases=2000 hits=717 clear=1283 missed=0 false_hits=0 grazing=0 wrong_moment=0
  limit_hits=162 lane_hits=378 jump_hits=318`
- `PROBE sweep rate=120 cases=2000 hits=694 clear=1306 missed=0 false_hits=0 grazing=0 wrong_moment=0
  limit_hits=164 lane_hits=375 jump_hits=317`
- Recovery ticks, as derived by hand before the run and as measured (all `match=true`): 60/s minor hit 60,
  recovered 81, unprotected 126; major 60, 132, 177 (stands up in lane 1, one left of the middle lane); fall:
  ground lost 60, fell 65, recovered 155, unprotected 200. 120/s minor 120, 162, 252; major 120, 264, 354;
  fall 120, 130, 310, 400. After each, the racer runs on at 12 m/s and is far beyond the proxy after 11 s.

The probe tests the resting boxes of racer and proxy at 201 moments of every tick: a third method beside the
slab test of `HazardField.sweep_entry` and the midpoint reference of `tests/movement/hazard_kit.gd`.

## Per-criterion result (evidence in the structured verdict)

AC1 PASS, AC2 PASS, AC3 PASS, AC4 PASS, AC5 PASS, AC6 PASS, AC7 PASS, AC8 PASS, AC9 PASS, AC10 PASS,
AC11 PASS. No issue was opened.

## Recorded limits that the next task must respect (not defects of this task)

- **KI-042:** a racer remembers one spent proxy. A course that puts a solid proxy between a gap and the
  anchor that serves it lets a racer without input fall into that gap again and again. Task
  `01-race-simulation` must validate its course against that (`docs/ARCHITECTURE.md` 4.14, "The report";
  `docs/KNOWN_ISSUES.md` KI-042).
- **Gaps are not swept** (TD-031 item 6): the point of the racer is tested at the end of a tick. A resting
  gap shorter than the way of one tick (0.3 m at 18 m/s and 60 ticks per second) takes no ground; the gap of
  the data is 5 m long. Course validation should refuse gaps shorter than the largest closing way of a tick.
- **A fall can be declared inside a minor recovery:** a racer that already sinks in a gap and is then hit by
  a minor proxy falls in the next tick (the fall check does not ask for protection). Each proxy still harms
  once. The race task must expect `FELL` while `recovery` is `MINOR` when it turns reports into events.
