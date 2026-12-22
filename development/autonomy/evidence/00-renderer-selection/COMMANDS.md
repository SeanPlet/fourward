# Command log of task `00-renderer-selection`

Every command was run from the repository root, one command per call. The output is the output that the tool
showed; long outputs are shortened only where the log says so. "Exit status 0" means that the tool reported no
non-zero exit status. Times are UTC unless a line says otherwise. Session 1 began on 2026-12-22 at about 22:50 UTC
(2026-12-23 00:50 local time, UTC+2).

Short names: **EV** is `res://development/autonomy/evidence/00-renderer-selection`. In the commands below the
paths are written in full, exactly as they were run.

## 1. Baseline before any measurement

### 1.1 `tools/dev/import`

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

Exit status 0. The terminal colour codes of the progress lines are left out; nothing else is changed. No
`ERROR`, `Parse Error:` or `SCRIPT ERROR:` line.

### 1.2 `tools/dev/run_tests`

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=2151 since_engine_start_msec=2326
TESTS_INFO passed=138 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=138 failed=0
```

Exit status 0.

### 1.3 `git status --short --untracked-files=all`

```
$ git status --short --untracked-files=all
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
```

Exit status 0. Only the supervisor's own ledgers differ from HEAD `dc2d171` before this task writes anything.

## 2. Preflight: do several commands of one tool block run one after the other?

The worker issues several tool calls in one block to save turns. Benchmark runs must never overlap
(`docs/BENCHMARKING.md` section 5.1), so two short runs were issued in one block first and their start times
compared. These two runs are **not measurements**: they are short (`--warmup=1 --duration=3`), they are kept in
`preflight/` and not in `bench/`, and they enter no table.

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=1 --duration=3 --run-kind=warm --label=preflight_serial_1 --out=res://development/autonomy/evidence/00-renderer-selection/preflight/serial_1.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=preflight_serial_1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=2108 mean_ms=1.4238 median_ms=1.384 p95_ms=1.691 p99_ms=1.94 max_ms=2.574 low1_fps=454.47 hitch33=0 hitch50=0 cpu_ms=0.5054 gpu_ms=0.8011 draw_calls=309.0 primitives=57932.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/preflight/serial_1.json
```

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=1 --duration=3 --run-kind=warm --label=preflight_serial_2 --out=res://development/autonomy/evidence/00-renderer-selection/preflight/serial_2.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=preflight_serial_2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=2081 mean_ms=1.4423 median_ms=1.422 p95_ms=1.701 p99_ms=1.917 max_ms=2.648 low1_fps=481.98 hitch33=0 hitch50=0 cpu_ms=0.5012 gpu_ms=0.8016 draw_calls=309.0 primitives=57932.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/preflight/serial_2.json
```

Both: exit status 0. Read from the two result files: `run.started_utc` is `2026-12-22T22:58:20` and
`2026-12-22T22:58:26`; `startup.time_to_scene_ready_ms` is 1277 and 816. The start time is taken when the scene is
ready. Run 1 was ready at :20 and then ran 1 s of warm-up and 3 s of measurement, so it ended at about :24. Run 2
was ready at :26 and its engine started 0.8 s before that. **The second run started after the first had ended**:
the calls of one block run one after the other. The check of section "Run integrity" repeats this test on the
recorded times of every measurement run.

## 3. Measurement runs

Fixed for every run: `--quality=high --seed=20261222 --warmup=5 --duration=20`, root viewport requested with
`--resolution 1920x1080`, `--disable-vsync`. A cold run has the engine flag `--clear-shader-cache` before the
`--` and `--run-kind=cold`; it is the first run of its block, and the three warm runs follow it directly. The
capture of a candidate is taken on its third warm run of condition A.

Order of the blocks: condition A for the four candidates, then condition B, then condition C. Inside a block:
`cold1`, `warm1`, `warm2`, `warm3`. Every run is its own process; no two runs overlapped (section "Run
integrity").

Each run printed the engine banner (`Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`), then
the renderer line that is quoted once per block, an empty line and exactly one `BENCH_RESULT` line, which is
quoted in full for every run. No run printed an `ERROR` or `WARNING` line unless the block says so. Exit status
0 for every run unless the block says otherwise.

### 3.1 Condition A (`--preset=representative`)

#### 3.1.1 Forward+ on D3D12 (incumbent)

Renderer line of all four runs: `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_d3d12_a_representative_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_a_representative_cold1.json
BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14063 mean_ms=1.4222 median_ms=1.399 p95_ms=1.682 p99_ms=1.927 max_ms=3.209 low1_fps=458.88 hitch33=0 hitch50=0 cpu_ms=0.4857 gpu_ms=0.81 draw_calls=307.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_a_representative_cold1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_a_representative_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_a_representative_warm1.json
BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14078 mean_ms=1.4207 median_ms=1.38 p95_ms=1.683 p99_ms=1.998 max_ms=3.022 low1_fps=445.39 hitch33=0 hitch50=0 cpu_ms=0.5034 gpu_ms=0.8176 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_a_representative_warm1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_a_representative_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_a_representative_warm2.json
BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14016 mean_ms=1.427 median_ms=1.388 p95_ms=1.686 p99_ms=1.978 max_ms=2.785 low1_fps=457.96 hitch33=0 hitch50=0 cpu_ms=0.5028 gpu_ms=0.8228 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_a_representative_warm2.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_a_representative_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_a_representative_warm3.json --capture=res://development/autonomy/evidence/00-renderer-selection/captures/forward_plus_d3d12.png
BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14056 mean_ms=1.423 median_ms=1.384 p95_ms=1.681 p99_ms=1.953 max_ms=2.992 low1_fps=457.57 hitch33=0 hitch50=0 cpu_ms=0.5036 gpu_ms=0.824 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_a_representative_warm3.json
```

#### 3.1.2 Mobile on D3D12

Renderer line of all four runs: `D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=mobile_d3d12_a_representative_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_a_representative_cold1.json
BENCH_RESULT valid=true label=mobile_d3d12_a_representative_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=mobile/d3d12 viewport=1920x1080 frames=15022 mean_ms=1.3314 median_ms=1.302 p95_ms=1.601 p99_ms=1.854 max_ms=3.0 low1_fps=462.72 hitch33=0 hitch50=0 cpu_ms=0.4782 gpu_ms=0.358 draw_calls=593.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_a_representative_cold1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_a_representative_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_a_representative_warm1.json
BENCH_RESULT valid=true label=mobile_d3d12_a_representative_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=15275 mean_ms=1.3094 median_ms=1.288 p95_ms=1.563 p99_ms=1.779 max_ms=3.505 low1_fps=489.43 hitch33=0 hitch50=0 cpu_ms=0.4752 gpu_ms=0.3544 draw_calls=593.0 primitives=58872.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_a_representative_warm1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_a_representative_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_a_representative_warm2.json
BENCH_RESULT valid=true label=mobile_d3d12_a_representative_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=14821 mean_ms=1.3495 median_ms=1.32 p95_ms=1.604 p99_ms=1.84 max_ms=3.455 low1_fps=471.13 hitch33=0 hitch50=0 cpu_ms=0.4805 gpu_ms=0.3641 draw_calls=593.0 primitives=58866.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_a_representative_warm2.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_a_representative_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_a_representative_warm3.json --capture=res://development/autonomy/evidence/00-renderer-selection/captures/mobile_d3d12.png
BENCH_RESULT valid=true label=mobile_d3d12_a_representative_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=14683 mean_ms=1.3622 median_ms=1.321 p95_ms=1.616 p99_ms=1.959 max_ms=3.063 low1_fps=445.0 hitch33=0 hitch50=0 cpu_ms=0.5211 gpu_ms=0.3692 draw_calls=593.0 primitives=58874.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_a_representative_warm3.json
```

#### 3.1.3 Forward+ on Vulkan

Renderer line of all four runs: `Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_vulkan_a_representative_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_a_representative_cold1.json
BENCH_RESULT valid=true label=forward_plus_vulkan_a_representative_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/vulkan viewport=1920x1080 frames=18842 mean_ms=1.0615 median_ms=1.02 p95_ms=1.345 p99_ms=1.557 max_ms=2.425 low1_fps=586.47 hitch33=0 hitch50=0 cpu_ms=0.4767 gpu_ms=0.8277 draw_calls=307.0 primitives=58872.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_a_representative_cold1.json

