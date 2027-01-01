# Handover: 03-phase03-performance

## Goal
Phase 03 G6: new preset `stress_traversal` on top of `stress_flow` (elevated branch with supports and a curve,
two rails with a transfer, fork and merge with dividers and preview arrows, four racers at 18 m/s on recorded
scripts that split across routes with grinds, transfers, drafting; Phase 03 feedback/effects/cues at caps).
Rules (model R16-R22) in evidence COMMANDS.md BEFORE the first export/measured run. Export release+debug with
tools/dev/export; run with tools/dev/run_build. Entry 4 of PERFORMANCE_REPORT vs entry 3; new dated section 10 of
PERFORMANCE_BUDGETS + `resources/benchmark/budget_phase03_traversal_additions.json` + test. Re-judge R19 item 3
(deferred 02-phase02-performance-fix1-2: 311 draw calls, -24 additions = 287 > 285) on the new builds with the
harness in MERGED. KI-064 (done in code, docs pending), KI-069 (new section derives budgets), KI-071 (harness to
MERGED), KI-066 (test time).

## SESSION 7 (2027-01-01) STATE (read first; supersedes below where they differ)
- Both exports DENIED again (COMMANDS 3.0.1). Probable cause (read-only, unverified): config.json deny list has
  `Bash(export *)` (shell builtin) which shadows allow `Bash(tools/dev/export *)`. A-042 NOT used (contract rule 2;
  acceptance names tools/dev/export). This session returns BLOCKED kind permission after export-independent work.
- Accidental call (logged in 3.0.1): probe_ki064.gd re-run, same hashes as 1.1.
- Export-independent work of this session: see "SESSION 7 WORK" below (updated as it goes).

## SESSION 7 WORK
- Test-time savings: (1) scripts/benchmark/tools/record_stress_traversal.gd loads the kit at run time
  (no preload) -> test_bench_tools 321 -> 177 ms; (2) test_bench_stress_corridor: race test split into
  `test_the_race_runs_on_the_simulation_at_the_speed_cap` (pinned RACE_HASH 03504e247c7d902b) + LONG
  `test_a_second_run_of_the_race_gives_the_same_state_hash` (long run: 14 tests failed 0).
- New suite tests/benchmark/test_bench_traversal_corridor.gd (4 tests, 204 ms): preset/race/course data,
  check applicability/judging, box_in_view, traversal corridor census. test_bench_flow_corridor: phase03
  additions checks on stress_flow. Filtered run tests/benchmark: 15 suites 119 tests, only the (then
  unpinned) hash failed; pinned; `--filter=tests/benchmark/test_bench_stress_corridor --long` 14 tests ok.
- Full default run after those (CHECKPOINT): exit 0, 155 suites, 1081 tests, failed 0, BUT run_msec=60730
  (hygiene 4957 vs 4687 in s6: noise is +-0.5 s). Then (3) tests/racers/test_racer_effects.gd: 60-s race
  test -> LONG_TESTS (comment names where the default run shows its statements) -> racers filter: 6 suites,
  30 tests, failed 0, held_back=2, test_racer_effects 358 -> 182 ms.
- DONE: COMMANDS 3.0.2 logs all of the above. Full `tools/dev/run_tests` after change (3): exit 0, 155 suites,
  1080 tests, failed 0, TESTS_LONG held_back=35, run_msec=59792 (0.21 s margin only; test_racer_effects 111 ms).
  No .gd file changed after that run.
- Further saving candidates (NOT done; each needs a pin so the second build can go long, rule 5):
  test_bench_corridor `test_the_same_seed_and_preset_give_the_same_composition` (2 greybox builds; pin the
  SHA-256 composition hash + layer hashes, move the second build to LONG), test_bench_stress_corridor
  `test_the_seed_decides_the_hash_and_not_the_counts` (same idea). ~60 ms each.
- NEXT SESSION (exact), only once the export is permitted: (1) `tools/dev/export release "Windows Desktop"
  perf_phase03` and `tools/dev/export debug "Windows Desktop" perf_phase03_debug`; (2) preflight 3 s each
  (command in the "SESSION 6" NEXT ACTION below); (3) campaign block 1 in R24 order, each run logged in
  COMMANDS 3.1+; (4) evidence tools copy_results.gd / compare_batch.gd / check_runs.gd (not written yet);
  (5) budget file + its test, PERFORMANCE_BUDGETS section 10, REPORT entry 4, KI-064/066/069/071, BENCHMARKING
  16.15; (6) import + full run_tests under 60 s. If the export is denied again: blocked (permission) again.
- SESSION 7 END (done): COMMANDS 3.0.2 has the last full run (59792); `tools/dev/import` exit 0 after all
  edits; KNOWN_ISSUES KI-030 updated (probable cause: deny `Bash(export *)` in config.json, unverified).
  Returned BLOCKED kind permission. KI-066 note (the two moved tests) still to be written into
  KNOWN_ISSUES with the final run of the task. New file tests/benchmark/test_bench_traversal_corridor.gd(.uid).

## SESSION 6 END STATE
- COMMANDS 1.8 (session 6 log) and section 2 (rules R23-R30) WRITTEN before any export/run. Section 3.0: BOTH
  `tools/dev/export release "Windows Desktop" perf_phase03` and `tools/dev/export debug "Windows Desktop"
  perf_phase03_debug` were DENIED by the session permission rules (not worked around; A-042 engine command NOT
  used: contract rule 2 + acceptance names tools/dev/export). Session 6 returned status partial (SUPERVISOR
  wrap-up at 77 % context), with the export denial reported in the blocker field.
- NEXT SESSION FIRST: the two export commands above (exactly); then preflight 3 s each with tools/dev/run_build;
  then campaign block 1 in R24 order (log each run in COMMANDS section 3.1+). Nothing of scripts/, scenes/,
  resources/, assets/ may change after the export (R23 item 2). If the export is denied again: blocked again.
- Checks at end of session 6 (COMMANDS 3.0): hygiene found 2 comment lines of 101 columns (bench_stress_actors.gd
  l.952, bench_traversal_check.gd l.4) -> rewrapped; `tools/dev/import` exit 0 earlier; full `tools/dev/run_tests`
  exit 0, 154 suites, 1077 tests, failed 0, run_msec=59993 (7 ms under 60 s: NO ROOM; save time before adding tests).
- Still to do (not export-dependent): cheap tests (traversal preset/race data; BenchTraversalCheck record
  applicability incl. preview_arrows_in_view; phase03_additions keys), test-time savings in scope (run_msec was
  60203/60496), evidence tools copy_results.gd / compare_batch.gd / check_runs.gd, docs (BENCHMARKING 16.15,
  KI-064 done-in-code note, KI-066 times, KI-069/KI-071 after the campaign).

