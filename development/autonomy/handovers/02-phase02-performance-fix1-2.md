# Handover: 02-phase02-performance-fix1-2 (D-029 follow-up: G6 GPU-proxy breach, KI-071)

EVF1 = development/autonomy/evidence/02-phase02-performance-fix1-1 (read only; rules R16-R21 in its COMMANDS.md
sections 3 and 12; campaign 2 = bench2/, tables2.md, check_runs.gd/compose_docs.gd/compare_batch.gd/
copy_exported_results.gd, entry3_template2.md, budgets9_template2.md). EV = development/autonomy/evidence/
02-phase02-performance-fix1-2 (mine). EV3 = development/autonomy/evidence/02-phase02-performance (first campaign).

## Facts read (session 1)
- Breach: c2 density_1_scale2 warm p99 4.221/4.184/4.222 (median 4.221) > 4.165; GPU 2.829/2.8333/2.8533;
  frame mean 3.34; render CPU 0.53. Entry 2 (Phase 01) d1s2: p99 3.942, mean 3.1973, GPU 2.7282.
  c1 d1s2: p99 4.002, GPU 2.7763. Scale 1 (c2): layers_10 - layers_9 GPU -0.0023 (FLOW fx ~0 GPU at scale 1);
  baseline vs entry 2 GPU +0.0047. Scale 2 entry2->c2 GPU +0.105 (d1s2), +0.091 (d0.5s2).
- `--flow-fx=on` switches THREE things together (bench_stress_actors.gd): the 36 RacerEffects multimeshes
  (9 per racer), the camera `follow_racers` (boost FOV 62->63.5/65 deg, shake on hits only; hits 0) instead of
  `follow_states`, and the HUD callouts + boost overlay (speed lines, Overdrive flash) + offscreen markers fed
  (`_begin_feedback`, `_show_markers`). FLOW panel is fed whenever the HUD is on (FLOW race).
- Effects: unshaded, alpha, cull off, no shadow, one StandardMaterial3D per multimesh (36 materials);
  sparks 0.09 m, pips 0.14 m, trail streaks 0.12 m wide, accent band 0.7 m wide (assets/effects/racer_effects.tres;
  benchmark uses resources/benchmark/stress_racer_effects.tres = faster clocks).
- Quality high: MSAA 3D 2x, SSAO on, glow on, shadows 4096 PSSM soft quality 3. --raw-samples gives per-frame
  frame_time_usec, render_cpu_ms, render_gpu_ms in the result file.
- Multiple Bash calls in one message ran sequentially in earlier sessions (verify by started_utc).
- tools/dev/export was DENIED earlier; A-042 engine command used: `tools/dev/godot --headless --export-release
  "Windows Desktop" builds/<n>/<n>.exe` (and --export-debug).

## Plan
1. Diagnostic argument (addition): `--phase02-off=<csv>` of sparks,pips,trail,accent,flow_panel,callouts,
   boost_overlay,markers,camera_feedback (hide the node / camera without feedback; models still run); record it.
   Tests in tests/benchmark. test_bench_args.gd pins BenchArgs.KNOWN -> do NOT add to KNOWN; new const.
2. Diag build builds/diag_gpu02/ (A-042 command), interleaved rounds of d1s2 warm runs (+ --raw-samples):
   all, each part off, all parts off, l9 (--flow-fx=off --audio=off), l10 (--audio=off), p01 (stress_representative).
3. Analyse (script in EV), find dominant item(s); optimise at root inside scope; feasibility diag.
4. Write rule R22 (decision rule for close points) in EV/COMMANDS.md BEFORE export; export campaign-3 builds;
   repeat every judged run; tables; entry 3 addendum; compare tool; registers; import; run_tests.

## State (session 1, at the supervisor's 65 % checkpoint)
- CODE DONE (additions only; harness): scripts/benchmark/bench_args.gd (PHASE02_OFF, PHASE02_PARTS,
  phase02_off_given, phase02_off, _read_phase02_off; NOT in KNOWN), benchmark.gd (refuses it for a greybox
  preset: "BENCH_ERROR --phase02-off applies to a stress preset only ... section 16.14"; passes
  stress.phase02_off; context["phase02_off"] only when given), bench_stress_corridor.gd (var phase02_off ->
  actors; extra_record()["phase02_off"] only when non-empty), bench_stress_actors.gd (PHASE02_EFFECT_PARTS,
  phase02_off, _camera_feedback, _phase02_hidden, public apply_phase02_off() called in build after audio,
  phase02_off_record(); camera uses follow_racers only if flow_effects_enabled and _camera_feedback).
  Tests: tests/benchmark/test_bench_flow_corridor.gd (parse checks in the switches test; hide checks on the
  already-built corridor of test_a_flow_corridor_records_...). `tools/dev/import` exit 0 (no error line);
  `tools/dev/run_tests -- --filter=tests/benchmark/test_bench_flow_corridor` exit 0, 5 tests failed=0,
  suite msec=509 (was 331-443: watch the 60 s default run; drop the `_advance(corridor, 0.1, 0.2)` if tight).
  NOT yet in docs/BENCHMARKING.md (section 16.14 is referenced by the code: write it).
- `tools/dev/export release "Windows Desktop" diag_gpu02` DENIED -> A-042: `tools/dev/godot --headless
  --export-release "Windows Desktop" builds/diag_gpu02/diag_gpu02.exe` exit 0 (88.4 KB output outside repo);
  builds/diag_gpu02/README.txt written. NOTHING logged in EV/COMMANDS.md yet (write it: section 1 = code +
  tests + export; section 2 = diag runs with each `$ cmd` + BENCH line, prefix lines `DIAG_RESULT (printed as
  BENCH_RESULT)`).
- Diag run form: `tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync --
  --run=benchmark --preset=<p> [extra] --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20
  --run-kind=warm --label=gpu02_<cfg>_r<n> --out=results/diag_gpu02/gpu02_<cfg>_r<n>.json --raw-samples`
  configs: all (none extra), fx (--phase02-off=sparks,pips,trail,accent), hudfb (callouts,boost_overlay,markers),
  panel (flow_panel), cam (camera_feedback), none (all nine parts), l9 (--flow-fx=off --audio=off), l10
  (--audio=off), p01 (--preset=stress_representative). Rounds: r1 forward, r2 reversed, r3 forward.
- Diag results so far (files in builds/diag_gpu02/results/diag_gpu02/; started 15:39 UTC):
  warmup (none parts, first run): mean 3.1061 p99 4.335 gpu 2.7262 cpu 0.6007 draw 252 prim 59739
  all_r1: mean 3.1612 p99 4.240 gpu 2.7695 cpu 0.6393 draw 279 prim 62593
  fx_r1: mean 3.1712 p99 4.197 gpu 2.7830 cpu 0.6181 draw 269 prim 60672
  hudfb_r1: mean 3.1978 p99 4.279 gpu 2.8005 cpu 0.6372 draw 276 prim 62506
  FIRST FINDING: GPU time rises run after run (2.726 -> 2.770 -> 2.783 -> 2.801) = drift (warming GPU?) larger
  than the item differences; fx off is NOT cheaper on GPU than all on. Note cpu_ms 0.60-0.64 here vs 0.53 in c2.
- ROUND 1 DONE (logged in EV/COMMANDS.md section 2 only up to hudfb_r1; panel..p01 NOT yet logged):
  panel_r1 mean 3.1661 p99 4.276 gpu 2.7757 cpu 0.6253 draw 263 prim 61742
  cam_r1   mean 3.1933 p99 4.210 gpu 2.8023 cpu 0.6359 draw 278 prim 62589
  none_r1  mean 3.1949 p99 4.393 gpu 2.8002 cpu 0.6048 draw 252 prim 59739
  l9_r1    mean 3.1463 p99 4.039 gpu 2.7621 cpu 0.5993 draw 267 prim 60587
  l10_r1   mean 3.2298 p99 4.538 gpu 2.8248 cpu 0.6447 draw 278 prim 62590
  p01_r1   mean 3.1658 p99 4.015 gpu 2.7798 cpu 0.5937 draw 265 prim 60605
  KEY FINDING r1: hiding ALL nine drawn parts (none) does not lower p99 (4.393) nor GPU; configs WITHOUT the
  FLOW effects built (l9 4.039, p01 4.015) have the low p99. => drawing (GPU) of Phase 02 items ~0; the p99 excess
  at the proxy comes with the CPU-side work (effects simulated + buffers handed over, HUD feedback fed, markers):
  hypothesis = CPU frames above the GPU frame time (~3.16 ms; 2 frames in flight) set the tail. Check with raw
  samples (tail frames: is their GPU time normal?). Next fix candidates: CPU cost of RacerEffects show_frame
  (model advance + write_instances + multimesh.buffer) and HUD feedback/markers per frame (scale-1 layers_10 -
  layers_9 = +0.333 ms mean frame in c2).
