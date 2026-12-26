# Benchmark run index

Folder: `res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench_debug`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 4. Valid rendering measurements: 4. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (official), debug build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1.json` | races_debug_cold1 | 2026-12-26T10:39:47 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | cold | valid | 146543 | 2.2519 | 2.176 | 3.211 | 3.757 | 32.098 | 236.13 | 0 | 0 | 0.5066 | 0.8913 | 259 | 59981 | – |
| `races_debug_warm1.json` | races_debug_warm1 | 2026-12-26T10:45:19 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 146030 | 2.2598 | 2.179 | 3.231 | 3.802 | 33.724 | 231.88 | 1 | 0 | 0.5079 | 0.8922 | 259 | 59982 | – |
| `races_debug_warm2.json` | races_debug_warm2 | 2026-12-26T10:51:01 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 146571 | 2.2515 | 2.178 | 3.213 | 3.757 | 32.776 | 236.41 | 0 | 0 | 0.5066 | 0.8921 | 259 | 59982 | – |
| `races_debug_warm3.json` | races_debug_warm3 | 2026-12-26T10:56:33 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all | 1 | high (provisional) | 1 | warm | valid | 146535 | 2.252 | 2.179 | 3.203 | 3.771 | 30.721 | 236.12 | 0 | 0 | 0.5074 | 0.8927 | 259 | 59982 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds, and the simulation, HUD, FLOW-effects and audio switches of the stress corridor (named in the layers cell when off). A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | stress_flow | all | 1 | high | 1 | 20261222 | `9ce9234277b4` | 0 | 330 | 3 | 2.252 (2.2515–2.2598) | 2.179 (2.178–2.179) | 3.213 (3.203–3.231) | 3.771 (3.757–3.802) | 32.776 (30.721–33.724) | 236.12 (231.88–236.41) | 0 (0–1) | 0 (0–0) | 0.5074 (0.5066–0.5079) | 0.8922 (0.8921–0.8927) | 259 (259–259) | 59982 (59982–59982) | `races_debug_warm1.json`, `races_debug_warm2.json`, `races_debug_warm3.json` |
