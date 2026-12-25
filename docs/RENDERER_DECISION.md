# Renderer decision (Phase 00)

Task `00-renderer-selection`, 2026-12-23. Measurements of 2026-12-22 (the 48 runs of the protocol from 22:58
to 23:25 UTC, the two diagnostics of section 6 until 23:42 UTC), capability probe of 2026-12-23. This document
applies the protocol **TD-017** of `docs/TECHNICAL_PLAN.md` unchanged and is linked from the register entry
**TD-026**.

**Decision: the incumbent stays. The project keeps Forward+ on D3D12, and `project.godot` is not changed.**

In short:

- All four configurations ran all three conditions; all 48 runs are valid.
- **Mobile on D3D12 met the four measured conditions of the protocol** (a material advantage under the GPU-load
  proxy, condition C: 2.587 ms against 3.833 ms p99). It does **not** meet the fifth condition, the capability
  condition: the bake of lightmaps was exercised on no configuration (no script method and no command-line
  option starts one) and is marked unverified, and the fade of visibility ranges is shown not to work on
  Mobile. By the protocol a capability marked unverified blocks replacement.
- Forward+ on Vulkan led the incumbent in every condition, never by 0.83 ms. Compatibility on OpenGL is behind
  the incumbent by a material margin in conditions A and B.
- Every candidate led the incumbent in at least one condition, so **Phase 01 repeats the comparison for all
  four configurations** on its representative corridor (section 12).

**Scope of every statement in this document:** the greybox benchmark corridor, the reference PC, the editor
binary. The frame times of a greybox corridor on a GPU far above midrange are small; nothing here shows that
the game meets, or will meet, any performance target (TD-017 item 11; `docs/BENCHMARKING.md` section 11).

## 1. Configurations and exact commands

| Short name | Rendering method and driver | File prefix | Role |
|---|---|---|---|
| Forward+ on D3D12 | `forward_plus` / `d3d12` | `forward_plus_d3d12` | Incumbent: the existing project configuration |
| Mobile on D3D12 | `mobile` / `d3d12` | `mobile_d3d12` | Candidate |
| Forward+ on Vulkan | `forward_plus` / `vulkan` | `forward_plus_vulkan` | Candidate |
| Compatibility on OpenGL | `gl_compatibility` / `opengl3` | `compatibility_opengl` | Candidate |

All four were started by command-line override alone; `project.godot` was never edited. The command forms are
those of the task definition and of plan section 2.4:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>
tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- <args>
tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>
tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>
```

`<args>` of a warm run, with `<condition args>` being `--preset=representative` (A), `--preset=heavy` (B) or
`--preset=heavy --render-scale=2.0` (C):

```
<condition args> --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=<name> --out=res://development/autonomy/evidence/00-renderer-selection/bench/<name>.json
```

A cold run has the engine flag `--clear-shader-cache` directly before the `--` and `--run-kind=cold`. The third
warm run of condition A also has
`--capture=res://development/autonomy/evidence/00-renderer-selection/captures/<candidate>.png`. `<name>` is
`<file prefix>_<a_representative|b_heavy|c_heavy_scale2>_<cold1|warm1|warm2|warm3>`. Every one of the 48
commands is quoted in full, with its `BENCH_RESULT` line, in
`development/autonomy/evidence/00-renderer-selection/COMMANDS.md` section 3.

Engine banner of each configuration (from the runs):

| Configuration | Banner line |
|---|---|
| Forward+ on D3D12 | `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti` |
| Mobile on D3D12 | `D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti` |
| Forward+ on Vulkan | `Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti` |
| Compatibility on OpenGL | `OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti` |

## 2. Reference PC and engine build

Read from the `context` record of the result files (the same in all 48):

| Item | Value |
|---|---|
| CPU | Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores |
| RAM | 34,289,475,584 bytes (31.9 GiB) |
| GPU | NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147 |
| OS | Windows 10.0.19045 |
| Display | 2560x1440 at 165.08 Hz; the runs are windowed at 1920x1080 |
| Engine | Godot 4.8-stable (steam), banner `v4.8.stable.steam.6b1d9928d` |
| Build type | The editor binary: `is_editor_build` true, `is_debug_build` true, `engine_build_type` "debug". **No exported build was measured** |
| Physics ticks | 60 per second |

This PC is the reference PC of TD-015. Its GPU is far above midrange and its CPU is a 2017 six-core part; there
is no second machine, so no midrange and no lower-spec measurement exists (KI-003, KI-004).

## 3. What was measured

- **Scene:** the greybox stress corridor of the benchmark harness (`docs/BENCHMARKING.md` section 7): seven
  layers `track,facades,crowd,skyline,train,racers,fx`, density 1.0, seed 20261222. Composition hash
  `d95c160cd165` for the preset `representative` and `d3e12cf57f9d` for `heavy`, identical on all four
  configurations.
- **Conditions (TD-017 item 2):** (A) `--preset=representative`; (B) `--preset=heavy`; (C) `--preset=heavy
  --render-scale=2.0`. **Condition C is a labelled GPU-load proxy**: the 3D buffers are rendered at 3840x2160
  (`context.render_3d_size` in all 16 files of C, `render_scale.applied` 2.0) and shown in the 1920x1080
  window. It is not a measurement on lower-spec hardware and not a test on a 3840x2160 display.
- **Every run:** root viewport 1920x1080, windowed, VSync off, no frame cap, `--quality=high`, 5 s of warm-up
  after the first frame, 20 s measured. One cold and three warm runs per configuration and condition: 48 runs,
  each its own process, none overlapping another (`COMMANDS.md` sections 2 and 4.2).
- **Order:** condition A for the four configurations, then B, then C; inside a block `cold1`, `warm1`,
  `warm2`, `warm3`. First scene ready 2026-12-22T22:58:46 UTC, last 23:24:51 UTC.
- **Disturbances:** none seen. The worker started nothing else during the runs; every run kept the window
  focus from start to end, and no run had a frame over 33 ms inside its measured interval (the first frame and
  the warm-up lie before it and are reported in section 5). What else ran on the machine cannot be seen by a
  worker. Two warm runs are slower than their neighbours without a visible cause; they are kept and counted
  (section 4.4).
- **Files:** `development/autonomy/evidence/00-renderer-selection/bench/` holds the 48 result files;
  `bench/INDEX.md` (written by the index tool) lists each with renderer, driver, preset, render scale, run
  kind, validity and headline numbers; `bench/RUN_NOTES.md` carries the labels (no failed, invalid or repeated
  run; the two slower runs). **Every number in the tables of sections 4, 5, 6.1 and 10 is computed from these
  48 files** by `check_runs.gd` in the evidence folder, which writes `decision_tables.md`; the tables below are
  copied from that file line by line, and the script fails if a row of this document differs. The two tables
  of sections 6.2 and 6.3 are diagnostics outside the protocol; they have their own sources, named there, and
  no part of the protocol's test uses them.
- **The `high` profile is provisional** (`docs/BENCHMARKING.md` section 6): MSAA 4x, debanding, SSAO, glow, a
  directional shadow with four splits to 150 m on a 4096 atlas. It is a placeholder of the harness, not the
  game's graphics preset.

## 4. Warm runs

Each cell is `median (min–max)` of the three warm runs; the median is taken by nearest rank, so it is a
measured value. Video memory is the mean of `memory.video_bytes` divided by 1048576.

### 4.1 Condition A: `--preset=representative`

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1.4230 (1.4207–1.4270) | 1.683 (1.681–1.686) | 1.978 (1.953–1.998) | 457.57 (445.39–457.96) | 0.5034 (0.5028–0.5036) | 0.8228 (0.8176–0.8240) | 308 (308–308) | 360.1 (360.1–360.1) | 3 |
| Mobile on D3D12 | 1.3495 (1.3094–1.3622) | 1.604 (1.563–1.616) | 1.840 (1.779–1.959) | 471.13 (445.00–489.43) | 0.4805 (0.4752–0.5211) | 0.3641 (0.3544–0.3692) | 593 (593–593) | 221.0 (221.0–221.0) | 3 |
| Forward+ on Vulkan | 1.0844 (1.0739–1.0990) | 1.386 (1.365–1.415) | 1.565 (1.560–1.613) | 598.27 (560.94–602.00) | 0.4761 (0.4751–0.4776) | 0.8518 (0.8408–0.8591) | 308 (308–308) | 346.3 (346.3–346.3) | 3 |
| Compatibility on OpenGL | 1.9410 (1.9362–1.9461) | 2.277 (2.259–2.285) | 2.907 (2.723–2.947) | 300.50 (291.38–319.18) | 1.5920 (1.5886–1.5981) | 0.6448 (0.6434–0.6471) | 683 (683–683) | 105.8 (105.8–105.8) | 3 |

### 4.2 Condition B: `--preset=heavy`

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1.4894 (1.4871–1.5522) | 1.742 (1.725–1.858) | 1.990 (1.914–2.315) | 413.97 (386.35–482.24) | 0.5419 (0.5375–0.5803) | 0.8543 (0.8525–0.8642) | 361 (361–361) | 360.1 (360.1–360.1) | 3 |
| Mobile on D3D12 | 1.6941 (1.6552–1.7514) | 2.002 (1.967–2.048) | 2.179 (2.149–2.611) | 416.37 (344.09–423.01) | 0.6160 (0.6119–0.6943) | 0.4609 (0.4502–0.4722) | 957 (957–957) | 221.0 (221.0–221.0) | 3 |
| Forward+ on Vulkan | 1.1242 (1.0958–1.1435) | 1.402 (1.356–1.462) | 1.605 (1.530–1.713) | 571.50 (549.69–605.89) | 0.5366 (0.5301–0.5671) | 0.8730 (0.8629–0.8864) | 361 (361–361) | 346.3 (346.3–346.3) | 3 |
| Compatibility on OpenGL | 2.3232 (2.3216–2.3261) | 2.694 (2.677–2.703) | 3.529 (3.474–3.582) | 254.08 (253.15–255.21) | 1.9627 (1.9598–1.9636) | 0.6910 (0.6909–0.6935) | 1084 (1084–1084) | 105.8 (105.8–105.8) | 3 |

### 4.3 Condition C: `--preset=heavy --render-scale=2.0` (GPU-load proxy)

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 3.0833 (3.0711–3.1005) | 3.581 (3.569–3.606) | 3.833 (3.822–3.853) | 253.32 (253.03–253.50) | 0.6015 (0.5975–0.6044) | 2.7185 (2.7143–2.7243) | 361 (361–361) | 1112.1 (1112.1–1112.1) | 3 |
| Mobile on D3D12 | 1.7976 (1.7541–1.8063) | 2.137 (2.073–2.143) | 2.587 (2.306–2.736) | 343.36 (332.12–357.12) | 0.6848 (0.6210–0.6849) | 1.1761 (1.1734–1.1806) | 957 (957–957) | 625.7 (625.7–625.7) | 3 |
| Forward+ on Vulkan | 3.0785 (3.0611–3.0937) | 3.563 (3.550–3.577) | 3.793 (3.766–3.815) | 236.93 (235.63–239.24) | 0.6178 (0.6010–0.6185) | 2.8282 (2.8158–2.8366) | 361 (361–361) | 1095.6 (1095.6–1095.6) | 3 |
| Compatibility on OpenGL | 2.3241 (2.3070–2.3623) | 2.734 (2.677–2.798) | 3.255 (3.166–3.585) | 270.86 (252.56–279.83) | 1.9622 (1.9343–1.9799) | 1.4190 (1.4160–1.4432) | 1084 (1084–1084) | 351.0 (351.0–351.0) | 3 |