## SESSION 6 (2027-01-01) STATE (supersedes everything below where they differ); no export, no measured run yet
- Probe s6 (editor, label probe_traversal_editor_s6): census fix of s5 confirmed (route_pieces 5 nodes, total 14).
- FINDING + FIX: traversal course colliders 37 shapes vs Phase 01 limit 12 (camera colliders of the solid pieces).
  `phase03_additions_record(root)` now: `traversal_colliders` (solid pieces of TRAVERSAL_BATCHES + every solid
  piece of routes != 0; = 25 shapes/25 nodes), `route_0_colliders` (9, beside), `scene_new` {distinct_meshes,
  distinct_materials} = census(corridor) - census(corridor skipping the addition nodes) (=7/7), `colliders_matched`
  true; total = pieces+arrows+draft+traversal colliders (nodes 39, surfaces 10, shapes 25). 37-25 = 12 OK.
  `BenchCensus.count_all(roots, skipped = [])` (new optional arg). Record `phase03_additions` now in EVERY corridor
  result (non-traversal: hud_draft_indicator + grind_spark_instances + total = indicator) so the Phase 02-file row
  hud_layer.nodes (100 > 96) can be accounted on stress_flow too (100 - 4 = 96). Probe s6b confirms.
- FINDING + FIX: layer runs without simulation never show the preview arrows (stand-ins at 36 m at tick 300;
  probe_traversal_l1_s6: arrows 0 frames). BenchTraversalCheck.record: new item `preview_arrows_in_view` (applies
  track AND simulation); `pieces_in_view` = batches only. import exit 0 after it. NEXT: re-probe layers_1
  (label probe_traversal_l1_s6b) -> holds true expected.
- DECIDED for the rules (write as COMMANDS section 2, R23-R30, BEFORE export): builds perf_phase03 /
  perf_phase03_debug; configs = R4 set on stress_traversal + p02_composition (stress_flow) + d4_p01_composition,
  d4_layers_9_fx, d4_layers_10_flow_fx, d4_p02_composition (stress_flow d4 = the re-judged deferred row) + races,
  races_debug, races_d<bd>; judged runs of the preset = all switches on (phase03_check.holds + R17 for 10 parts);
  layer steps judged per applicability; stress_flow runs: R17 for the nine Phase 02 parts (GrindSparks 0 there).
  Close points R22 (S 0.496, [3.669, 4.661]) for baseline, p01, p02, sweep points <= d4; block 2 after the d4
  configs, block 3 in a later session; races_d<bd> after block 3. Accounting (value - additions <= limit):
  census rows: p02 total + HUD growth (hud_layer-61-hud_feedback) + (p03 total - p03 draft) [distinct_materials:
  p03 scene_new]; per-frame/memory rows telescoping by medians at the same density: Phase 03 items = med(trav) -
  med(p02 comp), Phase 02 items = R19 item 3 at d4 (d4_l9-d4_p01, d4_l10-d4_l9, d4_p02-d4_l10) or med(p02)-med(p01)
  at d1, + HUD growth (layers_8-layers_7 entry 4 minus entry 2); frame_time_ms.p99 takes no addition. Phase 02
  file rows: hud_layer.nodes - p03 draft nodes; flow_effects.instances / total.multimesh_instances -
  grind_spark_instances. Phase 03 file = max of the 9 warm runs at bd (R18 form) of phase03_additions census rows.
- DONE later in session 6: re-probe layers_1 (probe_traversal_l1_s6b): phase03_check holds true (arrows item
  applies false). NEW harness record `audio.voices_max_without_phase03_cues` (BenchStressActors
  `_voices_max_without_phase03`, `_voices_without_phase03()` via AudioManager.is_voice_active/get_voice_cue and
  BenchTraversalCheck.CUES) -> accounting of the Phase 02 row audio.voices_max (limit 5): use that value.
  import exit 0; `run_tests -- --filter=tests/benchmark` 14 suites 115 tests failed 0 (run_msec 12514).
  NOT yet run: a probe showing the new voices key (check it in the first preflight/campaign result instead).
- NOT YET WRITTEN: COMMANDS 1.8 (session 6 log: probes s6, s6b, l1_s6, l1_s6b; the three fixes; import; tests)
  and section 2 (rules R23-R30 per "DECIDED" above; Phase 02-file row audio.voices_max accounted as
  voices_max_without_phase03_cues <= 5). Entry-2 layer files exist: EV2 bench/layers_7_simulation_warm1..3,
  layers_8_hud_warm1..3 (HUD growth). Entry 3 = EVF2 bench3/ (baseline_warm2 etc.).
- NEXT ACTION (exact): (1) write COMMANDS 1.8 + section 2 rules; (2) `tools/dev/export release "Windows Desktop"
  perf_phase03` and `tools/dev/export debug "Windows Desktop" perf_phase03_debug`; (3) preflight 3 s each
  (`--warmup=1 --duration=3 --label=preflight_release --out=results/preflight/preflight_release.json`); (4)
  campaign block 1 in R24 order, logging each run in COMMANDS section 3; (5) write copy_results.gd (SOURCES:
  builds/perf_phase03/results -> bench, .png -> captures, builds/perf_phase03_debug/results -> bench_debug,
  */results/preflight -> preflight), compare_batch.gd, check_runs.gd (tables.md) in the evidence folder.
  Tests/time savings after the export (tests/ are not frozen; scripts/, scenes/, resources/ except the new
  budget file, assets/ are).

## END OF SESSION 5 (exact state; supersedes the "EXACT NEXT ACTION" list below where they differ)
- DONE after the list below: (1) phase03_additions_record fixed: route_pieces = TRAVERSAL_BATCHES only; total =
  pieces + arrows + draft indicator; `route_0_pieces` and `camera_colliders` recorded beside, NOT in total.
  (2) Recorder split (mv was DENIED; do not retry): logic = kit `tests/benchmark/record_stress_traversal.gd`
  (extends RefCounted, `run() -> int`); `scripts/benchmark/tools/record_stress_traversal.gd` = 13-line entry;
  test_bench_tools.gd TOOL_SCRIPTS += "record_stress_traversal.gd". Re-run via the entry: identical output.
  (3) import exit 0; `run_tests -- --filter=tests/benchmark` 14 suites 115 tests failed 0 (run_msec 12592;
  test_bench_tools 321 ms, was 186: it compiles the kit). COMMANDS.md 1.7 written (session 5).
- NOT DONE: editor probe after the census fix (run it first next session, label probe_traversal_editor_s6, and read
  phase03_additions: route_pieces should be 5 nodes, total 14 nodes); full `tools/dev/run_tests` (time!); new tests;
  test-time savings; rules; export. Leftover files: none to delete (the stub was overwritten by the kit).
- TEST TIME RISK: kit adds compile time to the hygiene suite and test_bench_tools (+135 ms). Measure the full run
  first; then find savings in tests/benchmark (test_bench_stress_corridor 1382 ms, test_bench_corridor 757,
  test_bench_result 640, test_bench_flow_corridor 605), tests/environment, tests/racers.

