# Benchmark run index

Folder: `res://development/autonomy/evidence/01-stress-corridor/bench_export_debug`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 1. Valid rendering measurements: 1. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (official), debug build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `growth_60s_representative.json` | export-debug-growth-60s | 2026-12-25T00:20:23 | E1 | forward_plus / d3d12 | 1920x1080 | stress_representative | all | 1 | high (provisional) | 1 | warm | valid | 37128 | 1.6161 | 1.552 | 2.294 | 2.646 | 6.465 | 335.97 | 0 | 0 | 0.4512 | 0.8841 | 236 | 57912 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds, and the simulation and HUD switches of the stress corridor (named in the layers cell when off). A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | stress_representative | all | 1 | high | 1 | 20261222 | `9ce9234277b4` | 5 | 60 | 1 (needs 3) | 1.6161 (1.6161–1.6161) | 1.552 (1.552–1.552) | 2.294 (2.294–2.294) | 2.646 (2.646–2.646) | 6.465 (6.465–6.465) | 335.97 (335.97–335.97) | 0 (0–0) | 0 (0–0) | 0.4512 (0.4512–0.4512) | 0.8841 (0.8841–0.8841) | 236 (236–236) | 57912 (57912–57912) | `growth_60s_representative.json` |
