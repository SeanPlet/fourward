# 01-renderer-repeat: commands and their real output

Task `01-renderer-repeat` (Phase 01, task 10 of `docs/plans/PHASE_01.md`). Every command is run from the
repository root, one per tool call; the exit status is 0 unless stated. Long outputs are shortened only where
`...` stands, and never inside a `BENCH_RESULT` line.

## Session 1 (2026-12-25)

Repository HEAD `dc6b354f002f0db6e1ba375bd5378aede6b0920a` on `dev/fourward-autonomy`. Working tree at the
start (`git status --short`): only the three supervisor ledgers are modified
(`development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`).

### 1.1 Baseline import (before any change of this task)

`tools/dev/import` — exit 0. Output: the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, the steps of
`first_scan_filesystem` and `loading_editor_layout`, each `[ DONE ]`. No `SCRIPT ERROR:` or `Parse Error:`
line.

### 1.2 Baseline test run (before any change of this task)

`tools/dev/run_tests` — exit 0. Every one of the 84 suites `failed=0`; the three expected probe errors (two of
`tests/app/test_scripted_race_runs.gd`, one of `tests/racers/test_racer_visual.gd`). Ending:

```
TESTS_DURATION run_msec=57098 since_engine_start_msec=57288
TESTS_INFO passed=695 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=84 tests=695 failed=0
```

No `SCRIPT ERROR:` or `Parse Error:` line.

### 1.3 The capture label names the configuration and the build

Change: `scripts/benchmark/bench_stress_corridor.gd` gains `configuration_label()` (a fourth line of the
capture label: `renderer <method>/<driver> | <editor binary|exported build>, <debug|release> | engine
<version>`), and `tests/benchmark/test_bench_stress_corridor.gd` the case
`test_the_capture_label_names_the_configuration_and_the_build`. The label is drawn only for a capture, after
the measured interval (`docs/BENCHMARKING.md` section 3.1). No other harness code changes in this task, so
the exported build of section 1.4 holds the code that is committed.

`tools/dev/import` — exit 0; `update_scripts_classes | BenchStressCorridor`; no `SCRIPT ERROR:` or
`Parse Error:` line.

`tools/dev/run_tests -- --filter=stress_corridor` — exit 0:

```
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=12 failed=0 skipped=0
TESTS_DURATION run_msec=4830 since_engine_start_msec=5016
TESTS_INFO passed=12 skipped=0 engine_warnings=0 filter=stress_corridor
TESTS_SUMMARY suites=1 tests=12 failed=0
```

### 1.4 The exported release build

The wrapper `tools/dev/export` was not called: it was denied to the three earlier tasks that tried it (KI-030),
and the engine command of A-042 is the verified way (`docs/BENCHMARKING.md` section 12 step 1). After writing
`builds/renderer_repeat/README.txt` (the folder of its own of TD-042 item 2; it holds no `override.cfg`):

`tools/dev/godot --headless --export-release "Windows Desktop" builds/renderer_repeat/renderer_repeat.exe`
— exit 0; 63.2 KB of output, kept by the tool outside the repository. First lines: the banner
`Godot Engine v4.8.stable.steam.6b1d9928d`, the file scan, `savepack | Started Packing (102 steps)`,
`Storing File: res://.godot/imported/placeholder_racer.glb-22919fcd79cb4d47cf7c6d7d96599d20.scn`,
`res://assets/characters/placeholder_racer.glb.import`,
`res://assets/environments/stress_corridor/crowd_figure.gdshader`, the two budget files, the presets.

### 1.5 Preflight: each configuration starts and completes on the exported build

Short runs (1 s warm-up, 3 s measured), not measurements; their files are kept in `preflight/` and enter no
table. Each printed the engine banner `Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org`,
the device line and one `BENCH_RESULT` line:

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --warmup=1 --duration=3 --run-kind=warm --label=preflight_forward_plus_d3d12 --out=results/preflight/preflight_forward_plus_d3d12.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=preflight_forward_plus_d3d12 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1874 mean_ms=1.6009 median_ms=1.534 p95_ms=2.152 p99_ms=2.665 max_ms=5.128 low1_fps=336.24 hitch33=0 hitch50=0 cpu_ms=0.4595 gpu_ms=0.8677 draw_calls=262.0 primitives=54407.0 hash=9ce9234277b4 out=<outside-res>/preflight_forward_plus_d3d12.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --warmup=1 --duration=3 --run-kind=warm --label=preflight_mobile_d3d12 --out=results/preflight/preflight_mobile_d3d12.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=preflight_mobile_d3d12 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=2388 mean_ms=1.2571 median_ms=1.22 p95_ms=1.625 p99_ms=1.938 max_ms=8.839 low1_fps=385.88 hitch33=0 hitch50=0 cpu_ms=0.3623 gpu_ms=0.3759 draw_calls=210.0 primitives=54406.0 hash=9ce9234277b4 out=<outside-res>/preflight_mobile_d3d12.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --warmup=1 --duration=3 --run-kind=warm --label=preflight_forward_plus_vulkan --out=results/preflight/preflight_forward_plus_vulkan.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=preflight_forward_plus_vulkan preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=2574 mean_ms=1.1661 median_ms=1.146 p95_ms=1.47 p99_ms=1.826 max_ms=2.723 low1_fps=486.74 hitch33=0 hitch50=0 cpu_ms=0.4297 gpu_ms=0.8424 draw_calls=262.0 primitives=54406.0 hash=9ce9234277b4 out=<outside-res>/preflight_forward_plus_vulkan.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --warmup=1 --duration=3 --run-kind=warm --label=preflight_compatibility_opengl --out=results/preflight/preflight_compatibility_opengl.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=preflight_compatibility_opengl preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=1507 mean_ms=1.9918 median_ms=1.931 p95_ms=2.694 p99_ms=3.591 max_ms=4.817 low1_fps=264.12 hitch33=0 hitch50=0 cpu_ms=1.5027 gpu_ms=1.0685 draw_calls=293.0 primitives=54191.0 hash=9ce9234277b4 out=<outside-res>/preflight_compatibility_opengl.json
```

All four exit 0, `valid=true`, viewport 1920x1080, composition hash `9ce9234277b4`: every configuration can
start and complete on the exported release build, so no editor-binary table is needed unless a run of the
protocol fails (TD-017 item 4).

## Session 1, part 2: the 48 runs of the protocol (exported release build)

Command forms (the editor forms of `docs/RENDERER_DECISION.md` section 1 carried over to the exported build,
TD-042): `tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe <engine flags> --resolution 1920x1080
--disable-vsync [--clear-shader-cache] -- --run=benchmark <condition args> --quality=high --seed=20261222
--warmup=5 --duration=20 --run-kind=<cold|warm> --label=<name> --out=results/<name>.json`, with engine flags
none (Forward+ on D3D12, the project configuration), `--rendering-method mobile`, `--rendering-driver vulkan`,
`--rendering-driver opengl3 --rendering-method gl_compatibility`; condition args `--preset=stress_representative`
(A), `--preset=stress_heavy` (B), `--preset=stress_heavy --render-scale=2.0` (C). The third warm run of A adds
`--capture=results/<prefix>.png`. Each `$` line below is the exact command; the block under it is its output
after the engine banner.

### 2.1 Condition A, Forward+ on D3D12 (incumbent)

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_d3d12_a_representative_cold1 --out=results/forward_plus_d3d12_a_representative_cold1.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12236 mean_ms=1.6346 median_ms=1.56 p95_ms=2.241 p99_ms=2.622 max_ms=4.02 low1_fps=347.1 hitch33=0 hitch50=0 cpu_ms=0.4657 gpu_ms=0.8773 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_d3d12_a_representative_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_a_representative_warm1 --out=results/forward_plus_d3d12_a_representative_warm1.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12224 mean_ms=1.6361 median_ms=1.563 p95_ms=2.241 p99_ms=2.596 max_ms=4.53 low1_fps=348.43 hitch33=0 hitch50=0 cpu_ms=0.4641 gpu_ms=0.8826 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_d3d12_a_representative_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_a_representative_warm2 --out=results/forward_plus_d3d12_a_representative_warm2.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12300 mean_ms=1.626 median_ms=1.55 p95_ms=2.229 p99_ms=2.627 max_ms=3.733 low1_fps=338.65 hitch33=0 hitch50=0 cpu_ms=0.4625 gpu_ms=0.8852 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_d3d12_a_representative_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_a_representative_warm3 --out=results/forward_plus_d3d12_a_representative_warm3.json --capture=results/forward_plus_d3d12.png

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12076 mean_ms=1.6563 median_ms=1.573 p95_ms=2.272 p99_ms=2.655 max_ms=4.26 low1_fps=337.41 hitch33=0 hitch50=0 cpu_ms=0.4692 gpu_ms=0.888 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_d3d12_a_representative_warm3.json
```