$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_a_representative_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_a_representative_warm1.json
BENCH_RESULT valid=true label=forward_plus_vulkan_a_representative_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=18625 mean_ms=1.0739 median_ms=1.029 p95_ms=1.365 p99_ms=1.56 max_ms=2.216 low1_fps=602.0 hitch33=0 hitch50=0 cpu_ms=0.4761 gpu_ms=0.8408 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_a_representative_warm1.json

$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_a_representative_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_a_representative_warm2.json
BENCH_RESULT valid=true label=forward_plus_vulkan_a_representative_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=18444 mean_ms=1.0844 median_ms=1.03 p95_ms=1.386 p99_ms=1.565 max_ms=2.238 low1_fps=598.27 hitch33=0 hitch50=0 cpu_ms=0.4751 gpu_ms=0.8518 draw_calls=308.0 primitives=58872.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_a_representative_warm2.json

$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_a_representative_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_a_representative_warm3.json --capture=res://development/autonomy/evidence/00-renderer-selection/captures/forward_plus_vulkan.png
BENCH_RESULT valid=true label=forward_plus_vulkan_a_representative_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=18199 mean_ms=1.099 median_ms=1.042 p95_ms=1.415 p99_ms=1.613 max_ms=2.449 low1_fps=560.94 hitch33=0 hitch50=0 cpu_ms=0.4776 gpu_ms=0.8591 draw_calls=308.0 primitives=58872.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_a_representative_warm3.json
```

#### 3.1.4 Compatibility on OpenGL

Renderer line of all four runs:
`OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=compatibility_opengl_a_representative_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_a_representative_cold1.json
BENCH_RESULT valid=true label=compatibility_opengl_a_representative_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=10260 mean_ms=1.9494 median_ms=1.897 p95_ms=2.295 p99_ms=2.874 max_ms=4.097 low1_fps=303.58 hitch33=0 hitch50=0 cpu_ms=1.598 gpu_ms=0.6466 draw_calls=683.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_a_representative_cold1.json

