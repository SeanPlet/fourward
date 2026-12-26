# COMMANDS: 02-phase02-performance-fix1-2 (D-029 follow-up repair of the G6 GPU-proxy breach, KI-071)

EVF1 = `development/autonomy/evidence/02-phase02-performance-fix1-1` (the repair before this one; read only).
EV = this folder. Every `$` line is the exact command; the block under it is what it printed (shortened only where
marked `[...]`). Rules R1 to R21 (EV3 section 7, EVF1 sections 3 and 12) are not changed by anything below.

## 1. Session 1 (2026-12-26): the diagnostic argument and the diagnostic build (no judged run)

### 1.1 Why

EVF1 section 13.1.16: `density_1_scale2` warm p99 4.221, 4.184, 4.222 ms (median 4.221 > 4.165 ms, R9 item 3);
render GPU 2.829 to 2.8533 ms. The objective asks for the render GPU time of each Phase 02 item under the proxy at
density 1. `--flow-fx` switches three things at once (`scripts/benchmark/bench_stress_actors.gd`): the 36
multimeshes of the FLOW effects (nine per racer), the camera feedback (`follow_racers`: the boost field of view;
the shake follows hits only, and the corridor has 0 hits) and the HUD feedback (callouts, speed lines and
Overdrive flash, offscreen markers). The FLOW panel is fed whenever the HUD is on. No existing switch separates
them, so a diagnostic argument was added.

### 1.2 The change (harness only; additions)

- `scripts/benchmark/bench_args.gd`: `--phase02-off=<csv>` of `sparks, pips, trail, accent, flow_panel, callouts,
  boost_overlay, markers, camera_feedback` (constant `PHASE02_PARTS`; outside `KNOWN` and the switches; unknown
  part or a part twice is refused). Without it nothing changes.
- `scripts/benchmark/benchmark.gd`: refused for a greybox preset; `context.phase02_off` only when given.
- `scripts/benchmark/bench_stress_corridor.gd`, `bench_stress_actors.gd`: `apply_phase02_off()` after the build
  hides the named nodes (`SparksTier1..3`; `PipsTier1..3`, `PipsUnlit`; `Trail`; `Accent` of every racer; the HUD
  nodes `FlowPanel`, `Callouts`, `BoostOverlay`, `Markers`); `camera_feedback` makes the camera use
  `follow_states`. The hidden effects are still simulated and their buffers still handed over: only their drawing
  is off. Record `phase02_off` (parts, camera_feedback, nodes_hidden) only in a run that gave it.
- `tests/benchmark/test_bench_flow_corridor.gd`: parse checks (order, unknown part, part twice) and hide checks on
  the corridor that the suite already builds (no new build, for the 60 s default run).

`tools/dev/import` — exit 0, no `SCRIPT ERROR:` or `Parse Error:` line (`update_scripts_classes | BenchArgs`,
`BenchStressActors`, `BenchStressCorridor`).

`tools/dev/run_tests -- --filter=tests/benchmark/test_bench_flow_corridor` — exit 0:

```
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_flow_corridor.gd msec=509
TESTS_LONG held_back=1 included=0
TESTS_DURATION run_msec=7048 since_engine_start_msec=7248
TESTS_SUMMARY suites=1 tests=5 failed=0
```

### 1.3 The diagnostic build (not a campaign build)

`tools/dev/export release "Windows Desktop" diag_gpu02` — **denied** by the permission rules of the session (as in
EVF1 section 4). The engine command of A-042 was used; `builds/diag_gpu02/README.txt` written first:

`tools/dev/godot --headless --export-release "Windows Desktop" builds/diag_gpu02/diag_gpu02.exe` — exit 0; 88.4 KB of
output kept by the tool outside the repository; first lines: the banner `Godot Engine v4.8.stable.steam.6b1d9928d`,
`first_scan_filesystem` `[ DONE ]`, `savepack | Started Packing (102 steps)`, `Storing File:
res://.godot/imported/placeholder_racer.glb-22919fcd79cb4d47cf7c6d7d96599d20.scn`, `...-racer_effects.res`,
`res://assets/environments/stress_corridor/crowd_figure.gdshader`, `...-feedback_cues.res`, the four budget files.

## 2. The diagnostic runs at density 1, render scale 2.0 (diagnostic build; no judged table)

Form: `tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark
--preset=<p> [extra] --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm
--label=gpu02_<cfg>_r<n> --out=results/diag_gpu02/gpu02_<cfg>_r<n>.json --raw-samples`. Configurations: `all`
(nothing extra), `fx` (`--phase02-off=sparks,pips,trail,accent`), `hudfb` (`callouts,boost_overlay,markers`),
`panel` (`flow_panel`), `cam` (`camera_feedback`), `none` (all nine parts), `l9` (`--flow-fx=off --audio=off`),
`l10` (`--audio=off`), `p01` (`--preset=stress_representative`). Rounds: r1 in this order, r2 reversed, r3 in this
order. Each line below was printed by the build as `BENCH_RESULT ...`; it is written `DIAG_RESULT (printed as
BENCH_RESULT)` here so that no tables script counts it. Every run exited 0 and printed first the banner `Godot Engine
v4.8.stable.official.6b1d9928d` and `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`.

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-off=sparks,pips,trail,accent,flow_panel,callouts,boost_overlay,markers,camera_feedback --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_warmup --out=results/diag_gpu02/gpu02_warmup.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_warmup preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6440 mean_ms=3.1061 median_ms=3.004 p95_ms=3.652 p99_ms=4.335 max_ms=5.946 low1_fps=210.91 hitch33=0 hitch50=0 cpu_ms=0.6007 gpu_ms=2.7262 draw_calls=252.0 primitives=59739.0 hash=9ce9234277b4 out=<outside-res>/gpu02_warmup.json
```

(The first run on the new build, not a configuration of the rounds; started 2026-12-26T15:39:12 UTC; its file
records `phase02_off` with the nine parts, `camera_feedback` false and the hidden nodes, and 0 pipeline
compilations during the measured interval.)

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_all_r1 --out=results/diag_gpu02/gpu02_all_r1.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_all_r1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6327 mean_ms=3.1612 median_ms=3.045 p95_ms=3.739 p99_ms=4.24 max_ms=5.622 low1_fps=208.71 hitch33=0 hitch50=0 cpu_ms=0.6393 gpu_ms=2.7695 draw_calls=279.0 primitives=62593.0 hash=9ce9234277b4 out=<outside-res>/gpu02_all_r1.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-off=sparks,pips,trail,accent --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_fx_r1 --out=results/diag_gpu02/gpu02_fx_r1.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_fx_r1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6307 mean_ms=3.1712 median_ms=3.066 p95_ms=3.718 p99_ms=4.197 max_ms=6.321 low1_fps=213.43 hitch33=0 hitch50=0 cpu_ms=0.6181 gpu_ms=2.783 draw_calls=269.0 primitives=60672.0 hash=9ce9234277b4 out=<outside-res>/gpu02_fx_r1.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-off=callouts,boost_overlay,markers --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_hudfb_r1 --out=results/diag_gpu02/gpu02_hudfb_r1.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_hudfb_r1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6255 mean_ms=3.1978 median_ms=3.084 p95_ms=3.769 p99_ms=4.279 max_ms=5.839 low1_fps=210.01 hitch33=0 hitch50=0 cpu_ms=0.6372 gpu_ms=2.8005 draw_calls=276.0 primitives=62506.0 hash=9ce9234277b4 out=<outside-res>/gpu02_hudfb_r1.json
```

Observation after four runs (not a judgement): the render GPU time rises from run to run (2.7262, 2.7695, 2.783,
2.8005 ms) by more than the differences between the parts; with the FLOW effects not drawn (`fx_r1`) it is not
lower than with them (`all_r1`). The rounds go on to separate drift from the parts.

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-off=flow_panel --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_panel_r1 --out=results/diag_gpu02/gpu02_panel_r1.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_panel_r1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6318 mean_ms=3.1661 median_ms=3.059 p95_ms=3.742 p99_ms=4.276 max_ms=5.821 low1_fps=210.34 hitch33=0 hitch50=0 cpu_ms=0.6253 gpu_ms=2.7757 draw_calls=263.0 primitives=61742.0 hash=9ce9234277b4 out=<outside-res>/gpu02_panel_r1.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-off=camera_feedback --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_cam_r1 --out=results/diag_gpu02/gpu02_cam_r1.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_cam_r1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6264 mean_ms=3.1933 median_ms=3.089 p95_ms=3.736 p99_ms=4.21 max_ms=6.112 low1_fps=213.82 hitch33=0 hitch50=0 cpu_ms=0.6359 gpu_ms=2.8023 draw_calls=278.0 primitives=62589.0 hash=9ce9234277b4 out=<outside-res>/gpu02_cam_r1.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-off=sparks,pips,trail,accent,flow_panel,callouts,boost_overlay,markers,camera_feedback --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_none_r1 --out=results/diag_gpu02/gpu02_none_r1.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_none_r1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6260 mean_ms=3.1949 median_ms=3.086 p95_ms=3.757 p99_ms=4.393 max_ms=6.468 low1_fps=208.29 hitch33=0 hitch50=0 cpu_ms=0.6048 gpu_ms=2.8002 draw_calls=252.0 primitives=59739.0 hash=9ce9234277b4 out=<outside-res>/gpu02_none_r1.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_l9_r1 --out=results/diag_gpu02/gpu02_l9_r1.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_l9_r1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6357 mean_ms=3.1463 median_ms=3.062 p95_ms=3.663 p99_ms=4.039 max_ms=5.462 low1_fps=228.37 hitch33=0 hitch50=0 cpu_ms=0.5993 gpu_ms=2.7621 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/gpu02_l9_r1.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_l10_r1 --out=results/diag_gpu02/gpu02_l10_r1.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_l10_r1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6193 mean_ms=3.2298 median_ms=3.119 p95_ms=3.809 p99_ms=4.538 max_ms=6.503 low1_fps=197.34 hitch33=0 hitch50=0 cpu_ms=0.6447 gpu_ms=2.8248 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/gpu02_l10_r1.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_p01_r1 --out=results/diag_gpu02/gpu02_p01_r1.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_p01_r1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6319 mean_ms=3.1658 median_ms=3.08 p95_ms=3.677 p99_ms=4.015 max_ms=5.425 low1_fps=232.17 hitch33=0 hitch50=0 cpu_ms=0.5937 gpu_ms=2.7798 draw_calls=265.0 primitives=60605.0 hash=9ce9234277b4 out=<outside-res>/gpu02_p01_r1.json
```

Round 2 (reversed order; each command is the round-1 command of its configuration with `_r1` replaced by `_r2`
in `--label` and `--out`; started after `p01_r1`):

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_p01_r2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6444 mean_ms=3.1041 median_ms=3.013 p95_ms=3.611 p99_ms=4.015 max_ms=5.435 low1_fps=222.74 hitch33=0 hitch50=0 cpu_ms=0.6011 gpu_ms=2.7229 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/gpu02_p01_r2.json
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_l10_r2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6278 mean_ms=3.1859 median_ms=3.073 p95_ms=3.762 p99_ms=4.292 max_ms=6.184 low1_fps=207.97 hitch33=0 hitch50=0 cpu_ms=0.6367 gpu_ms=2.791 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/gpu02_l10_r2.json
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_l9_r2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6362 mean_ms=3.1439 median_ms=3.055 p95_ms=3.646 p99_ms=3.967 max_ms=5.122 low1_fps=234.97 hitch33=0 hitch50=0 cpu_ms=0.5935 gpu_ms=2.7644 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/gpu02_l9_r2.json
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_none_r2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6268 mean_ms=3.1909 median_ms=3.087 p95_ms=3.74 p99_ms=4.234 max_ms=5.809 low1_fps=213.7 hitch33=0 hitch50=0 cpu_ms=0.5938 gpu_ms=2.8031 draw_calls=252.0 primitives=59739.0 hash=9ce9234277b4 out=<outside-res>/gpu02_none_r2.json
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_cam_r2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6180 mean_ms=3.2365 median_ms=3.126 p95_ms=3.804 p99_ms=4.454 max_ms=6.79 low1_fps=201.87 hitch33=0 hitch50=0 cpu_ms=0.6402 gpu_ms=2.8324 draw_calls=279.0 primitives=62591.0 hash=9ce9234277b4 out=<outside-res>/gpu02_cam_r2.json
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_panel_r2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6179 mean_ms=3.2368 median_ms=3.143 p95_ms=3.802 p99_ms=4.266 max_ms=5.95 low1_fps=212.56 hitch33=0 hitch50=0 cpu_ms=0.6244 gpu_ms=2.8437 draw_calls=263.0 primitives=61742.0 hash=9ce9234277b4 out=<outside-res>/gpu02_panel_r2.json
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_hudfb_r2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6183 mean_ms=3.2349 median_ms=3.124 p95_ms=3.81 p99_ms=4.39 max_ms=7.115 low1_fps=205.78 hitch33=0 hitch50=0 cpu_ms=0.6323 gpu_ms=2.8368 draw_calls=276.0 primitives=62506.0 hash=9ce9234277b4 out=<outside-res>/gpu02_hudfb_r2.json
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_fx_r2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6178 mean_ms=3.2376 median_ms=3.126 p95_ms=3.785 p99_ms=4.423 max_ms=5.774 low1_fps=206.43 hitch33=0 hitch50=0 cpu_ms=0.6254 gpu_ms=2.8454 draw_calls=269.0 primitives=60672.0 hash=9ce9234277b4 out=<outside-res>/gpu02_fx_r2.json
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_all_r2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6117 mean_ms=3.2696 median_ms=3.153 p95_ms=3.858 p99_ms=4.544 max_ms=6.763 low1_fps=195.1 hitch33=0 hitch50=0 cpu_ms=0.647 gpu_ms=2.8601 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/gpu02_all_r2.json
```

Round 3 (forward order; commands as round 1 with `_r3`; stopped by the supervisor after three runs, the other six
configurations of round 3 not run):

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_all_r3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6062 mean_ms=3.2997 median_ms=3.191 p95_ms=3.968 p99_ms=4.402 max_ms=6.312 low1_fps=201.48 hitch33=0 hitch50=0 cpu_ms=0.597 gpu_ms=2.8309 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/gpu02_all_r3.json
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_fx_r3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6006 mean_ms=3.3305 median_ms=3.293 p95_ms=3.857 p99_ms=4.157 max_ms=5.552 low1_fps=224.88 hitch33=0 hitch50=0 cpu_ms=0.5608 gpu_ms=2.8538 draw_calls=269.0 primitives=60674.0 hash=9ce9234277b4 out=<outside-res>/gpu02_fx_r3.json
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_hudfb_r3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5931 mean_ms=3.3723 median_ms=3.34 p95_ms=3.89 p99_ms=4.141 max_ms=6.118 low1_fps=227.34 hitch33=0 hitch50=0 cpu_ms=0.5778 gpu_ms=2.894 draw_calls=276.0 primitives=62507.0 hash=9ce9234277b4 out=<outside-res>/gpu02_hudfb_r3.json
```

Round 1 read from these lines (not a judgement): with every drawn part of Phase 02 hidden (`none_r1`) neither the
p99 (4.393 ms) nor the render GPU time (2.8002 ms) is lower than with all of them drawn (`all_r1`: 4.24 and 2.7695
ms); the two configurations without the FLOW effects built (`l9_r1` 4.039 ms, `p01_r1` 4.015 ms) have the lowest p99.

## 3. Session 2 (2026-12-26): the rest of round 3 (diagnostic build; no judged table)

The six configurations of round 3 that session 1 did not reach, in the round-1 order, each with the round-1 command
of its configuration and `_r3` in `--label` and `--out`. Session 1 had stopped after `hudfb_r3`; these runs start a
new session, so the machine had been idle between `hudfb_r3` and `panel_r3` (the gap is in the files'
`run.started_utc`). Each run exited 0 and printed the same banner as above.

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-off=flow_panel --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_panel_r3 --out=results/diag_gpu02/gpu02_panel_r3.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_panel_r3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6411 mean_ms=3.1199 median_ms=3.05 p95_ms=3.581 p99_ms=3.856 max_ms=4.96 low1_fps=247.38 hitch33=0 hitch50=0 cpu_ms=0.5002 gpu_ms=2.6839 draw_calls=263.0 primitives=61742.0 hash=9ce9234277b4 out=<outside-res>/gpu02_panel_r3.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-off=camera_feedback --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_cam_r3 --out=results/diag_gpu02/gpu02_cam_r3.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_cam_r3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6333 mean_ms=3.1584 median_ms=3.084 p95_ms=3.637 p99_ms=3.874 max_ms=5.134 low1_fps=244.06 hitch33=0 hitch50=0 cpu_ms=0.5149 gpu_ms=2.7165 draw_calls=278.0 primitives=62589.0 hash=9ce9234277b4 out=<outside-res>/gpu02_cam_r3.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-off=sparks,pips,trail,accent,flow_panel,callouts,boost_overlay,markers,camera_feedback --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_none_r3 --out=results/diag_gpu02/gpu02_none_r3.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_none_r3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6309 mean_ms=3.1704 median_ms=3.094 p95_ms=3.663 p99_ms=3.891 max_ms=4.287 low1_fps=249.42 hitch33=0 hitch50=0 cpu_ms=0.4754 gpu_ms=2.7163 draw_calls=252.0 primitives=59739.0 hash=9ce9234277b4 out=<outside-res>/gpu02_none_r3.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_l9_r3 --out=results/diag_gpu02/gpu02_l9_r3.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_l9_r3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6302 mean_ms=3.1738 median_ms=3.096 p95_ms=3.656 p99_ms=3.902 max_ms=4.544 low1_fps=249.49 hitch33=0 hitch50=0 cpu_ms=0.478 gpu_ms=2.7086 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/gpu02_l9_r3.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_l10_r3 --out=results/diag_gpu02/gpu02_l10_r3.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_l10_r3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6254 mean_ms=3.1984 median_ms=3.123 p95_ms=3.678 p99_ms=3.919 max_ms=5.216 low1_fps=244.54 hitch33=0 hitch50=0 cpu_ms=0.5074 gpu_ms=2.7476 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/gpu02_l10_r3.json
```

$ tools/dev/run_build builds/diag_gpu02/diag_gpu02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02_p01_r3 --out=results/diag_gpu02/gpu02_p01_r3.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02_p01_r3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6275 mean_ms=3.1875 median_ms=3.109 p95_ms=3.667 p99_ms=3.909 max_ms=4.291 low1_fps=249.03 hitch33=0 hitch50=0 cpu_ms=0.4732 gpu_ms=2.7193 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/gpu02_p01_r3.json
```

Read from these lines (not a judgement): in this session every configuration, with or without the FLOW effects
built, has a p99 of 3.856 to 3.919 ms and a render CPU time of 0.47 to 0.51 ms; in session 1 the same build had
0.59 to 0.65 ms render CPU and p99 4.0 to 4.5 ms. The state of the machine moves the p99 of the proxy by more than
any Phase 02 item does.

## 4. Session 2: copy, analysis of the per-frame samples, two more diagnostics (no judged run)

### 4.1 Copy and analysis

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/copy_results.gd --
--only=diag_gpu02` — exit 0; `COPY_RESULTS files=28 copied=28 unchanged=0 failed=0` (warm-up run + 27 runs of the
rounds; each `identical=true sha256_equal=true`, `engine_build_type=release`, `is_editor_build=false`,
`simulation.hits=0.0`, FLOW runs `effects_at_cap=9/9`, state hash `6269d44a609a07bb` (stress_flow) and
`0df40f960ff48989` (stress_representative)). Files in `diag_gpu02/`.

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/analyze_diag.gd` —
exit 0; 28 `RUN` lines and 9 `CONFIG` lines (kept by the tool; the facts read from them):

- Frames above 4.165 ms: share 1.1 to 2.2 % in the session-1 runs with the FLOW effects built, 0.46 to 0.74 % in
  `l9_r1`, `l9_r2`, `p01_r1`, `p01_r2`, and 0.08 to 0.21 % in every session-2 run.
- Those frames are 1.04 to 1.54 ms above the run mean (`tail_frame_excess`), while the render GPU time at the lags
  -3..3 is only -0.07 to +0.37 ms above its mean (session 1: mostly below +0.06 ms) and the render CPU time is
  +0.16 to +0.41 ms at lag +1: the tail of the proxy is made of frames that the main thread made long, not the
  GPU. The frame time minus the render GPU time (best lag 0): median 0.30 to 0.44 ms.
- Per configuration, against `all` of the same round, the render GPU time differs by -0.147 to +0.063 ms with no
  sign that holds over the rounds (r1, r2 and r3 change sign for `cam`, `fx`, `hudfb`, `panel`): the drawing of
  the Phase 02 items is not separable from the drift between runs (session 1: 2.7262 to 2.894 ms within 13 min).

`... analyze_diag.gd -- --snapshots-only` — exit 0: the frames after a monitor snapshot of `BenchRecorder` (every
0.25 s) are +0.005 to +0.308 ms above the mean and hold 0 to 5 of the 60 to 65 slowest frames of a run (a control
half a period later: 0 to 2): the snapshots are not what makes the tail.

### 4.2 Two more diagnostics (harness additions; nothing existing changes meaning)

- `scripts/benchmark/bench_args.gd`: `--part-costs` (no value) and `--phase02-toggle=<csv>` of the eight drawn
  parts (`PHASE02_TOGGLE_PARTS`; not `camera_feedback`; a part hidden by `--phase02-off` is refused), outside
  `KNOWN` and the switches. `benchmark.gd`: refused for a greybox preset (own message), passed to the stress
  corridor, `context.part_costs` / `context.phase02_toggle` only when given.
- `bench_stress_corridor.gd`: passes both to the actors; `set_interval` reserves the part-cost storage before the
  first frame; `extra_record` adds `part_costs` / `phase02_toggle` only when given.
- `bench_stress_actors.gd`: `PART_NAMES` (simulation, racers, anchors, camera, fx_place, flow_effects, train,
  hud_state, hud_advance, markers, audio) timed with `Time.get_ticks_usec()` in each measured frame (one flat
  `PackedInt32Array`, reserved for 2000 frames/s + 64); `part_costs_record()`: per part, for the sum of the parts,
  for the frame (start of one `advance_to` to the next) and the rest of the frame: mean, p50, p99, max and the
  mean over the slowest 1 % of frames. `--phase02-toggle`: the parts are hidden in the odd blocks of
  `TOGGLE_BLOCK_FRAMES` = 64 measured frames (`toggle_at`), drawn again after the interval.
- `tests/benchmark/test_bench_flow_corridor.gd`: argument checks of both, toggle blocks and part costs on the
  corridor that the suite already builds.

`tools/dev/import` — exit 0, no `SCRIPT ERROR:` or `Parse Error:` line.
`tools/dev/run_tests -- --filter=tests/benchmark/test_bench_flow_corridor` — exit 0, `tests=5 failed=0`, suite
`msec=513`, `run_msec=6613`.
`tools/dev/run_tests -- --filter=tests/hygiene` — exit 1: seven lines over 100 columns (`bench_args.gd:89`,
`bench_stress_actors.gd:896` and `:1079`, `benchmark.gd:335`, `test_bench_flow_corridor.gd:131`, `:136`, `:188`;
five of them written in session 1); wrapped; rerun exit 0, `tests=7 failed=0`.

### 4.3 Diagnostic build `diag_gpu02b` and the part costs at density 1, render scale 2.0

`builds/diag_gpu02b/README.txt` written; `tools/dev/godot --headless --export-release "Windows Desktop"
builds/diag_gpu02b/diag_gpu02b.exe` (A-042) — exit 0, 88.8 KB of output kept outside the repository (banner,
`savepack | Started Packing (102 steps)`, as in section 1.3). Each run below printed the banner of section 2.

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_all_pc --out=results/diag_gpu02b/gpu02b_all_pc.json --raw-samples --part-costs

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_all_pc preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6416 mean_ms=3.1177 median_ms=3.044 p95_ms=3.581 p99_ms=3.891 max_ms=5.732 low1_fps=229.13 hitch33=0 hitch50=0 cpu_ms=0.5172 gpu_ms=2.6763 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_all_pc.json
```

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_l9_pc --out=results/diag_gpu02b/gpu02b_l9_pc.json --raw-samples --part-costs

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_l9_pc preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6356 mean_ms=3.1468 median_ms=3.07 p95_ms=3.61 p99_ms=3.869 max_ms=4.944 low1_fps=245.93 hitch33=0 hitch50=0 cpu_ms=0.4731 gpu_ms=2.6832 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_l9_pc.json
```

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_p01_pc --out=results/diag_gpu02b/gpu02b_p01_pc.json --raw-samples --part-costs

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_p01_pc preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6314 mean_ms=3.1681 median_ms=3.087 p95_ms=3.651 p99_ms=3.897 max_ms=5.908 low1_fps=244.48 hitch33=0 hitch50=0 cpu_ms=0.4812 gpu_ms=2.7027 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_p01_pc.json
```

