# REV-03-rail-grinding: reviewer notes of session 4 (re-review after repair `03-rail-grinding-fix1-1`)

Independent review of task `03-rail-grinding`. Reviewed snapshot: `eb5524be12c599e9c1d3a892d7fb0b9261565c39`.
The reviewer changed no project file; it wrote only into this folder. The notes of the first verdict (snapshot
`fe4cadb9...`, NEEDS_FIX, one minor issue) stay in `REVIEW_NOTES.md` as they were.

**Verdict: PASS.** All six criteria pass with evidence of this session. The one issue of the first verdict,
`missed-transfer-record-loses-id-at-rail-end`, is fixed and the fix is demonstrated.

## 1. The snapshot

| Command | Outcome |
|---|---|
| `git diff fe4cadb9c22f62652f7356b3d61f95c25b621149 eb5524be12c599e9c1d3a892d7fb0b9261565c39 --stat` | 26 files. Code and tests: `scripts/flow/grind_judge.gd` (4 lines), `scripts/movement/movement_integrator.gd` (6), `scripts/movement/step_report.gd` (9), `tests/movement/test_collision_proxy.gd` (3), `tests/race/test_rail_grinding.gd` (197). Six documents under `docs/`. The rest: ledgers, evidence, handovers |
| `git diff eb5524be12c599e9c1d3a892d7fb0b9261565c39 --stat` | Tracked files: only `development/autonomy/RUN_LOG.jsonl` and `tasks.json` differ from the snapshot |
| `git diff --stat eb5524be...:<path> <path>` for the 14 untracked scripts and tests of the task (the 5 new scripts, the 9 new test files) | No output for each: byte for byte the snapshot. (Control: the same command against `fe4cadb9...:scripts/flow/grind_judge.gd` shows the 4 changed lines.) This closes "not verified" item 1 of the first verdict |
| `git diff eb5524be... --stat -- scripts tests resources docs ...` after all runs of this session | No tracked project file differs from the snapshot |

## 2. Commands of session 4 (repository root) and their outcomes

| # | Command | Exit | Outcome |
|---|---|---|---|
| 1 | `tools/dev/import` | 0 | no error line |
| 2 | `tools/dev/run_tests` | 0 | `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17 included=0`, `TESTS_DURATION run_msec=58671`, `TESTS_INFO passed=965 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=132 tests=965 failed=0`; rail suites: defaults 6, field 5, entry 9, grinding 13, rewards 10, snapshots 6, validation 5, each `failed=0`; hygiene 7, `failed=0` |
| 3 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-rail-grinding/repro.gd -- --out=.../repro_output_session4.md` | 0 | `REPRO_SUMMARY rows=20 as_the_rule=20 not_as_the_rule=0 errors=0` (before the repair: exit 1, `as_the_rule=12 not_as_the_rule=8`, `repro_output.md`) |
| 4 | `tools/dev/godot --headless -s res://.../probe_calm.gd -- --out=.../probe_calm_output_session4.txt --seeds=140` | 0 | `PROBE_SUMMARY failures=0` (before the repair: exit 1, `failures=4`, `probe_calm_output.txt`). Same seeds, same counts: 1120 runs, 258 rail ends in the air, 82 on the ground, 68 transfers completed, 1261 lane presses on a rail outside a transfer, 422 records `route_transition` / `outside_window`, 367 falls recovered at 86 m of route 0 or 2 m of route 1, 264 gates crossed on a rail, 1120 rewinds |
| 5 | `tools/dev/godot --headless -s res://.../probe.gd -- --out=.../probe_output_session4.txt --seeds=140` | 0 | `PROBE_SUMMARY failures=0`: cases 1 and 2 `ok` in all 8 rows; 1120 random runs and 1120 rewinds |
| 6 | `tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd -- --out=.../RAIL_WINDOWS_reviewer_session4.md` | 0 | `RAIL_WINDOWS_SUMMARY rows=12 holds=12` |
| 7 | `tools/dev/godot --headless -s res://.../probe_slots.gd -- --out=.../probe_slots_output_session4.txt --seeds=40` | 0 | `SLOTS_SUMMARY differences=0 errors=0`: 160 races of four, 640 racers with equal states in every tick, 4308 records equal |
| 8 | `tools/dev/run_tests -- --long` | 0 | `TESTS_LONG held_back=0 included=17`, `TESTS_DURATION run_msec=100524`, `TESTS_INFO passed=982 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=132 tests=982 failed=0` |
| 9 | `tools/dev/run_tests` (second sample, nothing else running) | 0 | `TESTS_DURATION run_msec=58835`, `TESTS_SUMMARY suites=132 tests=965 failed=0`, `engine_warnings=0` |