### 4.4 Reading of the warm runs

- **At render scale 1.0 (A and B) the measured GPU render time is 0.36 to 0.87 ms** beside mean frame times
  of 1.08 to 2.32 ms: 0.82 to 0.87 ms beside 1.08 to 1.49 ms on the two Forward+ configurations (more than
  half of the mean frame time), and 0.36 to 0.69 ms beside 1.35 to 2.32 ms on Mobile and Compatibility (a
  third or less). In condition C the two Forward+ configurations spend 2.72 and 2.83 ms of GPU time in a mean
  frame of 3.08 ms; Mobile spends 1.18 ms in 1.80 ms. CPU and GPU time overlap and are not added together
  (09).
- **The same composition is counted as a different number of draw calls by each method:** 308 and 361 on
  Forward+ (A and B), 593 and 957 on Mobile, 683 and 1084 on Compatibility. Render CPU time in A and B: 0.48
  to 0.62 ms on the two Forward+ configurations and on Mobile, 1.59 and 1.96 ms on Compatibility.
- **Forward+ on Vulkan is ahead of Forward+ on D3D12 at render scale 1.0** by 0.413 ms (A) and 0.385 ms (B) in
  p99 and by 0.34 and 0.37 ms in the mean frame time, with equal draw calls and a GPU time within 0.03 ms; in
  C the two are 0.040 ms apart.
- **Mobile on D3D12** is level with the incumbent in A (0.138 ms ahead, ranges overlapping), 0.189 ms behind in
  B and **1.246 ms ahead in C**, where its GPU time is 1.18 ms against 2.72 ms. Section 6 shows which work the
  difference consists of.
- **Compatibility on OpenGL** is the slowest at render scale 1.0 (p99 2.907 and 3.529 ms) and second in C
  (3.255 ms, behind Mobile). Its mean frame time is the same in B and C (2.3232 and 2.3241 ms), and so is its
  render CPU time (1.9627 and 1.9622 ms), while its GPU time doubles (0.6910 to 1.4190 ms).
- **Two warm runs are slower than their neighbours and are kept inside the aggregates:**
  `forward_plus_d3d12_b_heavy_warm2` (p99 2.315 ms; neighbours 1.914 and 1.990) and
  `mobile_d3d12_b_heavy_warm1` (p99 2.611 ms; neighbours 2.179 and 2.149). Nothing was printed that explains
  them, the window had the focus, and no measured frame was longer than 33 ms. `docs/BENCHMARKING.md` section
  5.5 rules that "No run is dropped as an outlier", so both count. They widen the two ranges of condition B,
  which is why those ranges overlap. The outcome does not rest on them: the largest distance between any warm
  run of Mobile and any warm run of the incumbent in B is 2.611 - 1.914 = 0.697 ms, below 0.83 ms.
- Video memory is the value that the engine reports, with render targets and the engine's own textures only:
  the corridor has no texture (`docs/BENCHMARKING.md` section 11).

## 5. Cold runs

A cold run is the first run of its block, started with `--clear-shader-cache`. It is cold for the engine's
shader cache only: the cache of the GPU driver cannot be cleared by a worker (`docs/BENCHMARKING.md` section
5.3). Cold runs are never aggregated.

| Condition | Candidate | Scene ready ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measurement: cold / warm median | Compilations inside the measurement: cold | Cold p99 ms | Cold max ms | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|
| A | Forward+ on D3D12 (incumbent) | 849 / 820 | 48.9 / 46.6 | 32.1 / 32.0 | 37 / 37 | 0 | 1.927 | 3.209 | 0 |
| A | Mobile on D3D12 | 805 / 720 | 42.2 / 40.8 | 27.2 / 31.2 | 29 / 29 | 0 | 1.854 | 3.000 | 0 |
| A | Forward+ on Vulkan | 1343 / 869 | 41.4 / 41.0 | 5.8 / 5.8 | 37 / 37 | 0 | 1.557 | 2.425 | 0 |
| A | Compatibility on OpenGL | 849 / 833 | 112.0 / 64.7 | 28.5 / 15.7 | 0 / 0 | 0 | 2.874 | 4.097 | 0 |
| B | Forward+ on D3D12 (incumbent) | 836 / 826 | 52.7 / 53.4 | 25.8 / 32.4 | 37 / 37 | 0 | 1.950 | 3.048 | 0 |
| B | Mobile on D3D12 | 746 / 747 | 45.8 / 44.8 | 28.8 / 23.5 | 29 / 29 | 0 | 2.210 | 3.640 | 0 |
| B | Forward+ on Vulkan | 881 / 908 | 48.1 / 49.7 | 7.8 / 7.1 | 37 / 37 | 0 | 1.559 | 2.615 | 0 |
| B | Compatibility on OpenGL | 836 / 843 | 61.8 / 65.9 | 16.0 / 14.9 | 0 / 0 | 0 | 3.511 | 4.662 | 0 |
| C | Forward+ on D3D12 (incumbent) | 895 / 857 | 86.0 / 84.0 | 27.5 / 33.2 | 37 / 37 | 0 | 3.804 | 5.852 | 0 |
| C | Mobile on D3D12 | 732 / 725 | 59.2 / 59.6 | 29.1 / 33.6 | 29 / 29 | 0 | 2.269 | 3.900 | 0 |
| C | Forward+ on Vulkan | 916 / 940 | 73.9 / 70.3 | 9.3 / 9.1 | 37 / 37 | 0 | 3.721 | 5.820 | 0 |
| C | Compatibility on OpenGL | 817 / 833 | 70.6 / 73.5 | 15.2 / 15.4 | 0 / 0 | 0 | 3.651 | 5.347 | 0 |

Observations:

- **Start-up.** The warm medians of the time to a ready scene are 720 to 940 ms. A cold start was longer by a
  clear margin in two blocks only, both in condition A, the first block of each configuration: Forward+ on
  Vulkan (1343 ms against 869 ms) and Mobile on D3D12 (805 against 720 ms). In B and C the cold value and the
  warm median are within 40 ms of each other.
- **First frames.** On the two Forward+ configurations and on Mobile the first frame took 40.8 to 86.0 ms
  (cold values and warm medians), and more in C than in A and B. On Compatibility the first cold run had a
  first frame of 112.0 ms against a warm median of 64.7 ms, and a worst warm-up frame of 28.5 ms against
  15.7 ms.
- **The warm-up contains a long frame on D3D12, cold and warm alike:** the worst warm-up frame (cold values
  and warm medians) is 23.5 to 33.6 ms on the two D3D12 configurations, 5.8 to 9.3 ms on Vulkan and 14.9 to
  16.0 ms on Compatibility (28.5 ms in its first cold run). It lies before the measured interval and enters
  no frame-time statistic.
- **Pipeline compilations.** The engine counted 37 compilations before the measurement on Forward+ and 29 on
  Mobile, **the same number in cold and in warm runs**: clearing the engine's shader cache did not change the
  count. On Compatibility the monitors read 0 (`docs/BENCHMARKING.md` section 11). No run, cold or warm,
  compiled a pipeline inside the measured interval.
- **Inside the measured interval a cold run is not slower than the warm runs:** every cold p99 lies inside or
  below the range of its warm runs, except Compatibility in C (3.651 ms against a warm range of 3.166 to
  3.585 ms). No cold run had a frame over 33 ms inside the measured interval; the longest measured frame of
  any cold run is 5.852 ms.
- What this does not show: the corridor is loaded whole and repeats, so first-use compilation and loading
  stalls during a race are not exercised (`docs/BENCHMARKING.md` section 11).

## 6. The configurations did not all do the same work

### 6.1 Settings of the `high` profile that a configuration lacks

| Candidate | `context.quality.not_available` |
|---|---|
| Forward+ on D3D12 (incumbent) | [] |
| Mobile on D3D12 | ["ssao_enabled"] |
| Forward+ on Vulkan | [] |
| Compatibility on OpenGL | [] |

**Mobile ran every condition without SSAO**, because the engine refuses SSAO on that method (engine warning,
section 8). TD-025 item 3 requires a comparison of rendering methods at one profile to say so. On
Compatibility the engine accepts SSAO, and the capability probe measured only a weak effect there (section 8,
row 19). The protocol fixes the conditions at `--quality=high` and has no rule for this; the numbers of
sections 4 and 10 are therefore used as measured, and the two diagnostics below are reported beside them.
**Neither diagnostic is one of the conditions of TD-017, and neither entered its test.**

### 6.2 Diagnostic: where the GPU time of condition C goes (`--gpu-profile`)

Two short runs without a result file, one per D3D12 configuration, with the engine's own GPU profile
(`COMMANDS.md` section 7; three blocks per run, values in ms):

| Pass | Forward+ on D3D12 | Mobile on D3D12 |
|---|---|---|
| Total of a block | 2.688, 2.731, 2.92 | 1.184, 1.211, 1.173 |
| Main colour pass (`Render Opaque Pass`; on Mobile `Render Opaque + Transparent`) | 0.997, 0.992, 0.995 | 0.970, 1.000, 1.003 |
| Depth pre-pass | 0.413, 0.419, 0.418 | no such pass |
| Resolve of the depth pre-pass (MSAA) | 0.160, 0.158, 0.158 | no such pass |
| SSAO (preparation and processing) | 0.383, 0.345, 0.345 | no such pass (not available) |
| Glow | 0.400, 0.399, 0.400 | 0.038, 0.039, 0.039 |
| Colour resolve | 0.097, 0.097, 0.096 | no such pass |
| Tone mapping | 0.072, 0.066, 0.066 | 0.034, 0.027, 0.029 |

The main colour pass costs about the same on both, 0.97 to 1.00 ms (the figure of Mobile includes the
transparent pass, which Forward+ lists apart with 0.03 to 0.04 ms). The difference lies in passes that Mobile
does not run or runs more cheaply: the depth pre-pass with its resolve (about 0.58 ms), SSAO (0.35 to
0.38 ms), a glow of 0.40 ms against 0.04 ms, the colour resolve and tone mapping. The probe of section 8
shows that the cheaper glow of Mobile is also a weaker one. Whether Forward+ needs its depth pre-pass and
resolve when SSAO is off was not examined.

### 6.3 Diagnostic: supplementary condition D, the same listed work on both D3D12 configurations

`--preset=heavy --render-scale=2.0 --quality=medium`: the `medium` profile has SSAO off for every method (and
MSAA 2x, two shadow splits to 100 m, a 2048 atlas and a lower shadow filter quality), so neither configuration
lacks a setting. One cold and three warm runs each, in
`development/autonomy/evidence/00-renderer-selection/supplementary/` with their own `INDEX.md` (these eight
files are **not** in `bench/INDEX.md`; `COMMANDS.md` section 8).

| Configuration | Warm p99 ms: median (min–max) | Warm frame mean ms: median | Warm render GPU ms: median |
|---|---|---|---|
| Forward+ on D3D12 | 2.746 (2.73–2.758) | 2.1359 | 1.7466 |
| Mobile on D3D12 | 2.196 (2.166–2.511) | 1.6388 | 1.0334 |

