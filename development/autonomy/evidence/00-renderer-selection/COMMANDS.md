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

## 4. Run integrity

`check_runs.gd` (in this folder) reads the 48 result files, applies the rule of TD-017 item 3 to each, checks
the times of the runs against each other, compares the log above with the files, and writes
`decision_tables.md`. It reads files of this repository only.

### 4.1 First run (session 1): failed, cause in the script

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd
RUN_INTEGRITY files=48 problems=48 log_result_lines=0/48 log_commands=48/48 min_gap_between_runs_s=-0.0 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_FAILED
```

Exit status 1. Only these two lines were kept word for word. The run also printed 48 lines that began with
`PROBLEM`, one per run, all with the same text after the run name ("its BENCH_RESULT line is not exactly once in
COMMANDS.md"); they were not copied at the time. No line reported a wrong renderer, driver, viewport, VSync
mode, frame cap, seed, profile, preset, render scale, run kind, label, warm-up, duration, an invalid
measurement or an overlap.

Diagnosis (session 2): the script compared the whole logged `BENCH_RESULT` line with
`BenchResult.headline(<result read from the JSON file>)` as text. A result that is read back from JSON holds
every number as a floating-point value, so the regenerated line prints `hitch33=0.0 hitch50=0.0` where the run
itself printed `hitch33=0 hitch50=0`. The logged lines are right; the comparison was wrong. The logged lines
were not touched. The script now compares the two lines field by field: as text, and where the texts differ, as
numbers; it prints which fields were equal only as numbers.

### 4.2 Second run (session 2): passed

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

HEADLINE_DIAGNOSIS logged      BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14063 mean_ms=1.4222 median_ms=1.399 p95_ms=1.682 p99_ms=1.927 max_ms=3.209 low1_fps=458.88 hitch33=0 hitch50=0 cpu_ms=0.4857 gpu_ms=0.81 draw_calls=307.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_a_representative_cold1.json
HEADLINE_DIAGNOSIS regenerated BENCH_RESULT valid=true label=forward_plus_d3d12_a_representative_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14063 mean_ms=1.4222 median_ms=1.399 p95_ms=1.682 p99_ms=1.927 max_ms=3.209 low1_fps=458.88 hitch33=0.0 hitch50=0.0 cpu_ms=0.4857 gpu_ms=0.81 draw_calls=307.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_d3d12_a_representative_cold1.json
DOCUMENT_CHECK skipped: res://docs/RENDERER_DECISION.md does not exist yet
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:48,hitch50:48
RUN_WINDOW first_scene_ready_utc=2026-12-22T22:58:46 last_scene_ready_utc=2026-12-22T23:24:51
RUN_INTEGRITY files=48 problems=0 log_result_lines=48/48 log_commands=48/48 min_gap_between_runs_s=-0.016 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0. What it shows, and its limits:

- All 48 files carry the renderer and driver of their candidate, a 1920x1080 root viewport, VSync `disabled`,
  `max_fps` 0, `valid_render_measurement` true, seed 20261222, the `high` profile, the preset and render scale
  of their condition, their run kind, their label, a warm-up of 5 s and a duration of 20 s (`problems=0`).
- Every logged `BENCH_RESULT` line equals the line regenerated from its file in every field; in 48 runs the
  fields `hitch33` and `hitch50` are equal as numbers and not as text (`0` against `0.0`). Every logged command
  equals `<engine part> -- <context.user_args of the file>`.
- No run had an unfocused window at the start, at the end or in a snapshot; none had a frame over 33 ms; none
  compiled a pipeline inside the measured interval.
- `min_gap_between_runs_s=-0.016`: the smallest distance between the computed end of one run (scene ready +
  first frame + 5 s + measured seconds) and the computed engine start of the next (scene ready - time to scene
  ready). `run.started_utc` has a resolution of one second, so this value is exact to about one second only;
  the script reports an overlap only below -1 s. That runs of one tool block do not overlap is shown by the
  preflight of section 2.
- The script found no outlier rule to apply: no run is dropped. The two warm runs noted in sections 3.2.1 and
  3.2.2 as slower than their neighbours are inside the aggregates.

## 5. Index

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-renderer-selection/bench
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=48 valid=48 invalid=0 unreadable=0 warm_configurations=12 out=res://development/autonomy/evidence/00-renderer-selection/bench/INDEX.md
```

Exit status 0. `bench/INDEX.md` lists every run file with its renderer and driver (the candidate), preset and
render scale (the condition), run kind, validity and headline numbers, and the twelve warm aggregates. The
index is written by the tool and is not edited by hand; the runs that are slower than their neighbours are
named in `bench/RUN_NOTES.md`.

## 6. Captures

Each candidate's capture was written by its run `<candidate>_a_representative_warm3` (section 3.1), after the
measured interval, at scenario time 6.0 s. All four files are 1920x1080 PNGs. They were opened one by one in
session 2. What is visible:

- `captures/forward_plus_d3d12.png` and `captures/forward_plus_vulkan.png`: the same picture to the eye
  (composition, colours, shadow shapes, glow around the particle trails).
- `captures/mobile_d3d12.png`: the same composition, colours and shadows as the two Forward+ pictures. No
  difference could be named with certainty at full view. Mobile ran the `high` profile without SSAO
  (`context.quality.not_available`), so the soft darkening in corners that SSAO adds is absent; it is too weak
  in this flat-coloured corridor to be pointed out by eye.
- `captures/compatibility_opengl.png`: clearly lighter and less saturated. The facades on the right are nearly
  white, the track is a lighter blue-grey, the racers and the yellow obstacle are paler (the red racer reads as
  salmon, the purple one as light pink), the particles are nearly white with a wider bright halo, and the far
  end of the corridor washes out to white. The shadows have the same shapes and directions.

The positions of the particles differ a little between the pictures (`docs/BENCHMARKING.md` section 11:
GPU particles are simulated with the frame times of the run).

## 7. `--gpu-profile` diagnostic in condition C (no measurement)

Two short runs without `--out`. They enter no table: a profiling run is a diagnosis
(`docs/BENCHMARKING.md` section 10). Purpose: to see which render passes make up the GPU time of the incumbent
at render scale 2.0, and which of them Mobile does not run.

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --gpu-profile -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=1 --duration=3 --label=gpu-profile-c-forward-plus-d3d12
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

GPU PROFILE (total 2.688ms): 
	-Render Depth Pre-Pass: 0.41257154901954ms
	-Resolve Depth Pre-Pass (MSAA): 0.16048873698593ms
	-Setup Shadows: 0.02341190445859ms
	-Render Directional/SpotLight Shadows: 0.02225575969861ms
	-Prepare Depth for SSAO/SSIL: 0.03184383176886ms
	-Process SSAO: 0.35154536554584ms
	-Pre Opaque Render: 0.01491364292132ms
	-Render Opaque Pass: 0.99731232399164ms
	-Render Sky: 0.01154816903149ms
	-Render 3D Transparent Pass: 0.03199333685181ms
	-Resolve Color: 0.09673759865998ms
	-Tonemap: 0.07171441391853ms
	-Glow: 0.39973824840051ms
	-Update GPUParticles: 0.04394677944754ms
GPU PROFILE (total 2.731ms): 
	-Update GPUParticles: 0.04363605040538ms
	-Render Depth Pre-Pass: 0.41856954067568ms
	-Resolve Depth Pre-Pass (MSAA): 0.1584496558467ms
	-Setup Shadows: 0.02304108384289ms
	-Render Directional/SpotLight Shadows: 0.02322467067574ms
	-Prepare Depth for SSAO/SSIL: 0.03214553941654ms
	-Process SSAO: 0.31334220306783ms
	-Pre Opaque Render: 0.01704118221621ms
	-Render Opaque Pass: 0.99181308022028ms
	-Render Sky: 0.01079113272172ms
	-Render 3D Transparent Pass: 0.039461989946ms
	-Resolve Color: 0.09684185438518ms
	-Tonemap: 0.06633559963371ms
	-Glow: 0.39895649197735ms
GPU PROFILE (total 2.92ms): 
	-Update GPUParticles: 0.04328566354419ms
	-Render Depth Pre-Pass: 0.41813635447669ms
	-Resolve Depth Pre-Pass (MSAA): 0.15833364819723ms
	-Setup Shadows: 0.02301580035497ms
	-Render Directional/SpotLight Shadows: 0.02580319359189ms
	-Prepare Depth for SSAO/SSIL: 0.03177139645531ms
	-Process SSAO: 0.31316564650763ms
	-Pre Opaque Render: 0.01531747030833ms
	-Render Opaque Pass: 0.99452669658358ms
	-Process Post Opaque Compositor Effects: 0.0135174448528ms
	-Render Sky: 0.01385714061677ms
	-Render 3D Transparent Pass: 0.03170156024751ms
	-Resolve Color: 0.0962762862917ms
	-Tonemap: 0.0661144438244ms
	-Glow: 0.40033707391648ms
BENCH_RESULT valid=true label=gpu-profile-c-forward-plus-d3d12 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=1920x1080 frames=940 mean_ms=3.1947 median_ms=3.122 p95_ms=3.646 p99_ms=3.892 max_ms=14.673 low1_fps=167.1 hitch33=0 hitch50=0 cpu_ms=0.6279 gpu_ms=2.7226 draw_calls=363.0 primitives=104927.0 hash=d3e12cf57f9d out=-
```

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync --gpu-profile -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=1 --duration=3 --label=gpu-profile-c-mobile-d3d12
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

GPU PROFILE (total 1.184ms): 
	-Setup Shadows: 0.01786899199146ms
	-Render Shadows: 0.02132948469335ms
	-Render Opaque + Transparent: 0.97049103077207ms
	-Tonemap: 0.03367442753963ms
	-Glow: 0.03832742106708ms
	-Update GPUParticles: 0.03950114240995ms
GPU PROFILE (total 1.211ms): 
	-Update GPUParticles: 0.04028435919782ms
	-Setup Shadows: 0.01784176449124ms
	-Render Shadows: 0.02233448817576ms
	-Render Opaque + Transparent: 1.00004775232548ms
	-Tonemap: 0.02735974119722ms
	-Glow: 0.03865455723495ms
GPU PROFILE (total 1.173ms): 
	-Update GPUParticles: 0.04048946925572ms
	-Setup Shadows: 0.01779822281429ms
	-Render Shadows: 0.02550714697157ms
	-Render Opaque + Transparent: 1.00274287632533ms
	-Tonemap: 0.02910357202802ms
	-Glow: 0.03858201163156ms
BENCH_RESULT valid=true label=gpu-profile-c-mobile-d3d12 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=unspecified renderer=mobile/d3d12 viewport=1920x1080 frames=1669 mean_ms=1.7982 median_ms=1.746 p95_ms=2.115 p99_ms=2.801 max_ms=11.861 low1_fps=256.98 hitch33=0 hitch50=0 cpu_ms=0.6905 gpu_ms=1.1602 draw_calls=957.0 primitives=104931.0 hash=d3e12cf57f9d out=-
```

Both: exit status 0. The `BENCH_RESULT` lines of these two runs are not measurements (1 s of warm-up, 3 s,
profiling on, no result file). Reading of the three blocks of each run:

| Pass | Forward+ on D3D12, ms | Mobile on D3D12, ms |
|---|---|---|
| Total of a block | 2.688, 2.731, 2.92 | 1.184, 1.211, 1.173 |
| Render Opaque Pass / Render Opaque + Transparent | 0.997, 0.992, 0.995 | 0.970, 1.000, 1.003 |
| Render Depth Pre-Pass | 0.413, 0.419, 0.418 | no such pass |
| Resolve Depth Pre-Pass (MSAA) | 0.160, 0.158, 0.158 | no such pass |
| Prepare Depth for SSAO/SSIL + Process SSAO | 0.383, 0.345, 0.345 | no such pass (SSAO is not available) |
| Glow | 0.400, 0.399, 0.400 | 0.038, 0.039, 0.039 |
| Resolve Color | 0.097, 0.097, 0.096 | no such pass |
| Tonemap | 0.072, 0.066, 0.066 | 0.034, 0.027, 0.029 |

(The sums of the SSAO row are 0.03184 + 0.35155, 0.03215 + 0.31334 and 0.03177 + 0.31317, rounded.) The main
colour pass costs the same on both. The gap comes from passes that Mobile does not have: SSAO with about 0.35
to 0.38 ms, the depth pre-pass with its MSAA resolve with about 0.58 ms, a glow that costs ten times less on
Mobile, the colour resolve and tone mapping. Whether the depth pre-pass and its resolve would be cheaper or
absent on Forward+ without SSAO was not examined. What this GPU, far above midrange, hides or exaggerates is
unknown.

## 8. Supplementary condition D: `--preset=heavy --render-scale=2.0 --quality=medium` (outside TD-017)