## Session 5 (2027-01-01): no export, no measured run yet
- DONE: recorder layout changed: fork route 0 lanes [1,2,3] -> branch [0,1,2] (3 lanes: edges + dividers both sides),
  merge [0,1,2] -> [1,2,3], curve RIGHT (CURVE_DEG 0,25,25,-25,-25,0), RISE 3.6 m (deck bottom 3.3 > sign top 3.0),
  MARKER_S 29.5 (I4 limit 29.86); rails 911 lane 0 58..92, 912 lane 1 72..91 (route-0 pair in lane 0 from s 42);
  branch pair to lane 2 at s 42, jump, after merge (route lane 1) -> lane 0. Run: `RECORD_SUMMARY scripts=4
  failed=0` first call (log overwritten: evidence record_stress_traversal.log). Race tres marker 29.5; preset text.
- DONE: BenchTraversalCheck.REQUIRED_BATCHES (dividers, supports, rails, rail_posts, transfer_cues must be in view;
  record key `required_batches_never_in_view`). import exit 0. Editor probe (diagnostic, not campaign):
  probe/probe_traversal_editor_s5.json valid p99 3.822 draw 284; phase03_check holds true (dividers 1680 frames,
  arrows 69 frames, split 874, all grinding 531, all leaning 604, callouts GRIND 794 / TRANSFER 470 / ROUTE 462,
  full stack 324, draft shown 2030, cues all played). phase03_additions: route_pieces 12 nodes (7 route-0 batches +
  5 traversal), preview_arrows 5, camera_colliders 35 nodes/34 shapes/1 body, hud_draft_indicator 4 nodes,
  grind_spark_instances 64, total nodes 56.
- READ (do not re-read): EV3 R1-R14 (l.225-393), EVF1 R16-R20 (l.192-270) + R21 (l.1973-2014), EVF2 R22 (l.668-715),
  BUDGETS sec 6/7 (l.225-258) + sec 9 (l.427-662), Phase 02 file (23 limits) + its test (62 lines), KI-064/069/071.
  Phase 01 file limits: p99 4.165, draw mean 267 / max 285, prim mean 116552 / max 135392, objects mean 346,
  distinct_materials 55, mesh_surfaces 268, texture 310738944, video 394166272, lights 1, shadow lights 1,
  particle_emitters 10, particle_count 376, nodes.count.max 482, colliders.collision_shapes 12, physics_bodies 4.
- FINDING (fix BEFORE export): `phase03_additions.route_pieces` counts all 12 piece batches, but 7 of them (surface,
  lane_lines, edges, start_line, checkpoints, finish_gate, finish_squares) replace the Phase 01 track boxes -> NOT
  additions (over-credit in the R19 accounting). Also camera colliders: only the shapes of the traversal pieces
  (supports) are added; distinct materials must be NEW materials only (not shared with the rest of the scene).
  -> change phase03_additions_record to count only TRAVERSAL_BATCHES pieces + arrows + the net colliders + draft
  indicator; record the route-0 batches separately (not in total). Check how composition.* / colliders.* are
  computed (BenchCensus over root?) to make the additions exact for those rows.
- DECIDED: the Phase 03 file holds additions only (census of the traversal items, grind spark instances), like the
  Phase 02 file; NO Phase 01 metric in it (no relaxation); per-frame values of the corridor at bd are reported in
  section 10 as measured, not budgeted; KI-069 updated (stays OPEN unless the owner/gate decides).
- PROBE FACTS (s5 editor probe JSON): flow_effects layout MERGED, nodes 16, instances 332 (made = at_build);
  phase02_additions: hud_feedback.nodes 28, hud_layer.nodes 100 (> Phase 02 limit 96: +4 = the draft indicator of
  03-traversal-feedback, present on EVERY preset's HUD incl. stress_flow), audio.nodes 9, total.nodes 53; audio
  voice_cap 8, voices_max 4; nodes.count.max 565 (Phase 01 limit 482). => the rules (R23+) must give an accounting
  for BREACH lines of the Phase 02 file too: value - Phase 03 additions census of the same result (e.g.
  hud_layer.nodes - phase03_additions.hud_draft_indicator.nodes <= 96), like R9 item 5 for the Phase 01 file.
- Census code facts: BenchCensus.count_all(roots) counts nodes/mesh_instances/multimeshes/multimesh_instances/
  mesh_surfaces/distinct_meshes/distinct_materials/lights/shadow lights/particle emitters+count/collision_shapes/
  physics_bodies; benchmark.gd l.293 `colliders.*` = composition (census of root). bench_stress_actors.gd l.952-990
  `phase03_additions_record()` (route_pieces = ALL batches; preview_arrows; camera_colliders = collider_body();
  hud_draft_indicator; grind_spark_instances = racers * part_cap(GRIND_PART); total; parts text).
- EXACT NEXT ACTION (session 6 if this one stops): 1) in phase03_additions_record: route_pieces -> only batches in
  BenchTraversalCheck.TRAVERSAL_BATCHES (the 7 route-0 batches drawn as pieces replace the CourseVisuals boxes of the
  Phase 01/02 track: record them as `route_0_pieces`, NOT in total); colliders -> only the shapes of solid traversal
  pieces (supports/walls): count shapes of collider_body() minus the shapes of the route-0 solid pieces (gates), or
  record camera_colliders but exclude from total unless net; distinct_materials of the additions = census(all
  nodes of the scene) - census(scene without the addition nodes) (exact "new materials"); 2) import; editor probe
  again (same capture command, label probe_traversal_editor_s6) to read the record; 3) tests (cheap): data test of
  preset/race/course (3 lanes, fork [1,2,3], curve non-zero, rise 3.6, rails 4, transfers 3, preview 29.5 no
  problems), BenchTraversalCheck unit test (box_in_view, record with required batches missing -> holds false);
  4) save test time in tests/benchmark|environment|racers (run_msec 60203/60496 before); full run_tests; 5) rules
  R23+ into COMMANDS sec 2 (plan in "PLAN decided" below + Phase 02-file accounting + Phase 03 additions accounting
  for the Phase 01 file at d4 + deferred item re-judgment with d4_p02_composition); 6) export release+debug
  (builds/perf_phase03, builds/perf_phase03_debug); preflight; campaign.

## Session 4 (2027-01-01) so far: no export, no measured run
- DONE: recorder `scripts/benchmark/tools/record_stress_traversal.gd` RUN -> `RECORD_SUMMARY scripts=4 failed=0`
  (evidence `record_stress_traversal.log`). Changes: rail 912 end 90 -> 91 (transfer 932 set-up problem);
  judge uses `ScriptedRaceRuns.RouteWays` (fork tick forgiven); `fork_perfect` count (id 901) required for the
  branch pair. Files written: resources/maps/stress_traversal/stress_traversal_course.tres (+ _opportunities.tres),
  resources/maps/stress_scripts/stress_traversal_0..3.tres. Facts: merge_s 94.903858, extra 2.596 m, preview
  1.4844 s; 60 Hz: finish ticks 3799 (slots 0/2), 3807 (1/3); draft slot 1/3 first tick 605; spends 573 (OD),
  1069, 1670, ... all four together; GrindSparks 64/64 at cap 657 frames in window 300..1500.