Mobile leads by 2.746 - 2.196 = 0.550 ms and the ranges do not overlap. Read with the rule of item 5, a lead
of 0.550 ms is below 0.83 ms and would not be material. So on this corridor the material lead of Mobile in
condition C exists at the `high` profile, where Mobile leaves SSAO out, and shrinks below the threshold at a
profile in which both do the same listed work. The two profiles differ in more than SSAO, so the difference
between the two leads is not the cost of SSAO alone. This is context for the decision, not a part of the
protocol's test.

## 7. Captures of the same scenario moment

Each configuration's capture was written by its third warm run of condition A, after the measured interval, at
scenario time 6.0 s: `development/autonomy/evidence/00-renderer-selection/captures/<file prefix>.png`, each
1920x1080. All four were opened (in sessions 2, 4, 5 and 6 of the task). Camera, racers, train and scenery are
at the same place in all four; the GPU particles are simulated with the frame times of the run and lie
differently. That holds for the trails and sparks behind the racers and also for the short pale streaks on the
track surface: they are particles of the layer `fx`, not lane markings (the lane lines are the continuous
ones). In the three pictures on D3D12 and Vulkan the streaks are a few pixels apart; in the Compatibility
picture they lie visibly further from the camera, while lane lines, barrier and shadows are at the same places
as in the other three (unscaled crops of the lower right quarter of each capture: `capture_crops/` in the
evidence folder). Why the particles of Compatibility differ more was not examined.

- **Forward+ on D3D12 and Forward+ on Vulkan:** the same picture to the eye: composition, colours, shadow
  shapes, the soft glow round the particle trails.
- **Mobile on D3D12:** the same composition, colours and shadows as the two Forward+ pictures. No difference
  could be named with certainty at full view. Mobile ran without SSAO, so the soft darkening that SSAO adds in
  corners is absent; in this flat-coloured corridor it is too weak to point out by eye. The probe measures a
  weaker glow on Mobile (section 8, row 5); in these captures the halo round the particle trails could not be
  told apart from that of Forward+ with certainty.
- **Compatibility on OpenGL: clearly different.** The picture is lighter and less saturated. The lit facades
  on the right are nearly white and their window bands hardly stand out; the track is a lighter blue-grey; the
  red racer reads as salmon, the purple one as light pink, the yellow obstacle as pale yellow; the particles
  are nearly white with a wider bright halo; the far end of the corridor washes out to white. The shadows have
  the same shapes and directions, and the shaded facades on the left keep their colours. With the same
  settings, the colours of this configuration do not match the other three; whether settings exist that make
  them match was not examined.

A still picture cannot show motion, popping or parallax (09 step 5).

## 8. Capability comparison against what the approved look and 09 need

**Evidence.** `capability_probe.gd` in the evidence folder builds one small scene per capability, draws it in
a 1280x720 window, reads the picture back and judges pixels or engine counters; every test has a control, and
engine warnings and errors are collected per test. In its final form it ran once per configuration (each exit
status 0); an earlier run on the incumbent, made before two changes of the judging code, is kept in
`COMMANDS.md` section 9.1. It refuses a run whose method or driver is not the named one. Complete outputs:
`COMMANDS.md` sections 9.2 to 9.5; results and contact sheets: `probe/<file prefix>.json` and `.png`, all
four sheets opened (`COMMANDS.md` section 9.6).
The engine reference `.godot/engine_docs/doc/classes/` holds signatures only: it shows that an API exists,
never that a rendering method supports it, so no claim below rests on it alone.

**Marking.** "verified" means: shown by the named run or capture on that configuration, either as working
("works") or as absent ("absent"). "unverified" means: not shown either way.

**What 08 and 09 ask** (the sources of the list): 08 section 2: "Layered depth and soft cel-style shading",
"saturated but controlled" colours, track and warnings "readable at speed", no "constant bloom". 09: "Use
inexpensive stylised shading, vertex colours and emissive textures for distant windows, signs and neon rather
than individual dynamic lights"; "Use imported mesh LOD and authored visibility ranges/HLOD for scenery
clusters"; "spatially chunked instancing/MultiMesh"; "measured occlusion culling in tunnels/urban blocks";
"Bake static lighting into reusable art or lightmaps where feasible"; "Prefer a limited directional shadow
budget near racers"; "Emissive signage need not illuminate the city"; "cap trails, sparks, confetti and
lights"; "Profile at 1080p and lower quality/resolution where relevant"; and, for the scenery tiers, "Avoid
obvious flat cards, repeating patterns, popping, seam artifacts".

| # | Capability | Forward+ on D3D12 | Mobile on D3D12 | Forward+ on Vulkan | Compatibility on OpenGL | Marking and evidence |
|---|---|---|---|---|---|---|
| 1 | Anti-aliasing: MSAA 2x, 4x, 8x | works | works | works | works | verified: probe `anti_aliasing/msaa_*` (1, 3 and 7 grey levels on a slanted edge on all four); the `high` profile of all 48 runs uses MSAA 4x |
| 2 | Anti-aliasing: FXAA and SMAA | works | works | works | absent | verified: probe `anti_aliasing/fxaa`, `/smaa`; on Compatibility 0 blended pixels for both and the engine warning "Screen-space AA is only available when using the Forward+ or Mobile renderer." (printed at the FXAA request; the SMAA request printed no message of its own) |
| 3 | Anti-aliasing: TAA | works | absent | works | absent | verified: probe `anti_aliasing/taa`; engine warning "TAA is only available when using the Forward+ renderer." |
| 4 | Directional shadow: orthogonal, two splits, four splits | works | works | works | works | verified: probe `directional_shadow/*` (ground under a plate 1.000 without and 0.000 with the shadow); the four captures show the same shadow shapes with four splits |
| 5 | Glow kept under control: off, on, intensity, HDR threshold | works | works | works | works | verified: probe `glow/*`. Off: no halo. On: a halo beside the emitter of energy 4 only, never beside the one of energy 0.5. Intensity 1.0 raises it; a threshold of 6.0 removes it. Strength differs: halo at default / intensity 1.0 / threshold 3.0 is 0.468 / 0.810 / 0.265 on Forward+ (both drivers), 0.170 / 0.316 / 0.000 on Mobile, 0.201 / 0.685 / 0.069 on Compatibility |
| 6 | MultiMesh instancing with a colour per instance | works | works | works | works | verified: probe `multimesh/100_instances_with_colours` (100 of 100 instances, 1 draw call); the crowd of the corridor is built from MultiMesh chunks and stands in all four captures |
| 7 | Visibility ranges: begin and end, visibility parent (HLOD) | works | works | works | works | verified: probe `visibility_range/begin_and_end` (`1001` of four boxes), `/visibility_parent` |
| 8 | Visibility ranges: fade at the range limit (`fade_self`) | works | **absent** | works | **absent** | verified: probe `visibility_range/fade_self`. Forward+: the box is 0.95, 0.75, 0.57, 0.31 visible at 7, 9, 10, 11 m and gone at 13 m. Mobile and Compatibility: fully opaque up to 11 m, gone at 13 m, no engine message. The mode `fade_dependencies` was not tested |
| 9 | Mesh LOD (selection at run time) | works | works | works | works | verified: probe `mesh_lod/*` (2048 primitives near, 2 far, with a hand-made LOD). The generation of LODs by the importer is not a matter of the renderer and was not exercised |
| 10 | Occlusion culling | works | works | works | works | verified: probe `occlusion_culling/*` (objects in the frame 61 without and 1 with the occluder, an occluder shape made by script). The editor's occluder bake was not exercised |
| 11 | Baked lightmaps: **display** of lightmap data | works | works | works | works, with two engine errors | verified: probe `lightmap_display/hand_made_lightmap_data` (a `LightmapGIData` made by hand shows red and green on an otherwise black quad). On Compatibility the call `set_uses_spherical_harmonics(false)` before the textures were assigned printed `Parameter "texture" is null` twice; the picture is right |
| 12 | Baked lightmaps: **the bake** | not exercised | not exercised | not exercised | not exercised | **unverified on all four.** No script method starts a bake (`CAP_BAKE` line of every probe run; `LightmapGI.xml` lists no method), `tools/dev/godot --help` lists no option that bakes, and a worker cannot operate the editor window, where the bake is a button, by hand (`COMMANDS.md` section 9.6). Starting the editor's bake from a tool script inside a rendered editor session was not tried (section 13) |
| 13 | Stylised shading with a custom shader | works | works | works | works | verified: probe `custom_shader/banded_light_function` (a spatial shader whose `light()` quantises the light: 4 distinct values on the banded sphere, 123 to 126 on the standard one). Outlines were not tested |
| 14 | Emissive signage that does not light its surroundings | works | works | works | works | verified: probe `emissive_sign/emission_texture_without_light` (magenta and cyan from an emission texture without any light; the unlit box beside it stays black) |
| 15 | Particles: GPU and CPU | works | works | works | works | verified: probe `particles/gpu_particles_3d`, `/cpu_particles_3d`; the particle trails of the corridor stand in all four captures |
| 16 | 3D resolution scaling: bilinear below and above 1.0, nearest | works | works | works | works | verified: probe `resolution_scaling/bilinear_0.5`, `/bilinear_2.0`, `/nearest_0.5`; all 16 runs of condition C record a 3D size of 3840x2160 |
| 17 | 3D resolution scaling: FSR 1 and FSR 2 | works | absent | works | absent | verified: probe `resolution_scaling/fsr1_0.5`, `/fsr2_0.5`; engine warnings "FSR1 3D scaling is only available when using the Forward+ renderer." and the same for FSR2; the picture then equals bilinear at 0.5 (0 different pixels) |
| 18 | Depth fog (haze), informational | works | works | works | works | verified: probe `depth_fog_informational/fog_on` |
| 19 | SSAO, informational | works | absent | works | weak | verified: probe `ssao_informational/ssao_on`. Forward+: the floor at a box darkens from 0.796 to 0.776. Mobile: engine warning "Screen-space ambient occlusion (SSAO) is only available when using the Forward+ or Compatibility renderers.", no change. Compatibility: no message, a change of 0.008 (0.800 to 0.792), below the probe's limit of 0.01 |
| 20 | Colours at equal settings | reference | same to the eye | same to the eye | lighter and less saturated | verified: the four captures (section 7). In the probe the emitter of energy 0.5 reads 0.737 on three configurations and 0.502 on Compatibility |

**Reading against the list of needs.**

- **Rows 1, 4, 5, 6, 7, 9, 10, 13, 14, 15, 16** are shown to work on all four configurations.
- **Rows 2, 3, 17 and 19** (FXAA and SMAA, TAA, FSR, SSAO) are absent on one or two candidates. 08 and 09
  name no anti-aliasing method, no upscaler and no SSAO; the list of effects that 09 treats as optional
  ("volumetrics, real-time GI, screen-space reflections, expensive transparency and dense particles") does not
  name them either. The reading taken here is that one working form per listed capability satisfies the need
  (MSAA for anti-aliasing, bilinear scaling for resolution scaling). **This is a reading, not a finding**: a
  later decision that the look or a preset depends on TAA, FSR or SSAO would exclude Mobile and Compatibility
  for that reason alone.