Commands 4 and 5 ran in the background at the same time as each other, after command 2 had ended; commands 2, 8
and 9 ran alone.

## 3. The repair checked

**The change** (read in the diff of the two snapshots and in the working files): `StepReport.missed_transfer_id`
(new field, reset by `clear()`); `MovementIntegrator._press_transfer` writes it instead of `report.transfer_id`
(line 809); the `TRANSFER_MISSED` branch of `GrindJudge._judge_rail` reads it (line 199). `_release_rail` and the
`GRIND_LOST` branch are unchanged, so a hit writes no `route_transition` / `hit` for a transfer that never started.
Grep over `scripts/`: no other reader or writer of the field; every other use of `report.transfer_id` in the judge is
a started, completed or cut-short transfer. No state byte changed: no pinned file is in the diff.

**Demonstrated.** The reproduction of the first verdict: all 8 rows that were wrong (LANE_RIGHT 1.0 and 0.5 ticks of
travel before the end of rail A, 60 and 120 ticks/s, 12 and 18 m/s) now read `route_transition` / `outside_window` of
711, key 4398046693128, group 711; the 12 control rows still hold; the state equals the twin's in all 20 rows. The
random probe that first met the case (seed 63) has no failure in 1120 runs.

**The two new tests** (`tests/race/test_rail_grinding.gd`, read in full):
- `test_a_missed_transfer_press_in_the_tick_of_the_rail_end_names_the_transfer`: through the race, 1.5, 1.0 and 0.5
  ticks before the end, towards and away from the transfer, both rates and speeds; it asks for exactly the one record
  with tick, outcome, reason, id, key, group, start tick and FLOW, for the events of the tick, for the snapshot of a
  twin, and at the end for exactly three records in the whole log.
- `test_a_missed_transfer_press_in_the_tick_of_a_hit_on_the_rail_names_the_transfer`: no valid course has a solid
  proxy in the clearance of a rail, so it steps `MovementIntegrator.step_on_course` and `GrindJudge.after_movement`
  directly against a blocker across rail A (minor and major, three inputs): the bits, the four report fields, the
  records (`outside_window` of 711, then `rail_grind` / `hit` of 701, nothing else), the one change `grind_ended`
  with the tag `minor` or `major`, the racer off its rail, and equal bytes for the three inputs. The signatures it
  calls are the ones of the scripts.
- The builder reports that both fail on the old code and that the hit test alone fails on the fix that the first
  verdict warned against (`03-rail-grinding-fix1-1/COMMANDS.md` section 4). Not repeated: the reviewer is read-only.
  The reviewer's own before and after outputs show the same for the rail end.

## 4. Per criterion

- **AC1 PASS.** `tests/race/test_rail_entry.gd` lines 64 to 136 read again: `_drop` 1e-9 m inside and outside each
  end of the entry volume, each side of the lateral tolerance, the top of the height band on the height at the end of
  the tick and the bottom on the height at its start, the minimum entry speed and 1e-9 m/s below it, each in a loop
  over 60 and 120 ticks/s and 12 and 18 m/s. `tests/movement/test_rail_field.gd` holds the exact boundary values. 9
  and 5 tests, `failed=0`. `RAIL_WINDOWS_reviewer_session4.md`: 12 rows hold.