- DONE (not yet imported/tested): `BenchStressRace.previews: Array[BranchPreview]` + problems() check of each
  preview against its fork (bench_stress_race.gd); bench_stress_corridor.gd l.92 passes `race.previews` to
  `track_visuals.build`; WRITTEN `resources/benchmark/stress_traversal_race.tres` (course, stress_movement,
  simulation_config, scripts stress_traversal_0..3, stress_flow_config, stress_traversal_effects, previews =
  [BranchPreview connector 0 marker_s 26.9]) and `resources/benchmark/preset_stress_traversal.tres` (stress_flow
  counts, race_path, flow_effects true, audio_cues true). NOT yet: tools/dev/import after these edits.
- Harness facts (session 4, do not re-read): BenchStressActors already does MERGED effects, RacerVisual.show_racer
  (lean), HUD (RaceHud: get_callout_model() -> HudCalloutModel get_count()/get_capacity()/get_kind(i), Kind enum
  GRIND=5 RAIL_TRANSFER=6 ROUTE_TRANSITION=7; get_draft_indicator() -> HudDraftIndicator is_shown()), audio
  (AudioManager: cue_played signal -> `_cue_counts["<cue>/<tier>"]`, get_active_voices(), is_loop_playing()).
  RacerVisual.get_lean() -> RacerLean get_roll()/get_target() (rad; MAX_LEAN_DEG 16 only as TARGET during a
  transfer; drawn roll eases with 0.12 s, so it peaks ~14.4 deg, never 16). CourseVisuals: route_pieces()
  (RoutePieces.batches(), pieces_of(batch)), piece_node(batch) MeshInstance3D, arrow_node(preview, lane),
  arrow_count(), collider_body(). BenchCensus.count_all(Array[Node]) -> nodes, mesh_instances, multimeshes,
  multimesh_instances, mesh_surfaces, distinct_meshes, distinct_materials, collision_shapes, physics_bodies, ...
  CorridorTrack.note_course notes batch_boxes (empty on a pieces course) + proxies only (pieces not in the layer
  hash; optional to add). `_begin_feedback`: with flow fx off the HUD callouts/overlay are disconnected and reduced
  effects set (draft indicator hidden). Measured window: ticks 300..1500 (s ~31..391); fork tick ~368, merge ~500;
  arrows (marker 26.9) in view only ~0.1-0.2 s at the start of the window (camera 7.2 m behind).
- Rules facts (read this session): R1-R14 EV3 COMMANDS sec 7 l.225-393 (R1 build/conditions, R2 runs cold+3 warm,
  label `<config>_<cold1|warm1..3>`, R3 4.165 ms median warm p99, R4 table: baseline, p01_composition, layers_1_track
  .. layers_10_flow_fx (args in EV3 l.264-286), quality_medium/low, res_720p, density_1_scale2, density_<d>_scale1/2,
  races/races_debug `--warmup=0 --duration=330`; R5 profile; R6 reserved items = baseline - layers_5_train and
  steps; R7 sweep 0.5,1,2,4,8.. scale2 to first not inside, scale1 up to last scale2 density; R8 additions budget =
  max of warm runs at budget density; R9 breach items 1-5; R10 races memory; R11 step cost tests/race/step_cost.gd;
  R12 comparisons a-d; R13 hardware; R14 hazard error <= 0.001). R16-R20 EVF1 l.192-270 (R17 caps:
  drawn_max_all_racers == drawable_all_racers and measured_frames_at_cap_all_racers > 0 per effect per run; R18 bd
  runs density_<bd>_scale1/2 + races_d<bd>; R19 d4_p01_composition (--preset=stress_representative --density=4),
  d4_layers_9_fx (--preset=stress_flow --density=4 --flow-fx=off --audio=off), d4_layers_10_flow_fx
  (--preset=stress_flow --density=4 --audio=off); item 3 accounting: FLOW race+panel = d4_l9 - d4_p01, FLOW fx =
  d4_l10 - d4_l9, cues = density_4(flow) - d4_l10, + HUD growth (layers_8 - layers_7 this entry minus entry 2)).
  R22 EVF2 l.668-715: close = block-1 median warm p99 in [3.669, 4.661] (S 0.496) -> 6 more warm (block 2 after
  the R19 configs, block 3 at the start of a LATER worker session), verdict median of 9; labels _warm4.._warm9.
  Deferred item: stress_flow density_4_scale1_warm3 311 draw calls (warm1/2 307), additions +2 +19 +0 +3 = 24 ->
  287 > 285. Phase 02 file limits (budget_phase02_flow_additions.json, 23): flow_effects.nodes 40, instances 496,
  per part instances_at_end 96/96/96/12/12/12/12/80/80, phase02_additions.flow_effects multimeshes 36 / surfaces 36
  / materials 24, hud_layer.nodes 96, hud_feedback.nodes 28, audio.nodes 9, voice_cap 8, voices_max 5, total nodes
  77, instances 496, surfaces 36, materials 24. Budgets doc: sections 1-9 (9 = Phase 02, subsections 9.1-9.8);
  new section = "## 10." dated, same shape as 9. Tools of EVF2 to adapt: copy_results.gd (SOURCES/FACTS),
  compare_batch.gd (BenchCompare.run(args) -> {lines, exit_code}; writes compare_results log).
- PLAN decided (write as rules R23+ in COMMANDS section 2 BEFORE import-export): builds
  builds/perf_phase03/perf_phase03.exe + builds/perf_phase03_debug/...; preset stress_traversal as `baseline`;
  + p01_composition, + p02_composition (stress_flow); the 10 layer configs on stress_traversal; quality_medium/low;
  res_720p; density_1_scale2; sweeps; R19 configs d4_p01_composition, d4_layers_9_fx, d4_layers_10_flow_fx,
  d4_p02_composition (= stress_flow --density=4, the re-judged R19 item 3) ; races, races_debug, races_d<bd>;
  step cost. Phase 03 per-run check (new record `phase03_check`): applicability by switches: track -> piece batches
  + arrows in camera frustum >= 1 measured frame; simulation -> 2+2 route split, four grinding at once, grind and
  transfer events per racer; racers+simulation -> all four leaning at once, each racer lean target 16 deg; FLOW fx ->
  10 parts at cap (R17 + GrindSparks 64); HUD+FLOW fx -> callout kinds GRIND/RAIL TRANSFER/ROUTE TRANSITION shown,
  3 rows at once, draft indicator shown; audio -> cues grind_start, grind_loop, rail_transfer, route_transition,
  draft_start played in the measured interval. New record `phase03_additions` (census: route pieces + arrows +
  colliders of track_visuals; HUD draft indicator; grind sparks part) -> Phase 03 file = max over warm runs at bd.