$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_a_representative_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_a_representative_warm1.json
BENCH_RESULT valid=true label=compatibility_opengl_a_representative_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=10277 mean_ms=1.9461 median_ms=1.892 p95_ms=2.285 p99_ms=2.907 max_ms=4.06 low1_fps=300.5 hitch33=0 hitch50=0 cpu_ms=1.5981 gpu_ms=0.6471 draw_calls=683.0 primitives=58867.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_a_representative_warm1.json

$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_a_representative_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_a_representative_warm2.json
BENCH_RESULT valid=true label=compatibility_opengl_a_representative_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=10330 mean_ms=1.9362 median_ms=1.888 p95_ms=2.259 p99_ms=2.723 max_ms=4.343 low1_fps=319.18 hitch33=0 hitch50=0 cpu_ms=1.5886 gpu_ms=0.6448 draw_calls=683.0 primitives=58872.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_a_representative_warm2.json

$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_a_representative_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_a_representative_warm3.json --capture=res://development/autonomy/evidence/00-renderer-selection/captures/compatibility_opengl.png
BENCH_RESULT valid=true label=compatibility_opengl_a_representative_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=10305 mean_ms=1.941 median_ms=1.888 p95_ms=2.277 p99_ms=2.947 max_ms=4.229 low1_fps=291.38 hitch33=0 hitch50=0 cpu_ms=1.592 gpu_ms=0.6434 draw_calls=683.0 primitives=58867.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_a_representative_warm3.json
```

### 3.2 Condition B (`--preset=heavy`)

#### 3.2.1 Forward+ on D3D12 (incumbent)

Renderer line of all four runs: `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_d3d12_b_heavy_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_b_heavy_cold1.json
BENCH_RESULT valid=true label=forward_plus_d3d12_b_heavy_cold1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=13324 mean_ms=1.5011 median_ms=1.492 p95_ms=1.75 p99_ms=1.95 max_ms=3.048 low1_fps=472.4 hitch33=0 hitch50=0 cpu_ms=0.54 gpu_ms=0.8454 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_b_heavy_cold1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_b_heavy_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_b_heavy_warm1.json
BENCH_RESULT valid=true label=forward_plus_d3d12_b_heavy_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13450 mean_ms=1.4871 median_ms=1.479 p95_ms=1.725 p99_ms=1.914 max_ms=3.173 low1_fps=482.24 hitch33=0 hitch50=0 cpu_ms=0.5375 gpu_ms=0.8525 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_b_heavy_warm1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_b_heavy_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_b_heavy_warm2.json
BENCH_RESULT valid=true label=forward_plus_d3d12_b_heavy_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12886 mean_ms=1.5522 median_ms=1.509 p95_ms=1.858 p99_ms=2.315 max_ms=3.276 low1_fps=386.35 hitch33=0 hitch50=0 cpu_ms=0.5803 gpu_ms=0.8543 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_b_heavy_warm2.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_b_heavy_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_b_heavy_warm3.json
BENCH_RESULT valid=true label=forward_plus_d3d12_b_heavy_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13429 mean_ms=1.4894 median_ms=1.471 p95_ms=1.742 p99_ms=1.99 max_ms=4.861 low1_fps=413.97 hitch33=0 hitch50=0 cpu_ms=0.5419 gpu_ms=0.8642 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_b_heavy_warm3.json
```

Note: `warm2` is slower than its two neighbours (p99 2.315 ms against 1.914 and 1.99; render CPU 0.5803 ms
against 0.5375 and 0.5419). Nothing was printed that explains it. The run is valid and is kept in the aggregate:
no run is dropped as an outlier (`docs/BENCHMARKING.md` section 5.5).

#### 3.2.2 Mobile on D3D12

Renderer line of all four runs: `D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=mobile_d3d12_b_heavy_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_b_heavy_cold1.json
BENCH_RESULT valid=true label=mobile_d3d12_b_heavy_cold1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=mobile/d3d12 viewport=1920x1080 frames=11803 mean_ms=1.6946 median_ms=1.681 p95_ms=2.001 p99_ms=2.21 max_ms=3.64 low1_fps=394.87 hitch33=0 hitch50=0 cpu_ms=0.6158 gpu_ms=0.4565 draw_calls=957.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_b_heavy_cold1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_b_heavy_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_b_heavy_warm1.json
BENCH_RESULT valid=true label=mobile_d3d12_b_heavy_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=11420 mean_ms=1.7514 median_ms=1.715 p95_ms=2.048 p99_ms=2.611 max_ms=3.367 low1_fps=344.09 hitch33=0 hitch50=0 cpu_ms=0.6943 gpu_ms=0.4722 draw_calls=957.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_b_heavy_warm1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_b_heavy_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_b_heavy_warm2.json
BENCH_RESULT valid=true label=mobile_d3d12_b_heavy_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=11806 mean_ms=1.6941 median_ms=1.679 p95_ms=2.002 p99_ms=2.179 max_ms=3.516 low1_fps=416.37 hitch33=0 hitch50=0 cpu_ms=0.616 gpu_ms=0.4609 draw_calls=957.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_b_heavy_warm2.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_b_heavy_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_b_heavy_warm3.json
BENCH_RESULT valid=true label=mobile_d3d12_b_heavy_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=12083 mean_ms=1.6552 median_ms=1.649 p95_ms=1.967 p99_ms=2.149 max_ms=3.664 low1_fps=423.01 hitch33=0 hitch50=0 cpu_ms=0.6119 gpu_ms=0.4502 draw_calls=957.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_b_heavy_warm3.json
```

Note: `warm1` is slower than its two neighbours (p99 2.611 ms against 2.179 and 2.149; render CPU 0.6943 ms
against 0.616 and 0.6119). Nothing was printed that explains it. The run is valid and is kept in the aggregate.

#### 3.2.3 Forward+ on Vulkan

Renderer line of all four runs: `Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_vulkan_b_heavy_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_b_heavy_cold1.json
BENCH_RESULT valid=true label=forward_plus_vulkan_b_heavy_cold1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/vulkan viewport=1920x1080 frames=18407 mean_ms=1.0866 median_ms=1.065 p95_ms=1.343 p99_ms=1.559 max_ms=2.615 low1_fps=569.31 hitch33=0 hitch50=0 cpu_ms=0.5311 gpu_ms=0.8504 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_b_heavy_cold1.json