**Not one of the three conditions of TD-017 and no part of the test of its item 5.** The conditions of the
protocol are fixed at `--quality=high`, where Mobile runs without SSAO. The `medium` profile switches SSAO off
for every method (and uses MSAA 2x, two shadow splits, a 2048 shadow atlas: `docs/BENCHMARKING.md` section 6.1),
so both D3D12 candidates run all of it. The question: how large is the lead of Mobile under the four-times
pixel load when both do the same listed work? Result files in `supplementary/`, same block form as section 3
(the cold run first), started after the diagnostic of section 7, nothing else running.

Renderer lines as in section 3: `D3D12 12_0 - Forward+ - ...` for the first four runs, `D3D12 12_0 - Forward
Mobile - ...` for the last four.

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=supp_forward_plus_d3d12_d_heavy_scale2_medium_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_forward_plus_d3d12_d_heavy_scale2_medium_cold1.json
BENCH_RESULT valid=true label=supp_forward_plus_d3d12_d_heavy_scale2_medium_cold1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9566 mean_ms=2.0909 median_ms=2.049 p95_ms=2.485 p99_ms=2.71 max_ms=3.632 low1_fps=352.63 hitch33=0 hitch50=0 cpu_ms=0.498 gpu_ms=1.7029 draw_calls=287.0 primitives=84212.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_forward_plus_d3d12_d_heavy_scale2_medium_cold1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=supp_forward_plus_d3d12_d_heavy_scale2_medium_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_forward_plus_d3d12_d_heavy_scale2_medium_warm1.json
BENCH_RESULT valid=true label=supp_forward_plus_d3d12_d_heavy_scale2_medium_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9417 mean_ms=2.1239 median_ms=2.078 p95_ms=2.532 p99_ms=2.746 max_ms=3.276 low1_fps=351.25 hitch33=0 hitch50=0 cpu_ms=0.4985 gpu_ms=1.7313 draw_calls=287.0 primitives=84213.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_forward_plus_d3d12_d_heavy_scale2_medium_warm1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=supp_forward_plus_d3d12_d_heavy_scale2_medium_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_forward_plus_d3d12_d_heavy_scale2_medium_warm2.json
BENCH_RESULT valid=true label=supp_forward_plus_d3d12_d_heavy_scale2_medium_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9360 mean_ms=2.1369 median_ms=2.094 p95_ms=2.538 p99_ms=2.73 max_ms=3.061 low1_fps=355.46 hitch33=0 hitch50=0 cpu_ms=0.4795 gpu_ms=1.7473 draw_calls=287.0 primitives=84212.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_forward_plus_d3d12_d_heavy_scale2_medium_warm2.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=supp_forward_plus_d3d12_d_heavy_scale2_medium_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_forward_plus_d3d12_d_heavy_scale2_medium_warm3.json
BENCH_RESULT valid=true label=supp_forward_plus_d3d12_d_heavy_scale2_medium_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9364 mean_ms=2.1359 median_ms=2.096 p95_ms=2.54 p99_ms=2.758 max_ms=3.565 low1_fps=351.35 hitch33=0 hitch50=0 cpu_ms=0.4801 gpu_ms=1.7466 draw_calls=287.0 primitives=84213.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_forward_plus_d3d12_d_heavy_scale2_medium_warm3.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=supp_mobile_d3d12_d_heavy_scale2_medium_cold1 --out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_mobile_d3d12_d_heavy_scale2_medium_cold1.json
BENCH_RESULT valid=true label=supp_mobile_d3d12_d_heavy_scale2_medium_cold1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=cold renderer=mobile/d3d12 viewport=1920x1080 frames=12179 mean_ms=1.6423 median_ms=1.596 p95_ms=1.933 p99_ms=2.362 max_ms=3.752 low1_fps=366.93 hitch33=0 hitch50=0 cpu_ms=0.6065 gpu_ms=1.0173 draw_calls=924.0 primitives=84213.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_mobile_d3d12_d_heavy_scale2_medium_cold1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=supp_mobile_d3d12_d_heavy_scale2_medium_warm1 --out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_mobile_d3d12_d_heavy_scale2_medium_warm1.json
BENCH_RESULT valid=true label=supp_mobile_d3d12_d_heavy_scale2_medium_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=12209 mean_ms=1.6382 median_ms=1.606 p95_ms=1.93 p99_ms=2.166 max_ms=3.876 low1_fps=398.91 hitch33=0 hitch50=0 cpu_ms=0.577 gpu_ms=1.0314 draw_calls=924.0 primitives=84212.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_mobile_d3d12_d_heavy_scale2_medium_warm1.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=supp_mobile_d3d12_d_heavy_scale2_medium_warm2 --out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_mobile_d3d12_d_heavy_scale2_medium_warm2.json
BENCH_RESULT valid=true label=supp_mobile_d3d12_d_heavy_scale2_medium_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=12130 mean_ms=1.6489 median_ms=1.6 p95_ms=1.945 p99_ms=2.511 max_ms=3.766 low1_fps=349.61 hitch33=0 hitch50=0 cpu_ms=0.6058 gpu_ms=1.0334 draw_calls=924.0 primitives=84212.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_mobile_d3d12_d_heavy_scale2_medium_warm2.json

$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=supp_mobile_d3d12_d_heavy_scale2_medium_warm3 --out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_mobile_d3d12_d_heavy_scale2_medium_warm3.json
BENCH_RESULT valid=true label=supp_mobile_d3d12_d_heavy_scale2_medium_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=2.0 run_kind=warm renderer=mobile/d3d12 viewport=1920x1080 frames=12204 mean_ms=1.6388 median_ms=1.601 p95_ms=1.944 p99_ms=2.196 max_ms=3.894 low1_fps=389.87 hitch33=0 hitch50=0 cpu_ms=0.5791 gpu_ms=1.0358 draw_calls=924.0 primitives=84213.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-renderer-selection/supplementary/supp_mobile_d3d12_d_heavy_scale2_medium_warm3.json
```

All eight: exit status 0, one `BENCH_RESULT valid=true` line, no `ERROR` or `WARNING` line. Warm p99 frame
times: Forward+ on D3D12 2.746, 2.73, 2.758 ms (median 2.746); Mobile on D3D12 2.166, 2.511, 2.196 ms (median
2.196). Mobile leads by 2.746 - 2.196 = 0.550 ms; the ranges 2.166 to 2.511 and 2.73 to 2.758 do not overlap;
0.550 is below 0.83. Read with the rule of item 5, the lead of Mobile at this profile would not be material.
The index of these runs is section 8.1.

### 8.1 Index of the supplementary runs

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-renderer-selection/supplementary
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=8 valid=8 invalid=0 unreadable=0 warm_configurations=2 out=res://development/autonomy/evidence/00-renderer-selection/supplementary/INDEX.md
```

Exit status 0. These eight files are not in `bench/` and not in `bench/INDEX.md`, so that the index of the
protocol's 48 runs holds the protocol's runs only.

## 9. Capability probe

`capability_probe.gd` (in this folder) builds one small scene per capability, draws it, reads the root
viewport back and judges pixels or engine counters; every test has a control, and engine warnings and errors
are collected per result. It writes `probe/<candidate>.json` and the contact sheet `probe/<candidate>.png`
(tiles of 320x180, six per row, in the order of the `tile=` numbers). It is run rendered, once per candidate,
in a 1280x720 window, and refuses a run whose rendering method or driver is not the named candidate. It
measures no speed. It cannot bake a lightmap: the test `lightmap_display` shows data made by hand.

### 9.1 First run on Forward+ on D3D12 (session 3), before two changes of the judging code

```
$ tools/dev/capture res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd --resolution 1280x720 -- --name=forward_plus_d3d12
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

CAPABILITY_PROBE_BEGIN name=forward_plus_d3d12 method=forward_plus driver=d3d12 display=Windows window=1280x720
CAP calibration/four_markers verdict=works markers_found=4 markers=4 centre_lum=0.000 beside_marker_lum=0.000 image=1280x720 window=1280x720 visible_rect=1920x1080 marker0_pixel=331,205 marker0_unproject_position=496.8,308.4 messages=0 tile=0
CAP anti_aliasing/control_off verdict=works blended_pixels=0 grey_levels=0 read_back_msaa_ssaa_taa=0/0/false messages=0 tile=1
CAP anti_aliasing/msaa_2x verdict=works blended_pixels=744 grey_levels=1 read_back_msaa_ssaa_taa=1/0/false messages=0 tile=2
CAP anti_aliasing/msaa_4x verdict=works blended_pixels=1224 grey_levels=3 read_back_msaa_ssaa_taa=2/0/false messages=0 tile=3
CAP anti_aliasing/msaa_8x verdict=works blended_pixels=1369 grey_levels=7 read_back_msaa_ssaa_taa=3/0/false messages=0 tile=4
CAP anti_aliasing/fxaa verdict=works blended_pixels=1926 grey_levels=9 read_back_msaa_ssaa_taa=0/1/false messages=0 tile=5
CAP anti_aliasing/smaa verdict=works blended_pixels=1152 grey_levels=7 read_back_msaa_ssaa_taa=0/2/false messages=0 tile=6
CAP anti_aliasing/taa verdict=works blended_pixels=1273 grey_levels=12 read_back_msaa_ssaa_taa=0/0/true messages=0 tile=7
CAP directional_shadow/control_shadow_off verdict=works open_ground_lum=1.000 ground_under_plate_lum=1.000 messages=0 tile=8
CAP directional_shadow/orthogonal verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=9
CAP directional_shadow/two_splits verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=10
CAP directional_shadow/four_splits verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=11
CAP glow/control_glow_off verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/1.00 messages=0 tile=12
CAP glow/default_settings verdict=works halo_lum_beside_energy_4=0.468 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/1.00 messages=0 tile=13
CAP glow/intensity_1.0 verdict=works halo_lum_beside_energy_4=0.810 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=1.00/1.00 messages=0 tile=14
CAP glow/hdr_threshold_3.0 verdict=works halo_lum_beside_energy_4=0.265 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/3.00 messages=0 tile=15
CAP glow/hdr_threshold_6.0 verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/6.00 messages=0 tile=16
CAP multimesh/100_instances_with_colours verdict=works instances_with_their_colour=100 instances=100 dark_gaps_between_instances=90 gaps=90 draw_calls_in_frame=1 objects_in_frame=1 messages=0 tile=17
CAP visibility_range/control_no_range verdict=works visible_near_end15_near_begin15_far_end15_far_begin15=1111 expected=1111 messages=0 tile=18
CAP visibility_range/begin_and_end verdict=works visible_near_end15_near_begin15_far_end15_far_begin15=1001 expected=1001 messages=0 tile=19
CAP visibility_range/fade_self verdict=works box_lum_by_camera_distance=5m:1.00,7m:0.95,9m:0.75,10m:0.57,11m:0.31,13m:0.00 distances_with_a_partly_transparent_box=3 messages=0 tile=20
CAP visibility_range/visibility_parent verdict=works parent_child_visible_at_10m=01 parent_child_visible_at_20m=10 expected=01 then 10 messages=0 tile=21
CAP mesh_lod/lod_of_2_triangles_for_2048 verdict=works primitives_with_lod_near=2048 primitives_with_lod_far=2 primitives_without_lod_near=2048 primitives_without_lod_far=2048 plane_visible_in_all_four=true messages=0 tile=22
CAP occlusion_culling/60_boxes_behind_a_box_occluder verdict=works objects_in_frame_without=61 objects_in_frame_with=1 read_back_use_occlusion_culling=true messages=0 tile=23
CAP lightmap_display/control_without_lightmap verdict=works left_rgb=0.00,0.00,0.00 right_rgb=0.00,0.00,0.00 messages=0 tile=24
CAP lightmap_display/hand_made_lightmap_data verdict=works left_rgb=1.00,0.00,0.00 right_rgb=0.00,1.00,0.00 texture_create_error=0 messages=0 tile=25
CAP custom_shader/banded_light_function verdict=works levels_on_banded_sphere=4 levels_on_standard_sphere=12 banded_bright_side_lum=1.000 banded_dark_side_lum=0.000 messages=0 tile=26
CAP emissive_sign/emission_texture_without_light verdict=works left_rgb=1.00,0.00,1.00 right_rgb=0.00,1.00,1.00 unlit_neighbour_lum=0.000 messages=0 tile=27
CAP particles/gpu_particles_3d verdict=works bright_pixels_in_emitter_box=7113 bright_pixels_between_emitters=0 messages=0 tile=28
CAP particles/cpu_particles_3d verdict=works bright_pixels_in_emitter_box=7074 bright_pixels_between_emitters=0 messages=0 tile=29
CAP resolution_scaling/control_scale_1.0 verdict=works blended_pixels=0 messages=0 tile=30
CAP resolution_scaling/bilinear_0.5 verdict=works pixels_changed_against_scale_1.0=3168 pixels_different_from_bilinear_0.5=-1 blended_pixels=3616 image=1280x720 read_back_mode_scale=0/0.50 messages=0 tile=31
CAP resolution_scaling/bilinear_2.0 verdict=works pixels_changed_against_scale_1.0=972 pixels_different_from_bilinear_0.5=-1 blended_pixels=972 image=1280x720 read_back_mode_scale=0/2.00 messages=0 tile=32
CAP resolution_scaling/fsr1_0.5 verdict=works pixels_changed_against_scale_1.0=2936 pixels_different_from_bilinear_0.5=2372 blended_pixels=2932 image=1280x720 read_back_mode_scale=1/0.50 messages=0 tile=33
CAP resolution_scaling/fsr2_0.5 verdict=works pixels_changed_against_scale_1.0=2670 pixels_different_from_bilinear_0.5=2643 blended_pixels=3057 image=1280x720 read_back_mode_scale=2/0.50 messages=0 tile=34
CAP resolution_scaling/nearest_0.5 verdict=works pixels_changed_against_scale_1.0=740 pixels_different_from_bilinear_0.5=3168 blended_pixels=0 image=1280x720 read_back_mode_scale=5/0.50 messages=0 tile=35
CAP ssao_informational/control_ssao_off verdict=works floor_at_box_lum=0.796 open_floor_lum=0.796 messages=0 tile=36
CAP ssao_informational/ssao_on verdict=no_effect floor_at_box_lum=0.780 open_floor_lum=0.796 messages=0 tile=37
CAP depth_fog_informational/control_fog_off verdict=works emitter_rgb=1.00,1.00,1.00 messages=0 tile=38
CAP depth_fog_informational/fog_on verdict=works emitter_rgb=1.00,0.51,0.51 messages=0 tile=39
CAP_BAKE verdict=unverified lightmap_gi_has_method_bake=false lightmap_gi_methods_with_bake_in_the_name=set_bake_quality,get_bake_quality lightmapper_rd_class_exists=true lightmapper_rd_can_instantiate=true lightmapper_rd_has_method_bake=false editor_hint=false
CAPABILITY_PROBE_END name=forward_plus_d3d12 records=40 works=39 no_effect=1 inconclusive=0 records_with_engine_messages=0 tiles=40 calibrated=true sheet=res://development/autonomy/evidence/00-renderer-selection/probe/forward_plus_d3d12.png json=res://development/autonomy/evidence/00-renderer-selection/probe/forward_plus_d3d12.json
```

