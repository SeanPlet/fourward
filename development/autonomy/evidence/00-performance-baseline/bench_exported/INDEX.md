# Benchmark run index

Folder: `res://development/autonomy/evidence/00-performance-baseline/bench_exported`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 7. Valid rendering measurements: 7. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (official), release build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `exported_high_cold1.json` | exported_high_cold1 | 2026-12-23T04:34:10 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | cold | valid | 13694 | 1.4605 | 1.405 | 1.841 | 2.337 | 3.519 | 395.98 | 0 | 0 | 0.4995 | 0.812 | 308 | 58867 | – |
| `exported_high_warm1.json` | exported_high_warm1 | 2026-12-23T04:34:44 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14375 | 1.3914 | 1.369 | 1.639 | 1.84 | 3.336 | 488.84 | 0 | 0 | 0.4612 | 0.8205 | 307 | 58872 | – |
| `exported_high_warm2.json` | exported_high_warm2 | 2026-12-23T04:35:10 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14199 | 1.4086 | 1.383 | 1.667 | 1.888 | 3.07 | 474.48 | 0 | 0 | 0.4645 | 0.828 | 308 | 58874 | – |
| `exported_high_warm3.json` | exported_high_warm3 | 2026-12-23T04:35:36 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14591 | 1.3708 | 1.345 | 1.643 | 1.874 | 3.437 | 483.3 | 0 | 0 | 0.4559 | 0.8321 | 308 | 58873 | – |
| `exported_proxy_scale2_warm1.json` | exported_proxy_scale2_warm1 | 2026-12-23T04:36:03 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 2 | warm | valid | 6394 | 3.1281 | 3.063 | 3.647 | 3.903 | 4.614 | 247.94 | 0 | 0 | 0.5122 | 2.6778 | 308 | 58851 | – |
| `exported_proxy_scale2_warm2.json` | exported_proxy_scale2_warm2 | 2026-12-23T04:36:29 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 2 | warm | valid | 6389 | 3.1304 | 3.063 | 3.634 | 3.903 | 4.438 | 248.16 | 0 | 0 | 0.5117 | 2.6812 | 307 | 58872 | – |
| `exported_proxy_scale2_warm3.json` | exported_proxy_scale2_warm3 | 2026-12-23T04:36:55 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 2 | warm | valid | 6359 | 3.1455 | 3.078 | 3.66 | 3.916 | 4.445 | 245.9 | 0 | 0 | 0.5125 | 2.6952 | 307 | 58868 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds. A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | representative | all | 1 | high | 1 | 20261222 | `d95c160cd165` | 5 | 20 | 3 | 1.3914 (1.3708–1.4086) | 1.369 (1.345–1.383) | 1.643 (1.639–1.667) | 1.874 (1.84–1.888) | 3.336 (3.07–3.437) | 483.3 (474.48–488.84) | 0 (0–0) | 0 (0–0) | 0.4612 (0.4559–0.4645) | 0.828 (0.8205–0.8321) | 308 (307–308) | 58873 (58872–58874) | `exported_high_warm1.json`, `exported_high_warm2.json`, `exported_high_warm3.json` |
| E1 | forward_plus | d3d12 | 1920x1080 | representative | all | 1 | high | 2 | 20261222 | `d95c160cd165` | 5 | 20 | 3 | 3.1304 (3.1281–3.1455) | 3.063 (3.063–3.078) | 3.647 (3.634–3.66) | 3.903 (3.903–3.916) | 4.445 (4.438–4.614) | 247.94 (245.9–248.16) | 0 (0–0) | 0 (0–0) | 0.5122 (0.5117–0.5125) | 2.6812 (2.6778–2.6952) | 307 (307–308) | 58868 (58851–58872) | `exported_proxy_scale2_warm1.json`, `exported_proxy_scale2_warm2.json`, `exported_proxy_scale2_warm3.json` |