$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_b_heavy_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_b_heavy_warm1.json
BENCH_RESULT valid=true label=forward_plus_vulkan_b_heavy_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=18252 mean_ms=1.0958 median_ms=1.07 p95_ms=1.356 p99_ms=1.53 max_ms=2.256 low1_fps=605.89 hitch33=0 hitch50=0 cpu_ms=0.5301 gpu_ms=0.8629 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_b_heavy_warm1.json

$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_b_heavy_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_b_heavy_warm2.json
BENCH_RESULT valid=true label=forward_plus_vulkan_b_heavy_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=17491 mean_ms=1.1435 median_ms=1.107 p95_ms=1.462 p99_ms=1.713 max_ms=2.189 low1_fps=549.69 hitch33=0 hitch50=0 cpu_ms=0.5671 gpu_ms=0.873 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_b_heavy_warm2.json

$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_b_heavy_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_b_heavy_warm3.json
BENCH_RESULT valid=true label=forward_plus_vulkan_b_heavy_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=17791 mean_ms=1.1242 median_ms=1.09 p95_ms=1.402 p99_ms=1.605 max_ms=3.01 low1_fps=571.5 hitch33=0 hitch50=0 cpu_ms=0.5366 gpu_ms=0.8864 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_b_heavy_warm3.json
```

#### 3.2.4 Compatibility on OpenGL

Renderer line of all four runs:
`OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=compatibility_opengl_b_heavy_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_b_heavy_cold1.json
BENCH_RESULT valid=true label=compatibility_opengl_b_heavy_cold1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8608 mean_ms=2.3234 median_ms=2.267 p95_ms=2.681 p99_ms=3.511 max_ms=4.662 low1_fps=254.89 hitch33=0 hitch50=0 cpu_ms=1.9639 gpu_ms=0.6914 draw_calls=1084.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_b_heavy_cold1.json

