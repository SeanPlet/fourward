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
