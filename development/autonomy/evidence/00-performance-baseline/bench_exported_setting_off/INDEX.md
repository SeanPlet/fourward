# Benchmark run index

Folder: `res://development/autonomy/evidence/00-performance-baseline/bench_exported_setting_off`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 6. Valid rendering measurements: 6. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (official), release build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `exported_setting_off_scale1_warm1.json` | exported_setting_off_scale1_warm1 | 2026-12-23T05:12:05 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 13802 | 1.4491 | 1.391 | 1.773 | 2.477 | 3.836 | 353.25 | 0 | 0 | 0.4974 | 0.8255 | 308 | 58874 | – |
| `exported_setting_off_scale1_warm2.json` | exported_setting_off_scale1_warm2 | 2026-12-23T05:12:33 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14382 | 1.3907 | 1.362 | 1.65 | 1.916 | 3.531 | 452.53 | 0 | 0 | 0.4653 | 0.8374 | 308 | 58874 | – |
| `exported_setting_off_scale1_warm3.json` | exported_setting_off_scale1_warm3 | 2026-12-23T05:12:59 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14398 | 1.3891 | 1.357 | 1.662 | 1.976 | 3.357 | 432.25 | 0 | 0 | 0.4616 | 0.8412 | 308 | 58874 | `exported_setting_off_scale1_warm3.png` |
| `exported_setting_off_scale2_warm1.json` | exported_setting_off_scale2_warm1 | 2026-12-23T05:13:26 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 2 | warm | valid | 6406 | 3.1221 | 3.056 | 3.628 | 3.887 | 4.413 | 249.03 | 0 | 0 | 0.5092 | 2.675 | 307 | 58874 | – |
| `exported_setting_off_scale2_warm2.json` | exported_setting_off_scale2_warm2 | 2026-12-23T05:13:53 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 2 | warm | valid | 6390 | 3.1299 | 3.064 | 3.648 | 3.911 | 4.538 | 246.05 | 0 | 0 | 0.5108 | 2.6805 | 308 | 58874 | – |
| `exported_setting_off_scale2_warm3.json` | exported_setting_off_scale2_warm3 | 2026-12-23T05:14:19 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 2 | warm | valid | 6385 | 3.1326 | 3.068 | 3.63 | 3.897 | 4.431 | 246.48 | 0 | 0 | 0.5126 | 2.6831 | 308 | 58868 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds. A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | representative | all | 1 | high | 1 | 20261222 | `d95c160cd165` | 5 | 20 | 3 | 1.3907 (1.3891–1.4491) | 1.362 (1.357–1.391) | 1.662 (1.65–1.773) | 1.976 (1.916–2.477) | 3.531 (3.357–3.836) | 432.25 (353.25–452.53) | 0 (0–0) | 0 (0–0) | 0.4653 (0.4616–0.4974) | 0.8374 (0.8255–0.8412) | 308 (308–308) | 58874 (58874–58874) | `exported_setting_off_scale1_warm1.json`, `exported_setting_off_scale1_warm2.json`, `exported_setting_off_scale1_warm3.json` |
| E1 | forward_plus | d3d12 | 1920x1080 | representative | all | 1 | high | 2 | 20261222 | `d95c160cd165` | 5 | 20 | 3 | 3.1299 (3.1221–3.1326) | 3.064 (3.056–3.068) | 3.63 (3.628–3.648) | 3.897 (3.887–3.911) | 4.431 (4.413–4.538) | 246.48 (246.05–249.03) | 0 (0–0) | 0 (0–0) | 0.5108 (0.5092–0.5126) | 2.6805 (2.675–2.6831) | 308 (307–308) | 58874 (58868–58874) | `exported_setting_off_scale2_warm1.json`, `exported_setting_off_scale2_warm2.json`, `exported_setting_off_scale2_warm3.json` |
