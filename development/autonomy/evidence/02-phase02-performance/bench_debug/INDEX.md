# Benchmark run index

Folder: `res://development/autonomy/evidence/02-phase02-performance/bench_debug`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 4. Valid rendering measurements: 4. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (official), debug build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1.json` | races_debug_cold1 | 2026-12-26T06:18:20 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | cold | valid | 167208 | 1.9736 | 1.865 | 2.798 | 3.356 | 24.508 | 263.41 | 0 | 0 | 0.4836 | 0.8914 | 248 | 58149 | – |
| `races_debug_warm1.json` | races_debug_warm1 | 2026-12-26T06:23:55 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 167407 | 1.9712 | 1.866 | 2.792 | 3.345 | 32.2 | 262.39 | 0 | 0 | 0.4873 | 0.8916 | 248 | 58150 | – |
| `races_debug_warm2.json` | races_debug_warm2 | 2026-12-26T06:29:31 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 166819 | 1.9782 | 1.871 | 2.807 | 3.364 | 35.238 | 262.76 | 1 | 0 | 0.4895 | 0.8912 | 248 | 58149 | – |
| `races_debug_warm3.json` | races_debug_warm3 | 2026-12-26T06:35:19 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 167653 | 1.9684 | 1.862 | 2.796 | 3.351 | 36.079 | 263.74 | 1 | 0 | 0.4869 | 0.8915 | 248 | 58149 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds, and the simulation, HUD, FLOW-effects and audio switches of the stress corridor (named in the layers cell when off). A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | stress_flow | all | 1 | high | 1 | 20261222 | `9ce9234277b4` | 0 | 330 | 3 | 1.9712 (1.9684–1.9782) | 1.866 (1.862–1.871) | 2.796 (2.792–2.807) | 3.351 (3.345–3.364) | 35.238 (32.2–36.079) | 262.76 (262.39–263.74) | 1 (0–1) | 0 (0–0) | 0.4873 (0.4869–0.4895) | 0.8915 (0.8912–0.8916) | 248 (248–248) | 58149 (58149–58150) | `races_debug_warm1.json`, `races_debug_warm2.json`, `races_debug_warm3.json` |