- **Row 8, the fade of visibility ranges, is absent on Mobile and on Compatibility.** 09 asks for authored
  visibility ranges/HLOD and, for the scenery, to avoid popping; the fade is the engine's own means against a
  hard switch at a range limit. Without it a range switches from fully visible to gone between two frames.
  Whether the look can do without the engine's fade is **unverified**: the greybox corridor uses no visibility
  range, a still capture cannot show popping, and a fade made by a material (`BaseMaterial3D.distance_fade_mode`
  exists in the engine reference) or by a custom shader was not tested on any configuration.
- **Row 12, the bake of lightmaps, is unverified on every configuration**, the incumbent included. What is
  verified is that each configuration displays lightmap data (row 11). 09 words it as "into reusable art or
  lightmaps where feasible", so baked textures are a second route; the Blender bake was probed by task
  `00-visual-reference-map`, and `docs/ART_ASSET_PLAN.md` (row "Lighting") plans "ambient occlusion baked into
  textures; `LightmapGI` only where it is validated for assembled segments". The task definition lists "baked
  lightmaps" among the capabilities to compare, so it is kept on the list here and marked as it is.
- **Row 20:** on Compatibility the same settings give visibly different colours. 08 asks for "saturated but
  controlled" colours; that a matching picture can be reached on Compatibility is unverified.

**Limits of the probe.** Each test shows one small case on this PC at 1280x720. It measures no speed and says
nothing about quality beyond the printed numbers; the limits of its judgements are first choices (the weak
SSAO result on Compatibility is reported with its numbers for that reason). A setting that a renderer ignores
without a message can be seen only where the picture is judged, as in row 8.

## 9. The capture wrapper

`tools/dev/capture` starts the engine with `--rendering-driver d3d12` in every case (read from the wrapper:
`--path . --rendering-driver d3d12` before the scene or script and its arguments). Workers cannot change
`tools/dev`. Consequences that were weighed:

- **A project default on another driver would differ from what the wrapper uses for visual evidence.** Every
  capture made through the wrapper would then show D3D12 while the game runs on something else, unless every
  capture command were written with `tools/dev/godot --rendering-driver <driver>` instead.
- **Such commands work.** In this task the two configurations on other drivers were run with
  `tools/dev/godot --rendering-driver vulkan` and `tools/dev/godot --rendering-driver opengl3
  --rendering-method gl_compatibility`; both wrote their benchmark capture (`captures/forward_plus_vulkan.png`,
  `captures/compatibility_opengl.png`) and their probe contact sheet. The condition of TD-017 item 9 (captures
  can be made without the wrapper) is therefore shown for both drivers.
- **The wrapper passes further engine options through.** Mobile on D3D12 was run as `tools/dev/capture ...
  --rendering-method mobile ...`. A project default of Mobile on D3D12 would need no change of the wrapper,
  because the wrapper fixes the driver only.
- By item 9 the constraint is not by itself a reason to reject a candidate, and it was not used as one. The
  incumbent stays, so the wrapper and the project configuration keep matching and the owner recommendation
  O-7 of the audit (update the wrapper if another driver is selected) is not due now.

## 10. Application of TD-017, item by item

**Item 1, incumbent and candidates.** As in section 1, with the command forms of plan section 2.4.

**Item 2, conditions.** A, B and C as in section 3, 1920x1080 root viewport, windowed, VSync off, uncapped,
seed 20261222, `--quality=high --warmup=5 --duration=20`; one cold and three warm runs for each configuration
in each condition.

**Item 3, validity.** `check_runs.gd` applied the rule to every file: all 48 carry the renderer and driver of
their configuration, a 1920x1080 root viewport, VSync `disabled`, `max_fps` 0 and `valid_render_measurement`
true (`COMMANDS.md` section 4.2: `RUN_INTEGRITY files=48 problems=0`). Every run file is kept.

**Item 4, a candidate that cannot start or complete.** Did not occur: all 48 commands ended with exit status 0
at their first attempt; no command was repeated. All four configurations are eligible.

**Item 5, materiality.** Threshold 0.83 ms on the warm-run medians of p99 frame time, and ranges that do not
overlap:

| Condition | Candidate | p99 ms: median (min–max) | Incumbent p99 ms: median (min–max) | Candidate minus incumbent, ms | At least 0.83 ms apart | Ranges overlap | Material | Lower p99 median | 1 % low FPS median: candidate / incumbent |
|---|---|---|---|---|---|---|---|---|---|
| A | Mobile on D3D12 | 1.840 (1.779–1.959) | 1.978 (1.953–1.998) | -0.138 | no | yes | no | candidate | 471.13 / 457.57 |
| A | Forward+ on Vulkan | 1.565 (1.560–1.613) | 1.978 (1.953–1.998) | -0.413 | no | no | no | candidate | 598.27 / 457.57 |
| A | Compatibility on OpenGL | 2.907 (2.723–2.947) | 1.978 (1.953–1.998) | +0.929 | yes | no | **yes, for the incumbent** | incumbent | 300.50 / 457.57 |
| B | Mobile on D3D12 | 2.179 (2.149–2.611) | 1.990 (1.914–2.315) | +0.189 | no | yes | no | incumbent | 416.37 / 413.97 |
| B | Forward+ on Vulkan | 1.605 (1.530–1.713) | 1.990 (1.914–2.315) | -0.385 | no | no | no | candidate | 571.50 / 413.97 |
| B | Compatibility on OpenGL | 3.529 (3.474–3.582) | 1.990 (1.914–2.315) | +1.539 | yes | no | **yes, for the incumbent** | incumbent | 254.08 / 413.97 |
| C | Mobile on D3D12 | 2.587 (2.306–2.736) | 3.833 (3.822–3.853) | -1.246 | yes | no | **yes, for the candidate** | candidate | 343.36 / 253.32 |
| C | Forward+ on Vulkan | 3.793 (3.766–3.815) | 3.833 (3.822–3.853) | -0.040 | no | no | no | candidate | 236.93 / 253.32 |
| C | Compatibility on OpenGL | 3.255 (3.166–3.585) | 3.833 (3.822–3.853) | -0.578 | no | no | no | candidate | 270.86 / 253.32 |

Three of the nine differences are material: Compatibility is behind the incumbent in A (+0.929 ms) and in B
(+1.539 ms); Mobile is ahead of the incumbent in C (-1.246 ms).

**Item 6, replacement.** The four measured conditions, per candidate ("Valid runs" counts `cold + warm` runs
that pass item 3 and carry the intended conditions; the capability condition is not in this table):

| Candidate | Valid runs in A / B / C | Eligible (item 4) | Material advantage over the incumbent in | The incumbent's material advantage over it in | 1 % low FPS median not lower in each condition of its material advantage | The four measured conditions of item 6 hold | Lower p99 median than the incumbent in (item 10) |
|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1 + 3 / 1 + 3 / 1 + 3 | yes | – | – | – | – | – |
| Mobile on D3D12 | 1 + 3 / 1 + 3 / 1 + 3 | yes | C | none | yes | **yes** | A, C |
| Forward+ on Vulkan | 1 + 3 / 1 + 3 / 1 + 3 | yes | none | none | no material advantage | no | A, B, C |
| Compatibility on OpenGL | 1 + 3 / 1 + 3 / 1 + 3 | yes | none | A, B | no material advantage | no | C |

- **Forward+ on Vulkan does not replace the incumbent:** it has no material advantage in any condition
  (0.413, 0.385 and 0.040 ms ahead, each below 0.83 ms). The second condition of item 6 fails.
- **Compatibility on OpenGL does not replace the incumbent:** it has no material advantage (0.578 ms ahead in
  C, below 0.83 ms), and the incumbent has a material advantage over it in A and in B. The second and the
  third condition fail.
- **Mobile on D3D12:** eligible; a material advantage in C (2.587 against 3.833 ms, 1.246 ms, ranges 2.306 to
  2.736 and 3.822 to 3.853); the incumbent has no material advantage over it in any condition (A: Mobile
  0.138 ms ahead; B: the incumbent 0.189 ms ahead, ranges overlapping); in C its 1 % low FPS median is
  343.36 against 253.32, not lower. **The four measured conditions hold.** The fifth condition reads: "every
  capability the approved look needs is shown by evidence to work on it (a capability marked unverified blocks
  replacement)". It does not hold:
  1. **The bake of lightmaps is marked unverified** (section 8, row 12). The parenthesis of item 6 applies as
     written, and the consequences of TD-017 say the same: "A candidate that depends on a capability marked
     unverified cannot be selected until evidence exists." This holds for every candidate alike, and the
     incumbent has no better evidence; the protocol asks the evidence of a candidate before a switch, not of
     the incumbent in order to stay.
  2. **The fade of visibility ranges is shown not to work on Mobile** (row 8), and that the look can do
     without it is unverified. This finding is specific to Mobile and Compatibility.

  With either point open, the capability condition is not shown to hold. **Mobile on D3D12 does not replace
  the incumbent.**
- "Otherwise the incumbent stays."

Stated plainly, because the protocol must not bend after the numbers are seen: the measured numbers alone
would have selected Mobile on D3D12. What stops the switch is the capability condition, which TD-017 fixed
before any measurement. Point 1 is open for every configuration alike, the incumbent included: no script
method and no command-line option starts a bake, and none was made in an editor session (section 13); the
evidence that would lift it is named in section 12. Point 2 does not depend on point 1.

**Item 7, several candidates qualify.** Not applicable: none qualifies.

**Item 8, the incumbent is ineligible.** Not applicable: the incumbent is eligible.

**Item 9, capture wrapper.** Section 9. The selected configuration is on D3D12, the driver of the wrapper. For
the record, captures without the wrapper were shown to work on Vulkan and on OpenGL.

**Item 10, repeat in Phase 01.** Section 12. Every candidate has a lower p99 median than the incumbent in at
least one condition (last column of the table above: Mobile in A and C, Vulkan in A, B and C, Compatibility
in C), so all four configurations are compared again.

**Item 11, limits of the conclusion.** Section 13.

## 11. Decision, justification and consequences

