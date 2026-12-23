# Command log of task 00-performance-baseline

Every command is quoted exactly as it was run from the repository root, with its real output (or the named
excerpt) and the exit status that the tool reported. A line that begins with `$ ` is a command. Where no exit
status is named, the tool reported none, which means 0. Times are UTC unless SAST is named.

Session 1 of the task left no file. Everything below was done in session 2 on 2026-12-23 (SAST).

## 1. Starting state

```
$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
```

The three modified files are ledgers of the supervisor. No file of this task existed.

```
$ git rev-parse HEAD
6642d28b538f9547ae8e7031bd4db47acf7cea5e
```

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

Exit status 0. (The terminal colour codes of the progress lines are left out; nothing else is changed.)

## 2. Rules fixed before the measurements

Written after the first run of section 3 (`quality_high_cold1`, a cold run with a p99 of 2.057 ms) and before
every other run. The results of task `00-renderer-selection` were known (`docs/RENDERER_DECISION.md`: on this
configuration a p99 of 1.978 ms for the representative preset and 3.833 ms for the heavy preset at render
scale 2.0). No rule below was changed after a later number was seen.

1. **Configuration.** Forward+ on D3D12, the configuration selected by `docs/RENDERER_DECISION.md`, started as
   `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution <W>x<H> --disable-vsync [--clear-shader-cache] -- <args>`
   (`docs/BENCHMARKING.md` section 5.2). Every run has `--seed=20261222 --warmup=5 --duration=20`, a
   `--run-kind`, a `--label` equal to its file name and an `--out` file in
   `development/autonomy/evidence/00-performance-baseline/bench/`. The root viewport is 1920x1080 except in
   the three runs at 1280x720.
2. **Reserved share (A-041 of `docs/TECHNICAL_PLAN.md`).** One half of the 8.33 ms frame budget of 09 is
   reserved for what the corridor does not contain. The unreserved share is **4.165 ms**. A configuration
   "stays inside" when the nearest-rank median of the p99 frame times of its valid warm runs is at most
   4.165 ms, and "exceeds" when it is above.
3. **Recommended quality profile.** The highest of the three provisional profiles, in the order `high`,
   `medium`, `low`, whose representative preset stays inside the unreserved share at 1920x1080 and render
   scale 1.0. The density sweep uses that profile.
4. **Density sweep.** `--density` 0.5, 1, 2, 4, 8, 16, 32, 64 on the representative preset with the
   recommended profile, first at render scale 1.0, then at render scale 2.0, three warm runs per point. The
   point at density 1 is the baseline configuration (scale 1.0) and the proxy configuration (scale 2.0); it
   is not run a second time. The sweep of a render scale ends with the first point that exceeds the
   unreserved share; that point is measured with three warm runs like every other.
5. **Safety stops, stated before the sweep.** The sweep of a render scale also ends:
   (a) at density 64, the largest value that the harness accepts (`docs/BENCHMARKING.md` section 2); if that
   point still stays inside, the result is "capacity not reached";
   (b) when a run has not ended after 10 minutes, the limit of one tool call;
   (c) when a run reports `memory.static_peak_bytes` above 8 GiB or `memory.video_bytes.max` above 8 GiB
   (8,589,934,592 bytes);
   (d) when a run ends with a non-zero exit status or without a result twice at the same point (the first
   failure is repeated once).
   Every result file is kept, whatever its outcome.
6. **Budget density.** The highest measured density that stays inside the unreserved share at render scale
   1.0 and at render scale 2.0. The counted quantities of the runs at that density are the provisional
   budgets. Nothing is interpolated or extrapolated.
7. **Aggregation.** By `docs/BENCHMARKING.md` section 5.5: per configuration the nearest-rank median of the
   valid warm runs with the min–max spread; cold runs apart; no run dropped. A configuration that is run in
   more than one block is one configuration, and all of its warm runs are aggregated together.
8. **Order.** Quality profiles (per profile one cold run, then three warm runs), layers, 1280x720, the
   four-times-pixel proxy, the density sweep, and at the end three more warm runs of the baseline
   configuration, so that a drift over the session shows.

## 3. Runs

Each run is one process. The two engine lines that every run prints before its result are the same in all
of them and are quoted once:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
```

Below, each command is followed by its `BENCH_RESULT` line. Every run of this section ended with exit status
0 unless its entry says otherwise.

### 3.1 Quality profiles on the representative preset (1 cold + 3 warm each)

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_high_cold1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_cold1.json
BENCH_RESULT valid=true label=quality_high_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14027 mean_ms=1.4259 median_ms=1.383 p95_ms=1.696 p99_ms=2.057 max_ms=3.471 low1_fps=418.05 hitch33=0 hitch50=0 cpu_ms=0.5056 gpu_ms=0.8071 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_cold1.json
```

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_high_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm1.json
BENCH_RESULT valid=true label=quality_high_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14325 mean_ms=1.3962 median_ms=1.368 p95_ms=1.66 p99_ms=1.882 max_ms=3.82 low1_fps=472.47 hitch33=0 hitch50=0 cpu_ms=0.4806 gpu_ms=0.8105 draw_calls=307.0 primitives=58872.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_high_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm2.json
BENCH_RESULT valid=true label=quality_high_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13981 mean_ms=1.4306 median_ms=1.384 p95_ms=1.71 p99_ms=2.128 max_ms=3.372 low1_fps=411.9 hitch33=0 hitch50=0 cpu_ms=0.5081 gpu_ms=0.8194 draw_calls=308.0 primitives=58867.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_high_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm3.json --capture=res://development/autonomy/evidence/00-performance-baseline/captures/quality_high.png
BENCH_RESULT valid=true label=quality_high_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13978 mean_ms=1.4309 median_ms=1.388 p95_ms=1.7 p99_ms=2.11 max_ms=3.297 low1_fps=416.64 hitch33=0 hitch50=0 cpu_ms=0.5055 gpu_ms=0.824 draw_calls=308.0 primitives=58868.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=representative --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_medium_cold1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_medium_cold1.json
BENCH_RESULT valid=true label=quality_medium_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=15845 mean_ms=1.2623 median_ms=1.22 p95_ms=1.535 p99_ms=1.841 max_ms=2.994 low1_fps=492.96 hitch33=0 hitch50=0 cpu_ms=0.4515 gpu_ms=0.5249 draw_calls=247.0 primitives=45107.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_medium_cold1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_medium_warm1.json
BENCH_RESULT valid=true label=quality_medium_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15736 mean_ms=1.271 median_ms=1.235 p95_ms=1.547 p99_ms=1.907 max_ms=3.72 low1_fps=463.91 hitch33=0 hitch50=0 cpu_ms=0.454 gpu_ms=0.5266 draw_calls=247.0 primitives=45109.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_medium_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_medium_warm2.json
BENCH_RESULT valid=true label=quality_medium_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15829 mean_ms=1.2636 median_ms=1.248 p95_ms=1.525 p99_ms=1.772 max_ms=2.674 low1_fps=505.55 hitch33=0 hitch50=0 cpu_ms=0.442 gpu_ms=0.5282 draw_calls=247.0 primitives=45109.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_medium_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_medium_warm3.json --capture=res://development/autonomy/evidence/00-performance-baseline/captures/quality_medium.png
BENCH_RESULT valid=true label=quality_medium_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15793 mean_ms=1.2664 median_ms=1.248 p95_ms=1.526 p99_ms=1.809 max_ms=2.756 low1_fps=504.06 hitch33=0 hitch50=0 cpu_ms=0.4442 gpu_ms=0.5278 draw_calls=247.0 primitives=45108.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_medium_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=representative --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_low_cold1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_low_cold1.json
BENCH_RESULT valid=true label=quality_low_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=16155 mean_ms=1.238 median_ms=1.214 p95_ms=1.466 p99_ms=1.717 max_ms=2.476 low1_fps=524.24 hitch33=0 hitch50=0 cpu_ms=0.4938 gpu_ms=0.3347 draw_calls=232.0 primitives=40577.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_low_cold1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_low_warm1.json
BENCH_RESULT valid=true label=quality_low_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=16373 mean_ms=1.2216 median_ms=1.205 p95_ms=1.453 p99_ms=1.763 max_ms=2.874 low1_fps=505.46 hitch33=0 hitch50=0 cpu_ms=0.4813 gpu_ms=0.3295 draw_calls=232.0 primitives=40576.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_low_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_low_warm2.json
BENCH_RESULT valid=true label=quality_low_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=16136 mean_ms=1.2395 median_ms=1.214 p95_ms=1.485 p99_ms=1.827 max_ms=3.128 low1_fps=481.14 hitch33=0 hitch50=0 cpu_ms=0.491 gpu_ms=0.3328 draw_calls=232.0 primitives=40578.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_low_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_low_warm3.json --capture=res://development/autonomy/evidence/00-performance-baseline/captures/quality_low.png
BENCH_RESULT valid=true label=quality_low_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=16210 mean_ms=1.2338 median_ms=1.212 p95_ms=1.49 p99_ms=1.8 max_ms=2.796 low1_fps=504.52 hitch33=0 hitch50=0 cpu_ms=0.4833 gpu_ms=0.3293 draw_calls=232.0 primitives=40576.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/quality_low_warm3.json
```

The 12 runs above were started by two tool blocks (the first cold run alone, then eleven commands in one
block). The tool ran the commands of a block one after the other: the result files give scene-ready times
(`run.started_utc`) of 03:48:27 for the first run and 03:50:11 to 03:54:37 for the others, 26 to 27 s apart
(section 5 checks every run of this log for an overlap).

**Rule 3 applied.** Warm-run p99 of the three profiles (median of three): `high` 2.110 ms (1.882, 2.128,
2.110), `medium` 1.809 ms (1.907, 1.772, 1.809), `low` 1.800 ms (1.763, 1.827, 1.800). All three stay inside
4.165 ms, so the recommended profile is the highest one, `high`, and the density sweep uses `--quality=high`.

### 3.2 Layers, cumulative on the representative preset (3 warm each)

One tool block of 21 commands. The last three (`layers_7_fx_*`) name all seven layers; they are the same
configuration as `quality_high_warm*` (same layers, same composition hash `d95c160cd165`).

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_1_track_warm1.json
BENCH_RESULT valid=true label=layers_1_track_warm1 preset=representative layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=22116 mean_ms=0.9043 median_ms=0.877 p95_ms=1.221 p99_ms=1.34 max_ms=2.135 low1_fps=697.98 hitch33=0 hitch50=0 cpu_ms=0.1969 gpu_ms=0.7007 draw_calls=61.0 primitives=2432.0 hash=b19401d9a87c out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_1_track_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_1_track_warm2.json
BENCH_RESULT valid=true label=layers_1_track_warm2 preset=representative layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=21898 mean_ms=0.9134 median_ms=0.883 p95_ms=1.249 p99_ms=1.368 max_ms=2.085 low1_fps=668.69 hitch33=0 hitch50=0 cpu_ms=0.1993 gpu_ms=0.7087 draw_calls=61.0 primitives=2432.0 hash=b19401d9a87c out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_1_track_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_1_track_warm3.json
BENCH_RESULT valid=true label=layers_1_track_warm3 preset=representative layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=21454 mean_ms=0.9322 median_ms=0.898 p95_ms=1.279 p99_ms=1.4 max_ms=2.077 low1_fps=662.18 hitch33=0 hitch50=0 cpu_ms=0.2013 gpu_ms=0.7182 draw_calls=61.0 primitives=2432.0 hash=b19401d9a87c out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_1_track_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_2_facades_warm1.json
BENCH_RESULT valid=true label=layers_2_facades_warm1 preset=representative layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17583 mean_ms=1.1375 median_ms=1.112 p95_ms=1.346 p99_ms=1.559 max_ms=2.361 low1_fps=573.83 hitch33=0 hitch50=0 cpu_ms=0.3836 gpu_ms=0.8297 draw_calls=243.0 primitives=28801.0 hash=0536131d41cc out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_2_facades_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_2_facades_warm2.json
BENCH_RESULT valid=true label=layers_2_facades_warm2 preset=representative layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17578 mean_ms=1.1378 median_ms=1.106 p95_ms=1.373 p99_ms=1.555 max_ms=2.695 low1_fps=589.8 hitch33=0 hitch50=0 cpu_ms=0.3792 gpu_ms=0.8347 draw_calls=243.0 primitives=28807.0 hash=0536131d41cc out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_2_facades_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_2_facades_warm3.json
BENCH_RESULT valid=true label=layers_2_facades_warm3 preset=representative layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17457 mean_ms=1.1457 median_ms=1.108 p95_ms=1.41 p99_ms=1.687 max_ms=2.493 low1_fps=539.86 hitch33=0 hitch50=0 cpu_ms=0.3829 gpu_ms=0.8387 draw_calls=243.0 primitives=28807.0 hash=0536131d41cc out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_2_facades_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_3_crowd_warm1.json
BENCH_RESULT valid=true label=layers_3_crowd_warm1 preset=representative layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=16952 mean_ms=1.1798 median_ms=1.143 p95_ms=1.411 p99_ms=1.66 max_ms=5.342 low1_fps=474.68 hitch33=0 hitch50=0 cpu_ms=0.4058 gpu_ms=0.8472 draw_calls=266.0 primitives=49702.0 hash=e9ca342866a5 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_3_crowd_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_3_crowd_warm2.json
BENCH_RESULT valid=true label=layers_3_crowd_warm2 preset=representative layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17002 mean_ms=1.1763 median_ms=1.146 p95_ms=1.405 p99_ms=1.638 max_ms=2.933 low1_fps=509.33 hitch33=0 hitch50=0 cpu_ms=0.405 gpu_ms=0.85 draw_calls=266.0 primitives=49701.0 hash=e9ca342866a5 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_3_crowd_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_3_crowd_warm3.json
BENCH_RESULT valid=true label=layers_3_crowd_warm3 preset=representative layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=16946 mean_ms=1.1803 median_ms=1.15 p95_ms=1.399 p99_ms=1.621 max_ms=2.464 low1_fps=545.0 hitch33=0 hitch50=0 cpu_ms=0.4129 gpu_ms=0.8505 draw_calls=266.0 primitives=49701.0 hash=e9ca342866a5 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_3_crowd_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_4_skyline_warm1.json
BENCH_RESULT valid=true label=layers_4_skyline_warm1 preset=representative layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=16562 mean_ms=1.2076 median_ms=1.172 p95_ms=1.455 p99_ms=1.709 max_ms=2.974 low1_fps=489.82 hitch33=0 hitch50=0 cpu_ms=0.4187 gpu_ms=0.8515 draw_calls=276.0 primitives=50416.0 hash=1f39692ab879 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_4_skyline_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_4_skyline_warm2.json
BENCH_RESULT valid=true label=layers_4_skyline_warm2 preset=representative layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=16698 mean_ms=1.1978 median_ms=1.172 p95_ms=1.412 p99_ms=1.6 max_ms=2.499 low1_fps=561.5 hitch33=0 hitch50=0 cpu_ms=0.4164 gpu_ms=0.8541 draw_calls=276.0 primitives=50416.0 hash=1f39692ab879 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_4_skyline_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_4_skyline_warm3.json
BENCH_RESULT valid=true label=layers_4_skyline_warm3 preset=representative layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=16601 mean_ms=1.2048 median_ms=1.167 p95_ms=1.447 p99_ms=1.849 max_ms=3.587 low1_fps=437.24 hitch33=0 hitch50=0 cpu_ms=0.4188 gpu_ms=0.8524 draw_calls=276.0 primitives=50416.0 hash=1f39692ab879 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_4_skyline_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline,train --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_5_train_warm1.json
BENCH_RESULT valid=true label=layers_5_train_warm1 preset=representative layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15926 mean_ms=1.2558 median_ms=1.211 p95_ms=1.526 p99_ms=1.726 max_ms=2.751 low1_fps=516.78 hitch33=0 hitch50=0 cpu_ms=0.4328 gpu_ms=0.8522 draw_calls=283.0 primitives=50518.0 hash=0de982cef3da out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_5_train_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline,train --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_5_train_warm2.json
BENCH_RESULT valid=true label=layers_5_train_warm2 preset=representative layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15947 mean_ms=1.2542 median_ms=1.21 p95_ms=1.524 p99_ms=1.764 max_ms=2.881 low1_fps=483.94 hitch33=0 hitch50=0 cpu_ms=0.4312 gpu_ms=0.8528 draw_calls=283.0 primitives=50518.0 hash=0de982cef3da out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_5_train_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline,train --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_5_train_warm3.json
BENCH_RESULT valid=true label=layers_5_train_warm3 preset=representative layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15822 mean_ms=1.2641 median_ms=1.219 p95_ms=1.543 p99_ms=1.771 max_ms=3.36 low1_fps=480.6 hitch33=0 hitch50=0 cpu_ms=0.4337 gpu_ms=0.8537 draw_calls=283.0 primitives=50518.0 hash=0de982cef3da out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_5_train_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline,train,racers --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_6_racers_warm1.json
BENCH_RESULT valid=true label=layers_6_racers_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15645 mean_ms=1.2784 median_ms=1.238 p95_ms=1.554 p99_ms=1.75 max_ms=2.93 low1_fps=510.57 hitch33=0 hitch50=0 cpu_ms=0.4458 gpu_ms=0.8578 draw_calls=299.0 primitives=58164.0 hash=62ce0b988496 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_6_racers_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline,train,racers --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_6_racers_warm2.json
BENCH_RESULT valid=true label=layers_6_racers_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15596 mean_ms=1.2824 median_ms=1.238 p95_ms=1.566 p99_ms=1.847 max_ms=2.945 low1_fps=457.63 hitch33=0 hitch50=0 cpu_ms=0.4447 gpu_ms=0.8585 draw_calls=299.0 primitives=58169.0 hash=62ce0b988496 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_6_racers_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline,train,racers --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_6_racers_warm3.json
BENCH_RESULT valid=true label=layers_6_racers_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15545 mean_ms=1.2866 median_ms=1.243 p95_ms=1.565 p99_ms=1.762 max_ms=2.778 low1_fps=502.74 hitch33=0 hitch50=0 cpu_ms=0.4484 gpu_ms=0.8563 draw_calls=299.0 primitives=58169.0 hash=62ce0b988496 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_6_racers_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline,train,racers,fx --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_fx_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_7_fx_warm1.json
BENCH_RESULT valid=true label=layers_7_fx_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13930 mean_ms=1.4358 median_ms=1.387 p95_ms=1.724 p99_ms=2.179 max_ms=3.173 low1_fps=419.59 hitch33=0 hitch50=0 cpu_ms=0.5087 gpu_ms=0.8552 draw_calls=308.0 primitives=58867.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_7_fx_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline,train,racers,fx --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_fx_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_7_fx_warm2.json
BENCH_RESULT valid=true label=layers_7_fx_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14001 mean_ms=1.4285 median_ms=1.385 p95_ms=1.699 p99_ms=2.002 max_ms=2.966 low1_fps=443.22 hitch33=0 hitch50=0 cpu_ms=0.5046 gpu_ms=0.8564 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_7_fx_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --layers=track,facades,crowd,skyline,train,racers,fx --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_fx_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_7_fx_warm3.json
BENCH_RESULT valid=true label=layers_7_fx_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14022 mean_ms=1.4263 median_ms=1.381 p95_ms=1.704 p99_ms=2.082 max_ms=3.378 low1_fps=422.11 hitch33=0 hitch50=0 cpu_ms=0.5043 gpu_ms=0.8562 draw_calls=307.0 primitives=58872.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/layers_7_fx_warm3.json
```