- DONE (checkpoint 2): new `scripts/benchmark/bench_traversal_check.gd` (BenchTraversalCheck: items pieces_in_view,
  route_split, four_grinding, lean, effects_at_cap, callouts, draft_indicator, cues; `holds`); BenchStressActors
  `track_visuals` var (set by the corridor), `_traversal_check` fed in _show (measured frames), _on_tick_completed
  (events), _on_cue_played; `is_traversal()`, `phase03_check_record()`, `phase03_additions_record()`; corridor
  extra_record adds `phase03_check` + `phase03_additions` on a traversal course. `tools/dev/import` exit 0.
  Editor probe (NOT a campaign run): `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080
  --disable-vsync -- --preset=stress_traversal ... --out=res://development/autonomy/evidence/03-phase03-performance/
  probe/probe_traversal_editor.json` (no `--run=benchmark` with capture) -> valid=true p99 4.038 (editor binary)
  draw_calls 285. NEXT: read its phase03_check (grep "holds"), fix items, then tests/time/rules/export.
- END OF SESSION 4 (exact): probe phase03_check: everything holds except pieces_in_view (start_line 0 frames ->
  FIXED: only TRAVERSAL_BATCHES walls/dividers/supports/rails/rail_posts/transfer_cues/drop_lips are judged, +
  arrows; import exit 0). Arrows in view 5 measured frames. FINDING: NO `dividers` batch: RoutePieces
  `_add_connectors` l.398 skips dividers when `is_narrow(branch)` (lane_count <= NARROW_MAX_LANES 2 -> walls). The
  task needs "a fork and a merge with dividers" -> NEXT SESSION FIRST: make the branch 3 lanes (CourseRoute.create(
  L, 3, ...); fork/merge from_lanes/to_lanes 3 lanes, e.g. route 0 [0,1,2] <-> branch [0,1,2]); then the route-0
  pair must NOT be in a fork lane at 56.5 (it is in lane 2 from s 42 now): move the route-0 rails to lanes 3/4
  (R_a lane 3 58..92, R_b lane 4 72..91; lane 4 train reach starts 100 -> ok; check 1 m rules) and LANE_TWO_S rule
  to lane 3, and its exit path 4/3 -> ... -> 0 before PHASE_C_S 98 (3-4 lane changes: may need PHASE_C_S later or
  lane 1); branch pair stays lane 1 (middle of 3); recompute world gap (tool prints world_gap_m; must be 0),
  preview (lane changes needed = 2 -> 1.32 s; MARKER_S may move later: <= 56.5 - 2.88 - 18*1.32 = 29.86), anchor,
  rails on branch lanes 0/1 ok. Re-run the recorder until failed=0, then re-run the editor probe and read
  `phase03_check` (dividers frames > 0, holds true). Then: tests (race/preset data + BenchTraversalCheck.box_in_view
  + record keys; cheap), test-time savings (run_msec 60203 > 60 s), full run_tests, rules R23+ (COMMANDS sec 2),
  export release+debug (tools/dev/export release "Windows Desktop" perf_phase03 / debug ... perf_phase03_debug),
  preflight, campaign (plan above), tools (copy/compare/tables), docs.
- OLD NEXT ACTION: 1) add `phase03_additions_record()` + per-run `phase03_check` to bench_stress_actors.gd /
  bench_stress_corridor.gd extra_record (keys only when the race has rails/branches, so Phase 01/02 records keep
  their keys); 2) tools/dev/import; a quick editor run `tools/dev/godot res://scenes/benchmark/benchmark.tscn
  --resolution 1920x1080 -- --run=benchmark --preset=stress_traversal --warmup=5 --duration=20 --label=probe
  --out=...` (headless has no frustum; use tools/dev/capture if needed) to see the check holds; 3) cheap tests (race/
  preset data, budget file later); 4) save test time (run_msec 60203 > 60 s); 5) rules R23+ into COMMANDS sec 2;
  6) export release+debug; preflight; campaign.

## Session 3 (2027-01-01): no export, no measured run
- Full `tools/dev/run_tests` after the MERGED change: 154 suites, 1077 tests, failed=1 (hygiene: bench_stress_actors.gd
  l.849 102 columns) -> FIXED (comment rewrapped); run_msec=60203 (over 60 s) -> must save time in scope. Not yet
  recorded in COMMANDS (add as 1.4 with these numbers).
- DESIGN CORRECTION (supersedes items 1/2 of "Design" below): the 3 train cars ('T' lane 4, rows 109/128/147,
  delta_s 600) have reaches 100..756 and `graph.clearance_problems` is lane-agnostic -> NO connector end on route 0
  in (99, 757). Opportunity spans (route 0): 57.8..70.2 (slides ids 21/23, lanes 1/3), 96.5..109.5 (dodge id 30,
  lane 0 -> 1), 134.8..147.2 (id 52) ... Rails on route 0 also may not come within 1 m of the fork/merge points.
  New decided layout: FORK technical route 0 lanes [0,1] at s 56.5 -> route 1 (2 lanes, elevation 0 -> 3.2 m over
  10 m, level, down to 0 at L; S-curve heading knots (0,0),(a,-th),(a+b,-th),(3a+b,th),(3a+2b,th),(4a+2b,0), e.g.
  th 25 deg, a 5, b 10.5 -> L 41, along 38.4, extra ~2.6 m); MERGE at to_s = 56.5 + along(L) (~94.9, <= 95.5) into
  lanes [0,1] (visually seamless). Preview marker_s <= fork - 2.88 - 26.64 (3 lane changes needed) ~26.9: arrows
  visible only in the first ~0.12 s of the measured interval (camera 7.2 m behind, racer s~31 at tick 300) ->
  check per run by frustum. Anchor on route 1 at s 2 lane 1 (every branch needs one). Rails: route 0 R_a lane 2
  58..92 (entry 60), R_b lane 3 72..90, T1 R_a->R_b at 74, T2 R_b->R_a at 82; route 1 B_a lane 1 6..36 (entry 10),
  B_b lane 0 14..34, T3 B_a->B_b at 17.5 (same race time as T1). Ids 900+ (check problems()). New opportunity set
  copy with the new course_id is required (course_id check).
  Scripts: record all four in ONE race (the draft needs rivals) at 120 Hz: phase A skilled pilot s<~40.5 (all in
  lane 1); phase B own rules: route-0 pair lane 1->2 after L@40, snap R_a, T1, T2 mid-window, off at 92, 2->1->0;
  branch pair (incl. local slot 3) stays lane 1, JUMP 0.15 s before the fork, lands ~branch s 8, snaps B_a, T3,
  off B_b at 34 in lane 0, merge; FLOW parity: both pairs 50 base (20+10+20 / 10+20+20); phase C fresh SKILLED
  pilots from s ~98 with boost disabled (boost_plan [101]) and a SYNCHRONISED boost rule in the recorder (all four
  press BOOST in the same tick once all are legal for the planned spend 100, then 40). Draft: branch pair ~2.6 m
  behind after the merge; draft expected in lane 1 after the dodge at 109.
- Harness facts: RacerVisual.show_racer applies RacerLean (harness calls it); RaceHud has the draft indicator and
  sets transfer ids from the course; CourseVisuals.build(course, sim, previews) draws RoutePieces for a course with
  branches/rails (so the whole track of the new course is drawn as pieces).
