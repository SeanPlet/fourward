# Handover: 03-phase03-performance

## Goal
Phase 03 G6: new preset `stress_traversal` on top of `stress_flow` (elevated branch with supports and a curve,
two rails with a transfer, fork and merge with dividers and preview arrows, four racers at 18 m/s on recorded
scripts that split across routes with grinds, transfers, drafting; Phase 03 feedback/effects/cues at caps).
Rules (model R16-R22) in evidence COMMANDS.md BEFORE the first export/measured run. Export release+debug with
tools/dev/export; run with tools/dev/run_build. Entry 4 of PERFORMANCE_REPORT vs entry 3; new dated section 10 of
PERFORMANCE_BUDGETS + `resources/benchmark/budget_phase03_traversal_additions.json` + test. Re-judge R19 item 3
(deferred 02-phase02-performance-fix1-2: 311 draw calls, -24 additions = 287 > 285). KI-064 (Phase 01 corridor
race `resources/benchmark/stress_race.tres` + `scripts/benchmark/latency_cost.gd` line ~48 take
`resources/flow/flow_config.tres`), KI-069 (Phase 01 file has no room for later items).

## State (session 1, 2027-01-01): reading done; KI-064 code done; no export, no measured run
- git commands are DENIED (do not use git).
- DONE (evidence COMMANDS.md section 1.1): `resources/benchmark/stress_race.tres` flow = flow_config.tres;
  `scripts/benchmark/latency_cost.gd` FLOW_CONFIG_PATH + `_setup.flow`; `tests/benchmark/test_bench_flow_corridor.gd`
  check updated. `tools/dev/import` exit 0; `tools/dev/run_tests -- --filter=tests/benchmark` exit 0, 14 suites,
  115 tests, failed 0, run_msec 12410.
- KI-064 probe DONE: `probe_ki064.gd` (evidence folder) ticks=6600 first_difference_tick=-1, hash 76367dbc078f26ac
  both (COMMANDS 1.1). Still to do for KI-064: update its row in docs/KNOWN_ISSUES.md (resolved -> section E) at
  the documents stage; BENCHMARKING 16.x note that the Phase 01 race now names the data file.
- The full default run (`tools/dev/run_tests`) was NOT run yet in this task (run_msec before = unknown; KI-066
  says 59250/59753 after 03-traversal-audio-cues).

## Facts gathered (do not re-read)
- Phase 02 rules: R1-R14 = `development/autonomy/evidence/02-phase02-performance/COMMANDS.md` sec 7 (lines
  225-393: R1 build/conditions, R2 runs cold1+warm1-3, R3 limit 4.165, R4 config table (baseline, p01_composition,
  layers_1_track..layers_10_flow_fx, quality_medium/low, res_720p, density_1_scale2, sweeps, races, races_debug),
  R5 profile, R6 reserved items, R7 sweep, R8 additions budget, R9 breach items 1-5, R10 races (330 s, growth 10
  nodes / 4 MiB), R11 step cost `tests/race/step_cost.gd`, R12 comparisons, R13 hardware, R14 hazard check).
  R16-R20 = `.../02-phase02-performance-fix1-1/COMMANDS.md` sec 3 (lines 192-270: R17 effects at cap per run,
  R18 budget from 9 warm runs d<bd>_scale1, d<bd>_scale2, races_d<bd>; R19 accounting with d4_p01_composition,
  d4_layers_9_fx, d4_layers_10_flow_fx; R20 gate). R21 = same file sec 12 (1973-2014). R22 =
  `.../02-phase02-performance-fix1-2/COMMANDS.md` sec 6.2 (668-715; close point = block-1 median within
  S=0.496 ms of 4.165 ms, i.e. 3.669..4.661 -> 6 more warm runs in blocks 2 and 3 (block 3 in a later session),
  judged by median of 9). Command forms: that file sec 7 (preflight 3 s, `--out=results/<label>.json`,
  copy script `copy_results.gd`, check_runs.gd, compose_docs.gd, compare_batch.gd in the same folder: reuse).
- Run command: `tools/dev/run_build builds/<n>/<n>.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache]
  -- --run=benchmark --preset=... --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=... --label=...
  --out=results/<label>.json`. Export fallback if tools/dev/export denied (KI-030, always denied before):
  `tools/dev/godot --headless --export-release "Windows Desktop" builds/<n>/<n>.exe` (and --export-debug).