Exit status 0. No `ERROR`, `WARNING` or `SCRIPT ERROR` line. The contact sheet of this run was opened. Seen,
tile by tile: 0 four white markers; 1 to 7 the slanted white edge at 1:1, stepped in 1 and smoother in 2 to 7;
8 lit ground with the plate and no shadow, 9 to 11 the same with a black shadow under the plate; 12 two
emitters without a halo, 13 a soft halo round the bright one only, 14 a larger halo, 15 a smaller one, 16
none; 17 the grid of 100 coloured squares; 18 four white boxes, 19 two of them; 20 a grey (half transparent)
box; 21 the green parent alone; 22 the white plane; 23 the grey wall with nothing behind it showing; 24 black,
25 the quad red on the left and green on the right; 26 a sphere in four flat bands beside a smoothly shaded
one; 27 the sign magenta and cyan, the box beside it invisible; 28 and 29 two clouds of white particles; 30
to 35 the edge again (31 soft steps, 33 and 34 sharper, 35 coarse steps without grey); 36 a flat grey floor
on which the box cannot be told from the floor, 37 the same with a faint dark smudge on the floor in front of
the box; 38 a white square on black, 39 a pink square on red.

Reading of two results, and the two changes made to the script after this run (both change how a picture is
judged, neither changes a scene):

1. `custom_shader`: the count `levels_on_standard_sphere=12` merged neighbouring values, so a smooth gradient
   counted as few levels, and it passed its limit of 12 by chance. The count is now the number of distinct
   8-bit values on the row, without merging (`distinct_values_on_..._sphere`); limits: at least 30 on the
   standard sphere, 2 to 8 on the banded one.
2. `ssao_informational`: `ssao_on` read 0.780 against 0.796 at one point 12 cm in front of the box, below the
   first limit of 0.03, while tile 37 shows the darkening. The verdict `no_effect` of this run is therefore a
   limit set too high, not a missing effect. The test now takes the darkest pixel of the floor strip up to
   0.5 m in front of the box (`darkest_floor_at_box_lum`) and asks for a darkening of more than 0.01 against
   the control, whose two values must agree within 0.005.

Also read from the first line: `Camera3D.unproject_position` gave 496.8,308.4 for the marker that lies at
pixel 331,205 of the 1280x720 picture. It answers in the units of the stretched canvas (visible rectangle
1920x1080), not in pixels of the picture: 496.8 x 1280 / 1920 = 331.2. The probe does not use it.

The files `probe/forward_plus_d3d12.json` and `probe/forward_plus_d3d12.png` of this run are replaced by the
next run of the same candidate; the complete output of this run is the block above.

### 9.2 Forward+ on D3D12 (session 4, the script as it now stands)

```
$ tools/dev/capture res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd --resolution 1280x720 -- --name=forward_plus_d3d12
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

CAPABILITY_PROBE_BEGIN name=forward_plus_d3d12 method=forward_plus driver=d3d12 display=Windows window=1280x720
CAP calibration/four_markers verdict=works markers_found=4 markers=4 centre_lum=0.000 beside_marker_lum=0.000 image=1280x720 window=1280x720 visible_rect=1920x1080 marker0_pixel=331,205 marker0_unproject_position=496.8,308.4 messages=0 tile=0
CAP anti_aliasing/control_off verdict=works blended_pixels=0 grey_levels=0 read_back_msaa_ssaa_taa=0/0/false messages=0 tile=1
CAP anti_aliasing/msaa_2x verdict=works blended_pixels=744 grey_levels=1 read_back_msaa_ssaa_taa=1/0/false messages=0 tile=2
CAP anti_aliasing/msaa_4x verdict=works blended_pixels=1224 grey_levels=3 read_back_msaa_ssaa_taa=2/0/false messages=0 tile=3
CAP anti_aliasing/msaa_8x verdict=works blended_pixels=1369 grey_levels=7 read_back_msaa_ssaa_taa=3/0/false messages=0 tile=4
CAP anti_aliasing/fxaa verdict=works blended_pixels=1926 grey_levels=9 read_back_msaa_ssaa_taa=0/1/false messages=0 tile=5
CAP anti_aliasing/smaa verdict=works blended_pixels=1152 grey_levels=7 read_back_msaa_ssaa_taa=0/2/false messages=0 tile=6
CAP anti_aliasing/taa verdict=works blended_pixels=1273 grey_levels=12 read_back_msaa_ssaa_taa=0/0/true messages=0 tile=7
CAP directional_shadow/control_shadow_off verdict=works open_ground_lum=1.000 ground_under_plate_lum=1.000 messages=0 tile=8
CAP directional_shadow/orthogonal verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=9
CAP directional_shadow/two_splits verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=10
CAP directional_shadow/four_splits verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=11
CAP glow/control_glow_off verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/1.00 messages=0 tile=12
CAP glow/default_settings verdict=works halo_lum_beside_energy_4=0.468 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/1.00 messages=0 tile=13
CAP glow/intensity_1.0 verdict=works halo_lum_beside_energy_4=0.810 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=1.00/1.00 messages=0 tile=14
CAP glow/hdr_threshold_3.0 verdict=works halo_lum_beside_energy_4=0.265 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/3.00 messages=0 tile=15
CAP glow/hdr_threshold_6.0 verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/6.00 messages=0 tile=16
CAP multimesh/100_instances_with_colours verdict=works instances_with_their_colour=100 instances=100 dark_gaps_between_instances=90 gaps=90 draw_calls_in_frame=1 objects_in_frame=1 messages=0 tile=17
CAP visibility_range/control_no_range verdict=works visible_near_end15_near_begin15_far_end15_far_begin15=1111 expected=1111 messages=0 tile=18
CAP visibility_range/begin_and_end verdict=works visible_near_end15_near_begin15_far_end15_far_begin15=1001 expected=1001 messages=0 tile=19
CAP visibility_range/fade_self verdict=works box_lum_by_camera_distance=5m:1.00,7m:0.95,9m:0.75,10m:0.57,11m:0.31,13m:0.00 distances_with_a_partly_transparent_box=3 messages=0 tile=20
CAP visibility_range/visibility_parent verdict=works parent_child_visible_at_10m=01 parent_child_visible_at_20m=10 expected=01 then 10 messages=0 tile=21
CAP mesh_lod/lod_of_2_triangles_for_2048 verdict=works primitives_with_lod_near=2048 primitives_with_lod_far=2 primitives_without_lod_near=2048 primitives_without_lod_far=2048 plane_visible_in_all_four=true messages=0 tile=22
CAP occlusion_culling/60_boxes_behind_a_box_occluder verdict=works objects_in_frame_without=61 objects_in_frame_with=1 read_back_use_occlusion_culling=true messages=0 tile=23
CAP lightmap_display/control_without_lightmap verdict=works left_rgb=0.00,0.00,0.00 right_rgb=0.00,0.00,0.00 messages=0 tile=24
CAP lightmap_display/hand_made_lightmap_data verdict=works left_rgb=1.00,0.00,0.00 right_rgb=0.00,1.00,0.00 texture_create_error=0 messages=0 tile=25
CAP custom_shader/banded_light_function verdict=works distinct_values_on_banded_sphere=4 distinct_values_on_standard_sphere=125 banded_bright_side_lum=1.000 banded_dark_side_lum=0.000 messages=0 tile=26
CAP emissive_sign/emission_texture_without_light verdict=works left_rgb=1.00,0.00,1.00 right_rgb=0.00,1.00,1.00 unlit_neighbour_lum=0.000 messages=0 tile=27
CAP particles/gpu_particles_3d verdict=works bright_pixels_in_emitter_box=7048 bright_pixels_between_emitters=0 messages=0 tile=28
CAP particles/cpu_particles_3d verdict=works bright_pixels_in_emitter_box=6941 bright_pixels_between_emitters=0 messages=0 tile=29
CAP resolution_scaling/control_scale_1.0 verdict=works blended_pixels=0 messages=0 tile=30
CAP resolution_scaling/bilinear_0.5 verdict=works pixels_changed_against_scale_1.0=3168 pixels_different_from_bilinear_0.5=-1 blended_pixels=3616 image=1280x720 read_back_mode_scale=0/0.50 messages=0 tile=31
CAP resolution_scaling/bilinear_2.0 verdict=works pixels_changed_against_scale_1.0=972 pixels_different_from_bilinear_0.5=-1 blended_pixels=972 image=1280x720 read_back_mode_scale=0/2.00 messages=0 tile=32
CAP resolution_scaling/fsr1_0.5 verdict=works pixels_changed_against_scale_1.0=2936 pixels_different_from_bilinear_0.5=2372 blended_pixels=2932 image=1280x720 read_back_mode_scale=1/0.50 messages=0 tile=33
CAP resolution_scaling/fsr2_0.5 verdict=works pixels_changed_against_scale_1.0=2670 pixels_different_from_bilinear_0.5=2643 blended_pixels=3057 image=1280x720 read_back_mode_scale=2/0.50 messages=0 tile=34
CAP resolution_scaling/nearest_0.5 verdict=works pixels_changed_against_scale_1.0=740 pixels_different_from_bilinear_0.5=3168 blended_pixels=0 image=1280x720 read_back_mode_scale=5/0.50 messages=0 tile=35
CAP ssao_informational/control_ssao_off verdict=works darkest_floor_at_box_lum=0.796 open_floor_lum=0.796 messages=0 tile=36
CAP ssao_informational/ssao_on verdict=works darkest_floor_at_box_lum=0.776 open_floor_lum=0.796 messages=0 tile=37
CAP depth_fog_informational/control_fog_off verdict=works emitter_rgb=1.00,1.00,1.00 messages=0 tile=38
CAP depth_fog_informational/fog_on verdict=works emitter_rgb=1.00,0.51,0.51 messages=0 tile=39
CAP_BAKE verdict=unverified lightmap_gi_has_method_bake=false lightmap_gi_methods_with_bake_in_the_name=set_bake_quality,get_bake_quality lightmapper_rd_class_exists=true lightmapper_rd_can_instantiate=true lightmapper_rd_has_method_bake=false editor_hint=false
CAPABILITY_PROBE_END name=forward_plus_d3d12 records=40 works=40 no_effect=0 inconclusive=0 records_with_engine_messages=0 tiles=40 calibrated=true sheet=res://development/autonomy/evidence/00-renderer-selection/probe/forward_plus_d3d12.png json=res://development/autonomy/evidence/00-renderer-selection/probe/forward_plus_d3d12.json
```

Exit status 0. The edited script ran at its first attempt: no `SCRIPT ERROR`, `ERROR` or `WARNING` line.
Against section 9.1 only the two edited judgements and the particle counts differ: `custom_shader` now reports
4 distinct values on the banded sphere and 125 on the standard one; `ssao_on` is `works` (darkest floor pixel
0.776 against 0.796 in the control); the bright-pixel counts of the two particle tests are 7048 and 6941
(7113 and 7074 in section 9.1: particles are not the same from run to run). `probe/forward_plus_d3d12.json`
and `.png` are now those of this run.

### 9.3 Mobile on D3D12

