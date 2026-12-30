# REV-03-rail-grinding: reviewer notes (final, session 3)

Independent review of task `03-rail-grinding`. Reviewed snapshot: `fe4cadb9c22f62652f7356b3d61f95c25b621149`.
The reviewer changed no project file; it wrote only into this folder (and, in session 2 on the supervisor's
instruction, its own handover).

**Verdict: NEEDS_FIX, one issue (minor): `missed-transfer-record-loses-id-at-rail-end`.** AC1, AC2, AC3, AC5 and AC6
pass; AC4 fails on its last clause in one reproduced case.

## 1. The snapshot

- `git diff 3ae562876c4a20fd08e1b2d4d21ce2c432ace980 fe4cadb9c22f62652f7356b3d61f95c25b621149 --stat`: 10 files, all
  under `development/autonomy/` (ledgers, the reviewer's handover and evidence). The code, the tests, the resources and
  the documents under review are the ones that sessions 1 and 2 read.
- `git diff fe4cadb9c22f62652f7356b3d61f95c25b621149 --stat`: among tracked files only `development/autonomy/RUN_LOG.jsonl`
  and `tasks.json` differ from the snapshot. The untracked files of the task are listed there as deleted because the
  index does not hold them; a byte comparison of them by `git hash-object` was denied by the permission mode and is
  **not verified**.

## 2. Commands of session 3 (repository root) and their outcomes

| # | Command | Exit | Outcome |
|---|---|---|---|
| 1 | `tools/dev/import` | 0 | no error line |
| 2 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-rail-grinding/repro.gd -- --out=development/autonomy/evidence/REV-03-rail-grinding/repro_output.md` | 1 | `REPRO_SUMMARY rows=20 as_the_rule=12 not_as_the_rule=8 errors=0` (section 3) |
| 3 | `tools/dev/run_tests` | 0 | `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17 included=0`, `TESTS_DURATION run_msec=59169`, `TESTS_INFO passed=963 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=132 tests=963 failed=0`; the seven rail suites: defaults 6, field 5, entry 9, grinding 11, rewards 10, snapshots 6, validation 5, each `failed=0` |
| 4 | `tools/dev/run_tests -- --filter=tests/hygiene/` | 0 | `tests=7 failed=0`, `run_msec=8809` (the suite scans `scripts`, `scenes` and `tests`; the reviewer's scripts lie outside them) |
| 5 | `tools/dev/run_tests -- --long` | 0 | `TESTS_LONG held_back=0 included=17`, `TESTS_DURATION run_msec=101010`, `TESTS_INFO passed=980 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=132 tests=980 failed=0` |
| 6 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-rail-grinding/probe_slots.gd -- --out=development/autonomy/evidence/REV-03-rail-grinding/probe_slots_output.txt --seeds=40` | 0 | `SLOTS_SUMMARY differences=0 errors=0` (section 5) |
| 7 | `git diff HEAD -U1 -- <the seven pinned test files>`, `git diff HEAD --stat -- tests/ resources/ scripts/` | 0 | only hash strings and their comments changed; no finish tick, no fraction (section 4, AC5) |
| 8 | `git hash-object <the 14 new rail files>` | denied | not run (section 1) |

Earlier sessions (outcomes in the handover `development/autonomy/handovers/REV-03-rail-grinding.md`): default run
58843 ms (session 1) and 58600 ms (session 2), both `failed=0`; the builder's rail windows tool into
`RAIL_WINDOWS_reviewer.md`, `rows=12 holds=12`; `probe.gd --seeds=140`, `PROBE_SUMMARY failures=0`
(`probe_output.txt`); `probe_calm.gd --seeds=140`, `PROBE_SUMMARY failures=4`, all four the case of section 3
(`probe_calm_output.txt`).

## 3. The defect: `missed-transfer-record-loses-id-at-rail-end` (minor)

**What happens.** A racer on a rail presses the lane key towards the transfer of that rail, outside the window of the
transfer, in the tick in which it reaches the designated end of the rail. The skill log gets
`route_transition` / `outside_window` with **opportunity id -1, key -1 (`SkillActionId.INVALID_KEY`) and group -1**.
One tick earlier the same press gets the record of the transfer: id 711, key 4398046693128, group 711.

**Reproduced** (`repro.gd`, output `repro_output.md`): 20 rows, at 60 and 120 ticks per second and at 12 and 18 m/s.

| Press (LANE_RIGHT on rail A, far outside the window 50 m to 55.4 m) | Record of the tick | As the rule says |
|---|---|---|
| 3.5 and 1.5 ticks of travel before the end (control; still on the rail after the tick) | `outside_window` of 711 | yes, 8 of 8 rows |
| 1.0 and 0.5 ticks before the end (the tick has `grind_ended 701 completed`) | `outside_window` of **-1** | **no, 8 of 8 rows** |
| LANE_LEFT 0.5 ticks before the end (control: no transfer leads left) | none | yes, 4 of 4 rows |

In every row the snapshot of the racer equals that of a twin that pressed nothing: no FLOW, no state byte and no hash
is affected. The only reader of the log in the game is `scripts/debug/skill_readout.gd`, which would print the id -1.

**Cause** (read in `scripts/movement/movement_integrator.gd`): `_press_transfer` (line 807) writes the missed transfer
into `report.transfer_id` and returns `TRANSFER_MISSED`; later in the same tick `_ride` (line 855) calls
`_release_rail`, which overwrites `report.transfer_id` with `grind.transfer_id` (line 789), `NONE` because no transfer
runs; `GrindJudge._judge_rail` (lines 195 to 198) then records `report.transfer_id`. `_lose_rail` (line 778) calls the
same `_release_rail`, so a missed press in the tick of a hit on a rail loses its id in the same way (read only: no
valid course makes a hit on a rail, `docs/FLOW_SYSTEM.md` section 20.6 exit 4).

**What it is measured against.**
- AC4: "every outcome has a reason in the skill log". The refusal is in the log under no opportunity and with an
  invalid key, so `Rails.records(simulation, route_transition, 711)`, the reader of the builder's own suites and tool,
  does not find it.
- `docs/FLOW_SYSTEM.md` section 20.5 ("a press towards a transfer of the rail outside its window ... writes one record
  `route_transition` / `outside_window`") and section 20.6 ("Every outcome has a record of the skill log with the
  outcome, the id, ...").
- `scripts/movement/step_report.gd` line 38: `transfer_id` is documented as "the one whose window a lane press missed".
- `tests/race/test_rail_grinding.gd` lines 84 to 89: the builder's own test asks for "one more record" of the transfer
  711 for a press outside the window; it does not press in the tick of the rail end.
- 01 "Implementation contracts": "Each event logs reason for qualification/rejection"; plan section 3 item 3.

**Fix hypothesis.** Give the missed transfer a field of its own in `StepReport` (for example `missed_transfer_id`,
cleared by `clear()`), written only by `_press_transfer` and read only by the `TRANSFER_MISSED` branch of
`GrindJudge._judge_rail`. Merely not overwriting `report.transfer_id` in `_release_rail` is not enough: the
`GRIND_LOST` branch would then write a false `route_transition` / `hit` for a transfer that never started. Add a test
to `tests/race/test_rail_grinding.gd`: on rail A, 0.5 and 1.0 ticks of travel before `A_END`, LANE_RIGHT gives exactly
one record `route_transition` / `outside_window` of 711 with the key and the group of the transfer and no record of
another id, at both rates and both speeds. Extend the `StepReport` field test in
`tests/movement/test_collision_proxy.gd` and the `StepReport` block of `docs/ARCHITECTURE.md` if a field is added. No
state byte changes, so no pin should need a re-pin; the default run must stay under 60 s (it has 0.8 to 1.6 s left).

## 4. Per criterion

- **AC1 PASS.** `tests/race/test_rail_entry.gd` (9 tests) and `tests/movement/test_rail_field.gd` (5 tests): along the
  route just inside and just outside both ends of the entry volume, across it on both sides of the lateral tolerance,
  in height at the top and the bottom of the band, at the minimum entry speed and 1e-9 m/s below it, each at 60 and
  120 ticks per second and at 12 and 18 m/s (lines 64 to 136 read again in session 3). `RAIL_WINDOWS_reviewer.md`:
  12 rows hold.
- **AC2 PASS.** `tests/race/test_rail_grinding.gd` lines 23 to 265 (read again in session 3): a lane input away from
  or before a transfer leaves the snapshot equal to a twin's; the window at `opens - 1e-9`, `opens`, `closes - 1e-9`,
  `closes`; the transfer ends on rail B and a second press is dropped; the hop leaves the rail with the speed of a
  jump; the four presses in the order hop, landing window, trick window, duplicate.
- **AC3 PASS.** Lines 268 to 447 of the same suite (the end on the ground and above it, the fall at the anchor at
  86 m behind the gap with stage and gate count kept, the gate on a rail and in a hop, the line with both gates in
  order); `tests/race/test_rail_rewards.gd` lines 370 to 427 (respawn and restore); `tests/race/test_rail_snapshots.gd`.
  The probes: 367 falls recovered at an anchor behind the fall, 264 gates crossed on a rail, 1120 rewinds with equal
  hashes and logs, one payment per id in every run.
- **AC4 FAIL (minor), on "every outcome has a reason in the skill log" only.** Section 3. Everything else of AC4
  holds: 10 once per rail id, nothing after a fall or a hit, 20 once per id, no bonus outside the condition, the cap
  of 40, the shared group, the full meter, duplicates (`tests/race/test_rail_rewards.gd`, read again in session 3;
  the probes).
- **AC5 PASS.** `tests/data/test_rail_defaults.gd`: nine plan values, each a row that cites TD-058, and the two pack
  values 10 and 20 in `tests/data/test_flow_defaults.gd` citing 01. The diff of the pinned suites changes hash strings
  only: the finish ticks and fractions of `tests/flow/test_skilled_vs_safe.gd` (3794 / 0.537312303970785, 3442 /
  0.780780945548513, 7589 / 0.0652886996249287, 6885 / 0.8440775067232819) and `FINISHES` of the recorded scripts are
  untouched, and `tests/movement/test_motion_state_bytes.gd` only gains `GRINDING == 4`. `docs/TESTING_GUIDE.md` lines
  1109 to 1131 list all 44 re-pins with old and new values; six pairs were compared with the diff and agree.
- **AC6 PASS.** `docs/FLOW_SYSTEM.md` section 20 describes the rules that the suites and the probes meet; where the
  code departs from it (section 3) the document is right and the code is to be fixed. KI-072 is resolved (the row of
  section 13 and the head of the file). `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0, `failed=0`; the
  builder recorded 58373 ms and the reviewer measured 58843, 58600 and 59169 ms, all under 60 s.

## 5. Four racers together against the same four alone (session 3)

The rail suites and the earlier probes run one racer. `probe_slots.gd` starts the slots 0 to 3 on rail A (31 m and
46 m), on rail B (41 m) and on the ground before rail C, gives each seeded random inputs to the finish, and runs each
racer alone with the same start and inputs. Output `probe_slots_output.txt`: 160 races of four (171,336 ticks), 640
racers whose `RacerState` bytes were equal in every tick up to their finish, 4308 records of the skill log equal,
`differences=0`. The races met 68 completed transfers, 407 hops, 148 rail ends, 619 paid grinds and 102 paid
transitions.

## 6. Observations (no criterion fails by them)

1. `RaceCourse._rail_clearance_problems` covers each rail at its own height; a transfer between rails of different
   heights passes heights that no check covers. It belongs to I5 of task `03-traversal-validation`. Read only.
2. KI-075 is honest about what no suite drives: the record of a hit on a rail, the finish on a rail, `not_cleared` for
   a second technical connector, a rail on a branch in a race. The first two cannot happen on a course that passes the
   checks.
3. KI-075, "a snap out of a Powerstep lane change": read in session 3. The skid of TD-049 counts ticks
   (`PowerstepState.skid_ticks_left`) and does not wait for `LANE_CHANGE_COMPLETED`, so after a snap it runs down on
   the rail and its speed commitment applies there. That costs the racer speed and gives it nothing; no rule of
   `docs/FLOW_SYSTEM.md` is broken by reading. Not executed: the fixture has no dodge opportunity beside a rail.
4. The default run has 0.8 to 1.6 s left below 60 s (KI-066).

## 7. Not verified

- The untracked files of the task byte for byte against the snapshot (section 1).
- The missed press in the tick of a hit on a rail (section 3): read, not executed.
- Feel (KI-007): no person has ridden a rail.
