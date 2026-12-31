# Handover: 03-route-runs (session 1)

## STATE AT THE 65 % CHECKPOINT OF SESSION 1 (THE TRUTH)
- **No file written yet except this handover.** Session 1 was reading + design. Nothing run (not even
  `tools/dev/import`). Bash allows ONLY the tools/dev wrappers; use Read/Grep/Glob/Write/Edit for files.
- Default-run room is TINY: last whole runs (03-traversal-validation session 11) `run_msec=58435` and `58834`
  (rule 60000, `suites=145 tests=1045`). Any new default-run suite must be measured; run its races side by side
  (`Kit.run_side_by_side`, ~3 low-priority threads) and keep it to the 4 committed scripts x 2 rates.

## Goal (task text, never changed)
G1 of docs/plans/PHASE_03.md 4.1: four RaceInputScript files under resources/maps/ (safe baseline, safe cap 18 m/s,
technical, recovery), pressed by a pilot tool; tool `tests/track_generation/route_comparison.gd -- --out=<file>`
(per run+rate: route ids taken, finish tick+fraction, clean flags, hashes on a repeat, FLOW by source, technical
minus safe time; exit 0 only if 4.1 holds incl. technical strictly earlier at both rates, effective forward speed
<= 18 m/s); a default-run test replaying the committed scripts to the same finishes and hashes; a four-racer run
(scripted rivals on different routes: draft FLOW only on a shared route, no unexplained rank change at a merge;
table in evidence); docs/BALANCE_NOTES.md 06 "Are routes meaningful?" (safe, technical, risky-shortcut, recovery
times + FLOW by source beside 03's illustrative "main 30 s, technical 24 s clean, high-risk 21 s perfect but 30+
with crash"; a dominant/useless route = finding + proposal). Evidence: development/autonomy/evidence/03-route-runs/
COMMANDS.md and route_comparison.jsonl. Segment data may be tuned with evidence; 4.1 never.

## Facts gathered (do not re-read)
- Pilots (route-UNAWARE: both use `course.build_proxies()` lanes and ignore `route_id`):
  tests/flow/skill_run_pilot.gd (`Kind.SAFE/SKILLED/SAFE_E`, `decide(race_tick, racing_tick, racer)`,
  `held_bits()`; safe leads DODGE 0.67 s / SLIDE 0.40 s / JUMP 0.30 s keep actions outside perfect windows;
  `_nearest_free_lane`, `_is_free`, ramp keep-out 12 m; skilled: plan by DP over rows, presses at last_safe <=
  half window via `PerfectKit.last_safe(proxy, params, config, action, s, tick_step, racing_tick)`,
  `PerfectKit.press_of`, launch trick/landing JUMP_CONTEXT mid-window via `LaunchKit.contact_tick`, E holds,
  BOOST margin ticks after legal). tests/race/recording_pilot.gd (`ignored` proxy ids -> runs into them).
- tests/flow/skill_comparison_kit.gd: `record()` (closed loop at RECORD_RATE 120, presses+holds into
  RaceInputScript with seconds = (tick - start_tick)/120), `play()` (facts: FLOW granted/spent, boosts, perfect
  by kind from PERFECT_ACTION context_tags[0], window_starts via `_note_start`, effective speed = max(forward
  speed, (to.s - from.s) * rate) -> BREAKS at a merge (route 1 s 261.69 -> main 454): use way = (connector.from_s
  - from.s) + (to.s - connector.to_s) on a route-change tick), `judge()`, `line_of()`.
  tests/flow/record_skill_runs.gd / skill_comparison.gd = templates for the recorder and the tool.
- tests/race/race_kit.gd: RATES [60,120]; `make_setup(rate, slots, base_speed)` uses the GREYBOX course ->
  set `race_setup.course = Segments.course().course` (tests/track_generation/segment_kit.gd `course()` is a
  CourseAssembly, `.course` the RaceCourse; `setup_on(course, rate)` = 4 slots); `load_recording` reads only
  `SCRIPT_FOLDER` greybox_scripts -> write an own loader for res://resources/maps/phase03_scripts/;
  `run_side_by_side(job, count)`; `expected_ranking` is route-0 only (gate_s, motion.s); `snapshot_of`.
- CleanFinishChecker(race_setup, slot): observe(simulation, events) every step from countdown; problems();
  summary() finish_tick/fraction/hits/falls/recoveries/final_hash; get_hashes(); overlap check is route-aware;
  `misplaced_recoveries` compares with route-0 gate only.
- InputScriptPlayer: entry tick = start_tick + roundi(t * rate); holds down [from, until).
- RaceSimulation: snapshot version 8 with rivals, 7 solo; JUMP_CONTEXT in the air after a launch goes to the launch
  windows first; on a rail JUMP_CONTEXT = grind hop; drafts judged after all racers moved
  (`SlipstreamJudge`, gap 2..8 m, lateral <= 0.8 m, 3 FLOW/s after 0.5 s, 12 per encounter, 2 s renewal).
  Events: FLOW_GRANTED (magnitude amount, tags [reason, detail "draft" for draft points]), PERFECT_ACTION
  (tags[0] perfect_dodge/perfect_slide/trick/perfect_landing/rail_grind/route_transition, magnitude = id),
  GRIND_STARTED/ENDED (tags jump/route/transfer; completed/hop/transfer/minor/major), TRANSFER_STARTED,
  DRAFT_STARTED/ENDED, POWERSTEP_QUALIFIED, HIT, FELL, RECOVERED, CHECKPOINT_PASSED, FINISHED.
  Skill log entries (`simulation.get_skill_log()`, `get_skill_log_dropped()`): outcome granted, key ->
  `SkillActionId.from_key(key)` gives opportunity_id + action code, flow_change. FLOW by source = sum of granted
  records by action code (check the action codes in scripts/flow/skill_action_validator.gd / flow_economy.gd and
  FlowConfig.skill_log_capacity; require dropped == 0) plus draft points (FLOW_GRANTED with detail "draft").
- Integrator: connector crossed by `lane_to` at `from_s` (`RouteNetwork.crossed`); lane changes stop at route
  edges; rail snap after the move if inside the entry volume, not rising, fast enough; on a rail lane presses only
  start a transfer inside its window (else TRANSFER_MISSED); rail end -> ground or air (coyote).
- Course (docs/TRACK_SEGMENT_GUIDE.md sections 4 and 8): main 700 m, finish 680, checkpoints 138/365/580; U06
  technical fork at 190 m: main lanes [2,3,4] -> route 1 lanes [0,1,2], transition id 3871, window 0.3 s (take-off
  from window-1 ticks before the crossing tick up to the crossing tick pays 20, land unharmed; see
  tests/track_generation/test_traversal_windows.gd); route 1 = 261.69 m, merge at its end -> main 454 lanes
  [2,3,4]; route 1 rows (course s): R02 76.85 `L.O`, 98.85 `O.L`; R03 152.85 `..L`, 190.85 `L.O`; rail 4801
  58.85..108.85 above lane 1 (entry ~60.85, jump in lane 1); rails 5801 140.85..180.85 lane 0 (entry ~142.85),
  5802 158.85..208.85 lane 1 (entry ~160.85); transfer 5851 at 164.85 (window 0.3 s x 18 = 5.4 m); gate of route 1
  at 173.85; main "M" major blocker 469.5..470.5 lane 2; drop deck (launch ramp lanes 1..3) 478..494, landing to
  508 (trick 6901, landing 6902, group 6900; lanes 0 and 4 follow the slope = baseline); F01 plain fork at 544
  main lanes [0,1] -> route 2 (2 lanes, 64 m), rows (route 2 s) 20 `B.`, 31 `.B`, 42 `G.`, gate at 24, merge at
  its end -> main 620; anchors 13/5/2; 33 opportunities, all on route 0. Main rows: S01 28 `..L..`, 46 `.O.O.`;
  U05 (60+) 24 `B.B..`, 42 `.B.B.`, 60 `B.B..`; U06 (150+) 24 `.O.O.`, 68 `B...B`; R02 (230+) 20 `.B.B.`, 42
  `O.L.O`, 64 `B...B`; R03 (320+) 22 `O.B.O`, 66 `..G..`; R04 (410+) 60 `..M..`; F01 (510+) 16 `..L..`, 50
  `.B.B.`, 80 `O.L.O`, 96 `B...B`; F02 (630+) 14 `.O.O.`, 32 `B.B.B`. Start lanes slots 0..3: 2, 1, 3, 0.
  Lengths: route 1 is 2.31 m shorter than 264 m of main; shortcut 64 m vs 76 m (1 s at 12 m/s).

## Design decided (session 1)
1. `tests/track_generation/route_run_pilot.gd`: route-aware pilot on the rules of skill_run_pilot.gd (same
   leads/lane choice; hazards filtered by `motion.route_id`; lane counts per route `course.lane_count_on(r)`;
   per-route "wanted lane range" waypoints from course data: SAFE keeps lanes 0..1 at the U06 fork (main), lanes
   2..4 at the F01 fork, lanes 0/4 at the drop deck, never E/Shift/rail; TECHNICAL: lanes 2..4 + jump timed into
   the transition window at the U06 fork, lane 1 + jump for rail 4801, lane 0 + jump for 5801, lane press
   inside the 5851 window, merge, dodge M, deck lanes 1..3 with trick + perfect landing, lanes 0..1 at the F01
   fork, shortcut rows (gap jumped), perfect actions + E on main opportunities, BOOST when legal (no cards);
   RECOVERY: technical + one `ignored` route-1 proxy (a hit on the elevated branch), then it recovers and
   finishes). Closed loop, no random draws.
2. `tests/track_generation/route_run_kit.gd`: Phase 03 setup per script/rate, own script loader
   (res://resources/maps/phase03_scripts/), `record()`, `play()` (route ids taken, finish, clean, hashes,
   FLOW by source, route-aware effective speed, rails/transfer/transition ids), `judge()` of 4.1.
3. `tests/track_generation/record_route_runs.gd` (SceneTree) writes route_safe / route_safe_cap (recorded
   18 m/s) / route_technical / route_recovery .tres; plays each at 60/120 twice; exit 0 only if all hold.
4. `tests/track_generation/route_comparison.gd -- --out=<file>`: JSONL run lines, a verdict line (4.1), a
   risky-shortcut pilot run (not committed: safe + shortcut) for 06, the four-racer run (e.g. safe, technical,
   shortcut, a second safe racer drafting the first) with per-tick draft/route/rank table, summary; exit 0/1/2.
5. `tests/track_generation/test_route_runs.gd`: replays the 4 scripts x 2 rates side by side, pinned finish
   ticks/fractions/final hashes; measure run_msec (room ~1.2 s).
6. Docs: BALANCE_NOTES new section; TRACK_SEGMENT_GUIDE section 13 bullet "No recorded script runs the course"
   update; TECHNICAL_PLAN TD entry (grep next free TD / KI first); KNOWN_ISSUES; DEVELOPMENT_STATUS row.

## MORE FACTS (gathered after the 65 % checkpoint; session 1 ended at the 79 % wrap-up, still no code)
- FLOW by source = skill-log records with outcome granted, summed by `SkillActionId.from_key(key).action`:
  1/2 = `SkillOpportunity.ACTION_CODES[Action.DODGE / SLIDE]` (use the constants, order unverified), 3
  POWERSTEP_ACTION_CODE, 4 CASHOUT_ACTION_CODE, 5 LaunchOpportunity.TRICK_ACTION_CODE, 6 LANDING_ACTION_CODE, 7
  GrindRail.ACTION_CODE (rail grind), 8 RailTransfer.ACTION_CODE = BOTH the transfer (id 5851) and the route
  transition (id 3871; split by id via course.rail_transfers / connector.transition_id), 9
  SlipstreamJudge.ACTION_CODE (draft). `FlowConfig.skill_log_capacity` = 512: read
  `simulation.get_skill_log()` after the race and require `get_skill_log_dropped() == 0` (else read it every
  few hundred ticks).
- Rail entry (`RailField.entry`): vertical_speed <= 0 after the move, start_height >= 0, |s - entry_s| <=
  `entry_s_tolerance_m` (2.0), lane_to == rail.lane, |lateral - rail line| <= 0.55, start_height >= h - 0.3 and
  height <= h + 0.3 with h = `rail.height_at(s)` (0.8 m). Jump: h(t) = jump_speed t - gravity t^2 / 2
  (`MovementParams.jump_speed`, `.gravity`; samples are exact parabola points). Snap time t* = (jump_speed +
  sqrt(jump_speed^2 - 2 gravity (h + 0.3))) / gravity ~ 0.455 s -> press JUMP (GROUNDED, in the rail lane, not
  changing lane) in the first tick with s + v * ceil(t* / dt) * dt >= entry_s - 0.5 (tolerance +-2 m covers the
  half-tick shift of a 120 Hz recording replayed at 60 Hz).
- Transfer: `RailTransfer` at_s, window_seconds 0.3, `window_length(cap)` = 5.4 m; press LANE toward the
  to-rail lane when s >= at_s + 0.5 * window_length(rail.speed_cap_mps). Never press JUMP_CONTEXT on a rail (hop).
- Technical fork transition: window w = seconds_to_ticks(0.3); a take-off in tick k pays if the crossing tick c
  has 0 <= c - k <= w - 1; press JUMP when n = ceil((from_s - s) / (v dt)) - 1 == floor(w / 2).
- Ranking (`RaceProgressTracker.is_ahead`): finished first (finish tick, fraction, slot); else stage desc,
  `stage_progress` desc (progress = `mapped_progress` clamped into the stage), stage_entry_tick asc, slot asc.
  Route 1 mapped progress: 0 <-> 190, gate 173.85 <-> 365, end 261.69 <-> 454 (slopes ~1.0066 / 1.0132); route 2:
  0 <-> 544, gate 24 <-> 580 (slope 1.5), end 64 <-> 620 (slope 1.0).

## PILOT PLAN (refined; implement exactly this first)
- Lane zones from course data: FORK taken -> lanes = from_lanes in [from_s - LOOK, from_s] (LOOK ~ 3 s x speed),
  preferred lane = the from-lane that maps to the lane of the first rail of the to-route (U06: main lane 3 ->
  route-1 lane 1 = rail 4801) or to the lane free at the to-route's first row (F01: main lane 1 -> route-2 lane
  1, row 20 `B.`); FORK not taken -> lanes outside from_lanes; launch: TECHNICAL wants ramp lanes 1..3 before
  478, SAFE/SHORTCUT/PLAIN keep out of them from 478 - 12 to 508; TECHNICAL rail zones {rail lane} before the
  entry (skip rails reached by a transfer: 5802). Dodge target: nearest free adjacent lane, ties toward the
  next zone, then the lower lane. Hazards filtered by route; lane of a proxy by the route's lane count
  (`RouteNetwork.lane_center(lane, lanes, width)` inverse), not `params.nearest_lane`.
