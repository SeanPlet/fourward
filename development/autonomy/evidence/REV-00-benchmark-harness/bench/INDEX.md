# Benchmark run index

Folder: `res://development/autonomy/evidence/REV-00-benchmark-harness/bench`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 3. Valid rendering measurements: 2. Invalid: 1. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; –, driver –; Godot 4.8-stable (steam), debug build
- **E2**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (steam), debug build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `rev_headless_invalid.json` | rev-headless | 2026-12-22T19:35:55 | E1 | forward_plus / d3d12 | 64x64 | representative | all | 1 | high (provisional) | 1 | unspecified | **INVALID**: headless display server: nothing is rendered | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| `rev_smoke_representative.json` | smoke | 2026-12-22T19:33:57 | E2 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14028 | 1.4257 | 1.381 | 1.7 | 2.096 | 3.411 | 416.99 | 0 | 0 | 0.5075 | 0.808 | 308 | 58874 | `rev_smoke_representative.png` |
| `rev_track_only.json` | rev-track | 2026-12-22T19:36:06 | E2 | forward_plus / d3d12 | 1920x1080 | representative | track | 1 | high (provisional) | 1 | warm | valid | 5612 | 0.8911 | 0.862 | 1.219 | 1.326 | 2.06 | 694.65 | 0 | 0 | 0.2008 | 0.6857 | 62 | 2495 | `rev_track_only.png` |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds. A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E2 | forward_plus | d3d12 | 1920x1080 | representative | all | 1 | high | 1 | 20261222 | `d95c160cd165` | 5 | 20 | 1 (needs 3) | 1.4257 (1.4257–1.4257) | 1.381 (1.381–1.381) | 1.7 (1.7–1.7) | 2.096 (2.096–2.096) | 3.411 (3.411–3.411) | 416.99 (416.99–416.99) | 0 (0–0) | 0 (0–0) | 0.5075 (0.5075–0.5075) | 0.808 (0.808–0.808) | 308 (308–308) | 58874 (58874–58874) | `rev_smoke_representative.json` |
| E2 | forward_plus | d3d12 | 1920x1080 | representative | track | 1 | high | 1 | 20261222 | `b19401d9a87c` | 2 | 5 | 1 (needs 3) | 0.8911 (0.8911–0.8911) | 0.862 (0.862–0.862) | 1.219 (1.219–1.219) | 1.326 (1.326–1.326) | 2.06 (2.06–2.06) | 694.65 (694.65–694.65) | 0 (0–0) | 0 (0–0) | 0.2008 (0.2008–0.2008) | 0.6857 (0.6857–0.6857) | 62 (62–62) | 2495 (2495–2495) | `rev_track_only.json` |