### 3.3 1280x720, the four-times-pixel proxy, the heavy preset, and the density sweep at render scale 1.0 up to density 4

One tool block of 21 commands. `--render-scale=2.0` is the **GPU-load proxy** (3D buffers of 3840x2160 shown
in the 1920x1080 window); it is not a measurement on lower-spec hardware.

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1280x720 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/res_720p_warm1.json
BENCH_RESULT valid=true label=res_720p_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=14508 mean_ms=1.3786 median_ms=1.355 p95_ms=1.63 p99_ms=1.866 max_ms=3.135 low1_fps=469.97 hitch33=0 hitch50=0 cpu_ms=0.4893 gpu_ms=0.4525 draw_calls=308.0 primitives=58872.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/res_720p_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1280x720 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/res_720p_warm2.json
BENCH_RESULT valid=true label=res_720p_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=14309 mean_ms=1.3977 median_ms=1.369 p95_ms=1.658 p99_ms=1.945 max_ms=3.256 low1_fps=443.39 hitch33=0 hitch50=0 cpu_ms=0.4947 gpu_ms=0.4516 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/res_720p_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1280x720 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/res_720p_warm3.json
BENCH_RESULT valid=true label=res_720p_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=14340 mean_ms=1.3947 median_ms=1.364 p95_ms=1.662 p99_ms=1.949 max_ms=3.466 low1_fps=435.84 hitch33=0 hitch50=0 cpu_ms=0.4946 gpu_ms=0.4531 draw_calls=307.0 primitives=58866.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/res_720p_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=proxy_representative_scale2_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_representative_scale2_warm1.json
BENCH_RESULT valid=true label=proxy_representative_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6456 mean_ms=3.098 median_ms=3.044 p95_ms=3.587 p99_ms=3.791 max_ms=4.115 low1_fps=257.05 hitch33=0 hitch50=0 cpu_ms=0.5356 gpu_ms=2.6504 draw_calls=308.0 primitives=58867.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_representative_scale2_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=proxy_representative_scale2_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_representative_scale2_warm2.json
BENCH_RESULT valid=true label=proxy_representative_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6399 mean_ms=3.1258 median_ms=3.072 p95_ms=3.612 p99_ms=3.839 max_ms=4.156 low1_fps=253.75 hitch33=0 hitch50=0 cpu_ms=0.5221 gpu_ms=2.6787 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_representative_scale2_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=proxy_representative_scale2_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_representative_scale2_warm3.json
BENCH_RESULT valid=true label=proxy_representative_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6400 mean_ms=3.1251 median_ms=3.072 p95_ms=3.607 p99_ms=3.839 max_ms=4.191 low1_fps=252.91 hitch33=0 hitch50=0 cpu_ms=0.5204 gpu_ms=2.6795 draw_calls=308.0 primitives=58868.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_representative_scale2_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=proxy_heavy_scale2_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_heavy_scale2_warm1.json
BENCH_RESULT valid=true label=proxy_heavy_scale2_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6255 mean_ms=3.1979 median_ms=3.143 p95_ms=3.69 p99_ms=3.936 max_ms=4.29 low1_fps=247.38 hitch33=0 hitch50=0 cpu_ms=0.6161 gpu_ms=2.749 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_heavy_scale2_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=proxy_heavy_scale2_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_heavy_scale2_warm2.json
BENCH_RESULT valid=true label=proxy_heavy_scale2_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6258 mean_ms=3.1963 median_ms=3.141 p95_ms=3.694 p99_ms=3.914 max_ms=4.321 low1_fps=248.43 hitch33=0 hitch50=0 cpu_ms=0.6028 gpu_ms=2.7501 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_heavy_scale2_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=proxy_heavy_scale2_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_heavy_scale2_warm3.json
BENCH_RESULT valid=true label=proxy_heavy_scale2_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6231 mean_ms=3.2101 median_ms=3.153 p95_ms=3.712 p99_ms=3.936 max_ms=4.406 low1_fps=248.41 hitch33=0 hitch50=0 cpu_ms=0.6142 gpu_ms=2.7561 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/proxy_heavy_scale2_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=heavy_scale1_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/heavy_scale1_warm1.json
BENCH_RESULT valid=true label=heavy_scale1_warm1 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13110 mean_ms=1.5256 median_ms=1.506 p95_ms=1.791 p99_ms=1.999 max_ms=3.358 low1_fps=444.0 hitch33=0 hitch50=0 cpu_ms=0.5434 gpu_ms=0.8851 draw_calls=361.0 primitives=109286.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/heavy_scale1_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=heavy_scale1_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/heavy_scale1_warm2.json
BENCH_RESULT valid=true label=heavy_scale1_warm2 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12909 mean_ms=1.5493 median_ms=1.51 p95_ms=1.836 p99_ms=2.278 max_ms=3.109 low1_fps=398.13 hitch33=0 hitch50=0 cpu_ms=0.5791 gpu_ms=0.8806 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/heavy_scale1_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=heavy --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=heavy_scale1_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/heavy_scale1_warm3.json
BENCH_RESULT valid=true label=heavy_scale1_warm3 preset=heavy layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12858 mean_ms=1.5556 median_ms=1.516 p95_ms=1.848 p99_ms=2.281 max_ms=3.133 low1_fps=397.12 hitch33=0 hitch50=0 cpu_ms=0.5813 gpu_ms=0.8801 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/heavy_scale1_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale1_warm1.json
BENCH_RESULT valid=true label=density_0p5_scale1_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15563 mean_ms=1.2851 median_ms=1.238 p95_ms=1.594 p99_ms=1.901 max_ms=3.266 low1_fps=442.81 hitch33=0 hitch50=0 cpu_ms=0.4094 gpu_ms=0.8465 draw_calls=271.0 primitives=35002.0 hash=7e3707ee8747 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale1_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale1_warm2.json
BENCH_RESULT valid=true label=density_0p5_scale1_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15653 mean_ms=1.2778 median_ms=1.23 p95_ms=1.572 p99_ms=1.77 max_ms=2.798 low1_fps=496.35 hitch33=0 hitch50=0 cpu_ms=0.4075 gpu_ms=0.8471 draw_calls=271.0 primitives=35001.0 hash=7e3707ee8747 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale1_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale1_warm3.json
BENCH_RESULT valid=true label=density_0p5_scale1_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15573 mean_ms=1.2843 median_ms=1.238 p95_ms=1.578 p99_ms=1.856 max_ms=3.011 low1_fps=460.15 hitch33=0 hitch50=0 cpu_ms=0.4133 gpu_ms=0.8495 draw_calls=271.0 primitives=35003.0 hash=7e3707ee8747 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale1_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale1_warm1.json
BENCH_RESULT valid=true label=density_2_scale1_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12874 mean_ms=1.5536 median_ms=1.518 p95_ms=1.836 p99_ms=2.33 max_ms=3.79 low1_fps=384.08 hitch33=0 hitch50=0 cpu_ms=0.5759 gpu_ms=0.8819 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale1_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale1_warm2.json
BENCH_RESULT valid=true label=density_2_scale1_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13218 mean_ms=1.5132 median_ms=1.502 p95_ms=1.751 p99_ms=1.984 max_ms=3.72 low1_fps=433.88 hitch33=0 hitch50=0 cpu_ms=0.5424 gpu_ms=0.8846 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale1_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale1_warm3.json
BENCH_RESULT valid=true label=density_2_scale1_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12878 mean_ms=1.5531 median_ms=1.508 p95_ms=1.852 p99_ms=2.39 max_ms=3.847 low1_fps=376.31 hitch33=0 hitch50=0 cpu_ms=0.5838 gpu_ms=0.8822 draw_calls=361.0 primitives=109286.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale1_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale1_warm1.json
BENCH_RESULT valid=true label=density_4_scale1_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11769 mean_ms=1.6994 median_ms=1.675 p95_ms=2.03 p99_ms=2.318 max_ms=4.212 low1_fps=378.25 hitch33=0 hitch50=0 cpu_ms=0.672 gpu_ms=0.9391 draw_calls=397.0 primitives=209810.0 hash=6a7d6f8ffee9 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale1_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale1_warm2.json
BENCH_RESULT valid=true label=density_4_scale1_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11529 mean_ms=1.7348 median_ms=1.684 p95_ms=2.055 p99_ms=2.647 max_ms=4.276 low1_fps=345.23 hitch33=0 hitch50=0 cpu_ms=0.7161 gpu_ms=0.9411 draw_calls=397.0 primitives=209809.0 hash=6a7d6f8ffee9 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale1_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale1_warm3.json
BENCH_RESULT valid=true label=density_4_scale1_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11852 mean_ms=1.6876 median_ms=1.672 p95_ms=1.974 p99_ms=2.255 max_ms=4.149 low1_fps=381.5 hitch33=0 hitch50=0 cpu_ms=0.6651 gpu_ms=0.9447 draw_calls=397.0 primitives=209811.0 hash=6a7d6f8ffee9 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale1_warm3.json
```

Sweep at render scale 1.0 so far, warm p99 (median of three): density 0.5: 1.856 ms; density 2: 2.330 ms;
density 4: 2.318 ms. All inside 4.165 ms, so the sweep continues with density 8.

### 3.4 Density sweep: density 8 at render scale 1.0, and render scale 2.0 from density 0.5 to 4

One tool block of 12 commands.

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale1_warm1.json
BENCH_RESULT valid=true label=density_8_scale1_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10062 mean_ms=1.9877 median_ms=1.97 p95_ms=2.287 p99_ms=2.507 max_ms=3.704 low1_fps=366.54 hitch33=0 hitch50=0 cpu_ms=0.9031 gpu_ms=1.0094 draw_calls=434.0 primitives=414850.0 hash=9768a399be75 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale1_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale1_warm2.json
BENCH_RESULT valid=true label=density_8_scale1_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9878 mean_ms=2.0248 median_ms=1.98 p95_ms=2.349 p99_ms=2.848 max_ms=3.835 low1_fps=319.41 hitch33=0 hitch50=0 cpu_ms=0.9701 gpu_ms=1.0091 draw_calls=434.0 primitives=414803.0 hash=9768a399be75 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale1_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale1_warm3.json
BENCH_RESULT valid=true label=density_8_scale1_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10191 mean_ms=1.9627 median_ms=1.942 p95_ms=2.256 p99_ms=2.551 max_ms=3.855 low1_fps=348.47 hitch33=0 hitch50=0 cpu_ms=0.9078 gpu_ms=1.0149 draw_calls=434.0 primitives=414803.0 hash=9768a399be75 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale1_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale2_warm1.json
BENCH_RESULT valid=true label=density_0p5_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6470 mean_ms=3.0916 median_ms=3.039 p95_ms=3.588 p99_ms=3.785 max_ms=4.111 low1_fps=256.86 hitch33=0 hitch50=0 cpu_ms=0.4174 gpu_ms=2.6386 draw_calls=271.0 primitives=35003.0 hash=7e3707ee8747 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale2_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale2_warm2.json
BENCH_RESULT valid=true label=density_0p5_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6462 mean_ms=3.0952 median_ms=3.041 p95_ms=3.592 p99_ms=3.813 max_ms=4.191 low1_fps=255.17 hitch33=0 hitch50=0 cpu_ms=0.4172 gpu_ms=2.6428 draw_calls=271.0 primitives=35003.0 hash=7e3707ee8747 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale2_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale2_warm3.json
BENCH_RESULT valid=true label=density_0p5_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6449 mean_ms=3.1016 median_ms=3.043 p95_ms=3.606 p99_ms=3.831 max_ms=4.206 low1_fps=255.15 hitch33=0 hitch50=0 cpu_ms=0.4156 gpu_ms=2.6472 draw_calls=271.0 primitives=35002.0 hash=7e3707ee8747 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_0p5_scale2_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale2_warm1.json
BENCH_RESULT valid=true label=density_2_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6255 mean_ms=3.1975 median_ms=3.144 p95_ms=3.701 p99_ms=3.924 max_ms=4.282 low1_fps=247.87 hitch33=0 hitch50=0 cpu_ms=0.6027 gpu_ms=2.7493 draw_calls=361.0 primitives=109287.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale2_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale2_warm2.json
BENCH_RESULT valid=true label=density_2_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6267 mean_ms=3.1916 median_ms=3.136 p95_ms=3.694 p99_ms=3.915 max_ms=4.397 low1_fps=248.43 hitch33=0 hitch50=0 cpu_ms=0.6049 gpu_ms=2.749 draw_calls=361.0 primitives=109288.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale2_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale2_warm3.json
BENCH_RESULT valid=true label=density_2_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6221 mean_ms=3.2153 median_ms=3.158 p95_ms=3.716 p99_ms=3.955 max_ms=4.605 low1_fps=245.61 hitch33=0 hitch50=0 cpu_ms=0.6183 gpu_ms=2.7598 draw_calls=361.0 primitives=109286.0 hash=d3e12cf57f9d out=res://development/autonomy/evidence/00-performance-baseline/bench/density_2_scale2_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale2_warm1.json
BENCH_RESULT valid=true label=density_4_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6000 mean_ms=3.3335 median_ms=3.286 p95_ms=3.819 p99_ms=4.038 max_ms=4.478 low1_fps=241.21 hitch33=0 hitch50=0 cpu_ms=0.7397 gpu_ms=2.8762 draw_calls=397.0 primitives=209810.0 hash=6a7d6f8ffee9 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale2_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale2_warm2.json
BENCH_RESULT valid=true label=density_4_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5971 mean_ms=3.3495 median_ms=3.293 p95_ms=3.841 p99_ms=4.064 max_ms=4.681 low1_fps=238.75 hitch33=0 hitch50=0 cpu_ms=0.7535 gpu_ms=2.8844 draw_calls=397.0 primitives=209809.0 hash=6a7d6f8ffee9 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale2_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale2_warm3.json
BENCH_RESULT valid=true label=density_4_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5979 mean_ms=3.3451 median_ms=3.296 p95_ms=3.823 p99_ms=4.043 max_ms=4.442 low1_fps=239.72 hitch33=0 hitch50=0 cpu_ms=0.739 gpu_ms=2.8783 draw_calls=397.0 primitives=209809.0 hash=6a7d6f8ffee9 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_4_scale2_warm3.json
```