- Measured interval = scenario 5..25 s, countdown 3 s -> racers at ~36..396 m at 18 m/s: every Phase 03 item and
  FLOW effect must reach its cap inside the first ~400 m (race runs of 330 s cover whole races).
- KI-066: default run 59.25-59.75 s (154 suites, 1077 tests): new tests must be paid for inside scope.
- KI-071 next step: harness -> `RacerEffects.layout = RacerEffects.Layout.MERGED` (set before first configure;
  3 multimeshes "Sparks","Pips","Streaks" + grind sparks part "GrindSparks"); use `get_drawn_count(part)` (works
  for the nine PART_NAMES and GRIND_PART in MERGED) and `get_multimesh_nodes()`; `get_instance_cap(part)` returns
  -1 in MERGED (caps from config: spark pool `spark_cap` shared by the tiers, PIP_COUNT 3, trail_cap, accent_cap,
  grind_spark_cap). Harness code to change: `scripts/benchmark/bench_stress_actors.gd` FLOW_EFFECT_NODES (l.18),
  PHASE02_EFFECT_PARTS (l.38, --phase02-off hides nodes by name), `_build_flow_effects` (l.1189),
  `drawable_per_racer` (l.1217), `_effect_totals` (l.1223), `_show_flow_effects` (l.1234),
  `flow_effects_record` (l.806), `phase02_additions_record` (l.848). Keep the nine part keys in the record so
  `budget_phase02_flow_additions.json` still applies; record `flow_effects.layout`.
- Harness files: bench_stress_race.gd (BenchStressRace: course, movement, simulation, scripts, local_slot 3,
  match/race ids, race_seed 20261225, flow, effects), bench_preset.gd (race_path, flow_effects, audio_cues;
  describe()), preset_stress_flow.tres (loop_blocks 7, counts 8/2/6/10/25/12), stress_flow_race.tres (course
  stress_corridor_course.tres, stress_movement_config.tres, simulation_config.tres, stress_flow_0..3,
  stress_flow_config.tres, stress_racer_effects.tres).
- Course data model: RaceCourse.routes[CourseRoute(length_m, lane_count, gate_stages, gate_s, elevation_s/m,
  row_s/row_cells, centerline_s/centerline_heading_deg (presentation only))], connectors[RouteConnector(kind
  FORK/MERGE/DROP, from_route, from_s, to_route, to_s, from_lanes, to_lanes consecutive, technical,
  transition_id, transition_group_id, transition_window_seconds 0.3)], rails[GrindRail(id, group_id, route_id,
  start_s, end_s, lane, height_s/height_m, entry_s, tolerances, min_entry_speed 9, speed_cap 18, clearance 1.8)],
  rail_transfers[RailTransfer(id, group_id, from_rail_id, to_rail_id, at_s, window_seconds 0.3; adjacent lanes,
  same route, window on both rails)]. CourseVisuals.build(course, simulation, previews: Array[BranchPreview])
  draws RoutePieces (supports under surface >= 1 m, dividers 15 m, rail bars/posts, transfer cues, preview arrows
  from BranchPreview of CourseAssembly.previews) when the course has routes/centerline/elevation/rails.
- Phase 03 course: `resources/maps/phase03_course.tres` is a SegmentCourseLayout (segments S01,U05,U06,R02,R03,
  R04,F01,F02 in resources/maps/segments/); scripts resources/maps/phase03_scripts/ (route_technical etc.).
- Stress course: 1120 m, finish 1080, checkpoints 360/720, 5 lanes 2.2 m, start lanes 2,0,3,1, 26 rows, train
  lane 4 (100..756 m, 10 m/s), opportunity_set stress_corridor_opportunities.tres (26).

## Plan (decided)
1. Preset `resources/benchmark/preset_stress_traversal.tres` (= stress_flow counts + race_path
   `resources/benchmark/stress_traversal_race.tres`), course `resources/maps/stress_traversal/` (stress course +
   a fork into an elevated curved branch with two rails + transfer, a merge, previews), 4 scripts there,
   recorded by a tool in tests/benchmark/ (pilot from tests/, read-only). Harness -> MERGED for all FLOW presets.