- SAFE: Phase 02 safe leads (dodge 0.67 s, slide 0.40 s, jump 0.30 s), no E, no BOOST, no rails/forks/ramp.
  Expected route of TECHNICAL: lane 2 start, U05 perfect dodges 84/102/120 (E, SINGLE release), lane 3 at 174
  (perfect slide) and 190 (transition jump) -> route-1 lane 1, rail 4801 jump, land lane 1, move to lane 0, rail
  5801 jump, transfer at ~167.55 -> 5802, exit lane 1, merge -> main lane 3, M (lane 2) not met, deck lane 3 with
  trick + perfect landing (copy `_launch_presses` of skill_run_pilot), move to lane 1 before 526 `..L..`,
  shortcut lane 1, dodge to 0 at 31, jump the gap at 42, merge -> main lane 1, F02 slide 644; BOOST when legal.
- RECOVERY = TECHNICAL without the 5851 transfer press and with route-1 proxy L at 190.85 lane 0 ignored ->
  minor hit (stumble) on the elevated branch after rail 5801; then continues (merge -> main lane 2, perfect dodge
  of M, deck, shortcut, finish).
- Tool-only runs (not committed): SHORTCUT = SAFE + takes the F01 fork (06 risky-shortcut time) and
  SHORTCUT with its first route-2 proxy in its lane ignored (crash time); section split times from
  `mapped_progress` crossing 190 / 454 / 544 / 620 / finish.
- Four-racer race (closed loop, all pilots in one race): slot 0 TECHNICAL, 1 SAFE (zone: main lane 3 at
  440..460), 2 SHORTCUT, 3 PLAIN (takes U06 in lane 3 without the jump, no rails, safe rules) -> PLAIN merges
  2.31 m ahead of SAFE in lane 3: the only draft, on route 0. Table: every draft grant tick with both routes,
  draft refusals by reason, every rank change with the `is_ahead` explanation, every merge tick.

## EXACT NEXT ACTION (session 2 starts here)
1. `tools/dev/import` (baseline), then `tools/dev/run_tests` once for the run_msec before this task (record in
   development/autonomy/evidence/03-route-runs/COMMANDS.md section 1; the evidence folder does not exist yet).
2. Write route_run_pilot.gd + route_run_kit.gd + record_route_runs.gd; run the recorder
   (`tools/dev/godot --headless -s res://tests/track_generation/record_route_runs.gd`), iterate until all four
   scripts are clean (recovery: validated finish) at both rates; record output in COMMANDS.md.
3. Then route_comparison.gd, test_route_runs.gd, docs, `tools/dev/import`, whole `tools/dev/run_tests`.
