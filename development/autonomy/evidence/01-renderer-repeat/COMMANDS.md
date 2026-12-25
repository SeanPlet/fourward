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
