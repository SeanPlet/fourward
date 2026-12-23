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

The 13 runs above were started by two tool blocks (the first cold run alone, then twelve commands in one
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

<!-- LOG-CONTINUES -->
