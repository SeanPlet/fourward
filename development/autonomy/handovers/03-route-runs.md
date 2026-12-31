# Handover: 03-route-runs (session 2 ended at the 80 % wrap-up)

## SESSION 2 END STATE (supersedes the checkpoint notes below where they differ)
- Files written: `tests/track_generation/route_run_pilot.gd` and `tests/track_generation/route_run_kit.gd`.
  `tools/dev/godot --headless --check-only -s res://tests/track_generation/route_run_kit.gd` printed only
  the engine banner (no SCRIPT ERROR): both parse (the kit preloads the pilot). NEITHER HAS BEEN RUN.
  Lines were wrapped for the 100-column rule by eye; the hygiene suite has not checked them yet.
- Evidence: `development/autonomy/evidence/03-route-runs/COMMANDS.md` section 1 (baseline) written.
- Kit API: `course()`, `make_setup(rate, slots, speed)`, `load_recording(name)` (folder
  res://resources/maps/phase03_scripts/), `setup_for`, `record(script_name)` -> {recording, pilot},
  `record_race(slots, kinds, speed, zones_per_slot)` -> {recordings, pilots}, `prepare`/`run_prepared`/
  `play`/`play_all(recordings, rates)` (side by side), facts incl. routes, route_changes, splits_seconds,
  flow_by_source, credited ("rail 4801": n ...), hits/recoveries with route/stage, route-aware clean
  (`problems`, `clean`, checker stall ticks explained only if all are fork ticks with way > 0),
  `effective_speed_mps` (route-aware way), `window_starts` via `Compare._note_start` (route 0 only),
  `way_of`, `progress_marks`, `line_of`, `run_problems`, `technical_problems`, `recovery_problems`,
  `judge(runs[script][rate] = [first, second])`. Scripts: route_safe, route_safe_cap (18 m/s),
  route_technical, route_recovery; RACE_SEED 20270101; RECORD_RATE 120.
- NOT WRITTEN: record_route_runs.gd, route_comparison.gd (incl. four-racer `play_race` analysis: not in
  the kit yet), test_route_runs.gd, the 4 .tres scripts, docs, KI for the checker stall issue.

## NEXT ACTION (session 3)
1. Write tests/track_generation/record_route_runs.gd (SceneTree; template tests/flow/record_skill_runs.gd):
   for each of `Kit.SCRIPTS` call `RouteKit.record(name)`, print the pilot `plans()`, ResourceSaver.save to
   SCRIPT_FOLDER + name + ".tres", reload with `load_recording`, play at 60 and 120 twice, print
   `ROUTE_RUN <json of line_of + run_problems>` and the `judge` verdict; exit 0/1.
2. Run `tools/dev/godot --headless -s res://tests/track_generation/record_route_runs.gd`; debug the pilot
   (expected trouble spots: rail jump timing `_snap_ticks`, transition jump, DP piece plans, safe zones at
   18 m/s, recovery crash proxy). Record outputs in COMMANDS.md.
3. Then route_comparison.gd (+ four-racer play_race), test_route_runs.gd (side by side, pins), docs,
   `tools/dev/import`, whole `tools/dev/run_tests` (run_msec must stay < 60000; baseline 57830).

## STATE (session 2, at the 66 % checkpoint)
- Baseline measured this session: `tools/dev/import` exit 0 (clean); `tools/dev/run_tests` exit 0:
  `TESTS_DURATION run_msec=57830`, `TESTS_SUMMARY suites=145 tests=1045 failed=0`. Room ~2.1 s only.
  (Not yet written to COMMANDS.md: evidence folder still does not exist. Write it first next session.)
- WRITTEN: `tests/track_generation/route_run_pilot.gd` (~760 lines, NOT yet loaded/run: may have parse
  errors). Kinds SAFE, TECHNICAL, RECOVERY, SHORTCUT, SHORTCUT_CRASH, PLAIN; `decide(race_tick,
  racing_tick, racer)`, `held_bits()`, `plans()`, `ignored_ids()`, `add_zone(route, from, to, lanes)`,
  `is_technical()`. Route-aware hazards per route (lane = round(centre/width + (lanes-1)/2)); safe zones
  (forks: lanes that stay on main / the taken lane; drop: lanes beside ramp from start-12 to landing end);
  technical = per-stretch DP (`_route_piece(entry_s, lane)`, stretch from start/merge to next taken fork,
  LANE waypoint at the fork, LAUNCH per ramp lane), transition jump `ahead == floor(window/2)`, rail jump
  by sampled parabola (`_snap_ticks`), transfer press at window middle, BOOST quiet spans (3 s x cap
  before the technical fork; route 1 from 0 to last rail end). RECOVERY: no transfer, ignores first
  route-1 proxy in lane of last jump rail beyond its end (L at 190.85 lane 0). SHORTCUT_CRASH ignores
  first route-2 proxy in its lane.
- NOT WRITTEN YET: route_run_kit.gd, record_route_runs.gd, route_comparison.gd, test_route_runs.gd,
  the 4 scripts, docs, evidence.

## KEY FINDINGS THIS SESSION (do not re-read)
- `CleanFinishChecker` (scripts/race, OUT OF SCOPE) counts a stalled tick when `motion.s <= previous s`
  -> every FORK tick (s resets to ~0 on the branch) counts as "racing ticks without progress" for the
  technical run (2 forks). The kit must judge forward progress route-aware: per racing tick way =
  to.s-from.s on one route, at a route change (connector.from_s-from.s)+(to.s-connector.to_s) > 0, and
  accept the checker's stall count only if every counted tick is such a fork tick with way > 0. Record
  this as a KI in docs/KNOWN_ISSUES.md (next free KI: grep) + say it in evidence. Same way formula for
  the effective speed. `misplaced_recoveries` uses route-0 gates (only for falls; recovery uses a hit).
- Grind judge: transition paid if `tick - jump_tick < window` (window = seconds_to_ticks(0.3)) and the
  crossing is airborne and it lands unharmed. Rail entry `RailField.entry` (s tol 2 m, lane_to == rail
  lane, lateral 0.55, descending, start_h >= h-0.3, h_end <= h+0.3, speed >= 9). Transfer window: s at
  tick start in [at_s, at_s + 0.3*cap). jump_speed 10, gravity 33.3 (apex 1.5, air 0.6 s).
- FLOW: boost 40 -> 1.2x 1.5 s, cooldown 0.5; perfect dodge/slide 15, trick 10, landing 15, rail 10,
  transition 20, powerstep 10; draft 3/s after 0.5 s, cap 12/encounter. Skill log capacity 512.
  FLOW by source = skill-log entries outcome `granted` summed by `SkillActionId.from_key(key).action`:
  1 dodge, 2 slide, 3 powerstep, 4 cashout, 5 trick, 6 landing, 7 rail, 8 transfer AND transition
  (split by opportunity id: transfer 5851 vs transition 3871), 9 draft. Require dropped == 0.
- Draft judge compares raw track-local s (gap = rival.s - s); other route -> verdict other_route record.
  Cross-route pairs on this course never have track-local gaps in 2..8 m, so the four-racer table must
  show (a) every draft grant has a same-route leader at gap 2..8, lateral <= 0.8 (tool recomputes) and
  (b) ticks where a racer on another route is 2..8 m ahead by MAPPED progress pay nothing.
- Four-racer plan: slot0 TECHNICAL, slot1 SAFE (+zone main lane 3 at 440..456), slot2 SHORTCUT, slot3 PLAIN
  (U06 on ground in main lane 3 -> route-1 lane 1, runs lane 1 -> merges main lane 3 2.31 m ahead of SAFE
  -> draft on route 0). Record closed loop at 120 Hz into 4 in-memory scripts, replay together at 60/120.
  Rank checks: sim ranking == tool ranking (stage desc, stage_progress desc, entry tick asc, slot) every
  tick; at every route-change tick mapped-progress gain == progress of the movement along the graph.
- Safe cap = recorded_speed_mps 18 (base speed set through tunables, like clean_18).
- Hygiene: tabs, <= 100 columns (tab = 4), typed vars/loop vars, no `pass` as a name.
- test_skilled_vs_safe.gd (4 races sequential on greybox) costs 946 ms -> the default-run replay of 8 races
  must run side by side (`Kit.run_side_by_side`) and be measured.

## EXACT NEXT ACTION
1. Write development/autonomy/evidence/03-route-runs/COMMANDS.md section 1 with the baseline above.
2. Write route_run_kit.gd (setup on `Segments.course().course` via `Kit.make_setup(rate,[0],speed)` +
   `race_setup.course = ...`; script folder res://resources/maps/phase03_scripts/; record() as
   skill_comparison_kit.record with the new pilot; play() with route-aware way/stall/effective speed,
   route ids taken, FLOW by source, rails/transfer/transition ids, split times; judge() of 4.1).
3. Write record_route_runs.gd; run `tools/dev/godot --headless -s res://tests/track_generation/
   record_route_runs.gd`; fix parse errors / pilot until all 4 scripts pass at both rates.
4. route_comparison.gd, test_route_runs.gd, docs (BALANCE_NOTES, TRACK_SEGMENT_GUIDE s13, KNOWN_ISSUES,
   TECHNICAL_PLAN, DEVELOPMENT_STATUS), import + whole run_tests (run_msec < 60000).
