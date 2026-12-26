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
