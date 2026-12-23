# Benchmark run index

Folder: `res://development/autonomy/evidence/GATE-00/bench`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 6. Valid rendering measurements: 6. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (steam), debug build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `gate_repro_density4_scale2_1.json` | gate00-d4s2-1 | 2026-12-23T09:04:42 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 4 | high (provisional) | 2 | warm | valid | 6134 | 3.261 | 3.209 | 3.735 | 3.943 | 4.372 | 246.79 | 0 | 0 | 0.7475 | 2.8063 | 397 | 209810 | – |
| `gate_repro_density4_scale2_2.json` | gate00-d4s2-2 | 2026-12-23T09:05:12 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 4 | high (provisional) | 2 | warm | valid | 6244 | 3.2032 | 3.146 | 3.683 | 3.904 | 4.336 | 250.26 | 0 | 0 | 0.7595 | 2.8054 | 397 | 209808 | – |
| `gate_repro_density4_scale2_3.json` | gate00-d4s2-3 | 2026-12-23T09:05:41 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 4 | high (provisional) | 2 | warm | valid | 6103 | 3.2775 | 3.224 | 3.751 | 3.982 | 4.395 | 243.59 | 0 | 0 | 0.7543 | 2.8272 | 397 | 209809 | – |
| `gate_repro_representative_1.json` | gate00-repro-1 | 2026-12-23T09:03:01 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14016 | 1.427 | 1.385 | 1.687 | 2.116 | 3.317 | 416.13 | 0 | 0 | 0.5069 | 0.8092 | 307 | 58873 | `gate_repro_representative_1.png` |
| `gate_repro_representative_2.json` | gate00-repro-2 | 2026-12-23T09:03:42 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14389 | 1.39 | 1.368 | 1.636 | 1.836 | 2.704 | 506.21 | 0 | 0 | 0.4797 | 0.8157 | 308 | 58873 | – |
| `gate_repro_representative_3.json` | gate00-repro-3 | 2026-12-23T09:04:11 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14007 | 1.4279 | 1.388 | 1.693 | 1.994 | 2.719 | 453.48 | 0 | 0 | 0.5058 | 0.8217 | 308 | 58873 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds. A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | representative | all | 4 | high | 2 | 20261222 | `6a7d6f8ffee9` | 5 | 20 | 3 | 3.261 (3.2032–3.2775) | 3.209 (3.146–3.224) | 3.735 (3.683–3.751) | 3.943 (3.904–3.982) | 4.372 (4.336–4.395) | 246.79 (243.59–250.26) | 0 (0–0) | 0 (0–0) | 0.7543 (0.7475–0.7595) | 2.8063 (2.8054–2.8272) | 397 (397–397) | 209809 (209808–209810) | `gate_repro_density4_scale2_1.json`, `gate_repro_density4_scale2_2.json`, `gate_repro_density4_scale2_3.json` |
| E1 | forward_plus | d3d12 | 1920x1080 | representative | all | 1 | high | 1 | 20261222 | `d95c160cd165` | 5 | 20 | 3 | 1.427 (1.39–1.4279) | 1.385 (1.368–1.388) | 1.687 (1.636–1.693) | 1.994 (1.836–2.116) | 2.719 (2.704–3.317) | 453.48 (416.13–506.21) | 0 (0–0) | 0 (0–0) | 0.5058 (0.4797–0.5069) | 0.8157 (0.8092–0.8217) | 308 (307–308) | 58873 (58873–58873) | `gate_repro_representative_1.json`, `gate_repro_representative_2.json`, `gate_repro_representative_3.json` |