The `part_costs` record (microseconds per frame, read from the files; mean / mean over the slowest 1 %):

| Part | `gpu02b_all_pc` | `gpu02b_l9_pc` (no FLOW effects, no audio) |
|---|---|---|
| flow_effects | 172.786 / 341.046 | 0.382 / 0.484 |
| markers | 47.412 / 66.415 | 0.319 / 0.406 |
| camera | 38.358 / 57.0 | 33.675 / 44.391 |
| audio | 7.494 / 11.462 | 0.569 / 0.516 |
| hud_state / hud_advance | 18.865 / 39.708 and 4.058 / 7.908 | 19.529 / 36.828 and 3.437 / 4.328 |
| racers / anchors / train / fx_place | 82.321, 15.222, 38.149, 5.65 (means) | 82.383, 15.132, 36.438, 5.597 (means) |
| simulation | 49.068 / 198.415 | (not copied here; in the file) |
| sum of the parts | 479.381 / 922.462 | 246.952 / 382.625 |
| frame | 3117.759 / 4364.815 | 3146.841 / 4067.516 |
| rest of the frame | 2638.382 / 3442.354 | 2899.883 / 3684.891 |

Read (not a judgement): the Phase 02 items cost the main thread about 232 µs of each frame at the proxy (sum of
the parts 479 against 247), of which the FLOW effects take 172 µs (341 µs in the slowest 1 % of frames) and the
offscreen markers 47 µs; the camera feedback (+4.7 µs), the cues (+7 µs) and the HUD feedback inside
`hud_state` / `hud_advance` (about 0) are small. In the slowest frames the parts take 922 µs with FLOW against
383 µs without, and those frames are 4.365 ms against 4.068 ms long.

### 4.4 The render GPU time of the drawn items, inside one run (`--phase02-toggle`)

Same form as 4.3 with `--phase02-toggle=<parts>` instead of `--part-costs` (label `gpu02b_tog_<name>`):

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=sparks,pips,trail,accent,flow_panel,callouts,boost_overlay,markers --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_all --out=results/diag_gpu02b/gpu02b_tog_all.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_all preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6408 mean_ms=3.1215 median_ms=3.046 p95_ms=3.596 p99_ms=3.83 max_ms=5.039 low1_fps=249.8 hitch33=0 hitch50=0 cpu_ms=0.493 gpu_ms=2.6818 draw_calls=266.0 primitives=61204.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_all.json
```

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=sparks,pips,trail,accent --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_fx --out=results/diag_gpu02b/gpu02b_tog_fx.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_fx preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6325 mean_ms=3.1621 median_ms=3.081 p95_ms=3.656 p99_ms=3.961 max_ms=5.582 low1_fps=235.47 hitch33=0 hitch50=0 cpu_ms=0.5145 gpu_ms=2.7136 draw_calls=274.0 primitives=61658.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_fx.json
```

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=flow_panel,callouts,boost_overlay,markers --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_hud --out=results/diag_gpu02b/gpu02b_tog_hud.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_hud preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6288 mean_ms=3.1811 median_ms=3.095 p95_ms=3.676 p99_ms=3.968 max_ms=5.754 low1_fps=235.61 hitch33=0 hitch50=0 cpu_ms=0.5177 gpu_ms=2.7414 draw_calls=270.0 primitives=62141.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_hud.json
```

`... copy_results.gd -- --only=diag_gpu02b` — exit 0, `COPY_RESULTS files=6 copied=6 unchanged=0 failed=0` (all
`identical=true`, release, not editor, hits 0, FLOW runs `effects_at_cap=9/9`).

`... analyze_diag.gd -- --folder=diag_gpu02b --prefix=gpu02b_ --toggle` (blocks of 64 samples, the first 8 of a
block skipped, each hidden block against the mean of the shown blocks around it) — printed (then exit 1 because
the script counted no `RUN`; since fixed to count the toggle runs):

```
TOGGLE gpu02b_tog_all parts=sparks,pips,trail,accent,flow_panel,callouts,boost_overlay,markers pairs=49 gpu_hidden_minus_shown=-0.0226(se 0.0045) cpu_hidden_minus_shown=-0.0305(se 0.0030) frame_hidden_minus_shown=-0.0191(se 0.0063) gpu_shown=2.6918 gpu_hidden=2.6692
TOGGLE gpu02b_tog_fx parts=sparks,pips,trail,accent pairs=48 gpu_hidden_minus_shown=-0.0183(se 0.0043) cpu_hidden_minus_shown=-0.0178(se 0.0058) frame_hidden_minus_shown=-0.0204(se 0.0077) gpu_shown=2.7204 gpu_hidden=2.7021
TOGGLE gpu02b_tog_hud parts=flow_panel,callouts,boost_overlay,markers pairs=48 gpu_hidden_minus_shown=-0.0042(se 0.0042) cpu_hidden_minus_shown=-0.0155(se 0.0039) frame_hidden_minus_shown=-0.0030(se 0.0063) gpu_shown=2.7413 gpu_hidden=2.7372
```

Read (not a judgement): drawing every Phase 02 item costs 0.023 ± 0.005 ms of render GPU time at the proxy (the
FLOW effects 0.018 ± 0.004 ms, the HUD parts 0.004 ± 0.004 ms) and 0.031 ms of render CPU time; the main thread
spends about 0.23 ms per frame on them (4.3). The single items are measured next (one toggle run each).

### 4.5 Single-part toggle runs (session 2; the rest follow in session 3)

Form of 4.4 with `--phase02-toggle=<part>` and the label `gpu02b_tog_<part>`; files not yet copied or analysed.

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=sparks --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_sparks --out=results/diag_gpu02b/gpu02b_tog_sparks.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_sparks preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6340 mean_ms=3.1551 median_ms=3.081 p95_ms=3.627 p99_ms=3.873 max_ms=5.231 low1_fps=244.86 hitch33=0 hitch50=0 cpu_ms=0.5138 gpu_ms=2.7083 draw_calls=277.0 primitives=61880.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_sparks.json
```

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=pips --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_pips --out=results/diag_gpu02b/gpu02b_tog_pips.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_pips preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6292 mean_ms=3.1788 median_ms=3.101 p95_ms=3.683 p99_ms=3.925 max_ms=5.212 low1_fps=240.48 hitch33=0 hitch50=0 cpu_ms=0.5118 gpu_ms=2.7359 draw_calls=276.0 primitives=62329.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_pips.json
```

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=trail --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_trail --out=results/diag_gpu02b/gpu02b_tog_trail.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_trail preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6235 mean_ms=3.2081 median_ms=3.127 p95_ms=3.702 p99_ms=3.983 max_ms=7.508 low1_fps=232.25 hitch33=0 hitch50=0 cpu_ms=0.5171 gpu_ms=2.7529 draw_calls=278.0 primitives=62574.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_trail.json
```

Session 2 ends here (supervisor). Not yet done: the full `tools/dev/run_tests` and BENCHMARKING section 16.14.

Session 3 (2026-12-26), same build, same form; started 16:43:44 to 16:45:37 UTC (`run.started_utc`):

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=accent --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_accent --out=results/diag_gpu02b/gpu02b_tog_accent.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_accent preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6385 mean_ms=3.1327 median_ms=3.058 p95_ms=3.608 p99_ms=3.877 max_ms=5.658 low1_fps=243.55 hitch33=0 hitch50=0 cpu_ms=0.512 gpu_ms=2.6888 draw_calls=278.0 primitives=62582.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_accent.json
```

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=flow_panel --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_flow_panel --out=results/diag_gpu02b/gpu02b_tog_flow_panel.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_flow_panel preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6328 mean_ms=3.161 median_ms=3.088 p95_ms=3.633 p99_ms=3.892 max_ms=6.05 low1_fps=243.16 hitch33=0 hitch50=0 cpu_ms=0.5098 gpu_ms=2.7193 draw_calls=271.0 primitives=62161.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_flow_panel.json
```

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=callouts --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_callouts --out=results/diag_gpu02b/gpu02b_tog_callouts.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_callouts preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6273 mean_ms=3.1887 median_ms=3.11 p95_ms=3.68 p99_ms=3.975 max_ms=5.403 low1_fps=236.0 hitch33=0 hitch50=0 cpu_ms=0.5127 gpu_ms=2.7391 draw_calls=277.0 primitives=62557.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_callouts.json
```

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=boost_overlay --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_boost_overlay --out=results/diag_gpu02b/gpu02b_tog_boost_overlay.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_boost_overlay preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6259 mean_ms=3.1956 median_ms=3.114 p95_ms=3.684 p99_ms=3.972 max_ms=5.656 low1_fps=230.95 hitch33=0 hitch50=0 cpu_ms=0.5174 gpu_ms=2.7413 draw_calls=278.0 primitives=62579.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_boost_overlay.json
```

$ tools/dev/run_build builds/diag_gpu02b/diag_gpu02b.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --phase02-toggle=markers --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=gpu02b_tog_markers --out=results/diag_gpu02b/gpu02b_tog_markers.json --raw-samples

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=gpu02b_tog_markers preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6207 mean_ms=3.2224 median_ms=3.134 p95_ms=3.735 p99_ms=4.103 max_ms=8.336 low1_fps=217.57 hitch33=0 hitch50=0 cpu_ms=0.5375 gpu_ms=2.7717 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/gpu02b_tog_markers.json
```

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/copy_results.gd --
--only=diag_gpu02b --new` — exit 0; `COPY_RESULTS files=14 copied=8 unchanged=6 failed=0` (the three single-part runs
of session 2 and these five; each `identical=true sha256_equal=true`, `engine_build_type=release`,
`is_editor_build=false`, `simulation.hits=0.0`, `simulation.state_hash=6269d44a609a07bb`, `effects_at_cap=9/9`).

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/analyze_diag.gd --
--folder=diag_gpu02b --prefix=gpu02b_ --toggle` — exit 0:

```
TOGGLE gpu02b_tog_accent parts=accent pairs=49 gpu_hidden_minus_shown=+0.0020(se 0.0043) cpu_hidden_minus_shown=+0.0014(se 0.0050) frame_hidden_minus_shown=+0.0015(se 0.0075) gpu_shown=2.6872 gpu_hidden=2.6892
TOGGLE gpu02b_tog_all parts=sparks,pips,trail,accent,flow_panel,callouts,boost_overlay,markers pairs=49 gpu_hidden_minus_shown=-0.0226(se 0.0045) cpu_hidden_minus_shown=-0.0305(se 0.0030) frame_hidden_minus_shown=-0.0191(se 0.0063) gpu_shown=2.6918 gpu_hidden=2.6692
TOGGLE gpu02b_tog_boost_overlay parts=boost_overlay pairs=48 gpu_hidden_minus_shown=+0.0049(se 0.0037) cpu_hidden_minus_shown=-0.0095(se 0.0041) frame_hidden_minus_shown=-0.0046(se 0.0065) gpu_shown=2.7371 gpu_hidden=2.7420
TOGGLE gpu02b_tog_callouts parts=callouts pairs=48 gpu_hidden_minus_shown=+0.0007(se 0.0039) cpu_hidden_minus_shown=-0.0065(se 0.0051) frame_hidden_minus_shown=-0.0076(se 0.0076) gpu_shown=2.7398 gpu_hidden=2.7406
TOGGLE gpu02b_tog_flow_panel parts=flow_panel pairs=48 gpu_hidden_minus_shown=-0.0064(se 0.0041) cpu_hidden_minus_shown=-0.0169(se 0.0035) frame_hidden_minus_shown=-0.0129(se 0.0062) gpu_shown=2.7202 gpu_hidden=2.7137
TOGGLE gpu02b_tog_fx parts=sparks,pips,trail,accent pairs=48 gpu_hidden_minus_shown=-0.0183(se 0.0043) cpu_hidden_minus_shown=-0.0178(se 0.0058) frame_hidden_minus_shown=-0.0204(se 0.0077) gpu_shown=2.7204 gpu_hidden=2.7021
TOGGLE gpu02b_tog_hud parts=flow_panel,callouts,boost_overlay,markers pairs=48 gpu_hidden_minus_shown=-0.0042(se 0.0042) cpu_hidden_minus_shown=-0.0155(se 0.0039) frame_hidden_minus_shown=-0.0030(se 0.0063) gpu_shown=2.7413 gpu_hidden=2.7372
TOGGLE gpu02b_tog_markers parts=markers pairs=47 gpu_hidden_minus_shown=+0.0038(se 0.0032) cpu_hidden_minus_shown=-0.0078(se 0.0046) frame_hidden_minus_shown=-0.0024(se 0.0079) gpu_shown=2.7693 gpu_hidden=2.7731
TOGGLE gpu02b_tog_pips parts=pips pairs=48 gpu_hidden_minus_shown=-0.0083(se 0.0042) cpu_hidden_minus_shown=-0.0098(se 0.0035) frame_hidden_minus_shown=-0.0129(se 0.0057) gpu_shown=2.7382 gpu_hidden=2.7300
TOGGLE gpu02b_tog_sparks parts=sparks pairs=49 gpu_hidden_minus_shown=-0.0112(se 0.0045) cpu_hidden_minus_shown=-0.0113(se 0.0034) frame_hidden_minus_shown=-0.0144(se 0.0064) gpu_shown=2.7127 gpu_hidden=2.7014
TOGGLE gpu02b_tog_trail parts=trail pairs=48 gpu_hidden_minus_shown=+0.0002(se 0.0038) cpu_hidden_minus_shown=-0.0074(se 0.0046) frame_hidden_minus_shown=+0.0044(se 0.0077) gpu_shown=2.7528 gpu_hidden=2.7530
ANALYZE folder=diag_gpu02b runs=11 limit_ms=4.165
```

### 4.6 The isolated cost of each Phase 02 item at the proxy (density 1, render scale 2.0, diagnostic builds)

Render GPU time of drawing an item = minus `gpu_hidden_minus_shown` of its toggle run (4.4, 4.5; ± one standard
error); main-thread time = the `part_costs` record of `gpu02b_all_pc` against `gpu02b_l9_pc` (4.3). The camera
feedback is not a drawn node (it is the field of view of the boosts), so it has no toggle run: its render GPU time
comes from the rounds of section 2 (`cam` against `all` of the same round).

| Item | Render GPU time drawn (ms) | Main thread (µs per frame, mean) |
|---|---|---|
| Sparks (three tiers) | 0.0112 ± 0.0045 | in `flow_effects` 172.8 for the four FLOW effects together (341 in the slowest 1 %) |
| Pips (lit and unlit) | 0.0083 ± 0.0042 | (in `flow_effects`) |
| Trail | -0.0002 ± 0.0038 | (in `flow_effects`) |
| Accent band | -0.0020 ± 0.0043 | (in `flow_effects`) |
| The four FLOW effects together | 0.0183 ± 0.0043 | 172.8 |
| FLOW panel | 0.0064 ± 0.0041 | inside `hud_state` / `hud_advance`: no difference to `l9` (18.9 / 4.1 against 19.5 / 3.4) |
| Callouts | -0.0007 ± 0.0039 | (inside `hud_state` / `hud_advance`) |
| Boost overlay (speed lines, Overdrive flash) | -0.0049 ± 0.0037 | (inside `hud_state` / `hud_advance`) |
| Offscreen markers | -0.0038 ± 0.0032 | 47.4 (`markers`) |
| The four HUD parts together | 0.0042 ± 0.0042 | 47.4 + about 0 |
| Camera feedback (boost field of view) | r1 +0.0328, r2 -0.0277 (cam off minus all on; r3 ran in two sessions) | 4.7 (`camera` 38.4 against 33.7) |
| Cues (audio) | not drawn | 6.9 (`audio` 7.5 against 0.6) |
| All eight drawn items together | 0.0226 ± 0.0045 | 232.4 (sum of the parts 479.4 against 247.0) |

Read (not a judgement): the drawing of the Phase 02 items costs 0.023 ms of render GPU time at the proxy (about
0.8 % of its 2.7 to 2.85 ms), less than the drift of the render GPU time between runs of one session (2.69 to 2.77
ms over the eleven toggle runs, 16:35 to 16:46 UTC). The main thread spends 0.23 ms of each frame on them, mostly the
FLOW effects (0.17 ms) and the offscreen markers (0.05 ms), and the tail of the proxy is made of frames that the
main thread made long (4.1). The repair therefore lowers the main-thread cost of the FLOW effects and the markers.

## 5. Sessions 3 and 4 (2026-12-26): the optimisation at the root (no judged run)

### 5.1 What was changed (caps, counts, the corridor, gameplay, budgets and rules unchanged)

The FLOW effects (`scripts/racers/racer_effects_model.gd`, `racer_effects.gd`; two new shaders in `assets/effects/`):

- Before: in every frame and for each of the four racers, the model computed the place and the fade of every live
  particle on the CPU and wrote all instances (`write_instances`, 12 + 4 floats each), and the view handed every
  buffer to the rendering server (`MultiMesh.buffer`), whether or not anything had changed.
- Now an instance holds its particle as it was born (20 floats: transform, colour, custom data = velocity and
  birth for a spark, (0, 0, 0, birth) for a streak or band). `assets/effects/racer_effect_spark.gdshader` moves a
  spark from its place at the reference age (half its life) by the same ballistic arithmetic as
  `RacerEffectsModel.spark_position` and fades it; `racer_effect_fade.gdshader` fades streaks and bands. Both are
  unshaded, alpha-blended, both faces, no shadows (the drawing of the StandardMaterial3D before). One
  ShaderMaterial of each kind per racer gets the drawn race time `now` once per frame.
- A pool is written only in a frame in which one of its particles was born or died (or the colours changed), and a
  buffer is handed over only when its version moved. Session 4 added the write of the born particles alone: when
  the last write found a ring full (every slot alive; the sparks of one tier), a write after births visits only
  the born slots (the instance of a slot is the slot itself), which gives the same data as the pass over the pool
  (test below). Spark holders grow their bounds by the farthest a spark flies in its life (`extra_cull_margin`).
- The pips keep their StandardMaterial3D; their colours are set once in `configure`, their counts only when they
  change.

The offscreen markers (`scripts/ui/hud_offscreen_markers.gd`, `scripts/ui/race_hud.gd`; shared by the game and the
benchmark): the theme measures of `keep_clear` and `spread` are read once in `_init` instead of twice per call, and
`RaceHud.show_markers` fills one kept array of keep-out rects instead of making an array per frame.

### 5.2 Cost of the FLOW effects, editor binary, rendered (diagnostic, not a campaign number)

`probe_parts.gd` (this folder; the scenario of `tests/racers/probe_effects_cost.gd`: four racers, every FLOW effect
at its cap with the benchmark tunables, 3000 timed frames at 1/450 s of drawn time, `debug_build=true`), run as
`tools/dev/capture res://development/autonomy/evidence/02-phase02-performance-fix1-2/probe_parts.gd --disable-vsync
-- --mode=<full|write|advance> --label=<label>`. Microseconds per frame for the four racers. The session-3 lines
were read from the screen into the handover; their printed lines were not kept in a file:

| Code state | full (`show_frame`) mean / median / p99 / max | write (`advance` + `write_instances`) | advance |
|---|---|---|---|
| before (session 3, labels `before_<mode>`) | 235.1 / 203 / 392 / 698 | 181.6 / 169 / 282 / 534 | 32.5 / 32 / 53 / 194 |
| GPU-animated, writes on change (session 3, `after2_<mode>`) | 115.9 / 79 / 335 / 533 | 71.4 / 37 / 282 / 484 | 32.8 / 31 / 62 / 126 |
| plus the write of the born particles (session 4) | 90.8 / 79 / 236 / 400 | 48.9 / 38 / 167 / 340 | (not run) |

Session 4 printed lines:

$ tools/dev/capture res://development/autonomy/evidence/02-phase02-performance-fix1-2/probe_parts.gd --disable-vsync -- --mode=full --label=after3_full

```
PARTS_COST label=after3_full mode=full racers=4 frames=3000 mean_usec=90.8 median_usec=79 p99_usec=236 max_usec=400 debug_build=true
```

$ tools/dev/capture res://development/autonomy/evidence/02-phase02-performance-fix1-2/probe_parts.gd --disable-vsync -- --mode=write --label=after3_write

```
PARTS_COST label=after3_write mode=write racers=4 frames=3000 mean_usec=48.9 median_usec=38 p99_usec=167 max_usec=340 debug_build=true
```

(Each run printed the banner `Godot Engine v4.8.stable.steam.6b1d9928d` and `D3D12 12_0 - Forward+ - Using Device
#0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`.)