**Decision.** The project keeps **Forward+ on D3D12**. TD-016 ("keep the existing configuration pending
measurement") is confirmed by TD-026. No rendering setting of `project.godot` changes, and `tests/project/` is
not changed.

**Justification by the protocol.** No candidate meets all five conditions of TD-017 item 6 (section 10). 09:
"Do not assume a renderer switch alone improves performance. Avoid rewriting working systems without measured
justification."

**What the measurements add, beside the protocol.**

- The only material advantage of a candidate appears in the GPU-load proxy and at a profile in which that
  candidate leaves SSAO out. With the same listed work on both, the lead is 0.550 ms (section 6.3), below the
  threshold. The profile of section 6.2 names the passes of the incumbent that carry the difference; they are
  settings of the provisional `high` profile, and 09 step 5 says "Tune expensive effects first".
- At render scale 1.0, the load at which this corridor is drawn at 1080p, no candidate has a material
  advantage over the incumbent, and the incumbent has one over Compatibility.
- The picture of Compatibility differs visibly from the other three at equal settings.
- Mobile and Compatibility lack things that Forward+ has (TAA, FSR 1 and 2, the fade of visibility ranges;
  Mobile also SSAO; Compatibility also FXAA and SMAA). No game code uses any of them yet; of the benchmark
  harness, the provisional `high` profile switches SSAO on and the provisional `low` profile FXAA.

**Consequences.**

1. `project.godot` is untouched (`git diff HEAD -- project.godot` is empty; `COMMANDS.md` sections 10.2 and
   11.4). The preservation tests keep asserting `d3d12` as the Windows driver.
2. `tools/dev/capture` and the project configuration keep matching; visual evidence needs no other command
   form.
3. Task `00-performance-baseline` measures its baseline and derives its provisional budgets on Forward+ on
   D3D12. It should know from this document that on this corridor the incumbent spends 2.72 ms of GPU time at
   render scale 2.0 where Mobile spends 1.18 ms, and which passes make the difference (section 6.2).
4. A later task that makes the look or a graphics preset depend on TAA, FSR, SSAO or the fade of visibility
   ranges thereby decides against Mobile and Compatibility; it should record that in its own decision entry,
   so that the Phase 01 repeat does not compare configurations that can no longer be chosen.
5. The lead of Forward+ on Vulkan at render scale 1.0 (about 0.4 ms of p99, same picture, same capabilities in
   the probe) and the lead of Mobile under GPU load were consistent across the three warm runs of each (ranges
   that do not overlap), and they are below or blocked by the protocol's conditions. They are listed for
   Phase 01 and are no reason to act now.
6. The comparison is repeated in Phase 01 (section 12).

## 12. Conditions for repeating the comparison in Phase 01

09 asks for the comparison "in Phase 00/01", and TD-017 item 10 requires at least the selected configuration
and every eligible candidate that led it in any condition, by the same rules.

**The repeat is mandatory, and it covers all four configurations:** Forward+ on D3D12 (selected), Mobile on
D3D12 (led in A and C), Forward+ on Vulkan (led in A, B and C), Compatibility on OpenGL (led in C).

**When.** On the representative corridor of Phase 01, once it has grown into the representative stress scene
that `docs/TECHNICAL_PLAN.md` section 3 describes for Phase 01 (fake skyline and crowd tiers, placeholder
racer, HUD shell), and before the "baseline frame-time and stress-scene report" of the Phase 01 gate is
written, so that the report is measured on the configuration that the repeat confirms. A repeat is also due earlier or again whenever one of these happens before the Phase 01 gate:

1. the pinned engine build changes (the results belong to `v4.8.stable.steam.6b1d9928d` and GPU driver
   32.0.16.2147);
2. task `00-performance-baseline` or a later task changes the quality profile that the protocol's conditions
   name (`high`), in particular SSAO, glow or the anti-aliasing mode;
3. the corridor begins to use a capability that the greybox corridor does not use and that differs between
   the configurations: visibility ranges or HLOD, lightmaps, a screen-space anti-aliasing mode, an upscaler;
4. a midrange or lower-spec machine becomes available (KI-003, KI-004): the comparison is then run on that
   machine as well, and its result is labelled with its hardware;
5. a benchmark of the incumbent breaches a budget of `docs/PERFORMANCE_BUDGETS.md` under the GPU-load
   condition.

**How.** By TD-017 unchanged: the same three kinds of condition on the Phase 01 corridor (its representative
preset, its heavy preset, the heavy preset at render scale 2.0 as a labelled proxy), the same seed for all
configurations, one cold and at least three warm runs each, the validity rule of item 3, the materiality rule
of item 5, the replacement rule of item 6. On an exported release build as soon as one can be benchmarked
(TD-020), with the editor-runtime numbers labelled as such and never mixed into the same table.

**What a replacement needs then, beyond the measured conditions** (the evidence that was missing here):

- **Lightmap bake:** evidence that a bake works in this project's pipeline on the candidate (for example a
  bake made by the owner in the editor, or one started by a tool script if a task shows that this works, with
  its output committed and displayed by a test), or a recorded decision that the look bakes its static light
  into art and textures and does not use lightmaps, which removes the capability from the list of needs.
  Without one of the two, item 6 blocks every candidate again.
- **Fade of visibility ranges (Mobile and Compatibility):** a scene that uses visibility ranges at racing
  speed, judged in motion, which shows either that the hard switch is not visible or that a fade by material
  or shader works on the candidate.
- **TAA, FSR, SSAO, screen-space anti-aliasing:** a statement, from the look as it then stands, whether any of
  them is needed (section 8).
- **Equal work:** beside the protocol's conditions, a report of a profile in which every compared
  configuration does the same listed work, as section 6.3 did, and the list of settings that differ.
- **Compatibility:** evidence that its colours can be brought to match the approved look.
- **Another driver than D3D12:** the owner recommendation O-7 for `tools/dev/capture`.

## 13. Limits and unverified items

- **Greybox corridor, reference PC, editor binary.** No conclusion goes beyond that. The corridor has no
  texture, no skinned mesh, no gameplay, no HUD, no audio; it uses no level of detail, no visibility range and
  no occlusion culling (`docs/BENCHMARKING.md` section 11). **No statement here says that the game meets a
  performance target**, and none may be derived from frame times of a few milliseconds on this GPU.
- **No exported build** was measured in this task (TD-020: first applied by task `00-performance-baseline`).
- **One machine.** No midrange and no lower-spec measurement exists. Condition C is a proxy for GPU load on
  the same GPU; what a slower GPU, another vendor or another driver would show is unknown.
- **Three warm runs** per cell. The median of three is a measured run, and the min–max range of three runs is
  a small sample.
- **Fixed order.** In every condition the configurations ran in the same order (incumbent, Mobile, Vulkan,
  Compatibility), each as one block of four runs. An effect of the order, for example of the temperature of
  the machine, is not separated from the configuration.
- **Cold runs** are cold for the engine's shader cache only.
- **The render-time values** are read as milliseconds; no independent profiler confirmed the unit
  (`docs/BENCHMARKING.md` section 11). Platform profilers were not used.
- **The `high` profile is provisional**, and Mobile ran it without SSAO.
- **Unverified capabilities:** the bake of lightmaps on every configuration; the editor's occluder bake; the
  importer's LOD generation; the mode `fade_dependencies` of visibility ranges; a fade by material or shader;
  outlines; volumetric fog, real-time GI and screen-space reflections (off in every profile, optional in 09);
  whether the colours of Compatibility can be matched; whether another order of calls avoids the two engine
  errors of the lightmap display on Compatibility.
- **The lightmap bake was not attempted from inside the editor.** A worker has no means to press the editor's
  bake button by hand. Whether a tool script in a rendered editor session can start that bake was not tried.
  The evidence folder is skipped by the importer (`development/.gdignore`), and this task may add to the
  project's own scenes only to fix a defect that blocks measurement, so such a trial belongs to a task whose
  scope holds a scene of the project.
- **The boot scene** was not run on another configuration than the incumbent; only the benchmark scene and
  the probe were.
- The decision was reviewed independently: `development/autonomy/reviews/REV-00-renderer-selection-1.json`
  records the verdict PASS of 2026-12-23 for snapshot `197a8df` (sentence corrected by task
  `01-renderer-repeat` on 2026-12-25, KI-037).

## 14. Evidence

All under `development/autonomy/evidence/00-renderer-selection/`:

| File or folder | Content |
|---|---|
| `COMMANDS.md` | Every command with its output and exit status: baseline (1), preflight (2), the 48 runs (3), run integrity (4), index (5), captures (6), GPU profile (7), supplementary condition D (8), capability probe (9), closing checks (10), the read-through of session 5 with its checks (11), the confirmation of session 6 with the crops of the captures (12) |
| `bench/` | The 48 result files, `INDEX.md` (index tool), `RUN_NOTES.md` (labels) |
| `captures/` | `forward_plus_d3d12.png`, `mobile_d3d12.png`, `forward_plus_vulkan.png`, `compatibility_opengl.png` |
| `capture_crops/` | The lower right quarter of each capture, unscaled (made with `tools/dev/ffmpeg`; section 7) |
| `check_runs.gd`, `decision_tables.md` | The check of the 48 files against TD-017 item 3 and against the log, and the tables of this document as generated from the files |
| `capability_probe.gd`, `probe/` | The probe script; one result file and one contact sheet per configuration |
| `supplementary/` | The eight runs of condition D with their own `INDEX.md` (outside TD-017) |
| `preflight/` | Two short runs that show that the commands of one tool block run one after the other (no measurements) |

To re-derive the tables: `tools/dev/godot --headless -s
res://development/autonomy/evidence/00-renderer-selection/check_runs.gd` rewrites `decision_tables.md` from the
48 files and checks that every table row stands unchanged in this document. To rebuild the index:
`tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd --
--dir=res://development/autonomy/evidence/00-renderer-selection/bench`.

## 15. Addendum of 2026-12-25: the repeat of Phase 01 on the stress corridor

Task `01-renderer-repeat` (Phase 01, task 10 of `docs/plans/PHASE_01.md`), 2026-12-25. Measurements of
2026-12-25 on an **exported release build**: the 48 runs of the protocol (first scene ready 01:21:05 UTC, last
01:50:01 UTC), then 16 runs of a supplementary condition outside the protocol. Sections 15 to 22 are this
addendum. Sections 1 to 14 stay as written for Phase 00, except the sentence of section 13 that KI-037 names,
which is corrected. The protocol is **TD-017, applied unchanged**; this addendum writes no new rule. Its
register entry is **TD-043**, which confirms TD-026.

**Decision: the incumbent stays. The project keeps Forward+ on D3D12, and `project.godot` is not changed.**

In short:

- All four configurations ran all three conditions on the exported release build, and all 48 runs count by
  TD-017 item 3. No configuration failed, no command was repeated, and no editor-binary table exists.
- **Two candidates meet the four measured conditions of item 6.** Each has a material advantage in condition
  C, the GPU-load proxy: Mobile on D3D12 (p99 2.241 against 3.969 ms) and Compatibility on OpenGL (3.025
  against 3.969 ms). **Neither meets the capability condition.** The bake of lightmaps is still unverified on
  every configuration, and no recorded decision removes it from the needs, so by section 12 item 6 blocks
  every candidate again. The fade of visibility ranges in motion and the colours of Compatibility are also
  unverified.
- Forward+ on Vulkan leads the incumbent in A and B, never by 0.83 ms, and is 0.077 ms behind it in C.
- In a profile where all four do the same listed work (supplementary condition D, section 19.2), no
  configuration differs from the incumbent by 0.83 ms. Mobile leads by 0.726 ms there.

**Scope of every statement in this addendum:** the stress corridor of Phase 01 (a performance prototype with
temporary assets, `docs/BENCHMARKING.md` section 16), the reference PC and the exported release build. Nothing
here shows that the game meets, or will meet, any performance target of 09 (TD-017 item 11).

## 16. Configurations, build and commands (Phase 01)

The configurations and file prefixes are those of section 1. The build is
`builds/renderer_repeat/renderer_repeat.exe`. It was exported on 2026-12-25 with
`tools/dev/godot --headless --export-release "Windows Desktop" builds/renderer_repeat/renderer_repeat.exe`,
the engine command of A-042; the wrapper `tools/dev/export` was not called (KI-030). It was exported from the
working tree of this task: HEAD `dc6b354` plus the one code change of the task, the fourth line of the capture
label (section 20). Its folder holds no `override.cfg` (TD-042 item 2). Each configuration was started through
the boot hand-over by `tools/dev/run_build`, with engine flags only. `project.godot` and `export_presets.cfg`
were never edited. The command forms of section 1, carried over to the exported build (TD-042):

```
tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark <args>
tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-method mobile --resolution 1920x1080 --disable-vsync -- --run=benchmark <args>
tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver vulkan --resolution 1920x1080 --disable-vsync -- --run=benchmark <args>
tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080 --disable-vsync -- --run=benchmark <args>
```