- API facts for the tool (do not re-read): RaceCourse fields course_id, lane_count, lane_width_m, route_length_m,
  finish_s, checkpoints, start_lanes, countdown_seconds, time_limit_seconds, shape_keys, shapes, row_s, row_cells,
  anchors (RecoveryAnchor route_id/s/lane), opportunity_set, routes (CourseRoute.create(length, lanes,
  gate_stages, gate_s, elev_s, elev_m) + centerline_s/centerline_heading_deg), connectors
  (RouteConnector.create(RouteConnector.Kind.FORK|MERGE, from_route, from_s, to_route, to_s, from_lanes, to_lanes);
  .technical, .transition_id, .transition_group_id; fork to_s must be 0; merge from_s must equal the branch
  length), elevation_s/m, rails (GrindRail.create(id, group, route, lane, start_s, end_s, entry_s, level_h)),
  rail_transfers (RailTransfer.create(id, group, from_rail_id, to_rail_id, at_s)), centerline_s/heading_deg.
  CourseRoute.plan_at(knots_s, knots_deg, s) -> [across, along, heading_rad] (exact arcs). World end of branch =
  fork point + (lane_center_on(0, 0) - lane_center_on(1, 0) + across) right, along forward -> to_s = fork_s +
  along(L) with across(L) = 0 is seamless. BranchPreview.create(connector_index, marker_s).problems(fork, 5, 18,
  0.16). Opportunity set must carry the course_id (copy it: Resource.duplicate_deep() exists in 4.8, default
  DEEP_DUPLICATE_INTERNAL); the train car shape and the anchor are sub-resources of the base course (path contains
  "::") -> duplicate_deep them; obstacle shapes are files -> keep. Every branch needs a RecoveryAnchor.
  Events (RaceEvents): GRIND_STARTED, GRIND_ENDED, TRANSFER_STARTED, DRAFT_STARTED, DRAFT_ENDED, PERFECT_ACTION
  (context_tags rail_grind / route_transition), BOOST_STARTED, OVERDRIVE_STARTED, FLOW_GRANTED, RACE_ENDED.
  RacerState: motion (route_id, s, lateral, height, forward_speed, mode enum {GROUNDED, AIRBORNE, SLIDING,
  RECOVERING, GRINDING}, lane_from, lane_to, is_changing_lane(), recovery_ticks_left), flow (meter, boost.kind,
  boost.cooldown_ticks_left, powerstep.turbo_tier/charge/chain_count), grind (GrindState rail_id, transfer_id,
  exit_kind), draft (DraftState). FlowConfig: rail_grind_flow 10, route_transition_flow 20, perfect
  dodge/slide 15, draft 3/s cap 12 delay 0.5 s renewal 2 s lateral 0.8 gap 2..8 level 1.8; overdrive 1.8 s, boost
  1.5 s, threshold 40. HudCalloutModel: 3 rows, 1.2 s. Camera 7.2 m behind, 4.5 up. Corridor facades at 18 m
  lateral, trees 13.6..15.4. Pilot (tests/flow/skill_run_pilot.gd): Pilot.new(Pilot.Kind.SKILLED, course,
  simulation.get_params(), config, flow, Pilot.PowerstepUse.CHAIN_THROUGH, home_lane); .boost_plan;
  decide(race_tick, racing_tick, racer) -> bits; held_bits(); a pilot made later skips finished steps itself;
  it assumes route 0. Recorder model = tests/benchmark/record_stress_flow_scripts.gd (record/play/check_effects,
  InputFrame.create(tick, pressed | held, held), RaceInputScript fields times_seconds, pressed, hold_from_seconds,
  hold_until_seconds, hold_bits, script_id, description, course_id, slot, race_seed, recorded_speed_mps;
  CleanFinishChecker.new(setup, slot).observe(simulation, events) / verdict(repeat, 0) / summary()).

## State (end of session 2, 2027-01-01): harness in MERGED done (COMMANDS 1.3); no export; no measured run
- DONE session 2 (COMMANDS 1.3): bench_stress_actors.gd MERGED (EFFECT_PARTS = nine + "GrindSparks",
  `part_cap(config, part)`, `merged_instances()`, record keys layout/multimeshes_per_racer/instances (made)/
  instances_at_build/instances_of_parts; PHASE02_EFFECT_PARTS -> "Sparks"/"Pips"/"Streaks" with dedupe);
  bench_args.gd refuses toggle trail/accent while the other is off; test_bench_flow_corridor.gd updated.
  `tools/dev/import` exit 0; `tools/dev/run_tests -- --filter=tests/benchmark` 14 suites, 115 tests, failed 0.
  NOT yet: BenchStressRace.previews; full default run after the change; docs of the record change (BENCHMARKING
  16.x, TD note) - write them with the rest.
- Session 1 (COMMANDS 1.1): KI-064 code done (stress_race.tres flow = flow_config.tres; latency_cost.gd
  FLOW_CONFIG_PATH; test_bench_flow_corridor.gd check); probe_ki064.gd: 6600 ticks, no hash difference.
- Session 2 (COMMANDS 1.2): full default run `run_msec=60496` (154 suites, 1077 tests, failed 0): OVER 60 s before
  any new test -> this task must SAVE time inside tests/benchmark, tests/environment, tests/racers (their suites:
  benchmark 2899 ms, largest test_bench_stress_corridor 1096, test_bench_corridor 683, test_bench_result 592;
  environment 579; racers 698). tests/hygiene/test_scripts.gd 4876 ms reads every script (new scripts cost time).
- `git status` works (read-only); never use git write commands.
- Evidence: COMMANDS.md (1.1, 1.2), probe_ki064.gd, probe_flow_timeline.gd (design probe, not a measurement;
  run `tools/dev/godot --headless -s res://development/autonomy/evidence/03-phase03-performance/probe_flow_timeline.gd -- --race=res://...tres`;
  prints AT lines per second, EVENT lines, CAP lines for the 9 FLOW parts + GrindSparks). CAUTION: a SCRIPT ERROR in
  a `-s` tool does not quit (it hangs until the 300 s timeout) - check field names first.

## Facts gathered in session 2 (do not re-read)
- stress_flow race (probe): the 4 racers run in LOCKSTEP (same s, same lane, same meter) - no draft possible
  there. FLOW caps first reached (all racers together) at ticks: tier1 558, tier2 946, tier3 1078, pips1 560, pips2
  932, pips3 1065, unlit 544, trail 553, accent 1087; Overdrive starts tick 1069 (s 260); boosts 1803, 2204, 2338,
  3273. Start tick 180 (countdown 3 s); window ticks 300..1500 = s 31..391. Lanes: tick 240-420 lane 1, 480-540
  lane 0, 600-780 lane 2, 840-900 lane 3, 960-1020 lane 2, 1080-1500 lane 1 (jump at ~300 m, row 300), 1560 lane 2.
  Race ends tick 3802. GrindSparks 0 (no rails). Each FLOW part at cap for hundreds of frames in the window.
