# Benchmark run index

Folder: `res://development/autonomy/evidence/02-phase02-performance/bench_r15`. Written by `scripts/benchmark/tools/index_results.gd` (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.

Result files: 12. Valid rendering measurements: 12. Invalid: 0. Unreadable: 0.

## Machines and engine builds

- **E1**: Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores, 31.9 GiB RAM; Windows 10.0.19045; NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147; Godot 4.8-stable (official), release build

## Runs

A run marked **INVALID** is not a rendering measurement (for example a headless run). It is listed so that no file is hidden; its numbers are not shown and it is never aggregated.

| File | Label | Started (UTC) | Env | Renderer | Viewport | Preset | Layers | Density | Quality | Render scale | Run kind | Validity | Frames | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Capture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `d4_layers_10_flow_fx_cold1.json` | d4_layers_10_flow_fx_cold1 | 2026-12-26T07:04:44 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all; audio off | 4 | high (provisional) | 1 | cold | valid | 10467 | 1.9108 | 1.812 | 2.65 | 3.172 | 5.319 | 279.03 | 0 | 0 | 0.4943 | 0.9531 | 274 | 116900 | – |
| `d4_layers_10_flow_fx_warm1.json` | d4_layers_10_flow_fx_warm1 | 2026-12-26T07:05:14 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all; audio off | 4 | high (provisional) | 1 | warm | valid | 10579 | 1.8908 | 1.796 | 2.596 | 3.039 | 4.77 | 297.87 | 0 | 0 | 0.4907 | 0.9548 | 274 | 116900 | – |
| `d4_layers_10_flow_fx_warm2.json` | d4_layers_10_flow_fx_warm2 | 2026-12-26T07:05:45 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all; audio off | 4 | high (provisional) | 1 | warm | valid | 10439 | 1.916 | 1.813 | 2.657 | 3.139 | 5.335 | 281.28 | 0 | 0 | 0.4941 | 0.9552 | 274 | 116941 | – |
| `d4_layers_10_flow_fx_warm3.json` | d4_layers_10_flow_fx_warm3 | 2026-12-26T07:06:16 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all; audio off | 4 | high (provisional) | 1 | warm | valid | 10490 | 1.9067 | 1.807 | 2.63 | 3.088 | 5.085 | 295.61 | 0 | 0 | 0.4972 | 0.9578 | 274 | 116901 | – |
| `d4_layers_9_fx_cold1.json` | d4_layers_9_fx_cold1 | 2026-12-26T07:02:40 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all; FLOW effects off; audio off | 4 | high (provisional) | 1 | cold | valid | 12188 | 1.641 | 1.569 | 2.286 | 2.578 | 3.53 | 359.54 | 0 | 0 | 0.4639 | 0.9549 | 270 | 116609 | – |
| `d4_layers_9_fx_warm1.json` | d4_layers_9_fx_warm1 | 2026-12-26T07:03:12 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all; FLOW effects off; audio off | 4 | high (provisional) | 1 | warm | valid | 12037 | 1.6617 | 1.583 | 2.307 | 2.652 | 4.391 | 338.46 | 0 | 0 | 0.4694 | 0.9554 | 270 | 116608 | – |
| `d4_layers_9_fx_warm2.json` | d4_layers_9_fx_warm2 | 2026-12-26T07:03:43 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all; FLOW effects off; audio off | 4 | high (provisional) | 1 | warm | valid | 12098 | 1.6533 | 1.58 | 2.284 | 2.629 | 4.717 | 350.26 | 0 | 0 | 0.4681 | 0.9585 | 270 | 116609 | – |
| `d4_layers_9_fx_warm3.json` | d4_layers_9_fx_warm3 | 2026-12-26T07:04:13 | E1 | forward_plus / d3d12 | 1920x1080 | stress_flow | all; FLOW effects off; audio off | 4 | high (provisional) | 1 | warm | valid | 12153 | 1.6457 | 1.575 | 2.274 | 2.603 | 4.002 | 344.7 | 0 | 0 | 0.464 | 0.9574 | 270 | 116609 | – |
| `d4_p01_composition_cold1.json` | d4_p01_composition_cold1 | 2026-12-26T07:00:38 | E1 | forward_plus / d3d12 | 1920x1080 | stress_representative | all; FLOW effects off; audio off | 4 | high (provisional) | 1 | cold | valid | 12003 | 1.6665 | 1.58 | 2.306 | 2.727 | 4.484 | 324.09 | 0 | 0 | 0.4701 | 0.9348 | 268 | 116492 | – |
| `d4_p01_composition_warm1.json` | d4_p01_composition_warm1 | 2026-12-26T07:01:09 | E1 | forward_plus / d3d12 | 1920x1080 | stress_representative | all; FLOW effects off; audio off | 4 | high (provisional) | 1 | warm | valid | 12161 | 1.6448 | 1.569 | 2.295 | 2.679 | 5.18 | 327.06 | 0 | 0 | 0.4664 | 0.9432 | 268 | 116492 | – |
| `d4_p01_composition_warm2.json` | d4_p01_composition_warm2 | 2026-12-26T07:01:39 | E1 | forward_plus / d3d12 | 1920x1080 | stress_representative | all; FLOW effects off; audio off | 4 | high (provisional) | 1 | warm | valid | 12100 | 1.653 | 1.575 | 2.296 | 2.674 | 4.536 | 335.27 | 0 | 0 | 0.4664 | 0.9491 | 268 | 116492 | – |
| `d4_p01_composition_warm3.json` | d4_p01_composition_warm3 | 2026-12-26T07:02:10 | E1 | forward_plus / d3d12 | 1920x1080 | stress_representative | all; FLOW effects off; audio off | 4 | high (provisional) | 1 | warm | valid | 12081 | 1.6556 | 1.585 | 2.272 | 2.597 | 4.48 | 351.38 | 0 | 0 | 0.4665 | 0.9521 | 268 | 116492 | – |

## Warm runs per configuration

Each cell is `median (min–max)` over the valid runs of one configuration whose run kind is `warm`. The median is taken by nearest rank on the sorted values (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a measured value. A configuration is one machine and engine build, renderer and driver, viewport size, preset, layers, density, quality profile, render scale, seed, composition hash, warm-up and measured seconds, and the simulation, HUD, FLOW-effects and audio switches of the stress corridor (named in the layers cell when off). A reported configuration needs at least 3 warm runs.

| Env | Renderer | Driver | Viewport | Preset | Layers | Density | Quality | Render scale | Seed | Composition | Warm-up s | Measured s | Warm runs | Mean ms | Median ms | p95 ms | p99 ms | Max ms | 1% low FPS | Hitches >33 ms | Hitches >50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Files |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | forward_plus | d3d12 | 1920x1080 | stress_flow | all; audio off | 4 | high | 1 | 20261222 | `ac8c13d58936` | 5 | 20 | 3 | 1.9067 (1.8908–1.916) | 1.807 (1.796–1.813) | 2.63 (2.596–2.657) | 3.088 (3.039–3.139) | 5.085 (4.77–5.335) | 295.61 (281.28–297.87) | 0 (0–0) | 0 (0–0) | 0.4941 (0.4907–0.4972) | 0.9552 (0.9548–0.9578) | 274 (274–274) | 116901 (116900–116941) | `d4_layers_10_flow_fx_warm1.json`, `d4_layers_10_flow_fx_warm2.json`, `d4_layers_10_flow_fx_warm3.json` |
| E1 | forward_plus | d3d12 | 1920x1080 | stress_flow | all; FLOW effects off; audio off | 4 | high | 1 | 20261222 | `ac8c13d58936` | 5 | 20 | 3 | 1.6533 (1.6457–1.6617) | 1.58 (1.575–1.583) | 2.284 (2.274–2.307) | 2.629 (2.603–2.652) | 4.391 (4.002–4.717) | 344.7 (338.46–350.26) | 0 (0–0) | 0 (0–0) | 0.4681 (0.464–0.4694) | 0.9574 (0.9554–0.9585) | 270 (270–270) | 116609 (116608–116609) | `d4_layers_9_fx_warm1.json`, `d4_layers_9_fx_warm2.json`, `d4_layers_9_fx_warm3.json` |
| E1 | forward_plus | d3d12 | 1920x1080 | stress_representative | all; FLOW effects off; audio off | 4 | high | 1 | 20261222 | `ac8c13d58936` | 5 | 20 | 3 | 1.653 (1.6448–1.6556) | 1.575 (1.569–1.585) | 2.295 (2.272–2.296) | 2.674 (2.597–2.679) | 4.536 (4.48–5.18) | 335.27 (327.06–351.38) | 0 (0–0) | 0 (0–0) | 0.4664 (0.4664–0.4665) | 0.9491 (0.9432–0.9521) | 268 (268–268) | 116492 (116492–116492) | `d4_p01_composition_warm1.json`, `d4_p01_composition_warm2.json`, `d4_p01_composition_warm3.json` |