$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_b_heavy_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_b_heavy_warm1.json
BENCH_RESULT valid=true label=compatibility_opengl_b_heavy_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8598 mean_ms=2.3261 median_ms=2.273 p95_ms=2.703 p99_ms=3.474 max_ms=5.594 low1_fps=253.15 hitch33=0 hitch50=0 cpu_ms=1.9636 gpu_ms=0.6909 draw_calls=1084.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_b_heavy_warm1.json

$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_b_heavy_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_b_heavy_warm2.json
BENCH_RESULT valid=true label=compatibility_opengl_b_heavy_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8609 mean_ms=2.3232 median_ms=2.268 p95_ms=2.694 p99_ms=3.582 max_ms=4.717 low1_fps=254.08 hitch33=0 hitch50=0 cpu_ms=1.9627 gpu_ms=0.6935 draw_calls=1084.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_b_heavy_warm2.json

$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_b_heavy_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_b_heavy_warm3.json
BENCH_RESULT valid=true label=compatibility_opengl_b_heavy_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8615 mean_ms=2.3216 median_ms=2.268 p95_ms=2.677 p99_ms=3.529 max_ms=4.655 low1_fps=255.21 hitch33=0 hitch50=0 cpu_ms=1.9598 gpu_ms=0.691 draw_calls=1084.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_b_heavy_warm3.json
```

### 3.3 Condition C (`--preset=heavy --render-scale=2.0`, a labelled GPU-load proxy)

#### 3.3.1 Forward+ on D3D12 (incumbent)

Renderer line of all four runs: `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_d3d12_c_heavy_scale2_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_c_heavy_scale2_cold1.json
BENCH_RESULT valid=true label=forward_plus_d3d12_c_heavy_scale2_cold1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6483 mean_ms=3.085 median_ms=3.029 p95_ms=3.568 p99_ms=3.804 max_ms=5.852 low1_fps=253.59 hitch33=0 hitch50=0 cpu_ms=0.6314 gpu_ms=2.6761 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_c_heavy_scale2_cold1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_c_heavy_scale2_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_c_heavy_scale2_warm1.json
BENCH_RESULT valid=true label=forward_plus_d3d12_c_heavy_scale2_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6487 mean_ms=3.0833 median_ms=3.023 p95_ms=3.581 p99_ms=3.822 max_ms=4.336 low1_fps=253.32 hitch33=0 hitch50=0 cpu_ms=0.6044 gpu_ms=2.7143 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_c_heavy_scale2_warm1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_c_heavy_scale2_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_c_heavy_scale2_warm2.json
BENCH_RESULT valid=true label=forward_plus_d3d12_c_heavy_scale2_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6513 mean_ms=3.0711 median_ms=3.007 p95_ms=3.569 p99_ms=3.833 max_ms=4.275 low1_fps=253.5 hitch33=0 hitch50=0 cpu_ms=0.5975 gpu_ms=2.7185 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_c_heavy_scale2_warm2.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_d3d12_c_heavy_scale2_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_c_heavy_scale2_warm3.json
BENCH_RESULT valid=true label=forward_plus_d3d12_c_heavy_scale2_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6451 mean_ms=3.1005 median_ms=3.04 p95_ms=3.606 p99_ms=3.853 max_ms=4.216 low1_fps=253.03 hitch33=0 hitch50=0 cpu_ms=0.6015 gpu_ms=2.7243 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_c_heavy_scale2_warm3.json
```

#### 3.3.2 Mobile on D3D12

Renderer line of all four runs: `D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=mobile_d3d12_c_heavy_scale2_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_c_heavy_scale2_cold1.json
BENCH_RESULT valid=true label=mobile_d3d12_c_heavy_scale2_cold1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=mobile/d3d12 viewport=1920x1080 frames=11775 mean_ms=1.6986 median_ms=1.677 p95_ms=2.036 p99_ms=2.269 max_ms=3.9 low1_fps=399.97 hitch33=0 hitch50=0 cpu_ms=0.6224 gpu_ms=1.1849 draw_calls=957.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_c_heavy_scale2_cold1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_c_heavy_scale2_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_c_heavy_scale2_warm1.json
BENCH_RESULT valid=true label=mobile_d3d12_c_heavy_scale2_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=11126 mean_ms=1.7976 median_ms=1.757 p95_ms=2.137 p99_ms=2.587 max_ms=4.393 low1_fps=343.36 hitch33=0 hitch50=0 cpu_ms=0.6849 gpu_ms=1.1734 draw_calls=957.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_c_heavy_scale2_warm1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_c_heavy_scale2_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_c_heavy_scale2_warm2.json
BENCH_RESULT valid=true label=mobile_d3d12_c_heavy_scale2_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=11402 mean_ms=1.7541 median_ms=1.731 p95_ms=2.073 p99_ms=2.306 max_ms=4.292 low1_fps=357.12 hitch33=0 hitch50=0 cpu_ms=0.621 gpu_ms=1.1806 draw_calls=957.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_c_heavy_scale2_warm2.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=mobile_d3d12_c_heavy_scale2_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_c_heavy_scale2_warm3.json
BENCH_RESULT valid=true label=mobile_d3d12_c_heavy_scale2_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=11073 mean_ms=1.8063 median_ms=1.769 p95_ms=2.143 p99_ms=2.736 max_ms=3.802 low1_fps=332.12 hitch33=0 hitch50=0 cpu_ms=0.6848 gpu_ms=1.1761 draw_calls=957.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/mobile_d3d12_c_heavy_scale2_warm3.json
```

Note: the render GPU time of Mobile at render scale 2.0 is 1.17 to 1.18 ms against 2.71 to 2.72 ms for Forward+
on D3D12. The two candidates do different work at the `high` profile: Mobile has no SSAO
(`context.quality.not_available` of its result files; `docs/BENCHMARKING.md` section 6.2).

#### 3.3.3 Forward+ on Vulkan

Renderer line of all four runs: `Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=forward_plus_vulkan_c_heavy_scale2_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_c_heavy_scale2_cold1.json
BENCH_RESULT valid=true label=forward_plus_vulkan_c_heavy_scale2_cold1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/vulkan viewport=1920x1080 frames=6604 mean_ms=3.0288 median_ms=3.039 p95_ms=3.512 p99_ms=3.721 max_ms=5.82 low1_fps=243.55 hitch33=0 hitch50=0 cpu_ms=0.6216 gpu_ms=2.7824 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_c_heavy_scale2_cold1.json