### 5.3 Before/after captures of the same frames (the effects are temporary art)

`capture_effects.gd` (this folder): the probe scenario drawn with a fixed step of drawn time, so a frame number is
the same moment in every run; frames 400 (charge 1 skid), 1250 (charge 2, boost), 2350 and 3290 (charge 3,
Overdrive with the accent band) saved as `captures_<label>/frame_<n>.png`, 1280x720. `compare_images.gd` counts the
differing pixels and writes `captures_diff/diff_<n>.png` (white = differs; the last comparison below).

- `--label=before` (session 3, the code before any change): `EFFECTS_CAPTURE_DONE label=before saved=4`; drawn
  instances per racer and multimesh (sparks tiers 1-3, pips tiers 1-3, unlit pips, trail, accent)
  `[24,0,0,1,0,0,2,20,0]` at 400, `[0,24,0,0,2,0,1,20,0]` at 1250, `[0,0,24,0,0,3,0,20,20]` at 2350 and 3290, the
  same for the four racers.
- `--label=after` (session 3, first GPU version): 0 / 1 / 1477 / 1549 pixels differed at 400 / 1250 / 2350 / 3290:
  the sparks of a racer were sorted under its accent band (the bounds of the instances came from the places of
  birth). Fixed by placing an instance at the reference age (`spark_reference`, shader uniform `reference_age`).
- `--label=after2` (session 3, fixed): before vs after2 0 / 1 / 0 / 4 pixels (single edge pixels, largest level
  214 and 233).
- Session 4, after the write of the born particles:

$ tools/dev/capture res://development/autonomy/evidence/02-phase02-performance-fix1-2/capture_effects.gd --resolution 1280x720 -- --label=after3

```
EFFECTS_CAPTURE label=after3 frame=400 size=1280x720 error=0 path=res://development/autonomy/evidence/02-phase02-performance-fix1-2/captures_after3/frame_400.png drawn=[24, 0, 0, 1, 0, 0, 2, 20, 0, 24, 0, 0, 1, 0, 0, 2, 20, 0, 24, 0, 0, 1, 0, 0, 2, 20, 0, 24, 0, 0, 1, 0, 0, 2, 20, 0]
EFFECTS_CAPTURE label=after3 frame=1250 size=1280x720 error=0 path=res://development/autonomy/evidence/02-phase02-performance-fix1-2/captures_after3/frame_1250.png drawn=[0, 24, 0, 0, 2, 0, 1, 20, 0, 0, 24, 0, 0, 2, 0, 1, 20, 0, 0, 24, 0, 0, 2, 0, 1, 20, 0, 0, 24, 0, 0, 2, 0, 1, 20, 0]
EFFECTS_CAPTURE label=after3 frame=2350 size=1280x720 error=0 path=res://development/autonomy/evidence/02-phase02-performance-fix1-2/captures_after3/frame_2350.png drawn=[0, 0, 24, 0, 0, 3, 0, 20, 20, 0, 0, 24, 0, 0, 3, 0, 20, 20, 0, 0, 24, 0, 0, 3, 0, 20, 20, 0, 0, 24, 0, 0, 3, 0, 20, 20]
EFFECTS_CAPTURE label=after3 frame=3290 size=1280x720 error=0 path=res://development/autonomy/evidence/02-phase02-performance-fix1-2/captures_after3/frame_3290.png drawn=[0, 0, 24, 0, 0, 3, 0, 20, 20, 0, 0, 24, 0, 0, 3, 0, 20, 20, 0, 0, 24, 0, 0, 3, 0, 20, 20, 0, 0, 24, 0, 0, 3, 0, 20, 20]
EFFECTS_CAPTURE_DONE label=after3 saved=4 engine=4.8-stable (steam)
```

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/compare_images.gd -- --before=after2 --after=after3

```
IMAGE_DIFF frame=400 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0
IMAGE_DIFF frame=1250 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0
IMAGE_DIFF frame=2350 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0
IMAGE_DIFF frame=3290 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0
IMAGE_DIFF_DONE before=after2 after=after3 frames=4 missing=0
```

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/compare_images.gd -- --before=before --after=after3

```
IMAGE_DIFF frame=400 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0
IMAGE_DIFF frame=1250 size=1280x720 pixels=921600 differing=1 beyond_2_levels=1 max_level=214
IMAGE_DIFF frame=2350 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0
IMAGE_DIFF frame=3290 size=1280x720 pixels=921600 differing=4 beyond_2_levels=4 max_level=233
IMAGE_DIFF_DONE before=before after=after3 frames=4 missing=0
```

Read: the drawn counts are the same in every capture, and the pictures of the same frames before the repair and
now differ in 0, 1, 0 and 4 of 921600 pixels (single pixels at the edge of a shape): no visible change of the FLOW
effects. `captures_before/` and `captures_after3/` are the before/after pair; `captures_diff/` marks the pixels.

### 5.4 Import and tests

Session 3: `tools/dev/import` exit 0 (no error line); `tools/dev/run_tests -- --filter=test_racer_effects` exit 0,
4 tests, failed=0 (the instance-data checks moved to the new contract; a test of the shader tunables, the custom
data, the bounds and of frames without births or deaths that hand nothing over).

Session 4: `tools/dev/import` — exit 0 at the start, and again after each change below (no `SCRIPT ERROR:` or
`Parse Error:` line; `update_scripts_classes | RacerEffectsModel`, then `HudOffscreenMarkers`, `RaceHud`).
New test `test_full_rings_write_the_born_particles_alone_with_the_data_of_the_whole_pass`
(`tests/racers/test_racer_effects.gd`): an Overdrive with the benchmark clocks fills every ring, then the tier and
the trail source change and the bands die; every 8th (now 16th) frame the instance data equals what each live
particle holds, and at the end it equals the data of a model that writes once (the pass over the whole pools).

$ tools/dev/run_tests -- --filter=test_racer_effects

```
RACER_EFFECTS_BORN_WRITES overdrive=94 total=124
TEST_SUITE res://tests/racers/test_racer_effects.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_effects.gd msec=434
TESTS_DURATION run_msec=6743 since_engine_start_msec=6974
TESTS_SUMMARY suites=1 tests=5 failed=0
```

$ tools/dev/run_tests (after the marker change; exit 0; the two `ERROR:` lines are the probes of
`test_scripted_race_runs.gd` and the missing-model case of `test_racer_visual.gd`, as in every run)

```
TEST_SUITE res://tests/racers/test_racer_effects.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_race_hud.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_hud_feedback.gd tests=5 failed=0 skipped=0
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59943 since_engine_start_msec=60138
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

`run_msec` before this repair: 59508 (EVF1 `run_tests_session10.log`, 866 tests); now 59943 (868 tests): under
60 s with a thin margin. The check of the new test was then thinned to every 16th frame.

Last change of the game before the export (session 4): the unused helper `_with_alpha` removed from
`scripts/racers/racer_effects.gd`. `tools/dev/import` exit 0 (no error line; `update_scripts_classes |
RacerEffects`); `tools/dev/run_tests -- --filter=tests/racers` exit 0, `suites=5 tests=28 failed=0`,
`RACER_EFFECTS_BORN_WRITES overdrive=94 total=124`, `run_msec=7134`.

## 6. The rule of the third repair campaign, written before its export and its first measured run

Written on 2026-12-26 in session 4 of this repair, after section 5 and before any build of this campaign was
exported or any run of it was measured. R1 to R14 (`EV3/COMMANDS.md` section 7), R16 to R20 (EVF1 section 3) and
R21 (EVF1 section 12) apply unchanged unless R22 changes them. Nothing below changes a target, a budget or a number
of sections 1 to 8 of `docs/PERFORMANCE_BUDGETS.md`, a limit of the Phase 00 or Phase 01 budget files, a count of
the corridor, a preset, a metric definition, the limit of R9 item 3 (the unreserved share, 4.165 ms) or the
statistic by which a point stays inside (the median of its warm p99).

### 6.1 The spread between sessions, measured before the rule

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/session_spread.gd

```
RUN label=gpu02_warmup started=2026-12-26T15:39:12 session=1 p99_ms=4.335
RUN label=gpu02_all_r1 started=2026-12-26T15:39:57 session=1 p99_ms=4.240
RUN label=gpu02_fx_r1 started=2026-12-26T15:40:25 session=1 p99_ms=4.197
RUN label=gpu02_hudfb_r1 started=2026-12-26T15:40:52 session=1 p99_ms=4.279
RUN label=gpu02_panel_r1 started=2026-12-26T15:42:19 session=1 p99_ms=4.276
RUN label=gpu02_cam_r1 started=2026-12-26T15:42:46 session=1 p99_ms=4.210
RUN label=gpu02_none_r1 started=2026-12-26T15:43:13 session=1 p99_ms=4.393
RUN label=gpu02_l9_r1 started=2026-12-26T15:43:46 session=1 p99_ms=4.039
RUN label=gpu02_l10_r1 started=2026-12-26T15:44:13 session=1 p99_ms=4.538
RUN label=gpu02_p01_r1 started=2026-12-26T15:44:40 session=1 p99_ms=4.015
RUN label=gpu02_p01_r2 started=2026-12-26T15:46:59 session=1 p99_ms=4.015
RUN label=gpu02_l10_r2 started=2026-12-26T15:47:26 session=1 p99_ms=4.292
RUN label=gpu02_l9_r2 started=2026-12-26T15:47:53 session=1 p99_ms=3.967
RUN label=gpu02_none_r2 started=2026-12-26T15:48:24 session=1 p99_ms=4.234
RUN label=gpu02_cam_r2 started=2026-12-26T15:48:51 session=1 p99_ms=4.454
RUN label=gpu02_panel_r2 started=2026-12-26T15:49:18 session=1 p99_ms=4.266
RUN label=gpu02_hudfb_r2 started=2026-12-26T15:49:50 session=1 p99_ms=4.390
RUN label=gpu02_fx_r2 started=2026-12-26T15:50:17 session=1 p99_ms=4.423
RUN label=gpu02_all_r2 started=2026-12-26T15:50:44 session=1 p99_ms=4.544
RUN label=gpu02_all_r3 started=2026-12-26T15:51:48 session=1 p99_ms=4.402
RUN label=gpu02_fx_r3 started=2026-12-26T15:52:15 session=1 p99_ms=4.157
RUN label=gpu02_hudfb_r3 started=2026-12-26T15:52:42 session=1 p99_ms=4.141
RUN label=gpu02_panel_r3 started=2026-12-26T16:11:45 session=2 p99_ms=3.856
RUN label=gpu02_cam_r3 started=2026-12-26T16:12:13 session=2 p99_ms=3.874
RUN label=gpu02_none_r3 started=2026-12-26T16:12:40 session=2 p99_ms=3.891
RUN label=gpu02_l9_r3 started=2026-12-26T16:13:15 session=2 p99_ms=3.902
RUN label=gpu02_l10_r3 started=2026-12-26T16:13:42 session=2 p99_ms=3.919
RUN label=gpu02_p01_r3 started=2026-12-26T16:14:09 session=2 p99_ms=3.909
CONFIG all s1_median=4.4020(n=3) one_session
CONFIG cam s1_median=4.3320(n=2) s2_median=3.8740(n=1) difference=0.4580
CONFIG fx s1_median=4.1970(n=3) one_session
CONFIG hudfb s1_median=4.2790(n=3) one_session
CONFIG l10 s1_median=4.4150(n=2) s2_median=3.9190(n=1) difference=0.4960
CONFIG l9 s1_median=4.0030(n=2) s2_median=3.9020(n=1) difference=0.1010
CONFIG none s1_median=4.3135(n=2) s2_median=3.8910(n=1) difference=0.4225
CONFIG p01 s1_median=4.0150(n=2) s2_median=3.9090(n=1) difference=0.1060
CONFIG panel s1_median=4.2710(n=2) s2_median=3.8560(n=1) difference=0.4150
SPREAD folder=diag_gpu02 sessions=2 gap_seconds=300 S_ms=0.4960 config=l10
```

Exit 0. The two worker sessions on one build (`diag_gpu02`) are 19 minutes apart; S = 0.496 ms (`l10`). For
comparison, not used: the release builds of the two earlier repair campaigns gave `density_1_scale2` 4.002 ms (first)
and 4.221 ms (second), entry 2 3.942 ms.

### 6.2 R22

**R22 The third repair campaign and the decision rule for close points.**
1. Why: section 5 changed code of the game (`scripts/racers/racer_effects.gd`, `racer_effects_model.gd`, the two
   shaders of `assets/effects/`, `scripts/ui/hud_offscreen_markers.gd`, `race_hud.gd`) and sections 1 and 4.2 the
   harness, after the export of R21; so by R16 item 2 and R21 item 2 both builds are exported again and every run
   is repeated. The result files of the earlier campaigns (EV3; EVF1 `bench/`, `bench2/` and their folders) stay
   unchanged; entry 3 quotes them only as superseded campaigns. The diagnostic runs of this repair
   (`diag_gpu02/`, `diag_gpu02b/`) enter no table.
2. Builds: `builds/perf_phase02_fix3/perf_phase02_fix3.exe` (release) and
   `builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe` (debug, the labelled memory source of R10),
   exported from this tree after the last change of the harness, the game and their data and before the first
   measured run (`tools/dev/export` first; if it is denied, the engine command of A-042). The freeze of R16 item 2
   applies: if a file of the harness, the game or their data must change after this export, both builds are
   exported again and every run is repeated.
3. Files: as R21 item 3, into `bench3/`, `bench3_debug/`, `preflight3/` and `captures3/` of this folder, copied
   byte for byte by `copy_results.gd` of this folder. Labels and `--out=results/<label>.json` as R16; the extra
   warm runs of item 6 are labelled `<configuration>_warm4` to `<configuration>_warm9`.
4. Log: every run of this campaign is logged once in section 7 of this log, in the form of EVF1 section 13 (`$
   <command>` and its `BENCH_RESULT` line); the tables script pairs the files of `bench3/` and `bench3_debug/` with
   the lines of section 7 alone.
5. Plan, order, conditions, validity, configurations and run counts: R21 item 5 (R16 item 5 with R4, R7, R10, R18
   and R19), with the additions of items 6 and 7. The step cost of R11 (a) is measured again after the last
   rendered run (`--out=<EV>/step_cost3.log`).
6. **Close points.** A point judged by R9 items 1 to 3 (`baseline`, `p01_composition`, and every sweep point at
   density 4 or below at either render scale) is *close* when the median of its first three warm p99 values
   (block 1) lies within S = 0.496 ms (section 6.1) of 4.165 ms, that is from 3.669 to 4.661 ms, both included. A
   close point gets six more warm runs and no cold run: three in **block 2**, right after the block-1 runs of the
   three configurations of R19 (the last configurations before `races` in the order of R16 item 5), and three in
   **block 3**, at the start of a later worker session of this repair (a session with a higher number than the one
   that ran block 2). Its verdict: it stays inside when the median of all its nine warm p99 values is at most 4.165
   ms. A point that is not close is decided by its three warm runs (R7 unchanged). R1 and R2 apply to every run of
   every block; no run is dropped, replaced or repeated because of its result.
7. **Sweeps, budget density and order.** In block 1 a sweep goes on past a close point as if it stayed inside, and
   ends at the first point that does not stay inside by its three warm runs and is not close (above density 4 no
   point is close: R7 unchanged), or after density 64; at render scale 1.0 it runs up to the last density run at
   render scale 2.0 (R7). The budget density of R7 is decided from the verdicts after block 3; if a close point does
   not stay inside, the points above it are reported but cannot raise the budget density. So `races_d<bd>` (R18)
   runs after block 3, in the later session, and the step cost after it; `races` and `races_debug` keep their
   places after block 2. R18 derives its budget from the nine warm runs that it names (the block-1 runs of
   `density_<bd>_scale1` and `density_<bd>_scale2`, and `races_d<bd>`); extra warm runs of item 6 are shown beside
   them. Every comparison of R12 (a) to (d), R18 and R19 item 2 that names a configuration is run on every warm run
   of it, the extra ones of item 6 included.
8. If no point is close, blocks 2 and 3 are empty and the campaign runs in the order of R16 item 5.
9. Verdict: R20 on this campaign alone, with the verdicts of item 6. If the gate is not passed, G6 is recorded as
   not passed (OPEN, KI-071) with the isolated per-item costs and the next fix, and this repair returns blocked with
   the blocker kind deferrable (owner decision D-030). No limit, budget, target, statistic or count of the corridor
   is changed to pass, and this rule is not changed after any outcome of this campaign is seen.

## 7. The third repair campaign (R22): builds, preflight and the measured runs

### 7.0 Session 4: the builds

`builds/perf_phase02_fix3/README.txt` and `builds/perf_phase02_fix3_debug/README.txt` written first (folders of
their own, no `override.cfg`). No file of the harness, the game or their data was changed after section 5.4; the
last edits before the export were this log (section 6), `session_spread.gd` of this folder, the handover and the
two READMEs.

`tools/dev/export release "Windows Desktop" perf_phase02_fix3` — **denied** by the permission rules of the session.
The engine command of A-042 was used (R22 item 2):

`tools/dev/godot --headless --export-release "Windows Desktop" builds/perf_phase02_fix3/perf_phase02_fix3.exe` —
exit 0; 88.6 KB of output kept by the tool outside the repository (not readable by this session); its first lines:
the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, `first_scan_filesystem` `[ DONE ]`, `savepack | Started
Packing (102 steps)`, `Storing File: res://.godot/imported/placeholder_racer.glb-...scn`, `...-racer_effects.res`,
`res://assets/effects/racer_effect_fade.gdshader`, `res://assets/effects/racer_effect_spark.gdshader`,
`res://assets/environments/stress_corridor/crowd_figure.gdshader`, `...-feedback_cues.res`, the budget files.

`tools/dev/godot --headless --export-debug "Windows Desktop" builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe`
— exit 0; 88.6 KB kept outside the repository; the same first lines.

`ls -la builds/perf_phase02_fix3 builds/perf_phase02_fix3_debug`: `perf_phase02_fix3.exe` 104,544,768 bytes,
`perf_phase02_fix3.pck` 2,527,000, `README.txt` 586; `perf_phase02_fix3_debug.exe` 98,569,728,
`perf_phase02_fix3_debug.console.exe` 193,225, `perf_phase02_fix3_debug.pck` 2,527,000, `README.txt` 384 (all
2026-12-26 19:21). `git diff HEAD --stat -- project.godot export_presets.cfg` — exit 0, no output.

Preflight (not measurements; files in `preflight3/`, no table; each printed first the banner `Godot Engine
v4.8.stable.official.6b1d9928d` and `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`):

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm --label=preflight_release --out=results/preflight/preflight_release.json

```
PREFLIGHT_RESULT (printed as BENCH_RESULT) valid=true label=preflight_release preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1401 mean_ms=2.1417 median_ms=1.76 p95_ms=3.279 p99_ms=4.182 max_ms=48.595 low1_fps=55.69 hitch33=1 hitch50=0 cpu_ms=0.5381 gpu_ms=1.018 draw_calls=277.0 primitives=54288.0 hash=9ce9234277b4 out=<outside-res>/preflight_release.json
```

$ tools/dev/run_build builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm --label=preflight_debug --out=results/preflight/preflight_debug.json