### 2.2 Condition A, Mobile on D3D12

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=mobile_d3d12_a_representative_cold1 --out=results/mobile_d3d12_a_representative_cold1.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_a_representative_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=mobile/d3d12 viewport=1920x1080 frames=15416 mean_ms=1.2974 median_ms=1.241 p95_ms=1.847 p99_ms=2.137 max_ms=3.663 low1_fps=431.37 hitch33=0 hitch50=0 cpu_ms=0.3729 gpu_ms=0.3871 draw_calls=212.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/mobile_d3d12_a_representative_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_a_representative_warm1 --out=results/mobile_d3d12_a_representative_warm1.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_a_representative_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=15465 mean_ms=1.2932 median_ms=1.241 p95_ms=1.823 p99_ms=2.093 max_ms=3.441 low1_fps=439.43 hitch33=0 hitch50=0 cpu_ms=0.3737 gpu_ms=0.3876 draw_calls=212.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/mobile_d3d12_a_representative_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_a_representative_warm2 --out=results/mobile_d3d12_a_representative_warm2.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_a_representative_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=15422 mean_ms=1.297 median_ms=1.239 p95_ms=1.85 p99_ms=2.157 max_ms=3.971 low1_fps=409.97 hitch33=0 hitch50=0 cpu_ms=0.3747 gpu_ms=0.3889 draw_calls=212.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/mobile_d3d12_a_representative_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_a_representative_warm3 --out=results/mobile_d3d12_a_representative_warm3.json --capture=results/mobile_d3d12.png

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_a_representative_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=15362 mean_ms=1.3019 median_ms=1.246 p95_ms=1.865 p99_ms=2.171 max_ms=3.815 low1_fps=421.11 hitch33=0 hitch50=0 cpu_ms=0.3741 gpu_ms=0.3892 draw_calls=212.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/mobile_d3d12_a_representative_warm3.json
```

### 2.3 Condition A, Forward+ on Vulkan

(The tool ran calls that were issued together one after the other: the first two runs below record scene-ready
times of 2026-12-25T01:25:52 and 01:26:19, and both kept the window focus. The timeline of every run is checked
by `check_runs.gd`.)

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_vulkan_a_representative_cold1 --out=results/forward_plus_vulkan_a_representative_cold1.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_a_representative_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/vulkan viewport=1920x1080 frames=16104 mean_ms=1.2419 median_ms=1.199 p95_ms=1.699 p99_ms=2.01 max_ms=3.789 low1_fps=430.49 hitch33=0 hitch50=0 cpu_ms=0.4486 gpu_ms=0.8635 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_vulkan_a_representative_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_a_representative_warm1 --out=results/forward_plus_vulkan_a_representative_warm1.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_a_representative_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=16278 mean_ms=1.2287 median_ms=1.194 p95_ms=1.665 p99_ms=1.92 max_ms=3.72 low1_fps=472.77 hitch33=0 hitch50=0 cpu_ms=0.4444 gpu_ms=0.8691 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_vulkan_a_representative_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_a_representative_warm2 --out=results/forward_plus_vulkan_a_representative_warm2.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_a_representative_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=16337 mean_ms=1.2243 median_ms=1.189 p95_ms=1.67 p99_ms=1.933 max_ms=3.085 low1_fps=473.52 hitch33=0 hitch50=0 cpu_ms=0.4404 gpu_ms=0.8662 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_vulkan_a_representative_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_a_representative_warm3 --out=results/forward_plus_vulkan_a_representative_warm3.json --capture=results/forward_plus_vulkan.png

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_a_representative_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=16273 mean_ms=1.2291 median_ms=1.193 p95_ms=1.682 p99_ms=1.938 max_ms=3.334 low1_fps=469.87 hitch33=0 hitch50=0 cpu_ms=0.445 gpu_ms=0.8729 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_vulkan_a_representative_warm3.json
```

## Session 2 (2026-12-25), the runs of the protocol continued

Session boundary: session 1 ended after section 2.3 (a context rotation); the runs below follow on the same
exported build, the same desktop and the same day. The working tree at the start of session 2 was the one
session 1 left (`git status`: the three supervisor ledgers, the two harness files of section 1.3, the evidence
folder and the handover).

