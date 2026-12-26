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