```
PREFLIGHT_RESULT (printed as BENCH_RESULT) valid=true label=preflight_debug preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1312 mean_ms=2.2875 median_ms=1.917 p95_ms=3.448 p99_ms=5.812 max_ms=38.688 low1_fps=54.57 hitch33=1 hitch50=0 cpu_ms=0.5793 gpu_ms=1.0199 draw_calls=277.0 primitives=54288.0 hash=9ce9234277b4 out=<outside-res>/preflight_debug.json
```

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/copy_results.gd --
--only=preflight3` — exit 0, `COPY_RESULTS files=2 copied=2 unchanged=0 failed=0`; both `identical=true
sha256_equal=true`, `engine_build_type=release` / `debug`, `is_editor_build=false`,
`flow_effects.config=res://resources/benchmark/stress_racer_effects.tres`, `simulation.hits=0.0`,
`simulation.state_hash=00ccb8d9a693900b` (the hash of the preflights of the earlier repair campaigns, EVF1 sections
4 and 13.0), `effects_at_cap=0/9` (3 s from the start, as there). Started 17:22:40 and 17:22:53 UTC.

### 7.1 The measured runs, block 1 (exported release build `perf_phase02_fix3` unless stated)

Each run: `$ <command>` and its `BENCH_RESULT` line, once, in the order of R16 item 5 and R22. Every run below exited
0 and printed, before that line, the banner `Godot Engine v4.8.stable.official.6b1d9928d -
https://godotengine.org` and `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`.

#### 7.1.1 `baseline`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=baseline_cold1 --out=results/baseline_cold1.json

```
BENCH_RESULT valid=true label=baseline_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10368 mean_ms=1.9292 median_ms=1.853 p95_ms=2.622 p99_ms=2.992 max_ms=4.846 low1_fps=297.13 hitch33=0 hitch50=0 cpu_ms=0.5128 gpu_ms=0.8807 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/baseline_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm1 --out=results/baseline_warm1.json

```
BENCH_RESULT valid=true label=baseline_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10295 mean_ms=1.9429 median_ms=1.857 p95_ms=2.651 p99_ms=3.095 max_ms=5.813 low1_fps=287.08 hitch33=0 hitch50=0 cpu_ms=0.5186 gpu_ms=0.8868 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm2 --out=results/baseline_warm2.json

```
BENCH_RESULT valid=true label=baseline_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10369 mean_ms=1.9289 median_ms=1.853 p95_ms=2.6 p99_ms=2.974 max_ms=5.252 low1_fps=304.98 hitch33=0 hitch50=0 cpu_ms=0.5153 gpu_ms=0.8915 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm3 --out=results/baseline_warm3.json --capture=results/baseline.png

```
BENCH_RESULT valid=true label=baseline_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10374 mean_ms=1.9282 median_ms=1.847 p95_ms=2.618 p99_ms=2.995 max_ms=5.329 low1_fps=302.64 hitch33=0 hitch50=0 cpu_ms=0.5151 gpu_ms=0.8937 draw_calls=278.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm3.json
```

#### 7.1.2 `p01_composition`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=p01_composition_cold1 --out=results/p01_composition_cold1.json

```
BENCH_RESULT valid=true label=p01_composition_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11977 mean_ms=1.67 median_ms=1.59 p95_ms=2.304 p99_ms=2.679 max_ms=4.961 low1_fps=331.2 hitch33=0 hitch50=0 cpu_ms=0.468 gpu_ms=0.8895 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm1 --out=results/p01_composition_warm1.json

```
BENCH_RESULT valid=true label=p01_composition_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12143 mean_ms=1.6471 median_ms=1.573 p95_ms=2.284 p99_ms=2.586 max_ms=3.783 low1_fps=350.66 hitch33=0 hitch50=0 cpu_ms=0.463 gpu_ms=0.8932 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm2 --out=results/p01_composition_warm2.json

```
BENCH_RESULT valid=true label=p01_composition_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11958 mean_ms=1.6727 median_ms=1.593 p95_ms=2.301 p99_ms=2.676 max_ms=3.75 low1_fps=342.42 hitch33=0 hitch50=0 cpu_ms=0.4685 gpu_ms=0.8937 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm3 --out=results/p01_composition_warm3.json

```
BENCH_RESULT valid=true label=p01_composition_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11990 mean_ms=1.6681 median_ms=1.589 p95_ms=2.29 p99_ms=2.635 max_ms=4.447 low1_fps=345.44 hitch33=0 hitch50=0 cpu_ms=0.4681 gpu_ms=0.8935 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm3.json
```

#### 7.1.3 `layers_1_track`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_1_track_cold1 --out=results/layers_1_track_cold1.json

```
BENCH_RESULT valid=true label=layers_1_track_cold1 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=23175 mean_ms=0.863 median_ms=0.826 p95_ms=1.117 p99_ms=1.299 max_ms=2.243 low1_fps=681.11 hitch33=0 hitch50=0 cpu_ms=0.2018 gpu_ms=0.6072 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm1 --out=results/layers_1_track_warm1.json

```
BENCH_RESULT valid=true label=layers_1_track_warm1 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23424 mean_ms=0.8538 median_ms=0.821 p95_ms=1.107 p99_ms=1.288 max_ms=1.958 low1_fps=698.71 hitch33=0 hitch50=0 cpu_ms=0.197 gpu_ms=0.6162 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm2 --out=results/layers_1_track_warm2.json

```
BENCH_RESULT valid=true label=layers_1_track_warm2 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23207 mean_ms=0.8618 median_ms=0.823 p95_ms=1.129 p99_ms=1.323 max_ms=2.406 low1_fps=655.46 hitch33=0 hitch50=0 cpu_ms=0.1988 gpu_ms=0.6222 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm3 --out=results/layers_1_track_warm3.json

```
BENCH_RESULT valid=true label=layers_1_track_warm3 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23409 mean_ms=0.8544 median_ms=0.822 p95_ms=1.113 p99_ms=1.274 max_ms=1.987 low1_fps=714.42 hitch33=0 hitch50=0 cpu_ms=0.1965 gpu_ms=0.6251 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm3.json
```

#### 7.1.4 `layers_2_facades`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_2_facades_cold1 --out=results/layers_2_facades_cold1.json

```
BENCH_RESULT valid=true label=layers_2_facades_cold1 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=19519 mean_ms=1.0247 median_ms=0.983 p95_ms=1.376 p99_ms=1.52 max_ms=2.724 low1_fps=587.29 hitch33=0 hitch50=0 cpu_ms=0.2406 gpu_ms=0.7995 draw_calls=102.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm1 --out=results/layers_2_facades_warm1.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm1 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19369 mean_ms=1.0326 median_ms=0.992 p95_ms=1.389 p99_ms=1.52 max_ms=2.195 low1_fps=602.22 hitch33=0 hitch50=0 cpu_ms=0.2415 gpu_ms=0.8088 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm2 --out=results/layers_2_facades_warm2.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm2 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19173 mean_ms=1.0432 median_ms=0.999 p95_ms=1.408 p99_ms=1.556 max_ms=2.592 low1_fps=581.95 hitch33=0 hitch50=0 cpu_ms=0.2409 gpu_ms=0.8144 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm3 --out=results/layers_2_facades_warm3.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm3 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19188 mean_ms=1.0423 median_ms=1.002 p95_ms=1.402 p99_ms=1.527 max_ms=2.314 low1_fps=606.85 hitch33=0 hitch50=0 cpu_ms=0.2411 gpu_ms=0.8187 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm3.json
```

#### 7.1.5 `layers_3_crowd`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_3_crowd_cold1 --out=results/layers_3_crowd_cold1.json

```
BENCH_RESULT valid=true label=layers_3_crowd_cold1 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=19310 mean_ms=1.0358 median_ms=0.991 p95_ms=1.379 p99_ms=1.526 max_ms=2.823 low1_fps=585.49 hitch33=0 hitch50=0 cpu_ms=0.2568 gpu_ms=0.8056 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm1 --out=results/layers_3_crowd_warm1.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm1 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19078 mean_ms=1.0484 median_ms=1.005 p95_ms=1.397 p99_ms=1.556 max_ms=2.889 low1_fps=570.41 hitch33=0 hitch50=0 cpu_ms=0.2575 gpu_ms=0.8185 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm2 --out=results/layers_3_crowd_warm2.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm2 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18965 mean_ms=1.0546 median_ms=1.011 p95_ms=1.409 p99_ms=1.55 max_ms=2.501 low1_fps=582.31 hitch33=0 hitch50=0 cpu_ms=0.2573 gpu_ms=0.8246 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm3 --out=results/layers_3_crowd_warm3.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm3 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18827 mean_ms=1.0623 median_ms=1.017 p95_ms=1.418 p99_ms=1.592 max_ms=3.087 low1_fps=554.75 hitch33=0 hitch50=0 cpu_ms=0.2597 gpu_ms=0.8271 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm3.json
```

#### 7.1.6 `layers_4_skyline`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_4_skyline_cold1 --out=results/layers_4_skyline_cold1.json

```
BENCH_RESULT valid=true label=layers_4_skyline_cold1 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=18527 mean_ms=1.0795 median_ms=1.033 p95_ms=1.419 p99_ms=1.59 max_ms=3.172 low1_fps=541.87 hitch33=0 hitch50=0 cpu_ms=0.2779 gpu_ms=0.84 draw_calls=131.0 primitives=46765.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm1 --out=results/layers_4_skyline_warm1.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm1 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17925 mean_ms=1.1158 median_ms=1.06 p95_ms=1.466 p99_ms=1.706 max_ms=2.763 low1_fps=522.95 hitch33=0 hitch50=0 cpu_ms=0.2875 gpu_ms=0.8492 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm2 --out=results/layers_4_skyline_warm2.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm2 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18187 mean_ms=1.0997 median_ms=1.053 p95_ms=1.445 p99_ms=1.611 max_ms=2.686 low1_fps=545.69 hitch33=0 hitch50=0 cpu_ms=0.2792 gpu_ms=0.8574 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm3 --out=results/layers_4_skyline_warm3.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm3 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18307 mean_ms=1.0925 median_ms=1.049 p95_ms=1.448 p99_ms=1.644 max_ms=2.618 low1_fps=539.33 hitch33=0 hitch50=0 cpu_ms=0.2771 gpu_ms=0.8616 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm3.json
```

Session 4 stops here (supervisor, context). The campaign continues in session 5 with `layers_5_train` (R22 item 6:
the session boundary inside block 1 changes no run; each run is a process of its own).

Session 5 (2026-12-26) continues block 1 on the same builds; no file of the harness, the game or their data was
changed between the sessions.

#### 7.1.7 `layers_5_train`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_5_train_cold1 --out=results/layers_5_train_cold1.json

```
BENCH_RESULT valid=true label=layers_5_train_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=17875 mean_ms=1.1189 median_ms=1.083 p95_ms=1.388 p99_ms=1.648 max_ms=2.582 low1_fps=513.7 hitch33=0 hitch50=0 cpu_ms=0.2993 gpu_ms=0.8296 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm1 --out=results/layers_5_train_warm1.json

```
BENCH_RESULT valid=true label=layers_5_train_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17861 mean_ms=1.1198 median_ms=1.088 p95_ms=1.388 p99_ms=1.563 max_ms=2.423 low1_fps=580.77 hitch33=0 hitch50=0 cpu_ms=0.3005 gpu_ms=0.8349 draw_calls=147.0 primitives=47030.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm2 --out=results/layers_5_train_warm2.json

```
BENCH_RESULT valid=true label=layers_5_train_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17902 mean_ms=1.1173 median_ms=1.085 p95_ms=1.395 p99_ms=1.553 max_ms=2.546 low1_fps=573.67 hitch33=0 hitch50=0 cpu_ms=0.2976 gpu_ms=0.8409 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm3 --out=results/layers_5_train_warm3.json

```
BENCH_RESULT valid=true label=layers_5_train_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17838 mean_ms=1.1212 median_ms=1.086 p95_ms=1.41 p99_ms=1.566 max_ms=2.302 low1_fps=580.53 hitch33=0 hitch50=0 cpu_ms=0.2991 gpu_ms=0.8464 draw_calls=147.0 primitives=47023.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm3.json
```

#### 7.1.8 `layers_6_racers`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_6_racers_cold1 --out=results/layers_6_racers_cold1.json

```
BENCH_RESULT valid=true label=layers_6_racers_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14678 mean_ms=1.3626 median_ms=1.341 p95_ms=1.642 p99_ms=1.918 max_ms=3.072 low1_fps=439.99 hitch33=0 hitch50=0 cpu_ms=0.3808 gpu_ms=0.8802 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm1 --out=results/layers_6_racers_warm1.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14441 mean_ms=1.385 median_ms=1.347 p95_ms=1.735 p99_ms=2.137 max_ms=3.231 low1_fps=402.23 hitch33=0 hitch50=0 cpu_ms=0.3849 gpu_ms=0.8828 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm2 --out=results/layers_6_racers_warm2.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14521 mean_ms=1.3774 median_ms=1.348 p95_ms=1.681 p99_ms=1.974 max_ms=3.269 low1_fps=421.32 hitch33=0 hitch50=0 cpu_ms=0.3839 gpu_ms=0.8875 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm3 --out=results/layers_6_racers_warm3.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14689 mean_ms=1.3616 median_ms=1.339 p95_ms=1.653 p99_ms=1.928 max_ms=3.31 low1_fps=438.79 hitch33=0 hitch50=0 cpu_ms=0.3754 gpu_ms=0.8899 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm3.json
```

#### 7.1.9 `layers_7_simulation`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_7_simulation_cold1 --out=results/layers_7_simulation_cold1.json

```
BENCH_RESULT valid=true label=layers_7_simulation_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14591 mean_ms=1.3707 median_ms=1.342 p95_ms=1.669 p99_ms=1.915 max_ms=2.957 low1_fps=464.1 hitch33=0 hitch50=0 cpu_ms=0.3801 gpu_ms=0.887 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm1 --out=results/layers_7_simulation_warm1.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14547 mean_ms=1.375 median_ms=1.34 p95_ms=1.705 p99_ms=1.965 max_ms=3.307 low1_fps=452.83 hitch33=0 hitch50=0 cpu_ms=0.3803 gpu_ms=0.8897 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm2 --out=results/layers_7_simulation_warm2.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14447 mean_ms=1.3845 median_ms=1.348 p95_ms=1.707 p99_ms=1.996 max_ms=3.546 low1_fps=442.98 hitch33=0 hitch50=0 cpu_ms=0.3807 gpu_ms=0.8909 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm3 --out=results/layers_7_simulation_warm3.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14561 mean_ms=1.3735 median_ms=1.341 p95_ms=1.689 p99_ms=1.949 max_ms=2.835 low1_fps=459.39 hitch33=0 hitch50=0 cpu_ms=0.38 gpu_ms=0.8947 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm3.json
```

#### 7.1.10 `layers_8_hud`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_8_hud_cold1 --out=results/layers_8_hud_cold1.json

```
BENCH_RESULT valid=true label=layers_8_hud_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12922 mean_ms=1.5479 median_ms=1.473 p95_ms=2.165 p99_ms=2.54 max_ms=4.232 low1_fps=345.5 hitch33=0 hitch50=0 cpu_ms=0.4469 gpu_ms=0.8844 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm1 --out=results/layers_8_hud_warm1.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12997 mean_ms=1.539 median_ms=1.468 p95_ms=2.163 p99_ms=2.485 max_ms=3.761 low1_fps=364.2 hitch33=0 hitch50=0 cpu_ms=0.4447 gpu_ms=0.8875 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm2 --out=results/layers_8_hud_warm2.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12905 mean_ms=1.5499 median_ms=1.472 p95_ms=2.166 p99_ms=2.534 max_ms=4.786 low1_fps=350.28 hitch33=0 hitch50=0 cpu_ms=0.4464 gpu_ms=0.8909 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm3 --out=results/layers_8_hud_warm3.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12965 mean_ms=1.5427 median_ms=1.472 p95_ms=2.159 p99_ms=2.476 max_ms=5.21 low1_fps=357.1 hitch33=0 hitch50=0 cpu_ms=0.4483 gpu_ms=0.8937 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm3.json
```

#### 7.1.11 `layers_9_fx`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_9_fx_cold1 --out=results/layers_9_fx_cold1.json

```
BENCH_RESULT valid=true label=layers_9_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12007 mean_ms=1.6659 median_ms=1.587 p95_ms=2.309 p99_ms=2.676 max_ms=4.567 low1_fps=336.89 hitch33=0 hitch50=0 cpu_ms=0.465 gpu_ms=0.8935 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm1 --out=results/layers_9_fx_warm1.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12034 mean_ms=1.6621 median_ms=1.588 p95_ms=2.287 p99_ms=2.603 max_ms=3.998 low1_fps=349.86 hitch33=0 hitch50=0 cpu_ms=0.4687 gpu_ms=0.8969 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm2 --out=results/layers_9_fx_warm2.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11979 mean_ms=1.6697 median_ms=1.59 p95_ms=2.296 p99_ms=2.645 max_ms=3.751 low1_fps=349.49 hitch33=0 hitch50=0 cpu_ms=0.4683 gpu_ms=0.8979 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm3 --out=results/layers_9_fx_warm3.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12083 mean_ms=1.6553 median_ms=1.58 p95_ms=2.31 p99_ms=2.637 max_ms=3.91 low1_fps=348.5 hitch33=0 hitch50=0 cpu_ms=0.4659 gpu_ms=0.9006 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm3.json
```

#### 7.1.12 `layers_10_flow_fx`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_10_flow_fx_cold1 --out=results/layers_10_flow_fx_cold1.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10375 mean_ms=1.9279 median_ms=1.842 p95_ms=2.621 p99_ms=3.093 max_ms=5.267 low1_fps=280.74 hitch33=0 hitch50=0 cpu_ms=0.5136 gpu_ms=0.8965 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm1 --out=results/layers_10_flow_fx_warm1.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10385 mean_ms=1.9259 median_ms=1.843 p95_ms=2.639 p99_ms=3.051 max_ms=5.964 low1_fps=288.32 hitch33=0 hitch50=0 cpu_ms=0.5162 gpu_ms=0.8966 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm2 --out=results/layers_10_flow_fx_warm2.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10386 mean_ms=1.9259 median_ms=1.844 p95_ms=2.616 p99_ms=3.002 max_ms=5.078 low1_fps=297.02 hitch33=0 hitch50=0 cpu_ms=0.513 gpu_ms=0.8985 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm3 --out=results/layers_10_flow_fx_warm3.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10279 mean_ms=1.9458 median_ms=1.847 p95_ms=2.677 p99_ms=3.199 max_ms=5.46 low1_fps=266.92 hitch33=0 hitch50=0 cpu_ms=0.5221 gpu_ms=0.8994 draw_calls=278.0 primitives=62593.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm3.json
```

#### 7.1.13 `quality_medium`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_medium_cold1 --out=results/quality_medium_cold1.json

```
BENCH_RESULT valid=true label=quality_medium_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11495 mean_ms=1.7399 median_ms=1.647 p95_ms=2.428 p99_ms=2.873 max_ms=5.181 low1_fps=306.6 hitch33=0 hitch50=0 cpu_ms=0.4382 gpu_ms=0.6029 draw_calls=239.0 primitives=46724.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm1 --out=results/quality_medium_warm1.json

```
BENCH_RESULT valid=true label=quality_medium_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11746 mean_ms=1.7029 median_ms=1.626 p95_ms=2.353 p99_ms=2.676 max_ms=4.623 low1_fps=333.75 hitch33=0 hitch50=0 cpu_ms=0.4269 gpu_ms=0.601 draw_calls=239.0 primitives=46724.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm2 --out=results/quality_medium_warm2.json

```
BENCH_RESULT valid=true label=quality_medium_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11683 mean_ms=1.7121 median_ms=1.635 p95_ms=2.381 p99_ms=2.739 max_ms=4.974 low1_fps=328.29 hitch33=0 hitch50=0 cpu_ms=0.4303 gpu_ms=0.6034 draw_calls=239.0 primitives=46724.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm3 --out=results/quality_medium_warm3.json

```
BENCH_RESULT valid=true label=quality_medium_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11720 mean_ms=1.7065 median_ms=1.627 p95_ms=2.378 p99_ms=2.742 max_ms=4.682 low1_fps=331.35 hitch33=0 hitch50=0 cpu_ms=0.4274 gpu_ms=0.6024 draw_calls=239.0 primitives=46724.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm3.json
```

#### 7.1.14 `quality_low`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_low_cold1 --out=results/quality_low_cold1.json

```
BENCH_RESULT valid=true label=quality_low_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12745 mean_ms=1.5694 median_ms=1.491 p95_ms=2.2 p99_ms=2.636 max_ms=4.85 low1_fps=332.93 hitch33=0 hitch50=0 cpu_ms=0.3745 gpu_ms=0.4234 draw_calls=213.0 primitives=37937.0 hash=9ce9234277b4 out=<outside-res>/quality_low_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm1 --out=results/quality_low_warm1.json

```
BENCH_RESULT valid=true label=quality_low_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12410 mean_ms=1.6116 median_ms=1.522 p95_ms=2.28 p99_ms=2.71 max_ms=4.592 low1_fps=320.64 hitch33=0 hitch50=0 cpu_ms=0.3865 gpu_ms=0.4253 draw_calls=213.0 primitives=37939.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm2 --out=results/quality_low_warm2.json