### 2.4 Condition A, Compatibility on OpenGL

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=compatibility_opengl_a_representative_cold1 --out=results/compatibility_opengl_a_representative_cold1.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_a_representative_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=9642 mean_ms=2.0744 median_ms=2.011 p95_ms=2.547 p99_ms=2.84 max_ms=4.881 low1_fps=312.09 hitch33=0 hitch50=0 cpu_ms=1.5019 gpu_ms=1.0886 draw_calls=303.0 primitives=60568.0 hash=9ce9234277b4 out=<outside-res>/compatibility_opengl_a_representative_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_a_representative_warm1 --out=results/compatibility_opengl_a_representative_warm1.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_a_representative_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=9609 mean_ms=2.0815 median_ms=2.018 p95_ms=2.565 p99_ms=2.871 max_ms=4.638 low1_fps=310.95 hitch33=0 hitch50=0 cpu_ms=1.5055 gpu_ms=1.0928 draw_calls=303.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/compatibility_opengl_a_representative_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_a_representative_warm2 --out=results/compatibility_opengl_a_representative_warm2.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_a_representative_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=9616 mean_ms=2.0799 median_ms=2.018 p95_ms=2.558 p99_ms=2.893 max_ms=4.231 low1_fps=311.41 hitch33=0 hitch50=0 cpu_ms=1.5049 gpu_ms=1.0902 draw_calls=303.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/compatibility_opengl_a_representative_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_a_representative_warm3 --out=results/compatibility_opengl_a_representative_warm3.json --capture=results/compatibility_opengl.png

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_a_representative_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=9608 mean_ms=2.0818 median_ms=2.018 p95_ms=2.576 p99_ms=2.952 max_ms=4.535 low1_fps=296.21 hitch33=0 hitch50=0 cpu_ms=1.5041 gpu_ms=1.0957 draw_calls=303.0 primitives=60583.0 hash=9ce9234277b4 out=<outside-res>/compatibility_opengl_a_representative_warm3.json
```

### 2.5 Condition B, Forward+ on D3D12 (incumbent)

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_d3d12_b_heavy_cold1 --out=results/forward_plus_d3d12_b_heavy_cold1.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_b_heavy_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12343 mean_ms=1.6204 median_ms=1.554 p95_ms=2.21 p99_ms=2.515 max_ms=4.005 low1_fps=366.36 hitch33=0 hitch50=0 cpu_ms=0.4609 gpu_ms=0.9116 draw_calls=267.0 primitives=79261.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_b_heavy_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_b_heavy_warm1 --out=results/forward_plus_d3d12_b_heavy_warm1.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_b_heavy_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12156 mean_ms=1.6453 median_ms=1.564 p95_ms=2.239 p99_ms=2.664 max_ms=4.856 low1_fps=324.73 hitch33=0 hitch50=0 cpu_ms=0.4679 gpu_ms=0.9171 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_b_heavy_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_b_heavy_warm2 --out=results/forward_plus_d3d12_b_heavy_warm2.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_b_heavy_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12131 mean_ms=1.6487 median_ms=1.574 p95_ms=2.225 p99_ms=2.591 max_ms=4.701 low1_fps=346.44 hitch33=0 hitch50=0 cpu_ms=0.4652 gpu_ms=0.9171 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_b_heavy_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_b_heavy_warm3 --out=results/forward_plus_d3d12_b_heavy_warm3.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_b_heavy_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12295 mean_ms=1.6267 median_ms=1.555 p95_ms=2.215 p99_ms=2.538 max_ms=3.692 low1_fps=368.29 hitch33=0 hitch50=0 cpu_ms=0.4567 gpu_ms=0.9165 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_b_heavy_warm3.json
```

### 2.6 Condition B, Mobile on D3D12

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=mobile_d3d12_b_heavy_cold1 --out=results/mobile_d3d12_b_heavy_cold1.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_b_heavy_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=mobile/d3d12 viewport=1920x1080 frames=15245 mean_ms=1.312 median_ms=1.245 p95_ms=1.878 p99_ms=2.218 max_ms=3.668 low1_fps=404.5 hitch33=0 hitch50=0 cpu_ms=0.3816 gpu_ms=0.4034 draw_calls=213.0 primitives=79268.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_b_heavy_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_b_heavy_warm1 --out=results/mobile_d3d12_b_heavy_warm1.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_b_heavy_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=15148 mean_ms=1.3204 median_ms=1.253 p95_ms=1.881 p99_ms=2.214 max_ms=3.596 low1_fps=408.18 hitch33=0 hitch50=0 cpu_ms=0.3828 gpu_ms=0.4039 draw_calls=213.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_b_heavy_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_b_heavy_warm2 --out=results/mobile_d3d12_b_heavy_warm2.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_b_heavy_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=15221 mean_ms=1.314 median_ms=1.251 p95_ms=1.887 p99_ms=2.186 max_ms=3.553 low1_fps=408.92 hitch33=0 hitch50=0 cpu_ms=0.3811 gpu_ms=0.404 draw_calls=213.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_b_heavy_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_b_heavy_warm3 --out=results/mobile_d3d12_b_heavy_warm3.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_b_heavy_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=15263 mean_ms=1.3105 median_ms=1.241 p95_ms=1.872 p99_ms=2.228 max_ms=3.508 low1_fps=412.2 hitch33=0 hitch50=0 cpu_ms=0.3773 gpu_ms=0.4044 draw_calls=213.0 primitives=79298.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_b_heavy_warm3.json
```

### 2.7 Condition B, Forward+ on Vulkan

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_vulkan_b_heavy_cold1 --out=results/forward_plus_vulkan_b_heavy_cold1.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_b_heavy_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/vulkan viewport=1920x1080 frames=16052 mean_ms=1.2461 median_ms=1.209 p95_ms=1.693 p99_ms=1.979 max_ms=3.146 low1_fps=462.27 hitch33=0 hitch50=0 cpu_ms=0.4502 gpu_ms=0.8943 draw_calls=267.0 primitives=79298.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_b_heavy_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_b_heavy_warm1 --out=results/forward_plus_vulkan_b_heavy_warm1.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_b_heavy_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=15964 mean_ms=1.2529 median_ms=1.213 p95_ms=1.703 p99_ms=1.969 max_ms=3.493 low1_fps=451.93 hitch33=0 hitch50=0 cpu_ms=0.4529 gpu_ms=0.8989 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_b_heavy_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_b_heavy_warm2 --out=results/forward_plus_vulkan_b_heavy_warm2.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_b_heavy_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=15997 mean_ms=1.2503 median_ms=1.21 p95_ms=1.702 p99_ms=1.93 max_ms=2.895 low1_fps=472.48 hitch33=0 hitch50=0 cpu_ms=0.4497 gpu_ms=0.9034 draw_calls=267.0 primitives=79293.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_b_heavy_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_b_heavy_warm3 --out=results/forward_plus_vulkan_b_heavy_warm3.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_b_heavy_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=15998 mean_ms=1.2503 median_ms=1.211 p95_ms=1.706 p99_ms=2.009 max_ms=3.679 low1_fps=437.37 hitch33=0 hitch50=0 cpu_ms=0.4445 gpu_ms=0.9062 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_b_heavy_warm3.json
```