$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_c_heavy_scale2_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_c_heavy_scale2_warm1.json
BENCH_RESULT valid=true label=forward_plus_vulkan_c_heavy_scale2_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=6534 mean_ms=3.0611 median_ms=3.068 p95_ms=3.55 p99_ms=3.766 max_ms=5.706 low1_fps=239.24 hitch33=0 hitch50=0 cpu_ms=0.601 gpu_ms=2.8158 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_c_heavy_scale2_warm1.json

$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_c_heavy_scale2_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_c_heavy_scale2_warm2.json
BENCH_RESULT valid=true label=forward_plus_vulkan_c_heavy_scale2_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=6497 mean_ms=3.0785 median_ms=3.087 p95_ms=3.563 p99_ms=3.815 max_ms=6.061 low1_fps=235.63 hitch33=0 hitch50=0 cpu_ms=0.6185 gpu_ms=2.8282 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_c_heavy_scale2_warm2.json

$ tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=forward_plus_vulkan_c_heavy_scale2_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_c_heavy_scale2_warm3.json
BENCH_RESULT valid=true label=forward_plus_vulkan_c_heavy_scale2_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/vulkan viewport=1920x1080 frames=6465 mean_ms=3.0937 median_ms=3.096 p95_ms=3.577 p99_ms=3.793 max_ms=6.218 low1_fps=236.93 hitch33=0 hitch50=0 cpu_ms=0.6178 gpu_ms=2.8366 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_c_heavy_scale2_warm3.json
```

#### 3.3.4 Compatibility on OpenGL

Renderer line of all four runs:
`OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti`

```
$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=compatibility_opengl_c_heavy_scale2_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_c_heavy_scale2_cold1.json
BENCH_RESULT valid=true label=compatibility_opengl_c_heavy_scale2_cold1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8327 mean_ms=2.402 median_ms=2.33 p95_ms=2.888 p99_ms=3.651 max_ms=5.347 low1_fps=245.09 hitch33=0 hitch50=0 cpu_ms=2.0205 gpu_ms=1.4254 draw_calls=1084.0 primitives=109286.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_c_heavy_scale2_cold1.json