- Stress course rows (s: cells lanes 0-4): 40 ..L.. | 70 .O.O. | 109 B...T | 128 ....T | 147 ..O.T | 180 .L.L. |
  220 B..B. | 260 ..B.. | 300 LL.L. | 340 .O.O. | 400 ..L.. | 440 B.B.. | 480 ...O. | 520 L.L.. | 560 .B.B. |
  600 O..O. | 640 ..B.. | 680 LL.L. | 740 .O.O. | 780 B..B. | 800 ..L.. | 880 ..G.. | 920 .B.B. | 960 O.L.O |
  1000 ..B.. | 1040 L...L. Keys L low_barricade, O overhead_sign, B full_blocker, G gap, T train car (sub-resource
  id 6, s -9..9, lateral +-1, height 0..3.2, schedule start 0 travel 60 s delta_s 600). Anchor s 840 lane 2.
  Lane lateral = (lane-2)*2.2. checkpoints 360, 720; finish 1080; length 1120; start_lanes 2,0,3,1.
- Rail entry (RailField.entry): not rising, start_height >= rail_h - 0.3, end height <= rail_h + 0.3, |lateral -
  lane centre| <= 0.55, moving to the rail lane, |s - entry_s| <= 2, speed >= 9. So a ground racer in the lane
  snaps on to a rail of height <= 0.3 m WITHOUT a jump. Transfer: lane press (direction) on the rail inside the
  window (RailField.transfer). GrindRail.create(id, group, route, lane, start_s, end_s, entry_s, level_h);
  RailTransfer.create(id, group, from_rail, to_rail, at_s) (window 0.3 s; adjacent lanes, same route);
  RouteConnector.create(kind, from_route, from_s, to_route, to_s, from_lanes, to_lanes) + technical,
  transition_id, transition_group_id; BranchPreview.create(connector_index, marker_s) (min reaction 1.0 s;
  problems(fork, lane_count, speed, lane_change_s)). Opportunity ids of rails/transfers/transitions share the name
  space of the course's opportunity ids and must be new; groups not launch groups. Course rail rules: solid proxy
  whose height range meets rail clearance (1.8 m above rail) keeps 1 m from the rail in its lane; rails must not
  overlap in a lane; rail must end before finish; graph.clearance_problems on rails.
- RouteGraph: mapped progress piecewise linear over knots (0, fork progress), gates, (length, merge progress);
  "a fork and a merge join surfaces of one height; a drop ends above the route it drops to"; branch lanes 2..5;
  CONNECTOR_CLEARANCE_M 1.0 (connector ends keep 1 m from gates, proxies, anchors, skill spans); a branch that
  spans a checkpoint needs CourseRoute.gate_stages/gate_s. World plan of a branch starts at its fork
  (`RaceCourse._plan_at`); nothing ties the merge to_s to the branch's world end (a mismatch = visual jump).
- Phase 03 feedback (TD-064/TD-065): HUD callouts GRIND / RAIL TRANSFER / ROUTE TRANSITION from confirmed events of
  the LOCAL racer only (max 3 rows); HudDraftIndicator local racer only, draft_started..draft_ended, never with
  reduced effects; RacerLean per racer (10 deg grinding, sway 4 deg per 9 m, 16 deg during a transfer, cap 16,
  ease 0.12 s; scripts/racers/racer_lean.gd); grind sparks per racer 40/s, cap 16 (reduced 4), life 0.3 s -> only
  12 alive at 40 Hz: the benchmark effects file must raise `grind_spark_rate_hz` (e.g. 100, as stress_racer_effects
  raised spark/trail clocks) so the pool fills to 16; cues (local racer only): grind_start, grind_loop (<= 1
  voice, hold 0.5 s), rail_transfer, route_transition, draft_start. Slipstream: gap 2..8 m, lateral <= 0.8 m, same
  route, 0.5 s delay, 3 FLOW/s, 12 per encounter.
- RaceScreen: `_effects.layout = RacerEffects.Layout.MERGED` before add_child/configure; `show_frame(drawn_s,
  racer.transform, motion, flow)`; `_visuals.build(course, simulation_config, context.branch_previews)`.
- RaceEvent fields: tick, type, actor_slot, target_slot, magnitude (float), context_tags (Array[StringName]).
- Movement (stress_movement_config): base = cap = 18 m/s, lane change 0.16 s, jump apex 1.5 m, air 0.6 s, slide
  0.7 s. Boost x1.2 / Overdrive x1.25 do not raise speed above the cap (probe: v stays 18).

## Design (decided unless marked OPEN)
1. Course `resources/maps/stress_traversal/stress_traversal_course.tres`, written by a tool in tests/benchmark
   from stress_corridor_course.tres: route 0 unchanged (rows, train, checkpoints, anchors, opportunities), new
   course_id, plus: technical FORK route 0 lanes [0,1] at s ~272 -> route 1 (2 lanes, elevated ~4.5 m on
   ramps, S-curve left and back, supports drawn by RoutePieces); 2 low rails (0.3 m) on route 1 (lanes 0 and 1) +
   transfer; MERGE end of route 1 -> route 0 lanes [0,1] before checkpoint 360 (to_s ~348, >= 1 m from gates/rows);
   2 low rails on route 0 lanes 2 and 3 in s ~302..330/338 (between rows 300 and 340; lane 3 must keep 1 m from L
   at 300 and O at 340) + transfer; one BranchPreview for the fork (marker_s so problems() is empty).
   Pair split: 2 racers (incl. local slot 3) on the branch, 2 on route 0; all four grind at once (grind-spark pool
   4 x 16 = 64 = the cap "what the race can show at once").
   OPEN: how to make the 2..8 m gap for the draft after the merge: (a) branch physically longer than its mapped
   span (to_s), with a small visual jump at the merge unless the world end matches; (b) curve detour length; pick
   one, write it in COMMANDS, keep racers at 18 m/s.
2. Scripts (4) recorded by a new tool tests/benchmark/record_stress_traversal_scripts.gd (model
   record_stress_flow_scripts.gd): Phase 02 SKILLED pilot (tests/flow/skill_run_pilot.gd, CHAIN_THROUGH, boost
   plan [100,0], home lane = start lane) up to s ~262 (after row 260), then own traversal rules (route-0 pair to
   lane 2 after the blocker at 260; branch pair in lanes 0/1; local racer jumps 0.15 s before the technical fork;
   transfers pressed mid-window; after the rails converge to lane 1 behind/ahead for the draft, avoiding O at 340
   in lanes 1/3 and L at 400 in lane 2), then a fresh SKILLED pilot from ~400 m to the finish (late-race FLOW).
   Check in the tool: clean finishes at 60 and 120 Hz, repeat hashes, every FLOW part and GrindSparks at cap in
   ticks 300..1500, draft_started of slot 3 in the window, route transition + transfer + grind of slot 3.
3. Race `resources/benchmark/stress_traversal_race.tres` (course above, stress_movement, simulation_config,
   stress_flow_config, effects `resources/benchmark/stress_traversal_effects.tres` = stress_racer_effects values +
   grind_spark_rate_hz 100), previews field; preset `resources/benchmark/preset_stress_traversal.tres` = stress_flow
   counts + race_path.
