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