```
$ tools/dev/capture res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd --rendering-method mobile --resolution 1280x720 -- --name=mobile_d3d12
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

CAPABILITY_PROBE_BEGIN name=mobile_d3d12 method=mobile driver=d3d12 display=Windows window=1280x720
CAP calibration/four_markers verdict=works markers_found=4 markers=4 centre_lum=0.000 beside_marker_lum=0.000 image=1280x720 window=1280x720 visible_rect=1920x1080 marker0_pixel=331,205 marker0_unproject_position=496.8,308.4 messages=0 tile=0
CAP anti_aliasing/control_off verdict=works blended_pixels=0 grey_levels=0 read_back_msaa_ssaa_taa=0/0/false messages=0 tile=1
CAP anti_aliasing/msaa_2x verdict=works blended_pixels=744 grey_levels=1 read_back_msaa_ssaa_taa=1/0/false messages=0 tile=2
CAP anti_aliasing/msaa_4x verdict=works blended_pixels=1224 grey_levels=3 read_back_msaa_ssaa_taa=2/0/false messages=0 tile=3
CAP anti_aliasing/msaa_8x verdict=works blended_pixels=1369 grey_levels=7 read_back_msaa_ssaa_taa=3/0/false messages=0 tile=4
CAP anti_aliasing/fxaa verdict=works blended_pixels=1926 grey_levels=9 read_back_msaa_ssaa_taa=0/1/false messages=0 tile=5
CAP anti_aliasing/smaa verdict=works blended_pixels=1152 grey_levels=7 read_back_msaa_ssaa_taa=0/2/false messages=0 tile=6
WARNING: TAA is only available when using the Forward+ renderer.
   at: viewport_set_use_taa (servers/rendering/renderer_viewport.cpp:1478)
   GDScript backtrace (most recent call first):
       [0] _test_anti_aliasing (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:444)
       [1] _reset (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:168)
CAP anti_aliasing/taa verdict=no_effect blended_pixels=0 grey_levels=0 read_back_msaa_ssaa_taa=0/0/true messages=1 tile=7
CAP_MESSAGE anti_aliasing/taa warning: TAA is only available when using the Forward+ renderer. (viewport_set_use_taa, servers/rendering/renderer_viewport.cpp:1478)
CAP directional_shadow/control_shadow_off verdict=works open_ground_lum=1.000 ground_under_plate_lum=1.000 messages=0 tile=8
CAP directional_shadow/orthogonal verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=9
CAP directional_shadow/two_splits verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=10
CAP directional_shadow/four_splits verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=11
CAP glow/control_glow_off verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/1.00 messages=0 tile=12
CAP glow/default_settings verdict=works halo_lum_beside_energy_4=0.170 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/1.00 messages=0 tile=13
CAP glow/intensity_1.0 verdict=works halo_lum_beside_energy_4=0.316 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=1.00/1.00 messages=0 tile=14
CAP glow/hdr_threshold_3.0 verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/3.00 messages=0 tile=15
CAP glow/hdr_threshold_6.0 verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/6.00 messages=0 tile=16
CAP multimesh/100_instances_with_colours verdict=works instances_with_their_colour=100 instances=100 dark_gaps_between_instances=90 gaps=90 draw_calls_in_frame=1 objects_in_frame=1 messages=0 tile=17
CAP visibility_range/control_no_range verdict=works visible_near_end15_near_begin15_far_end15_far_begin15=1111 expected=1111 messages=0 tile=18
CAP visibility_range/begin_and_end verdict=works visible_near_end15_near_begin15_far_end15_far_begin15=1001 expected=1001 messages=0 tile=19
CAP visibility_range/fade_self verdict=no_effect box_lum_by_camera_distance=5m:1.00,7m:1.00,9m:1.00,10m:1.00,11m:1.00,13m:0.00 distances_with_a_partly_transparent_box=0 messages=0 tile=20
CAP visibility_range/visibility_parent verdict=works parent_child_visible_at_10m=01 parent_child_visible_at_20m=10 expected=01 then 10 messages=0 tile=21
CAP mesh_lod/lod_of_2_triangles_for_2048 verdict=works primitives_with_lod_near=2048 primitives_with_lod_far=2 primitives_without_lod_near=2048 primitives_without_lod_far=2048 plane_visible_in_all_four=true messages=0 tile=22
CAP occlusion_culling/60_boxes_behind_a_box_occluder verdict=works objects_in_frame_without=61 objects_in_frame_with=1 read_back_use_occlusion_culling=true messages=0 tile=23
CAP lightmap_display/control_without_lightmap verdict=works left_rgb=0.00,0.00,0.00 right_rgb=0.00,0.00,0.00 messages=0 tile=24
CAP lightmap_display/hand_made_lightmap_data verdict=works left_rgb=1.00,0.00,0.00 right_rgb=0.00,1.00,0.00 texture_create_error=0 messages=0 tile=25
CAP custom_shader/banded_light_function verdict=works distinct_values_on_banded_sphere=4 distinct_values_on_standard_sphere=123 banded_bright_side_lum=1.000 banded_dark_side_lum=0.000 messages=0 tile=26
CAP emissive_sign/emission_texture_without_light verdict=works left_rgb=1.00,0.00,1.00 right_rgb=0.00,1.00,1.00 unlit_neighbour_lum=0.000 messages=0 tile=27
CAP particles/gpu_particles_3d verdict=works bright_pixels_in_emitter_box=6817 bright_pixels_between_emitters=0 messages=0 tile=28
CAP particles/cpu_particles_3d verdict=works bright_pixels_in_emitter_box=6881 bright_pixels_between_emitters=0 messages=0 tile=29
CAP resolution_scaling/control_scale_1.0 verdict=works blended_pixels=0 messages=0 tile=30
CAP resolution_scaling/bilinear_0.5 verdict=works pixels_changed_against_scale_1.0=3168 pixels_different_from_bilinear_0.5=-1 blended_pixels=3616 image=1280x720 read_back_mode_scale=0/0.50 messages=0 tile=31
CAP resolution_scaling/bilinear_2.0 verdict=works pixels_changed_against_scale_1.0=972 pixels_different_from_bilinear_0.5=-1 blended_pixels=972 image=1280x720 read_back_mode_scale=0/2.00 messages=0 tile=32
WARNING: FSR1 3D scaling is only available when using the Forward+ renderer.
   at: viewport_set_scaling_3d_mode (servers/rendering/renderer_viewport.cpp:1056)
   GDScript backtrace (most recent call first):
       [0] _test_resolution_scaling (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:1006)
       [1] _reset (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:168)
CAP resolution_scaling/fsr1_0.5 verdict=no_effect pixels_changed_against_scale_1.0=3168 pixels_different_from_bilinear_0.5=0 blended_pixels=3616 image=1280x720 read_back_mode_scale=1/0.50 messages=1 tile=33
CAP_MESSAGE resolution_scaling/fsr1_0.5 warning: FSR1 3D scaling is only available when using the Forward+ renderer. (viewport_set_scaling_3d_mode, servers/rendering/renderer_viewport.cpp:1056)
WARNING: FSR2 3D scaling is only available when using the Forward+ renderer.
   at: viewport_set_scaling_3d_mode (servers/rendering/renderer_viewport.cpp:1060)
   GDScript backtrace (most recent call first):
       [0] _test_resolution_scaling (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:1006)
       [1] _reset (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:168)
CAP resolution_scaling/fsr2_0.5 verdict=no_effect pixels_changed_against_scale_1.0=3168 pixels_different_from_bilinear_0.5=0 blended_pixels=3616 image=1280x720 read_back_mode_scale=2/0.50 messages=1 tile=34
CAP_MESSAGE resolution_scaling/fsr2_0.5 warning: FSR2 3D scaling is only available when using the Forward+ renderer. (viewport_set_scaling_3d_mode, servers/rendering/renderer_viewport.cpp:1060)
CAP resolution_scaling/nearest_0.5 verdict=works pixels_changed_against_scale_1.0=740 pixels_different_from_bilinear_0.5=3168 blended_pixels=0 image=1280x720 read_back_mode_scale=5/0.50 messages=0 tile=35
CAP ssao_informational/control_ssao_off verdict=works darkest_floor_at_box_lum=0.796 open_floor_lum=0.796 messages=0 tile=36
WARNING: Screen-space ambient occlusion (SSAO) is only available when using the Forward+ or Compatibility renderers.
   at: environment_set_ssao (servers/rendering/storage/environment_storage.cpp:700)
   GDScript backtrace (most recent call first):
       [0] _test_ssao (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:1046)
       [1] _reset (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:168)
CAP ssao_informational/ssao_on verdict=no_effect darkest_floor_at_box_lum=0.796 open_floor_lum=0.796 messages=1 tile=37
CAP_MESSAGE ssao_informational/ssao_on warning: Screen-space ambient occlusion (SSAO) is only available when using the Forward+ or Compatibility renderers. (environment_set_ssao, servers/rendering/storage/environment_storage.cpp:700)
CAP depth_fog_informational/control_fog_off verdict=works emitter_rgb=1.00,1.00,1.00 messages=0 tile=38
CAP depth_fog_informational/fog_on verdict=works emitter_rgb=1.00,0.51,0.51 messages=0 tile=39
CAP_BAKE verdict=unverified lightmap_gi_has_method_bake=false lightmap_gi_methods_with_bake_in_the_name=set_bake_quality,get_bake_quality lightmapper_rd_class_exists=true lightmapper_rd_can_instantiate=true lightmapper_rd_has_method_bake=false editor_hint=false
CAPABILITY_PROBE_END name=mobile_d3d12 records=40 works=35 no_effect=5 inconclusive=0 records_with_engine_messages=4 tiles=40 calibrated=true sheet=res://development/autonomy/evidence/00-renderer-selection/probe/mobile_d3d12.png json=res://development/autonomy/evidence/00-renderer-selection/probe/mobile_d3d12.json
```

Exit status 0. Five results are `no_effect`; four of them carry an engine warning that names the reason:
TAA, FSR 1, FSR 2 and SSAO are refused by the engine on this rendering method (the values read back still
show the request: `read_back_msaa_ssaa_taa=0/0/true`, `read_back_mode_scale=1/0.50` and `2/0.50`; FSR 1 and
FSR 2 at 0.5 give a picture with 0 pixels different from bilinear at 0.5). The fifth, `visibility_range/fade_self`,
has no engine message: the box is fully opaque at 5, 7, 9, 10 and 11 m and gone at 13 m, so the range hides
it, and the fade between does not happen.

### 9.4 Forward+ on Vulkan

