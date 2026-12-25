# Benchmark run index

Folder: `res://development/autonomy/evidence/01-performance-baseline/bench_debug`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 4. Valid rendering measurements: 4. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (official), debug build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1.json` | races_debug_cold1 | 2026-12-25T04:17:43 | E1 | forward_plus / d3d12 | 1920x1080 | stress_representative | all | 1 | high (provisional) | 1 | cold | valid | 200081 | 1.6493 | 1.584 | 2.328 | 2.717 | 36.508 | 327.34 | 1 | 0 | 0.4562 | 0.9016 | 239 | 57818 | – |
| `races_debug_warm1.json` | races_debug_warm1 | 2026-12-25T04:25:05 | E1 | forward_plus / d3d12 | 1920x1080 | stress_representative | all | 1 | high (provisional) | 1 | warm | valid | 199266 | 1.6561 | 1.586 | 2.341 | 2.772 | 23.854 | 314.04 | 0 | 0 | 0.4556 | 0.8951 | 239 | 57821 | – |
| `races_debug_warm2.json` | races_debug_warm2 | 2026-12-25T04:30:48 | E1 | forward_plus / d3d12 | 1920x1080 | stress_representative | all | 1 | high (provisional) | 1 | warm | valid | 198334 | 1.6639 | 1.593 | 2.348 | 2.783 | 31.54 | 314.11 | 0 | 0 | 0.4577 | 0.8997 | 239 | 57819 | – |
| `races_debug_warm3.json` | races_debug_warm3 | 2026-12-25T04:36:29 | E1 | forward_plus / d3d12 | 1920x1080 | stress_representative | all | 1 | high (provisional) | 1 | warm | valid | 200243 | 1.648 | 1.583 | 2.326 | 2.711 | 26.463 | 327.26 | 0 | 0 | 0.4557 | 0.9001 | 239 | 57818 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds, and the simulation and HUD switches of the stress corridor (named in the layers cell when off). A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | stress_representative | all | 1 | high | 1 | 20261222 | `9ce9234277b4` | 0 | 330 | 3 | 1.6561 (1.648–1.6639) | 1.586 (1.583–1.593) | 2.341 (2.326–2.348) | 2.772 (2.711–2.783) | 26.463 (23.854–31.54) | 314.11 (314.04–327.26) | 0 (0–0) | 0 (0–0) | 0.4557 (0.4556–0.4577) | 0.8997 (0.8951–0.9001) | 239 (239–239) | 57819 (57818–57821) | `races_debug_warm1.json`, `races_debug_warm2.json`, `races_debug_warm3.json` |