### 2.8 Condition B, Compatibility on OpenGL

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=compatibility_opengl_b_heavy_cold1 --out=results/compatibility_opengl_b_heavy_cold1.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_b_heavy_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=9604 mean_ms=2.0825 median_ms=2.013 p95_ms=2.579 p99_ms=2.894 max_ms=4.728 low1_fps=309.97 hitch33=0 hitch50=0 cpu_ms=1.5053 gpu_ms=1.1071 draw_calls=306.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_b_heavy_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_b_heavy_warm1 --out=results/compatibility_opengl_b_heavy_warm1.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_b_heavy_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=9672 mean_ms=2.068 median_ms=2.009 p95_ms=2.524 p99_ms=2.817 max_ms=13.051 low1_fps=303.68 hitch33=0 hitch50=0 cpu_ms=1.4999 gpu_ms=1.1121 draw_calls=306.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_b_heavy_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_b_heavy_warm2 --out=results/compatibility_opengl_b_heavy_warm2.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_b_heavy_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=9608 mean_ms=2.0817 median_ms=2.022 p95_ms=2.566 p99_ms=2.833 max_ms=4.365 low1_fps=319.29 hitch33=0 hitch50=0 cpu_ms=1.5071 gpu_ms=1.1137 draw_calls=306.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_b_heavy_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_b_heavy_warm3 --out=results/compatibility_opengl_b_heavy_warm3.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_b_heavy_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=9639 mean_ms=2.0752 median_ms=2.014 p95_ms=2.543 p99_ms=2.878 max_ms=4.64 low1_fps=310.16 hitch33=0 hitch50=0 cpu_ms=1.5048 gpu_ms=1.1092 draw_calls=306.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_b_heavy_warm3.json
```

### 2.9 Condition C, Forward+ on D3D12 (incumbent)

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_d3d12_c_heavy_scale2_cold1 --out=results/forward_plus_d3d12_c_heavy_scale2_cold1.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_c_heavy_scale2_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6216 mean_ms=3.2175 median_ms=3.138 p95_ms=3.714 p99_ms=3.971 max_ms=4.718 low1_fps=244.57 hitch33=0 hitch50=0 cpu_ms=0.4748 gpu_ms=2.7501 draw_calls=267.0 primitives=79269.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_c_heavy_scale2_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_c_heavy_scale2_warm1 --out=results/forward_plus_d3d12_c_heavy_scale2_warm1.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_c_heavy_scale2_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6173 mean_ms=3.2402 median_ms=3.162 p95_ms=3.718 p99_ms=3.969 max_ms=4.932 low1_fps=241.36 hitch33=0 hitch50=0 cpu_ms=0.4731 gpu_ms=2.768 draw_calls=267.0 primitives=79268.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_c_heavy_scale2_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_c_heavy_scale2_warm2 --out=results/forward_plus_d3d12_c_heavy_scale2_warm2.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_c_heavy_scale2_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6168 mean_ms=3.2428 median_ms=3.166 p95_ms=3.725 p99_ms=3.956 max_ms=5.327 low1_fps=242.99 hitch33=0 hitch50=0 cpu_ms=0.47 gpu_ms=2.7699 draw_calls=267.0 primitives=79259.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_c_heavy_scale2_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_c_heavy_scale2_warm3 --out=results/forward_plus_d3d12_c_heavy_scale2_warm3.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_c_heavy_scale2_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6141 mean_ms=3.2573 median_ms=3.175 p95_ms=3.743 p99_ms=3.989 max_ms=4.497 low1_fps=243.16 hitch33=0 hitch50=0 cpu_ms=0.473 gpu_ms=2.7803 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_c_heavy_scale2_warm3.json
```

### 2.10 Condition C, Mobile on D3D12

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=mobile_d3d12_c_heavy_scale2_cold1 --out=results/mobile_d3d12_c_heavy_scale2_cold1.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_c_heavy_scale2_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=mobile/d3d12 viewport=1920x1080 frames=13065 mean_ms=1.5308 median_ms=1.45 p95_ms=2.009 p99_ms=2.238 max_ms=3.764 low1_fps=418.4 hitch33=0 hitch50=0 cpu_ms=0.3595 gpu_ms=1.2105 draw_calls=213.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_c_heavy_scale2_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_c_heavy_scale2_warm1 --out=results/mobile_d3d12_c_heavy_scale2_warm1.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_c_heavy_scale2_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=12996 mean_ms=1.539 median_ms=1.455 p95_ms=2.021 p99_ms=2.275 max_ms=3.98 low1_fps=390.27 hitch33=0 hitch50=0 cpu_ms=0.3624 gpu_ms=1.216 draw_calls=213.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_c_heavy_scale2_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_c_heavy_scale2_warm2 --out=results/mobile_d3d12_c_heavy_scale2_warm2.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_c_heavy_scale2_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=13048 mean_ms=1.5329 median_ms=1.451 p95_ms=2.008 p99_ms=2.241 max_ms=3.764 low1_fps=414.44 hitch33=0 hitch50=0 cpu_ms=0.3664 gpu_ms=1.2096 draw_calls=213.0 primitives=79293.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_c_heavy_scale2_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_c_heavy_scale2_warm3 --out=results/mobile_d3d12_c_heavy_scale2_warm3.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_c_heavy_scale2_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=12975 mean_ms=1.5414 median_ms=1.461 p95_ms=2.012 p99_ms=2.241 max_ms=3.341 low1_fps=417.77 hitch33=0 hitch50=0 cpu_ms=0.361 gpu_ms=1.2178 draw_calls=213.0 primitives=79261.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_c_heavy_scale2_warm3.json
```

### 2.11 Condition C, Forward+ on Vulkan

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_vulkan_c_heavy_scale2_cold1 --out=results/forward_plus_vulkan_c_heavy_scale2_cold1.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_c_heavy_scale2_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/vulkan viewport=1920x1080 frames=6266 mean_ms=3.1919 median_ms=3.262 p95_ms=3.726 p99_ms=4.049 max_ms=6.018 low1_fps=222.78 hitch33=0 hitch50=0 cpu_ms=0.5316 gpu_ms=2.8782 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_c_heavy_scale2_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_c_heavy_scale2_warm1 --out=results/forward_plus_vulkan_c_heavy_scale2_warm1.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_c_heavy_scale2_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=6171 mean_ms=3.2414 median_ms=3.312 p95_ms=3.755 p99_ms=4.074 max_ms=5.808 low1_fps=227.34 hitch33=0 hitch50=0 cpu_ms=0.5059 gpu_ms=2.9197 draw_calls=267.0 primitives=79298.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_c_heavy_scale2_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_c_heavy_scale2_warm2 --out=results/forward_plus_vulkan_c_heavy_scale2_warm2.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_c_heavy_scale2_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=6225 mean_ms=3.2131 median_ms=3.304 p95_ms=3.756 p99_ms=4.046 max_ms=5.826 low1_fps=227.47 hitch33=0 hitch50=0 cpu_ms=0.5032 gpu_ms=2.8894 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_c_heavy_scale2_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_c_heavy_scale2_warm3 --out=results/forward_plus_vulkan_c_heavy_scale2_warm3.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_c_heavy_scale2_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=6262 mean_ms=3.1943 median_ms=3.199 p95_ms=3.688 p99_ms=3.952 max_ms=6.032 low1_fps=229.77 hitch33=0 hitch50=0 cpu_ms=0.4901 gpu_ms=2.8846 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_c_heavy_scale2_warm3.json
```