```
BENCH_RESULT valid=true label=quality_low_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12755 mean_ms=1.568 median_ms=1.495 p95_ms=2.212 p99_ms=2.558 max_ms=5.058 low1_fps=354.53 hitch33=0 hitch50=0 cpu_ms=0.3747 gpu_ms=0.4211 draw_calls=213.0 primitives=37939.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm3 --out=results/quality_low_warm3.json

```
BENCH_RESULT valid=true label=quality_low_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12523 mean_ms=1.5972 median_ms=1.512 p95_ms=2.26 p99_ms=2.726 max_ms=5.374 low1_fps=319.65 hitch33=0 hitch50=0 cpu_ms=0.3834 gpu_ms=0.4242 draw_calls=213.0 primitives=37939.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm3.json
```

#### 7.1.15 `res_720p`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1280x720 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=res_720p_cold1 --out=results/res_720p_cold1.json

```
BENCH_RESULT valid=true label=res_720p_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1280x720 frames=10504 mean_ms=1.9042 median_ms=1.827 p95_ms=2.589 p99_ms=2.968 max_ms=5.304 low1_fps=305.03 hitch33=0 hitch50=0 cpu_ms=0.5106 gpu_ms=0.5575 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/res_720p_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm1 --out=results/res_720p_warm1.json

```
BENCH_RESULT valid=true label=res_720p_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=10394 mean_ms=1.9245 median_ms=1.845 p95_ms=2.611 p99_ms=2.973 max_ms=5.204 low1_fps=301.73 hitch33=0 hitch50=0 cpu_ms=0.5124 gpu_ms=0.563 draw_calls=279.0 primitives=62593.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm2 --out=results/res_720p_warm2.json

```
BENCH_RESULT valid=true label=res_720p_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=10338 mean_ms=1.9349 median_ms=1.852 p95_ms=2.609 p99_ms=2.997 max_ms=5.025 low1_fps=303.73 hitch33=0 hitch50=0 cpu_ms=0.5201 gpu_ms=0.5634 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm3 --out=results/res_720p_warm3.json

```
BENCH_RESULT valid=true label=res_720p_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=10359 mean_ms=1.9307 median_ms=1.846 p95_ms=2.64 p99_ms=3.121 max_ms=5.37 low1_fps=278.16 hitch33=0 hitch50=0 cpu_ms=0.5149 gpu_ms=0.5633 draw_calls=279.0 primitives=62595.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm3.json
```

#### 7.1.16 `density_1_scale2`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_1_scale2_cold1 --out=results/density_1_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_1_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6289 mean_ms=3.1806 median_ms=3.106 p95_ms=3.67 p99_ms=3.918 max_ms=5.507 low1_fps=241.91 hitch33=0 hitch50=0 cpu_ms=0.5215 gpu_ms=2.7263 draw_calls=278.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm1 --out=results/density_1_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6253 mean_ms=3.1985 median_ms=3.121 p95_ms=3.69 p99_ms=3.951 max_ms=5.983 low1_fps=240.19 hitch33=0 hitch50=0 cpu_ms=0.5185 gpu_ms=2.7465 draw_calls=279.0 primitives=62594.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm2 --out=results/density_1_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6240 mean_ms=3.2052 median_ms=3.122 p95_ms=3.704 p99_ms=3.97 max_ms=5.866 low1_fps=233.57 hitch33=0 hitch50=0 cpu_ms=0.528 gpu_ms=2.7575 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm3 --out=results/density_1_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6218 mean_ms=3.2167 median_ms=3.138 p95_ms=3.714 p99_ms=3.979 max_ms=5.325 low1_fps=239.8 hitch33=0 hitch50=0 cpu_ms=0.5205 gpu_ms=2.7583 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm3.json
```

Block-1 median of the warm p99 (3.951, 3.970, 3.979) = 3.970 ms: inside 4.165 by its three runs and close by R22 item 6
(3.669 to 4.661), so `density_1_scale2` gets block 2 and block 3. Its verdict comes from the median of nine.

#### 7.1.17 `density_0p5_scale2`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_0p5_scale2_cold1 --out=results/density_0p5_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6355 mean_ms=3.1473 median_ms=3.07 p95_ms=3.646 p99_ms=3.905 max_ms=5.676 low1_fps=241.7 hitch33=0 hitch50=0 cpu_ms=0.5225 gpu_ms=2.6998 draw_calls=278.0 primitives=53278.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm1 --out=results/density_0p5_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6334 mean_ms=3.1581 median_ms=3.08 p95_ms=3.63 p99_ms=3.92 max_ms=5.369 low1_fps=240.48 hitch33=0 hitch50=0 cpu_ms=0.521 gpu_ms=2.7045 draw_calls=279.0 primitives=53249.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm2 --out=results/density_0p5_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6329 mean_ms=3.1602 median_ms=3.085 p95_ms=3.655 p99_ms=3.91 max_ms=5.561 low1_fps=244.52 hitch33=0 hitch50=0 cpu_ms=0.5184 gpu_ms=2.7107 draw_calls=279.0 primitives=53280.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm3 --out=results/density_0p5_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6291 mean_ms=3.1793 median_ms=3.1 p95_ms=3.678 p99_ms=3.996 max_ms=5.261 low1_fps=234.6 hitch33=0 hitch50=0 cpu_ms=0.5235 gpu_ms=2.72 draw_calls=278.0 primitives=53278.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm3.json
```

Block-1 median of the warm p99 (3.920, 3.910, 3.996) = 3.920 ms: inside by its three runs and close (R22 item 6), so
`density_0p5_scale2` gets block 2 and block 3.

#### 7.1.18 `density_2_scale2`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_2_scale2_cold1 --out=results/density_2_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_2_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6148 mean_ms=3.2535 median_ms=3.176 p95_ms=3.744 p99_ms=4.01 max_ms=5.419 low1_fps=232.9 hitch33=0 hitch50=0 cpu_ms=0.5173 gpu_ms=2.7871 draw_calls=281.0 primitives=81375.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm1 --out=results/density_2_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6129 mean_ms=3.2636 median_ms=3.187 p95_ms=3.748 p99_ms=3.996 max_ms=5.793 low1_fps=240.77 hitch33=0 hitch50=0 cpu_ms=0.5183 gpu_ms=2.8017 draw_calls=281.0 primitives=81377.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm2 --out=results/density_2_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6097 mean_ms=3.2806 median_ms=3.206 p95_ms=3.761 p99_ms=4.015 max_ms=5.624 low1_fps=236.35 hitch33=0 hitch50=0 cpu_ms=0.5181 gpu_ms=2.8184 draw_calls=281.0 primitives=81375.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm3 --out=results/density_2_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6100 mean_ms=3.2789 median_ms=3.205 p95_ms=3.768 p99_ms=4.046 max_ms=5.072 low1_fps=237.81 hitch33=0 hitch50=0 cpu_ms=0.5258 gpu_ms=2.8165 draw_calls=281.0 primitives=81375.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm3.json
```

Block-1 median of the warm p99 (3.996, 4.015, 4.046) = 4.015 ms: inside by its three runs and close (R22 item 6), so
`density_2_scale2` gets block 2 and block 3.

#### 7.1.19 `density_4_scale2`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_4_scale2_cold1 --out=results/density_4_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_4_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6029 mean_ms=3.3175 median_ms=3.24 p95_ms=3.805 p99_ms=4.089 max_ms=6.316 low1_fps=227.28 hitch33=0 hitch50=0 cpu_ms=0.531 gpu_ms=2.8464 draw_calls=282.0 primitives=118752.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm1 --out=results/density_4_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5984 mean_ms=3.3424 median_ms=3.264 p95_ms=3.825 p99_ms=4.091 max_ms=6.654 low1_fps=230.91 hitch33=0 hitch50=0 cpu_ms=0.5273 gpu_ms=2.8686 draw_calls=282.0 primitives=118753.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm2 --out=results/density_4_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5955 mean_ms=3.3589 median_ms=3.284 p95_ms=3.841 p99_ms=4.144 max_ms=6.854 low1_fps=230.51 hitch33=0 hitch50=0 cpu_ms=0.5254 gpu_ms=2.8817 draw_calls=282.0 primitives=118752.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm3 --out=results/density_4_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6029 mean_ms=3.3173 median_ms=3.242 p95_ms=3.811 p99_ms=4.031 max_ms=5.311 low1_fps=235.1 hitch33=0 hitch50=0 cpu_ms=0.5225 gpu_ms=2.8477 draw_calls=282.0 primitives=118752.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm3.json
```

Block-1 median of the warm p99 (4.091, 4.144, 4.031) = 4.091 ms: inside by its three runs and close (R22 item 6), so
`density_4_scale2` gets block 2 and block 3; the sweep at render scale 2.0 goes on to density 8 (R22 item 7).

#### 7.1.20 `density_8_scale2`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_8_scale2_cold1 --out=results/density_8_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_8_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=5800 mean_ms=3.4485 median_ms=3.367 p95_ms=3.935 p99_ms=4.203 max_ms=6.568 low1_fps=224.68 hitch33=0 hitch50=0 cpu_ms=0.5278 gpu_ms=2.9638 draw_calls=282.0 primitives=194821.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm1 --out=results/density_8_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_8_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5776 mean_ms=3.4633 median_ms=3.383 p95_ms=3.951 p99_ms=4.236 max_ms=5.837 low1_fps=226.08 hitch33=0 hitch50=0 cpu_ms=0.5261 gpu_ms=2.9813 draw_calls=282.0 primitives=194807.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm2 --out=results/density_8_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_8_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5740 mean_ms=3.4846 median_ms=3.407 p95_ms=3.974 p99_ms=4.245 max_ms=5.301 low1_fps=223.26 hitch33=0 hitch50=0 cpu_ms=0.5283 gpu_ms=2.9949 draw_calls=282.0 primitives=194790.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm3 --out=results/density_8_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_8_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5733 mean_ms=3.489 median_ms=3.414 p95_ms=3.984 p99_ms=4.267 max_ms=7.094 low1_fps=222.78 hitch33=0 hitch50=0 cpu_ms=0.5239 gpu_ms=3.0035 draw_calls=282.0 primitives=194802.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_warm3.json
```

Block-1 median of the warm p99 (4.236, 4.245, 4.267) = 4.245 ms > 4.165: `density_8_scale2` does not stay inside, and
above density 4 no point is close (R22 item 7, R7 unchanged), so the sweep at render scale 2.0 ends here (run in
full). The sweep at render scale 1.0 runs densities 0.5, 2, 4 and 8 (density 1 is `baseline`), ending earlier at its
own first point that does not stay inside (R7).

#### 7.1.21 `density_0p5_scale1`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_0p5_scale1_cold1 --out=results/density_0p5_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10366 mean_ms=1.9296 median_ms=1.843 p95_ms=2.624 p99_ms=3.045 max_ms=5.295 low1_fps=278.7 hitch33=0 hitch50=0 cpu_ms=0.5116 gpu_ms=0.8763 draw_calls=278.0 primitives=53278.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm1 --out=results/density_0p5_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10337 mean_ms=1.9351 median_ms=1.851 p95_ms=2.64 p99_ms=3.037 max_ms=4.763 low1_fps=291.44 hitch33=0 hitch50=0 cpu_ms=0.5188 gpu_ms=0.8778 draw_calls=278.0 primitives=53278.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm2 --out=results/density_0p5_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10300 mean_ms=1.9419 median_ms=1.858 p95_ms=2.628 p99_ms=3.056 max_ms=4.991 low1_fps=279.59 hitch33=0 hitch50=0 cpu_ms=0.5189 gpu_ms=0.8785 draw_calls=278.0 primitives=53278.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm3 --out=results/density_0p5_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10269 mean_ms=1.9476 median_ms=1.861 p95_ms=2.666 p99_ms=3.12 max_ms=5.391 low1_fps=280.65 hitch33=0 hitch50=0 cpu_ms=0.5206 gpu_ms=0.8793 draw_calls=278.0 primitives=53278.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm3.json
```

#### 7.1.22 `density_2_scale1`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_2_scale1_cold1 --out=results/density_2_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_2_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10295 mean_ms=1.9429 median_ms=1.862 p95_ms=2.653 p99_ms=3.024 max_ms=5.645 low1_fps=296.86 hitch33=0 hitch50=0 cpu_ms=0.5204 gpu_ms=0.9204 draw_calls=281.0 primitives=81375.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm1 --out=results/density_2_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10402 mean_ms=1.9227 median_ms=1.838 p95_ms=2.625 p99_ms=3.054 max_ms=6.057 low1_fps=290.04 hitch33=0 hitch50=0 cpu_ms=0.5095 gpu_ms=0.9206 draw_calls=281.0 primitives=81375.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm2 --out=results/density_2_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10209 mean_ms=1.9594 median_ms=1.868 p95_ms=2.685 p99_ms=3.243 max_ms=5.804 low1_fps=267.91 hitch33=0 hitch50=0 cpu_ms=0.5241 gpu_ms=0.9236 draw_calls=281.0 primitives=81375.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm3 --out=results/density_2_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10358 mean_ms=1.9309 median_ms=1.852 p95_ms=2.632 p99_ms=3.015 max_ms=5.357 low1_fps=301.45 hitch33=0 hitch50=0 cpu_ms=0.5131 gpu_ms=0.9243 draw_calls=281.0 primitives=81377.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm3.json
```

#### 7.1.23 `density_4_scale1`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_4_scale1_cold1 --out=results/density_4_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_4_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10248 mean_ms=1.9516 median_ms=1.861 p95_ms=2.692 p99_ms=3.236 max_ms=5.454 low1_fps=272.1 hitch33=0 hitch50=0 cpu_ms=0.5235 gpu_ms=0.9569 draw_calls=282.0 primitives=118753.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm1 --out=results/density_4_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10319 mean_ms=1.9384 median_ms=1.85 p95_ms=2.638 p99_ms=3.108 max_ms=5.809 low1_fps=275.58 hitch33=0 hitch50=0 cpu_ms=0.5134 gpu_ms=0.9584 draw_calls=282.0 primitives=118753.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm2 --out=results/density_4_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10353 mean_ms=1.932 median_ms=1.853 p95_ms=2.611 p99_ms=3.067 max_ms=5.419 low1_fps=290.06 hitch33=0 hitch50=0 cpu_ms=0.5126 gpu_ms=0.9615 draw_calls=282.0 primitives=118753.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm3 --out=results/density_4_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10313 mean_ms=1.9395 median_ms=1.852 p95_ms=2.626 p99_ms=3.058 max_ms=7.293 low1_fps=290.62 hitch33=0 hitch50=0 cpu_ms=0.5211 gpu_ms=0.9611 draw_calls=282.0 primitives=118748.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm3.json
```

#### 7.1.24 `density_8_scale1`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_8_scale1_cold1 --out=results/density_8_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_8_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10304 mean_ms=1.941 median_ms=1.849 p95_ms=2.655 p99_ms=3.166 max_ms=5.275 low1_fps=273.7 hitch33=0 hitch50=0 cpu_ms=0.5136 gpu_ms=1.0361 draw_calls=282.0 primitives=194788.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm1 --out=results/density_8_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_8_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10353 mean_ms=1.9319 median_ms=1.85 p95_ms=2.62 p99_ms=3.118 max_ms=5.629 low1_fps=274.69 hitch33=0 hitch50=0 cpu_ms=0.5086 gpu_ms=1.0379 draw_calls=282.0 primitives=194790.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm2 --out=results/density_8_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_8_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10303 mean_ms=1.9412 median_ms=1.855 p95_ms=2.635 p99_ms=3.058 max_ms=5.873 low1_fps=290.43 hitch33=0 hitch50=0 cpu_ms=0.5165 gpu_ms=1.0399 draw_calls=282.0 primitives=194807.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm3 --out=results/density_8_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_8_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10398 mean_ms=1.9235 median_ms=1.85 p95_ms=2.579 p99_ms=3.007 max_ms=4.6 low1_fps=293.55 hitch33=0 hitch50=0 cpu_ms=0.509 gpu_ms=1.0399 draw_calls=282.0 primitives=194788.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_warm3.json
```

The sweep at render scale 1.0 is complete (densities 0.5 to 8 inside by their three warm runs; none is close). Next
the three configurations of R19, then block 2.

#### 7.1.25 `d4_p01_composition`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_p01_composition_cold1 --out=results/d4_p01_composition_cold1.json

```
BENCH_RESULT valid=true label=d4_p01_composition_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11820 mean_ms=1.6922 median_ms=1.608 p95_ms=2.323 p99_ms=2.679 max_ms=4.281 low1_fps=338.5 hitch33=0 hitch50=0 cpu_ms=0.4763 gpu_ms=0.9533 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm1 --out=results/d4_p01_composition_warm1.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11943 mean_ms=1.6747 median_ms=1.593 p95_ms=2.324 p99_ms=2.698 max_ms=4.79 low1_fps=328.86 hitch33=0 hitch50=0 cpu_ms=0.4686 gpu_ms=0.9581 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm2 --out=results/d4_p01_composition_warm2.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11953 mean_ms=1.6733 median_ms=1.597 p95_ms=2.289 p99_ms=2.641 max_ms=4.053 low1_fps=345.41 hitch33=0 hitch50=0 cpu_ms=0.4674 gpu_ms=0.9595 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm3 --out=results/d4_p01_composition_warm3.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11816 mean_ms=1.6929 median_ms=1.604 p95_ms=2.336 p99_ms=2.729 max_ms=4.445 low1_fps=332.39 hitch33=0 hitch50=0 cpu_ms=0.4731 gpu_ms=0.96 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm3.json
```

#### 7.1.26 `d4_layers_9_fx`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_layers_9_fx_cold1 --out=results/d4_layers_9_fx_cold1.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11938 mean_ms=1.6755 median_ms=1.596 p95_ms=2.311 p99_ms=2.694 max_ms=4.809 low1_fps=319.0 hitch33=0 hitch50=0 cpu_ms=0.473 gpu_ms=0.9552 draw_calls=270.0 primitives=116739.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm1 --out=results/d4_layers_9_fx_warm1.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11937 mean_ms=1.6757 median_ms=1.591 p95_ms=2.327 p99_ms=2.735 max_ms=4.679 low1_fps=321.82 hitch33=0 hitch50=0 cpu_ms=0.473 gpu_ms=0.9596 draw_calls=270.0 primitives=116739.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm2 --out=results/d4_layers_9_fx_warm2.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11960 mean_ms=1.6725 median_ms=1.593 p95_ms=2.313 p99_ms=2.692 max_ms=4.489 low1_fps=329.18 hitch33=0 hitch50=0 cpu_ms=0.4694 gpu_ms=0.9625 draw_calls=270.0 primitives=116739.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm3 --out=results/d4_layers_9_fx_warm3.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11935 mean_ms=1.6758 median_ms=1.594 p95_ms=2.323 p99_ms=2.733 max_ms=4.436 low1_fps=323.01 hitch33=0 hitch50=0 cpu_ms=0.4688 gpu_ms=0.9644 draw_calls=270.0 primitives=116739.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm3.json
```

#### 7.1.27 `d4_layers_10_flow_fx`

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_layers_10_flow_fx_cold1 --out=results/d4_layers_10_flow_fx_cold1.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10420 mean_ms=1.9195 median_ms=1.833 p95_ms=2.607 p99_ms=3.003 max_ms=5.52 low1_fps=300.06 hitch33=0 hitch50=0 cpu_ms=0.5107 gpu_ms=0.9576 draw_calls=282.0 primitives=118753.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm1 --out=results/d4_layers_10_flow_fx_warm1.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10385 mean_ms=1.9259 median_ms=1.845 p95_ms=2.599 p99_ms=3.03 max_ms=5.08 low1_fps=302.15 hitch33=0 hitch50=0 cpu_ms=0.5164 gpu_ms=0.9606 draw_calls=282.0 primitives=118762.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm2 --out=results/d4_layers_10_flow_fx_warm2.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10097 mean_ms=1.981 median_ms=1.88 p95_ms=2.75 p99_ms=3.424 max_ms=5.798 low1_fps=257.78 hitch33=0 hitch50=0 cpu_ms=0.5255 gpu_ms=0.9589 draw_calls=282.0 primitives=118754.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm3 --out=results/d4_layers_10_flow_fx_warm3.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10076 mean_ms=1.9851 median_ms=1.906 p95_ms=2.675 p99_ms=3.092 max_ms=5.093 low1_fps=295.82 hitch33=0 hitch50=0 cpu_ms=0.5331 gpu_ms=0.9602 draw_calls=282.0 primitives=118753.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm3.json
```

Block 1 ends here. Close points by R22 item 6 (block-1 median warm p99 within 3.669 to 4.661 ms): `density_1_scale2`
(3.970), `density_0p5_scale2` (3.920), `density_2_scale2` (4.015), `density_4_scale2` (4.091). Not close: `baseline`
(2.995), `p01_composition` (2.635), `density_0p5_scale1` (3.056), `density_2_scale1` (3.054), `density_4_scale1`
(3.067); `density_8_scale1` (3.058) and `density_8_scale2` (4.245) lie above density 4 (R7).

### 7.2 Block 2 (R22 item 6): three more warm runs of each close point

Order, fixed here before the first run of the block (R22 leaves it open): the close points in the order in which
block 1 ran them (R16 item 5), three consecutive warm runs each: `density_1_scale2` warm4 to warm6,
`density_0p5_scale2` warm4 to warm6, `density_2_scale2` warm4 to warm6, `density_4_scale2` warm4 to warm6. Each
command equals the block-1 warm command of the point with only the label and the output file changed.

#### 7.2.1 `density_1_scale2` (block 2)

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm4 --out=results/density_1_scale2_warm4.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm4 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6025 mean_ms=3.3197 median_ms=3.202 p95_ms=3.901 p99_ms=4.122 max_ms=5.233 low1_fps=234.66 hitch33=0 hitch50=0 cpu_ms=0.5365 gpu_ms=2.8129 draw_calls=278.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm4.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm5 --out=results/density_1_scale2_warm5.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm5 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6136 mean_ms=3.2595 median_ms=3.156 p95_ms=3.815 p99_ms=4.07 max_ms=4.961 low1_fps=235.01 hitch33=0 hitch50=0 cpu_ms=0.5243 gpu_ms=2.7827 draw_calls=279.0 primitives=62595.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm5.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm6 --out=results/density_1_scale2_warm6.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm6 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6209 mean_ms=3.2214 median_ms=3.146 p95_ms=3.707 p99_ms=3.955 max_ms=5.013 low1_fps=242.87 hitch33=0 hitch50=0 cpu_ms=0.5167 gpu_ms=2.7605 draw_calls=278.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm6.json
```