```
$ tools/dev/godot --rendering-driver vulkan -s res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd --resolution 1280x720 -- --name=forward_plus_vulkan
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

CAPABILITY_PROBE_BEGIN name=forward_plus_vulkan method=forward_plus driver=vulkan display=Windows window=1280x720
CAP calibration/four_markers verdict=works markers_found=4 markers=4 centre_lum=0.000 beside_marker_lum=0.000 image=1280x720 window=1280x720 visible_rect=1920x1080 marker0_pixel=331,205 marker0_unproject_position=496.8,308.4 messages=0 tile=0
CAP anti_aliasing/control_off verdict=works blended_pixels=0 grey_levels=0 read_back_msaa_ssaa_taa=0/0/false messages=0 tile=1
CAP anti_aliasing/msaa_2x verdict=works blended_pixels=744 grey_levels=1 read_back_msaa_ssaa_taa=1/0/false messages=0 tile=2
CAP anti_aliasing/msaa_4x verdict=works blended_pixels=1224 grey_levels=3 read_back_msaa_ssaa_taa=2/0/false messages=0 tile=3
CAP anti_aliasing/msaa_8x verdict=works blended_pixels=1369 grey_levels=7 read_back_msaa_ssaa_taa=3/0/false messages=0 tile=4
CAP anti_aliasing/fxaa verdict=works blended_pixels=1926 grey_levels=9 read_back_msaa_ssaa_taa=0/1/false messages=0 tile=5
CAP anti_aliasing/smaa verdict=works blended_pixels=1152 grey_levels=7 read_back_msaa_ssaa_taa=0/2/false messages=0 tile=6
CAP anti_aliasing/taa verdict=works blended_pixels=1273 grey_levels=12 read_back_msaa_ssaa_taa=0/0/true messages=0 tile=7
CAP directional_shadow/control_shadow_off verdict=works open_ground_lum=1.000 ground_under_plate_lum=1.000 messages=0 tile=8
CAP directional_shadow/orthogonal verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=9
CAP directional_shadow/two_splits verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=10
CAP directional_shadow/four_splits verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=11
CAP glow/control_glow_off verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/1.00 messages=0 tile=12
CAP glow/default_settings verdict=works halo_lum_beside_energy_4=0.468 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/1.00 messages=0 tile=13
CAP glow/intensity_1.0 verdict=works halo_lum_beside_energy_4=0.810 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=1.00/1.00 messages=0 tile=14
CAP glow/hdr_threshold_3.0 verdict=works halo_lum_beside_energy_4=0.265 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/3.00 messages=0 tile=15
CAP glow/hdr_threshold_6.0 verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.737 top_centre_lum=0.000 read_back_intensity_threshold=0.30/6.00 messages=0 tile=16
CAP multimesh/100_instances_with_colours verdict=works instances_with_their_colour=100 instances=100 dark_gaps_between_instances=90 gaps=90 draw_calls_in_frame=1 objects_in_frame=1 messages=0 tile=17
CAP visibility_range/control_no_range verdict=works visible_near_end15_near_begin15_far_end15_far_begin15=1111 expected=1111 messages=0 tile=18
CAP visibility_range/begin_and_end verdict=works visible_near_end15_near_begin15_far_end15_far_begin15=1001 expected=1001 messages=0 tile=19
CAP visibility_range/fade_self verdict=works box_lum_by_camera_distance=5m:1.00,7m:0.95,9m:0.75,10m:0.57,11m:0.31,13m:0.00 distances_with_a_partly_transparent_box=3 messages=0 tile=20
CAP visibility_range/visibility_parent verdict=works parent_child_visible_at_10m=01 parent_child_visible_at_20m=10 expected=01 then 10 messages=0 tile=21
CAP mesh_lod/lod_of_2_triangles_for_2048 verdict=works primitives_with_lod_near=2048 primitives_with_lod_far=2 primitives_without_lod_near=2048 primitives_without_lod_far=2048 plane_visible_in_all_four=true messages=0 tile=22
CAP occlusion_culling/60_boxes_behind_a_box_occluder verdict=works objects_in_frame_without=61 objects_in_frame_with=1 read_back_use_occlusion_culling=true messages=0 tile=23
CAP lightmap_display/control_without_lightmap verdict=works left_rgb=0.00,0.00,0.00 right_rgb=0.00,0.00,0.00 messages=0 tile=24
CAP lightmap_display/hand_made_lightmap_data verdict=works left_rgb=1.00,0.00,0.00 right_rgb=0.00,1.00,0.00 texture_create_error=0 messages=0 tile=25
CAP custom_shader/banded_light_function verdict=works distinct_values_on_banded_sphere=4 distinct_values_on_standard_sphere=125 banded_bright_side_lum=1.000 banded_dark_side_lum=0.000 messages=0 tile=26
CAP emissive_sign/emission_texture_without_light verdict=works left_rgb=1.00,0.00,1.00 right_rgb=0.00,1.00,1.00 unlit_neighbour_lum=0.000 messages=0 tile=27
CAP particles/gpu_particles_3d verdict=works bright_pixels_in_emitter_box=7123 bright_pixels_between_emitters=0 messages=0 tile=28
CAP particles/cpu_particles_3d verdict=works bright_pixels_in_emitter_box=6787 bright_pixels_between_emitters=0 messages=0 tile=29
CAP resolution_scaling/control_scale_1.0 verdict=works blended_pixels=0 messages=0 tile=30
CAP resolution_scaling/bilinear_0.5 verdict=works pixels_changed_against_scale_1.0=3168 pixels_different_from_bilinear_0.5=-1 blended_pixels=3616 image=1280x720 read_back_mode_scale=0/0.50 messages=0 tile=31
CAP resolution_scaling/bilinear_2.0 verdict=works pixels_changed_against_scale_1.0=972 pixels_different_from_bilinear_0.5=-1 blended_pixels=972 image=1280x720 read_back_mode_scale=0/2.00 messages=0 tile=32
CAP resolution_scaling/fsr1_0.5 verdict=works pixels_changed_against_scale_1.0=2936 pixels_different_from_bilinear_0.5=2372 blended_pixels=2932 image=1280x720 read_back_mode_scale=1/0.50 messages=0 tile=33
CAP resolution_scaling/fsr2_0.5 verdict=works pixels_changed_against_scale_1.0=2670 pixels_different_from_bilinear_0.5=2643 blended_pixels=3057 image=1280x720 read_back_mode_scale=2/0.50 messages=0 tile=34
CAP resolution_scaling/nearest_0.5 verdict=works pixels_changed_against_scale_1.0=740 pixels_different_from_bilinear_0.5=3168 blended_pixels=0 image=1280x720 read_back_mode_scale=5/0.50 messages=0 tile=35
CAP ssao_informational/control_ssao_off verdict=works darkest_floor_at_box_lum=0.796 open_floor_lum=0.796 messages=0 tile=36
CAP ssao_informational/ssao_on verdict=works darkest_floor_at_box_lum=0.776 open_floor_lum=0.796 messages=0 tile=37
CAP depth_fog_informational/control_fog_off verdict=works emitter_rgb=1.00,1.00,1.00 messages=0 tile=38
CAP depth_fog_informational/fog_on verdict=works emitter_rgb=1.00,0.51,0.51 messages=0 tile=39
CAP_BAKE verdict=unverified lightmap_gi_has_method_bake=false lightmap_gi_methods_with_bake_in_the_name=set_bake_quality,get_bake_quality lightmapper_rd_class_exists=true lightmapper_rd_can_instantiate=true lightmapper_rd_has_method_bake=false editor_hint=false
CAPABILITY_PROBE_END name=forward_plus_vulkan records=40 works=40 no_effect=0 inconclusive=0 records_with_engine_messages=0 tiles=40 calibrated=true sheet=res://development/autonomy/evidence/00-renderer-selection/probe/forward_plus_vulkan.png json=res://development/autonomy/evidence/00-renderer-selection/probe/forward_plus_vulkan.json
```

Exit status 0. Every `CAP` line equals that of Forward+ on D3D12 (section 9.2) except the bright-pixel counts of
the two particle tests (7123 and 6787). This run also shows that a script can read the root viewport back and
save a PNG with `tools/dev/godot --rendering-driver vulkan`, without `tools/dev/capture` (TD-017 item 9).

### 9.5 Compatibility on OpenGL

```
$ tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility -s res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd --resolution 1280x720 -- --name=compatibility_opengl
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti

CAPABILITY_PROBE_BEGIN name=compatibility_opengl method=gl_compatibility driver=opengl3 display=Windows window=1280x720
CAP calibration/four_markers verdict=works markers_found=4 markers=4 centre_lum=0.000 beside_marker_lum=0.000 image=1280x720 window=1280x720 visible_rect=1920x1080 marker0_pixel=331,205 marker0_unproject_position=496.8,308.4 messages=0 tile=0
CAP anti_aliasing/control_off verdict=works blended_pixels=0 grey_levels=0 read_back_msaa_ssaa_taa=0/0/false messages=0 tile=1
CAP anti_aliasing/msaa_2x verdict=works blended_pixels=744 grey_levels=1 read_back_msaa_ssaa_taa=1/0/false messages=0 tile=2
CAP anti_aliasing/msaa_4x verdict=works blended_pixels=1224 grey_levels=3 read_back_msaa_ssaa_taa=2/0/false messages=0 tile=3
CAP anti_aliasing/msaa_8x verdict=works blended_pixels=1369 grey_levels=7 read_back_msaa_ssaa_taa=3/0/false messages=0 tile=4
WARNING: Screen-space AA is only available when using the Forward+ or Mobile renderer.
   at: viewport_set_screen_space_aa (servers/rendering/renderer_viewport.cpp:1463)
   GDScript backtrace (most recent call first):
       [0] _test_anti_aliasing (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:443)
       [1] _reset (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:168)
CAP anti_aliasing/fxaa verdict=no_effect blended_pixels=0 grey_levels=0 read_back_msaa_ssaa_taa=0/1/false messages=1 tile=5
CAP_MESSAGE anti_aliasing/fxaa warning: Screen-space AA is only available when using the Forward+ or Mobile renderer. (viewport_set_screen_space_aa, servers/rendering/renderer_viewport.cpp:1463)
CAP anti_aliasing/smaa verdict=no_effect blended_pixels=0 grey_levels=0 read_back_msaa_ssaa_taa=0/2/false messages=0 tile=6
WARNING: TAA is only available when using the Forward+ renderer.
   at: viewport_set_use_taa (servers/rendering/renderer_viewport.cpp:1478)
   GDScript backtrace (most recent call first):
       [0] _test_anti_aliasing (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:444)
       [1] _reset (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:168)
CAP anti_aliasing/taa verdict=no_effect blended_pixels=0 grey_levels=0 read_back_msaa_ssaa_taa=0/0/true messages=1 tile=7
CAP_MESSAGE anti_aliasing/taa warning: TAA is only available when using the Forward+ renderer. (viewport_set_use_taa, servers/rendering/renderer_viewport.cpp:1478)
CAP directional_shadow/control_shadow_off verdict=works open_ground_lum=1.000 ground_under_plate_lum=1.000 messages=0 tile=8
CAP directional_shadow/orthogonal verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=9
CAP directional_shadow/two_splits verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=10
CAP directional_shadow/four_splits verdict=works open_ground_lum=1.000 ground_under_plate_lum=0.000 messages=0 tile=11
CAP glow/control_glow_off verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.502 top_centre_lum=0.000 read_back_intensity_threshold=0.30/1.00 messages=0 tile=12
CAP glow/default_settings verdict=works halo_lum_beside_energy_4=0.201 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.502 top_centre_lum=0.000 read_back_intensity_threshold=0.30/1.00 messages=0 tile=13
CAP glow/intensity_1.0 verdict=works halo_lum_beside_energy_4=0.685 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.502 top_centre_lum=0.000 read_back_intensity_threshold=1.00/1.00 messages=0 tile=14
CAP glow/hdr_threshold_3.0 verdict=works halo_lum_beside_energy_4=0.069 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.502 top_centre_lum=0.000 read_back_intensity_threshold=0.30/3.00 messages=0 tile=15
CAP glow/hdr_threshold_6.0 verdict=works halo_lum_beside_energy_4=0.000 halo_lum_beside_energy_0.5=0.000 emitter_4_lum=1.000 emitter_0.5_lum=0.502 top_centre_lum=0.000 read_back_intensity_threshold=0.30/6.00 messages=0 tile=16
CAP multimesh/100_instances_with_colours verdict=works instances_with_their_colour=100 instances=100 dark_gaps_between_instances=90 gaps=90 draw_calls_in_frame=1 objects_in_frame=1 messages=0 tile=17
CAP visibility_range/control_no_range verdict=works visible_near_end15_near_begin15_far_end15_far_begin15=1111 expected=1111 messages=0 tile=18
CAP visibility_range/begin_and_end verdict=works visible_near_end15_near_begin15_far_end15_far_begin15=1001 expected=1001 messages=0 tile=19
CAP visibility_range/fade_self verdict=no_effect box_lum_by_camera_distance=5m:1.00,7m:1.00,9m:1.00,10m:1.00,11m:1.00,13m:0.00 distances_with_a_partly_transparent_box=0 messages=0 tile=20
CAP visibility_range/visibility_parent verdict=works parent_child_visible_at_10m=01 parent_child_visible_at_20m=10 expected=01 then 10 messages=0 tile=21
CAP mesh_lod/lod_of_2_triangles_for_2048 verdict=works primitives_with_lod_near=2048 primitives_with_lod_far=2 primitives_without_lod_near=2048 primitives_without_lod_far=2048 plane_visible_in_all_four=true messages=0 tile=22
CAP occlusion_culling/60_boxes_behind_a_box_occluder verdict=works objects_in_frame_without=61 objects_in_frame_with=1 read_back_use_occlusion_culling=true messages=0 tile=23
CAP lightmap_display/control_without_lightmap verdict=works left_rgb=0.00,0.00,0.00 right_rgb=0.00,0.00,0.00 messages=0 tile=24
ERROR: Parameter "texture" is null.
   at: texture_get_size (drivers/gles3/storage/texture_storage.cpp:2285)
   GDScript backtrace (most recent call first):
       [0] _test_lightmap_display (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:824)
       [1] _reset (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:168)
ERROR: Parameter "texture" is null.
   at: texture_get_texid (drivers/gles3/storage/texture_storage.cpp:2277)
   GDScript backtrace (most recent call first):
       [0] _test_lightmap_display (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:824)
       [1] _reset (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:168)
CAP lightmap_display/hand_made_lightmap_data verdict=works left_rgb=1.00,0.00,0.00 right_rgb=0.00,1.00,0.00 texture_create_error=0 messages=2 tile=25
CAP_MESSAGE lightmap_display/hand_made_lightmap_data error: Parameter "texture" is null. (texture_get_size, drivers/gles3/storage/texture_storage.cpp:2285)
CAP_MESSAGE lightmap_display/hand_made_lightmap_data error: Parameter "texture" is null. (texture_get_texid, drivers/gles3/storage/texture_storage.cpp:2277)
CAP custom_shader/banded_light_function verdict=works distinct_values_on_banded_sphere=4 distinct_values_on_standard_sphere=126 banded_bright_side_lum=1.000 banded_dark_side_lum=0.000 messages=0 tile=26
CAP emissive_sign/emission_texture_without_light verdict=works left_rgb=1.00,0.00,1.00 right_rgb=0.00,1.00,1.00 unlit_neighbour_lum=0.000 messages=0 tile=27
CAP particles/gpu_particles_3d verdict=works bright_pixels_in_emitter_box=7151 bright_pixels_between_emitters=0 messages=0 tile=28
CAP particles/cpu_particles_3d verdict=works bright_pixels_in_emitter_box=7065 bright_pixels_between_emitters=0 messages=0 tile=29
CAP resolution_scaling/control_scale_1.0 verdict=works blended_pixels=0 messages=0 tile=30
CAP resolution_scaling/bilinear_0.5 verdict=works pixels_changed_against_scale_1.0=3388 pixels_different_from_bilinear_0.5=-1 blended_pixels=3612 image=1280x720 read_back_mode_scale=0/0.50 messages=0 tile=31
CAP resolution_scaling/bilinear_2.0 verdict=works pixels_changed_against_scale_1.0=972 pixels_different_from_bilinear_0.5=-1 blended_pixels=972 image=1280x720 read_back_mode_scale=0/2.00 messages=0 tile=32
WARNING: FSR1 3D scaling is only available when using the Forward+ renderer.
   at: viewport_set_scaling_3d_mode (servers/rendering/renderer_viewport.cpp:1056)
   GDScript backtrace (most recent call first):
       [0] _test_resolution_scaling (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:1006)
       [1] _reset (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:168)
CAP resolution_scaling/fsr1_0.5 verdict=no_effect pixels_changed_against_scale_1.0=3388 pixels_different_from_bilinear_0.5=0 blended_pixels=3612 image=1280x720 read_back_mode_scale=1/0.50 messages=1 tile=33
CAP_MESSAGE resolution_scaling/fsr1_0.5 warning: FSR1 3D scaling is only available when using the Forward+ renderer. (viewport_set_scaling_3d_mode, servers/rendering/renderer_viewport.cpp:1056)
WARNING: FSR2 3D scaling is only available when using the Forward+ renderer.
   at: viewport_set_scaling_3d_mode (servers/rendering/renderer_viewport.cpp:1060)
   GDScript backtrace (most recent call first):
       [0] _test_resolution_scaling (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:1006)
       [1] _reset (res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd:168)
CAP resolution_scaling/fsr2_0.5 verdict=no_effect pixels_changed_against_scale_1.0=3388 pixels_different_from_bilinear_0.5=0 blended_pixels=3612 image=1280x720 read_back_mode_scale=2/0.50 messages=1 tile=34
CAP_MESSAGE resolution_scaling/fsr2_0.5 warning: FSR2 3D scaling is only available when using the Forward+ renderer. (viewport_set_scaling_3d_mode, servers/rendering/renderer_viewport.cpp:1060)
CAP resolution_scaling/nearest_0.5 verdict=works pixels_changed_against_scale_1.0=740 pixels_different_from_bilinear_0.5=3388 blended_pixels=0 image=1280x720 read_back_mode_scale=5/0.50 messages=0 tile=35
CAP ssao_informational/control_ssao_off verdict=works darkest_floor_at_box_lum=0.800 open_floor_lum=0.800 messages=0 tile=36
CAP ssao_informational/ssao_on verdict=no_effect darkest_floor_at_box_lum=0.792 open_floor_lum=0.796 messages=0 tile=37
CAP depth_fog_informational/control_fog_off verdict=works emitter_rgb=1.00,1.00,1.00 messages=0 tile=38
CAP depth_fog_informational/fog_on verdict=works emitter_rgb=1.00,0.51,0.51 messages=0 tile=39
CAP_BAKE verdict=unverified lightmap_gi_has_method_bake=false lightmap_gi_methods_with_bake_in_the_name=set_bake_quality,get_bake_quality lightmapper_rd_class_exists=true lightmapper_rd_can_instantiate=true lightmapper_rd_has_method_bake=false editor_hint=false
CAPABILITY_PROBE_END name=compatibility_opengl records=40 works=33 no_effect=7 inconclusive=0 records_with_engine_messages=5 tiles=40 calibrated=true sheet=res://development/autonomy/evidence/00-renderer-selection/probe/compatibility_opengl.png json=res://development/autonomy/evidence/00-renderer-selection/probe/compatibility_opengl.json
```