$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_c_heavy_scale2_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_c_heavy_scale2_warm1.json
BENCH_RESULT valid=true label=compatibility_opengl_c_heavy_scale2_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8670 mean_ms=2.307 median_ms=2.269 p95_ms=2.677 p99_ms=3.166 max_ms=4.664 low1_fps=279.83 hitch33=0 hitch50=0 cpu_ms=1.9343 gpu_ms=1.419 draw_calls=1084.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_c_heavy_scale2_warm1.json

$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_c_heavy_scale2_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_c_heavy_scale2_warm2.json
BENCH_RESULT valid=true label=compatibility_opengl_c_heavy_scale2_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8467 mean_ms=2.3623 median_ms=2.307 p95_ms=2.798 p99_ms=3.255 max_ms=4.942 low1_fps=270.86 hitch33=0 hitch50=0 cpu_ms=1.9799 gpu_ms=1.416 draw_calls=1084.0 primitives=109286.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_c_heavy_scale2_warm2.json

$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=compatibility_opengl_c_heavy_scale2_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_c_heavy_scale2_warm3.json
BENCH_RESULT valid=true label=compatibility_opengl_c_heavy_scale2_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=gl_compatibility/opengl3 viewport=1920x1080 frames=8606 mean_ms=2.3241 median_ms=2.263 p95_ms=2.734 p99_ms=3.585 max_ms=4.804 low1_fps=252.56 hitch33=0 hitch50=0 cpu_ms=1.9622 gpu_ms=1.4432 draw_calls=1084.0 primitives=109286.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/bench/compatibility_opengl_c_heavy_scale2_warm3.json
```

All 48 measurement runs (four candidates, three conditions, one cold and three warm runs each) ended with exit
status 0 and one `BENCH_RESULT valid=true` line. No run failed, none was repeated, none printed an `ERROR` or
`WARNING` line. Session 1 made no other run in `bench/`.

LOG-CONTINUES-HERE
