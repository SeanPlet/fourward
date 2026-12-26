# Benchmark run index

Folder: `res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2_debug`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 4. Valid rendering measurements: 4. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (official), debug build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1.json` | races_debug_cold1 | 2026-12-26T14:03:10 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | cold | valid | 156789 | 2.1047 | 2.024 | 2.983 | 3.482 | 23.648 | 250.16 | 0 | 0 | 0.5129 | 0.8932 | 259 | 59982 | – |
| `races_debug_warm1.json` | races_debug_warm1 | 2026-12-26T14:08:42 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 158468 | 2.0824 | 2.006 | 2.937 | 3.408 | 24.444 | 258.31 | 0 | 0 | 0.5065 | 0.8944 | 259 | 59982 | – |
| `races_debug_warm2.json` | races_debug_warm2 | 2026-12-26T14:14:34 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 158049 | 2.088 | 2.012 | 2.939 | 3.432 | 36.427 | 254.76 | 1 | 0 | 0.5101 | 0.8926 | 259 | 59983 | – |
| `races_debug_warm3.json` | races_debug_warm3 | 2026-12-26T14:20:06 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 158447 | 2.0827 | 2.006 | 2.943 | 3.438 | 55.512 | 255.14 | 1 | 1 | 0.5075 | 0.8953 | 259 | 59983 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds, and the simulation, HUD, FLOW-effects and audio switches of the stress corridor (named in the layers cell when off). A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | stress_flow | all | 1 | high | 1 | 20261222 | `9ce9234277b4` | 0 | 330 | 3 | 2.0827 (2.0824–2.088) | 2.006 (2.006–2.012) | 2.939 (2.937–2.943) | 3.432 (3.408–3.438) | 36.427 (24.444–55.512) | 255.14 (254.76–258.31) | 1 (0–1) | 0 (0–1) | 0.5075 (0.5065–0.5101) | 0.8944 (0.8926–0.8953) | 259 (259–259) | 59983 (59982–59983) | `races_debug_warm1.json`, `races_debug_warm2.json`, `races_debug_warm3.json` |
