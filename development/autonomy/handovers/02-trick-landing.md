# Handover: 02-trick-landing (end of session 1; returned `partial`)

## Goal
One marked launch (ramp of the ground profile) + eligible landing surface on the greybox course; trick (10, 0.30 s
window, offset after take-off as data), perfect landing (15, last seconds_to_ticks(0.15) ticks before contact),
LAUNCH group cap 25 / group cap 40; landing penalty (TD plan value); JUMP_CONTEXT airborne priority
(landing > trick; one action per press; ground = Phase 01 jump; JUMP never tricks); camera V2/V3 at apex; docs.

## State on disk (all uncommitted)
- `tests/flow/launch_place_tool.gd` (new evidence tool, not a suite). Hygiene + architecture suites pass with it.
- `development/autonomy/evidence/02-trick-landing/COMMANDS.md` sections 1 (import exit 0; baseline run_tests exit
  0, 98 suites, 781 tests, failed=0, **run_msec BEFORE = 58618**) and 2 (tool runs, placement).
- No game code changed yet. The tree passes (baseline full run; after the tool: filtered hygiene, architecture and
  project suites exit 0; full default run NOT repeated after the tool). Session 1 ended on the supervisor's
  wrap-up at 75 % context; returned status partial.

## Key facts (verified by reading code)
- KI-066: default run 58.6 s; this task MUST save time first (keep every proof; method of 02-test-time-budget,
  SUITE_TIMES.md style). Slowest: recorded_scripts 6707, no_tunnelling 5726, recovery 4360, race_determinism 3505,
  race_simulation 2610, hazard_run 2364, hygiene 2333, race_progress 2295, hazard_field 1939, safe_options 1678.
- Recorded scripts never press JUMP_CONTEXT (bit 8). Free-run/hazard-run pins press JUMP_CONTEXT at integrator
  level -> keep MovementIntegrator press handling unchanged; do the priority by masking JUMP_CONTEXT out of the
  movement input in RaceSimulation.step (before `step_on_course`) when an airborne window takes the press.
- MotionState layout (163 bytes) must NOT change. Race pins hash snapshot() incl. SNAPSHOT_VERSION (4): a new
  per-racer field -> version 5 -> re-pin 28 PINNED of tests/race/test_recorded_scripts.gd + PINNED of
  test_race_determinism.gd (+ check tests/app/test_scripted_race_runs.gd, tests/capture/*) with old/new values in
  COMMANDS.md; FINISHES (3794 0.537312303970785 etc.) must stay.
- FlowEconomy already supports RewardGroup.Kind.LAUNCH + launch_group_base_cap_flow 25 (sum capped) + group cap 40.
- tests/architecture/test_interface_document.gd: every new public declaration needs its ARCH section 4 block.
- tests/hygiene: lines <= 100 columns (tab = 4), tabs.
- Movement: gravity g = 33.333 m/s2, jump_speed 10 m/s (apex 1.5, air 0.6 s = 36/72 ticks); L=10/19, W(0.15)=9/18,
  trick 0.30 = 18/36 ticks; jump buffer B = 6/12 ticks (< W, so a JUMP_CONTEXT in the last B ticks is a landing).

## Placement (decided, evidence COMMANDS 2.3)
Lane 0 only, between the blocker of row 620 (619.5-620.5) and the sign of row 680 (679.8-680.2); no script reaches
lane 0 from 613 to 691 m at either rate -> no re-recording. Proposed data: ramp s 642 -> lip 648, lip height 0.8 m,
launch vertical speed 10.0 m/s (same gravity): air time 0.6715 s (~40 / ~81 ticks), apex 2.3 m at 0.3 s, lands at
~656 m (12 m/s) / ~660 m (18 m/s). Landing surface: lanes 0-4, s 648-672 (no proxy there). Trick window offset
0.05 s -> [T+3, T+20] at 60; landing window [C-8, C]; disjoint. Priority test on a fixture launch with overlap.
Racers reach lane 0 after row 620 by two lane changes from lane 2.

## Design (decided)
- Ramp = height field: GroundProfile gains surface height (default 0 -> flat code path bit-identical). Grounded
  racer height = ramp elevation (linear 0 at s_start to H at lip). Lateral entry steps up; lateral exit =
  LEFT_GROUND (ordinary drop, no penalty, no reward). Crossing the lip grounded = launch: AIRBORNE, vertical speed
  from ramp data, coyote 0, sub-tick take-off (tau = dt*(s1-s_lip)/(s1-s0); h = H + v*tau - g*tau^2/2;
  v1 = v - g*tau). A jump started on the ramp is an ordinary jump (no launch). step_on_course needs the course
  ground (optional trailing parameter or HazardField-owned data; update ARCH 4.12 block).
- Contact tick C* predicted at press time by replicating the integrator air iteration from the current motion
  (exact; landing surface flat at 0). Per JUMP_CONTEXT press in a launch flight: in [C*-W+1, C*] and landing not
  taken -> landing (masked); elif in trick window and no trick -> trick (masked); else record `outside_window`,
  press passed to movement (Phase 01 buffer). JUMP (W) always passed to movement.
- At LANDED without harm: trick credited (10); landing: eligible surface + landing press -> 15, no penalty; else
  landing penalty forward_speed *= factor (plan value, new TD entry, e.g. 0.85) with reason. Hit/fall in flight ->
  `hit`, nothing credited. Keys: new action codes (5 trick, 6 landing) per launch id; group kind LAUNCH.
- State: per-racer flight record (launch id, take-off tick, trick press tick, landing press tick, resolved) in
  RacerState (SkillState entries or new component) -> SNAPSHOT_VERSION 5 + re-pin.

## Next actions (in order)
1. KI-066 saving (~3 s) keeping every proof; record suite times before/after.
2. Movement + course data + tests (pins must stay: run tests/movement free_run/hazard_run).
3. FLOW validator/race priority + events (RaceEvents append) + tests at 60/120, 12/18 m/s.
4. Visuals (scripts/environment course_visuals ramp; proxy-vs-mesh test), camera V2/V3 tests at the apex.
5. Re-pin, docs (FLOW_SYSTEM 16, ARCH 4/4.10/5, TD-050+ in TECHNICAL_PLAN (check last TD number), TESTING_GUIDE
   tool row, DEVELOPMENT_STATUS task-log row, KNOWN_ISSUES KI-066), final import + run_tests in COMMANDS.md.
