# Handover: 02-trick-landing (session 5; supervisor checkpoint at 66 % context)

## Session 5 state (read first)
- DONE in session 5 (not yet in COMMANDS.md; write as section 6 with these outputs):
  - `tools/dev/import` exit 0 at session start (no SCRIPT ERROR / Parse Error).
  - `tools/dev/run_tests -- --filter=tests/race/test_race_determinism` (second process): exit 1, `tests=5
    failed=2`, the same four new values as repin_first_run.txt (60 final 2c53afe19aa7a652 samples
    313e816bb3c3b5db; 120 final 73c960e5bffd1a59 samples 556adcd369a635bc).
  - Re-pinned (old values kept in the comments): tests/race/test_race_determinism.gd PINNED,
    tests/race/test_recorded_scripts.gd PINNED (28), tests/app/test_scripted_race_runs.gd HEADLESS_FINAL_HASH.
    FINISHES untouched (finish ticks/fractions unchanged).
  - tests/flow/test_flow_state.gd: sizes 387/448/1633 (LaunchState.BYTES 48), version 5, tests renamed
    `test_a_snapshot_of_version_5_round_trips_with_every_flow_field`, `test_snapshots_of_versions_1_to_4_are_refused`
    (layout 4 = current flow+skills without launch). `--filter=tests/flow/test_flow_state`: exit 0, 9 tests.
  - docs/ARCHITECTURE.md: blocks RacerState, RaceSimulation, RaceEvents (+ event table rows perfect_action,
    skill_missed, landing_penalty), FlowChange, SkillOpportunitySet, SkillActionValidator; section 4.10 rows
    (JUMP_CONTEXT priority = TD-050 item 4, RacerState fields, 23 event types); NEW section 4.25 (blocks
    LaunchOpportunity, LaunchState, LaunchJudge; tick order; change table, whose CourseVisuals row is STILL TO
    BUILD). tests/architecture/test_interface_document.gd IMPLEMENTED + LaunchOpportunity, LaunchState,
    LaunchJudge. `--filter=tests/architecture/`: exit 0, 31 tests.
- NOTHING else changed in session 5. tests/flow/launch_kit.gd is still untested (no suite uses it).

## Next actions (in order)
1. Write tests/flow/test_trick_landing.gd (uses launch_kit; build one take-off snapshot per rate x speed on
   `Launch.fixture()` and restore it per case; extend `fly` to return per-step speed/mode/meter). Cases:
   structure of the greybox launch (ids 1001/1002, group 1000, ramp lane 0 642..648 lip 0.8 m 10 m/s, landing
   lanes 0..4 648..672, offset 0.05, windows 18/9 ticks at 60 and 36/18 at 120, course.problems() empty, flight
   lands on the eligible surface at 12/18 without a hit); trick press on first/last tick pays 10 only at the
   landing tick (meter 0 before); press at first-1 / last+1 pays 0 (skill_missed tag trick / perfect_landing);
   no trick after a hit (fixture rows [112] "..B.." with landing_from 140; and a low barricade "..L.." at the
   landing s); landing press at C-W+1 and C pays 15, speed unchanged; press at C-W or none -> speed*0.85,
   landing_penalty reason outside_window / no_press; flat jumps (JUMP and JUMP_CONTEXT at s=40) no records, no
   speed loss, JUMP_CONTEXT = same motion as JUMP; caps at combo 0,3,6,9,12: paid == min(25*m, 40); spam every
   tick from T+1 -> one trick + one landing; spam 10 s of JUMP_CONTEXT and JUMP|JUMP_CONTEXT on flat (fixture
   placed at 170) pays 0; JUMP never tricks/lands; priority fixture offset 0.5 s: press at landing_first -> landing
   (trick no_press), presses landing_first and +1 -> both; a taken press buffers no jump; lane change
   LANE_LEFT|JUMP_CONTEXT at trick_first completes in the air, avoids blocker row 170 "..B.." (control without
   it hits); arc same in two runs, samples on h = 0.8 + 10t - g t^2/2 (t = (s-lip)/speed), contact seconds at
   60 vs 120 within 1/60 s; restore mid-flight replays and pays once; restore refuses launch id 9999; finish
   during flight closes `finished` (needs a finish_s param in Launch.fixture).
2. tests/race/test_course_safe_options.gd: pass a GroundProfile with the course ramps (set_ramps from
   course.opportunity_set.launches) to step_on_course; add a run over the ramp in lane 0 at 12/18, both rates.
3. Camera: add a launch recording/window to tests/camera/camera_kit.gd (greybox, racer placed in lane 0 at 632 m,
   no input, until 1 s after the landing) + new tests: air margin >= 0.1 and no racer outside (V2), camera rise
   <= 0.5 * apex, landing overshoot <= 0.05, rest <= 0.02 from 0.5 s after the landing (V3), at 12/18, the four
   sequences. Do NOT add it to Kit.WINDOWS.
4. scripts/environment/course_visuals.gd: ramp wedge + landing zone from the data; extend
   tests/environment/test_course_visuals.gd (proxy-against-mesh style bounds of the ramp and landing visuals).
5. Docs: FLOW_SYSTEM.md section 16 (rules, priority 16.4, tests), TD-050 (finish: penalty 0.85, priority,
   placement, snapshot 5, re-pin list), ARCH section 5 FLOW row, TESTING_GUIDE (re-pin note), DEVELOPMENT_STATUS
   row, KNOWN_ISSUES if any; scripts/core/input_frame.gd JUMP_CONTEXT comment (Phase 02 priority) + ARCH 4.3 block
   comment if the block text is compared (comments are not compared).
6. Final `tools/dev/import` + `tools/dev/run_tests` into COMMANDS.md (run_msec after; must stay < 60 s).

## Goal
One marked launch (ramp of the ground profile) + eligible landing surface on the greybox course; trick (10, 0.30 s
window, offset after take-off as data), perfect landing (15, last seconds_to_ticks(0.15) ticks before contact),
LAUNCH group base cap 25 / group cap 40; landing penalty (TD plan value 0.85); JUMP_CONTEXT airborne priority
(landing > trick; one action per press; ground = Phase 01 jump; JUMP never tricks); camera V2/V3 at apex; docs.

## Facts for the tests
- Movement: g = 33.33 m/s^2 (apex 1.5 m, air 0.6 s), jump speed 10 m/s. Launch: apex 2.3 m at 0.3 s, contact
  ~0.6715 s after the lip (C-T ~40 ticks at 60, ~81 at 120); lands ~8.1 m (12 m/s) / ~12.1 m (18 m/s) past the lip.
- Judge (scripts/flow/launch_judge.gd): landing window [C-W+1, C] checked first, then trick [T+off, T+off+L-1];
  untaken press -> duplicate or outside_window (+ SKILL_MISSED, tag trick if tick <= trick_last else
  perfect_landing) and goes on to the movement (buffers a jump). Hit/fall -> both records `hit`. Finish -> `finished`.
- Events: perfect_action (magnitude id, tag trick/perfect_landing) at the landing tick; skill_missed; landing_penalty.
- Economy: group multiplier fixed at first grant; LAUNCH base sum capped 25, credited capped 40.
- Greybox data (resources/maps/greybox_opportunities.tres): ramp 1001 lane 0 642..648 lip 0.8 m 10 m/s; landing
  1002 lanes 0..4 648..672; offset 0.05 s; group 1000. Row 620 lane 0 blocker, row 680 lane 0 overhead sign.
- run_msec before: 58618 (session 1, HEAD tree), 56105 (session 4, movement layer included).