- Round 1 fully LOGGED. ROUND 2 DONE + LOGGED (reverse order; p99: p01 4.015, l10 4.292, l9 3.967, none 4.234,
  cam 4.454, panel 4.266, hudfb 4.390, fx 4.423, all 4.544; GPU drifts up 2.7229 -> 2.8601 within the round).
  Same pattern: only l9/p01 (no FLOW effects built) have p99 ~4.0; hiding the drawn parts changes nothing.
- SESSION 1 STOPPED BY THE SUPERVISOR (owner stop) during round 3. Round 3 DONE + LOGGED: all_r3 (p99 4.402,
  gpu 2.8309, mean 3.2997, cpu 0.597), fx_r3 (4.157, 2.8538, 3.3305, 0.5608), hudfb_r3 (4.141, 2.894, 3.3723,
  0.5778). GPU keeps rising (thermal/clock drift?); when GPU rises, frame mean rises and the p99 tail shrinks
  (CPU spikes hidden under a longer GPU frame) -> supports the CPU-spike hypothesis.
- EXACT NEXT ACTION (session 2): run round 3 remainder in this order: panel, cam, none, l9, l10, p01 (labels
  gpu02_<cfg>_r3; same commands as r1 with _r3), log them in EV/COMMANDS.md after the round-3 block; then copy
  the 28 files builds/diag_gpu02/results/diag_gpu02/*.json -> EV/diag_gpu02/ (Read+Write tool script, `cp` is
  denied; adapt EVF1/copy_exported_results.gd into EV), then EV/analyze_diag.gd (headless editor:
  `tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/analyze_diag.gd`);
  then copy the files to EV/diag_gpu02/ (write EV/copy_diag.gd or adapt EVF1 copy_exported_results.gd: Read+Write
  copy, `cp` is denied), write EV/analyze_diag.gd (per config medians of mean/p99/gpu mean/cpu; paired
  differences per round vs `all`; from raw samples: frame-time vs gpu-time correlation at lags 0..3, share of
  frames > 4.165 ms with high GPU time), log everything in EV/COMMANDS.md, then decide the optimisation.
- Drift idea for the rule R22 (write BEFORE judged runs): interleave/alternate, more warm runs for close points.

## Session 2
- Round 3 remainder DONE + LOGGED (EV/COMMANDS.md section 3): panel 3.856 (gpu 2.6839 cpu 0.5002), cam 3.874,
  none 3.891, l9 3.902, l10 3.919, p01 3.909 (cpu 0.47-0.51). SESSION EFFECT: today every config ~3.86-3.92 p99,
  session 1 0.59-0.65 cpu and 4.0-4.5 p99. Machine state > item differences. 31 diag files now.
- (28 files, not 31: warmup + 27.) EV/copy_results.gd written + run (`-- --only=diag_gpu02`): 28 copied identical
  (sources also prepared: diag_gpu02b, perf_phase02_fix3(+_debug) -> bench3/captures3/bench3_debug/preflight3).
- EV/analyze_diag.gd written + run (full + `-- --snapshots-only`). FINDINGS (NOT yet logged in COMMANDS.md):
  tail frames (>4.165) have frame excess ~+1.4 ms but GPU excess ~0 at every lag -3..3, render-CPU excess +0.3 at
  lag +1 -> tail = main-thread spikes, NOT GPU. Share >4.165: session 1 FLOW configs 1.1-2.2 %, l9/p01 0.5-0.7 %;
  session 2 all 0.08-0.21 %. Monitor snapshots (every 0.25 s) are NOT the cause (0-5 of ~63 slowest frames).
  Per-config GPU differences vs `all` in same round: +-0.03..0.06 ms noise (drift) -> GPU cost of items ~0.
- IN PROGRESS (code, harness additions, NOT yet parsed/tested): `--part-costs` (BenchArgs.PART_COSTS, part_costs)
  and `--phase02-toggle=<csv>` (PHASE02_TOGGLE_PARTS = 8 drawn parts, no camera; overlap with --phase02-off
  refused) in bench_args.gd (_read_part_diagnostics), benchmark.gd (refusal msg for greybox, pass to stress,
  context part_costs / phase02_toggle), bench_stress_corridor.gd (vars, pass, set_interval -> reserve_part_costs,
  extra_record part_costs / phase02_toggle), bench_stress_actors.gd (PART_NAMES 11, TOGGLE_BLOCK_FRAMES 64,
  _part_start/_part_mark in advance_to/_show, part_costs_record, collect_phase02_toggle, _toggle_at,
  phase02_toggle_record, end_measure restores). Remove unused `by_known` in part_costs_record.
- DONE (session 2, at the 66 % checkpoint): code above parses (`tools/dev/import` exit 0, no error line); tests
  added in tests/benchmark/test_bench_flow_corridor.gd (args checks for --part-costs/--phase02-toggle; toggle_at
  (public) + part_costs_record on the built corridor); `run_tests -- --filter=tests/benchmark/test_bench_flow_corridor`
  exit 0 5 tests failed=0 suite 513 ms; `run_tests -- --filter=tests/hygiene` first exit 1 (7 lines >100 cols, 5 of
  them from session 1), fixed, rerun exit 0. builds/diag_gpu02b/README.txt + export (A-042 engine cmd
  `tools/dev/godot --headless --export-release "Windows Desktop" builds/diag_gpu02b/diag_gpu02b.exe`, 88.8 KB output
  persisted outside repo). Runs DONE (not logged): gpu02b_all_pc (p99 3.891 gpu 2.6763 cpu 0.5172), gpu02b_l9_pc
  (`--flow-fx=off --audio=off`; 3.869, 2.6832, 0.4731), gpu02b_p01_pc (stress_representative; 3.897, 2.7027, 0.4812);
  form = session-1 diag form with exe builds/diag_gpu02b/diag_gpu02b.exe, label gpu02b_<cfg>_pc,
  `--out=results/diag_gpu02b/gpu02b_<cfg>_pc.json --raw-samples --part-costs`. part_costs record at json line
  19921 (all), 19614 (l9), 19488 (p01) of builds/diag_gpu02b/results/diag_gpu02b/.
## SESSION 3 PROGRESS (read first)
- DONE + LOGGED (COMMANDS.md 4.5 rest + 4.6 per-item table): toggle runs accent, flow_panel, callouts,
  boost_overlay, markers; copy (`--only=diag_gpu02b --new`: 8 copied); analysis `--toggle`. GPU cost drawn:
  sparks 0.0112, pips 0.0083, flow_panel 0.0064, others ~0 (trail, accent, callouts, boost_overlay, markers),
  all eight 0.0226. Criterion "GPU time per item tabulated" = COMMANDS.md 4.6 (also goes into entry 3 addendum).
- NEXT: optimise main-thread cost (flow_effects 172.8 us, markers 47.4 us): see plan (2) below.
- DONE (not yet logged in COMMANDS.md): EV/probe_parts.gd (rendered, editor binary; `tools/dev/capture
  res://<EV>/probe_parts.gd --disable-vsync -- --mode=<advance|write|full> --label=before_<mode>`): BEFORE the change
  full 235.1 us mean (median 203, p99 392, max 698), write 181.6 (169/282/534), advance 32.5 (32/53/194) for 4
  racers -> write_instances ~149 us = dominant, hand-over+pips ~53.5. EV/capture_effects.gd written + run BEFORE
  the change: `tools/dev/capture res://<EV>/capture_effects.gd --resolution 1280x720 -- --label=before` -> 4 PNGs
  EV/captures_before/frame_{400,1250,2350,3290}.png (drawn per racer [24,0,0,1,0,0,2,20,0] / [0,24,0,0,2,0,1,20,0]
  / [0,0,24,0,0,3,0,20,20] x2; EFFECTS_CAPTURE_DONE saved=4).
- DESIGN DECIDED (implementing now): instance data time-invariant (STRIDE 20 = transform 12 + colour 4 + custom 4;
  custom = (velocity, birth) for sparks, (0,0,0,birth) for streaks/bands; spark basis = scale(size) at origin;
  colour alpha 1.0 (bands 0.8)); assets/effects/racer_effect_spark.gdshader (world_vertex_coords; age/fade/
  scale/ballistic from uniform now, life, gravity) + racer_effect_fade.gdshader (alpha x fade; life); one
  ShaderMaterial of each per RacerEffects; `now` set once per frame; write pass only on birth/death/colour change
  (dirty flag + next_death), held index/birth per written position, version counters -> buffer hand-over only on
  change; pips keep StandardMaterial3D, skip unchanged colour calls; cached shown counts; spark holders
  extra_cull_margin = speed*life + 0.5*g*life^2. Then: tests (test_racer_effects.gd new contract STRIDE 20),
  probe_effects_cost.gd STRIDE -> RacerEffectsModel.STRIDE, capture `--label=after` + EV/compare_images.gd,
  probe_parts after. Markers: RaceCourse.to_world is cheap (straight corridor); look at RaceHud.show_markers /
  HudOffscreenMarkers (5 keep-out rects + UiTheme.measure per call + spread sort) next.

## SESSION 8 END STATE (READ FIRST; returned status BLOCKED, blocker.kind "deferrable", D-030)
- No game/harness/data/test/document file changed in session 8; only EV/COMMANDS.md section 9.9 (new) and this file.
- Checks on the final tree, LOGGED in COMMANDS.md 9.9: `git status --short` (same files as session 7); `tools/dev/import`
  exit 0 (no SCRIPT ERROR/Parse Error); `tools/dev/run_tests` exit 0, suites=118 tests=868 failed=0, run_msec=59653
  (< 60000); check_runs.gd exit 0 CHECK_RUNS_OK, DOCUMENT_CHECK rows_not_in_tables=0, R20 gate=blocked (R19 only;
  tables3.md rewritten at 20:35:52 UTC from the same 144 files); numstat BUDGETS 236/0, REPORT 2541/1, project files
  not listed.
- Verdict unchanged: D-029 proxy breach resolved (d1s2 median of nine 3.955 <= 4.165; bd 4); R19 item 3 breach stands
  (density_4_scale1_warm3 draw_calls.max 311 - additions 24 = 287 > 285; other warm runs 307 -> 283) -> G6 NOT PASSED,
  KI-071 OPEN deferred. Reading of tables3.md (9.9): 311 = d4_layers_9_fx 288 + FLOW-effects peak +23 (density-1
  peak; density-4 difference of medians +19) -> next fix = fewer, steadier FLOW draw calls (9 multimeshes per racer as
  3, 36 -> 12), new builds, every judged run again by R16-R22 (needs >= 3 more sessions; not within max 10).
- If a later task picks this up: start from KI-071 next-step column and COMMANDS.md 9.9; do not edit campaign-3 evidence.

## SESSION 7 END STATE (superseded by SESSION 8; returned status partial at the supervisor's 75 % notice)
- ALL DELIVERABLES WRITTEN AND LOGGED. Done in session 7: EV/budgets9_template3.md, EV/entry3_addendum_template.md,
  compose_docs.gd (addendum appended to docs/PERFORMANCE_REPORT.md, budgets section 9 replaced), check_runs.gd run 3
  CHECK_RUNS_OK + DOCUMENT_CHECK 571/571 rows_not_in_tables=0, dated 4-line note under the entry 3 heading,
  docs/KNOWN_ISSUES.md (update note, KI-071 x3 columns, KI-029, KI-043, KI-066, section H row), docs/DEVELOPMENT_STATUS.md
  row, docs/TESTING_GUIDE.md paragraph, EV/run_tests_session7.log, COMMANDS.md 9.7 + 9.8. Checks: import exit 0 (no
  error line); run_tests exit 0, 868 tests failed=0, run_msec=59945; numstat BUDGETS 236/0, REPORT 2541/1, project files
  not listed.
- VERDICT (by the written rules; do not change): R9 items 1-4 no breach (D-029 proxy breach resolved; bd 4); R19 item 3
  breach (density_4_scale1_warm3 render_counts.draw_calls.max 311 vs limit 285, additions at density 4 +24 -> 287 > 285)
  -> R20 gate=blocked -> G6 NOT PASSED.
- EXACT NEXT ACTION (session 8): (1) `git status --short` (expect the files above modified); (2) `tools/dev/import` and
  `tools/dev/run_tests` (each its own call; if run_msec >= 60000 record it in COMMANDS.md 9.9 + KI-066, do not weaken a
  test); (3) optionally `tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/check_runs.gd`
  (expect CHECK_RUNS_OK, DOCUMENT_CHECK rows_not_in_tables=0); log anything run in COMMANDS.md 9.9; (4) RETURN status
  BLOCKED, blocker.kind "deferrable" (D-030): measured 287 (after additions) vs Phase 01 limit 285 (R19 item 3; raw 311,
  additions +24; other two warm runs 307); evidence EV/tables3.md table "R19 item 3", COMMANDS.md 9.4/9.7, addendum 4.6
  and 10.2, KI-071; tried: per-item GPU isolation (all eight drawn items 0.0226 ms GPU; main thread 232 us), GPU-animated
  FLOW effects (update 235.1 -> 90.8 us), R22, full campaign 3 (144 runs); next fix: draw a racer's 9 FLOW multimeshes as
  3 (36 -> 12; steadier, lower draw-call peak), re-export, repeat by R16-R22; or the gate review decides how R19 item 3
  reads a peak-snapshot row. commit_message: "fix(perf): animate FLOW effects on the GPU and repeat the Phase 02 gate
  campaign under R22".

## SESSION 7 PROGRESS (superseded by the END STATE above)
- State verified at start (git status as in session 6; HEAD 03bc28aa10e0f529f6db56ccdad520eb70d3f15f, committed
  16:09 UTC, before the campaign window 17:23-19:52 UTC). numstat: BUDGETS 208/0, REPORT 1397/1 (the 1 = preamble
  line 9, explained in EVF1 COMMANDS.md ~1745).
- DONE: EV/budgets9_template3.md (item 1 below) + EV/entry3_addendum_template.md (item 2; checked facts against
  tables3.md). DONE + LOGGED (COMMANDS.md 9.7): compose_docs exit 0 (addendum appended, 40 tables; budgets 9
  replaced, 5 tables); check_runs.gd run 3 exit 0 CHECK_RUNS_OK, DOCUMENT_CHECK rows_not_in_tables=0 (571/571);
  numstat BUDGETS 236/0, REPORT 2536/1; project files no diff. Then a 4-line dated note under the entry 3 heading
  (hand edit; numstat now +5 lines). DONE: KNOWN_ISSUES KI-071 (3 columns), KI-029, KI-043 sentences.
- CHECKS DONE (session 7, NOT yet logged): `tools/dev/import` exit 0, no SCRIPT ERROR/Parse Error line;
  `tools/dev/run_tests` exit 0, suites=118 tests=868 failed=0, TESTS_DURATION run_msec=59945
  since_engine_start_msec=60141 (3 deliberate test `ERROR:` probe lines only). Slowest: test_recorded_scripts 5547,
  test_no_tunnelling 4911, hygiene 3049, race_determinism 2975, recovery 2910.
- DONE after the 66 % checkpoint: EV/run_tests_session7.log (excerpt, says so); KNOWN_ISSUES update-note paragraph
  + section H row; DEVELOPMENT_STATUS row (after the 2nd fix1-1 row); numstat final BUDGETS 236/0, REPORT 2541/1,
  project files not listed. NEXT: TESTING_GUIDE dated sentence (grep 59508), log COMMANDS.md 9.8 (import,
  run_tests summary, numstat, register edits), final handover, return blocked/deferrable.
- (earlier) DONE (66 % checkpoint): KI-066 sentence (cites EV/run_tests_session7.log = TO WRITE, and COMMANDS.md 5.4 line 597
  / 8.2 line 1968 / 9.8 = TO WRITE). REMAINING: EV/run_tests_session7.log (Write the full run_tests output or, if
  context is short, a log of its summary lines + say so), then: update-note paragraph after line ~209 (pattern of the fix1-1 notes; count stands: no entry
  added/closed); section H row after line 438 (`02-phase02-performance-fix1-2`, changed KI-071/029/043/066);
  DEVELOPMENT_STATUS task-log row; TESTING_GUIDE check (grep 4.221/fix2); numstat again (REPORT expect 2541/1);
  log COMMANDS.md 9.8 (import + run_tests outputs + numstat); return blocked/deferrable.

## SESSION 6 END STATE (READ THIS FIRST; status partial at the supervisor's 76 % notice)
- ALL MEASUREMENTS DONE + LOGGED (COMMANDS.md 7.5-7.8: block 3, verdicts, races_d4, step cost, copy, index).
- TOOLS + TABLES + PHASE 02 FILE + COMPARISONS DONE + LOGGED (COMMANDS.md 9.1-9.6): make_tools3.gd/tools3_edits.txt ->
  EV/check_runs.gd, compose_docs.gd, compare_batch.gd; check_runs.gd run 2 = CHECK_RUNS_OK (tables3.md written;
  DOCUMENT_CHECK skipped: no addendum yet); compare_batch exit 0 (47 runs, compare_results3.log); 3 direct runs.
- VERDICT (by the written rules; do NOT change): R9 items 1-4 no breach (close points inside by median of nine:
  d0p5s2 3.920, d1s2 3.955, d2s2 4.015, d4s2 4.091; bd = 4) -> the GPU-proxy breach (D-029, R9.3) is RESOLVED.
  BUT R19 item 3: density_4_scale1_warm3 render_counts.draw_calls.max 311 vs limit 285, additions +24 (race +2,
  fx +19, cues 0, HUD +3) -> 287 > 285 NOT accounted -> R20 gate=blocked (R19 only). (Campaign 1 had an R19 breach
  too: frame_time_ms.p99 of d4s1.) => G6 NOT PASSED; final status = blocked, blocker.kind deferrable (D-030):
  measured 287 vs 285 (rest after additions), evidence tables3.md "R19 item 3" table + COMMANDS.md 9.4; next fix =
  lower the draw-call peak of the FLOW items at density 4 (e.g. merge the 9 multimeshes per racer: 3 spark tiers
  into one multimesh with per-instance colour, 4 pips into one, trail+band into one -> 36 -> 12 draw calls) and
  measure again by R16-R22; or an owner decision on how R19 judges a max-snapshot row (differences of medians of
  maxima do not add up for peaks).
- Phase 02 file re-derived (distinct_materials 36 -> 24 x2, source text campaign 3 / bd 4 / fix3) +
  tests/benchmark/test_bench_budget_phase02.gd text checks ("budget density 4", "builds/perf_phase02_fix3"):
  TESTED: `tools/dev/run_tests -- --filter=tests/benchmark/test_bench_budget_phase02` exit 0, tests=2 failed=0
  (run_msec=6476). Not yet logged in COMMANDS.md (log it in 9.8 with import + full run_tests).
- REMAINING (session 7), in order:
  1. EV/budgets9_template3.md (adapt EVF1 budgets9_template2.md, 145 lines, read in session 6: change EV ->
     fix1-2, tables2 -> tables3, R21 -> R22, build fix3, bd 4 (9.3: d4s2 4.091 inside by median of nine; d8s2
     4.245 outside), R6 1.432 (bound 1.542; reserve 2.733 = 4.165 - 1.432), 9.4 runs d4s1/d4s2 warm1-3 + races_d4
     (+ extra warm4-9 beside), distinct materials 24, voices 5 (20 s: 4, races: 5), 9.6/9.7: gate NOT passed by
     R19 (one row of density_4_scale1_warm3, 2 draw calls), 9.8 add the second repair campaign as superseded (bd
     0.5, R6 1.579, d1s2 4.221, materials 36). Table titles must equal tables3.md `## ` headings exactly (Grep
     `^## ` in tables3.md; e.g. R18 title now ends "budget density 4").
  2. EV/entry3_addendum_template.md: starts `# Entry 3 addendum (2026-12-26): ...`; sections mirror entry 3; every
     table via `{{TABLE <exact heading>}}`; non-tables3 data (COMMANDS.md 4.6 per-item GPU costs: sparks 0.0112,
     pips 0.0083, flow_panel 0.0064 ms, others ~0, all eight 0.0226; main thread flow_effects 172.8 us -> probe
     235.1 -> 90.8 us; captures before/after 0/1/0/4 px) as LISTS only; scope (prototype corridor, reference PC,
     exported release build; lower-spec/midrange unverified EXT1 KI-003 KI-004; no target claim); G6 not passed.
  3. `tools/dev/godot --headless -s res://<EV>/compose_docs.gd`; then check_runs.gd again (DOCUMENT_CHECK rows_not_in
     tables=0, CHECK_RUNS_OK); log COMMANDS.md 9.7.
  4. docs/KNOWN_ISSUES.md KI-071 (update: R9.3 resolved in campaign 3; R19 draw_calls.max open; OPEN deferred),
     docs/DEVELOPMENT_STATUS.md (task log row), docs/TESTING_GUIDE.md if it cites numbers, BENCHMARKING (16.14 done).
  5. `tools/dev/import`; full `tools/dev/run_tests` (run_msec must be < 60000; was 60059 in session 5);
     `git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md docs/PERFORMANCE_REPORT.md project.godot
     export_presets.cfg`; log 9.8; return blocked/deferrable.

## SESSION 6 STATE (superseded by the END STATE above)
- BLOCK 3 DONE + LOGGED (COMMANDS.md 7.5.1-7.5.4; 12 runs valid). Verdicts LOGGED (7.5.5): medians of nine
  d0p5s2 3.920, d1s2 3.955, d2s2 4.015, d4s2 4.091 -> all inside; bd = 4 (d8s2 outside by 3 warm runs).
- 7.6 races_d4: cold1, warm1, warm2, warm3 ALL DONE + LOGGED (max 35.693 / 55.143 / 31.998 / 65.325; hitch50 0/1/0/1).
  ALL RENDERED RUNS OF CAMPAIGN 3 DONE.
- 7.7 step cost DONE + LOGGED (step_cost3.log; four_flow 162.69/154.97 us). 7.8 copy DONE + LOGGED (140 files in
  bench3: copied 16, unchanged 124) + index bench3 (140 valid, 29 warm cfgs) + bench3_debug (4) DONE + LOGGED.
- DONE (session 6, NOT yet logged in COMMANDS.md): EV/tools3_edits.txt (edit list) + EV/make_tools3.gd (generator)
  -> `tools/dev/godot --headless -s res://<EV>/make_tools3.gd` exit 0: TOOLS3_WRITTEN check_runs.gd (1928 lines,
  sha 48895e4fc260d6df), compose_docs.gd (100, eebff49145d10c61), compare_batch.gd (101, 7f6891b6081f1e81); 48
  edits ok (first run exit 1: edit 30 found=0 (tab indent), fixed by dropping the leading tabs of its OLD text).
  New in check_runs.gd: CLOSE_POINTS/EXTRA_KINDS/BLOCK1_WARM, _kinds/_block1/_extra/_check_close_points
  (DECISION R22 lines), R18 from block-1 runs + _v2_extra column, SWEEP [0.5..8], RACES_BD 4, ACCOUNTED +d4s1,
  ENTRY2_PAIRS + all sweep pairs, ENTRY_HEADING "# Entry 3 addendum", LOG_SECTION "## 7. ", bench3, tables3.md.
  compose_docs: JOBS = report "# Entry 3 addendum" <- EV/entry3_addendum_template.md (TO WRITE), budgets "## 9." <-
  EV/budgets9_template3.md (TO WRITE; adapt EVF1 budgets9_template2.md: bd 4, fix3, R22, superseded campaign 2 =
  bd 0.5 / d1s2 4.221). compare_batch: R12(b) +density_4_scale1/_scale2 (all warm runs incl. warm4-9), R12(d)
  baseline, d4s1, d4s2, races, races_d4; log compare_results3.log.
- DECISION: entry 3 is NOT rewritten; a dated "# Entry 3 addendum (2026-12-26): ..." is appended by compose_docs
  (allowed by the task). Tables in it = tables of tables3.md only; other data (COMMANDS.md 4.6 per-item GPU
  costs, probe costs) as LISTS (the document check fails on any `| ` row not in tables3.md).
- NEXT (exact): (1) `tools/dev/godot --headless --check-only -s res://<EV>/check_runs.gd`; (2) run check_runs.gd
  (expect exit 1 only from DOCUMENT_CHECK skipped/rows; read DECISION/BUDGET_V2/PHASE02_FILE_CHECK lines; tables3.md
  written only if no other problem); (3) log COMMANDS.md new `## 9. Session 6: tables, comparisons, documents`
  (AFTER section 8; section 7 pairing unaffected); (4) Phase 02 file: if PHASE02_FILE_CHECK equal, update only
  its `source`/`note` text to campaign 3 (bd 4, fix3) + tests/benchmark/test_bench_budget_phase02.gd text checks;
  (5) compare_batch.gd + 3 direct compare runs (entry 2 baseline_warm2 vs bench3 baseline_warm2; Phase 01 file on
  bench3/baseline_warm2; Phase 02 file on bench3/races_d4_warm1); (6) templates + compose_docs; (7) check_runs.gd
  again -> CHECK_RUNS_OK; (8) KNOWN_ISSUES KI-071 (+KI-029), DEVELOPMENT_STATUS, TESTING_GUIDE; import; full
  run_tests (run_msec was 60059 > 60000: may need a test shortening); git diff checks; verdict R20/R22 item 9.

## SESSION 5 END STATE (supersedes the session-5 progress list below)
- Session 5 returned status PARTIAL at the supervisor's 65 % notice: block 3 must open a later session (R22 item 6)
  and every remaining step depends on it. Do NOT re-run anything of blocks 1/2/races (R22: no run repeated).
- TREE FROZEN since the export of perf_phase02_fix3(+_debug) at 19:21 (session 4): no harness/game/data/test change.
  Changed in session 5 (docs/evidence only): EV/COMMANDS.md (7.1.7-7.1.27, 7.2, 7.3, 7.4, 8.1), docs/BENCHMARKING.md
  section 16.14 (new, additions only), this handover, EV/probe/probe_default3.json, EV/bench3 (124), EV/bench3_debug
  (4), EV/captures3 (baseline.png).
- RUNS DONE + LOGGED: block 1 complete (27 configs x cold1+warm1-3), block 2 complete (warm4-6 of the 4 close
  points), races + races_debug (cold1+warm1-3 each, 330 s). Copies done + verified (COMMANDS.md 7.4).
- WARM p99 (block 1 | block 2): baseline 3.095 2.974 2.995 (med 2.995); p01_composition 2.586 2.676 2.635;
  d0p5s2 3.920 3.910 3.996 | 3.941 3.929 3.998; d1s2 3.951 3.970 3.979 | 4.122 4.070 3.955; d2s2 3.996 4.015 4.046
  | 4.046 3.998 4.054; d4s2 4.091 4.144 4.031 | 4.058 4.092 4.320; d8s2 4.236 4.245 4.267 (OUTSIDE, sweep end);
  d0p5s1 3.037 3.056 3.120; d2s1 3.054 3.243 3.015; d4s1 3.108 3.067 3.058; d8s1 3.118 3.058 3.007.
  Close points (R22 item 6): d1s2, d0p5s2, d2s2, d4s2. Each already has >= 5 of 6 values <= 4.165, so the median of
  nine cannot exceed 4.165 whatever block 3 gives; block 3 is still run (R22: no run dropped). Expected bd = 4.
- CHECKS (session 5, logged COMMANDS.md 8.2): `tools/dev/import` exit 0 no error line; `tools/dev/run_tests` exit 0,
  868 tests failed=0, BUT run_msec=60059 (> 60000 by 59 ms; session 4 same tree 59943). OPEN: re-run in session 6
  after block 3/races_d4; if still >= 60000, shorten the default run WITHOUT weakening a test (in-scope suites:
  tests/race/test_recorded_scripts.gd 5458 ms, test_race_determinism 2898, test_race_simulation 2087,
  test_race_progress 2076; tests/benchmark/test_bench_flow_corridor 388). A test change after block 3 does not touch
  the harness/game/data (freeze of R22 item 2 unaffected), but say so in the log.
- SESSION 6 EXACT NEXT ACTIONS (in this order):
  1. COMMANDS.md: insert `### 7.5 Block 3 (R22 item 6), session 6` BEFORE the line `## 8. Checks outside the
     measured runs` (section 7 must hold every run; section 8 holds no paired line). Run warm7, warm8, warm9 of
     density_1_scale2, then density_0p5_scale2, density_2_scale2, density_4_scale2 (same order as block 2). Command
     = `tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --
     --run=benchmark --preset=stress_flow [--density=<d>] --render-scale=2.0 --quality=high --seed=20261222
     --warmup=5 --duration=20 --run-kind=warm --label=<cfg>_warm<N> --out=results/<cfg>_warm<N>.json` (no
     --density for d1s2; d=0.5/2/4). Log each point as `#### 7.5.<n>` with `$ cmd` + ``` BENCH_RESULT ``` blocks.
  2. Verdicts (median of 9 each) + bd (R7: highest density with it and all lower points inside at both scales).
  3. `### 7.6 races_d<bd>`: cold1 (+ --clear-shader-cache) + warm1-3, `--preset=stress_flow --density=<bd>
     --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=<cold|warm> --label=races_d<bd>_<kind>
     --out=results/races_d<bd>_<kind>.json` (timeout 600000).
  4. `### 7.7` step cost: Grep EVF1 COMMANDS.md for `step_cost2.log` to get the exact command; use
     `--out=<EV>/step_cost3.log`.
  5. `copy_results.gd -- --only=bench3 --new` (log 7.8).
  6. Tables: adapt EVF1 check_runs.gd (plan in PREP below), compose_docs.gd, compare_batch.gd into EV; tables3.md;
     compare tool batch + direct runs vs entry 2 and the Phase 01 file; entry 3 addendum (incl. COMMANDS.md 4.6
     per-item GPU table, section 5 costs); PERFORMANCE_BUDGETS section 9 per R18; KNOWN_ISSUES KI-071;
     DEVELOPMENT_STATUS; TESTING_GUIDE; log 8.2 documents; `tools/dev/import`; full `tools/dev/run_tests`
     (run_msec < 60000; was 59943); verdict by R20 (read R20 in EVF1 COMMANDS.md section 3) + R22 item 9.

## SESSION 5 PROGRESS (superseded by the END STATE above; kept for detail)
- 7.1.7 layers_5_train .. 7.1.12 layers_10_flow_fx DONE + LOGGED (l10 warm p99 3.051/3.002/3.199).
- 7.1.13 quality_medium, 7.1.14 quality_low, 7.1.15 res_720p DONE + LOGGED.
- 7.1.16 density_1_scale2 DONE + LOGGED: warm p99 3.951/3.970/3.979, median 3.970 -> CLOSE (block 2 + block 3).
  7.1.17 density_0p5_scale2 DONE + LOGGED: 3.920/3.910/3.996 median 3.920 -> CLOSE.
  7.1.18 density_2_scale2 DONE + LOGGED: 3.996/4.015/4.046 median 4.015 -> CLOSE.
  CLOSE LIST so far: density_1_scale2, density_0p5_scale2, density_2_scale2. (baseline 2.995, p01 2.635: not close.)
  7.1.19 density_4_scale2 DONE + LOGGED: 4.091/4.144/4.031 median 4.091 -> CLOSE.
  CLOSE LIST: density_1_scale2, density_0p5_scale2, density_2_scale2, density_4_scale2.
  7.1.20 density_8_scale2 DONE + LOGGED: 4.236/4.245/4.267 median 4.245 -> OUTSIDE, not close: scale-2 sweep ENDS.
  7.1.21 density_0p5_scale1 (3.037/3.056/3.12) + 7.1.22 density_2_scale1 (3.054/3.243/3.015) DONE + LOGGED, not close.
  7.1.23 density_4_scale1 + 7.1.24 density_8_scale1 DONE + LOGGED (all inside, none close).
  7.1.25 d4_p01_composition, 7.1.26 d4_layers_9_fx, 7.1.27 d4_layers_10_flow_fx DONE + LOGGED. BLOCK 1 COMPLETE.
  7.2 BLOCK 2 header + order written (d1s2 warm4-6, d0p5s2 warm4-6, d2s2 warm4-6, d4s2 warm4-6; label
  <cfg>_warm<N>, out results/<label>.json, same command as the block-1 warm runs). Then races (7.3), races_debug.
  7.2.1 d1s2 warm4-6 DONE + LOGGED (4.122/4.07/3.955); 7.2.2 d0p5s2 warm4-6 DONE + LOGGED (3.941/3.929/3.998).
  7.2.3 d2s2 warm4-6 DONE + LOGGED (4.046/3.998/4.054); 7.2.4 d4s2 warm4-6 DONE + LOGGED (4.058/4.092/4.32).
  BLOCK 2 COMPLETE (session 5). 7.3.1 races_cold1 DONE + LOGGED (max 78.406, hitch50=1: check per-race starts in
  the file later). races_warm1..3 DONE + LOGGED (7.3.1 complete). 7.3.2 header written. NEXT = races_debug_cold1:
  `tools/dev/run_build builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe --resolution 1920x1080
  --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222
  --warmup=0 --duration=330 --run-kind=cold --label=races_debug_cold1 --out=results/races_debug_cold1.json`
  (timeout 600000), then races_debug_warm1..3 (no --clear-shader-cache, --run-kind=warm).
  races_debug_cold1, warm1..3 DONE + LOGGED. ALL SESSION-5 RUNS DONE (block 1, block 2, races, races_debug).
- COPIES DONE + LOGGED (COMMANDS.md 7.4): bench3 124 files (verified `--new`: unchanged=124), bench3_debug 4,
  captures3 1. After block 3 + races_d4: `copy_results.gd -- --only=bench3 --new`.
- DONE + LOGGED (COMMANDS.md new section 8.1 = checks outside the runs): Phase 00 probe_default3 hash d95c160cd165
  (json line 326), not_built x4. Section 8 comes AFTER section 7: block 3 etc. go into section 7 (insert before
  "## 8.").
- DONE (session 5): docs/BENCHMARKING.md section 16.14 written (the three diagnostics; additions only). Not yet
  logged in COMMANDS.md (log as 8.2 "documents" when the other docs are done).
- PREP (session 5, after the runs): Phase 00 probe form (EVF1 line 1525): `tools/dev/godot --headless
  res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1 --label=probe_default3
  --out=res://<EV>/probe/probe_default3.json` -> check `"hash": "d95c160cd165...` (Grep the json) + not_built lines.
  check_runs.gd adaptation (EVF1 1846 lines; constants lines 20-130): EV, STEP_LOG step_cost3.log, BENCH bench3,
  BENCH_DEBUG bench3_debug, LOG_SECTION "## 7. ", TABLES tables3.md, RELEASE/DEBUG_BUILD fix3, RACES_BD 4.0, SWEEP
  [0.5,1,2,4,8], DENSITY_HASHES (+2: bd729efc1507, 4: ac8c13d58936, 8: fcabf82d8622; 0.5: 1d31deb282f3, 1:
  9ce9234277b4), KINDS + warm4..9 for close points (R22), _decide/_sweep_end (R22 verdict = median of 9),
  ENTRY/SECTION headings for the addendum. Plan: an EV script that rewrites the EVF1 text by replacements +
  hand edits of _decide/_sweep_end/_read_run (Read those functions only: lines 375-420, 694-800).
- SESSION 6 MUST START WITH BLOCK 3 (section 7.5 of COMMANDS.md, header to write): warm7..9 of density_1_scale2,
  density_0p5_scale2, density_2_scale2, density_4_scale2 (same order as block 2; same commands with labels
  <cfg>_warm7..9). Note: with 6 runs each, all four already have >= 5 values <= 4.165 (d4s2: 4.031 4.058 4.091
  4.092 4.144 4.320) so the median of nine cannot exceed 4.165 - but block 3 must still run (R22: no run dropped).
  Then bd = 4 (scale 2: 0.5-4 inside, 8 outside; scale 1: 0.5-8 inside) -> races_d4 (`--density=4`, label
  races_d4_cold1/warm1..3, 330 s), then step cost (EVF1 13.2 form, `--out=<EV>/step_cost3.log`). Earlier note: (form EVF1 line 2666:
  `--preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_cold1
  --out=results/races_cold1.json` + --clear-shader-cache), races_warm1..3, then races_debug (debug exe; check the
  EVF1 form: grep `label=races_debug` in EVF1 COMMANDS.md). Then END SESSION 5 work on runs; block 3 = session 6+.
  d4_layers_9_fx, d4_layers_10_flow_fx; then BLOCK 2 = warm4-6 of d1s2, d0p5s2, d2s2, d4s2 (+ any close s1 point);
  then races (330 s, cold1+warm1-3), races_debug; END SESSION (block 3 needs a later session). Each new config: run cold1 + warm1-3, then ONE
  Edit appending `#### 7.1.<n> \`<cfg>\`` after the previous block's last ``` (anchor: its warm3 `out=...json` line).
  Next: layers_6_racers (7.1.8), layers_7_simulation, layers_8_hud, layers_9_fx, layers_10_flow_fx, quality_medium,
  quality_low, res_720p, density_1_scale2, sweeps, R19, block 2, races, races_debug.

## SESSION 4 CHECKPOINT (65 %) - EXACT STATE, READ FIRST
- BUILDS EXPORTED (R22 item 2; A-042 engine cmd, `tools/dev/export` DENIED): `tools/dev/godot --headless
  --export-release "Windows Desktop" builds/perf_phase02_fix3/perf_phase02_fix3.exe` and `--export-debug ...
  builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe`, both exit 0 (88.6 KB output persisted outside the
  repo, not readable; preview: banner steam.6b1d9928d, savepack 102 steps, racer_effect_fade/spark.gdshader packed).
  ls: perf_phase02_fix3.exe 104,544,768 + .pck 2,527,000 + README.txt 586; debug .exe 98,569,728, .console.exe
  193,225, .pck 2,527,000, README 384 (all 19:21). `git diff HEAD --stat -- project.godot export_presets.cfg` empty.
  NOT YET LOGGED in EV/COMMANDS.md: write section 7.0 (READMEs, exports, ls, git diff) - FREEZE from now on: no
  change to harness/game/data files (else re-export + repeat all).
- CAMPAIGN 3 PROGRESS (all LOGGED in EV/COMMANDS.md 7.0 / 7.1.x): preflight x2 + copied (preflight3/, hash
  00ccb8d9a693900b); 7.1.1 baseline cold1 + warm1-3 (warm p99 3.095/2.974/2.995; capture results/baseline.png);
  7.1.2 p01_composition cold1 + warm1-3 (2.586/2.676/2.635); 7.1.3 layers_1_track (1.288/1.323/1.274).
  7.1.4 layers_2_facades (1.52/1.556/1.527); 7.1.5 layers_3_crowd (1.556/1.55/1.592); 7.1.6 layers_4_skyline
  (1.706/1.611/1.644). SESSION 4 ENDED HERE (supervisor 75 %, status partial; note written at the end of 7.1.6).
  NEXT (session 5, exact): `tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution
  1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow
  --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high
  --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_5_train_cold1
  --out=results/layers_5_train_cold1.json`, then warm1-3 (no --clear-shader-cache, --run-kind=warm), log as
  `#### 7.1.7 \`layers_5_train\`` after the session-4 stop note, and continue in the ORDER below. Do NOT change any
  harness/game/data file (freeze since the export at 19:21). Block 3 (close points) must run in a session later
  than the one that runs block 2.
  REMAINING AFTER BLOCK 1/2/3: copy results (copy_results.gd; check its source names for perf_phase02_fix3), adapt
  EVF1 check_runs.gd/compose_docs.gd/compare_batch.gd into EV (bench3, section 7, close points warm4-9 per R22),
  tables3.md, compare tool batch + 3 direct runs (entry 2, Phase 01 file), step_cost3.log, entry 3 addendum
  (incl. COMMANDS.md 4.6 per-item GPU table + section 5 costs), PERFORMANCE_BUDGETS section 9 (R18), BENCHMARKING
  16.14 (--phase02-off, --part-costs, --phase02-toggle: cited by code, unwritten), KNOWN_ISSUES KI-071,
  DEVELOPMENT_STATUS, TESTING_GUIDE, Phase 00 composition hash probe (d95c160cd165), import, full run_tests
  (run_msec was 59943: thin margin), then verdict by R20/R22 (if not passed: blocked, kind deferrable, D-030).
  Optional diagnostics after all judged runs: --part-costs d1s2 runs on fix3 (labels diag_*, out results/diag/).
  Earlier diag:
  on in the ORDER below; log each config as `#### 7.1.<n> \`<cfg>\`` with `$ cmd` + ``` BENCH_RESULT ``` blocks.
  Files are NOT yet copied to bench3/ (do it at the end: `copy_results.gd -- --only=perf_phase02_fix3` (check the
  script's source names first: it prepared perf_phase02_fix3(+_debug) -> bench3/bench3_debug/captures3)).
- RUN FORM: `tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080
  --disable-vsync [--clear-shader-cache (cold only)] -- --run=benchmark <ARGS> --quality=high --seed=20261222
  --warmup=5 --duration=20 --run-kind=<cold|warm> --label=<cfg>_<cold1|warmN> --out=results/<label>.json`
  (baseline_warm3 adds ` --capture=results/baseline.png`; res_720p engine `--resolution 1280x720`; quality_medium/
  low replace --quality=high; races*: `--warmup=0 --duration=330`). Preflight: `... -- --run=benchmark
  --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm
  --label=preflight_release --out=results/preflight/preflight_release.json` (debug exe: preflight_debug). Log
  preflight lines as `PREFLIGHT_RESULT (printed as BENCH_RESULT)`; copy `copy_results.gd -- --only=preflight3`.
- <ARGS> per cfg: baseline `--preset=stress_flow`; p01_composition `--preset=stress_representative`; layers_1_track
  `--preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off`; layers_2_facades
  (track,facades), layers_3_crowd (+crowd), layers_4_skyline (+skyline), layers_5_train (+train), layers_6_racers
  (+racers), all with those four offs; layers_7_simulation `--layers=track,facades,crowd,skyline,train,racers
  --hud=off --flow-fx=off --audio=off`; layers_8_hud `--layers=<same> --flow-fx=off --audio=off`; layers_9_fx
  `--preset=stress_flow --flow-fx=off --audio=off`; layers_10_flow_fx `--preset=stress_flow --audio=off`;
  quality_medium/low `--preset=stress_flow`; res_720p `--preset=stress_flow`; density_1_scale2 `--preset=stress_flow
  --render-scale=2.0`; density_<d>_scale2 `--preset=stress_flow --density=<d> --render-scale=2.0` (label 0p5 for 0.5);
  density_<d>_scale1 `--preset=stress_flow --density=<d>`; d4_p01_composition `--preset=stress_representative
  --density=4`; d4_layers_9_fx `--preset=stress_flow --density=4 --flow-fx=off --audio=off`; d4_layers_10_flow_fx
  `--preset=stress_flow --density=4 --audio=off`; races `--preset=stress_flow` (330 s); races_d<bd> `--density=<bd>`;
  races_debug = races on the debug exe.
- ORDER (R16 item 5 + R22): preflight x2; baseline, p01_composition, layers_1..10, quality_medium, quality_low,
  res_720p, density_1_scale2; sweep 2.0: d0.5s2, d2s2, d4s2, (d8s2 ... while inside or close, R22 item 7); sweep
  1.0: d0.5s1, d2s1, d4s1 (up to last scale-2 density; stop at own first outside); R19: d4_p01_composition,
  d4_layers_9_fx, d4_layers_10_flow_fx; BLOCK 2 (close points: warm4-6); races, races_debug; END SESSION;
  later session: BLOCK 3 (warm7-9), decide bd, races_d<bd>, step cost (`--out=<EV>/step_cost3.log`, form EVF1 13.2).
  Each cfg: cold1 then warm1..3. Close = block-1 median warm p99 in [3.669, 4.661] for baseline, p01_composition,
  sweep points density <= 4.

## SESSION 4 (read first)
- `tools/dev/import` exit 0 at start (tree of session 3 parses).
- FAST PATH DONE (racer_effects_model.gd): _spark_born/_trail_born/_accent_born (append while size < cap),
  _spark_full_tier/_trail_full/_accent_full (set by the full pass; cleared in _clear_pools and on colour
  change), _write_born_sparks / _write_born_flat (born slots alone at position = slot; oldest = _spark_next /
  _trail_next / _accent_next), helpers _put_spark / _put_flat, liveness inlined in the passes, counter
  get_born_writes(). New test test_full_rings_write_the_born_particles_alone_with_the_data_of_the_whole_pass
  (tests/racers/test_racer_effects.gd). import exit 0; `run_tests -- --filter=test_racer_effects` exit 0,
  tests=5 failed=0, 434 ms, RACER_EFFECTS_BORN_WRITES overdrive=94 total=124. NOT yet logged in COMMANDS.md.
- DONE + LOGGED (COMMANDS.md section 5, all of sessions 3+4): probe after3 full 90.8/79/236/400, write
  48.9/38/167/340; capture after3 = after2 (0 px), before vs after3 0/1/0/4 px; markers change (scripts/ui/
  hud_offscreen_markers.gd: _half_side/_space cached in _init; race_hud.gd: kept _keep_out_panels/_keep_out);
  full run_tests exit 0, 868 tests, run_msec=59943 (before 59508; thin margin -> new test checks every 16th frame).
- DONE: `_with_alpha` (dead) removed from racer_effects.gd; import exit 0; run_tests --filter=tests/racers exit 0
  (28 tests). EV/session_spread.gd written + run: S = 0.496 ms (l10, diag_gpu02 s1 4.415 vs s2 3.919).
- R22 WRITTEN (EV/COMMANDS.md section 6.2) BEFORE any campaign-3 export/run. Summary: builds perf_phase02_fix3 (+
  _debug), folders bench3/bench3_debug/preflight3/captures3, log = section 7 of EV/COMMANDS.md; close point = a
  point of R9 items 1-3 (baseline, p01_composition, sweep points density <= 4, both scales) whose block-1 median
  warm p99 is in [3.669, 4.661]; close -> +3 warm (block 2, right after the R19 configs) +3 warm (block 3, start of
  a LATER worker session), labels <cfg>_warm4..9, verdict = median of 9 <= 4.165. Block-1 sweep continues past a
  close point; ends at first point outside & not close (above density 4: R7 as is) or density 64. races and
  races_debug after block 2; races_d<bd> + step cost (step_cost3.log) after block 3 (later session).
  The diag_gpu02c feasibility build was DROPPED (not needed; part costs can be run on fix3 after the judged runs as
  diagnostics, labels diag_*, out results/diag/...).
- NEXT (exact): write builds/perf_phase02_fix3/README.txt + builds/perf_phase02_fix3_debug/README.txt (form of
  builds/perf_phase02_fix2/README.txt); try `tools/dev/export release "Windows Desktop" perf_phase02_fix3`; if denied
  A-042: `tools/dev/godot --headless --export-release "Windows Desktop" builds/perf_phase02_fix3/perf_phase02_fix3.exe`
  and `--export-debug ... builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe`; `ls -la` both; `git diff HEAD
  --stat -- project.godot export_presets.cfg`; preflight (EVF1 13.0 form, label preflight_release/_debug,
  out results/preflight/...), copy `copy_results.gd -- --only=preflight3`; then block 1 in R16 item 5 order: run
  form = EVF1 section 13.1 (read EVF1 COMMANDS.md ~line 2078-2200 for the exact commands per config).

## SESSION 3 END STATE (supervisor 75 %; status partial) - READ THIS FIRST IN SESSION 4
- TREE STATE: GPU-animated FLOW effects DONE + TESTED (code below, "65 % checkpoint" list, plus the reference-
  age fix): `tools/dev/import` exit 0 no error line (before the reference-age edit; re-run first thing);
  `run_tests -- --filter=test_racer_effects` exit 0 4 tests failed=0 (381 ms, last run on the final tree);
  `run_tests -- --filter=tests/benchmark/test_bench_flow_corridor` exit 0 5 tests failed=0 (471 ms; before the
  reference-age edit -> re-run). FULL `tools/dev/run_tests` NOT run since session 2's harness change (60 s limit!).
- Captures: before vs after2 = 0/1/0/4 differing pixels at frames 400/1250/2350/3290 (EV/captures_before,
  captures_after (first version, 1477/1549 px = spark sort order), captures_after2, captures_diff = before vs
  after2). probe_parts after (editor binary, 4 racers): full 115.9 us mean (median 79, p99 335, max 533),
  write 71.4 (37/282/484), advance 32.8 (31/62/126). BEFORE: 235.1 (203/392/698), 181.6, 32.5.
  NOTHING of session 3 after COMMANDS.md 4.6 is logged yet: log as COMMANDS.md section 5 (probe_parts before/
  after with the 6 commands + PARTS_COST lines, capture before/after/after2 + EFFECTS_CAPTURE_DONE, compare_images
  x2 outputs (IMAGE_DIFF lines above), code change list, test runs).
- FINDING driving the next step: p99 barely fell (392 -> 335): the four racers' clocks run on the same race time,
  so their write passes (O(cap) loop each) coincide in birth frames (~1 in 4.5 frames for sparks at 100 Hz).
  NEXT CODE STEP = fast path, O(births) at full rings (reverted half-done attempt, tree clean): per pool track
  born slots since the last write (_spark_born/_trail_born/_accent_born, appended in _emit_sparks/_emit_trail,
  cleared in every write and in _clear_pools; overflow > cap -> full pass) and `full` (written total == ring cap
  at the last full pass; sparks also `_spark_single_tier`, -1 if mixed). Fast path when full (and single tier
  for sparks), now < next_change, every born slot alive and (sparks) of that tier: write each born slot at
  position = slot (held_index already = slot; set held_birth), bump the version, next_change = birth[_next] +
  life - DEATH_EARLY_SECONDS (oldest = slot `_next`). Else the full pass (which sets full / single tier).
  Also inline the liveness predicate instead of `_fade()` calls in the passes (identical predicate:
  birth != NO_TIME and birth <= now and 1 - (now - birth)/life > 0). Then: tests (add one: at full rings a
  birth frame rewrites only the born instances = held data elsewhere unchanged), probe_parts after3, capture
  after3 + compare (expect identical to after2), then markers (RaceHud.show_markers rebuilds 5 keep-out rects
  per frame; HudOffscreenMarkers.keep_clear calls UiTheme.measure twice per call) - measure, optimise if cheap.
- THEN: feasibility diag build (A-042 engine cmd, builds/diag_gpu02c) + d1s2 part-cost run + 3 warm d1s2 runs;
  R22 in COMMANDS.md BEFORE the campaign-3 export (3 warm runs per judged point as R4; a point whose median warm
  p99 lies within S of 4.165 ms gets 6 more warm runs in two later blocks (one after all other runs, one in a
  later worker session), verdict = median of all its warm p99; S = largest between-session difference of the
  median warm p99 of one config on one build measured before the rule (diag_gpu02 s1 vs s2, e.g. l10 ~0.5 ms):
  compute S with a logged script first); campaign 3 (perf_phase02_fix3 + _debug; every run of R16-R21; copy
  EVF1 check_runs/compose_docs/compare_batch into EV and adapt); BENCHMARKING 16.14 (--phase02-off,
  --part-costs, --phase02-toggle: code cites it, still unwritten); entry 3 addendum; KNOWN_ISSUES KI-071;
  DEVELOPMENT_STATUS; TESTING_GUIDE; import; full run_tests (<60 s).

## SESSION 3 STATE AT THE 65 % CHECKPOINT
- CODE WRITTEN, NOT YET PARSED/RUN (verify with `tools/dev/import` first):
  assets/effects/racer_effect_spark.gdshader + racer_effect_fade.gdshader (new; uniforms now/life/gravity);
  scripts/racers/racer_effects_model.gd: STRIDE 20, DEATH_EARLY_SECONDS, spark held per tier, dirty flags,
  next_change, versions (get_spark_version/get_trail_version/get_accent_version), getters spark_origin/
  spark_velocity/spark_birth/trail_birth/accent_birth, incremental _write_sparks/_write_flat (custom w = birth,
  spark colour alpha 1, band alpha 0.8, spark basis = size), _emit_trail early return when first > target;
  scripts/racers/racer_effects.gd: SPARK_SHADER/FADE_SHADER preload, _spark_material/_fade_material,
  _build(), configure sets life/gravity uniforms, spark holders extra_cull_margin, pip colours set once;
  _draw_model sets `now` once + hands over only on version change (_hand_over); _draw_pips without colour calls,
  _show_pips with _pip_counts cache; _add_instances(name, mesh, count, shader_material|null) -> use_custom_data.
  CHECK in _add_instances: the rest of the function must use `material` (holder.material_override = material).
- DONE after the checkpoint: import exit 0 (no error line). Capture `--label=after` (first version) + EV/
  compare_images.gd (`tools/dev/godot --headless -s res://<EV>/compare_images.gd [-- --before=before
  --after=after2]`): frames 400 0 px, 1250 1 px, 2350 1477 px, 3290 1549 px differ = sparks of racer 3 sorted
  UNDER its accent band (AABB centre from birth places). FIX: instance origin = `spark_reference(index)` (place at
  age SPARK_REFERENCE_SHARE 0.5 x life), shader uniform `reference_age` (set in configure from
  model.get_spark_reference_age()). Capture `--label=after2` + compare before vs after2: 0 / 1 / 0 / 4 pixels
  differ (max level 214/233 = single edge pixels) -> no visible change. NOT yet logged in COMMANDS.md.
  captures_diff/diff_*.png now = before vs after2. Drawn counts identical in all captures.
- NEXT (exact order): (1) done.
  (2) tests/racers/test_racer_effects.gd: check_instance_data -> new contract (row = transform 12 + colour rgb +
  alpha 1/0.8 + custom (velocity, birth) or (0,0,0,birth)); add test: materials' uniforms (now == model.get_now(),
  life, gravity), use_custom_data, extra_cull_margin >= speed*life+0.5*g*life^2, versions unchanged in a frame
  without birth/death. tests/racers/probe_effects_cost.gd STRIDE -> RacerEffectsModel.STRIDE.
  `tools/dev/run_tests -- --filter=test_racer_effects`, then `--filter=tests/benchmark/test_bench_flow_corridor`.
  (3) `tools/dev/capture res://<EV>/capture_effects.gd --resolution 1280x720 -- --label=after`; write
  EV/compare_images.gd (headless: per frame differing pixels + max channel diff before vs after); view images.
  (4) probe_parts after (full/write/advance). (5) markers optimisation (RaceHud.show_markers keep-out rects cache;
  HudOffscreenMarkers UiTheme.measure caching) - optional, measure first. (6) log COMMANDS.md section 5 (probe
  parts before/after, captures, code, tests). (7) feasibility diag build diag_gpu02c + part costs + d1s2 runs.
  (8) R22 in COMMANDS.md BEFORE campaign-3 export. (9) campaign 3.

## SESSION 2 END STATE (supervisor 66 %+; READ FIRST IN SESSION 3)
- LOGGED in EV/COMMANDS.md sections 3 (round 3 rest) and 4 (4.1 copy + analysis, 4.2 the two diagnostics + import
  + tests + hygiene, 4.3 diag_gpu02b export + 3 part-cost runs + part-cost table). Diag_gpu02b files NOT yet copied
  to EV (run `copy_results.gd -- --only=diag_gpu02b`).
- ROOT CAUSE (measured): proxy p99 tail = main-thread spikes (GPU excess ~0 in tail frames); Phase 02 main-thread
  cost at d1s2 = +232 us/frame (sum of parts 479 vs 247 without FLOW): flow_effects 172.8 us (341 in slowest 1 %),
  markers 47.4 us, audio +7, camera +4.7, HUD feedback ~0. GPU drawing of the items ~0 (round noise +-0.05).
  Machine state: session-1 p99 4.2-4.5 (FLOW) vs today 3.86-3.92 (all configs) -> R22 must handle session spread.
- DONE + LOGGED (COMMANDS.md 4.4): diag_gpu02b copied (6 files, EV/diag_gpu02b/); analyze_diag.gd `--toggle` mode
  written (exit-code fix after the logged run); toggle runs gpu02b_tog_all (GPU cost 0.0226 +- 0.0045 ms, render
  CPU 0.0305), gpu02b_tog_fx (sparks,pips,trail,accent: GPU 0.0183 +- 0.0043), gpu02b_tog_hud (flow_panel,callouts,
  boost_overlay,markers: GPU 0.0042 +- 0.0042). => GPU drawing of all Phase 02 items ~0.023 ms vs 0.23 ms main thread.
- SESSION 2 STOPPED (supervisor 76 %). Single-part toggle runs DONE + LOGGED (COMMANDS.md 4.5): sparks (p99 3.873),
  pips (3.925), trail (3.983); NOT copied/analysed. REMAINING single parts: accent, flow_panel, callouts,
  boost_overlay, markers (5 runs; append to 4.5). Full `tools/dev/run_tests` NOT run since the harness change
  (only the flow-corridor + hygiene filters) -> run it early in session 3 (60 s limit!). BENCHMARKING 16.14 unwritten.
- PLAN (session 3+): (1) single-part toggle runs (8: gpu02b_tog_<part> for sparks, pips, trail, accent,
  flow_panel, callouts, boost_overlay, markers; same form as 4.4), copy `--only=diag_gpu02b --new`, analyse
  `-- --folder=diag_gpu02b --prefix=gpu02b_ --toggle`, log COMMANDS.md 4.5 -> per-item GPU table (criterion; camera
  feedback only from the rounds: GPU vs all r1 +0.0328, r2 -0.0276 = within drift).
  (2) Optimise at the root (scope scripts/racers, scripts/ui, assets/effects): RacerEffects -> shared
  ShaderMaterials (unshaded, cull_disabled, blend_mix, same look) computing fade/motion on the GPU from per-instance
  birth data (INSTANCE_CUSTOM) + a `now` uniform set once per frame, so the CPU writes instances only at births/
  deaths; pips by buffer (no per-instance RS calls). Markers: cache the keep-out rects in RaceHud.show_markers (5
  panels' rects rebuilt every frame) and check HudOffscreenMarkers.show_placements. Keep caps, counts, gameplay,
  hashes, visible_instance_count semantics (R17 record), tests (tests/racers/test_racer_effects.gd checks instance
  data float-for-float: adapt to the new format); before/after captures of the same frame if anything looks
  different. (3) Feasibility diag build + part costs + d1s2 runs. (4) Write R22 in EV/COMMANDS.md BEFORE the export
  of campaign 3 (warm runs per judged point; close-point rule with extra sessions; statistic = median of warm p99,
  limit 4.165 unchanged). (5) Campaign 3: perf_phase02_fix3(+_debug), repeat every run of R16-R21 (+R22), copy
  EVF1 check_runs.gd/compose_docs.gd/compare_batch.gd into EV and adapt, tables3.md, entry 3 addendum, compare tool,
  docs (BENCHMARKING 16.14 for --phase02-off/--part-costs/--phase02-toggle: NOT yet written, code cites it),
  KNOWN_ISSUES KI-071, DEVELOPMENT_STATUS, TESTING_GUIDE; import; run_tests (<60 s; full run not yet done in
  session 2).
- (superseded) NEXT (exact): read part_costs of the 3 files (Read ~110 lines at those offsets); toggle runs at d1s2 (label
  gpu02b_tog_<part>, `--phase02-toggle=<part> --raw-samples`, parts sparks,pips,trail,accent,flow_panel,callouts,
  boost_overlay,markers + one with all eight); extend analyze_diag.gd (toggle: per block, skip first 8 samples,
  GPU mean hidden - shown, +-SE); copy (`copy_results.gd -- --only=diag_gpu02b`); log all in COMMANDS.md section 4;
  BENCHMARKING section 16.14; decide optimisation from the part costs. Older plan text below:
- (old) NEXT: tools/dev/import (parse), tests in tests/benchmark/test_bench_flow_corridor.gd (parse checks + toggle/part
  costs on the built corridor), run_tests filter; BENCHMARKING section 16.14 (phase02-off + these two); log
  COMMANDS.md section 4 (copy, analysis, code); diag build diag_gpu02b (A-042 cmd), runs: part-costs at d1s2 for
  all/l9 + toggle runs per part (--raw-samples), analyse (extend analyze_diag.gd: toggle blocks skip 8 samples);
  then optimise the dominant CPU item(s) (likely flow_effects / hud feedback), feasibility diag, R22, campaign 3.
