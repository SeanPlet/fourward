# Benchmark run index

Folder: `res://development/autonomy/evidence/00-benchmark-harness/bench`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 10. Valid rendering measurements: 9. Invalid: 1. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (steam), debug build
- **E2**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; –, driver –; Godot 4.8-stable (steam), debug build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `args_heavy_cold.json` | args-heavy-cold | 2026-12-22T18:54:20 | E1 | forward_plus / d3d12 | 1920x1080 | heavy | all | 1.5 | medium (provisional) | 2 | cold | valid | 2326 | 2.1504 | 2.108 | 2.555 | 2.787 | 3.305 | 346.67 | 0 | 0 | 0.5483 | 1.7559 | 303 | 125286 | `args_heavy_cold.png` |
| `args_raw_samples.json` | args-raw-samples | 2026-12-22T18:54:38 | E1 | forward_plus / d3d12 | 1920x1080 | representative | track,racers,fx | 1 | low (provisional) | 1 | unspecified | valid | 1525 | 0.656 | 0.625 | 0.842 | 0.971 | 1.344 | 934.58 | 0 | 0 | 0.164 | 0.2415 | 66 | 6680 | – |
| `headless_invalid.json` | headless | 2026-12-22T18:53:25 | E2 | forward_plus / d3d12 | 64x64 | representative | all | 1 | high (provisional) | 1 | unspecified | **INVALID**: headless display server: nothing is rendered | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| `smoke_representative.json` | smoke | 2026-12-22T18:49:17 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14184 | 1.4101 | 1.377 | 1.702 | 1.993 | 3.232 | 436.27 | 0 | 0 | 0.4819 | 0.8089 | 308 | 58873 | `smoke_representative.png` |
| `smoke_representative_repeat.json` | smoke-repeat | 2026-12-22T18:50:48 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14362 | 1.3927 | 1.365 | 1.669 | 1.88 | 3.08 | 477.72 | 0 | 0 | 0.4793 | 0.8124 | 307 | 58866 | – |
| `smoke_representative_repeat_2.json` | smoke-repeat-2 | 2026-12-22T19:00:49 | E1 | forward_plus / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 14369 | 1.392 | 1.364 | 1.666 | 1.955 | 3.815 | 432.07 | 0 | 0 | 0.4753 | 0.8099 | 308 | 58867 | – |
| `smoke_track_only.json` | smoke-track | 2026-12-22T18:52:58 | E1 | forward_plus / d3d12 | 1920x1080 | representative | track | 1 | high (provisional) | 1 | warm | valid | 22322 | 0.896 | 0.867 | 1.223 | 1.329 | 1.968 | 696.91 | 0 | 0 | 0.1985 | 0.693 | 61 | 2432 | – |
| `start_compatibility_opengl.json` | start-compatibility-opengl | 2026-12-22T18:53:56 | E1 | gl_compatibility / opengl3 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 2576 | 1.9414 | 1.89 | 2.276 | 2.783 | 4.21 | 322.93 | 0 | 0 | 1.5936 | 0.6421 | 678 | 59702 | `start_compatibility_opengl.png` |
| `start_forward_plus_vulkan.json` | start-forward-plus-vulkan | 2026-12-22T18:53:44 | E1 | forward_plus / vulkan | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 4682 | 1.068 | 1.03 | 1.373 | 1.599 | 1.934 | 595.39 | 0 | 0 | 0.4987 | 0.823 | 312 | 59680 | `start_forward_plus_vulkan.png` |
| `start_mobile_d3d12.json` | start-mobile-d3d12 | 2026-12-22T18:53:32 | E1 | mobile / d3d12 | 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid | 3859 | 1.2957 | 1.275 | 1.531 | 1.743 | 2.593 | 521.06 | 0 | 0 | 0.46 | 0.3532 | 586 | 59702 | `start_mobile_d3d12.png` |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds. A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | representative | all | 1 | high | 1 | 20261222 | `d95c160cd165` | 5 | 20 | 3 | 1.3927 (1.392–1.4101) | 1.365 (1.364–1.377) | 1.669 (1.666–1.702) | 1.955 (1.88–1.993) | 3.232 (3.08–3.815) | 436.27 (432.07–477.72) | 0 (0–0) | 0 (0–0) | 0.4793 (0.4753–0.4819) | 0.8099 (0.8089–0.8124) | 308 (307–308) | 58867 (58866–58873) | `smoke_representative.json`, `smoke_representative_repeat.json`, `smoke_representative_repeat_2.json` |
| E1 | forward_plus | d3d12 | 1920x1080 | representative | track | 1 | high | 1 | 20261222 | `b19401d9a87c` | 5 | 20 | 1 (needs 3) | 0.896 (0.896–0.896) | 0.867 (0.867–0.867) | 1.223 (1.223–1.223) | 1.329 (1.329–1.329) | 1.968 (1.968–1.968) | 696.91 (696.91–696.91) | 0 (0–0) | 0 (0–0) | 0.1985 (0.1985–0.1985) | 0.693 (0.693–0.693) | 61 (61–61) | 2432 (2432–2432) | `smoke_track_only.json` |
| E1 | gl_compatibility | opengl3 | 1920x1080 | representative | all | 1 | high | 1 | 20261222 | `d95c160cd165` | 2 | 5 | 1 (needs 3) | 1.9414 (1.9414–1.9414) | 1.89 (1.89–1.89) | 2.276 (2.276–2.276) | 2.783 (2.783–2.783) | 4.21 (4.21–4.21) | 322.93 (322.93–322.93) | 0 (0–0) | 0 (0–0) | 1.5936 (1.5936–1.5936) | 0.6421 (0.6421–0.6421) | 678 (678–678) | 59702 (59702–59702) | `start_compatibility_opengl.json` |
| E1 | forward_plus | vulkan | 1920x1080 | representative | all | 1 | high | 1 | 20261222 | `d95c160cd165` | 2 | 5 | 1 (needs 3) | 1.068 (1.068–1.068) | 1.03 (1.03–1.03) | 1.373 (1.373–1.373) | 1.599 (1.599–1.599) | 1.934 (1.934–1.934) | 595.39 (595.39–595.39) | 0 (0–0) | 0 (0–0) | 0.4987 (0.4987–0.4987) | 0.823 (0.823–0.823) | 312 (312–312) | 59680 (59680–59680) | `start_forward_plus_vulkan.json` |
| E1 | mobile | d3d12 | 1920x1080 | representative | all | 1 | high | 1 | 20261222 | `d95c160cd165` | 2 | 5 | 1 (needs 3) | 1.2957 (1.2957–1.2957) | 1.275 (1.275–1.275) | 1.531 (1.531–1.531) | 1.743 (1.743–1.743) | 2.593 (2.593–2.593) | 521.06 (521.06–521.06) | 0 (0–0) | 0 (0–0) | 0.46 (0.46–0.46) | 0.3532 (0.3532–0.3532) | 586 (586–586) | 59702 (59702–59702) | `start_mobile_d3d12.json` |