#### 7.2.2 `density_0p5_scale2` (block 2)

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm4 --out=results/density_0p5_scale2_warm4.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm4 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6344 mean_ms=3.1526 median_ms=3.071 p95_ms=3.652 p99_ms=3.941 max_ms=5.465 low1_fps=234.63 hitch33=0 hitch50=0 cpu_ms=0.5418 gpu_ms=2.7129 draw_calls=278.0 primitives=53277.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm4.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm5 --out=results/density_0p5_scale2_warm5.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm5 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6284 mean_ms=3.1832 median_ms=3.107 p95_ms=3.674 p99_ms=3.929 max_ms=5.19 low1_fps=240.94 hitch33=0 hitch50=0 cpu_ms=0.5212 gpu_ms=2.726 draw_calls=278.0 primitives=53278.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm5.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm6 --out=results/density_0p5_scale2_warm6.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm6 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6271 mean_ms=3.1897 median_ms=3.112 p95_ms=3.678 p99_ms=3.998 max_ms=5.271 low1_fps=234.85 hitch33=0 hitch50=0 cpu_ms=0.5204 gpu_ms=2.7363 draw_calls=278.0 primitives=53279.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm6.json
```

#### 7.2.3 `density_2_scale2` (block 2)

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm4 --out=results/density_2_scale2_warm4.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm4 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6148 mean_ms=3.2535 median_ms=3.171 p95_ms=3.741 p99_ms=4.046 max_ms=5.832 low1_fps=230.01 hitch33=0 hitch50=0 cpu_ms=0.5254 gpu_ms=2.7919 draw_calls=281.0 primitives=81377.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm4.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm5 --out=results/density_2_scale2_warm5.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm5 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6101 mean_ms=3.2784 median_ms=3.201 p95_ms=3.757 p99_ms=3.998 max_ms=5.907 low1_fps=234.92 hitch33=0 hitch50=0 cpu_ms=0.5259 gpu_ms=2.8147 draw_calls=281.0 primitives=81375.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm5.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm6 --out=results/density_2_scale2_warm6.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm6 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6087 mean_ms=3.286 median_ms=3.208 p95_ms=3.778 p99_ms=4.054 max_ms=5.98 low1_fps=231.08 hitch33=0 hitch50=0 cpu_ms=0.52 gpu_ms=2.8174 draw_calls=281.0 primitives=81377.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm6.json
```

#### 7.2.4 `density_4_scale2` (block 2)

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm4 --out=results/density_4_scale2_warm4.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm4 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6007 mean_ms=3.3299 median_ms=3.256 p95_ms=3.796 p99_ms=4.058 max_ms=5.233 low1_fps=235.46 hitch33=0 hitch50=0 cpu_ms=0.5191 gpu_ms=2.8531 draw_calls=282.0 primitives=118752.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm4.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm5 --out=results/density_4_scale2_warm5.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm5 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5967 mean_ms=3.3522 median_ms=3.28 p95_ms=3.829 p99_ms=4.092 max_ms=5.226 low1_fps=235.28 hitch33=0 hitch50=0 cpu_ms=0.5218 gpu_ms=2.8769 draw_calls=282.0 primitives=118746.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm5.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm6 --out=results/density_4_scale2_warm6.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm6 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5921 mean_ms=3.3781 median_ms=3.284 p95_ms=3.923 p99_ms=4.32 max_ms=5.635 low1_fps=221.11 hitch33=0 hitch50=0 cpu_ms=0.5258 gpu_ms=2.8932 draw_calls=282.0 primitives=118752.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm6.json
```

Block 2 ends here. Block 3 (warm7 to warm9 of the same four points, same order) runs at the start of a later worker
session (R22 item 6), then `races_d<bd>` and the step cost (R22 item 7).

### 7.3 `races` and `races_debug` (R16 item 5, R10; after block 2 by R22 item 7)

#### 7.3.1 `races` (release build)

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_cold1 --out=results/races_cold1.json

```
BENCH_RESULT valid=true label=races_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=177228 mean_ms=1.862 median_ms=1.778 p95_ms=2.6 p99_ms=3.062 max_ms=78.406 low1_fps=283.57 hitch33=1 hitch50=1 cpu_ms=0.4871 gpu_ms=0.8989 draw_calls=257.0 primitives=59984.0 hash=9ce9234277b4 out=<outside-res>/races_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm1 --out=results/races_warm1.json

```
BENCH_RESULT valid=true label=races_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=179352 mean_ms=1.84 median_ms=1.762 p95_ms=2.553 p99_ms=2.981 max_ms=32.655 low1_fps=295.17 hitch33=0 hitch50=0 cpu_ms=0.4826 gpu_ms=0.9029 draw_calls=257.0 primitives=59983.0 hash=9ce9234277b4 out=<outside-res>/races_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm2 --out=results/races_warm2.json

```
BENCH_RESULT valid=true label=races_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=177068 mean_ms=1.8637 median_ms=1.778 p95_ms=2.601 p99_ms=3.078 max_ms=29.557 low1_fps=283.64 hitch33=0 hitch50=0 cpu_ms=0.4883 gpu_ms=0.9027 draw_calls=257.0 primitives=59983.0 hash=9ce9234277b4 out=<outside-res>/races_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm3 --out=results/races_warm3.json

```
BENCH_RESULT valid=true label=races_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=175691 mean_ms=1.8783 median_ms=1.792 p95_ms=2.62 p99_ms=3.112 max_ms=38.651 low1_fps=279.06 hitch33=1 hitch50=0 cpu_ms=0.4919 gpu_ms=0.9021 draw_calls=257.0 primitives=59984.0 hash=9ce9234277b4 out=<outside-res>/races_warm3.json
```

#### 7.3.2 `races_debug` (debug build `perf_phase02_fix3_debug`, the labelled memory source of R10)

$ tools/dev/run_build builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_debug_cold1 --out=results/races_debug_cold1.json

```
BENCH_RESULT valid=true label=races_debug_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=165237 mean_ms=1.9971 median_ms=1.908 p95_ms=2.823 p99_ms=3.28 max_ms=28.531 low1_fps=267.18 hitch33=0 hitch50=0 cpu_ms=0.509 gpu_ms=0.895 draw_calls=257.0 primitives=59984.0 hash=9ce9234277b4 out=<outside-res>/races_debug_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm1 --out=results/races_debug_warm1.json

```
BENCH_RESULT valid=true label=races_debug_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=166562 mean_ms=1.9813 median_ms=1.895 p95_ms=2.804 p99_ms=3.26 max_ms=24.396 low1_fps=268.36 hitch33=0 hitch50=0 cpu_ms=0.5086 gpu_ms=0.8958 draw_calls=257.0 primitives=59985.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm2 --out=results/races_debug_warm2.json

```
BENCH_RESULT valid=true label=races_debug_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=165164 mean_ms=1.998 median_ms=1.911 p95_ms=2.818 p99_ms=3.283 max_ms=23.61 low1_fps=267.41 hitch33=0 hitch50=0 cpu_ms=0.5142 gpu_ms=0.8945 draw_calls=257.0 primitives=59985.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm3 --out=results/races_debug_warm3.json

```
BENCH_RESULT valid=true label=races_debug_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=166525 mean_ms=1.9817 median_ms=1.897 p95_ms=2.8 p99_ms=3.244 max_ms=24.041 low1_fps=270.18 hitch33=0 hitch50=0 cpu_ms=0.5057 gpu_ms=0.8974 draw_calls=257.0 primitives=59985.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm3.json
```

Session 5 runs no more measured runs: block 3 belongs to a later worker session (R22 item 6), and `races_d<bd>` and
the step cost follow it (R22 item 7). The tree stays frozen (R22 item 2): no file of the harness, the game or their
data changes before block 3.

### 7.4 Session 5: copies of the files so far (R22 item 3; no measurement)

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/copy_results.gd --
--only=bench3` — exit 0 (the tool reported no failure; the script exits 1 on any failed copy). Its 59.1 KB of output
(one `COPIED` line per file) was kept by the tool outside the repository and could not be read by this session; its
first lines: `SOURCE res://builds/perf_phase02_fix3/results *.json files=124 -> bench3`, then `COPIED
baseline_cold1.json bytes=22550 identical=true sha256_equal=true run.started_utc=2026-12-26T17:23:19
valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false preset=stress_flow
run_kind=cold ... flow_effects.config=res://resources/benchmark/stress_racer_effects.tres simulation.hits=0.0
simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9` and the same for `baseline_warm1` and `baseline_warm2`.
The check of every copy is the run that follows:

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/copy_results.gd -- --only=bench3 --new

```
SOURCE res://builds/perf_phase02_fix3/results *.json files=124 -> bench3
COPY_RESULTS files=124 copied=0 unchanged=124 failed=0
```

Exit 0: all 124 files of `bench3/` (108 of block 1, 12 of block 2, 4 of `races`) have the SHA-256 of their source.

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/copy_results.gd -- --only=bench3_debug

```
SOURCE res://builds/perf_phase02_fix3_debug/results *.json files=4 -> bench3_debug
COPIED races_debug_cold1.json bytes=27830 identical=true sha256_equal=true run.started_utc=2026-12-26T18:57:17 valid_render_measurement=true engine_build_type=debug is_debug_build=true is_editor_build=false preset=stress_flow run_kind=cold density=1.0 render_scale={ "requested": 1.0, "applied": 1.0 } flow_fx=on audio=on phase02_off=<missing> flow_effects.config=res://resources/benchmark/stress_racer_effects.tres simulation.hits=0.0 simulation.state_hash=1a1bcb1655b9c436 effects_at_cap=9/9
COPIED races_debug_warm1.json bytes=27823 identical=true sha256_equal=true run.started_utc=2026-12-26T19:03:00 valid_render_measurement=true engine_build_type=debug is_debug_build=true is_editor_build=false preset=stress_flow run_kind=warm density=1.0 render_scale={ "requested": 1.0, "applied": 1.0 } flow_fx=on audio=on phase02_off=<missing> flow_effects.config=res://resources/benchmark/stress_racer_effects.tres simulation.hits=0.0 simulation.state_hash=1a1bcb1655b9c436 effects_at_cap=9/9
COPIED races_debug_warm2.json bytes=27818 identical=true sha256_equal=true run.started_utc=2026-12-26T19:08:43 valid_render_measurement=true engine_build_type=debug is_debug_build=true is_editor_build=false preset=stress_flow run_kind=warm density=1.0 render_scale={ "requested": 1.0, "applied": 1.0 } flow_fx=on audio=on phase02_off=<missing> flow_effects.config=res://resources/benchmark/stress_racer_effects.tres simulation.hits=0.0 simulation.state_hash=1a1bcb1655b9c436 effects_at_cap=9/9
COPIED races_debug_warm3.json bytes=27829 identical=true sha256_equal=true run.started_utc=2026-12-26T19:14:25 valid_render_measurement=true engine_build_type=debug is_debug_build=true is_editor_build=false preset=stress_flow run_kind=warm density=1.0 render_scale={ "requested": 1.0, "applied": 1.0 } flow_fx=on audio=on phase02_off=<missing> flow_effects.config=res://resources/benchmark/stress_racer_effects.tres simulation.hits=0.0 simulation.state_hash=1a1bcb1655b9c436 effects_at_cap=9/9
COPY_RESULTS files=4 copied=4 unchanged=0 failed=0
```

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/copy_results.gd -- --only=captures3

```
SOURCE res://builds/perf_phase02_fix3/results *.png files=1 -> captures3
COPIED baseline.png bytes=1789205 identical=true sha256_equal=true 
COPY_RESULTS files=1 copied=1 unchanged=0 failed=0
```

All three exit 0 (each began with the banner `Godot Engine v4.8.stable.steam.6b1d9928d`). After block 3 and
`races_d<bd>`, `-- --only=bench3 --new` copies the new files alone.

### 7.5 Block 3 (R22 item 6), session 6

Worker session 6 of this repair (block 2 ran in session 5). Block 3 is the first thing this session runs: before it,
only reads of files and `git status --short` (which shows no new file of the harness, the game, their data or the
tests since the export of section 7.0). Order as block 2: `density_1_scale2` warm7 to warm9, `density_0p5_scale2`
warm7 to warm9, `density_2_scale2` warm7 to warm9, `density_4_scale2` warm7 to warm9. Each command equals the
block-1 warm command of the point with only the label and the output file changed. The tree is still the frozen tree
of the export (R22 item 2).

#### 7.5.1 `density_1_scale2` (block 3)

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm7 --out=results/density_1_scale2_warm7.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm7 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6385 mean_ms=3.1328 median_ms=3.058 p95_ms=3.597 p99_ms=3.841 max_ms=5.454 low1_fps=242.67 hitch33=0 hitch50=0 cpu_ms=0.5201 gpu_ms=2.6888 draw_calls=278.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm7.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm8 --out=results/density_1_scale2_warm8.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm8 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6307 mean_ms=3.1711 median_ms=3.097 p95_ms=3.637 p99_ms=3.911 max_ms=5.366 low1_fps=244.65 hitch33=0 hitch50=0 cpu_ms=0.5173 gpu_ms=2.7185 draw_calls=279.0 primitives=62593.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm8.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm9 --out=results/density_1_scale2_warm9.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm9 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6286 mean_ms=3.1823 median_ms=3.103 p95_ms=3.674 p99_ms=3.944 max_ms=5.935 low1_fps=240.05 hitch33=0 hitch50=0 cpu_ms=0.5187 gpu_ms=2.7301 draw_calls=279.0 primitives=62594.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm9.json
```

#### 7.5.2 `density_0p5_scale2` (block 3)

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm7 --out=results/density_0p5_scale2_warm7.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm7 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6379 mean_ms=3.1353 median_ms=3.061 p95_ms=3.625 p99_ms=3.904 max_ms=5.233 low1_fps=241.27 hitch33=0 hitch50=0 cpu_ms=0.5324 gpu_ms=2.6968 draw_calls=278.0 primitives=53277.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm7.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm8 --out=results/density_0p5_scale2_warm8.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm8 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6354 mean_ms=3.1477 median_ms=3.07 p95_ms=3.64 p99_ms=3.892 max_ms=5.792 low1_fps=244.47 hitch33=0 hitch50=0 cpu_ms=0.518 gpu_ms=2.7006 draw_calls=278.0 primitives=53278.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm8.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm9 --out=results/density_0p5_scale2_warm9.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm9 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6316 mean_ms=3.167 median_ms=3.087 p95_ms=3.661 p99_ms=3.917 max_ms=5.179 low1_fps=243.87 hitch33=0 hitch50=0 cpu_ms=0.5174 gpu_ms=2.7151 draw_calls=278.0 primitives=53278.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm9.json
```

#### 7.5.3 `density_2_scale2` (block 3)

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm7 --out=results/density_2_scale2_warm7.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm7 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6162 mean_ms=3.2461 median_ms=3.17 p95_ms=3.729 p99_ms=4.006 max_ms=5.01 low1_fps=239.14 hitch33=0 hitch50=0 cpu_ms=0.5213 gpu_ms=2.7852 draw_calls=281.0 primitives=81347.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm7.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm8 --out=results/density_2_scale2_warm8.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm8 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6155 mean_ms=3.2497 median_ms=3.175 p95_ms=3.736 p99_ms=3.982 max_ms=5.163 low1_fps=239.17 hitch33=0 hitch50=0 cpu_ms=0.5271 gpu_ms=2.7949 draw_calls=281.0 primitives=81375.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm8.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm9 --out=results/density_2_scale2_warm9.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm9 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6110 mean_ms=3.2737 median_ms=3.192 p95_ms=3.772 p99_ms=4.063 max_ms=6.143 low1_fps=230.9 hitch33=0 hitch50=0 cpu_ms=0.5259 gpu_ms=2.8098 draw_calls=281.0 primitives=81375.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm9.json
```

#### 7.5.4 `density_4_scale2` (block 3)

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm7 --out=results/density_4_scale2_warm7.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm7 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6030 mean_ms=3.3171 median_ms=3.242 p95_ms=3.779 p99_ms=4.049 max_ms=5.051 low1_fps=235.26 hitch33=0 hitch50=0 cpu_ms=0.5249 gpu_ms=2.8467 draw_calls=282.0 primitives=118760.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm7.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm8 --out=results/density_4_scale2_warm8.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm8 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6021 mean_ms=3.3219 median_ms=3.247 p95_ms=3.805 p99_ms=4.04 max_ms=6.202 low1_fps=234.07 hitch33=0 hitch50=0 cpu_ms=0.519 gpu_ms=2.8541 draw_calls=282.0 primitives=118753.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm8.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm9 --out=results/density_4_scale2_warm9.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm9 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5953 mean_ms=3.3601 median_ms=3.279 p95_ms=3.84 p99_ms=4.107 max_ms=5.224 low1_fps=233.34 hitch33=0 hitch50=0 cpu_ms=0.5196 gpu_ms=2.8834 draw_calls=282.0 primitives=118747.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm9.json
```

Block 3 ends here; every run exited 0 and printed the banner and device lines of section 7.1 first.

#### 7.5.5 The verdicts of the close points (R22 item 6) and the budget density (R7 with R22 item 7)

The nine warm p99 values of each close point, sorted (block 1, 2 and 3 values from sections 7.1, 7.2 and 7.5); the
verdict is the median (the fifth value) against 4.165 ms. The tables script (section 9) checks the same from the files.

| Point | Nine warm p99 values, sorted (ms) | Median of nine | Verdict |
|---|---|---|---|
| `density_0p5_scale2` | 3.892 3.904 3.910 3.917 **3.920** 3.929 3.941 3.996 3.998 | 3.920 | inside |
| `density_1_scale2` | 3.841 3.911 3.944 3.951 **3.955** 3.970 3.979 4.070 4.122 | 3.955 | inside |
| `density_2_scale2` | 3.982 3.996 3.998 4.006 **4.015** 4.046 4.046 4.054 4.063 | 4.015 | inside |
| `density_4_scale2` | 4.031 4.040 4.049 4.058 **4.091** 4.092 4.107 4.144 4.320 | 4.091 | inside |

Every other judged point is decided by its three warm runs (R7): `density_8_scale2` (median 4.245) does not stay
inside, so the sweep at render scale 2.0 ended there in block 1; at render scale 1.0 every point from 0.5 to 8 stays
inside. Budget density by R7: the highest density at which the point and every lower point stay inside at both render
scales = **4**. So `races_d4` follows (R18, R22 item 7).

### 7.6 `races_d4` (R18 at the budget density 4; after block 3 by R22 item 7)

One cold and three warm runs on the release build, `--preset=stress_flow --density=4 --warmup=0 --duration=330`,
render scale 1.0.

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_d4_cold1 --out=results/races_d4_cold1.json

```
BENCH_RESULT valid=true label=races_d4_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=177307 mean_ms=1.8612 median_ms=1.78 p95_ms=2.591 p99_ms=3.056 max_ms=35.693 low1_fps=284.3 hitch33=1 hitch50=0 cpu_ms=0.486 gpu_ms=0.9573 draw_calls=260.0 primitives=113995.0 hash=ac8c13d58936 out=<outside-res>/races_d4_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_d4_warm1 --out=results/races_d4_warm1.json

```
BENCH_RESULT valid=true label=races_d4_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=176982 mean_ms=1.8646 median_ms=1.781 p95_ms=2.594 p99_ms=3.073 max_ms=55.143 low1_fps=281.55 hitch33=1 hitch50=1 cpu_ms=0.4866 gpu_ms=0.9646 draw_calls=260.0 primitives=113996.0 hash=ac8c13d58936 out=<outside-res>/races_d4_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_d4_warm2 --out=results/races_d4_warm2.json

