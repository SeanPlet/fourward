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