`<args>` is `<condition args> --quality=high --seed=20261222 --warmup=5 --duration=20
--run-kind=<cold|warm> --label=<name> --out=results/<name>.json`. `<condition args>` is
`--preset=stress_representative` (A), `--preset=stress_heavy` (B) or `--preset=stress_heavy --render-scale=2.0`
(C). A cold run has `--clear-shader-cache` before the `--`. The third warm run of A adds
`--capture=results/<file prefix>.png`. `<name>` is
`<file prefix>_<a_representative|b_heavy|c_heavy_scale2>_<cold1|warm1|warm2|warm3>`. Each of the 48 commands is
quoted in full, with its device line and its `BENCH_RESULT` line, in
`development/autonomy/evidence/01-renderer-repeat/COMMANDS.md` sections 2.1 to 2.12. The banner of the build
is `Godot Engine v4.8.stable.official.6b1d9928d`, and the device lines equal those of section 1.

**Reference PC and build**, read from the `context` record of the files. The PC is the machine of section 2:
Intel Core i7-8700K, 34,289,475,584 bytes of RAM, NVIDIA GeForce RTX 3080 Ti with driver 32.0.16.2147,
Windows 10.0.19045, display 2560x1440 at 165.08 Hz; the runs are windowed at 1920x1080. The build records
`engine_build_type` "release", `is_debug_build` false, `is_editor_build` false and engine
"4.8-stable (official)", the official export template of the same commit as the pinned editor. **No number of
this addendum comes from the editor binary.**

## 17. What was measured (Phase 01)

- **Scene.** The stress corridor (`docs/BENCHMARKING.md` section 16) with its seven layers, density 1.0, seed
  20261222, the race on and the HUD on. The composition hash is `9ce9234277b4` for `stress_representative` and
  `bd729efc1507` for `stress_heavy` on all four configurations. Every run stepped the race to the state hash
  `6bd225caf6707e06` at tick 1500 and held 376 particles at every sample (`check_runs.gd`: 48 of 48 each).
  Each configuration therefore drew the same scenario and the same composition.
- **Conditions (TD-017 item 2):** (A) `--preset=stress_representative`; (B) `--preset=stress_heavy`; (C)
  `--preset=stress_heavy --render-scale=2.0`. **Condition C is a labelled GPU-load proxy.** The 3D buffers are
  3840x2160 in a 1920x1080 window. It is not lower-spec hardware and not a 3840x2160 display.
- **Every run:** root viewport 1920x1080, windowed, VSync off, no frame cap, `--quality=high`, 5 s of warm-up
  after the first frame and 20 s measured. Each configuration has one cold and three warm runs per condition.
  Each run is its own process, and no run overlaps another (smallest gap 0.907 s).
- **Order:** condition A for the four configurations, then B, then C; inside a block `cold1`, `warm1`, `warm2`,
  `warm3`. The first 12 runs (condition A on Forward+ on D3D12, Mobile and Vulkan) were made in session 1 of
  the task and the other 36 in session 2. The pause between the sessions was 80.9 s (largest gap,
  `check_runs.gd`).
- **Disturbances:** none seen. Every run kept the window focus, no measured frame was longer than 33 ms, and no
  run compiled a pipeline inside its measured interval. A worker cannot see what else ran on the machine.
- **Files.** `development/autonomy/evidence/01-renderer-repeat/bench/` holds the 48 result files, copied byte
  for byte from `builds/renderer_repeat/results/` (`copy_exported_results.gd`, `COMMANDS.md` section 3.1), and
  `bench/INDEX.md` from the index tool (`files=48 valid=48 invalid=0`). **Every number in the tables of
  sections 18, 19.1 and 21 is computed from these 48 files** by `check_runs.gd`, which writes
  `decision_tables.md`. The rows below are copied from that file line by line, and the script fails if a row
  below the heading of section 15 differs.
- **The `high` profile is provisional** (`docs/BENCHMARKING.md` section 6), as in section 3.

## 18. Warm and cold runs (Phase 01, exported release build)

Each cell is `median (min–max)` of the three warm runs, with the median taken by nearest rank. Video memory is
the mean of `memory.video_bytes` divided by 1048576.

### 18.1 Condition A: `--preset=stress_representative`

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1.6361 (1.6260–1.6563) | 2.241 (2.229–2.272) | 2.627 (2.596–2.655) | 338.65 (337.41–348.43) | 0.4641 (0.4625–0.4692) | 0.8852 (0.8826–0.8880) | 264 (264–264) | 375.7 (375.4–375.9) | 3 |
| Mobile on D3D12 | 1.2970 (1.2932–1.3019) | 1.850 (1.823–1.865) | 2.157 (2.093–2.171) | 421.11 (409.97–439.43) | 0.3741 (0.3737–0.3747) | 0.3889 (0.3876–0.3892) | 212 (212–212) | 250.4 (250.4–250.5) | 3 |
| Forward+ on Vulkan | 1.2287 (1.2243–1.2291) | 1.670 (1.665–1.682) | 1.933 (1.920–1.938) | 472.77 (469.87–473.52) | 0.4444 (0.4404–0.4450) | 0.8691 (0.8662–0.8729) | 264 (264–264) | 339.8 (339.6–339.8) | 3 |
| Compatibility on OpenGL | 2.0815 (2.0799–2.0818) | 2.565 (2.558–2.576) | 2.893 (2.871–2.952) | 310.95 (296.21–311.41) | 1.5049 (1.5041–1.5055) | 1.0928 (1.0902–1.0957) | 303 (303–303) | 117.5 (116.9–121.5) | 3 |

### 18.2 Condition B: `--preset=stress_heavy`

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1.6453 (1.6267–1.6487) | 2.225 (2.215–2.239) | 2.591 (2.538–2.664) | 346.44 (324.73–368.29) | 0.4652 (0.4567–0.4679) | 0.9171 (0.9165–0.9171) | 267 (267–267) | 375.5 (375.5–375.5) | 3 |
| Mobile on D3D12 | 1.3140 (1.3105–1.3204) | 1.881 (1.872–1.887) | 2.214 (2.186–2.228) | 408.92 (408.18–412.20) | 0.3811 (0.3773–0.3828) | 0.4040 (0.4039–0.4044) | 213 (213–213) | 250.1 (250.1–250.5) | 3 |
| Forward+ on Vulkan | 1.2503 (1.2503–1.2529) | 1.703 (1.702–1.706) | 1.969 (1.930–2.009) | 451.93 (437.37–472.48) | 0.4497 (0.4445–0.4529) | 0.9034 (0.8989–0.9062) | 267 (267–267) | 339.9 (339.7–339.9) | 3 |
| Compatibility on OpenGL | 2.0752 (2.0680–2.0817) | 2.543 (2.524–2.566) | 2.833 (2.817–2.878) | 310.16 (303.68–319.29) | 1.5048 (1.4999–1.5071) | 1.1121 (1.1092–1.1137) | 306 (306–306) | 117.5 (115.9–118.7) | 3 |

### 18.3 Condition C: `--preset=stress_heavy --render-scale=2.0` (GPU-load proxy)

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 3.2428 (3.2402–3.2573) | 3.725 (3.718–3.743) | 3.969 (3.956–3.989) | 242.99 (241.36–243.16) | 0.4730 (0.4700–0.4731) | 2.7699 (2.7680–2.7803) | 267 (267–267) | 1127.4 (1127.4–1127.7) | 3 |
| Mobile on D3D12 | 1.5390 (1.5329–1.5414) | 2.012 (2.008–2.021) | 2.241 (2.241–2.275) | 414.44 (390.27–417.77) | 0.3624 (0.3610–0.3664) | 1.2160 (1.2096–1.2178) | 213 (213–213) | 655.1 (654.8–655.2) | 3 |
| Forward+ on Vulkan | 3.2131 (3.1943–3.2414) | 3.755 (3.688–3.756) | 4.046 (3.952–4.074) | 227.47 (227.34–229.77) | 0.5032 (0.4901–0.5059) | 2.8894 (2.8846–2.9197) | 267 (267–267) | 1088.9 (1088.9–1089.2) | 3 |
| Compatibility on OpenGL | 2.2970 (2.2863–2.3021) | 2.768 (2.751–2.781) | 3.025 (3.017–3.032) | 300.27 (299.62–303.68) | 1.5242 (1.5184–1.5372) | 1.9911 (1.9835–1.9980) | 306 (306–306) | 366.8 (366.8–366.8) | 3 |

### 18.4 Reading of the warm runs

- **At render scale 1.0 (A and B) the mean frame times are 1.23 to 2.08 ms.** GPU render time is 0.87 to
  0.92 ms on the two Forward+ configurations, 0.39 to 0.40 ms on Mobile and 1.09 to 1.11 ms on Compatibility.
  Render CPU time is 0.37 to 0.47 ms on the three D3D12 and Vulkan configurations and 1.50 ms on
  Compatibility. CPU and GPU time overlap and are not added together (09).
- **In C** the two Forward+ configurations spend 2.77 and 2.89 ms of GPU time in mean frames of 3.24 and
  3.21 ms. Mobile spends 1.22 ms in 1.54 ms, and Compatibility 1.99 ms in 2.30 ms.
- **Forward+ on Vulkan** is ahead of Forward+ on D3D12 by 0.694 ms (A) and 0.622 ms (B) of p99, with equal
  draw calls and GPU times within 0.02 ms. In C it is 0.077 ms behind, with overlapping ranges.
- **Mobile on D3D12** is ahead in all three conditions: by 0.470 ms (A), 0.377 ms (B) and 1.728 ms (C).
- **Compatibility on OpenGL** is behind in A (0.266 ms) and B (0.242 ms) and ahead in C (0.944 ms). From B to C
  its mean frame time rises by 0.22 ms while its GPU time rises by 0.88 ms (1.11 to 1.99 ms). Its render CPU
  time is the largest of the four.
- **Draw calls** for the same composition: 264 and 267 on Forward+, 212 and 213 on Mobile, 303 and 306 on
  Compatibility (A and B).
- The widest range of warm p99 values in one cell is 0.126 ms (B, Forward+ on D3D12: 2.538 to 2.664). Every
  warm run is kept and counted (`docs/BENCHMARKING.md` section 5.5).
- Video memory is the value that the engine reports. The process RAM of an exported release build is not
  available (KI-027), so memory was not compared.

### 18.5 Cold runs

A cold run is the first run of its block, started with `--clear-shader-cache`. It is cold for the engine's
shader cache only (KI-028), and cold runs are never aggregated.