```
BENCH_RESULT valid=true label=races_d4_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=171324 mean_ms=1.9262 median_ms=1.845 p95_ms=2.659 p99_ms=3.097 max_ms=31.998 low1_fps=283.1 hitch33=0 hitch50=0 cpu_ms=0.4875 gpu_ms=0.9623 draw_calls=260.0 primitives=113996.0 hash=ac8c13d58936 out=<outside-res>/races_d4_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_d4_warm3 --out=results/races_d4_warm3.json

```
BENCH_RESULT valid=true label=races_d4_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=177308 mean_ms=1.8612 median_ms=1.777 p95_ms=2.586 p99_ms=3.049 max_ms=65.325 low1_fps=283.04 hitch33=1 hitch50=1 cpu_ms=0.4852 gpu_ms=0.9643 draw_calls=260.0 primitives=113995.0 hash=ac8c13d58936 out=<outside-res>/races_d4_warm3.json
```

Every run exited 0 and printed the banner and device lines of section 7.1 first. This is the last rendered run of the
campaign; the step cost follows (R22 item 5).

### 7.7 Simulation cost (R11 a, R22 item 5; headless editor binary), after the last rendered run

$ tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=res://development/autonomy/evidence/02-phase02-performance-fix1-2/step_cost3.log

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

STEP_COST_LABEL headless editor-binary numbers, not frame times (Godot 4.8-stable (steam), --headless, debug build true, runs per workload 5)
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=5 usec_per_step_median=21.09 min=19.58 max=22.14 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=5 usec_per_step_median=80.93 min=76.69 max=83.97 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=5 usec_per_step_median=71.00 min=69.40 max=73.37 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=5 usec_per_step_median=20.25 min=19.73 max=20.80 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=5 usec_per_step_median=78.11 min=77.23 max=80.41 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=5 usec_per_step_median=71.25 min=69.22 max=73.74 tick_interval_usec=8333
REPLAY_COST racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=126 p95=176 max=337 restore_and_replay_usec_median=711 p95=1153 max=2811 snapshot_usec_median=34 state_hash_usec_median=85 wrong_replays=0
REPLAY_COST racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=420 p95=627 max=763 restore_and_replay_usec_median=2773 p95=3608 max=4957 snapshot_usec_median=208 state_hash_usec_median=612 wrong_replays=0
REPLAY_COST racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=113 p95=174 max=288 restore_and_replay_usec_median=706 p95=1107 max=2054 snapshot_usec_median=34 state_hash_usec_median=84 wrong_replays=0
REPLAY_COST racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=446 p95=633 max=709 restore_and_replay_usec_median=2811 p95=4308 max=6792 snapshot_usec_median=208 state_hash_usec_median=611 wrong_replays=0
NO_INPUT_RACE rate=60 limit_ticks=6600 end_tick=4114 racing_seconds=65.583 end=[&"all_finished"] ranking=[2, 1, 3, 0] | slot=0 finished=true finish_tick=4114 did_not_finish=false s=720.19 hits=13 falls=1 | slot=1 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=2 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=3 finished=true finish_tick=3894 did_not_finish=false s=722.95 hits=14 falls=0
NO_INPUT_RACE rate=120 limit_ticks=13200 end_tick=8226 racing_seconds=65.558 end=[&"all_finished"] ranking=[1, 2, 3, 0] | slot=0 finished=true finish_tick=8226 did_not_finish=false s=720.05 hits=13 falls=1 | slot=1 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=2 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=3 finished=true finish_tick=7789 did_not_finish=false s=722.95 hits=14 falls=0
STEP_COST workload=solo_flow racers=1 rate=60 steps_per_run=3622 runs=5 usec_per_step_median=39.07 min=37.84 max=40.24 tick_interval_usec=16667 flow_grants=25 boosts=4 overdrives=1 mini_turbos=1 hits_and_falls=0
REPLAY_COST workload=solo_flow racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=256 p95=446 max=536 restore_and_replay_usec_median=1234 p95=2888 max=3501 snapshot_usec_median=119 state_hash_usec_median=370 wrong_replays=0
STEP_COST workload=four_flow racers=4 rate=60 steps_per_run=3622 runs=5 usec_per_step_median=162.69 min=152.74 max=163.69 tick_interval_usec=16667 flow_grants=100 boosts=16 overdrives=4 mini_turbos=4 hits_and_falls=0
REPLAY_COST workload=four_flow racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=997 p95=1933 max=2418 restore_and_replay_usec_median=5181 p95=11788 max=19122 snapshot_usec_median=457 state_hash_usec_median=1420 wrong_replays=0
STEP_COST workload=solo_flow racers=1 rate=120 steps_per_run=7243 runs=5 usec_per_step_median=38.94 min=36.43 max=40.58 tick_interval_usec=8333 flow_grants=25 boosts=4 overdrives=1 mini_turbos=1 hits_and_falls=0
REPLAY_COST workload=solo_flow racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=255 p95=478 max=613 restore_and_replay_usec_median=1339 p95=2855 max=3470 snapshot_usec_median=69 state_hash_usec_median=181 wrong_replays=0
STEP_COST workload=four_flow racers=4 rate=120 steps_per_run=7243 runs=5 usec_per_step_median=154.97 min=149.66 max=168.39 tick_interval_usec=8333 flow_grants=100 boosts=16 overdrives=4 mini_turbos=4 hits_and_falls=0
REPLAY_COST workload=four_flow racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=1008 p95=1776 max=1959 restore_and_replay_usec_median=5303 p95=11361 max=13147 snapshot_usec_median=455 state_hash_usec_median=1415 wrong_replays=0
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

Exit status 0; `step_cost3.log` of this folder holds this run (EVF1 `step_cost2.log` and EV3 `step_cost.log` stay).
The repair of section 5 does not touch the simulation: the FLOW workloads run the same race (`steps_per_run` 3622 and
7243, the same counts per racer, `hits_and_falls=0`, `wrong_replays=0`). Headless editor-binary numbers (a debug build
of the editor, nothing drawn), not frame times.

### 7.8 Session 6: copy of the new files (R22 item 3; no measurement)

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/copy_results.gd -- --only=bench3 --new

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_phase02_fix3/results *.json files=140 -> bench3
COPIED density_0p5_scale2_warm7.json bytes=22635 identical=true sha256_equal=true run.started_utc=2026-12-26T19:29:22 valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false preset=stress_flow run_kind=warm density=0.5 render_scale={ "requested": 2.0, "applied": 2.0 } flow_fx=on audio=on phase02_off=<missing> flow_effects.config=res://resources/benchmark/stress_racer_effects.tres simulation.hits=0.0 simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_0p5_scale2_warm8.json bytes=22631 identical=true sha256_equal=true run.started_utc=2026-12-26T19:29:52 [...] density=0.5 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_0p5_scale2_warm9.json bytes=22633 identical=true sha256_equal=true run.started_utc=2026-12-26T19:30:19 [...] density=0.5 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_1_scale2_warm7.json bytes=22611 identical=true sha256_equal=true run.started_utc=2026-12-26T19:27:43 [...] density=1.0 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_1_scale2_warm8.json bytes=22612 identical=true sha256_equal=true run.started_utc=2026-12-26T19:28:14 [...] density=1.0 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_1_scale2_warm9.json bytes=22605 identical=true sha256_equal=true run.started_utc=2026-12-26T19:28:41 [...] density=1.0 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_2_scale2_warm7.json bytes=22633 identical=true sha256_equal=true run.started_utc=2026-12-26T19:31:02 [...] density=2.0 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_2_scale2_warm8.json bytes=22638 identical=true sha256_equal=true run.started_utc=2026-12-26T19:31:33 [...] density=2.0 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_2_scale2_warm9.json bytes=22634 identical=true sha256_equal=true run.started_utc=2026-12-26T19:32:00 [...] density=2.0 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_4_scale2_warm7.json bytes=22640 identical=true sha256_equal=true run.started_utc=2026-12-26T19:32:43 [...] density=4.0 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_4_scale2_warm8.json bytes=22642 identical=true sha256_equal=true run.started_utc=2026-12-26T19:33:15 [...] density=4.0 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED density_4_scale2_warm9.json bytes=22642 identical=true sha256_equal=true run.started_utc=2026-12-26T19:33:42 [...] density=4.0 [...] simulation.state_hash=6269d44a609a07bb effects_at_cap=9/9
COPIED races_d4_cold1.json bytes=27612 identical=true sha256_equal=true run.started_utc=2026-12-26T19:35:03 valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false preset=stress_flow run_kind=cold density=4.0 render_scale={ "requested": 1.0, "applied": 1.0 } flow_fx=on audio=on phase02_off=<missing> flow_effects.config=res://resources/benchmark/stress_racer_effects.tres simulation.hits=0.0 simulation.state_hash=1a1bcb1655b9c436 effects_at_cap=9/9
COPIED races_d4_warm1.json bytes=27605 identical=true sha256_equal=true run.started_utc=2026-12-26T19:40:43 [...] run_kind=warm density=4.0 [...] simulation.state_hash=1a1bcb1655b9c436 effects_at_cap=9/9
COPIED races_d4_warm2.json bytes=27620 identical=true sha256_equal=true run.started_utc=2026-12-26T19:46:32 [...] run_kind=warm density=4.0 [...] simulation.state_hash=1a1bcb1655b9c436 effects_at_cap=9/9
COPIED races_d4_warm3.json bytes=27610 identical=true sha256_equal=true run.started_utc=2026-12-26T19:52:14 [...] run_kind=warm density=4.0 [...] simulation.state_hash=1a1bcb1655b9c436 effects_at_cap=9/9
COPY_RESULTS files=140 copied=16 unchanged=124 failed=0
```

Exit 0 (`[...]` marks fields left out here that read as in the first line of the group: `valid_render_measurement=true
engine_build_type=release is_debug_build=false is_editor_build=false preset=stress_flow`, the run kind, the render
scale, `flow_fx=on audio=on phase02_off=<missing>`, the effects file, `simulation.hits=0.0`). 140 files in `bench3/`:
108 of block 1, 12 of block 2, 12 of block 3, 4 of `races` and 4 of `races_d4`. The started times (UTC) show that block
3 began at 19:27:43, seven minutes after the last run of session 5 (`races_debug_warm3`, started 19:14:25 and 330 s
long): R22 item 6 asks for a later worker session, which this is; it sets no time between the sessions.

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=140 valid=140 invalid=0 unreadable=0 warm_configurations=29 out=res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3/INDEX.md
```

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3_debug

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=4 valid=4 invalid=0 unreadable=0 warm_configurations=1 out=res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3_debug/INDEX.md
```

Both exit 0. The 29 warm configurations: `baseline`, `p01_composition`, ten layer steps, `quality_medium`,
`quality_low`, `res_720p`, `density_1_scale2`, the sweep points `density_{0p5,2,4,8}_scale2` and
`density_{0p5,2,4,8}_scale1`, the three of R19, `races` and `races_d4`.

## 8. Checks outside the measured runs (no table pairs a line of this section)

### 8.1 Session 5: the default Phase 00 composition (headless, nothing rendered or measured)

$ tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1 --label=probe_default3 --out=res://development/autonomy/evidence/02-phase02-performance-fix1-2/probe/probe_default3.json

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_RESULT valid=false reason="headless display server: nothing is rendered" label=probe_default3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=64x64 frames=145 mean_ms=- median_ms=- p95_ms=- p99_ms=- max_ms=- low1_fps=- hitch33=- hitch50=- cpu_ms=- gpu_ms=- draw_calls=- primitives=- hash=d95c160cd165 out=res://development/autonomy/evidence/02-phase02-performance-fix1-2/probe/probe_default3.json
```

Exit 0. `probe/probe_default3.json` line 326: `"hash": "d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad"`; lines
505 to 508: `"simulation": "not_built"`, `"hud": "not_built"`, `"flow_fx": "not_built"`, `"audio": "not_built"`. The default
composition (preset `representative`, no argument) of the frozen tree keeps the hash that begins `d95c160cd165`.

### 8.2 Session 5: import and the full test run on the frozen tree (after every run of section 7 so far)

`docs/BENCHMARKING.md` section 16.14 was written before these two (a document; no file of the harness, the game,
their data or the tests changed).

`tools/dev/import` — exit 0; output: the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, `first_scan_filesystem`
(5 steps) `[ DONE ]`, `loading_editor_layout` (5 steps) `[ DONE ]`; no `SCRIPT ERROR:` or `Parse Error:` line.

`tools/dev/run_tests` — exit 0. Every `TEST_SUITE` line reads `failed=0 skipped=0`. The only `ERROR:` lines are the
three that tests push on purpose (`probe error of the error log test` and `probe error after the log was removed`
from `tests/app/test_scripted_race_runs.gd`; `RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn
does not exist; the stand-in box is drawn instead` from `tests/racers/test_racer_visual.gd`); no `SCRIPT ERROR:` or
`Parse Error:` line. Its last lines:

```
TESTS_SLOWEST rank=1 msec=5458 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4953 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3076 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2898 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2827 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2087 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2076 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=1898 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1656 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1533 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=60059 since_engine_start_msec=60254
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

**Open:** `run_msec` = 60059 is 59 ms above the 60 s of the default run. The same tree (tests included) gave 59943 in
session 4 (section 5.4); this run followed about 2.5 hours of rendered runs on the same machine. It is not claimed as
under 60 s. To be measured again in a later session; if it stays above, the run is shortened without weakening a test.

## 9. Session 6: the tools, the tables, the Phase 02 file and the comparisons of the third campaign (no measured run)

### 9.1 The tools of the campaign (R22 items 3 to 5 with R21 item 8), written before their first run on it

`tools3_edits.txt` of this folder lists 48 edits (35 of `check_runs.gd`, 4 of `compose_docs.gd`, 9 of
`compare_batch.gd`); `make_tools3.gd` applies them to the scripts of the second repair campaign
(`EVF1/check_runs.gd`, `compose_docs.gd`, `compare_batch.gd`, read only) and writes the three scripts of this folder,
only if every edit finds its text the stated number of times. The edits: the folders `bench3/`, `bench3_debug/`, log
section `## 7. `, `tables3.md`, `step_cost3.log`, the builds `perf_phase02_fix3`; `RACES_BD` 4; `SWEEP` 0.5 to 8;
`ACCOUNTED` and R12 (b) with `density_4_scale1` (and `density_4_scale2` in R12 (b)); the entry-2 pairs of every sweep
point; R22 item 6: the close points read with `_warm4` to `_warm9` (`_kinds`), checked against the block-1 medians
(`_check_close_points`, `DECISION R22` lines), each decided by the median of all its warm runs; R22 item 7: R18 takes
the block-1 runs of the two 20 s configurations and shows the extra warm runs beside (`largest_extra_warm`, a column
of the R18 table); the R22 rows of the decision table; the texts that said `density_4_scale1` was not run; the
document check reads the entry 3 addendum (`# Entry 3 addendum` to `# Entry 4`), and `compose_docs.gd` composes it
and section 9 of the budgets from `entry3_addendum_template.md` and `budgets9_template3.md`; `compare_batch.gd`
writes `compare_results3.log`, R12 (d) and R18 on `baseline`, `density_4_scale1`, `density_4_scale2`, `races`,
`races_d4`, every warm run of a close point included. No rule, limit, statistic or method of a verdict changed.

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/make_tools3.gd

The first run exited 1 (`TOOLS3_EDIT file=check_runs.gd n=30 kind=replace found=0 expected=1 ok=false`, `TOOLS3
files=3 failed_edits=1 written=0`: the text of edit 30 began with tabs that the source does not have). Its leading
tabs were dropped (the line lies inside brackets, where the indentation is free) and the run repeated: exit 0, every
`TOOLS3_EDIT` line `ok=true` (35 + 4 + 9), then

```
TOOLS3_WRITTEN file=check_runs.gd source_sha256=01cb4503ae74aedb lines=1928 sha256=48895e4fc260d6df readback_equal=true
TOOLS3_WRITTEN file=compose_docs.gd source_sha256=aefc4727ad534c58 lines=100 sha256=eebff49145d10c61 readback_equal=true
TOOLS3_WRITTEN file=compare_batch.gd source_sha256=e15810532887ad69 lines=101 sha256=7f6891b6081f1e81 readback_equal=true
TOOLS3 files=3 failed_edits=0 written=3
```

`tools/dev/godot --headless --check-only -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/check_runs.gd`
— exit 0, the banner only.

### 9.2 The tables script, first run

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/check_runs.gd` —
exit 1. Its lines were those of section 9.4 except these (`tables3.md` was written: the two problems come from the
check of the Phase 02 file, which runs after the tables):

```
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=21 provisional=true
DOCUMENT_CHECK skipped: res://docs/PERFORMANCE_REPORT.md has no heading # Entry 3 addendum yet
PROBLEM Phase 02 budget file: phase02_additions.flow_effects.distinct_materials is 36.0, the runs give 24.0
PROBLEM Phase 02 budget file: phase02_additions.total.distinct_materials is 36.0, the runs give 24.0
RUN_INTEGRITY files=144 problems=2 not_counted=0 log_result_lines=144/144 log_commands=144/144 same_machine_record=144/144 min_gap_between_runs_s=-0.208
CHECK_RUNS_FAILED
```

### 9.3 The Phase 02 budget file derived again (R18 and R21 item 6, by R22)

`resources/benchmark/budget_phase02_flow_additions.json`: the two counts of distinct materials 36 -> **24** (the
value of all nine warm runs at the budget density and of every other warm run; since section 5 the FLOW effects of a
racer have one shader material of the three spark tiers, one of the trail and the band, and one material of each of
the four pip effects: 6 per racer); the other 21 limits keep their values (each equal to its `BUDGET_V2` value); the
`source` names R22, the build `builds/perf_phase02_fix3`, the budget density 4, the nine runs of `bench3/` and the six
extra warm runs beside them, the gate that is still not passed (R19, KI-071) and the files it supersedes; the notes of
`audio.voices_max` and the file name density 4. A lower count is not a relaxation: no limit rises. The budget files
are packed into the builds as data but no benchmark run reads them (EVF1 section 4), so this change, made after the
runs as R18 prescribes, changes no measured run. `tests/benchmark/test_bench_budget_phase02.gd` checks "budget density
4" and `builds/perf_phase02_fix3` instead of the texts of the second campaign (form only).

### 9.4 The tables script, second run

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/check_runs.gd

```
HEADLINE_DIAGNOSIS logged      BENCH_RESULT valid=true label=baseline_cold1 [...] p99_ms=2.992 max_ms=4.846 low1_fps=297.13 hitch33=0 hitch50=0 [...]
HEADLINE_DIAGNOSIS regenerated BENCH_RESULT valid=true label=baseline_cold1 [...] p99_ms=2.992 max_ms=4.846 low1_fps=297.13 hitch33=0.0 hitch50=0.0 [...]
DECISION R22 point=baseline block1_median_ms=2.995 close=false warm_runs=3 median_of_all_ms=2.995 verdict=inside
DECISION R22 point=p01_composition block1_median_ms=2.635 close=false warm_runs=3 median_of_all_ms=2.635 verdict=inside
DECISION R22 point=density_0p5_scale1 block1_median_ms=3.056 close=false warm_runs=3 median_of_all_ms=3.056 verdict=inside
DECISION R22 point=density_2_scale1 block1_median_ms=3.054 close=false warm_runs=3 median_of_all_ms=3.054 verdict=inside
DECISION R22 point=density_4_scale1 block1_median_ms=3.067 close=false warm_runs=3 median_of_all_ms=3.067 verdict=inside
DECISION R22 point=density_0p5_scale2 block1_median_ms=3.920 close=true warm_runs=9 median_of_all_ms=3.920 verdict=inside
DECISION R22 point=density_1_scale2 block1_median_ms=3.970 close=true warm_runs=9 median_of_all_ms=3.955 verdict=inside
DECISION R22 point=density_2_scale2 block1_median_ms=4.015 close=true warm_runs=9 median_of_all_ms=4.015 verdict=inside
DECISION R22 point=density_4_scale2 block1_median_ms=4.091 close=true warm_runs=9 median_of_all_ms=4.091 verdict=inside
DECISION R6 cost_ms=1.432 bound_ms=1.542 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=8 scale1_first_exceeding=-1 scale2_last_inside=4 scale2_first_exceeding=8 budget_density=4
BUDGET_V2 flow_effects.nodes=40 largest_20s=40 largest_races=40 largest_extra_warm=40
BUDGET_V2 flow_effects.instances=496 largest_20s=496 largest_races=496 largest_extra_warm=496
BUDGET_V2 flow_effects.effects.SparksTier1.instances_at_end=96 largest_20s=96 largest_races=96 largest_extra_warm=96
BUDGET_V2 flow_effects.effects.SparksTier2.instances_at_end=96 largest_20s=96 largest_races=96 largest_extra_warm=96
BUDGET_V2 flow_effects.effects.SparksTier3.instances_at_end=96 largest_20s=96 largest_races=96 largest_extra_warm=96
BUDGET_V2 flow_effects.effects.PipsTier1.instances_at_end=12 largest_20s=12 largest_races=12 largest_extra_warm=12
BUDGET_V2 flow_effects.effects.PipsTier2.instances_at_end=12 largest_20s=12 largest_races=12 largest_extra_warm=12
BUDGET_V2 flow_effects.effects.PipsTier3.instances_at_end=12 largest_20s=12 largest_races=12 largest_extra_warm=12
BUDGET_V2 flow_effects.effects.PipsUnlit.instances_at_end=12 largest_20s=12 largest_races=12 largest_extra_warm=12
BUDGET_V2 flow_effects.effects.Trail.instances_at_end=80 largest_20s=80 largest_races=80 largest_extra_warm=80
BUDGET_V2 flow_effects.effects.Accent.instances_at_end=80 largest_20s=80 largest_races=80 largest_extra_warm=80
BUDGET_V2 phase02_additions.flow_effects.multimeshes=36 largest_20s=36 largest_races=36 largest_extra_warm=36
BUDGET_V2 phase02_additions.flow_effects.mesh_surfaces=36 largest_20s=36 largest_races=36 largest_extra_warm=36
BUDGET_V2 phase02_additions.flow_effects.distinct_materials=24 largest_20s=24 largest_races=24 largest_extra_warm=24
BUDGET_V2 phase02_additions.hud_layer.nodes=96 largest_20s=96 largest_races=96 largest_extra_warm=96
BUDGET_V2 phase02_additions.hud_feedback.nodes=28 largest_20s=28 largest_races=28 largest_extra_warm=28
BUDGET_V2 phase02_additions.audio.nodes=9 largest_20s=9 largest_races=9 largest_extra_warm=9
BUDGET_V2 audio.voice_cap=8 largest_20s=8 largest_races=8 largest_extra_warm=8
BUDGET_V2 audio.voices_max=5 largest_20s=4 largest_races=5 largest_extra_warm=4
BUDGET_V2 phase02_additions.total.nodes=77 largest_20s=77 largest_races=77 largest_extra_warm=77
BUDGET_V2 phase02_additions.total.multimesh_instances=496 largest_20s=496 largest_races=496 largest_extra_warm=496
BUDGET_V2 phase02_additions.total.mesh_surfaces=36 largest_20s=36 largest_races=36 largest_extra_warm=36
BUDGET_V2 phase02_additions.total.distinct_materials=24 largest_20s=24 largest_races=24 largest_extra_warm=24
DECISION R9_5 tool_breaches=60 not_accounted_for=7
DECISION R19 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=30 not_accounted_for=1 outcome=breach_stands
DECISION R20 gate=blocked r9_items_1_to_4_and_r19_breaches=R19 a Phase 01 quantity grew (R17: see PROBLEM lines; the Phase 02 file: the comparison tool of R18)
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
DOCUMENT_CHECK skipped: res://docs/PERFORMANCE_REPORT.md has no heading # Entry 3 addendum yet
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:144,hitch50:144
RUN_WINDOW first_scene_ready_utc=2026-12-26T17:23:19 last_scene_ready_utc=2026-12-26T19:52:14
RUN_GAP_SMALLEST gap_s=-0.208 earlier=layers_3_crowd_warm1 earlier_started_utc=2026-12-26T17:32:16 earlier_end_computed=1798306361.042 later=layers_3_crowd_warm2 later_started_utc=2026-12-26T17:32:42 later_start_computed=1798306360.834 started_utc_resolution_s=1
RUN_INTEGRITY files=144 problems=0 not_counted=0 log_result_lines=144/144 log_commands=144/144 same_machine_record=144/144 min_gap_between_runs_s=-0.208
CHECK_RUNS_OK
```

Exit 0 (the `[...]` of the first two lines stand for the fields of the `baseline_cold1` line of section 7.1.1, which
both lines repeat; they differ only in `hitch33=0`/`0.0` and `hitch50=0`/`0.0`). Read from the decisions:
- **R22 item 6:** the four close points are those of section 7.5.5 (the script finds no other), and each stays
  inside by the median of its nine warm p99 values: `density_0p5_scale2` 3.920, `density_1_scale2` 3.955,
  `density_2_scale2` 4.015, `density_4_scale2` 4.091 ms. **R9 item 3 holds: no sweep point at density 4 or below
  exceeds 4.165 ms at either render scale**; the breach of the proxy that this repair was scheduled for (KI-071,
  `density_1_scale2` 4.221 ms in the second campaign) is not seen in this campaign.
- R6 confirmed (1.432 ms, bound 1.542 ms; the unreserved share in force stays 4.165 ms); R5 `high`; **budget density
  4** (render scale 2.0 up to 4, density 8 exceeds; render scale 1.0 up to 8).
- R18: the 23 values, each equal to the file (9.3).
- **R19 item 3: one row is not accounted for**: `density_4_scale1_warm3` `render_counts.draw_calls.max` 311 against
  the limit 285, the additions measured at density 4 +24 (FLOW race +2, FLOW effects +19, cues +0, HUD growth +3),
  so 287 > 285 (`tables3.md`, table "R19 item 3"). R19 item 4: a Phase 01 quantity grew, so **R20: the gate is not
  passed** (`gate=blocked` by R19 alone; R9 items 1 to 4 have no breach). The seven rows of R9 item 5 not accounted
  for (the density-1 additions applied to `density_4_scale1`) are shown beside R19 by its item 4; the verdict is
  R19's.
- Integrity: 144 files, every command and `BENCH_RESULT` line logged once in section 7, one machine record. The
  smallest gap between runs, -0.208 s (`layers_3_crowd_warm1` to `_warm2`), lies inside the one-second resolution of
  `run.started_utc` (only a gap below -1 s counts as an overlap), as in the earlier campaigns.

### 9.5 The comparison batch (R12 (a) to (d), R18, R19 item 2, R22 item 7)

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/compare_batch.gd

Exit 0 (no refusal). Every line that the tool returned for each of the 47 runs, its command and its exit code are in
`compare_results3.log` of this folder (written by the script). Its printed lines, grouped (each quoted field as
printed):
- `n=1`, `n=2`: `R12 (a) entry 2 baseline_warm2 against baseline_warm2` and `... against p01_composition_warm2`,
  `exit=0 verdict=BENCH_COMPARE_OK breached=none`.
- `n=3` to `n=5`, Phase 01 file on `p01_composition_warm1..3`: `exit=1 verdict=BENCH_BUDGET_BREACH
  breached=memory.video_bytes.max,nodes.count.max`.
- `n=6` to `n=8`, on `d4_p01_composition_warm1..3`: `exit=1 ... breached=render_counts.draw_calls.mean,
  render_counts.draw_calls.max,render_counts.primitives.max,render_counts.objects.mean,memory.video_bytes.max,
  nodes.count.max`.
- `n=9` to `n=11`, on `baseline_warm1..3`: `exit=1 ... breached=render_counts.draw_calls.mean,
  render_counts.draw_calls.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,
  memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max`.
- `n=12` to `n=14` (`density_4_scale1_warm1..3`), `n=15` to `n=19` and `n=21` to `n=23` (`density_4_scale2_warm1..5`,
  `_warm7..9`): `exit=1 ... breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,
  render_counts.primitives.mean,render_counts.primitives.max,render_counts.objects.mean,composition.distinct_materials,
  composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max`; `n=20`
  (`density_4_scale2_warm6`, p99 4.320 ms): the same list with `frame_time_ms.p99` first.
- `n=24` to `n=26`, 09 targets on `baseline_warm1..3`: `exit=0 verdict=BENCH_BUDGET_OK breached=none`.
- `n=27` to `n=47`, Phase 02 file on `baseline_warm1..3`, `density_4_scale1_warm1..3`, `density_4_scale2_warm1..9`,
  `races_warm1..3`, `races_d4_warm1..3`: each `exit=0 verdict=BENCH_BUDGET_OK breached=none`.
- `COMPARE_BATCH runs=47 exit0=26 exit1=21 exit2=0 log=res://development/autonomy/evidence/02-phase02-performance-fix1-2/compare_results3.log`