Warm p99 (median of three): density 8 at scale 1.0: 2.551 ms, inside, so density 16 follows. At scale 2.0:
density 0.5: 3.813 ms; density 1 (section 3.3, `proxy_representative_scale2_*`): 3.839 ms; density 2:
3.924 ms; density 4: 4.043 ms. All inside 4.165 ms, so density 8 follows at scale 2.0.

### 3.5 Density sweep: the last points of both render scales

One tool block of six commands, then one of three.

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale2_warm1.json
BENCH_RESULT valid=true label=density_8_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5750 mean_ms=3.4789 median_ms=3.43 p95_ms=3.961 p99_ms=4.169 max_ms=4.605 low1_fps=232.89 hitch33=0 hitch50=0 cpu_ms=0.9606 gpu_ms=3.0296 draw_calls=434.0 primitives=414803.0 hash=9768a399be75 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale2_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale2_warm2.json
BENCH_RESULT valid=true label=density_8_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5689 mean_ms=3.516 median_ms=3.465 p95_ms=3.994 p99_ms=4.258 max_ms=5.351 low1_fps=229.47 hitch33=0 hitch50=0 cpu_ms=0.9921 gpu_ms=3.0488 draw_calls=434.0 primitives=414851.0 hash=9768a399be75 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale2_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale2_warm3.json
BENCH_RESULT valid=true label=density_8_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5650 mean_ms=3.5399 median_ms=3.487 p95_ms=4.017 p99_ms=4.253 max_ms=5.019 low1_fps=229.22 hitch33=0 hitch50=0 cpu_ms=1.0023 gpu_ms=3.0606 draw_calls=433.0 primitives=414800.0 hash=9768a399be75 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_8_scale2_warm3.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=16 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_16_scale1_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_16_scale1_warm1.json
BENCH_RESULT valid=true label=density_16_scale1_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=16.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=7504 mean_ms=2.6654 median_ms=2.617 p95_ms=3.064 p99_ms=3.615 max_ms=4.932 low1_fps=252.84 hitch33=0 hitch50=0 cpu_ms=1.5036 gpu_ms=1.2271 draw_calls=466.0 primitives=822309.0 hash=1f1b06a53602 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_16_scale1_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=16 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_16_scale1_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_16_scale1_warm2.json
BENCH_RESULT valid=true label=density_16_scale1_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=16.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=7683 mean_ms=2.6033 median_ms=2.581 p95_ms=2.971 p99_ms=3.199 max_ms=4.875 low1_fps=285.89 hitch33=0 hitch50=0 cpu_ms=1.4194 gpu_ms=1.2239 draw_calls=466.0 primitives=822307.0 hash=1f1b06a53602 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_16_scale1_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=16 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_16_scale1_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_16_scale1_warm3.json
BENCH_RESULT valid=true label=density_16_scale1_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=16.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=7623 mean_ms=2.6238 median_ms=2.595 p95_ms=2.963 p99_ms=3.386 max_ms=5.517 low1_fps=253.71 hitch33=0 hitch50=0 cpu_ms=1.4249 gpu_ms=1.2214 draw_calls=466.0 primitives=822734.0 hash=1f1b06a53602 out=res://development/autonomy/evidence/00-performance-baseline/bench/density_16_scale1_warm3.json
```

Density 8 at scale 2.0: 4.169, 4.258, 4.253 ms, median **4.253 ms, above 4.165 ms: the sweep at render
scale 2.0 ends here** (rule 4). Density 16 at scale 1.0: median 3.386 ms, inside, so density 32 follows.

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=32 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_32_scale1_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_32_scale1_warm1.json
BENCH_RESULT valid=true label=density_32_scale1_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=32.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5048 mean_ms=3.962 median_ms=3.917 p95_ms=4.395 p99_ms=5.109 max_ms=8.933 low1_fps=167.14 hitch33=0 hitch50=0 cpu_ms=2.609 gpu_ms=1.588 draw_calls=505.0 primitives=1635195.0 hash=06de33e90c5a out=res://development/autonomy/evidence/00-performance-baseline/bench/density_32_scale1_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=32 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_32_scale1_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_32_scale1_warm2.json
BENCH_RESULT valid=true label=density_32_scale1_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=32.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5074 mean_ms=3.9419 median_ms=3.906 p95_ms=4.32 p99_ms=5.028 max_ms=8.881 low1_fps=173.69 hitch33=0 hitch50=0 cpu_ms=2.5992 gpu_ms=1.5918 draw_calls=505.0 primitives=1635198.0 hash=06de33e90c5a out=res://development/autonomy/evidence/00-performance-baseline/bench/density_32_scale1_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --density=32 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_32_scale1_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/density_32_scale1_warm3.json
BENCH_RESULT valid=true label=density_32_scale1_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=32.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5048 mean_ms=3.9624 median_ms=3.922 p95_ms=4.359 p99_ms=4.978 max_ms=8.926 low1_fps=177.35 hitch33=0 hitch50=0 cpu_ms=2.6182 gpu_ms=1.5918 draw_calls=505.0 primitives=1635572.0 hash=06de33e90c5a out=res://development/autonomy/evidence/00-performance-baseline/bench/density_32_scale1_warm3.json
```

Density 32 at scale 1.0: 5.109, 5.028, 4.978 ms, median **5.028 ms, above 4.165 ms: the sweep at render
scale 1.0 ends here**. Density 64 was not run. No safety stop of rule 5 was reached: no run failed, the
longest tool call of a run took under a minute, and the memory values are checked in section 5.

**Rule 6 applied.** Inside the unreserved share at render scale 1.0: densities 0.5, 1, 2, 4, 8 and 16; at
render scale 2.0: densities 0.5, 1, 2 and 4. The highest density inside at both is **4**. The limit was
reached at both render scales, so the result is not "capacity not reached".

### 3.6 Closing repeat of the baseline configuration

