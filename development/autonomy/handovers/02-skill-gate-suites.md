# Handover: 02-skill-gate-suites (end of session 2, status partial)

## Goal
G1 (E1..E5 of docs/plans/PHASE_02.md 4.1) and G3 (4.3) suites in tests/flow, the guard tool
tests/flow/skill_guards.gd (JSONL per scenario + summary; exit 0/1/2), a new recovery script with
skill actions under resources/maps/greybox_scripts, docs (TESTING_GUIDE, FLOW_SYSTEM section 17,
task log row in DEVELOPMENT_STATUS), evidence COMMANDS.md + skill_guards.jsonl.

## Files of this task (all new unless marked)
- `tests/flow/fixtures/guard_course.gd`: open course, rows 400/460/520 "..B..","..O..","..T.." +
  derived opportunities + launch (ramp 901 lane 2 600..606, landing 902 to 660, group 900);
  `OPEN_UNTIL_M` 300; finish 760.
- `tests/flow/guard_kit.gd`: RATES, SPEEDS, COURSES, CLEAR_SECONDS 10, SPAM_ACTIONS, SPAM_RECORDS,
  LAUNCH_PATTERNS (4), FLIGHT_SECONDS 1.5, LAUNCH_CAP 25; `class Run` (+ presses, tricks,
  landings, records, reasons; `line()`); `class PlacedRace` + static caches: `course_of` (built
  once, never mutate), `clear_race_of(course, rate, speed)` and `launch_race_of(...)` (placed +
  take_off snapshots, restored before each run); `clear_stretches`, `clear_inputs` (e1_weave,
  e1_weave_e_held, e2_<action>_every_tick|_seeded), `spam_scenarios`, `weave_press`, `clear_race`,
  `run_clear`, `count_events`, `read_flow`, `read_log(run, sim, dropped_before)`,
  `spam_log_problems`, `launch_spam(course, rate, speed, pattern, seed)`, `judge_zero`,
  `judge_launch`.
- `tests/flow/test_skill_guard_weave.gd` (E1, 3 tests, PASS, 529 ms with the cache).
- `tests/flow/test_skill_guard_spam.gd` (E2, 2 tests, PASS, 1022 ms): spam on flat track 2 s per
  run (all 10 scenarios x 2 courses x 2 rates x 2 speeds) + log reasons; launch spam (4 patterns,
  <=1 trick, <=1 landing, <=25; from take-off exactly 1+1).
- CHANGED `tests/flow/test_perfect_rules.gd`: `LONG_TESTS` = [test_weaving_and_action_spam_where_
  no_window_is_reachable_pay_nothing] with a comment naming E1/E2 (when E4 exists, add it to the
  comment: the random mixed bits).
- Evidence COMMANDS.md sections 1-5 (+ step_cost_before.log written by the tool).

## State of checks (session 2)
- Baseline: run_msec=58940 (102 suites, 812 tests). E1+E2 filter run exit 0; hygiene exit 0.
- Full `tools/dev/run_tests` after E2 + the LONG move: exit 0, `run_msec=59569`, suites=103
  tests=813, held_back=8 (COMMANDS.md section 6). Only ~0.4 s left: make savings BEFORE adding
  the next suite (move test_trick_landing flat spam to LONG now; then E1 distance check + move
  test_powerstep_rules empty weave; consider the RaceSimulation.step fast paths).

## Facts found (do not re-read)
- KI-042 (`RaceCourse._anchor_problems`): no proxy between a gap and its anchor -> a REAL respawn
  re-approaches only a launch: fixture with anchor before ramp.start_s (not on the ramp) and a gap
  after landing_end_s (gap must not reach the landing). Dodge/slide/Powerstep: real hit/fall +
  recovery, then `PerfectKit.place(...)` back before the opportunity (keeps ledger/skills).
- Fall respawn = anchor with greatest s <= ground_lost_s among stage anchors. Greybox gap 142 at
  row 300 lane 2, anchor 290.
- `RaceInputScript` = presses only; `InputScriptPlayer.frame_at` held=0 -> new script: perfect
  dodges/slides, JUMP_CONTEXT trick/landing, BOOST, one hit/fall; no Powerstep (no format change).
- `test_recorded_scripts.gd`: folder test compares with `all_scripts()` -> add the new script;
  reuse `check_recovery_script`; recovery repeats (equal hashes) as a new LONG test.
- `tests/flow/test_flow_crash.gd` already proves the G3 deductions for minor/major/fall at both
  rates (by restore). G3 suite adds: respawn re-opens no paid opportunity, skips no checkpoint,
  Overdrive variant, the new script.
- Helpers: PerfectKit.approach/place/play/perfect_records; PowerstepKit.setup/run/play/
  set_powerstep/granted_lead; LaunchKit.fixture/race_before_ramp/step_to_take_off/fly/records_of.
- E4 bound: 40 x distinct reward groups reached (hazard opp if max s >= approach_s; launch if max
  s >= ramp.start_s) + FLOW_ONLY: 60 x distinct dodge opportunities reached.
- Per-run race set-up is expensive (~25 ms): always use the cached placed races.

## TIME BUDGET (critical)
- Further LONG candidates once covered: test_trick_landing::test_jump_and_jump_context_spam_on_
  flat_track_for_10_s_pays_nothing (~0.25 s, covered by E2 now); test_powerstep_rules::
  test_an_empty_weave_with_e_held_gives_no_charge_no_flow_and_no_distance (~0.28 s; first add
  "distance < straight run" to E1 with E); test_flow_boost::test_boost_at_39_flow_changes_nothing.
- Optional: safe fast paths in `RaceSimulation.step` (guards around `_decide_queued`,
  `_refuse_queued`, `_flow.after_movement`, `_add_flow_events`; inline no-source
  `speed_multiplier`); pins must stay identical; re-measure step_cost.

## Remaining work (in order)
1. Time savings first (see TIME BUDGET), re-measure the full run.
2. E5 suite test_skill_guard_boost.gd (BOOST at 0/39, empty-chain release, second cashout inside
   1.5 s: mini_turbo_active + lockout, FLOW_ONLY too; speed+meter vs a control run, hash for BOOST).
3. E3 suite test_skill_guard_repeat.gd (each source after minor/major/fall + respawn; launch real
   respawn fixture; restore+replay; old-tick frames resent).
4. E4 suite test_skill_guard_fuzz.gd (small sample) + bound.
5. G3 suite test_recovery_with_flow.gd + new script `recovery_skill.tres` via a new tool in
   tests/flow (NOT record_scripts.gd); add to all_scripts(), RECOVERIES, PINNED, FINISHES.
6. Tool tests/flow/skill_guards.gd -> evidence skill_guards.jsonl; injected failure (exit 1).
7. Bite runs (MUTATION, revert), docs (TESTING_GUIDE, FLOW_SYSTEM 17, DEVELOPMENT_STATUS row, TD
   or KI for any defect), final import, run_tests, --long; COMMANDS.md.

## Next action
Add `LONG_TESTS` to tests/flow/test_trick_landing.gd for
`test_jump_and_jump_context_spam_on_flat_track_for_10_s_pays_nothing` (comment: E2 in
test_skill_guard_spam.gd), then write tests/flow/test_skill_guard_boost.gd (E5) and measure.