| Condition | Candidate | Scene ready ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measurement: cold / warm median | Compilations inside the measurement: cold | Cold p99 ms | Cold 1 % low FPS | Cold max ms | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|---|
| A | Forward+ on D3D12 (incumbent) | 1012 / 1001 | 51.3 / 51.3 | 31.1 / 27.0 | 74 / 74 | 0 | 2.622 | 347.10 | 4.020 | 0 |
| A | Mobile on D3D12 | 887 / 891 | 40.3 / 41.3 | 27.5 / 21.5 | 54 / 54 | 0 | 2.137 | 431.37 | 3.663 | 0 |
| A | Forward+ on Vulkan | 1056 / 1042 | 50.9 / 49.9 | 3.3 / 2.9 | 74 / 74 | 0 | 2.010 | 430.49 | 3.789 | 0 |
| A | Compatibility on OpenGL | 1022 / 1048 | 93.9 / 97.1 | 21.9 / 21.0 | 0 / 0 | 0 | 2.840 | 312.09 | 4.881 | 0 |
| B | Forward+ on D3D12 (incumbent) | 993 / 984 | 49.8 / 52.8 | 71.6 / 33.4 | 74 / 74 | 0 | 2.515 | 366.36 | 4.005 | 0 |
| B | Mobile on D3D12 | 911 / 886 | 42.7 / 41.7 | 32.5 / 32.8 | 54 / 54 | 0 | 2.218 | 404.50 | 3.668 | 0 |
| B | Forward+ on Vulkan | 1056 / 1059 | 51.7 / 49.9 | 3.2 / 3.2 | 74 / 74 | 0 | 1.979 | 462.27 | 3.146 | 0 |
| B | Compatibility on OpenGL | 1043 / 1026 | 96.2 / 93.9 | 20.7 / 20.9 | 0 / 0 | 0 | 2.894 | 309.97 | 4.728 | 0 |
| C | Forward+ on D3D12 (incumbent) | 1054 / 979 | 84.2 / 82.4 | 58.5 / 36.0 | 74 / 74 | 0 | 3.971 | 244.57 | 4.718 | 0 |
| C | Mobile on D3D12 | 889 / 883 | 59.9 / 60.0 | 29.8 / 28.9 | 54 / 54 | 0 | 2.238 | 418.40 | 3.764 | 0 |
| C | Forward+ on Vulkan | 1064 / 1051 | 86.9 / 77.5 | 4.8 / 4.3 | 74 / 74 | 0 | 4.049 | 222.78 | 6.018 | 0 |
| C | Compatibility on OpenGL | 1035 / 1024 | 101.1 / 98.5 | 21.1 / 20.1 | 0 / 0 | 0 | 3.022 | 302.03 | 4.827 | 0 |

- **Start-up.** The warm medians of the time to a ready scene are 883 to 1059 ms. Each cold value is within
  75 ms of its warm median.
- **First frames** take 40.3 to 101.1 ms (cold values and warm medians); the longest are on Compatibility (93.9
  to 101.1 ms).
- **The warm-up contains a long frame on D3D12, cold and warm alike.** The worst warm-up frame is 21.5 to
  71.6 ms on the two D3D12 configurations (71.6 and 58.5 ms in the cold runs of B and C on Forward+), 2.9 to
  4.8 ms on Vulkan and 20.1 to 21.9 ms on Compatibility. It lies before the measured interval and enters no
  frame-time statistic.
- **Pipeline compilations.** The engine counts 74 before the measurement on Forward+ and 54 on Mobile, the same
  in cold and warm runs. On Compatibility the monitors read 0 (`docs/BENCHMARKING.md` section 11). No run
  compiled a pipeline inside its measured interval.
- **Inside the measured interval a cold run is not slower than its warm runs, except in two blocks:** A on
  Vulkan (cold p99 2.010 ms against a warm range of 1.920 to 1.938 ms) and B on Compatibility (2.894 against
  2.817 to 2.878 ms). No cold run had a frame over 33 ms in its measured interval; the longest measured frame
  of any cold run is 6.018 ms.

## 19. Equal work

### 19.1 Settings of the `high` profile that a configuration lacks

| Candidate | `context.quality.not_available` |
|---|---|
| Forward+ on D3D12 (incumbent) | [] |
| Mobile on D3D12 | ["ssao_enabled"] |
| Forward+ on Vulkan | [] |
| Compatibility on OpenGL | [] |

As in Phase 00, **Mobile ran every condition without SSAO** (TD-025 item 3). The protocol fixes the conditions
at `--quality=high`, so the numbers of sections 18 and 21 are used as measured.

### 19.2 Supplementary condition D: the same listed work on all four (outside TD-017)

The condition is `--preset=stress_heavy --render-scale=2.0 --quality=medium` on the same build and seed. The
`medium` profile has SSAO and screen-space anti-aliasing off. So no configuration lacks a listed setting:
`not_available` is empty in all 16 files, and the recorded `context.quality` is the same on all four
(`supplementary_tables.gd`: `configurations_with_other_settings=0`). Each configuration has one cold and
three warm runs, in `supplementary/` with their own `INDEX.md` (`COMMANDS.md` sections 4.1 to 4.5). These 16
files are not in `bench/INDEX.md`. Values copied from `supplementary_tables.md`:

| Configuration | Warm p99 ms: median (min–max) | Warm render GPU ms: median | p99 median minus incumbent, ms | Ranges overlap with the incumbent |
|---|---|---|---|---|
| Forward+ on D3D12 | 2.885 (2.863–2.902) | 1.8126 | – | – |
| Mobile on D3D12 | 2.159 (2.136–2.205) | 1.0750 | -0.726 | no |
| Forward+ on Vulkan | 2.777 (2.772–2.804) | 1.8002 | -0.108 | no |
| Compatibility on OpenGL | 2.913 (2.825–3.094) | 1.5046 | +0.028 | yes |

Read with the rule of item 5, as context only: no difference reaches 0.83 ms. The material leads of Mobile
(1.728 ms) and Compatibility (0.944 ms) in condition C exist at the `high` profile. At `medium` they become a
lead of 0.726 ms and a deficit of 0.028 ms. The two profiles differ in more than SSAO (MSAA 4x against 2x,
four shadow splits to 150 m against two to 100 m, atlas 4096 against 2048, filter quality 3 against 2), so
the change is not the cost of SSAO alone.

**Settings that differ between the configurations.** At `high`, one listed setting differs: SSAO, which
Mobile lacks (19.1). At `medium`, none differs. The harness does not list work that differs without being a
setting. On the greybox corridor and the editor binary, section 6.2 found that Forward+ runs a depth pre-pass
with an MSAA resolve that Mobile does not run, and a costlier glow. The probe of section 8 found a weaker glow
on Mobile (row 5), a weak SSAO on Compatibility (row 19) and other colours on Compatibility (row 20). None of
these was measured again on this corridor.

## 20. Captures of the same scenario moment

Each configuration's capture was written by its third warm run of condition A, on the exported release build,
after the measured interval, at scenario time 6.0 s = tick 360:
`development/autonomy/evidence/01-renderer-repeat/captures/<file prefix>.png`, each 1920x1080. All four were
opened in session 2 of the task. Since this task, the capture label of the stress corridor has a fourth line
that names the rendering method and driver, the build type and the engine
(`BenchStressCorridor.configuration_label()`; test
`test_the_capture_label_names_the_configuration_and_the_build`). Each picture reads
`renderer <method>/<driver> | exported build, release | engine 4.8-stable (official)` with its own method and
driver. In all four the race clock reads 00:03.000 and the speed 065 KM/H. Racers, train, hazards, crowd,
particles and HUD are at the same places, because the effects are pre-processed and frozen at the capture
(`docs/BENCHMARKING.md` section 16.4).

- **Forward+ on D3D12, Forward+ on Vulkan and Mobile on D3D12** give the same picture to the eye:
  composition, colours, shadows, the warm-coloured particle trails and their glow. Mobile ran without SSAO,
  and on this corridor no difference from that could be named by eye.
- **Compatibility on OpenGL: clearly different, as in Phase 00.** The 3D picture is lighter and less
  saturated. The right sidewalk and the stand are nearly white, the lit facades on the right are paler, and
  the track is a lighter blue-grey. The red racer reads as salmon. The particle trails are nearly white
  instead of yellow, peach, pink and blue, and the far end of the corridor washes out. Shapes, shadows and
  places are the same, and the racer shadows stand out more against the lighter track. The HUD, a 2D layer,
  looks the same in all four pictures.

A still picture cannot show motion, popping or parallax (09 step 5).

## 21. Application of TD-017, item by item (Phase 01)

**Item 1, incumbent and candidates.** As in section 16.

**Item 2, conditions.** A, B and C on the stress corridor, as in section 17: 1920x1080 root viewport, windowed,
VSync off, uncapped, seed 20261222, `--quality=high --warmup=5 --duration=20`, one cold and three warm runs
for each configuration in each condition.

**Item 3, validity.** `check_runs.gd` applied the rule to every file. All 48 carry the method and driver of
their configuration, a 1920x1080 root viewport, VSync `disabled`, `max_fps` 0 and `valid_render_measurement`
true. They also carry the intended preset, seed, quality, warm-up, duration, render scale, composition hash,
build type and user arguments (`COMMANDS.md` section 3.3: `RUN_INTEGRITY files=48 problems=0
not_counted=0`). No run is invalid, so the list of invalid runs with their reasons is empty. Every run file is
kept.

**Item 4, a candidate that cannot start or complete.** Did not occur. Every command ended with exit status 0
and `valid=true` at its first attempt, and no command was repeated. All four configurations are eligible on
the exported release build, so no editor-binary table exists.

**Item 5, materiality.** The threshold is 0.83 ms on the warm-run medians of p99 frame time, with ranges that do
not overlap:

| Condition | Candidate | p99 ms: median (min–max) | Incumbent p99 ms: median (min–max) | Candidate minus incumbent, ms | At least 0.83 ms apart | Ranges overlap | Material | Lower p99 median | 1 % low FPS median: candidate / incumbent |
|---|---|---|---|---|---|---|---|---|---|
| A | Mobile on D3D12 | 2.157 (2.093–2.171) | 2.627 (2.596–2.655) | -0.470 | no | no | no | candidate | 421.11 / 338.65 |
| A | Forward+ on Vulkan | 1.933 (1.920–1.938) | 2.627 (2.596–2.655) | -0.694 | no | no | no | candidate | 472.77 / 338.65 |
| A | Compatibility on OpenGL | 2.893 (2.871–2.952) | 2.627 (2.596–2.655) | +0.266 | no | no | no | incumbent | 310.95 / 338.65 |
| B | Mobile on D3D12 | 2.214 (2.186–2.228) | 2.591 (2.538–2.664) | -0.377 | no | no | no | candidate | 408.92 / 346.44 |
| B | Forward+ on Vulkan | 1.969 (1.930–2.009) | 2.591 (2.538–2.664) | -0.622 | no | no | no | candidate | 451.93 / 346.44 |
| B | Compatibility on OpenGL | 2.833 (2.817–2.878) | 2.591 (2.538–2.664) | +0.242 | no | no | no | incumbent | 310.16 / 346.44 |
| C | Mobile on D3D12 | 2.241 (2.241–2.275) | 3.969 (3.956–3.989) | -1.728 | yes | no | **yes, for the candidate** | candidate | 414.44 / 242.99 |
| C | Forward+ on Vulkan | 4.046 (3.952–4.074) | 3.969 (3.956–3.989) | +0.077 | no | yes | no | incumbent | 227.47 / 242.99 |
| C | Compatibility on OpenGL | 3.025 (3.017–3.032) | 3.969 (3.956–3.989) | -0.944 | yes | no | **yes, for the candidate** | candidate | 300.27 / 242.99 |

Two of the nine differences are material, both for a candidate in condition C. Per candidate:

- **Mobile on D3D12:** its advantage is material in C (-1.728 ms) and in no other condition (A -0.470 ms, B
  -0.377 ms).
- **Forward+ on Vulkan:** its advantage is material in no condition. It is ahead in A (-0.694 ms) and B
  (-0.622 ms), with ranges that do not overlap but below 0.83 ms, and behind in C (+0.077 ms, ranges
  overlapping).