The Phase 02 file holds on all 21 runs (R18: no BREACH line). The breaches of the Phase 01 file are judged by R9 item 5
and R19 in `check_runs.gd` (9.4): every one is accounted for except the row of R19 item 3 named there
(`density_4_scale1_warm3` `render_counts.draw_calls.max`). The `frame_time_ms.p99` of `density_4_scale2_warm6` is one
of the nine warm runs of a close point, judged by R9 item 3 with R22 item 6 (median 4.091 ms: inside).

### 9.6 Three direct runs of the comparison tool

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --b=res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3/baseline_warm2.json

Exit 0. Lines as printed (the banner first; 31 metric rows, of which these):

```
condition differs: preset: stress_representative -> stress_flow
frame_time_ms.mean                                      ms       1.63     1.9289      +0.2989   +18.34
frame_time_ms.p99                                       ms      2.562      2.974       +0.412   +16.08
frame_time_ms.one_percent_low_fps                      FPS     346.78     304.98        -41.8   -12.05
render_cpu_ms.mean                                      ms     0.4637     0.5153      +0.0516   +11.13
render_gpu_ms.mean                                      ms     0.8864     0.8915      +0.0051    +0.58
render_counts.draw_calls.mean                        calls        264        279          +15    +5.68
render_counts.draw_calls.max                         calls        277        304          +27    +9.75
render_counts.objects.mean                         objects        343        404          +61   +17.78
nodes.count.max                                      nodes        482        566          +84   +17.43
memory.video_bytes.max                               bytes  394166272  403079168     +8912896    +2.26
pipeline_compilations.during_measurement.total   pipelines          0          6           +6        -
BENCH_COMPARE_OK metrics=31 condition_differences=1
```

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3/baseline_warm2.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json

Exit 1. The BREACH rows and the verdict, as printed (`frame_time_ms.p99 max 4.165 2.974 +1.191 ok`; every other row
`ok`):

```
render_counts.draw_calls.mean            max 267        279       -12  BREACH
render_counts.draw_calls.max             max 285        304       -19  BREACH
render_counts.objects.mean               max 346        404       -58  BREACH
composition.distinct_materials            max 55         79       -24  BREACH
composition.mesh_surfaces                max 268        304       -36  BREACH
memory.texture_bytes.max           max 310738944  311001088   -262144  BREACH
memory.video_bytes.max             max 394166272  403079168  -8912896  BREACH
nodes.count.max                          max 482        566       -84  BREACH
BENCH_BUDGET_BREACH limits=17 breaches=8
```

The eight are Phase 02 additions accounted for by R9 item 5 (`tables3.md`; `composition.distinct_materials` +24 now,
36 before section 5).

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3/races_d4_warm1.json --budget=res://resources/benchmark/budget_phase02_flow_additions.json

Exit 0: all 23 rows `ok` with headroom 0 (each value equals its limit; `phase02_additions.flow_effects.distinct_materials
max 24 24 0 ok`, `audio.voices_max max 5 5 0 ok`), `BENCH_BUDGET_OK limits=23 breaches=0`.

### 9.7 Session 7: the documents composed, and the tables script third run

Templates written in session 7 (this folder): `budgets9_template3.md` (section 9 of `docs/PERFORMANCE_BUDGETS.md`,
adapted from `EVF1/budgets9_template2.md`: campaign 3, R22, budget density 4, R6 1.432 ms, 24 distinct materials, the
gate not passed by R19 item 3, the second repair campaign listed as superseded) and `entry3_addendum_template.md` (the
entry 3 addendum, dated 2026-12-26, with the sections 1 to 15 of entry 3 and a section 5.5 for the isolated per-item
costs of section 4.6 and the probe costs of section 5.2 of this log, as lists). Every table is a line
`{{TABLE <title>}}` naming a `## ` heading of `tables3.md`.

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/compose_docs.gd

```
COMPOSED document=res://docs/PERFORMANCE_REPORT.md heading_found_before=false kept_chars=272610 kept_sha256=be81386b147d3969 kept_equal=true original_ended_with_newline=true composed_lines=1138 tables_inserted=40 readback_equal=true
COMPOSED document=res://docs/PERFORMANCE_BUDGETS.md heading_found_before=true kept_chars=33309 kept_sha256=3f88ccb2aff6df5e kept_equal=true original_ended_with_newline=true composed_lines=235 tables_inserted=5 readback_equal=true
COMPOSE_DOCS jobs=2 failed=0 tables_available=40
```

Exit 0. The addendum was appended after entry 3 (its heading was not there before; everything before it kept byte for
byte, checked by SHA-256); section 9 of the budgets was replaced from its heading to the end of the file (sections 1
to 8 kept byte for byte). All 40 tables of `tables3.md` stand in the addendum.

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/check_runs.gd

```
HEADLINE_DIAGNOSIS logged      BENCH_RESULT valid=true label=baseline_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10368 mean_ms=1.9292 median_ms=1.853 p95_ms=2.622 p99_ms=2.992 max_ms=4.846 low1_fps=297.13 hitch33=0 hitch50=0 cpu_ms=0.5128 gpu_ms=0.8807 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/baseline_cold1.json
HEADLINE_DIAGNOSIS regenerated BENCH_RESULT valid=true label=baseline_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10368 mean_ms=1.9292 median_ms=1.853 p95_ms=2.622 p99_ms=2.992 max_ms=4.846 low1_fps=297.13 hitch33=0.0 hitch50=0.0 cpu_ms=0.5128 gpu_ms=0.8807 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/baseline_cold1.json
DECISION R22 point=baseline block1_median_ms=2.995 close=false warm_runs=3 median_of_all_ms=2.995 verdict=inside
DECISION R22 point=p01_composition block1_median_ms=2.635 close=false warm_runs=3 median_of_all_ms=2.635 verdict=inside
DECISION R22 point=density_0p5_scale1 block1_median_ms=3.056 close=false warm_runs=3 median_of_all_ms=3.056 verdict=inside
DECISION R22 point=density_2_scale1 block1_median_ms=3.054 close=false warm_runs=3 median_of_all_ms=3.054 verdict=inside
DECISION R22 point=density_4_scale1 block1_median_ms=3.067 close=false warm_runs=3 median_of_all_ms=3.067 verdict=inside
DECISION R22 point=density_0p5_scale2 block1_median_ms=3.920 close=true warm_runs=9 median_of_all_ms=3.920 verdict=inside
DECISION R22 point=density_1_scale2 block1_median_ms=3.970 close=true warm_runs=9 median_of_all_ms=3.955 verdict=inside
DECISION R22 point=density_2_scale2 block1_median_ms=4.015 close=true warm_runs=9 median_of_all_ms=4.015 verdict=inside
DECISION R22 point=density_4_scale2 block1_median_ms=4.091 close=true warm_runs=9 median_of_all_ms=4.091 verdict=inside
DECISION R6 cost_ms=1.432 bound_ms=1.542 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=8 scale1_first_exceeding=-1 scale2_last_inside=4 scale2_first_exceeding=8 budget_density=4
[23 BUDGET_V2 lines, each with the values of section 9.4]
DECISION R9_5 tool_breaches=60 not_accounted_for=7
DECISION R19 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=30 not_accounted_for=1 outcome=breach_stands
DECISION R20 gate=blocked r9_items_1_to_4_and_r19_breaches=R19 a Phase 01 quantity grew (R17: see PROBLEM lines; the Phase 02 file: the comparison tool of R18)
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
DOCUMENT_CHECK tables_rows=571 found_in_entry_3=571 document_rows=642 budgets_section_lines=236 rows_not_in_tables=0
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:144,hitch50:144
RUN_WINDOW first_scene_ready_utc=2026-12-26T17:23:19 last_scene_ready_utc=2026-12-26T19:52:14
RUN_GAP_SMALLEST gap_s=-0.208 earlier=layers_3_crowd_warm1 earlier_started_utc=2026-12-26T17:32:16 earlier_end_computed=1798306361.042 later=layers_3_crowd_warm2 later_started_utc=2026-12-26T17:32:42 later_start_computed=1798306360.834 started_utc_resolution_s=1
RUN_INTEGRITY files=144 problems=0 not_counted=0 log_result_lines=144/144 log_commands=144/144 same_machine_record=144/144 min_gap_between_runs_s=-0.208
CHECK_RUNS_OK
```

Exit 0, no `PROBLEM` line. The decisions are those of section 9.4. **DOCUMENT_CHECK**: each of the 571 table rows of
`tables3.md` stands in the addendum, and none of the 642 table rows of the addendum and of section 9 of the budgets is
missing from `tables3.md` (`rows_not_in_tables=0`): every table row of the addendum equals its row in the tables.

```
$ git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md docs/PERFORMANCE_REPORT.md project.godot export_presets.cfg
236	0	docs/PERFORMANCE_BUDGETS.md
2536	1	docs/PERFORMANCE_REPORT.md
$ git diff HEAD --stat -- project.godot export_presets.cfg
```

Both exit 0; the second printed nothing. The budgets gain section 9 only (236 lines added, none removed). The report
gains 2536 lines (the 1397 of the earlier repairs, one empty line and the 1138 composed lines of the addendum); the one
removed line is the preamble sentence of line 9, outside every entry, as explained in `EVF1/COMMANDS.md` beside its
first `--numstat` check. After this check a
dated note of four lines was added under the heading of entry 3 (by hand; outside the addendum and outside entry 2),
pointing to the addendum.

### 9.8 Session 7: the registers, import, the full test run and the final diff

Registers (by hand, after 9.7): `docs/KNOWN_ISSUES.md` (a dated update note; one sentence in each of the three columns
of KI-071, one in KI-029, KI-043 and KI-066; a row of section H), `docs/DEVELOPMENT_STATUS.md` (the task-log row of
this repair), `docs/TESTING_GUIDE.md` (one dated paragraph). No suite reads these documents' changed lines.

$ tools/dev/import

Exit 0. Printed: the banner `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`, the steps of
`first_scan_filesystem` and `loading_editor_layout` to `[ DONE ]`; no `SCRIPT ERROR:` or `Parse Error:` line.

$ tools/dev/run_tests

Exit 0. The suite verdicts and summary lines as printed are in `run_tests_session7.log` of this folder (an excerpt that
says what it omits). The summary:

```
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59945 since_engine_start_msec=60141
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

The three `ERROR:` lines of the run are provoked on purpose by `tests/app/test_scripted_race_runs.gd` (two probe
errors) and `tests/racers/test_racer_visual.gd` (a missing model scene); no `SCRIPT ERROR:` or `Parse Error:` line.
`run_msec` 59945 is below 60000 (session 4: 59943; session 5, same tree: 60059; KI-066).

```
$ git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md docs/PERFORMANCE_REPORT.md project.godot export_presets.cfg
236	0	docs/PERFORMANCE_BUDGETS.md
2541	1	docs/PERFORMANCE_REPORT.md
```

Exit 0 (after the dated note of entry 3; before the edits of the registers, which touch neither file): the budgets
gain section 9 only; the report gains the addendum, the dated note and the earlier lines, and loses only the preamble
sentence of line 9; `project.godot` and `export_presets.cfg` are not listed.

### 9.9 Session 8 (2026-12-26): the checks again on the final tree (no file of the game, harness, data or tests changed)

Nothing was edited in session 8 before these checks; the only edits of the session are this section and the handover.

```
$ git status --short
```

Exit 0. The same modified and untracked files as at the end of session 7 (the harness, game, data, test, document and
evidence files of this lineage; nothing new).

$ tools/dev/import

Exit 0. Printed: the banner `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`, the steps of
`first_scan_filesystem` and `loading_editor_layout` to `[ DONE ]`; no `SCRIPT ERROR:` or `Parse Error:` line.

$ tools/dev/run_tests

Exit 0. Every one of the 118 suites printed `failed=0 skipped=0`. The lines at the end, as printed:

```
TESTS_SLOWEST rank=1 msec=5465 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4930 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3042 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=3040 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2874 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2115 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2080 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=1971 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1624 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1560 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59653 since_engine_start_msec=59847
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

The three `ERROR:` lines of the run are those of 9.8 (two probe errors of `tests/app/test_scripted_race_runs.gd`, the
missing model scene of `tests/racers/test_racer_visual.gd`), provoked on purpose; no `SCRIPT ERROR:` or `Parse Error:`
line. `run_msec` 59653 is below 60000 (session 7: 59945).

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/check_runs.gd

Exit 0, no `PROBLEM` line; every line as in 9.7 (the 23 `BUDGET_V2` lines with the values of section 9.4), among them:

```
DECISION R22 point=density_1_scale2 block1_median_ms=3.970 close=true warm_runs=9 median_of_all_ms=3.955 verdict=inside
DECISION R22 point=density_4_scale2 block1_median_ms=4.091 close=true warm_runs=9 median_of_all_ms=4.091 verdict=inside
DECISION R7 scale1_last_inside=8 scale1_first_exceeding=-1 scale2_last_inside=4 scale2_first_exceeding=8 budget_density=4
DECISION R19 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=30 not_accounted_for=1 outcome=breach_stands
DECISION R20 gate=blocked r9_items_1_to_4_and_r19_breaches=R19 a Phase 01 quantity grew (R17: see PROBLEM lines; the Phase 02 file: the comparison tool of R18)
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
DOCUMENT_CHECK tables_rows=571 found_in_entry_3=571 document_rows=642 budgets_section_lines=236 rows_not_in_tables=0
RUN_INTEGRITY files=144 problems=0 not_counted=0 log_result_lines=144/144 log_commands=144/144 same_machine_record=144/144 min_gap_between_runs_s=-0.208
CHECK_RUNS_OK
```

The script rewrote `tables3.md` from the same 144 result files; the document check finds every table row of the
addendum and of section 9 of the budgets in it, as in 9.7.

```
$ git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md docs/PERFORMANCE_REPORT.md project.godot export_presets.cfg
236	0	docs/PERFORMANCE_BUDGETS.md
2541	1	docs/PERFORMANCE_REPORT.md
```

Exit 0; as in 9.8: `project.godot` and `export_presets.cfg` are not listed.

**Verdict (unchanged; by the rules written before the runs).** R9 items 1 to 4 give no breach: the breach of D-029
(R9 item 3, `density_1_scale2`) is resolved in campaign 3 (median of nine warm p99 3.955 ms against 4.165 ms), and
the budget density is 4. R19 item 3 gives one breach that the additions do not account for: the highest draw calls of
`density_4_scale1_warm3`, 311 against the Phase 01 limit 285, less the additions measured at density 4 (+24), is 287
(the two other warm runs read 307, so 283). By R20 the gate is blocked: **G6 is not passed** (KI-071 OPEN, deferred
by D-030).

A reading of the tables, not a new measurement (`tables3.md`, the R19 tables): the highest draw calls of the
configurations of R19 are 286 (`d4_p01_composition`), 288 (`d4_layers_9_fx`), 307 in each warm run of
`d4_layers_10_flow_fx`, and 307, 307 and 311 in the warm runs of `density_4_scale1`. The FLOW effects add +23 highest
draw calls at density 1 and +19 at density 4 (differences of the medians). The run at 311 equals 288 + 23: it is
consistent with one snapshot that caught the most FLOW multimeshes drawn at once (up to 36, 9 per racer) together
with the highest draw calls of the rest of the corridor, which a difference of medians of maxima (+19) does not
capture. This is why the next fix named in KI-071 aims at a smaller and steadier draw-call count of the FLOW effects
(a racer's nine multimeshes drawn as three, 36 to 12), followed by new builds and every judged run again by R16 to
R22. A further campaign does not fit this task: by R22 item 6, block 3 of a campaign opens a later worker session than
block 2, and campaign 3 took four sessions (4 to 7) from its export to its documents, while this is session 8 of at
most 10.