Exit status 0. Seven results are `no_effect`:

- FXAA, TAA, FSR 1 and FSR 2: refused with an engine warning.
- SMAA: no engine message of its own (the warning "Screen-space AA is only available when using the Forward+
  or Mobile renderer" came with the FXAA request before it), and the edge has 0 blended pixels.
- `visibility_range/fade_self`: as on Mobile, no message, and the box is opaque up to 11 m and gone at 13 m.
- `ssao_informational/ssao_on`: no engine message (the engine's own text in section 9.3 names Compatibility as
  a method that has SSAO). The floor reads 0.800 in the control and, with SSAO on, 0.796 in the open and 0.792
  at its darkest in front of the box: a change of 0.008, below the limit of 0.01 that the probe asks for. The
  tile shows two faint short marks at the foot of the box and no smudge as on Forward+. Reported as measured:
  a weak effect below the probe's limit, not a refusal by the engine.

`lightmap_display/hand_made_lightmap_data` is `works` (red left, green right) and carries two engine errors,
`Parameter "texture" is null` from `texture_get_size` and `texture_get_texid` of the OpenGL driver. Both come
from line 824 of the probe, the call `set_uses_spherical_harmonics(false)` on a `LightmapGIData` that has no
texture yet (the textures are assigned on the next line). The other three candidates print nothing at that
call. Whether another order of the two calls avoids the errors was not tried.

Other differences of this candidate that the numbers show: the emitter of energy 0.5 reads 0.502 (0.737 on the
other three), and the glow halo is 0.201 at the default, 0.685 at intensity 1.0 and 0.069 at an HDR threshold
of 3.0.

### 9.6 The four contact sheets, and the capability table made from the `CAP` lines

All four sheets were opened in session 4 (`probe/<candidate>.png`, 40 tiles each, six per row).

- `forward_plus_d3d12.png` and `forward_plus_vulkan.png`: the same picture to the eye, tile by tile as
  described in section 9.1, except tile 37, which shows the faint dark smudge in front of the box in both,
  and the particle clouds of tiles 28 and 29, whose dots lie differently.
- `mobile_d3d12.png`: as the two above except: tiles 13 and 14 show a smaller, weaker halo and tile 15 none;
  tile 20 shows a white (opaque) box where Forward+ shows a grey (half transparent) one; tiles 33 and 34 show
  the same soft steps as tile 31; tile 37 shows no smudge. Tile 7 (TAA) cannot be told from tile 1 at the
  size of the sheet; the numbers say it is the same stepped edge (0 blended pixels).
- `compatibility_opengl.png`: as Mobile for tiles 20, 33 and 34; tiles 13 to 15 show a halo that is tighter
  and has a harder rim than on Forward+; the dimmer emitter of tiles 12 to 16 is a darker grey; tile 37 shows
  two faint short marks at the foot of the box; tile 25 shows the red and green quad as on the others.

| Capability (test) | Forward+ on D3D12 | Mobile on D3D12 | Forward+ on Vulkan | Compatibility on OpenGL |
|---|---|---|---|---|
| MSAA 2x, 4x, 8x (grey levels on the edge) | works: 1, 3, 7 | works: 1, 3, 7 | works: 1, 3, 7 | works: 1, 3, 7 |
| FXAA | works | works | works | no effect, engine warning |
| SMAA | works | works | works | no effect |
| TAA | works | no effect, engine warning | works | no effect, engine warning |
| Directional shadow: orthogonal, two splits, four splits | works | works | works | works |
| Glow off: no halo | yes | yes | yes | yes |
| Glow halo beside the emitter of energy 4: default / intensity 1.0 / threshold 3.0 / threshold 6.0 | 0.468 / 0.810 / 0.265 / 0.000 | 0.170 / 0.316 / 0.000 / 0.000 | 0.468 / 0.810 / 0.265 / 0.000 | 0.201 / 0.685 / 0.069 / 0.000 |
| Glow halo beside the emitter of energy 0.5, all five variants | 0.000 | 0.000 | 0.000 | 0.000 |
| MultiMesh, 100 instances with their own colour | works, 1 draw call | works, 1 draw call | works, 1 draw call | works, 1 draw call |
| Visibility range begin and end | works | works | works | works |
| Visibility range fade (`fade_self`) | works (0.95, 0.75, 0.57, 0.31 at 7, 9, 10, 11 m) | no effect (opaque to 11 m, gone at 13 m) | works (same values) | no effect (opaque to 11 m, gone at 13 m) |
| Visibility parent | works | works | works | works |
| Mesh LOD (2048 to 2 primitives) | works | works | works | works |
| Occlusion culling (objects in frame 61 to 1) | works | works | works | works |
| Lightmap display, hand-made data | works | works | works | works, two engine errors at one call |
| Lightmap bake | not exercised | not exercised | not exercised | not exercised |
| Custom shader with a banded `light()` (distinct values banded / standard) | works: 4 / 125 | works: 4 / 123 | works: 4 / 125 | works: 4 / 126 |
| Emissive sign, unlit neighbour stays black | works | works | works | works |
| GPU particles, CPU particles | works, works | works, works | works, works | works, works |
| 3D scaling bilinear 0.5 and 2.0, nearest 0.5 | works | works | works | works |
| 3D scaling FSR 1, FSR 2 | works, works | no effect, engine warnings | works, works | no effect, engine warnings |
| SSAO (informational) | works (0.796 to 0.776) | no effect, engine warning | works (0.796 to 0.776) | below the probe's limit (0.800 to 0.792), no engine message |
| Depth fog (informational) | works | works | works | works |

Lightmap bake. Every run prints the same `CAP_BAKE` line: the class `LightmapGI` has no method `bake` that a
script can call (its only methods with "bake" in the name are `set_bake_quality` and `get_bake_quality`), and
`LightmapperRD` exists, can be instantiated and has no method `bake` either. The engine reference agrees
(searched in session 4 with the Grep tool, all files of `.godot/engine_docs/doc/classes/`): `LightmapGI.xml`
lists members only and no method; `Lightmapper.xml`, `LightmapperRD.xml` and `LightmapProbe.xml` list neither
methods nor members; `LightmapGIData.xml` has `add_user`, `clear_users`, `get_user_count`, `get_user_path`,
`is_using_spherical_harmonics` and `set_uses_spherical_harmonics`. Over all classes, the methods with "bake"
or "lightmap" in the name that concern lighting are `VoxelGI.bake` and `VoxelGI.debug_bake` (another
technique, not lightmaps), `ArrayMesh.lightmap_unwrap`, the size hint of `ImporterMesh`, and on
`RenderingServer` `bake_render_uv2`, `light_set_bake_mode`, `environment_bake_panorama`, `sky_bake_panorama`,
`instance_geometry_set_lightmap`, the two `..._set_baked_exposure_normalization` and the `lightmap_*` calls
that create a lightmap object and set its textures and probe data. None of them starts a lightmap bake. The
option list of `tools/dev/godot --help` was read in session 3 and again in session 4 (exit status 0). Its
group "Standalone tools" offers `--script`, `--main-loop`, `--check-only`, `--import`, the four `--export-*`
options with `--patches`, `--install-android-build-template`, the two 3-to-4 conversion options, `--doctool`
with its three variants, `--build-solutions`, the four GDExtension dump and validation options, `--benchmark`
and `--benchmark-file`: no option bakes lightmaps, and none of the other groups (general, run, display,
debug) does. The output is not copied here because its usage line holds a path of the machine. The editor
window, where the bake is a button, cannot be operated by a worker. **The bake of a lightmap was therefore exercised on no candidate.**

Limits of the probe: each test shows that one small case works, in a 1280x720 window, on this PC; it measures
no speed and says nothing about quality beyond the numbers printed. The limits of the judgements are first
choices, which is why the two results below a limit (SSAO on Compatibility here, SSAO on Forward+ in section
9.1) are reported with their numbers.

## 10. Closing checks (session 4, 2026-12-23)

Run after `docs/RENDERER_DECISION.md` was written and `TD-026` was appended to `docs/TECHNICAL_PLAN.md`.

### 10.1 The tables of the decision document against the 48 files

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

DOCUMENT_CHECK table_rows=48 found_unchanged=48
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:48,hitch50:48
RUN_WINDOW first_scene_ready_utc=2026-12-22T22:58:46 last_scene_ready_utc=2026-12-22T23:24:51
RUN_INTEGRITY files=48 problems=0 log_result_lines=48/48 log_commands=48/48 min_gap_between_runs_s=-0.016 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0. Left out of the block: the two `HEADLINE_DIAGNOSIS` lines that the script prints before
`DOCUMENT_CHECK`; they were the same as in section 4.2. The script rewrote `decision_tables.md` from the 48
result files and found each of its 48 table rows unchanged in `docs/RENDERER_DECISION.md`. The same command
was run once more after section 10 of this log had been written: exit status 0 and the same five lines.

### 10.2 `project.godot` and the preservation tests are untouched; the plan has additions only

```
$ git diff HEAD -- project.godot
```

Exit status 0, no output: the diff is empty.

```
$ git diff HEAD --stat -- project.godot tests/project docs/TECHNICAL_PLAN.md
 docs/TECHNICAL_PLAN.md | 45 +++++++++++++++++++++++++++++++++++++++++++++
 1 file changed, 45 insertions(+)

$ git diff HEAD --numstat -- docs/TECHNICAL_PLAN.md
45	0	docs/TECHNICAL_PLAN.md
```

Both: exit status 0. `project.godot` and `tests/project` do not appear. `docs/TECHNICAL_PLAN.md`: 45 lines
added, 0 removed (the entry `TD-026`, appended after `TD-025`).

### 10.3 Index

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-renderer-selection/bench
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=48 valid=48 invalid=0 unreadable=0 warm_configurations=12 out=res://development/autonomy/evidence/00-renderer-selection/bench/INDEX.md
```

Exit status 0. The same line as in section 5; `bench/INDEX.md` was written again from the same 48 files.

### 10.4 `tools/dev/import`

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

### 10.5 `tools/dev/run_tests`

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
TESTS_DURATION run_msec=2174 since_engine_start_msec=2355
TESTS_INFO passed=138 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=138 failed=0
```

Exit status 0. The same 13 suites and 138 tests as in section 1.2: this task added no game code and no test,
because `project.godot` did not change and no defect of the benchmark code had to be fixed.

### 10.6 Other commands of session 4 that are not quoted above

- `tools/dev/godot --help`: exit status 0. Read for options that bake lightmaps (section 9.6); its output is
  not copied because its usage line holds a path of the machine.
- `ls -la` on the evidence folder and on its sub-folders `probe`, `captures` and `supplementary`, and
  `git status` at the start of the session: used to see the state left by session 3; nothing was derived from
  them that is not shown elsewhere in this log.
- Searches with the Grep tool (no shell command): the engine reference for methods with "bake" or "lightmap"
  in the name (section 9.6); `distance_fade_mode` and `visibility_range_fade_mode` in the engine reference
  (both exist, in `BaseMaterial3D.xml` and `GeometryInstance3D.xml`); the condition-C result files for the
  recorded 3D size (all 16 hold a width of 3840) and the four `warm1` files of C for method, driver and
  `"applied": 2.0`; this log for the composition hashes (16 `BENCH_RESULT` lines of condition A with
  `hash=d95c160cd165`, 32 of B and C with `hash=d3e12cf57f9d`).
- The four captures and the four probe contact sheets were opened with the Read tool.

### 10.7 Nothing personal in the written files

Searched with the Grep tool in this evidence folder (all text files), in `docs/RENDERER_DECISION.md`,
`docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_STATUS.md` and in the handover of this task, for: a user name, a
user-profile folder, an upper-case drive letter followed by a slash or backslash, an e-mail address, the names
of the usual environment variables for user, profile and machine, a percent-quoted variable, and the usual
prefixes of machine names. **No match in any of them.** PNG files are pictures written by the engine and are
not text-searched.

### 10.8 State of the working tree at the end

```
$ git diff HEAD --numstat -- docs project.godot tests scripts scenes resources
5	2	docs/DEVELOPMENT_STATUS.md
45	0	docs/TECHNICAL_PLAN.md

$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
 M docs/TECHNICAL_PLAN.md
?? development/autonomy/evidence/00-renderer-selection/
?? development/autonomy/handovers/00-renderer-selection.md
?? docs/RENDERER_DECISION.md
```

Both: exit status 0. The first three modified files are the supervisor's own ledgers. This task changed
`docs/DEVELOPMENT_STATUS.md` (its row in the task log, a pointer under "Where to look", the date line and the
Phase 00 row of the summary: the two removed lines are those two, rewritten) and `docs/TECHNICAL_PLAN.md`
(additions only), and created `docs/RENDERER_DECISION.md`, this evidence folder and the handover. Nothing
under `scripts/`, `scenes/`, `resources/`, `tests/` or in `project.godot` was changed, so no run had to be
repeated and `docs/BENCHMARKING.md` needed no change of procedure.

## 11. Read-through of session 5 (2026-12-23) and its checks

Session 5 made no benchmark run and no probe run. It read `docs/RENDERER_DECISION.md` from top to bottom
against `decision_tables.md`, `bench/INDEX.md`, `supplementary/INDEX.md`, sections 7 to 9 of this log, 08, 09,
`docs/BENCHMARKING.md` sections 5, 6 and 11, TD-017 and `tools/dev/capture`, and corrected sentences that said
more than this evidence shows. No table row of sections 4, 5, 6.1 and 10 of the document was changed.

### 11.1 What was corrected in the decision document

- **Section 4.4, first bullet (a wrong sentence).** It said that at render scale 1.0 the GPU render time is
  "the smaller part of the frame on every configuration". The tables show otherwise for the two Forward+
  configurations: 0.8228 of 1.4230 ms and 0.8543 of 1.4894 ms on D3D12, 0.8518 of 1.0844 ms and 0.8730 of
  1.1242 ms on Vulkan, which is more than half. On Mobile (0.3641 of 1.3495, 0.4609 of 1.6941) and on
  Compatibility (0.6448 of 1.9410, 0.6910 of 2.3232) it is a third or less. The bullet now says this.
- **Section 4.4, outlier bullet.** It said that `docs/BENCHMARKING.md` section 5.5 "has no outlier rule". The
  section rules "No run is dropped as an outlier"; the bullet now quotes it. Section 4.2 of this log has the
  same loose wording ("found no outlier rule to apply") and is left as it was written.
- **"No frame over 33 ms"** (sections 3, 4.4 and 5): now "inside the measured interval". The first frames
  (40.8 to 112.0 ms) and the worst warm-up frames (up to 33.6 ms) lie before it, as section 5 reports.
- **Lightmap bake** (summary, section 8 row 12, section 10, section 13): "could not be exercised" and "a
  worker cannot bake a lightmap" now read as what was established: no script method and no command-line
  option starts a bake, a worker cannot operate the editor window by hand, and **starting the editor's bake
  from a tool script inside a rendered editor session was not tried**. Reason given in section 13: the
  evidence folder is skipped by the importer (`development/.gdignore`), and the project's own scenes are in
  the scope of this task only for a defect that blocks measurement. The marking (unverified on all four) and
  the decision are unchanged.
- **Section 6.2:** the row of the main colour pass names the two pass names of the engine, and the reading
  says that the figure of Mobile includes the transparent pass (0.03 to 0.04 ms on Forward+, listed apart).
  **Section 6.3:** the list of what `medium` changes is complete (shadows to 100 m, filter quality), and a
  sentence says that the two profiles differ in more than SSAO.
- **Section 8:** the probe ran once per configuration "in its final form" (section 9.1 of this log is an
  earlier run); row 2 says that the warning came at the FXAA request; the reading of rows 2, 3, 17 and 19
  quoted 09 as treating "several screen-space effects" as optional, which 09 does not say: it now quotes 09's
  list ("volumetrics, real-time GI, screen-space reflections, expensive transparency and dense particles").
  The reading of row 12 cites the row "Lighting" of `docs/ART_ASSET_PLAN.md`.
- **Section 11:** "are real, reproducible within three runs each" now reads "were consistent across the three
  warm runs of each (ranges that do not overlap)"; "None of them is used by the game yet" names the two
  harness profiles that use SSAO and FXAA.
- **Section 13:** a new limit, the fixed order of the configurations inside every condition (incumbent,
  Mobile, Vulkan, Compatibility), so that an effect of the order is not separated from the configuration.
- Smaller: the header separates the 48 runs (22:58 to 23:25 UTC) from the diagnostics (until 23:42 UTC);
  section 3 points to sections 2 and 4.2 of this log for "none overlapping" and says that the tables of
  sections 6.2 and 6.3 have their own sources; section 7 names the sessions in which the captures were
  opened and refers to the weaker glow of the probe; section 12 allows a bake started by a tool script as
  evidence, if a task shows that it works; section 14 names this section.
- For the same wording: the parenthesis of item 3 of `TD-026` in `docs/TECHNICAL_PLAN.md` and the cell
  "unverified" of this task's row in `docs/DEVELOPMENT_STATUS.md`.

### 11.2 The captures, opened again

`captures/forward_plus_d3d12.png`, `mobile_d3d12.png`, `forward_plus_vulkan.png` and
`compatibility_opengl.png` were opened with the Read tool. The descriptions of section 6 of this log hold:
the two Forward+ pictures and the Mobile picture show the same composition, colours and shadows; the
Compatibility picture is clearly lighter and less saturated (facades on the right nearly white, racers and
obstacle paler, particles nearly white, the far end washed out), with the same shadow shapes. A weaker glow
on Mobile, which the probe measures, could not be told apart with certainty in the captures.

### 11.3 The tables of the decision document against the 48 files, after the edits

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

DOCUMENT_CHECK table_rows=48 found_unchanged=48
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:48,hitch50:48
RUN_WINDOW first_scene_ready_utc=2026-12-22T22:58:46 last_scene_ready_utc=2026-12-22T23:24:51
RUN_INTEGRITY files=48 problems=0 log_result_lines=48/48 log_commands=48/48 min_gap_between_runs_s=-0.016 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0. Left out of the block: the two `HEADLINE_DIAGNOSIS` lines that the script prints before
`DOCUMENT_CHECK`; they were the same as in section 4.2. The same command was run again after section 11 of
this log had been written and after the last edit of the decision document: exit status 0 and the same five
lines. `git status --short` then listed the eight entries of section 10.8 and nothing else.

### 11.4 `project.godot` is untouched; the plan has additions only

```
$ git diff HEAD -- project.godot
```

Exit status 0, no output: the diff is empty.

```
$ git diff HEAD --numstat -- docs/TECHNICAL_PLAN.md project.godot tests scripts scenes resources docs/DEVELOPMENT_STATUS.md docs/BENCHMARKING.md
5	2	docs/DEVELOPMENT_STATUS.md
46	0	docs/TECHNICAL_PLAN.md

$ git diff HEAD --stat -- docs/DEVELOPMENT_STATUS.md docs/TECHNICAL_PLAN.md
 docs/DEVELOPMENT_STATUS.md |  7 +++++--
 docs/TECHNICAL_PLAN.md     | 46 ++++++++++++++++++++++++++++++++++++++++++++++
 2 files changed, 51 insertions(+), 2 deletions(-)
```

Both: exit status 0. `docs/TECHNICAL_PLAN.md`: 46 lines added, 0 removed (the entry `TD-026`; one line more
than in section 10.2 because its item 3 was reworded in this session, before any commit). `project.godot`,
`tests`, `scripts`, `scenes`, `resources` and `docs/BENCHMARKING.md` do not appear: unchanged against HEAD.

### 11.5 `tools/dev/import`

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

### 11.6 `tools/dev/run_tests`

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
TESTS_DURATION run_msec=2158 since_engine_start_msec=2337
TESTS_INFO passed=138 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=138 failed=0
```

Exit status 0. `tools/dev/import` and `tools/dev/run_tests` were both run once more at the end of the session,
after the last edit of the three documents: both exit status 0; the import printed the same lines as in
section 11.5, and the tests the same 13 suite lines with `TESTS_DURATION run_msec=2205
since_engine_start_msec=2384`, `TESTS_INFO passed=138 skipped=0 engine_warnings=0 filter=<none>` and
`TESTS_SUMMARY suites=13 tests=138 failed=0`.

### 11.7 Other commands and searches of session 5

- `git status` and `ls -la` on the evidence folder and on its sub-folders `captures`, `probe`,
  `supplementary` and `preflight`, at the start of the session: the state left by session 4 (the files named
  in section 10.8, four captures, four probe results with their sheets, eight supplementary results, two
  preflight results). `git diff HEAD -- docs/DEVELOPMENT_STATUS.md`: read to see this task's row.
- Searches with the Grep and Glob tools (no shell command): `LightmapGI.xml` of the engine reference holds 23
  `<member>` lines and no `<method>` line; `GeometryInstance3D.xml` holds `visibility_range_fade_mode` and the
  three constants `VISIBILITY_RANGE_FADE_DISABLED`, `_SELF` and `_DEPENDENCIES` without any describing text
  (the reference holds signatures only); the `context` record of
  `bench/forward_plus_d3d12_c_heavy_scale2_warm1.json` for the values of section 2 of the decision document
  and for the 3D size of 3840 by 2160 with a render scale of 2.0 requested and applied; `.gdignore` files of
  the repository (one of them is `development/.gdignore`); the quotations of 08, 09 and 05 in the decision
  document; the entries O-7, KI-003 and KI-004.
- Nothing personal in the written files: searched in all `.md`, `.gd` and `.json` files of this evidence
  folder and in the handover of this task, and in `docs/RENDERER_DECISION.md`, `docs/TECHNICAL_PLAN.md` and
  `docs/DEVELOPMENT_STATUS.md`, for a user name (without regard to case), a user-profile folder, an
  upper-case drive letter followed by a colon and a slash or backslash, an e-mail address, the names of the
  usual environment variables for user, profile and machine, a percent-quoted variable and the usual prefixes
  of machine names. **No match in the evidence folder, the handover and the decision document.** One match in
  `docs/DEVELOPMENT_STATUS.md`, line 65: the placeholder of a `git show --format` string in the row of an
  earlier task, a line that this task did not write and that is unchanged against HEAD; it is no environment
  variable. A first attempt of this search applied the drive-letter pattern without regard to case; it matched
  the `s:/` of every `res://` path, was a faulty pattern and was repeated as described.

## 12. Confirmation of session 6 (2026-12-23)

Session 6 made no benchmark run and no probe run and changed no number, no marking and no part of the
decision. It checked the state that session 5 left, compared the document with the index and the log once
more, opened the captures again, cropped them to look at the track surface at full size, and added one
clarification to section 7 of the decision document (section 12.7).

### 12.1 State at the start

```
$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
 M docs/TECHNICAL_PLAN.md
?? development/autonomy/evidence/00-renderer-selection/
?? development/autonomy/handovers/00-renderer-selection.md
?? docs/RENDERER_DECISION.md
```

Exit status 0: the eight entries of section 10.8.

```
$ git diff HEAD --numstat
2	2	development/autonomy/HANDOVER.md
41	0	development/autonomy/RUN_LOG.jsonl
279	6	development/autonomy/tasks.json
5	2	docs/DEVELOPMENT_STATUS.md
46	0	docs/TECHNICAL_PLAN.md
```

Exit status 0. The first three files are the supervisor's own ledgers.

```
$ git diff HEAD -- project.godot
```

Exit status 0, no output: the diff is empty.

```
$ git diff HEAD --numstat -- docs/TECHNICAL_PLAN.md project.godot tests scripts scenes resources docs/DEVELOPMENT_STATUS.md docs/BENCHMARKING.md
5	2	docs/DEVELOPMENT_STATUS.md
46	0	docs/TECHNICAL_PLAN.md
```

Exit status 0. `docs/TECHNICAL_PLAN.md` has additions only; `project.godot`, `tests`, `scripts`, `scenes`,
`resources` and `docs/BENCHMARKING.md` do not appear. Also run and read: `git status`,
`git diff HEAD -- docs/DEVELOPMENT_STATUS.md` (this task's row, the line "Last updated", the summary row of
Phase 00 and two lines under "Where to look") and `ls tools/dev`.

### 12.2 The tables of the decision document against the 48 files

Run before any edit of this session:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

DOCUMENT_CHECK table_rows=48 found_unchanged=48
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:48,hitch50:48
RUN_WINDOW first_scene_ready_utc=2026-12-22T22:58:46 last_scene_ready_utc=2026-12-22T23:24:51
RUN_INTEGRITY files=48 problems=0 log_result_lines=48/48 log_commands=48/48 min_gap_between_runs_s=-0.016 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0. Left out of the block: the two `HEADLINE_DIAGNOSIS` lines, the same as in section 4.2.

### 12.3 `tools/dev/import`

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

### 12.4 `tools/dev/run_tests`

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
TESTS_DURATION run_msec=2228 since_engine_start_msec=2408
TESTS_INFO passed=138 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=138 failed=0
```

Exit status 0.

### 12.5 The document against the index and the log, read by eye

`check_runs.gd` generates the tables and compares them with the document, so one piece of code stands on both
sides of that comparison. As a second look, by other means:

- The tables of sections 4.1 to 4.3 of the decision document were compared with the table "Warm runs per
  configuration" of `bench/INDEX.md`, which the index tool of the harness writes: the same medians and ranges
  in all twelve rows for mean, p95, p99, 1 % low FPS, render CPU, render GPU and draw calls (the index prints a
  value without closing zeros, `1.99` for `1.990`; it has no column for video memory). The cold p99 and
  maximum of section 5 were compared with the twelve `cold1` rows of the index: equal.
- The nine differences of the table of item 5 were recomputed by hand from the medians, and the overlap of the
  nine pairs of ranges was judged by hand: as in the document (material: Compatibility behind in A by 0.929 ms
  and in B by 1.539 ms, Mobile ahead in C by 1.246 ms; the two overlaps are Mobile in A and in B).
- The sentences of sections 4.4 and 5 that carry numbers were recomputed from the tables: no difference.
- The table of section 6.2 was compared with the six `GPU PROFILE` blocks of section 7 of this log, and the
  table of section 6.3 with the eight result lines of section 8: equal.
- Rows 5, 8 and 19 of the capability table were compared with the `CAP` lines of sections 9.2 to 9.5 (halo
  values of the glow, the fade values, the SSAO values) and row 12 with the four `CAP_BAKE` lines: equal.
- `tools/dev/capture` was read: both of its branches start the engine with `--path . --rendering-driver
  d3d12`, as section 9 of the document says.
- The exact text `--clear-shader-cache -- ` stands 14 times in this log: in the twelve cold runs of section 3
  and the two of section 8.

### 12.6 The captures opened again, and crops of them

The four files of `captures/` were opened with the Read tool; the descriptions of section 6 hold. At full
view the short pale strokes on the track seemed to lie at other places in the Compatibility picture than in
the other three, which raised the question whether that capture shows the same scenario moment. The code
answers it: `scripts/benchmark/benchmark.gd` calls `advance_to(6.0)` once, awaits three frames and saves the
viewport, and its phase `CAPTURE` has no branch in `step_frame`, so the scenario is held; in
`scripts/benchmark/bench_actors.gd` the positions of camera, racers and train are functions of the scenario
time alone; the lane lines are boxes of the length of a block (`bench_corridor.gd`, `lane_line`), so they are
continuous; and the short strokes are the particles of the emitter `streaks` (`GPUParticles3D`, a plane of
0.08 by 2.5 m, moving at 18 m/s), which `docs/BENCHMARKING.md` section 7 lists as "one emitter of ground
streaks" and section 11 names among the things that differ between captures.

To see it at full size, the lower right quarter of each capture was cut out, unscaled, into `capture_crops/`
(a `README.md` was written there first, which created the folder):

```
$ tools/dev/ffmpeg -y -i development/autonomy/evidence/00-renderer-selection/captures/forward_plus_d3d12.png -vf crop=960:540:960:540 -frames:v 1 development/autonomy/evidence/00-renderer-selection/capture_crops/forward_plus_d3d12_lower_right.png
Input #0, png_pipe, from 'development/autonomy/evidence/00-renderer-selection/captures/forward_plus_d3d12.png':
  Duration: N/A, bitrate: N/A
  Stream #0:0: Video: png, rgb24(pc, gbr/bt709/iec61966-2-1), 1920x1080, 25 fps, 25 tbr, 25 tbn
Stream mapping:
  Stream #0:0 -> #0:0 (png (native) -> png (native))
Press [q] to stop, [?] for help
Output #0, image2, to 'development/autonomy/evidence/00-renderer-selection/capture_crops/forward_plus_d3d12_lower_right.png':
  Metadata:
    encoder         : Lavf63.1.100
  Stream #0:0: Video: png, rgb24(pc, gbr/bt709/iec61966-2-1, progressive), 960x540, q=2-31, 200 kb/s, 25 fps, 25 tbn
    Metadata:
      encoder         : Lavc63.1.100 png
frame=    1 fps=0.0 q=-0.0 Lsize=N/A time=00:00:00.04 bitrate=N/A speed=0.623x elapsed=0:00:00.06
```

Exit status 0. Three lines are left out before the last one; each begins with a bracketed name and memory
address of the process. Two of them are a warning that the file name holds no pattern for a sequence of
pictures, with the advice to use `-update`; the third is the summary, which reports `video:362KiB`. The file
was written. The three other commands therefore have `-update 1` and printed no warning:

```
$ tools/dev/ffmpeg -y -i development/autonomy/evidence/00-renderer-selection/captures/mobile_d3d12.png -vf crop=960:540:960:540 -frames:v 1 -update 1 development/autonomy/evidence/00-renderer-selection/capture_crops/mobile_d3d12_lower_right.png
$ tools/dev/ffmpeg -y -i development/autonomy/evidence/00-renderer-selection/captures/forward_plus_vulkan.png -vf crop=960:540:960:540 -frames:v 1 -update 1 development/autonomy/evidence/00-renderer-selection/capture_crops/forward_plus_vulkan_lower_right.png
$ tools/dev/ffmpeg -y -i development/autonomy/evidence/00-renderer-selection/captures/compatibility_opengl.png -vf crop=960:540:960:540 -frames:v 1 -update 1 development/autonomy/evidence/00-renderer-selection/capture_crops/compatibility_opengl_lower_right.png
```

Each: exit status 0 and the same lines as above with its own file names, an output stream of 960x540, and a
summary of `video:375KiB` (Mobile), `video:362KiB` (Vulkan) and `video:132KiB` (Compatibility). The input
stream of the first three captures is `rgb24`; that of the Compatibility capture is `rgba`, and so is its
crop.

The four crops were opened with the Read tool. What they show:

- **In all four** the continuous lane lines, the barrier with its edges and the shadow band across the track
  lie at the same places.
- **Forward+ on D3D12, Mobile on D3D12, Forward+ on Vulkan:** the ground streaks lie at nearly the same
  places, a few pixels apart from picture to picture (the long streak in the right lane ends at about y 484,
  482 and 480 of the crop). The trail and spark particles at the left edge look the same.
- **Compatibility on OpenGL:** the same streaks lie visibly further from the camera (the long one ends at
  about y 430 of the crop, the one at the lower left begins at about y 313 instead of 350), and the sparks
  lie at other places; two of them show as thin horizontal strokes. The barrier is nearly white on its top and
  its lit side, the track a lighter blue-grey, the trail particles pink to white: the colour difference that
  section 6 describes.

So the four captures show the same scenario moment; what differs in position is particles only. Why the
particles of Compatibility differ more than those of the three other configurations was not examined; nor
was why the Compatibility capture is stored with an alpha channel and why its crop is the smaller file.

### 12.7 What this session changed

- `docs/RENDERER_DECISION.md`, section 7: the captures were opened in session 6 as well; the sentence about
  the particles now says that the short pale streaks on the track are particles and not lane markings, that
  they are a few pixels apart among the three pictures on D3D12 and Vulkan and visibly further from the
  camera in the Compatibility picture, that lane lines, barrier and shadows are at the same places, and that
  the cause was not examined. Section 14: this section and `capture_crops/` are named. No table row and no
  other sentence was changed.
- `docs/DEVELOPMENT_STATUS.md`: `capture_crops/` added to the evidence cell of this task's row.
- New: `capture_crops/` with `README.md` and the four crops. This section. The handover.
- Not changed: `docs/TECHNICAL_PLAN.md`, `docs/BENCHMARKING.md`, `project.godot`, everything under `tests`,
  `scripts`, `scenes` and `resources`, the 48 result files, the indexes, the captures, the probe results.

### 12.8 Nothing personal in the written files

Searched with the Grep tool in every file of this evidence folder (result files included), in the handover of
this task and in `docs/RENDERER_DECISION.md`: the user name and the family name without regard to case, a
user-profile folder, an upper-case drive letter followed by a colon and a slash or backslash, an e-mail
address, the names of the usual environment variables for user, profile and machine, a percent-quoted
variable, the PowerShell form of an environment variable, and the usual prefixes of machine names. **No
match.** A control search for the name of the GPU in the same folder found 85 lines in 65 files, among them
all 48 result files, so the search does reach the files.

### 12.9 Closing checks, after the edits of section 12.7

Run after the edits of the decision document and of the status document, and after sections 12 to 12.8 of
this log had been written:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

DOCUMENT_CHECK table_rows=48 found_unchanged=48
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:48,hitch50:48
RUN_WINDOW first_scene_ready_utc=2026-12-22T22:58:46 last_scene_ready_utc=2026-12-22T23:24:51
RUN_INTEGRITY files=48 problems=0 log_result_lines=48/48 log_commands=48/48 min_gap_between_runs_s=-0.016 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0 (the two `HEADLINE_DIAGNOSIS` lines left out, as before).

`tools/dev/import`: exit status 0, the same lines as in section 12.3, no `ERROR`, `Parse Error:` or
`SCRIPT ERROR:` line.

`tools/dev/run_tests`: exit status 0, the same 13 suite lines as in section 12.4, then:

```
TESTS_DURATION run_msec=2164 since_engine_start_msec=2367
TESTS_INFO passed=138 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=138 failed=0
```

```
$ git diff HEAD --numstat -- docs/TECHNICAL_PLAN.md project.godot tests scripts scenes resources docs/DEVELOPMENT_STATUS.md docs/BENCHMARKING.md
5	2	docs/DEVELOPMENT_STATUS.md
46	0	docs/TECHNICAL_PLAN.md
```

Exit status 0: the same counts as at the start of the session (the edit of the status document lies inside a
line that this task had added). `git status --short --untracked-files=all` (exit status 0) listed the three
ledgers of the supervisor and the two documents as modified, and as untracked the handover,
`docs/RENDERER_DECISION.md` and the files of this evidence folder, among them the five new files of
`capture_crops/`; no `*.import` and no `*.uid` file: the importer left the crops alone.

This subsection was written after those runs. Because the check script reads this log, it is run once more
after this edit; that last result is reported in the handover of the task and not here.

End of the log.