- **Compatibility on OpenGL:** its advantage is material in C (-0.944 ms) only. It is behind in A (+0.266 ms)
  and B (+0.242 ms), below 0.83 ms, so the incumbent's advantage there is not material.

**Item 6, replacement.** The four measured conditions per candidate. "Valid runs" counts `cold + warm` runs
that pass item 3 and carry the intended conditions; the capability condition is not in this table.

| Candidate | Valid runs in A / B / C | Eligible (item 4) | Material advantage over the incumbent in | The incumbent's material advantage over it in | 1 % low FPS median not lower in each condition of its material advantage | The four measured conditions of item 6 hold | Lower p99 median than the incumbent in (item 10) |
|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1 + 3 / 1 + 3 / 1 + 3 | yes | – | – | – | – | – |
| Mobile on D3D12 | 1 + 3 / 1 + 3 / 1 + 3 | yes | C | none | yes | **yes** | A, B, C |
| Forward+ on Vulkan | 1 + 3 / 1 + 3 / 1 + 3 | yes | none | none | no material advantage | no | A, B |
| Compatibility on OpenGL | 1 + 3 / 1 + 3 / 1 + 3 | yes | C | none | yes | **yes** | C |

- **Forward+ on Vulkan does not replace the incumbent.** It has no material advantage in any condition, so the
  second condition fails.
- **Mobile on D3D12:** eligible. It has a material advantage in C (2.241 against 3.969 ms, ranges 2.241 to
  2.275 and 3.956 to 3.989), and the incumbent has no material advantage over it in any condition. In C its
  1 % low FPS median is 414.44 against 242.99, not lower. **The four measured conditions hold.**
- **Compatibility on OpenGL:** eligible. It has a material advantage in C (3.025 against 3.969 ms, ranges 3.017
  to 3.032 and 3.956 to 3.989), and the incumbent has no material advantage over it (A +0.266 ms, B
  +0.242 ms). In C its 1 % low FPS median is 300.27 against 242.99, not lower. **The four measured conditions
  hold.**
- **The fifth condition** reads: "every capability the approved look needs is shown by evidence to work on it
  (a capability marked unverified blocks replacement)". It does not hold for Mobile or for Compatibility
  (section 22.1):
  1. **The bake of lightmaps is unverified on every configuration**, and no recorded decision removes it from
     the needs. Section 12: "Without one of the two, item 6 blocks every candidate again."
  2. **The fade of visibility ranges** is absent on both (section 8, row 8). No scene judged in motion shows
     that the look can do without it, so that is unverified.
  3. **For Compatibility,** it is unverified that its colours can be brought to match the approved look
     (section 20).

  Each point alone blocks the candidate it concerns; point 1 blocks both. **Neither candidate replaces the
  incumbent.** "Otherwise the incumbent stays."

Stated plainly, as in section 10: the measured numbers alone would have let two candidates through item 6.
What stops the switch is the capability condition that TD-017 fixed before any measurement.

**Item 7, several candidates qualify.** Not applicable: no candidate qualifies. For the record, the medians of
condition B:

| Candidate | Condition B p99 ms: median (min–max) |
|---|---|
| Forward+ on D3D12 (incumbent) | 2.591 (2.538–2.664) |
| Mobile on D3D12 | 2.214 (2.186–2.228) |
| Forward+ on Vulkan | 1.969 (1.930–2.009) |
| Compatibility on OpenGL | 2.833 (2.817–2.878) |

Had the capability condition held for both candidates that met the measured conditions, item 7 would have
chosen Mobile on D3D12. Its B median of 2.214 ms is the lower one, against 2.833 ms. The two are 0.619 ms
apart, within 0.83 ms, and in that case the rule prefers the configuration on D3D12, which is again Mobile.

**Item 8, the incumbent is ineligible.** Not applicable: the incumbent is eligible.

**Item 9, capture wrapper.** The incumbent stays on D3D12, the driver of `tools/dev/capture`. The wrapper and
the project configuration keep matching, so the owner recommendation O-7 is not due. For the record, the
exported build wrote its captures on Vulkan and on OpenGL when `tools/dev/run_build` started it with
`--rendering-driver vulkan` or with `--rendering-driver opengl3 --rendering-method gl_compatibility` (section
20). Captures without the wrapper therefore work for both drivers on an exported build too.

**Item 10, repeat.** This is the repeat of Phase 01. A candidate has a lower p99 median than the incumbent in
these conditions: Mobile in A, B and C; Vulkan in A and B; Compatibility in C. Each candidate led in at least
one condition, so a later comparison again covers all four configurations. The triggers of section 12, items
1 to 5, still say when the comparison is due again, and the evidence that a replacement needs is still the
list of section 12. This addendum changes neither.

**Item 11, limits of the conclusion.** Section 22.3.

## 22. Capability conditions, decision, limits and evidence (Phase 01)

### 22.1 The capability conditions of section 12, one by one

| Condition of section 12 | Answer from this corridor | Marking and evidence |
|---|---|---|
| Lightmap bake | No bake exists in the project, and no task made one. No recorded decision says that the look bakes its static light into art and textures: `development/autonomy/DECISIONS.md` holds none (a search for "lightmap" and "bake" finds nothing), and TD-026 left that decision open. The stress corridor uses no lightmap | **unverified on all four.** By section 12, item 6 blocks every candidate again. Evidence: section 8 row 12; this section |
| Fade of visibility ranges (Mobile, Compatibility) | The corridor sets visibility ranges on its scenery clusters with the fade disabled on every configuration (`docs/BENCHMARKING.md` section 16.1), so all four draw the same hard switch at each range limit. This task made no sampled sequence in motion. So it is not shown whether the hard switch is visible at racing speed, or whether a fade by material or shader works on Mobile and Compatibility | **unverified.** The engine's own fade is absent on Mobile and Compatibility (section 8 row 8) |
| TAA, FSR, SSAO, screen-space anti-aliasing | No document or decision of the project makes the look depend on any of them: 08 and 09 name none (section 8). The corridor is drawn with MSAA 4x at `high` and MSAA 2x at `medium`, and MSAA works on all four (section 8 row 1). In the captures, Mobile without SSAO cannot be told apart from Forward+ with SSAO by eye | **None is needed by the look as it stands.** This is a reading of the documents and the captures, as in section 8, not a finding. A later decision that needs one of them excludes Mobile and Compatibility for that reason (section 11, consequence 4). Evidence: `captures/`, section 19.1 |
| Equal work | Condition D: the same listed settings on all four, and no difference of 0.83 ms. The settings that differ are listed in section 19.2 | Reported: `supplementary_tables.md`, `supplementary/INDEX.md` |
| Colours of Compatibility | At equal settings the picture is lighter and less saturated (section 20). Whether settings exist that bring it to the approved look was not examined | **unverified.** `captures/compatibility_opengl.png` beside `captures/forward_plus_d3d12.png` |
| Capture wrapper for another driver | No configuration on another driver is selected, so O-7 is not due. Captures without the wrapper worked on Vulkan and OpenGL in the exported build | Shown for the record: `captures/forward_plus_vulkan.png`, `captures/compatibility_opengl.png`; item 9 |

A candidate that depends on a capability marked unverified cannot be selected (TD-017, consequences). Both
candidates that met the measured conditions depend on the lightmap bake and on the fade of visibility ranges
or a substitute for it. Compatibility also depends on matching colours. All three are unverified.

### 22.2 Decision and consequences

**Decision.** The project keeps **Forward+ on D3D12**. TD-043 confirms TD-026. No rendering setting of
`project.godot` changes, `tests/project/` is not changed, and `export_presets.cfg` is not changed.

**Consequences.**

1. `tools/dev/capture` and the project configuration keep matching; visual evidence needs no other command form.
2. Task `01-performance-baseline` measures the Phase 01 baseline on Forward+ on D3D12, the configuration that
   this repeat confirms (section 12, "When"). It should know that on this corridor the incumbent spends 2.77 ms
   of GPU time at render scale 2.0, where Mobile spends 1.22 ms and Compatibility 1.99 ms, and that at `medium`
   Mobile's lead is 0.726 ms.
3. The evidence that would let a candidate through item 6 is unchanged from section 12: a lightmap bake or a
   recorded decision on baked light (owner or art pipeline), a sequence in motion for the visibility ranges,
   and matching colours for Compatibility. KI-060 of `docs/KNOWN_ISSUES.md` tracks it.
4. Two leads were consistent across the warm runs: Vulkan's lead at render scale 1.0 (0.622 to 0.694 ms) and
   Mobile's lead in all three conditions. Each is either below the threshold or blocked by the capability
   condition, and neither is a reason to act now.

### 22.3 Limits and unverified items

- **Stress corridor, reference PC, exported release build.** No conclusion goes beyond that. The corridor is a
  performance prototype with placeholder racers, generated textures, boxes and cards (`docs/BENCHMARKING.md`
  section 16.10). **No statement here says that the game meets a performance target of 09**, and none may be
  derived from frame times of a few milliseconds on this GPU.
- **One machine.** No midrange and no lower-spec measurement exists (KI-003, KI-004). Condition C is a proxy for
  GPU load on the same GPU.
- **Three warm runs** per cell; **fixed order** (incumbent, Mobile, Vulkan, Compatibility in each condition).
  The 12 runs of condition A on the first three configurations were made in another session than the other
  36: 80.9 s apart, with the same build and desktop.
- **Cold runs** are cold for the engine's shader cache only. **Render-time values** are read as milliseconds;
  no independent profiler confirmed the unit (KI-006).
- **The `high` profile is provisional**, and Mobile ran it without SSAO. **Memory** was not compared: an
  exported release build reports no process RAM (KI-027).
- **Unverified:** the bake of lightmaps on every configuration; the fade of visibility ranges in motion, or a
  substitute for it, on Mobile and Compatibility; whether the colours of Compatibility can be matched. The
  other unverified items of section 13 were not addressed by this task.
- Only the `benchmark` target of the boot hand-over was run on the four configurations; the race screen and
  the boot scene were not.

### 22.4 Evidence

All under `development/autonomy/evidence/01-renderer-repeat/`:

| File or folder | Content |
|---|---|
| `COMMANDS.md` | Every command with its output: baseline (1.1, 1.2), the capture label (1.3), the export (1.4), preflight (1.5), the 48 runs (2.1 to 2.12), copy, index and check (3), condition D (4), closing checks (5) |
| `bench/` | The 48 result files and `INDEX.md` (index tool) |
| `captures/` | `forward_plus_d3d12.png`, `mobile_d3d12.png`, `forward_plus_vulkan.png`, `compatibility_opengl.png` |
| `preflight/` | Four short runs, one per configuration (no measurements) |
| `supplementary/`, `supplementary_tables.gd`, `supplementary_tables.md` | The 16 runs of condition D with their own `INDEX.md`, the check and the table (outside TD-017) |
| `copy_exported_results.gd` | The byte-for-byte copy from `builds/renderer_repeat/results/` |
| `check_runs.gd`, `decision_tables.md` | The check of the 48 files against TD-017 item 3, the intended conditions and the log, and the tables of this addendum |

To re-derive the tables: `tools/dev/godot --headless -s
res://development/autonomy/evidence/01-renderer-repeat/check_runs.gd` rewrites `decision_tables.md` from the 48
files and checks that every table row stands unchanged below the heading of section 15.