### 2.12 Condition C, Compatibility on OpenGL

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=compatibility_opengl_c_heavy_scale2_cold1 --out=results/compatibility_opengl_c_heavy_scale2_cold1.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_c_heavy_scale2_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8786 mean_ms=2.2764 median_ms=2.202 p95_ms=2.744 p99_ms=3.022 max_ms=4.827 low1_fps=302.03 hitch33=0 hitch50=0 cpu_ms=1.5282 gpu_ms=1.9742 draw_calls=306.0 primitives=79268.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_c_heavy_scale2_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_c_heavy_scale2_warm1 --out=results/compatibility_opengl_c_heavy_scale2_warm1.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_c_heavy_scale2_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8748 mean_ms=2.2863 median_ms=2.225 p95_ms=2.751 p99_ms=3.025 max_ms=4.9 low1_fps=300.27 hitch33=0 hitch50=0 cpu_ms=1.5372 gpu_ms=1.9835 draw_calls=306.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_c_heavy_scale2_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_c_heavy_scale2_warm2 --out=results/compatibility_opengl_c_heavy_scale2_warm2.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_c_heavy_scale2_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8708 mean_ms=2.297 median_ms=2.238 p95_ms=2.781 p99_ms=3.017 max_ms=4.454 low1_fps=303.68 hitch33=0 hitch50=0 cpu_ms=1.5242 gpu_ms=1.9911 draw_calls=306.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_c_heavy_scale2_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_c_heavy_scale2_warm3 --out=results/compatibility_opengl_c_heavy_scale2_warm3.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_c_heavy_scale2_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8688 mean_ms=2.3021 median_ms=2.246 p95_ms=2.768 p99_ms=3.032 max_ms=5.176 low1_fps=299.62 hitch33=0 hitch50=0 cpu_ms=1.5184 gpu_ms=1.998 draw_calls=306.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_c_heavy_scale2_warm3.json
```

All 48 runs of the protocol exited 0 and printed `valid=true`; the checks of section 3 decide whether each
counts (TD-017 item 3).

## 3. Copy, index and check of the 48 runs (session 2)

### 3.1 Byte-for-byte copy into the evidence folder

`copy_exported_results.gd` (this folder) copies `builds/renderer_repeat/results/*.json` to `bench/`, the
`*.png` captures to `captures/`, `results/preflight/*.json` to `preflight/` and `results/supplementary/*.json`
to `supplementary/`, and compares bytes and SHA-256 of each copy.

$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-renderer-repeat/copy_exported_results.gd

Exit 0. Output (the 48 `COPIED` lines of `bench/` all read `identical=true sha256_equal=true
valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false` with the
method, driver, preset and run kind of their name; two of them and the rest are quoted):

```
SOURCE res://builds/renderer_repeat/results *.json files=48 -> bench
COPIED compatibility_opengl_a_representative_cold1.json bytes=13044 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=gl_compatibility rendering_driver=opengl3 preset=stress_representative run_kind=cold
...
COPIED mobile_d3d12_c_heavy_scale2_warm3.json bytes=13028 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=mobile rendering_driver=d3d12 preset=stress_heavy run_kind=warm
SOURCE res://builds/renderer_repeat/results *.png files=4 -> captures
COPIED compatibility_opengl.png bytes=1031254 identical=true sha256_equal=true
COPIED forward_plus_d3d12.png bytes=1822196 identical=true sha256_equal=true
COPIED forward_plus_vulkan.png bytes=1820695 identical=true sha256_equal=true
COPIED mobile_d3d12.png bytes=1806315 identical=true sha256_equal=true
SOURCE res://builds/renderer_repeat/results/preflight *.json files=4 -> preflight
COPIED preflight_compatibility_opengl.json bytes=12945 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=gl_compatibility rendering_driver=opengl3 preset=stress_representative run_kind=warm
COPIED preflight_forward_plus_d3d12.json bytes=12934 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_representative run_kind=warm
COPIED preflight_forward_plus_vulkan.json bytes=12937 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=vulkan preset=stress_representative run_kind=warm
COPIED preflight_mobile_d3d12.json bytes=12918 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=mobile rendering_driver=d3d12 preset=stress_representative run_kind=warm
SOURCE res://builds/renderer_repeat/results/supplementary missing (skipped)
COPY_EXPORTED_RESULTS files=56 failed=0
```

### 3.2 Index of `bench/`

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/01-renderer-repeat/bench

```
BENCH_INDEX_OK files=48 valid=48 invalid=0 unreadable=0 warm_configurations=12 out=res://development/autonomy/evidence/01-renderer-repeat/bench/INDEX.md
```

### 3.3 Validity, timeline, log and decision tables

`check_runs.gd` (this folder; adapted from the script of task `00-renderer-selection`) counts a run only if its
record shows the intended method and driver, a 1920x1080 root viewport, VSync `disabled`, `max_fps` 0 and a
valid rendering measurement (TD-017 item 3), and carries the intended conditions: preset, seed 20261222,
density 1, quality `high`, warm-up 5 s, duration 20 s, applied render scale, the composition hash of the
preset, `engine_build_type` `release` with `is_debug_build` and `is_editor_build` false, and the user
arguments of its name. It checks that no two runs overlap, that this file quotes each command (`$` line) and
each `BENCH_RESULT` line exactly once, and writes `decision_tables.md`.

$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-renderer-repeat/check_runs.gd

Exit 0. Output after the banner (the two `HEADLINE_DIAGNOSIS` lines show the one kind of text difference: a
whole number read back from JSON prints as `0.0`):

```
HEADLINE_DIAGNOSIS logged      BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12236 mean_ms=1.6346 median_ms=1.56 p95_ms=2.241 p99_ms=2.622 max_ms=4.02 low1_fps=347.1 hitch33=0 hitch50=0 cpu_ms=0.4657 gpu_ms=0.8773 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_d3d12_a_representative_cold1.json
HEADLINE_DIAGNOSIS regenerated BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12236 mean_ms=1.6346 median_ms=1.56 p95_ms=2.241 p99_ms=2.622 max_ms=4.02 low1_fps=347.1 hitch33=0.0 hitch50=0.0 cpu_ms=0.4657 gpu_ms=0.8773 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_d3d12_a_representative_cold1.json
LARGEST_GAP_BETWEEN_RUNS_S 80.9 forward_plus_vulkan_a_representative_warm3 -> compatibility_opengl_a_representative_cold1
DOCUMENT_CHECK skipped: res://docs/RENDERER_DECISION.md has no heading ## 15. yet
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:48,hitch50:48
RUN_WINDOW first_scene_ready_utc=2026-12-25T01:21:05 last_scene_ready_utc=2026-12-25T01:50:01
RUN_INTEGRITY files=48 problems=0 not_counted=0 log_result_lines=48/48 log_commands=48/48 min_gap_between_runs_s=0.907 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0 state_hash_6bd225caf6707e06=48/48 constant_particles=48/48
CHECK_RUNS_OK
```

All 48 runs count (`not_counted=0`); no invalid run exists, so the list of invalid runs with their reasons is
empty. The largest gap between two runs, 80.9 s, is the session boundary of section 2.4.

## 4. Supplementary condition D, equal listed work (outside TD-017; session 2)

The equal-work report that `docs/RENDERER_DECISION.md` section 12 asks for beside the protocol's conditions, as
its section 6.3 did: `--preset=stress_heavy --render-scale=2.0 --quality=medium`. The `medium` profile has SSAO
and screen-space AA off, so no configuration lacks a listed setting (checked from the files in section 4.5).
Same exported build, same seed; one cold and three warm runs per configuration, written to
`results/supplementary/` and copied to `supplementary/` with an index of their own. These 16 runs enter no table
of the protocol.

### 4.1 Forward+ on D3D12

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_d3d12_d_heavy_scale2_medium_cold1 --out=results/supplementary/forward_plus_d3d12_d_heavy_scale2_medium_cold1.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_d_heavy_scale2_medium_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9223 mean_ms=2.1687 median_ms=2.115 p95_ms=2.567 p99_ms=2.769 max_ms=4.049 low1_fps=340.22 hitch33=0 hitch50=0 cpu_ms=0.3793 gpu_ms=1.7757 draw_calls=226.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_d_heavy_scale2_medium_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_d_heavy_scale2_medium_warm1 --out=results/supplementary/forward_plus_d3d12_d_heavy_scale2_medium_warm1.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_d_heavy_scale2_medium_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9062 mean_ms=2.207 median_ms=2.148 p95_ms=2.618 p99_ms=2.885 max_ms=4.271 low1_fps=310.62 hitch33=0 hitch50=0 cpu_ms=0.3831 gpu_ms=1.8015 draw_calls=226.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_d_heavy_scale2_medium_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_d_heavy_scale2_medium_warm2 --out=results/supplementary/forward_plus_d3d12_d_heavy_scale2_medium_warm2.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_d_heavy_scale2_medium_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9035 mean_ms=2.2137 median_ms=2.155 p95_ms=2.62 p99_ms=2.863 max_ms=4.273 low1_fps=321.47 hitch33=0 hitch50=0 cpu_ms=0.3827 gpu_ms=1.8126 draw_calls=226.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_d_heavy_scale2_medium_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_d_heavy_scale2_medium_warm3 --out=results/supplementary/forward_plus_d3d12_d_heavy_scale2_medium_warm3.json

```
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_d3d12_d_heavy_scale2_medium_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=8956 mean_ms=2.2333 median_ms=2.17 p95_ms=2.65 p99_ms=2.902 max_ms=4.5 low1_fps=314.93 hitch33=0 hitch50=0 cpu_ms=0.3813 gpu_ms=1.8204 draw_calls=226.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/forward_plus_d3d12_d_heavy_scale2_medium_warm3.json
```

### 4.2 Mobile on D3D12

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=mobile_d3d12_d_heavy_scale2_medium_cold1 --out=results/supplementary/mobile_d3d12_d_heavy_scale2_medium_cold1.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_d_heavy_scale2_medium_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=cold renderer=mobile/d3d12 viewport=1920x1080 frames=14469 mean_ms=1.3824 median_ms=1.299 p95_ms=1.881 p99_ms=2.108 max_ms=3.391 low1_fps=441.89 hitch33=0 hitch50=0 cpu_ms=0.3183 gpu_ms=1.0577 draw_calls=213.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_d_heavy_scale2_medium_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_d_heavy_scale2_medium_warm1 --out=results/supplementary/mobile_d3d12_d_heavy_scale2_medium_warm1.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_d_heavy_scale2_medium_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=14178 mean_ms=1.4107 median_ms=1.328 p95_ms=1.896 p99_ms=2.159 max_ms=3.814 low1_fps=419.76 hitch33=0 hitch50=0 cpu_ms=0.3265 gpu_ms=1.075 draw_calls=213.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_d_heavy_scale2_medium_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_d_heavy_scale2_medium_warm2 --out=results/supplementary/mobile_d3d12_d_heavy_scale2_medium_warm2.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_d_heavy_scale2_medium_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=14382 mean_ms=1.3907 median_ms=1.299 p95_ms=1.91 p99_ms=2.205 max_ms=4.861 low1_fps=405.92 hitch33=0 hitch50=0 cpu_ms=0.3232 gpu_ms=1.0602 draw_calls=213.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_d_heavy_scale2_medium_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_d_heavy_scale2_medium_warm3 --out=results/supplementary/mobile_d3d12_d_heavy_scale2_medium_warm3.json

```
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=mobile_d3d12_d_heavy_scale2_medium_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=14292 mean_ms=1.3995 median_ms=1.319 p95_ms=1.885 p99_ms=2.136 max_ms=3.813 low1_fps=431.11 hitch33=0 hitch50=0 cpu_ms=0.3201 gpu_ms=1.079 draw_calls=213.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/mobile_d3d12_d_heavy_scale2_medium_warm3.json
```

### 4.3 Forward+ on Vulkan

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_vulkan_d_heavy_scale2_medium_cold1 --out=results/supplementary/forward_plus_vulkan_d_heavy_scale2_medium_cold1.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_d_heavy_scale2_medium_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=cold renderer=forward_plus/vulkan viewport=1920x1080 frames=9565 mean_ms=2.0911 median_ms=2.038 p95_ms=2.486 p99_ms=2.792 max_ms=3.272 low1_fps=345.87 hitch33=0 hitch50=0 cpu_ms=0.3934 gpu_ms=1.7929 draw_calls=226.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_d_heavy_scale2_medium_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_d_heavy_scale2_medium_warm1 --out=results/supplementary/forward_plus_vulkan_d_heavy_scale2_medium_warm1.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_d_heavy_scale2_medium_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=9539 mean_ms=2.0968 median_ms=2.04 p95_ms=2.494 p99_ms=2.772 max_ms=3.334 low1_fps=346.66 hitch33=0 hitch50=0 cpu_ms=0.3982 gpu_ms=1.7987 draw_calls=226.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_d_heavy_scale2_medium_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_d_heavy_scale2_medium_warm2 --out=results/supplementary/forward_plus_vulkan_d_heavy_scale2_medium_warm2.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_d_heavy_scale2_medium_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=9500 mean_ms=2.1055 median_ms=2.032 p95_ms=2.52 p99_ms=2.777 max_ms=3.155 low1_fps=346.25 hitch33=0 hitch50=0 cpu_ms=0.3953 gpu_ms=1.8002 draw_calls=226.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_d_heavy_scale2_medium_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_d_heavy_scale2_medium_warm3 --out=results/supplementary/forward_plus_vulkan_d_heavy_scale2_medium_warm3.json

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=forward_plus_vulkan_d_heavy_scale2_medium_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=9471 mean_ms=2.1118 median_ms=2.048 p95_ms=2.524 p99_ms=2.804 max_ms=3.777 low1_fps=343.03 hitch33=0 hitch50=0 cpu_ms=0.3952 gpu_ms=1.8049 draw_calls=226.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/forward_plus_vulkan_d_heavy_scale2_medium_warm3.json
```

### 4.4 Compatibility on OpenGL

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=compatibility_opengl_d_heavy_scale2_medium_cold1 --out=results/supplementary/compatibility_opengl_d_heavy_scale2_medium_cold1.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_d_heavy_scale2_medium_cold1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=cold renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=10053 mean_ms=1.9895 median_ms=1.917 p95_ms=2.496 p99_ms=3.002 max_ms=4.434 low1_fps=291.96 hitch33=0 hitch50=0 cpu_ms=1.4209 gpu_ms=1.4988 draw_calls=260.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_d_heavy_scale2_medium_cold1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_d_heavy_scale2_medium_warm1 --out=results/supplementary/compatibility_opengl_d_heavy_scale2_medium_warm1.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_d_heavy_scale2_medium_warm1 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=9958 mean_ms=2.0085 median_ms=1.94 p95_ms=2.487 p99_ms=2.913 max_ms=4.423 low1_fps=298.59 hitch33=0 hitch50=0 cpu_ms=1.4345 gpu_ms=1.5046 draw_calls=260.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_d_heavy_scale2_medium_warm1.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_d_heavy_scale2_medium_warm2 --out=results/supplementary/compatibility_opengl_d_heavy_scale2_medium_warm2.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_d_heavy_scale2_medium_warm2 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=10076 mean_ms=1.985 median_ms=1.918 p95_ms=2.474 p99_ms=2.825 max_ms=5.172 low1_fps=309.05 hitch33=0 hitch50=0 cpu_ms=1.4147 gpu_ms=1.5032 draw_calls=260.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_d_heavy_scale2_medium_warm2.json
```

$ tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_d_heavy_scale2_medium_warm3 --out=results/supplementary/compatibility_opengl_d_heavy_scale2_medium_warm3.json

```
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=compatibility_opengl_d_heavy_scale2_medium_warm3 preset=stress_heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=9887 mean_ms=2.0229 median_ms=1.948 p95_ms=2.538 p99_ms=3.094 max_ms=4.647 low1_fps=285.8 hitch33=0 hitch50=0 cpu_ms=1.443 gpu_ms=1.5111 draw_calls=260.0 primitives=58774.0 hash=bd729efc1507 out=<outside-res>/compatibility_opengl_d_heavy_scale2_medium_warm3.json
```

### 4.5 Copy, index and table of condition D

The copy script gained the optional argument `--only=<target folder>` so that the 56 files of section 3.1 are
not listed again (they are unchanged):

$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-renderer-repeat/copy_exported_results.gd -- --only=supplementary

Exit 0; 16 `COPIED` lines, each `identical=true sha256_equal=true valid_render_measurement=true
engine_build_type=release is_debug_build=false is_editor_build=false` with the method and driver of its name;
the last line `COPY_EXPORTED_RESULTS files=16 failed=0`.

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/01-renderer-repeat/supplementary

```
BENCH_INDEX_OK files=16 valid=16 invalid=0 unreadable=0 warm_configurations=4 out=res://development/autonomy/evidence/01-renderer-repeat/supplementary/INDEX.md
```

`supplementary_tables.gd` (this folder) checks the 16 runs as `check_runs.gd` does and writes
`supplementary_tables.md`. Its first run exited 1 with 16 lines of the form `PROBLEM
forward_plus_d3d12_d_heavy_scale2_medium_cold1: context.root_viewport_size is [1920.0, 1080.0]` and
`SUPPLEMENTARY files=16 problems=16 configurations_with_other_settings=0`: the script compared the viewport as
text, and a size read back from JSON prints with decimal points. The comparison was made numeric, as in
`check_runs.gd`; no result file changed. Second run:

$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-renderer-repeat/supplementary_tables.gd

```
SUPPLEMENTARY files=16 problems=0 configurations_with_other_settings=0
SUPPLEMENTARY_OK
```

Warm p99 medians (min–max): Forward+ on D3D12 2.885 (2.863–2.902), Mobile on D3D12 2.159 (2.136–2.205),
Forward+ on Vulkan 2.777 (2.772–2.804), Compatibility on OpenGL 2.913 (2.825–3.094) ms; `not_available` is
empty for all four, and the recorded `context.quality` is the same on all four.

## 5. Closing checks (session 3, 2026-12-25)

No benchmark was run in session 3, and no file of the harness, the scenes or the build changed after the runs.

### 5.1 The tables stand unchanged in the addendum

After the addendum (sections 15 to 22 of `docs/RENDERER_DECISION.md`) was written in session 2, the check of
section 3.3 was run again. It now finds the heading `## 15.` and compares every table row that it writes with
the rows below that heading. The same check had been run once at the end of session 2 with the same result;
that run was not logged, so it was repeated here and this is its output.

$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-renderer-repeat/check_runs.gd

Exit 0. Output after the banner `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`:

```
HEADLINE_DIAGNOSIS logged      BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12236 mean_ms=1.6346 median_ms=1.56 p95_ms=2.241 p99_ms=2.622 max_ms=4.02 low1_fps=347.1 hitch33=0 hitch50=0 cpu_ms=0.4657 gpu_ms=0.8773 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_d3d12_a_representative_cold1.json
HEADLINE_DIAGNOSIS regenerated BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12236 mean_ms=1.6346 median_ms=1.56 p95_ms=2.241 p99_ms=2.622 max_ms=4.02 low1_fps=347.1 hitch33=0.0 hitch50=0.0 cpu_ms=0.4657 gpu_ms=0.8773 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/forward_plus_d3d12_a_representative_cold1.json
LARGEST_GAP_BETWEEN_RUNS_S 80.9 forward_plus_vulkan_a_representative_warm3 -> compatibility_opengl_a_representative_cold1
DOCUMENT_CHECK table_rows=53 found_unchanged=53
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:48,hitch50:48
RUN_WINDOW first_scene_ready_utc=2026-12-25T01:21:05 last_scene_ready_utc=2026-12-25T01:50:01
RUN_INTEGRITY files=48 problems=0 not_counted=0 log_result_lines=48/48 log_commands=48/48 min_gap_between_runs_s=0.907 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0 state_hash_6bd225caf6707e06=48/48 constant_particles=48/48
CHECK_RUNS_OK
```

All 53 table rows of `decision_tables.md` stand unchanged below the heading of section 15. The rows of the
table of section 19.2 were compared by hand with `supplementary_tables.md` (rows 12 to 15): the p99 cells, the
GPU medians 1.8126, 1.0750, 1.8002 and 1.5046, the differences -0.726, -0.108 and +0.028 and the overlap
column are the same.

The registers were then written: TD-043 and a note on TD-026 (`docs/TECHNICAL_PLAN.md`); KI-037 resolved,
KI-060 new and one sentence in KI-022 (`docs/KNOWN_ISSUES.md`); sections 16.1, 16.8 and 16.9 of
`docs/BENCHMARKING.md`. The review record named by KI-037 was read again (a search of the file with the
pattern `"(verdict|recorded_at|reviewed_sha)"` by the search tool of the session, not by a shell command; the
numbers are line numbers):

```
development/autonomy/reviews/REV-00-renderer-selection-1.json
2:  "recorded_at": "2026-12-23T01:28:12Z",
8:    "reviewed_sha": "197a8dfe63edca771e91528c26ea109988e27d42",
9:    "verdict": "PASS",
```

### 5.2 Import (after every change of the task)

$ tools/dev/import

Exit 0. Output: the banner `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`, then the
progress lines of `first_scan_filesystem` (from `Started Project initialization (5 steps)` to `Starting file
scan...`) and of `loading_editor_layout` (from `Started Loading editor (5 steps)` to `Editor layout ready.`),
each block ending `[ DONE ]`. No `SCRIPT ERROR:` or `Parse Error:` line, and no other line.

### 5.3 Default test run (after every change of the task)

$ tools/dev/run_tests

Exit 0. Every one of the 84 suites prints `failed=0 skipped=0`, among them
`TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=12 failed=0 skipped=0` and
`TEST_SUITE res://tests/project/test_project_settings.gd tests=7 failed=0 skipped=0`. The only `ERROR:` blocks
are the three deliberate probes of earlier suites: `probe error of the error log test` and `probe error after the
log was removed` (`tests/app/test_scripted_race_runs.gd`), and `RacerVisual: the model scene
res://scenes/characters/no_such_racer.tscn does not exist; the stand-in box is drawn instead`
(`tests/racers/test_racer_visual.gd`). No `SCRIPT ERROR:` or `Parse Error:` line. Ending:

```
TESTS_DURATION run_msec=57239 since_engine_start_msec=57430
TESTS_INFO passed=696 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=84 tests=696 failed=0
```

57.2 s of the 60 s limit (57.1 s at the baseline of section 1.2; KI-059). One test more than the baseline: the
case of section 1.3.

### 5.4 What changed: project files, the decision document, the whole tree

$ git diff HEAD -- project.godot export_presets.cfg

Exit 0, no output: neither file changed.

$ git diff HEAD --numstat -- docs/RENDERER_DECISION.md project.godot export_presets.cfg tests/project

```
436	1	docs/RENDERER_DECISION.md
```

`project.godot`, `export_presets.cfg` and `tests/project/` have no change. The decision document has 436 added
lines and 1 removed line.

$ git diff HEAD -U0 -- docs/RENDERER_DECISION.md

Exit 0. The output (36.1 KB) was kept by the tool in a file outside the repository, and reading that file was
denied, so only the preview of its first 2 KB was read. The preview holds both hunk headers and the whole first
hunk:

```
diff --git a/docs/RENDERER_DECISION.md b/docs/RENDERER_DECISION.md
index be55ff4..a1d6e94 100644
--- a/docs/RENDERER_DECISION.md
+++ b/docs/RENDERER_DECISION.md
@@ -620 +620,3 @@ of item 5, the replacement rule of item 6. On an exported release build as soon
-- The decision has not been reviewed independently yet.
+- The decision was reviewed independently: `development/autonomy/reviews/REV-00-renderer-selection-1.json`
+  records the verdict PASS of 2026-12-23 for snapshot `197a8df` (sentence corrected by task
+  `01-renderer-repeat` on 2026-12-25, KI-037).
@@ -641,0 +644,433 @@ res://development/autonomy/evidence/00-renderer-selection/check_runs.gd` rewrite
+
+## 15. Addendum of 2026-12-25: the repeat of Phase 01 on the stress corridor
```

The first hunk removes 1 line and adds 3; the second adds 433 lines after line 641, the last line of the
document at HEAD (the end of section 14), and removes none. 3 + 433 = 436 added lines and 1 removed line are
the numstat above, so these two hunks are the whole diff: **sections 1 to 14 differ only in the sentence of
section 13 that KI-037 names, and sections 15 to 22 are appended.**

$ git diff HEAD --stat

```
 development/autonomy/HANDOVER.md              |   2 +-
 development/autonomy/RUN_LOG.jsonl            |  21 ++
 development/autonomy/tasks.json               | 225 ++++++++++++-
 docs/BENCHMARKING.md                          |  19 +-
 docs/DEVELOPMENT_STATUS.md                    |  13 +
 docs/KNOWN_ISSUES.md                          |  17 +-
 docs/RENDERER_DECISION.md                     | 437 +++++++++++++++++++++++++-
 docs/TECHNICAL_PLAN.md                        |  60 ++++
 scripts/benchmark/bench_stress_corridor.gd    |  20 +-
 tests/benchmark/test_bench_stress_corridor.gd |  11 +
 10 files changed, 807 insertions(+), 18 deletions(-)
```

The three files under `development/autonomy/` that are not in this folder (`HANDOVER.md`, `RUN_LOG.jsonl`,
`tasks.json`) are the supervisor's and were not written by this task. `git status --short --untracked-files=all`
lists, besides these ten files, only new files of this task: `COMMANDS.md`, `bench/` (`INDEX.md` and 48 result
files), `captures/` (4), `check_runs.gd`, `copy_exported_results.gd`, `decision_tables.md`, `preflight/` (4),
`supplementary/` (`INDEX.md` and 16), `supplementary_tables.gd`, `supplementary_tables.md` in this folder, and
the handover `development/autonomy/handovers/01-renderer-repeat.md`. The import of section 5.2 created no file.

### 5.5 Edits after the test run

After sections 5.2 and 5.3, only `docs/DEVELOPMENT_STATUS.md` (the paragraph and the task-log row), this file
and the handover were edited. No test reads any of them: a search of `tests/` for `DEVELOPMENT_STATUS`,
`KNOWN_ISSUES`, `BENCHMARKING.md` and `RENDERER_DECISION` finds them in comments only, and the evidence folder
is skipped by the importer (`development/.gdignore`). The supervisor runs the import and the tests again.

### 5.6 The check of section 3.3 against this final log

`check_runs.gd` reads this file, so it was run once more after sections 5.1 to 5.5 were written:

$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-renderer-repeat/check_runs.gd

Exit 0. Output after the banner: the same eight lines as in section 5.1, among them

```
DOCUMENT_CHECK table_rows=53 found_unchanged=53
RUN_INTEGRITY files=48 problems=0 not_counted=0 log_result_lines=48/48 log_commands=48/48 min_gap_between_runs_s=0.907 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0 state_hash_6bd225caf6707e06=48/48 constant_particles=48/48
CHECK_RUNS_OK
```

It rewrote `decision_tables.md` from the same 48 files, and every one of its 53 table rows is still found
unchanged in the addendum.
