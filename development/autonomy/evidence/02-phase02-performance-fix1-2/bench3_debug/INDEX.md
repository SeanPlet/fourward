# Benchmark run index

Folder: `res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3_debug`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 4. Valid rendering measurements: 4. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (official), debug build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1.json` | races_debug_cold1 | 2026-12-26T18:57:17 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | cold | valid | 165237 | 1.9971 | 1.908 | 2.823 | 3.28 | 28.531 | 267.18 | 0 | 0 | 0.509 | 0.895 | 257 | 59984 | – |
| `races_debug_warm1.json` | races_debug_warm1 | 2026-12-26T19:03:00 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 166562 | 1.9813 | 1.895 | 2.804 | 3.26 | 24.396 | 268.36 | 0 | 0 | 0.5086 | 0.8958 | 257 | 59985 | – |
| `races_debug_warm2.json` | races_debug_warm2 | 2026-12-26T19:08:43 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 165164 | 1.998 | 1.911 | 2.818 | 3.283 | 23.61 | 267.41 | 0 | 0 | 0.5142 | 0.8945 | 257 | 59985 | – |
| `races_debug_warm3.json` | races_debug_warm3 | 2026-12-26T19:14:25 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 166525 | 1.9817 | 1.897 | 2.8 | 3.244 | 24.041 | 270.18 | 0 | 0 | 0.5057 | 0.8974 | 257 | 59985 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds, and the simulation, HUD, FLOW-effects and audio switches of the stress corridor (named in the layers cell when off). A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | stress_flow | all | 1 | high | 1 | 20261222 | `9ce9234277b4` | 0 | 330 | 3 | 1.9817 (1.9813–1.998) | 1.897 (1.895–1.911) | 2.804 (2.8–2.818) | 3.26 (3.244–3.283) | 24.041 (23.61–24.396) | 268.36 (267.41–270.18) | 0 (0–0) | 0 (0–0) | 0.5086 (0.5057–0.5142) | 0.8958 (0.8945–0.8974) | 257 (257–257) | 59985 (59985–59985) | `races_debug_warm1.json`, `races_debug_warm2.json`, `races_debug_warm3.json` |