One tool block of three commands, after every other run.

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_repeat_warm1 --out=res://development/autonomy/evidence/00-performance-baseline/bench/baseline_repeat_warm1.json
BENCH_RESULT valid=true label=baseline_repeat_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14416 mean_ms=1.3874 median_ms=1.367 p95_ms=1.637 p99_ms=1.836 max_ms=3.227 low1_fps=476.2 hitch33=0 hitch50=0 cpu_ms=0.4732 gpu_ms=0.8383 draw_calls=308.0 primitives=58872.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/baseline_repeat_warm1.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_repeat_warm2 --out=res://development/autonomy/evidence/00-performance-baseline/bench/baseline_repeat_warm2.json
BENCH_RESULT valid=true label=baseline_repeat_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14263 mean_ms=1.4023 median_ms=1.369 p95_ms=1.674 p99_ms=2.006 max_ms=3.445 low1_fps=421.15 hitch33=0 hitch50=0 cpu_ms=0.4819 gpu_ms=0.853 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/baseline_repeat_warm2.json
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_repeat_warm3 --out=res://development/autonomy/evidence/00-performance-baseline/bench/baseline_repeat_warm3.json
BENCH_RESULT valid=true label=baseline_repeat_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14044 mean_ms=1.4242 median_ms=1.383 p95_ms=1.69 p99_ms=1.979 max_ms=2.96 low1_fps=447.57 hitch33=0 hitch50=0 cpu_ms=0.5026 gpu_ms=0.8549 draw_calls=307.0 primitives=58866.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-performance-baseline/bench/baseline_repeat_warm3.json
```

Editor-binary runs in all: 78 (3 cold, 75 warm), each with exit status 0 and `valid=true` at its first
attempt. No run was repeated, and none was dropped.

## 4. Export

### 4.1 The export command of the task definition

Written before the command: an empty `builds/.gdignore` and `export_presets.cfg` with one preset named
`Windows Desktop` (no credentials, no absolute path, `export_path=""`).

```
$ tools/dev/godot --headless --export-release "Windows Desktop" builds/fourward_bench.exe
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[...]
[   0% ] savepack | Started Packing (102 steps)
[   1% ] savepack | Storing File: res://resources/benchmark/budget_09_reference_targets.json
[...]
[  97% ] savepack | Storing File: res://project.binary
[ DONE ] savepack
```

Exit status 0. The complete output (every line, without the terminal colour codes) is in
`export_attempt.log` of this folder. It holds no error and no warning.

```
$ ls -la builds
total 102360
-rw-r--r-- 1 <owner> <group>         0 Dec 23 06:31 .gdignore
-rwxr-xr-x 1 <owner> <group> 104544768 Dec 23 06:31 fourward_bench.exe
-rw-r--r-- 1 <owner> <group>    260988 Dec 23 06:31 fourward_bench.pck
```

(The lines of `.` and `..` are left out; the owner and group columns are replaced by placeholders, because
the remote repository is public.)

```
$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/TECHNICAL_PLAN.md
?? development/autonomy/evidence/00-performance-baseline/
?? development/autonomy/handovers/00-performance-baseline.md
?? export_presets.cfg
$ git diff HEAD --stat -- project.godot export_presets.cfg
```

The second command printed nothing: the export did not touch `project.godot`. `builds/` does not appear in
the status because it is git-ignored.

What the list of stored files shows: the pack holds the benchmark and boot scenes, the scripts of
`scripts/benchmark/` and `scripts/boot/`, the five benchmark resources, `tests/**`, `new_script.gd`,
`icon.svg` and `budget_09_reference_targets.json`. It holds **no** file of `development/`,
`Fourward_Development_Pack_V5_3/`, `scripts/benchmark/tools/` or `builds/`, the four folders with a
`.gdignore` (A-029).

### 4.2 Starting the exported build through the approved wrapper (D-022)

`tools/dev/run_build` is a wrapper of `tools/dev` and accepts `builds/*.exe`. The exported program was
started through it and in no other way. Every run below prints the banner of the release template first,
quoted once:

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
```

**First attempt, with the command form of `docs/BENCHMARKING.md` section 12 (scene path on the command
line): refused by the release template.**

```
$ tools/dev/run_build builds/fourward_bench.exe res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=exported_high_cold1 --out=builds/results/exported_high_cold1.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

ERROR: Scene path was specified on the command line, but this Godot binary was compiled without support for path overrides. Aborting.
To be able to use it, use the `disable_path_overrides=no` SCons option when compiling Godot.

   at: start (main/main.cpp:4151)
```

Exit status 1. No result file was written. An exported build made with the official templates therefore
starts the main scene of the project and nothing else.

**The main scene of the exported build runs.** `scripts/boot/boot.gd` has the arguments `--smoke-frames` and
`--capture` only (read with a search of the file); it cannot hand over to another scene, and it is outside
the write scope of this task.

```
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --smoke-frames=120
BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=none
```

Exit status 0.

### 4.3 The benchmark scene in the exported build: `override.cfg` beside the executable

The engine reads a file `override.cfg` from the folder of an exported executable and applies it over the
packed project settings. `builds/override.cfg` was written with one setting,
`application/run/main_scene="res://scenes/benchmark/benchmark.tscn"`. Neither `project.godot` nor the pack
is changed by it; `builds/` is git-ignored, so the file is not committed (its content is quoted in
`docs/BENCHMARKING.md` section 12). The command has no scene path; everything else is as in section 3.
`--out` is a relative path; section 4.4 shows where the exported build resolved it.

```
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=exported_high_cold1 --out=builds/results/exported_high_cold1.json
BENCH_RESULT valid=true label=exported_high_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=13694 mean_ms=1.4605 median_ms=1.405 p95_ms=1.841 p99_ms=2.337 max_ms=3.519 low1_fps=395.98 hitch33=0 hitch50=0 cpu_ms=0.4995 gpu_ms=0.812 draw_calls=308.0 primitives=58867.0 hash=d95c160cd165 out=<outside-res>/exported_high_cold1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_high_warm1 --out=builds/results/exported_high_warm1.json
BENCH_RESULT valid=true label=exported_high_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14375 mean_ms=1.3914 median_ms=1.369 p95_ms=1.639 p99_ms=1.84 max_ms=3.336 low1_fps=488.84 hitch33=0 hitch50=0 cpu_ms=0.4612 gpu_ms=0.8205 draw_calls=307.0 primitives=58872.0 hash=d95c160cd165 out=<outside-res>/exported_high_warm1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_high_warm2 --out=builds/results/exported_high_warm2.json
BENCH_RESULT valid=true label=exported_high_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14199 mean_ms=1.4086 median_ms=1.383 p95_ms=1.667 p99_ms=1.888 max_ms=3.07 low1_fps=474.48 hitch33=0 hitch50=0 cpu_ms=0.4645 gpu_ms=0.828 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=<outside-res>/exported_high_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_high_warm3 --out=builds/results/exported_high_warm3.json
BENCH_RESULT valid=true label=exported_high_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14591 mean_ms=1.3708 median_ms=1.345 p95_ms=1.643 p99_ms=1.874 max_ms=3.437 low1_fps=483.3 hitch33=0 hitch50=0 cpu_ms=0.4559 gpu_ms=0.8321 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=<outside-res>/exported_high_warm3.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_proxy_scale2_warm1 --out=builds/results/exported_proxy_scale2_warm1.json
BENCH_RESULT valid=true label=exported_proxy_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6394 mean_ms=3.1281 median_ms=3.063 p95_ms=3.647 p99_ms=3.903 max_ms=4.614 low1_fps=247.94 hitch33=0 hitch50=0 cpu_ms=0.5122 gpu_ms=2.6778 draw_calls=308.0 primitives=58851.0 hash=d95c160cd165 out=<outside-res>/exported_proxy_scale2_warm1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_proxy_scale2_warm2 --out=builds/results/exported_proxy_scale2_warm2.json
BENCH_RESULT valid=true label=exported_proxy_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6389 mean_ms=3.1304 median_ms=3.063 p95_ms=3.634 p99_ms=3.903 max_ms=4.438 low1_fps=248.16 hitch33=0 hitch50=0 cpu_ms=0.5117 gpu_ms=2.6812 draw_calls=307.0 primitives=58872.0 hash=d95c160cd165 out=<outside-res>/exported_proxy_scale2_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_proxy_scale2_warm3 --out=builds/results/exported_proxy_scale2_warm3.json
BENCH_RESULT valid=true label=exported_proxy_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6359 mean_ms=3.1455 median_ms=3.078 p95_ms=3.66 p99_ms=3.916 max_ms=4.445 low1_fps=245.9 hitch33=0 hitch50=0 cpu_ms=0.5125 gpu_ms=2.6952 draw_calls=307.0 primitives=58868.0 hash=d95c160cd165 out=<outside-res>/exported_proxy_scale2_warm3.json
```

All seven with exit status 0 (the cold run in a tool block of its own, the six warm runs in one block). The
result files are inside `builds/` (git-ignored) and are copied into `bench_exported/` of this folder
(section 4.4). The exported build was not run at any other density, profile or resolution: its seven runs
show the representative preset at the `high` profile, at render scale 1.0 and under the GPU-load proxy.

### 4.4 Where the exported build wrote its results, and the copy into the evidence folder

The first version of `copy_exported_results.gd` looked in `builds/results/` and found nothing:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

ERROR: Couldn't open directory at path "res://builds/results".
   at: get_files_at (core/io/dir_access.cpp:574)
   GDScript backtrace (most recent call first):
       [0] _initialize (res://development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd:19)
COPY_EXPORTED_RESULTS files=0 failed=0
```

Exit status 1.

```
$ ls builds builds/builds/results
builds:
builds
fourward_bench.exe
fourward_bench.pck
override.cfg

builds/builds/results:
exported_high_cold1.json
exported_high_warm1.json
exported_high_warm2.json
exported_high_warm3.json
exported_proxy_scale2_warm1.json
exported_proxy_scale2_warm2.json
exported_proxy_scale2_warm3.json
```

**Finding:** an exported build resolves a relative `--out` path against the folder of its executable, not
against the folder from which the wrapper started it. `--out=builds/results/<file>` therefore wrote to
`builds/builds/results/`. The files are still inside the git-ignored `builds/` folder; nothing was written
outside the repository. The form to use is `--out=results/<file>.json`. The source folder of the script was
corrected, and the script was run again:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

COPIED exported_high_cold1.json bytes=9125 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_high_cold1.json
COPIED exported_high_warm1.json bytes=9122 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_high_warm1.json
COPIED exported_high_warm2.json bytes=9122 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_high_warm2.json
COPIED exported_high_warm3.json bytes=9123 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_high_warm3.json
COPIED exported_proxy_scale2_warm1.json bytes=9182 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_proxy_scale2_warm1.json
COPIED exported_proxy_scale2_warm2.json bytes=9181 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_proxy_scale2_warm2.json
COPIED exported_proxy_scale2_warm3.json bytes=9184 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_proxy_scale2_warm3.json
COPY_EXPORTED_RESULTS files=7 failed=0
```

Exit status 0. The seven files in `bench_exported/` are byte-identical copies. They record the build that
wrote them: engine `4.8-stable (official)`, build type `release`, `is_debug_build` false (A-034),
`is_editor_build` false.

## 5. Indexes

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-performance-baseline/bench
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=78 valid=78 invalid=0 unreadable=0 warm_configurations=23 out=res://development/autonomy/evidence/00-performance-baseline/bench/INDEX.md
```

Exit status 0. 78 files, all valid; 23 configurations with warm runs (the nine warm runs of the baseline
configuration are one of them).

The index of the exported-build results was first asked for before the copy existed:

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-performance-baseline/bench_exported
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_ERROR no result file (*.json) in res://development/autonomy/evidence/00-performance-baseline/bench_exported
```

Exit status 2. After the copy of section 4.4, the same command:

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-performance-baseline/bench_exported
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=7 valid=7 invalid=0 unreadable=0 warm_configurations=2 out=res://development/autonomy/evidence/00-performance-baseline/bench_exported/INDEX.md
```

Exit status 0. The exported-build results have an index of their own; editor-binary and exported-build
numbers are never aggregated together (TD-020).

## 6. Check at the end of session 2 (not the closing check of the task)

With `export_presets.cfg`, `builds/` and the evidence of this task in the tree:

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
TESTS_DURATION run_msec=2198 since_engine_start_msec=2376
TESTS_INFO passed=138 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=138 failed=0
```

Exit status 0. Session 2 ended here on a supervisor message (context limit). Still open: the check script
and its tables, the budget file with the comparison tool, the two documents, the updates of the other
documents, and the closing checks (`tools/dev/import`, `tools/dev/run_tests`, `git diff HEAD -- project.godot`).

## 7. Session 3 (2026-12-23 SAST): starting state

```
$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/TECHNICAL_PLAN.md
?? development/autonomy/evidence/00-performance-baseline/
?? development/autonomy/handovers/00-performance-baseline.md
?? export_presets.cfg
$ git rev-parse HEAD
6642d28b538f9547ae8e7031bd4db47acf7cea5e
```

The files of session 2 are all on disk: 78 result files and `INDEX.md` in `bench/`, seven result files and
`INDEX.md` in `bench_exported/`, three captures, `export_attempt.log`, `export_presets.cfg`, and in the
git-ignored `builds/` folder the exported program, its pack, `override.cfg` and the seven original results.

## 8. Exported build: check of the budget density

### 8.1 Rule, written before the first run of this section

TD-020 takes the numbers of a performance gate from an exported release build once an export works. The
density sweep of section 3 was made with the editor binary, as the task prescribes, and rule 6 of section 2
gave the budget density 4 from it. The exported build has so far run the representative preset at density 1
only (section 4.3). Before any run of this section the following is fixed:

1. The exported build runs the representative preset with the `high` profile at **density 4** at render
   scale 1.0 and at render scale 2.0, and at **density 8** at render scale 2.0 (the first point of the
   editor-binary sweep that exceeded), three warm runs each, with the conditions of section 4.3
   (`--seed=20261222 --warmup=5 --duration=20`, 1920x1080, VSync off) and `--out=results/<file>.json`
   (section 4.4: a relative path is resolved against the folder of the executable).
2. "Stays inside" and "exceeds" are those of rule 2 of section 2 (nearest-rank median of the three warm p99
   frame times against 4.165 ms).
3. **The check can confirm the budget density or lower it; it can never raise it.** If the exported build
   stays inside at density 4 at both render scales, the budget density 4 stands. If it exceeds at either
   render scale, the exported build also runs density 2 at both render scales, and the budget density
   becomes the highest density that stays inside at both render scales in **both** builds. Whatever density 8
   shows on the exported build, density 8 is no budget, because the editor binary exceeded there.
4. Numbers of the exported build and of the editor binary never share a table or an aggregate (TD-020).
   Every result file is kept; a failed or invalid run is repeated once and reported.

### 8.2 The nine runs

Each run printed the banner of the release template first (quoted in section 4.2). The first command was a
tool call of its own; the other eight were one tool block and ran one after the other.

```
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_density_4_scale1_warm1 --out=results/exported_density_4_scale1_warm1.json
BENCH_RESULT valid=true label=exported_density_4_scale1_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11853 mean_ms=1.6874 median_ms=1.667 p95_ms=1.962 p99_ms=2.199 max_ms=3.915 low1_fps=398.89 hitch33=0 hitch50=0 cpu_ms=0.6515 gpu_ms=0.899 draw_calls=397.0 primitives=209808.0 hash=6a7d6f8ffee9 out=<outside-res>/exported_density_4_scale1_warm1.json
$ ls builds builds/results
builds:
builds
fourward_bench.exe
fourward_bench.pck
override.cfg
results

builds/results:
exported_density_4_scale1_warm1.json
```

The form `--out=results/<file>.json` writes to `builds/results/`, as section 4.4 concluded.

```
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_density_4_scale1_warm2 --out=results/exported_density_4_scale1_warm2.json
BENCH_RESULT valid=true label=exported_density_4_scale1_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11913 mean_ms=1.6789 median_ms=1.657 p95_ms=1.971 p99_ms=2.22 max_ms=4.108 low1_fps=390.41 hitch33=0 hitch50=0 cpu_ms=0.6513 gpu_ms=0.9066 draw_calls=397.0 primitives=209810.0 hash=6a7d6f8ffee9 out=<outside-res>/exported_density_4_scale1_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_density_4_scale1_warm3 --out=results/exported_density_4_scale1_warm3.json
BENCH_RESULT valid=true label=exported_density_4_scale1_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11868 mean_ms=1.6852 median_ms=1.666 p95_ms=1.964 p99_ms=2.175 max_ms=4.108 low1_fps=402.15 hitch33=0 hitch50=0 cpu_ms=0.6515 gpu_ms=0.9128 draw_calls=397.0 primitives=209809.0 hash=6a7d6f8ffee9 out=<outside-res>/exported_density_4_scale1_warm3.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_density_4_scale2_warm1 --out=results/exported_density_4_scale2_warm1.json
BENCH_RESULT valid=true label=exported_density_4_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6100 mean_ms=3.2789 median_ms=3.216 p95_ms=3.781 p99_ms=4.047 max_ms=4.464 low1_fps=240.93 hitch33=0 hitch50=0 cpu_ms=0.725 gpu_ms=2.8268 draw_calls=397.0 primitives=209811.0 hash=6a7d6f8ffee9 out=<outside-res>/exported_density_4_scale2_warm1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_density_4_scale2_warm2 --out=results/exported_density_4_scale2_warm2.json
BENCH_RESULT valid=true label=exported_density_4_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6061 mean_ms=3.3003 median_ms=3.239 p95_ms=3.789 p99_ms=4.073 max_ms=4.463 low1_fps=237.87 hitch33=0 hitch50=0 cpu_ms=0.73 gpu_ms=2.8446 draw_calls=397.0 primitives=209810.0 hash=6a7d6f8ffee9 out=<outside-res>/exported_density_4_scale2_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_density_4_scale2_warm3 --out=results/exported_density_4_scale2_warm3.json
BENCH_RESULT valid=true label=exported_density_4_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6022 mean_ms=3.3213 median_ms=3.259 p95_ms=3.826 p99_ms=4.078 max_ms=4.634 low1_fps=236.38 hitch33=0 hitch50=0 cpu_ms=0.738 gpu_ms=2.8614 draw_calls=397.0 primitives=209807.0 hash=6a7d6f8ffee9 out=<outside-res>/exported_density_4_scale2_warm3.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_density_8_scale2_warm1 --out=results/exported_density_8_scale2_warm1.json
BENCH_RESULT valid=true label=exported_density_8_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5699 mean_ms=3.5094 median_ms=3.447 p95_ms=4.018 p99_ms=4.3 max_ms=4.925 low1_fps=225.87 hitch33=0 hitch50=0 cpu_ms=0.982 gpu_ms=3.0475 draw_calls=434.0 primitives=414803.0 hash=9768a399be75 out=<outside-res>/exported_density_8_scale2_warm1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_density_8_scale2_warm2 --out=results/exported_density_8_scale2_warm2.json
BENCH_RESULT valid=true label=exported_density_8_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5719 mean_ms=3.4977 median_ms=3.432 p95_ms=4.008 p99_ms=4.254 max_ms=4.812 low1_fps=225.91 hitch33=0 hitch50=0 cpu_ms=0.9636 gpu_ms=3.0403 draw_calls=434.0 primitives=414800.0 hash=9768a399be75 out=<outside-res>/exported_density_8_scale2_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_density_8_scale2_warm3 --out=results/exported_density_8_scale2_warm3.json
BENCH_RESULT valid=true label=exported_density_8_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5649 mean_ms=3.541 median_ms=3.471 p95_ms=4.068 p99_ms=4.3 max_ms=5.012 low1_fps=222.1 hitch33=0 hitch50=0 cpu_ms=0.9946 gpu_ms=3.0571 draw_calls=434.0 primitives=414849.0 hash=9768a399be75 out=<outside-res>/exported_density_8_scale2_warm3.json
```

All nine with exit status 0 and `valid=true` at the first attempt. Exported-build runs in all: 16 (1 cold,
15 warm).

**Rule 3 of section 8.1 applied.** Warm p99 of the exported build, median of three: density 4 at render
scale 1.0 **2.199 ms** (2.199, 2.220, 2.175); density 4 at render scale 2.0 **4.073 ms** (4.047, 4.073,
4.078); density 8 at render scale 2.0 **4.300 ms** (4.300, 4.254, 4.300). Density 4 stays inside 4.165 ms at
both render scales on the exported build as well, so **the budget density 4 stands**, and density 2 was not
run on the exported build. Density 8 at render scale 2.0 exceeds on the exported build as it did on the
editor binary (4.253 ms).

### 8.3 Copy into the evidence folder and the new index of the exported-build results

`copy_exported_results.gd` now reads both folders in which the exported build wrote (`builds/builds/results/`
from session 2, `builds/results/` from this session).

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/builds/results files=7
COPIED exported_high_cold1.json bytes=9125 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_high_cold1.json
COPIED exported_high_warm1.json bytes=9122 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_high_warm1.json
COPIED exported_high_warm2.json bytes=9122 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_high_warm2.json
COPIED exported_high_warm3.json bytes=9123 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_high_warm3.json
COPIED exported_proxy_scale2_warm1.json bytes=9182 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_proxy_scale2_warm1.json
COPIED exported_proxy_scale2_warm2.json bytes=9181 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_proxy_scale2_warm2.json
COPIED exported_proxy_scale2_warm3.json bytes=9184 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_proxy_scale2_warm3.json
SOURCE res://builds/results files=9
COPIED exported_density_4_scale1_warm1.json bytes=9206 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_density_4_scale1_warm1.json
COPIED exported_density_4_scale1_warm2.json bytes=9202 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_density_4_scale1_warm2.json
COPIED exported_density_4_scale1_warm3.json bytes=9206 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_density_4_scale1_warm3.json
COPIED exported_density_4_scale2_warm1.json bytes=9230 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_density_4_scale2_warm1.json
COPIED exported_density_4_scale2_warm2.json bytes=9229 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_density_4_scale2_warm2.json
COPIED exported_density_4_scale2_warm3.json bytes=9231 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_density_4_scale2_warm3.json
COPIED exported_density_8_scale2_warm1.json bytes=9233 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_density_8_scale2_warm1.json
COPIED exported_density_8_scale2_warm2.json bytes=9236 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_density_8_scale2_warm2.json
COPIED exported_density_8_scale2_warm3.json bytes=9228 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_density_8_scale2_warm3.json
COPY_EXPORTED_RESULTS files=16 failed=0
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-performance-baseline/bench_exported
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=16 valid=16 invalid=0 unreadable=0 warm_configurations=5 out=res://development/autonomy/evidence/00-performance-baseline/bench_exported/INDEX.md
```

Both with exit status 0. `bench_exported/` holds 16 byte-identical copies and an index with five warm
configurations. This index replaces the one of section 5 (7 files, 2 configurations).

## 9. Check of all runs and the tables of the documents

`check_runs.gd` of this folder reads the 78 + 16 result files, checks each against the conditions of its run
(renderer and driver, build type, viewport, window and 3D buffer size, VSync off, no frame cap, seed, 5 s +
20 s, preset, layers, density, profile, render scale, run kind, label, complete and valid result, focus for
the whole run, one machine record in all files, memory under the safety stop of rule 5), checks that no two
runs overlapped, that each command and each `BENCH_RESULT` line stands exactly once in this log, and writes
`tables.md`.

Its first run failed on a defect of the script itself: the budget value of a count is taken over the runs of
two configurations (density 4 at both render scales), and the script's own test "one table cell never
aggregates two configurations" flagged that 15 times.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

FOLDER bench files=78 expected=78 warm_configurations=23
FOLDER bench_exported files=16 expected=16 warm_configurations=5
BUDGET_FILE_CHECK skipped: res://resources/benchmark/budget_phase00_greybox_scene.json does not exist yet
DOCUMENT_CHECK budgets skipped: the file does not exist yet
DOCUMENT_CHECK report skipped: the file does not exist yet
PROBLEM density_4_scale1,density_4_scale2: the runs are not one configuration
[... the same line 14 more times ...]
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:94,hitch50:94
[...]
RUN_INTEGRITY files=94 editor=78 exported=16 problems=15 log_result_lines=94/94 log_commands=94/94 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_FAILED
```

Exit status 1. The budget value now reads its runs without that test (`_runs_of`); the test still guards
every table cell. Second run:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

FOLDER bench files=78 expected=78 warm_configurations=23
FOLDER bench_exported files=16 expected=16 warm_configurations=5
BUDGET_FILE_CHECK skipped: res://resources/benchmark/budget_phase00_greybox_scene.json does not exist yet
DOCUMENT_CHECK budgets skipped: the file does not exist yet
DOCUMENT_CHECK report skipped: the file does not exist yet
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:94,hitch50:94
RUN_WINDOW first_scene_ready_utc=2026-12-23T03:48:27 last_scene_ready_utc=2026-12-23T04:47:08
MACHINE cpu_name=Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz cpu_logical_cores=12.0 ram_bytes=34289475584.0 os_name=Windows os_version=10.0.19045 gpu_name=NVIDIA GeForce RTX 3080 Ti gpu_vendor=NVIDIA gpu_api_version=12_0 gpu_driver_name=NVIDIA gpu_driver_version=32.0.16.2147 screen_size=[2560.0, 1440.0] screen_refresh_hz=165.08 display_server=Windows physics_ticks_per_second=60.0
SAFETY_STOP peak_static_bytes=262371944 peak_video_bytes=1167118336 limit_bytes=8589934592
EXPORTED_STATIC_MEMORY highest_static_bytes_in_any_exported_run=0
WORST_FRAME run=density_32_scale1_warm1 max_ms=8.933
RUN_INTEGRITY files=94 editor=78 exported=16 problems=0 log_result_lines=94/94 log_commands=94/94 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0. What it shows:

- All 94 files are complete, valid rendering measurements with the conditions of their runs; one machine
  record in all of them (the `MACHINE` line; the engine and build type differ between the two folders as
  expected). No run lost the focus, none had a frame over 33 ms, none compiled a pipeline inside its measured
  interval.
- No two runs overlapped: the smallest gap between the end of a run and the engine start of the next is
  0.050 s (start times have a resolution of one second; only a gap below -1 s would be an overlap).
- Each of the 94 commands and each of the 94 `BENCH_RESULT` lines stands exactly once in this log. The two
  hitch fields are equal as numbers only (`0` printed by the run, `0.0` regenerated from the JSON).
- Safety stop (c) of rule 5 was never near: the highest static memory peak is 262,371,944 bytes and the
  highest video memory 1,167,118,336 bytes, against 8,589,934,592.
- **In the exported release build the static-memory values are 0 in every run** (`memory.static_bytes`,
  `memory.static_peak_bytes`): the release build does not report them.
- The longest frame of any measured interval is 8.933 ms (`density_32_scale1_warm1`).

## 10. The budget file and the comparison tool

`resources/benchmark/budget_phase00_greybox_scene.json` was written with the 17 counts of table T12 of
`tables.md` and the unreserved share as the limit of the p99 frame time.

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm3.json --budget=res://resources/benchmark/budget_phase00_greybox_scene.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm3.json budget=res://resources/benchmark/budget_phase00_greybox_scene.json
budget: Phase 00 greybox corridor scene budgets (provisional)
result: label=quality_high_warm3 renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=13978 hash=d95c160cd165
metric                                     limit      value  headroom  status
---------------------------------  -------------  ---------  --------  ------
frame_time_ms.p99                      max 4.165       2.11    +2.055      ok
render_counts.draw_calls.mean            max 397        308       +89      ok
render_counts.draw_calls.max             max 414        324       +90      ok
render_counts.primitives.mean         max 209811      58868   +150943      ok
render_counts.primitives.max          max 236420      64856   +171564      ok
render_counts.objects.mean              max 1887        683     +1204      ok
render_counts.objects.max               max 1956        720     +1236      ok
composition.distinct_materials            max 38         38         0      ok
composition.mesh_surfaces               max 3020       1004     +2016      ok
memory.texture_bytes.max           max 330371072  330371072         0      ok
memory.video_bytes.max             max 377622528  377622528         0      ok
composition.lights                         max 1          1         0      ok
composition.shadow_casting_lights          max 1          1         0      ok
composition.particle_emitters              max 9          9         0      ok
composition.particle_count               max 352        352         0      ok
nodes.count.max                         max 3241       1225     +2016      ok
colliders.collision_shapes               max 159        159         0      ok
colliders.physics_bodies                  max 13         13         0      ok
BENCH_BUDGET_OK limits=18 breaches=0
```

Exit status 0. A headroom of 0 marks a count that `--density` does not change: the representative composition
and the runs at density 4 hold the same value.

The check script with the budget file present failed once more on the same kind of defect of its own (the
runs that must be inside the budget are two configurations):

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
[...]
BUDGET_FILE_CHECK limits=18 equal_to_the_runs=18 runs_inside=12/12 limits_breached_by_the_runs_at_render_scale_2=memory.texture_bytes.max,memory.video_bytes.max
[...]
PROBLEM quality_high,layers_7_fx,baseline_repeat,density_4_scale1: the runs are not one configuration
[...]
RUN_INTEGRITY files=94 editor=78 exported=16 problems=1 log_result_lines=94/94 log_commands=94/94 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_FAILED
```

Exit status 1. After the same correction:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
[...]
BUDGET_FILE_CHECK limits=18 equal_to_the_runs=18 runs_inside=12/12 limits_breached_by_the_runs_at_render_scale_2=memory.texture_bytes.max,memory.video_bytes.max
DOCUMENT_CHECK budgets skipped: the file does not exist yet
DOCUMENT_CHECK report skipped: the file does not exist yet
[...]
RUN_INTEGRITY files=94 editor=78 exported=16 problems=0 log_result_lines=94/94 log_commands=94/94 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0 (`[...]` stands for lines that are the same as in section 9). The 18 limits of the file equal
the values that the script computes from the runs; the nine warm runs of the baseline configuration and the
three at density 4 and render scale 1.0 are inside the file; the three runs at density 4 and render scale 2.0
breach the two memory limits and no other, as the file says (their render targets are four times as large).

## 11. Test of the budget file; one limit removed

`tests/benchmark/test_bench_tools.gd` gained the test
`test_the_measured_scene_budget_is_provisional_and_holds_upper_limits_only`: the file loads, is marked
provisional, limits each metric once and with an upper limit only, limits the p99 frame time to one half of
8.33 ms, and names only values that every result holds. Its first run failed:

```
$ tools/dev/run_tests
[...]
TEST_FAIL res://tests/benchmark/test_bench_tools.gd::test_the_measured_scene_budget_is_provisional_and_holds_upper_limits_only -- a result holds render_counts.objects.max
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=1 skipped=0
[...]
TESTS_SUMMARY suites=13 tests=139 failed=1
```

Exit status 1. `render_counts.objects.max` is in the result files of this task, but it is not one of the
values that the result format guarantees (`BenchResult.REQUIRED` holds `render_counts.objects.mean` only). A
budget must not rest on a value that a result may lack, so **that limit was removed** from the budget file,
from the budget rows of `check_runs.gd` (table T12) and from the list of the test; the mean of the objects in
a frame stays. The budget file now has 17 limits. The harness code was not changed.

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=2115 since_engine_start_msec=2300
TESTS_INFO passed=139 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=139 failed=0
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm3.json --budget=res://resources/benchmark/budget_phase00_greybox_scene.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm3.json budget=res://resources/benchmark/budget_phase00_greybox_scene.json
budget: Phase 00 greybox corridor scene budgets (provisional)
result: label=quality_high_warm3 renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=13978 hash=d95c160cd165
metric                                     limit      value  headroom  status
---------------------------------  -------------  ---------  --------  ------
frame_time_ms.p99                      max 4.165       2.11    +2.055      ok
render_counts.draw_calls.mean            max 397        308       +89      ok
render_counts.draw_calls.max             max 414        324       +90      ok
render_counts.primitives.mean         max 209811      58868   +150943      ok
render_counts.primitives.max          max 236420      64856   +171564      ok
render_counts.objects.mean              max 1887        683     +1204      ok
composition.distinct_materials            max 38         38         0      ok
composition.mesh_surfaces               max 3020       1004     +2016      ok
memory.texture_bytes.max           max 330371072  330371072         0      ok
memory.video_bytes.max             max 377622528  377622528         0      ok
composition.lights                         max 1          1         0      ok
composition.shadow_casting_lights          max 1          1         0      ok
composition.particle_emitters              max 9          9         0      ok
composition.particle_count               max 352        352         0      ok
nodes.count.max                         max 3241       1225     +2016      ok
colliders.collision_shapes               max 159        159         0      ok
colliders.physics_bodies                  max 13         13         0      ok
BENCH_BUDGET_OK limits=17 breaches=0
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
[...]
BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 runs_inside=12/12 limits_breached_by_the_runs_at_render_scale_2=memory.texture_bytes.max,memory.video_bytes.max
[...]
RUN_INTEGRITY files=94 editor=78 exported=16 problems=0 log_result_lines=94/94 log_commands=94/94 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

All three with exit status 0. **This comparison (17 limits) is the one that the documents quote**; the
output of section 10 shows the file before the correction. `tables.md` was written again by the last
command (table T12 without the removed row).

## 12. `docs/PERFORMANCE_BUDGETS.md` against the tables

After the budgets document was written:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
[...]
BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 runs_inside=12/12 limits_breached_by_the_runs_at_render_scale_2=memory.texture_bytes.max,memory.video_bytes.max
DOCUMENT_CHECK budgets table_rows=48 found_unchanged=48
DOCUMENT_CHECK report skipped: the file does not exist yet
[...]
RUN_INTEGRITY files=94 editor=78 exported=16 problems=0 log_result_lines=94/94 log_commands=94/94 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0. The 48 rows of tables T1, T11, T12 and T13 stand unchanged in the budgets document. Session 3
ended here on a supervisor message (context limit). Still open: `docs/PERFORMANCE_REPORT.md`, the updates of
the four other documents and the closing checks.

## 13. Session 4 (2026-12-23 SAST): starting state

```
$ git rev-parse HEAD
6642d28b538f9547ae8e7031bd4db47acf7cea5e
$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/TECHNICAL_PLAN.md
 M tests/benchmark/test_bench_tools.gd
?? development/autonomy/evidence/00-performance-baseline/
?? development/autonomy/handovers/00-performance-baseline.md
?? docs/PERFORMANCE_BUDGETS.md
?? export_presets.cfg
?? resources/benchmark/budget_phase00_greybox_scene.json
```

Everything of sessions 2 and 3 is on disk. The three captures of section 3.1 were opened in this session
(`captures/quality_high.png`, `quality_medium.png`, `quality_low.png`): each is 1920x1080 and shows the same
moment of the greybox corridor with all seven layers (track with lane lines and barriers, facade shells with
window bands, trees, a spectator stand with instanced figures, the skyline in haze, the four capsule racers
with their particle trails, a ramp block). `high` has smooth edges and a soft shadow of the overhead
structure; in `medium` the edge of that shadow is stepped; in `low` edges are visibly rougher, the shadow is
coarser and the glow around the particles is gone. No picture shows production art, UI or gameplay.

## 14. Three diagnostics on the exported build, outside the protocol of section 2

### 14.1 Purpose and rules, written before the first command of this section

Open points that the runs so far leave, each of which a few runs can settle:

- **(a) The procedure for exported builds has not been run as `docs/BENCHMARKING.md` section 12 words it.**
  Section 4 exported with the engine command of the task definition into `builds/fourward_bench.exe`. The
  wrapper `tools/dev/export`, which writes `builds/<name>/<name>.exe`, was never run by this task (A-012).
- **(b) The cold run of the exported build had a first frame of 2110.9 ms** against 45.9 ms in the warm runs
  (section 4.3). It was at once the run with `--clear-shader-cache` and the first start ever of the benchmark
  scene in an exported build, so the two causes are not separated.
- **(c) The cost of the project setting `rendering/lights_and_shadows/multi_bounce_occlusion/enabled=true`**
  (an original setting of `project.godot`, KI-019, A-032) has not been isolated: every run so far had it on,
  the harness has no switch for it, and `project.godot` must not change. An exported build reads
  `override.cfg` from its own folder (section 4.3), so the setting can be switched off for one build folder.

Rules:

1. `tools/dev/export release "Windows Desktop" bench_p00` makes a second exported build in
   `builds/bench_p00/`. `builds/bench_p00/override.cfg` gets the one setting of section 4.3 (the benchmark
   scene as main scene).
2. **First start.** The first run of the new executable has no `--clear-shader-cache` and no `--run-kind`
   (the result records `unspecified`, so no index aggregates it). Only its start-up record is read.
3. **Setting on.** Three warm runs at render scale 1.0 and three at render scale 2.0 (representative preset,
   `high`, density 1, `--seed=20261222 --warmup=5 --duration=20`, 1920x1080, VSync off,
   `--out=results/<file>.json`).
4. **Setting off.** `override.cfg` gains the section `[rendering]` with
   `lights_and_shadows/multi_bounce_occlusion/enabled=false`; then the same six commands with other labels and
   files. Afterwards the file is put back to the content of rule 1.
5. **Reading of (c).** At each render scale: the setting has a measured cost when the min–max ranges of the
   three warm runs with it and of the three without it do not overlap in the mean render GPU time or in the
   mean frame time; the cost is then the difference of the nearest-rank medians. Otherwise the result is "no
   difference outside the spread of three runs".
6. **Whether the override acts** is judged from pictures, not assumed. Run 2 and run 3 with the setting on
   and run 3 with the setting off (render scale 1.0) save a capture of scenario time 6.0 s. GPU particles
   differ between any two runs (`docs/BENCHMARKING.md` section 11), so a script compares only the pixels that
   are equal in the two captures with the setting on. If none of those pixels differs in the capture with the
   setting off, the diagnostic cannot show that the setting acts on this scene, and says so.
7. **Reading of (b).** After everything else, the first build runs once more with `--clear-shader-cache`
   (label `exported_high_repeat_cold1`). A first frame near 2.1 s again: the flag reproduces the cost. A first
   frame near the warm runs in both this run and the first start of rule 2: the 2.1 s were a one-time cost of
   the first start of the scene in an exported build, which the flag does not bring back.
8. The diagnostics change no budget, no table of the protocol, no recommended profile and no project file.
   The runs of the second build are kept in folders of their own, apart from `bench_exported/`, because a
   result file does not record a project setting: the index tool would otherwise aggregate runs with the
   setting on and off as one configuration. Every result file is kept; a failed or invalid run is repeated
   once and reported.

### 14.2 The export wrapper is not permitted to this task; the rules as they apply now

```
$ tools/dev/export release "Windows Desktop" bench_p00
Permission to use Bash with command tools/dev/export release "Windows Desktop" bench_p00 has been denied.
```

The call was refused by the permission rules of the session before anything ran. A denied call is final: it
was not repeated and not replaced by another way of making a second build. **Point (a) of section 14.1 stays
open:** this task has not run `tools/dev/export`; the only export of this task is the engine command of
section 4.1. Rules 1 and 2 fall away (there is no second build and no "first start of a new executable").

Written before any run of this section, in place of the rules that named the second build:

- Rules 3 to 6 are applied to the **first build**, `builds/fourward_bench.exe`, with `builds/override.cfg`.
  The six runs with the setting on are a second block of two configurations that the exported build has
  already run (section 4.3: density 1 at render scale 1.0 and 2.0). By rule 7 of section 2 a configuration
  that is run in more than one block is one configuration: the six files go to `bench_exported/` and are
  aggregated with the first block; a table shows the blocks apart. Rule 5 compares the three runs of **this**
  block with the three runs without the setting, which follow them directly.
- The six runs with the setting off are kept in `bench_exported_setting_off/` with an index of their own
  (rule 8).
- Rule 7 is unchanged except for its last sentence: a first frame of the repeated cold run near the warm
  runs means that `--clear-shader-cache` does not bring the 2.1 s back; the cause of the 2.1 s is then the
  first start of the scene in the exported build or something else that happened once, and stays unseparated
  beyond that.
- Labels and files: `exported_setting_on_scale1_warm1` to `_warm3`, `exported_setting_on_scale2_warm1` to
  `_warm3`, `exported_setting_off_scale1_warm1` to `_warm3`, `exported_setting_off_scale2_warm1` to `_warm3`,
  `exported_high_repeat_cold1`; each capture has the name of its run.

### 14.3 Twelve runs: the setting on (as packed), then off through `builds/override.cfg`

Every run printed the banner of the release template first (section 4.2) and ended with exit status 0. The
first command was a tool call of its own; the others were tool blocks whose commands ran one after the other.
`builds/override.cfg` had the content of section 4.3 during the first six runs.

```
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_scale1_warm1 --out=results/exported_setting_on_scale1_warm1.json
BENCH_RESULT valid=true label=exported_setting_on_scale1_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14274 mean_ms=1.4012 median_ms=1.376 p95_ms=1.656 p99_ms=1.874 max_ms=3.402 low1_fps=464.32 hitch33=0 hitch50=0 cpu_ms=0.4642 gpu_ms=0.8092 draw_calls=308.0 primitives=58867.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_scale1_warm1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_scale1_warm2 --out=results/exported_setting_on_scale1_warm2.json --capture=results/exported_setting_on_scale1_warm2.png
BENCH_RESULT valid=true label=exported_setting_on_scale1_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14391 mean_ms=1.3898 median_ms=1.361 p95_ms=1.646 p99_ms=1.915 max_ms=3.603 low1_fps=432.97 hitch33=0 hitch50=0 cpu_ms=0.4605 gpu_ms=0.8186 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_scale1_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_scale1_warm3 --out=results/exported_setting_on_scale1_warm3.json --capture=results/exported_setting_on_scale1_warm3.png
BENCH_RESULT valid=true label=exported_setting_on_scale1_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14289 mean_ms=1.3998 median_ms=1.372 p95_ms=1.664 p99_ms=1.889 max_ms=3.486 low1_fps=449.53 hitch33=0 hitch50=0 cpu_ms=0.4632 gpu_ms=0.8239 draw_calls=308.0 primitives=58872.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_scale1_warm3.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_scale2_warm1 --out=results/exported_setting_on_scale2_warm1.json
BENCH_RESULT valid=true label=exported_setting_on_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6501 mean_ms=3.0767 median_ms=3.008 p95_ms=3.579 p99_ms=3.85 max_ms=4.384 low1_fps=249.64 hitch33=0 hitch50=0 cpu_ms=0.511 gpu_ms=2.6331 draw_calls=307.0 primitives=58866.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_scale2_warm1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_scale2_warm2 --out=results/exported_setting_on_scale2_warm2.json
BENCH_RESULT valid=true label=exported_setting_on_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6460 mean_ms=3.0962 median_ms=3.025 p95_ms=3.598 p99_ms=3.843 max_ms=4.569 low1_fps=249.47 hitch33=0 hitch50=0 cpu_ms=0.5096 gpu_ms=2.6518 draw_calls=307.0 primitives=58872.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_scale2_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_scale2_warm3 --out=results/exported_setting_on_scale2_warm3.json
BENCH_RESULT valid=true label=exported_setting_on_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6424 mean_ms=3.1135 median_ms=3.047 p95_ms=3.621 p99_ms=3.871 max_ms=4.38 low1_fps=248.97 hitch33=0 hitch50=0 cpu_ms=0.5071 gpu_ms=2.666 draw_calls=308.0 primitives=58851.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_scale2_warm3.json
```

Then `builds/override.cfg` was written again with one more section (the file is git-ignored; this is its
content during the next six runs, without its comment lines):

```
[application]

run/main_scene="res://scenes/benchmark/benchmark.tscn"

[rendering]

lights_and_shadows/multi_bounce_occlusion/enabled=false
```

```
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_off_scale1_warm1 --out=results/exported_setting_off_scale1_warm1.json
BENCH_RESULT valid=true label=exported_setting_off_scale1_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13802 mean_ms=1.4491 median_ms=1.391 p95_ms=1.773 p99_ms=2.477 max_ms=3.836 low1_fps=353.25 hitch33=0 hitch50=0 cpu_ms=0.4974 gpu_ms=0.8255 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=<outside-res>/exported_setting_off_scale1_warm1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_off_scale1_warm2 --out=results/exported_setting_off_scale1_warm2.json
BENCH_RESULT valid=true label=exported_setting_off_scale1_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14382 mean_ms=1.3907 median_ms=1.362 p95_ms=1.65 p99_ms=1.916 max_ms=3.531 low1_fps=452.53 hitch33=0 hitch50=0 cpu_ms=0.4653 gpu_ms=0.8374 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=<outside-res>/exported_setting_off_scale1_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_off_scale1_warm3 --out=results/exported_setting_off_scale1_warm3.json --capture=results/exported_setting_off_scale1_warm3.png
BENCH_RESULT valid=true label=exported_setting_off_scale1_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14398 mean_ms=1.3891 median_ms=1.357 p95_ms=1.662 p99_ms=1.976 max_ms=3.357 low1_fps=432.25 hitch33=0 hitch50=0 cpu_ms=0.4616 gpu_ms=0.8412 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=<outside-res>/exported_setting_off_scale1_warm3.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_off_scale2_warm1 --out=results/exported_setting_off_scale2_warm1.json
BENCH_RESULT valid=true label=exported_setting_off_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6406 mean_ms=3.1221 median_ms=3.056 p95_ms=3.628 p99_ms=3.887 max_ms=4.413 low1_fps=249.03 hitch33=0 hitch50=0 cpu_ms=0.5092 gpu_ms=2.675 draw_calls=307.0 primitives=58874.0 hash=d95c160cd165 out=<outside-res>/exported_setting_off_scale2_warm1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_off_scale2_warm2 --out=results/exported_setting_off_scale2_warm2.json
BENCH_RESULT valid=true label=exported_setting_off_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6390 mean_ms=3.1299 median_ms=3.064 p95_ms=3.648 p99_ms=3.911 max_ms=4.538 low1_fps=246.05 hitch33=0 hitch50=0 cpu_ms=0.5108 gpu_ms=2.6805 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=<outside-res>/exported_setting_off_scale2_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_off_scale2_warm3 --out=results/exported_setting_off_scale2_warm3.json
BENCH_RESULT valid=true label=exported_setting_off_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6385 mean_ms=3.1326 median_ms=3.068 p95_ms=3.63 p99_ms=3.897 max_ms=4.431 low1_fps=246.48 hitch33=0 hitch50=0 cpu_ms=0.5126 gpu_ms=2.6831 draw_calls=308.0 primitives=58868.0 hash=d95c160cd165 out=<outside-res>/exported_setting_off_scale2_warm3.json
```

All twelve with exit status 0 and `valid=true` at the first attempt. One run with the setting off
(`exported_setting_off_scale1_warm1`) has a p99 of 2.477 ms where its two neighbours have 1.916 and 1.976 ms;
nothing was printed that explains it, and it is kept.

### 14.4 A third block, decided after the two blocks of section 14.3 were seen; its rule, written before its first run

What the twelve runs of section 14.3 showed when their lines were read: the mean render GPU time rises from
each run to the next through **both** blocks (render scale 1.0: 0.8092, 0.8186, 0.8239 with the setting on,
then 0.8255, 0.8374, 0.8412 with it off; render scale 2.0: 2.6331, 2.6518, 2.6660, then 2.6750, 2.6805,
2.6831). The ranges of the two blocks do not overlap, so rule 5 would name a difference; but a value that
climbs steadily inside each block points to a drift over time, which a comparison of two consecutive blocks
cannot tell from the setting. The first block of the exported build (section 4.3, setting on, some hours
earlier) had 2.6778 to 2.6952 ms at render scale 2.0, the level of the block with the setting **off**.

Therefore, before any further run: `builds/override.cfg` is put back to the content of section 4.3 (setting
on), and the six commands of the on-block are run a third time (labels `exported_setting_on_again_scale1_warm1`
to `_warm3` and `exported_setting_on_again_scale2_warm1` to `_warm3`; files to `bench_exported/`, the same two
configurations). Reading, fixed now:

- A cost or a saving is attributed to the setting at a render scale only if the off-block lies outside the
  ranges of **both** on-blocks around it (the block before and the block after) on the same side.
- If the off-block lies between the two on-blocks, or overlaps either of them, the difference of section
  14.3 is drift, and the result is "no cost of the setting outside the variation between blocks of the same
  configuration"; the size of that variation is then the resolution of this diagnostic.

### 14.5 The third block (setting on again) and the repeated cold run

`builds/override.cfg` was written back to the content of section 4.3 (the `[application]` section only)
before these runs. One tool block of seven commands, run one after the other; each with exit status 0.

```
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_again_scale1_warm1 --out=results/exported_setting_on_again_scale1_warm1.json
BENCH_RESULT valid=true label=exported_setting_on_again_scale1_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14490 mean_ms=1.3803 median_ms=1.356 p95_ms=1.629 p99_ms=1.833 max_ms=3.013 low1_fps=502.0 hitch33=0 hitch50=0 cpu_ms=0.4604 gpu_ms=0.8265 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_again_scale1_warm1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_again_scale1_warm2 --out=results/exported_setting_on_again_scale1_warm2.json
BENCH_RESULT valid=true label=exported_setting_on_again_scale1_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14331 mean_ms=1.3956 median_ms=1.366 p95_ms=1.66 p99_ms=1.895 max_ms=3.304 low1_fps=468.43 hitch33=0 hitch50=0 cpu_ms=0.4634 gpu_ms=0.8415 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_again_scale1_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_again_scale1_warm3 --out=results/exported_setting_on_again_scale1_warm3.json
BENCH_RESULT valid=true label=exported_setting_on_again_scale1_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14403 mean_ms=1.3887 median_ms=1.358 p95_ms=1.647 p99_ms=1.915 max_ms=3.638 low1_fps=445.21 hitch33=0 hitch50=0 cpu_ms=0.4624 gpu_ms=0.8498 draw_calls=307.0 primitives=58872.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_again_scale1_warm3.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_again_scale2_warm1 --out=results/exported_setting_on_again_scale2_warm1.json
BENCH_RESULT valid=true label=exported_setting_on_again_scale2_warm1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6379 mean_ms=3.1355 median_ms=3.07 p95_ms=3.662 p99_ms=3.915 max_ms=4.469 low1_fps=246.1 hitch33=0 hitch50=0 cpu_ms=0.5087 gpu_ms=2.6866 draw_calls=308.0 primitives=58872.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_again_scale2_warm1.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_again_scale2_warm2 --out=results/exported_setting_on_again_scale2_warm2.json
BENCH_RESULT valid=true label=exported_setting_on_again_scale2_warm2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6396 mean_ms=3.1271 median_ms=3.061 p95_ms=3.639 p99_ms=3.9 max_ms=4.628 low1_fps=247.64 hitch33=0 hitch50=0 cpu_ms=0.5157 gpu_ms=2.6855 draw_calls=307.0 primitives=58872.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_again_scale2_warm2.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --preset=representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=exported_setting_on_again_scale2_warm3 --out=results/exported_setting_on_again_scale2_warm3.json
BENCH_RESULT valid=true label=exported_setting_on_again_scale2_warm3 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6372 mean_ms=3.1388 median_ms=3.063 p95_ms=3.656 p99_ms=3.946 max_ms=4.412 low1_fps=245.36 hitch33=0 hitch50=0 cpu_ms=0.5116 gpu_ms=2.6901 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=<outside-res>/exported_setting_on_again_scale2_warm3.json
$ tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --preset=representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=exported_high_repeat_cold1 --out=results/exported_high_repeat_cold1.json
BENCH_RESULT valid=true label=exported_high_repeat_cold1 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14346 mean_ms=1.3942 median_ms=1.367 p95_ms=1.649 p99_ms=1.885 max_ms=3.345 low1_fps=462.2 hitch33=0 hitch50=0 cpu_ms=0.4637 gpu_ms=0.8598 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165 out=<outside-res>/exported_high_repeat_cold1.json
```

Exported-build runs in all: 35 (2 cold, 33 warm), every one with exit status 0 and `valid=true` at its first
attempt. The 19 result files and three captures of this section are in `builds/results/` and are **not yet
copied** into the evidence folder (next step: section 14.6).

**Reading of point (c) by the rule of section 14.4** (mean render GPU ms of the three runs of each block, in
the order of the runs):

| Render scale | Setting on | Setting off | Setting on again |
|---|---|---|---|
| 1.0 | 0.8092, 0.8186, 0.8239 | 0.8255, 0.8374, 0.8412 | 0.8265, 0.8415, 0.8498 |
| 2.0 (GPU-load proxy) | 2.6331, 2.6518, 2.6660 | 2.6750, 2.6805, 2.6831 | 2.6866, 2.6855, 2.6901 |

At both render scales the block with the setting off lies between the two blocks with the setting on (at
render scale 1.0 it also overlaps the block after it). The difference between the first two blocks is
therefore **drift over time, not the setting**: the render GPU time rose through all eighteen runs by about
0.04 ms at render scale 1.0 and 0.06 ms at render scale 2.0, whatever the setting. **No cost of the setting
is shown outside the variation between blocks of the same configuration**, and that variation (about 0.02 to
0.06 ms of render GPU time over a quarter of an hour) is the resolution of this diagnostic. Whether the
override acted on the picture at all is the question of rule 6 and still open here (the capture comparison
follows in section 14.6).

**Reading of point (b) by rule 7.** The start-up record of `exported_high_repeat_cold1` (read from the file
in `builds/results/`): scene ready after 717 ms, first frame **49.4 ms**, worst warm-up frame 22.3 ms. The
first cold run had a first frame of 2110.9 ms; the warm runs have a median of 45.9 ms. So
**`--clear-shader-cache` does not bring the 2.1 s back** on the exported build: the 2.1 s were a cost of
the first start of the benchmark scene in an exported build (or of something else that happened once), and
a run with the flag is not a cold start in that sense. This matches the editor binary, whose runs with the
flag did not differ from its warm runs either (section 3.1 and table T4).

### 14.6 Copy into the evidence folder and the indexes

`copy_exported_results.gd` now also copies captures and puts the six runs with the setting off into a folder
of their own (rule 8 of section 14.1).

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/builds/results files=7
[... 7 lines "COPIED <file>.json to=bench_exported bytes=<n> identical=true ...", the files of section 4.4 ...]
SOURCE res://builds/results files=31
[... 9 lines for the files of section 8.3, to=bench_exported, identical=true ...]
COPIED exported_high_repeat_cold1.json to=bench_exported bytes=9150 identical=true engine_version=4.8-stable (official) engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 vsync_mode=disabled max_fps=0.0 out=<outside-res>/exported_high_repeat_cold1.json
[... 6 lines "COPIED exported_setting_off_scale<1|2>_warm<1..3>.json to=bench_exported_setting_off ... identical=true ..." ...]
COPIED exported_setting_off_scale1_warm3.png to=captures bytes=1615991 identical=true 
[... 12 lines "COPIED exported_setting_on[_again]_scale<1|2>_warm<1..3>.json to=bench_exported ... identical=true ..." ...]
COPIED exported_setting_on_scale1_warm2.png to=captures bytes=1602151 identical=true 
COPIED exported_setting_on_scale1_warm3.png to=captures bytes=1602069 identical=true 
COPY_EXPORTED_RESULTS files=38 failed=0
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-performance-baseline/bench_exported
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=29 valid=29 invalid=0 unreadable=0 warm_configurations=5 out=res://development/autonomy/evidence/00-performance-baseline/bench_exported/INDEX.md
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-performance-baseline/bench_exported_setting_off
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=6 valid=6 invalid=0 unreadable=0 warm_configurations=2 out=res://development/autonomy/evidence/00-performance-baseline/bench_exported_setting_off/INDEX.md
```

All three with exit status 0; every one of the 38 copied files is `identical=true` (each elided line was
printed in full and said so; every result line names engine `4.8-stable (official)`, build type `release`).
`bench_exported/` now holds 29 result files (2 cold, 27 warm; five warm configurations, the two at density 1
with nine warm runs in three blocks) and replaces the index of section 8.3. `bench_exported_setting_off/`
holds the six runs with the setting off and an index of its own. `captures/` holds the three new captures.

**Not done yet in this section:** the comparison of the three captures (rule 6 of section 14.1), and the run
of `check_runs.gd` over the new files (it still expects 16 files in `bench_exported/` and does not know the
third folder, so it fails until it is extended).

## 15. Check of all 113 runs after the diagnostics

`check_runs.gd` was extended: groups with their own count of warm runs, the four on-blocks and the repeated
cold run in `bench_exported/`, the folder `bench_exported_setting_off/`, the `--capture` argument of an
exported run, the count of exported files in table T1, tables T16 and T17 over the three blocks and both
cold runs, and the new table T18 (the blocks in run order). Its first run found the one thing it had to
find, the old file count in the budgets document:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

FOLDER bench files=78 expected=78 warm_configurations=23
FOLDER bench_exported files=29 expected=29 warm_configurations=5
FOLDER bench_exported_setting_off files=6 expected=6 warm_configurations=2
BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 runs_inside=12/12 limits_breached_by_the_runs_at_render_scale_2=memory.texture_bytes.max,memory.video_bytes.max
DOCUMENT_CHECK budgets table_rows=48 found_unchanged=47
DOCUMENT_CHECK report skipped: the file does not exist yet
PROBLEM row missing in PERFORMANCE_BUDGETS.md: | Godot version and build type, exported build (35 files) | 4.8-stable (official); build t
[...]
RUN_INTEGRITY files=113 editor=78 exported=35 problems=1 log_result_lines=113/113 log_commands=113/113 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_FAILED
```

Exit status 1. In `docs/PERFORMANCE_BUDGETS.md` section 2 the two file counts were corrected (16 to 35
exported files, 94 to 113 files in all); no measured value of that document changed. Second run:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

FOLDER bench files=78 expected=78 warm_configurations=23
FOLDER bench_exported files=29 expected=29 warm_configurations=5
FOLDER bench_exported_setting_off files=6 expected=6 warm_configurations=2
BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 runs_inside=12/12 limits_breached_by_the_runs_at_render_scale_2=memory.texture_bytes.max,memory.video_bytes.max
DOCUMENT_CHECK budgets table_rows=48 found_unchanged=48
DOCUMENT_CHECK report skipped: the file does not exist yet
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:113,hitch50:113
RUN_WINDOW first_scene_ready_utc=2026-12-23T03:48:27 last_scene_ready_utc=2026-12-23T05:17:53
MACHINE cpu_name=Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz cpu_logical_cores=12.0 ram_bytes=34289475584.0 os_name=Windows os_version=10.0.19045 gpu_name=NVIDIA GeForce RTX 3080 Ti gpu_vendor=NVIDIA gpu_api_version=12_0 gpu_driver_name=NVIDIA gpu_driver_version=32.0.16.2147 screen_size=[2560.0, 1440.0] screen_refresh_hz=165.08 display_server=Windows physics_ticks_per_second=60.0
SAFETY_STOP peak_static_bytes=262371944 peak_video_bytes=1167118336 limit_bytes=8589934592
EXPORTED_STATIC_MEMORY highest_static_bytes_in_any_exported_run=0
WORST_FRAME run=density_32_scale1_warm1 max_ms=8.933
RUN_INTEGRITY files=113 editor=78 exported=35 problems=0 log_result_lines=113/113 log_commands=113/113 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0. All 113 result files (78 editor binary, 35 exported build) are complete, valid rendering
measurements with the conditions of their runs and one machine record; no two runs overlapped; each of the
113 commands and each of the 113 `BENCH_RESULT` lines stands exactly once in this log; the budget file and
the budgets document agree with the runs. `tables.md` was written again (T16 with nine warm runs at
density 1, T17 with both cold runs, the new T18). Session 4 ended here on a supervisor message (context
limit). Still open: the comparison of the three captures of section 14 (rule 6), `docs/PERFORMANCE_REPORT.md`,
the updates of the four other documents and the closing checks.

## 16. Session 5 (2026-12-23 SAST): starting state, and the comparison of the three captures

```
$ git rev-parse HEAD
6642d28b538f9547ae8e7031bd4db47acf7cea5e
$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/TECHNICAL_PLAN.md
 M tests/benchmark/test_bench_tools.gd
?? development/autonomy/evidence/00-performance-baseline/
?? development/autonomy/handovers/00-performance-baseline.md
?? docs/PERFORMANCE_BUDGETS.md
?? export_presets.cfg
?? resources/benchmark/budget_phase00_greybox_scene.json
```

Everything of sessions 2 to 4 is on disk. `builds/override.cfg` holds the one setting of section 4.3 (the
benchmark scene as main scene; read back in this session).

### 16.1 Rule 6 of section 14.1 made exact, written before the comparison script was run

Rule 6 compares "only the pixels that are equal in the two captures with the setting on". Before any picture
was opened or compared, one weakness of that rule is noted: GPU particles lie somewhere else in every run, so
a pixel that is equal in the two on-captures can differ in the off-capture only because a particle of the
off-run lies there. The count of rule 6 alone can therefore not tell the setting from the particles. Fixed now:

- **Control.** The same count with the roles of the captures exchanged: pixels equal in the first on-capture
  and the off-capture that differ in the second on-capture, and pixels equal in the second on-capture and the
  off-capture that differ in the first. If the setting changes nothing, the three captures are three runs of
  one configuration and the three counts are of one size.
- **Reading.** "The override acted" only if the count of rule 6 is more than twice the larger of the two
  control counts **and** the difference picture, opened once, shows the differing pixels on surfaces of the
  scenery and not only around the particle trails. A count of zero, or a count of the size of the controls:
  "the diagnostic cannot show that the setting acts on this scene".
- A pixel differs when any of its three colour channels differs (8 bits per channel, no tolerance).
- The script is `capture_diff.gd` in the evidence folder. It reads the three captures and writes one picture,
  `captures/difference_setting_off_against_on.png` (red: equal in both on-captures and different in the
  off-capture; blue: different between the two on-captures; everything else: the first on-capture, darkened).

### 16.2 The comparison

The script was run twice. After the first run one output line was added to it (`RULE6_DIRECTION`: of the
differing pixels, how many are darker and how many brighter with the setting off); nothing else in it
changed. The first run printed exactly the lines below without that one line, with exit status 0. Second run:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/capture_diff.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

CAPTURE exported_setting_on_scale1_warm2.png size=1920x1080 file_bytes=1602151
CAPTURE exported_setting_on_scale1_warm3.png size=1920x1080 file_bytes=1602069
CAPTURE exported_setting_off_scale1_warm3.png size=1920x1080 file_bytes=1615991
PAIRWISE pixels=2073600 differing: on_a/on_b=16741 (0.807 %) on_a/off=311081 (15.002 %) on_b/off=312496 (15.070 %)
PAIRWISE largest channel difference of 255: on_a/on_b=150 on_a/off=185 on_b/off=185
RULE6 equal_in_both_on=2056859 of_those_differing_in_off=296555 (14.418 % of them) largest_channel_difference=185
RULE6_SIZES 1:148312 2-3:52916 4-7:45491 8-15:31638 16-255:18198
RULE6_DIRECTION off_darker_than_on=248774 off_brighter_than_on=47638 channel_sums_equal=143
CONTROL_1 equal_in_on_a_and_off=1762519 of_those_differing_in_on_b=2215 largest_channel_difference=138 sizes: 1:1101 2-3:77 4-7:226 8-15:271 16-255:540
CONTROL_2 equal_in_on_b_and_off=1761104 of_those_differing_in_on_a=800 largest_channel_difference=123 sizes: 1:509 2-3:64 4-7:33 8-15:103 16-255:91
GRID_RULE6 y=0-119: 1123 50 12 275 497 256 1 0 0 37 347 496 358 541 119 0
GRID_RULE6 y=120-239: 140 502 2986 406 455 848 639 4 2 386 316 248 144 41 101 1054
GRID_RULE6 y=240-359: 286 0 2782 1644 3082 1456 1205 856 513 954 753 909 26 121 911 1245
GRID_RULE6 y=360-479: 2758 3173 2637 3979 10644 4671 3079 216 5201 6642 2239 214 1451 2315 2661 2505
GRID_RULE6 y=480-599: 844 0 0 1493 8358 9064 3574 1060 4103 2996 2359 5260 311 11 11 579
GRID_RULE6 y=600-719: 0 0 2759 8899 8161 2201 291 3129 8579 2159 389 1613 8715 2235 25 122
GRID_RULE6 y=720-839: 2784 7197 9254 1074 334 407 100 5386 6866 414 223 381 1537 8244 6108 2066
GRID_RULE6 y=840-959: 9796 7617 645 145 563 123 266 3212 4613 497 19 800 242 524 7393 8734
GRID_RULE6 y=960-1079: 5968 340 12 1017 16 1 474 6326 3656 421 5 47 1211 21 767 5897
GRID_ON_PAIR y=0-119: 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
GRID_ON_PAIR y=120-239: 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
GRID_ON_PAIR y=240-359: 0 0 0 0 0 0 0 0 10 9 0 0 0 0 0 0
GRID_ON_PAIR y=360-479: 0 0 0 0 0 6 20 27 461 431 0 0 0 0 0 0
GRID_ON_PAIR y=480-599: 0 0 0 0 160 1780 45 6 191 164 13 1 0 0 0 0
GRID_ON_PAIR y=600-719: 0 0 0 2 870 421 15 472 422 14 0 21 50 0 0 0
GRID_ON_PAIR y=720-839: 0 0 0 0 0 50 1 1671 1753 2 16 0 54 19 0 0
GRID_ON_PAIR y=840-959: 0 0 0 0 2 24 0 1193 2179 17 8 0 0 1 0 0
GRID_ON_PAIR y=960-1079: 0 0 0 40 0 2 16 2784 1252 0 4 0 0 0 42 0
PICTURE difference_setting_off_against_on.png saved=yes
CAPTURE_DIFF rule6=296555 larger_control=2215 factor_required=2 count_condition=met (the picture decides where the pixels lie)
```

Exit status 0. Each `GRID` line is one row of cells of 120x120 pixels, top of the picture first, sixteen cells
from left to right.

The four pictures were then opened once each (the three captures and the difference picture):

- The three captures are 1920x1080 and show the same moment of the corridor with all seven layers. The two
  on-captures look alike down to the particle squares; the off-capture has some particle squares in other
  places. No difference of the shading can be seen by eye at this size.
- The difference picture shows the red pixels (equal in both on-captures, different with the setting off) as
  bands **on the scenery**: along the inner faces of both lane barriers over their whole length, along the
  foot of the facades where wall and ground meet, at the window bands and edges of the facade shells, on one
  side of the tree crowns, on the spectator figures and under the ramp block. They also form a halo around
  each particle trail. The blue pixels (different between the two on-captures) lie on the particle squares,
  most of them in the middle of the picture, as the `GRID_ON_PAIR` lines say (zero in the two top rows, in the
  three leftmost columns and in the rightmost column). A few hundred of the 16,741 lie in cells without a
  particle trail (for example 40 and 42 pixels in two cells of the bottom row); the picture shows them as
  small marks on the road away from the racers. The harness freezes the scenario at 6.0 s before a capture
  (`scripts/benchmark/benchmark.gd`, `_capture`), so why two captures differ there is not known; it was not
  examined further, and the control counts of section 16.1 include it.

**Result of rule 6, by the reading of section 16.1: the override acted.** The count condition is met
(296,555 pixels against a larger control of 2,215: a factor of 134, where 2 was required), and the picture
shows the pixels on surfaces of the scenery, in the creases and contact areas where an occlusion term works,
not only around the particles. In numbers: the two on-captures differ in 0.807 % of their pixels, the
off-capture differs from either of them in 15.0 %; of the 296,555 pixels, 148,312 differ by one step of 255,
98,407 by two to seven steps and 49,836 by eight or more (this class also holds the particles of the
off-run); 248,774 are darker with the setting off and 47,638 brighter.

**Point (c) of section 14.1 is therefore closed as far as this diagnostic reaches:** the project setting
`rendering/lights_and_shadows/multi_bounce_occlusion/enabled=true` changes the picture of this scene (about
one pixel in seven, most of them by one to seven steps of 255, mostly brighter with the setting on), and
`override.cfg` beside the executable does switch it. Its cost in this scene on the `high` profile is not
distinguishable from the variation between blocks of the same configuration (section 14.5: the off-block lies
between the two on-blocks at both render scales; that variation is about 0.02 to 0.06 ms of mean render GPU
time). What stays unverified: the cost on other profiles, in the editor binary and in a scene with production
materials.

## 17. The documents against the tables, and the closing checks

After section 16 the remaining documents were written: `docs/PERFORMANCE_REPORT.md` (entry 1) and the updates
of `docs/KNOWN_ISSUES.md`, `docs/BENCHMARKING.md`, `docs/TECHNICAL_PLAN.md` (A-042 to A-045, TD-027) and
`docs/DEVELOPMENT_STATUS.md`.

### 17.1 The check script directly after the report was written

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

FOLDER bench files=78 expected=78 warm_configurations=23
FOLDER bench_exported files=29 expected=29 warm_configurations=5
FOLDER bench_exported_setting_off files=6 expected=6 warm_configurations=2
BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 runs_inside=12/12 limits_breached_by_the_runs_at_render_scale_2=memory.texture_bytes.max,memory.video_bytes.max
DOCUMENT_CHECK budgets table_rows=48 found_unchanged=48
DOCUMENT_CHECK report table_rows=172 found_unchanged=172
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:113,hitch50:113
RUN_WINDOW first_scene_ready_utc=2026-12-23T03:48:27 last_scene_ready_utc=2026-12-23T05:17:53
MACHINE cpu_name=Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz cpu_logical_cores=12.0 ram_bytes=34289475584.0 os_name=Windows os_version=10.0.19045 gpu_name=NVIDIA GeForce RTX 3080 Ti gpu_vendor=NVIDIA gpu_api_version=12_0 gpu_driver_name=NVIDIA gpu_driver_version=32.0.16.2147 screen_size=[2560.0, 1440.0] screen_refresh_hz=165.08 display_server=Windows physics_ticks_per_second=60.0
SAFETY_STOP peak_static_bytes=262371944 peak_video_bytes=1167118336 limit_bytes=8589934592
EXPORTED_STATIC_MEMORY highest_static_bytes_in_any_exported_run=0
WORST_FRAME run=density_32_scale1_warm1 max_ms=8.933
RUN_INTEGRITY files=113 editor=78 exported=35 problems=0 log_result_lines=113/113 log_commands=113/113 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0. All 172 rows of tables T1 to T18 stand unchanged in the report at the first attempt, and the 48
rows of the budgets document still do. After this run the prose of the report was corrected in a few places
(no table row was touched) and the four other documents were updated; the final run of the script is one of
the closing checks below.

### 17.2 Closing checks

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

Exit status 0, with all documents of this task in place (the terminal colour codes are left out). No
`Parse Error:` and no `SCRIPT ERROR:` line.

Session 5 ended here on a supervisor message (context limit), before `tools/dev/run_tests`, the final run of
`check_runs.gd`, `git diff HEAD -- project.godot` and `git status --short` were run. Session 6 ran them
(section 17.3), added one guard test (17.4), corrected a few lines of the documents (17.5) and ran the closing
checks again on the final tree (17.6).

### 17.3 Session 6 (2026-12-23 SAST): the tree as session 5 left it

All commands of this section were run before any file was changed in session 6.

```
$ git rev-parse HEAD
6642d28b538f9547ae8e7031bd4db47acf7cea5e
$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/BENCHMARKING.md
 M docs/DEVELOPMENT_STATUS.md
 M docs/KNOWN_ISSUES.md
 M docs/TECHNICAL_PLAN.md
 M tests/benchmark/test_bench_tools.gd
?? development/autonomy/evidence/00-performance-baseline/
?? development/autonomy/handovers/00-performance-baseline.md
?? docs/PERFORMANCE_BUDGETS.md
?? docs/PERFORMANCE_REPORT.md
?? export_presets.cfg
?? resources/benchmark/budget_phase00_greybox_scene.json
$ git diff HEAD -- project.godot
```

`git diff HEAD -- project.godot` printed nothing (exit status 0): `project.godot` is the committed file.
`tools/dev/import` ended with exit status 0 and the same output as in section 17.2 (not quoted again).

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=2171 since_engine_start_msec=2351
TESTS_INFO passed=139 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=13 tests=139 failed=0
```

Exit status 0.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

FOLDER bench files=78 expected=78 warm_configurations=23
FOLDER bench_exported files=29 expected=29 warm_configurations=5
FOLDER bench_exported_setting_off files=6 expected=6 warm_configurations=2
BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 runs_inside=12/12 limits_breached_by_the_runs_at_render_scale_2=memory.texture_bytes.max,memory.video_bytes.max
DOCUMENT_CHECK budgets table_rows=48 found_unchanged=48
DOCUMENT_CHECK report table_rows=172 found_unchanged=172
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:113,hitch50:113
RUN_WINDOW first_scene_ready_utc=2026-12-23T03:48:27 last_scene_ready_utc=2026-12-23T05:17:53
MACHINE cpu_name=Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz cpu_logical_cores=12.0 ram_bytes=34289475584.0 os_name=Windows os_version=10.0.19045 gpu_name=NVIDIA GeForce RTX 3080 Ti gpu_vendor=NVIDIA gpu_api_version=12_0 gpu_driver_name=NVIDIA gpu_driver_version=32.0.16.2147 screen_size=[2560.0, 1440.0] screen_refresh_hz=165.08 display_server=Windows physics_ticks_per_second=60.0
SAFETY_STOP peak_static_bytes=262371944 peak_video_bytes=1167118336 limit_bytes=8589934592
EXPORTED_STATIC_MEMORY highest_static_bytes_in_any_exported_run=0
WORST_FRAME run=density_32_scale1_warm1 max_ms=8.933
RUN_INTEGRITY files=113 editor=78 exported=35 problems=0 log_result_lines=113/113 log_commands=113/113 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0. The tree of session 5 passes every closing check.

Then the deliverables were read once more against the acceptance criteria of the task: the two performance
documents in full, `export_presets.cfg`, the budget file, `bench/INDEX.md`, `docs/KNOWN_ISSUES.md`, the rows
A-041 to A-045 and TD-027 of `docs/TECHNICAL_PLAN.md`, section 12 of `docs/BENCHMARKING.md` and the task-log
row of `docs/DEVELOPMENT_STATUS.md`. The quotation of 09 in `docs/PERFORMANCE_BUDGETS.md` section 1 was
compared with the design pack (identical), and the three medians that report section 4.3 takes from
`docs/RENDERER_DECISION.md` were found there. A search of the evidence folder, of `docs/` and of the text files
in `builds/` for drive paths, user folders, a user name, an e-mail address and names of environment variables
found nothing. `builds/override.cfg` holds the main-scene setting of section 4.3 and nothing else. Two things
were found and are dealt with below: `export_presets.cfg` had no test (17.4), and the test counts of
`docs/BENCHMARKING.md` section 8 were stale since the budget-file test of section 10 (17.5).

### 17.4 A guard test for the export preset

`export_presets.cfg` is committed to a public repository, and the editor writes the file again when somebody
exports from its window (an export path, for instance). The acceptance criteria of this task name three
properties of the file (a preset named exactly `Windows Desktop`, no credentials, no absolute path); until now
they were checked by reading. New suite `tests/benchmark/test_bench_export.gd` with three tests: the preset
name exists exactly once, with the platform `Windows Desktop` and an export path that is empty or lies in
`builds/`; no text value of the file is an absolute path, names a user folder or holds an e-mail address, and
no key that names a credential has a value; the check itself finds each kind in control texts and accepts ten
clean ones. A failure message names the section, the key and the kind of text, never the text. No test exports
or starts anything.

Engine API used, checked against `.godot/engine_docs/doc/classes/`: `ConfigFile.load`, `get_sections`,
`get_section_keys`, `get_value` (with a default), `has_section`; `RegEx.create_from_string`, `RegEx.search`;
`String.begins_with`, `to_lower`, `contains`. The reference has no descriptions (KI-025), so the behaviour that
the suite relies on (no match gives `null`; a missing key gives the default) is shown by its third test and by
the control below.

`tools/dev/import` after the file was added: exit status 0, the same output as in section 17.2; it wrote
`tests/benchmark/test_bench_export.gd.uid`.

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=2212 since_engine_start_msec=2392
TESTS_INFO passed=142 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=14 tests=142 failed=0
```

Exit status 0. The hygiene suite loads the new file too (typing rule, tabs, 100 columns).

**Control.** Two lines of `export_presets.cfg` were changed by hand for one run: `export_path=""` became
`export_path="D:/private/fourward.exe"` (a made-up path), and the line `codesign/password="control"` was added
after `codesign/enable=false`.

```
$ tools/dev/run_tests -- --filter=test_bench_export
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_FAIL res://tests/benchmark/test_bench_export.gd::test_the_preset_that_the_documented_commands_name_exists_once -- its export path is empty or lies in the git-ignored folder builds/
TEST_FAIL res://tests/benchmark/test_bench_export.gd::test_the_presets_hold_no_private_text_and_no_credential -- [preset.0] export_path: expected <[]> (PackedStringArray) but got <["an absolute path"]> (PackedStringArray)
TEST_FAIL_MORE res://tests/benchmark/test_bench_export.gd::test_the_presets_hold_no_private_text_and_no_credential -- [preset.0.options] codesign/password is a credential and stays empty
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=2 skipped=0
TESTS_DURATION run_msec=538 since_engine_start_msec=718
TESTS_INFO passed=1 skipped=0 engine_warnings=0 filter=test_bench_export
TESTS_SUMMARY suites=1 tests=3 failed=2
```

Exit status 1, as intended: both findings are reported with their place and kind, and the made-up path is not
printed. The two changes were then taken back. The file was read at the start of session 6 and again after
the control: the same 34 lines (`export_path=""`, no `codesign/password` line). Nothing was exported while the
control values stood in the file.

```
$ tools/dev/run_tests -- --filter=test_bench_export
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TESTS_DURATION run_msec=528 since_engine_start_msec=707
TESTS_INFO passed=3 skipped=0 engine_warnings=0 filter=test_bench_export
TESTS_SUMMARY suites=1 tests=3 failed=0
```

Exit status 0.

### 17.5 Corrections of the documents in session 6

No measured value and no table row of the two performance documents was changed (the script of 17.6 checks
the rows again).

- `docs/BENCHMARKING.md` section 8: the test counts. It said 68 tests in five suites and 12 tests in
  `test_bench_tools.gd`; since the budget-file test of section 10 that suite has 13, and with the new suite the
  folder holds 72 tests in six suites (10 + 17 + 3 + 16 + 13 + 13, the `TEST_SUITE` lines above). The table has
  a row for the new suite; section 14 says "six suites"; step 1 of the procedure in section 12 names the suite
  and says that a fresh checkout has no `builds/.gdignore` (the folder is git-ignored).
- `docs/TECHNICAL_PLAN.md`, TD-027, item 1 of the decision: the suite that keeps the item true.
- `docs/PERFORMANCE_REPORT.md` section 1: the list of this task's uncommitted files is now exact about what
  the tree held while the runs were made and what was written after the last run. Section 11.1: the suite and
  its control.
- `docs/DEVELOPMENT_STATUS.md`: the task-log row of this task (the suite, its command, `suites=14 tests=142`);
  the summary cell of the game content (what this task added); the environment row of processor and memory
  (the 113 result files record the same values as the planning probe).

### 17.6 Closing checks on the final tree

Run after the last change of any file other than this log and the handover of the task, each command as a
call of its own, in this order.

`tools/dev/import`: exit status 0, the same output as in section 17.2 (two blocks, both ending with
`[ DONE ]`; no `Parse Error:` and no `SCRIPT ERROR:` line).

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=2180 since_engine_start_msec=2356
TESTS_INFO passed=142 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=14 tests=142 failed=0
```

Exit status 0.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

FOLDER bench files=78 expected=78 warm_configurations=23
FOLDER bench_exported files=29 expected=29 warm_configurations=5
FOLDER bench_exported_setting_off files=6 expected=6 warm_configurations=2
BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 runs_inside=12/12 limits_breached_by_the_runs_at_render_scale_2=memory.texture_bytes.max,memory.video_bytes.max
DOCUMENT_CHECK budgets table_rows=48 found_unchanged=48
DOCUMENT_CHECK report table_rows=172 found_unchanged=172
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:113,hitch50:113
RUN_WINDOW first_scene_ready_utc=2026-12-23T03:48:27 last_scene_ready_utc=2026-12-23T05:17:53
MACHINE cpu_name=Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz cpu_logical_cores=12.0 ram_bytes=34289475584.0 os_name=Windows os_version=10.0.19045 gpu_name=NVIDIA GeForce RTX 3080 Ti gpu_vendor=NVIDIA gpu_api_version=12_0 gpu_driver_name=NVIDIA gpu_driver_version=32.0.16.2147 screen_size=[2560.0, 1440.0] screen_refresh_hz=165.08 display_server=Windows physics_ticks_per_second=60.0
SAFETY_STOP peak_static_bytes=262371944 peak_video_bytes=1167118336 limit_bytes=8589934592
EXPORTED_STATIC_MEMORY highest_static_bytes_in_any_exported_run=0
WORST_FRAME run=density_32_scale1_warm1 max_ms=8.933
RUN_INTEGRITY files=113 editor=78 exported=35 problems=0 log_result_lines=113/113 log_commands=113/113 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0
CHECK_RUNS_OK
```

Exit status 0. After the corrections of 17.5 all 48 table rows of the budgets document and all 172 of the
report still stand unchanged, the 17 limits of the budget file equal the values of the runs, and each of the
113 commands and 113 `BENCH_RESULT` lines stands exactly once in this log (the log as it stood before this
section was added; this section adds no run command and no result line).

```
$ git diff HEAD -- project.godot
$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/BENCHMARKING.md
 M docs/DEVELOPMENT_STATUS.md
 M docs/KNOWN_ISSUES.md
 M docs/TECHNICAL_PLAN.md
 M tests/benchmark/test_bench_tools.gd
?? development/autonomy/evidence/00-performance-baseline/
?? development/autonomy/handovers/00-performance-baseline.md
?? docs/PERFORMANCE_BUDGETS.md
?? docs/PERFORMANCE_REPORT.md
?? export_presets.cfg
?? resources/benchmark/budget_phase00_greybox_scene.json
?? tests/benchmark/test_bench_export.gd
?? tests/benchmark/test_bench_export.gd.uid
```

`git diff HEAD -- project.godot` printed nothing (exit status 0): the export and every run left
`project.godot` as committed. The first three modified files are the supervisor's own ledgers; every other
path is inside the write scope of the task. `builds/` does not appear because it is git-ignored. The evidence
folder holds no `*.import` and no `*.uid` file (`development/` carries a `.gdignore`).

What was not done, stated once more: the wrapper `tools/dev/export` was not run (its call was denied in
session 4, section 14.2, and was not tried again); the exported build ran five configurations and one
diagnostic, not the whole protocol; no lower-spec or midrange machine exists; no profiler was used. The log
ends here.