- **AC2 PASS.** `tests/race/test_rail_grinding.gd` (13 tests, `failed=0`): the lane input, the window, the transfer,
  the hop; lines 385 to 441 read again: a racer on rail A with an open launch (taken by a restore) presses four
  times: the hop, the landing window alone, the trick window, then a duplicate that reaches the movement. Probes:
  1261 and 836 lane presses on a rail outside a transfer changed no lane state; 72 and 28 transfers started exactly
  where the observer expected.
- **AC3 PASS.** The same suite (ends, the fall at the anchor at 86 m, gates on a rail and in a hop, the line);
  `tests/race/test_rail_rewards.gd` (respawn, restore); `tests/race/test_rail_snapshots.gd` (6 tests). Probes of this
  session: 678 falls recovered at an anchor at or behind the place of the fall and before the next gate with the
  stage unchanged, 310 gates crossed on a rail, the stage recomputed from the gate positions alone in every tick,
  2240 rewinds with equal hashes and logs, no id paid twice.
- **AC4 PASS.** `tests/race/test_rail_rewards.gd` lines 23 to 135 and 198 to 252 read again: 10 once and `duplicate`
  the second time; `fell` pays nothing and a later clean grind is the first payment; 20 once for the transfer; at
  combo 6 the rail pays 30 and the transition the cap of 40; the full meter gives `meter_full_combo_only`; a shared
  group pays the highest base once and steps the combo once. The last clause, "every outcome has a reason in the
  skill log", is the repaired one: section 3. The observer of the probes accepted every one of the rail and
  transition records of 2240 runs and found none without its opportunity.
- **AC5 PASS.** `tests/data/test_rail_defaults.gd` (6) and `tests/data/test_flow_defaults.gd` (11), `failed=0`. The
  repair touched no pinned file and no tunable; the recorded-script, skilled-vs-safe and `MotionState` suites pass in
  the default and the long run. The table of the 44 re-pins (`docs/TESTING_GUIDE.md` section 9.3) is the one checked
  for the first verdict; those files are unchanged between the snapshots.
- **AC6 PASS.** `docs/FLOW_SYSTEM.md` section 20 read in full against the integrator and the judge: the snap, the
  ride, the hop, the window formula, the exits and payments, the technical connector (`tick - jump_tick < window`),
  the records, the state, the checks; 20.5 now states the rule of the missed press and 20.12 what stays undriven.
  KI-072: `RESOLVED by 03-rail-grinding` (`docs/KNOWN_ISSUES.md` line 537). `tools/dev/import` exit 0;
  `tools/dev/run_tests` exit 0, `failed=0`, 58671 and 58835 ms (the builder recorded 58174, 57949 and 58820).

## 5. Observations (no criterion fails by them)

1. The default run has 1.2 to 2.1 s left below 60 s in five runs of this tree (KI-066, open). The next task that adds
   suites has to make room first, as `docs/TESTING_GUIDE.md` says.
2. `RaceCourse._rail_clearance_problems` covers each rail at its own height; a transfer between rails of different
   heights passes heights that no check covers (I5, task `03-traversal-validation`). Carried over; read only.
3. The window of a technical connector is measured from the last jump or hop (`GrindState.jump_tick`), whatever put
   the racer in the air at the crossing. With the plan values nothing is paid outside the condition: the window is
   0.30 s and a jump or hop rises for 0.30 s (apex 1.5 m, 0.6 s in the air), so the racer cannot have landed or
   snapped and be in the air again inside the window. `RouteConnector.transition_problems` asks only for a positive,
   finite window: a connector authored with a longer one could pay a crossing whose air time comes from a rail end or
   a launch after an earlier jump. For `03-segment-templates` and `03-traversal-validation`. Read only.
4. KI-075 is honest about what no race drives: a hit on a rail and a hit during a transfer, the finish on a rail,
   `not_cleared` for a second technical connector, a rail on a branch, the Powerstep skid after a snap out of an
   E-held lane change. The first three cannot happen on a course that passes the checks.

## 6. Not verified

- The builder's bite runs (section 3): reported, not repeated.
- A hit on a rail through `RaceSimulation.step`: no valid course makes it.
- Feel (KI-007): no person has ridden a rail. The task has no visual criterion and no capture; no image was inspected.