2. Record keys `phase03_additions` and traversal caps check (grind sparks, callouts, rail lean, draft
   indicator, route display, cues) per run; `--phase03`-style layer for the layer difference.
3. Tests (cheap). KI-064. Rules R23+ in COMMANDS.md. Export, preflight, campaign, tables, docs.

## Design notes for session 2 (not decided yet; decide with data, write into COMMANDS before any export)
- `bench_stress_corridor.gd` l.74-113: race = BenchStressRace.load_from(preset.race_path); scenery =
  SceneryKit.new(race.course) along route 0; track layer `track_visuals.build(course, race.simulation)` WITHOUT
  previews -> add a `previews: Array[BranchPreview]` field to BenchStressRace (BranchPreview: connector index,
  marker_s, min_reaction_seconds 1.0; `problems(fork, lane_count, speed, lane_change_s)`) and pass it to
  `track_visuals.build(course, race.simulation, race.previews)`. Train layer builds a 2nd CourseVisuals
  (build_static=false).
- Course: copy route 0 of stress_corridor_course.tres (rows, train, checkpoints, 26 opportunities) + route 1 (an
  elevated curved branch beside the track: check CorridorScenery facade/sidewalk lateral offsets first so the
  deck does not cut facades; left side, lanes 0-1, train is on lane 4) with two rails + one transfer, FORK and
  MERGE (or DROP) connectors, one BranchPreview. `course.problems()` must be empty.
- Caps: define per Phase 03 item "what the race can show at once" BEFORE runs (R17 style): grind sparks =
  grind_spark_cap per grinding racer; strongest reading = all four racers grind at once (pool full) -> either all
  four on the branch rails at one moment, or rails on route 0 too (2 racers on each route grinding at once, each
  pair with a transfer). Drafting (SlipstreamJudge: gap 2-8 m, lateral <= 0.8 m, same route, 0.5 s, 12 per
  encounter) for the local racer (slot 3) for the draft indicator/cue; local racer must grind + transfer + route
  transition for the callouts/cues (check whether HUD callouts/cues follow the local slot only).
- Scenery bands (scripts/environment/corridor_scenery.gd): sidewalk 5.8..27 m lateral, stands 8..11 m (3 rows,
  rise 0.5 m), trees 13.6..15.4 m, facade fronts 18 m (depth 5 m); railing at track edge +0.3 m (edge 5.5 m).
  Right side lane 4 = train 100..756 m, so the branch goes LEFT from lanes 0-1: a 2-3 lane deck at ~5 m height
  at lateral ~-6..-11 m passes over the stands (crowd top ~3.3 m); its supports will stand in the stands (visual
  overlap only; record as a limit in KNOWN_ISSUES if kept). Do not change stress_flow scenery counts.
- Measured interval 36..396 m: find when stress_flow effects reach caps (run
  `tools/dev/godot --headless -s res://tests/benchmark/record_stress_flow_scripts.gd` only if it just checks; it
  prints EFFECTS_CHECK) and place the branch where FLOW caps are still reached by all four.
- Scripts: recorder tool in tests/benchmark/ (model: tests/benchmark/record_stress_flow_scripts.gd with
  tests/flow/skill_run_pilot.gd; Phase 03 route pilot of 03-route-runs in tests/track_generation/, read-only).

## Next action (session 2)
1. Run the full default `tools/dev/run_tests` once at the start (run_msec "before" of this task; write the
   summary lines only into COMMANDS section 1.2).
2. Read only: traversal HUD/draft indicator/lean APIs (TD-064 in docs/TECHNICAL_PLAN.md; scripts/ui
   traversal files), traversal cues (TD-065; do cues/callouts follow the local slot only?), SlipstreamJudge
   numbers, RacerEffectsConfig grind_spark_cap, and the recording pilot of 03-route-runs (tests/track_generation).
3. Build: BenchStressRace.previews; MERGED layout in bench_stress_actors.gd (keep nine part keys + GrindSparks,
   record `flow_effects.layout`); traversal course + preset + race + 4 scripts; record `phase03_additions` and
   per-run cap checks of every Phase 03 item; cheap tests (pay for their time inside tests/benchmark,
   tests/environment, tests/racers).
4. Then write the rules (R23+) into COMMANDS section 2 BEFORE `tools/dev/export release "Windows Desktop" <n>`
   (try the wrapper first; record a denial exactly) and before the first measured run.
