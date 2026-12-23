# Benchmark run index

Folder: `res://development/autonomy/evidence/00-renderer-selection/supplementary`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 8. Valid rendering measurements: 8. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (steam), debug build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `supp_forward_plus_d3d12_d_heavy_scale2_medium_cold1.json` | supp_forward_plus_d3d12_d_heavy_scale2_medium_cold1 | 2026-12-22T23:39:08 | E1 | forward_plus / d3d12 | 1920x1080 | heavy | all | 1 | medium (provisional) | 2 | cold | valid | 9566 | 2.0909 | 2.049 | 2.485 | 2.71 | 3.632 | 352.63 | 0 | 0 | 0.498 | 1.7029 | 287 | 84212 | – |
| `supp_forward_plus_d3d12_d_heavy_scale2_medium_warm1.json` | supp_forward_plus_d3d12_d_heavy_scale2_medium_warm1 | 2026-12-22T23:39:35 | E1 | forward_plus / d3d12 | 1920x1080 | heavy | all | 1 | medium (provisional) | 2 | warm | valid | 9417 | 2.1239 | 2.078 | 2.532 | 2.746 | 3.276 | 351.25 | 0 | 0 | 0.4985 | 1.7313 | 287 | 84213 | – |
| `supp_forward_plus_d3d12_d_heavy_scale2_medium_warm2.json` | supp_forward_plus_d3d12_d_heavy_scale2_medium_warm2 | 2026-12-22T23:40:01 | E1 | forward_plus / d3d12 | 1920x1080 | heavy | all | 1 | medium (provisional) | 2 | warm | valid | 9360 | 2.1369 | 2.094 | 2.538 | 2.73 | 3.061 | 355.46 | 0 | 0 | 0.4795 | 1.7473 | 287 | 84212 | – |
| `supp_forward_plus_d3d12_d_heavy_scale2_medium_warm3.json` | supp_forward_plus_d3d12_d_heavy_scale2_medium_warm3 | 2026-12-22T23:40:28 | E1 | forward_plus / d3d12 | 1920x1080 | heavy | all | 1 | medium (provisional) | 2 | warm | valid | 9364 | 2.1359 | 2.096 | 2.54 | 2.758 | 3.565 | 351.35 | 0 | 0 | 0.4801 | 1.7466 | 287 | 84213 | – |
| `supp_mobile_d3d12_d_heavy_scale2_medium_cold1.json` | supp_mobile_d3d12_d_heavy_scale2_medium_cold1 | 2026-12-22T23:40:54 | E1 | mobile / d3d12 | 1920x1080 | heavy | all | 1 | medium (provisional) | 2 | cold | valid | 12179 | 1.6423 | 1.596 | 1.933 | 2.362 | 3.752 | 366.93 | 0 | 0 | 0.6065 | 1.0173 | 924 | 84213 | – |
| `supp_mobile_d3d12_d_heavy_scale2_medium_warm1.json` | supp_mobile_d3d12_d_heavy_scale2_medium_warm1 | 2026-12-22T23:41:21 | E1 | mobile / d3d12 | 1920x1080 | heavy | all | 1 | medium (provisional) | 2 | warm | valid | 12209 | 1.6382 | 1.606 | 1.93 | 2.166 | 3.876 | 398.91 | 0 | 0 | 0.577 | 1.0314 | 924 | 84212 | – |
| `supp_mobile_d3d12_d_heavy_scale2_medium_warm2.json` | supp_mobile_d3d12_d_heavy_scale2_medium_warm2 | 2026-12-22T23:41:47 | E1 | mobile / d3d12 | 1920x1080 | heavy | all | 1 | medium (provisional) | 2 | warm | valid | 12130 | 1.6489 | 1.6 | 1.945 | 2.511 | 3.766 | 349.61 | 0 | 0 | 0.6058 | 1.0334 | 924 | 84212 | – |
| `supp_mobile_d3d12_d_heavy_scale2_medium_warm3.json` | supp_mobile_d3d12_d_heavy_scale2_medium_warm3 | 2026-12-22T23:42:13 | E1 | mobile / d3d12 | 1920x1080 | heavy | all | 1 | medium (provisional) | 2 | warm | valid | 12204 | 1.6388 | 1.601 | 1.944 | 2.196 | 3.894 | 389.87 | 0 | 0 | 0.5791 | 1.0358 | 924 | 84213 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds. A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | heavy | all | 1 | medium | 2 | 20261222 | `d3e12cf57f9d` | 5 | 20 | 3 | 2.1359 (2.1239–2.1369) | 2.094 (2.078–2.096) | 2.538 (2.532–2.54) | 2.746 (2.73–2.758) | 3.276 (3.061–3.565) | 351.35 (351.25–355.46) | 0 (0–0) | 0 (0–0) | 0.4801 (0.4795–0.4985) | 1.7466 (1.7313–1.7473) | 287 (287–287) | 84213 (84212–84213) | `supp_forward_plus_d3d12_d_heavy_scale2_medium_warm1.json`, `supp_forward_plus_d3d12_d_heavy_scale2_medium_warm2.json`, `supp_forward_plus_d3d12_d_heavy_scale2_medium_warm3.json` |
| E1 | mobile | d3d12 | 1920x1080 | heavy | all | 1 | medium | 2 | 20261222 | `d3e12cf57f9d` | 5 | 20 | 3 | 1.6388 (1.6382–1.6489) | 1.601 (1.6–1.606) | 1.944 (1.93–1.945) | 2.196 (2.166–2.511) | 3.876 (3.766–3.894) | 389.87 (349.61–398.91) | 0 (0–0) | 0 (0–0) | 0.5791 (0.577–0.6058) | 1.0334 (1.0314–1.0358) | 924 (924–924) | 84212 (84212–84213) | `supp_mobile_d3d12_d_heavy_scale2_medium_warm1.json`, `supp_mobile_d3d12_d_heavy_scale2_medium_warm2.json`, `supp_mobile_d3d12_d_heavy_scale2_medium_warm3.json` |