4. Harness: BenchStressRace gets `previews: Array[BranchPreview]` passed to `track_visuals.build(course,
   simulation, race.previews)` (bench_stress_corridor.gd l.92; train CourseVisuals too if needed); RacerEffects
   MERGED for every FLOW preset (bench_stress_actors.gd: `_build_flow_effects` l.1189 set layout before
   configure; replace node-name multimesh reads with `get_drawn_count(part)` for the nine PART_NAMES + GRIND_PART
   and `get_multimesh_nodes()`; caps from config (spark pool `spark_cap` shared by tiers -> drawable per tier =
   spark_cap as before; pips 3; trail_cap; accent_cap; grind_spark_cap); PHASE02_EFFECT_PARTS hide by node ->
   in MERGED hide "Sparks"/"Pips"/"Streaks" (sparks+grind share "Sparks"; trail+accent share "Streaks"; record
   it); keep the nine part keys in `flow_effects_record` (+ "GrindSparks", + `layout`) so the Phase 02 file
   still applies; `phase02_additions_record` unchanged keys; new `phase03_additions_record` (census of the course
   route pieces/rails/previews nodes, lean, draft indicator, traversal callouts, cues) and per-run traversal cap
   checks (grind sparks all racers, lean max roll per racer + frames with 4 leaning, callout kinds shown, draft
   indicator frames shown, traversal cue counts, routes taken per slot, draft events, grind/transfer events).
5. Tests (cheap, pay for them; the run is already at 60.5 s): data test of the new budget file
   (model tests/benchmark/test_bench_budget_phase02.gd, 62 lines), preset/race/course data test, MERGED record
   test; find savings in test_bench_stress_corridor.gd / test_bench_corridor.gd / test_bench_result.gd.
6. Rules R23+ in COMMANDS section 2 before the export. Phase 02 rules read (R1-R14 EV3 sec 7 l.225-393; R16-R20
   EVF1 sec 3 l.192-270; R21 EVF1 l.1973-2014; R22 EVF2 l.668-715, S = 0.496 ms). Campaign plan: the R4 table on
   preset stress_traversal as `baseline` (+ `p01_composition`, + `p02_composition` = stress_flow, needed for R19
   item 3), the layer steps, quality, res_720p, sweeps at scale 2.0 and 1.0, R19 configs at the budget density
   (d4_p01_composition, d4_layers_9_fx, d4_layers_10_flow_fx, + stress_flow d4 and a traversal layer step), races,
   races_d<bd>, races_debug; close points by R22 (median of 9). Tools of EVF2 (copy_results.gd 6 KB,
   compare_batch.gd 6 KB, compose_docs.gd 5 KB; check_runs.gd is 107 KB - write a lean new one instead).
   Run form: `tools/dev/run_build builds/<n>/<n>.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache]
   -- --run=benchmark --preset=... --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=...
   --label=... --out=results/<label>.json` (prints banner + one BENCH_RESULT line). Export: try
   `tools/dev/export release "Windows Desktop" <n>` first; fallback `tools/dev/godot --headless --export-release
   "Windows Desktop" builds/<n>/<n>.exe` (A-042).

## END OF SESSION 3 STATE (exact)
- WRITTEN, NOT YET RUN: `scripts/benchmark/tools/record_stress_traversal.gd` (in the .gdignore folder: the hygiene
  scan `tests/hygiene/test_scripts.gd` skips .gdignore folders, so the tool costs it nothing). It implements the
  DESIGN CORRECTION fully (write_course, record_all with phases A/B/C and synchronised BOOST, play/judge at 60/120,
  check_effects of the 10 parts). Run: `tools/dev/godot --headless -s
  res://scripts/benchmark/tools/record_stress_traversal.gd`. First run may hit script errors (it hangs 300 s on one):
  risky spots = `duplicate_deep()` casts, `course.set(field, base.get(field))`, Pilot typed as preloaded script,
  `FlowTool.add_drawn` static call on a SceneTree script, `BenchStressActors.drawable_per_racer("GrindSparks", ..)`.
- `tests/benchmark/record_stress_traversal.gd` is now a 4-line STUB (moved notice) -> DELETE it (listed in
  delete_files of session 3's report; if it still exists, overwrite-delete is not possible with Write: leave it).
- WRITTEN: `resources/benchmark/stress_traversal_effects.tres` (= stress_racer_effects + grind_spark_rate_hz 100).
- FIXED: bench_stress_actors.gd l.847-850 comment (102 columns).
- Checks this session: `tools/dev/import` exit 0 (no SCRIPT ERROR). `tools/dev/run_tests -- --filter=tests/hygiene`
  three times: test_every_script_loads_without_an_error 5099 / 5116 ms with the full tool in tests/benchmark, 5053 ms
  with only the stub -> the cold filtered run is over its 5000 ms limit WITHOUT my file (pre-existing in filtered
  mode; in the full default run of 1.4 the hygiene suite took 4784 ms and this test passed). Full default run NOT
  repeated after the fix (the supervisor's run decides); run_msec 60203 before -> time must be saved in scope.

## Next action (exact)
1. DONE: COMMANDS 1.4 (full run of session 3: failed=1 hygiene l.849, fixed; run_msec=60203; re-run pending).
2. RUN the tool above (written in scripts/benchmark/tools/, not tests/benchmark), fix until RECORD_SUMMARY failed=0
   (ONE tool: builds the course from stress_corridor_course.tres
   per the DESIGN CORRECTION, saves course + opportunity-set copy under resources/maps/stress_traversal/, prints
   course.problems() and BranchPreview.problems(); records the 4 scripts stress_traversal_0..3 in one race at 120 Hz;
   plays them at 60/120 Hz twice (clean finishes, same hashes); prints per-slot routes, grinds, transfers, drafts,
   FLOW, and the caps check of the 9 FLOW parts + GrindSparks in ticks 300..1500). Run it with
   `tools/dev/godot --headless -s res://tests/benchmark/record_stress_traversal.gd` (check field names first: a
   SCRIPT ERROR in a -s tool hangs until the 300 s timeout).
3. Then: stress_traversal_effects.tres (= stress_racer_effects + grind_spark_rate_hz 100), stress_traversal_race.tres
   (+ BenchStressRace.previews), preset_stress_traversal.tres, harness Phase 03 record + per-run cap checks,
   tests, rules (COMMANDS section 2), export, campaign.

## Old next action (session 2 plan)
0. Run `tools/dev/run_tests` (full) once to see the time after the MERGED change (record in COMMANDS 1.4); then
   add `previews: Array[BranchPreview]` to BenchStressRace and pass it in bench_stress_corridor.gd
   (`track_visuals.build(course, race.simulation, race.previews)`).
1. Decide the OPEN gap design (read `_branch_length`, `_elevation_problems` of scripts/race/route_graph.gd lines
   135-330 only if needed); write the course+scripts tool; run it; iterate until course.problems() is empty and
   all checks pass.
2. Harness changes (item 4), race/preset/effects files, tests (item 5), import + filtered tests.
3. Rules into COMMANDS section 2, then export, preflight, campaign.
