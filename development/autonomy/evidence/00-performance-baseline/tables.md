# Tables of task 00-performance-baseline

Written by `check_runs.gd` from the result files of `bench/` (editor binary) and
`bench_exported/` (exported release build). Do not edit by hand: run the script.
A warm cell is `median (min–max)` over the warm runs of one configuration; the median
is taken by nearest rank (`BenchStats.median_of`), so it is a measured value. Memory in
MiB is bytes divided by 1048576. Numbers of the two builds never share a table.

## T1 Reference PC and run conditions, as the result files record them

Documents: budgets, report.

| Item | Recorded value | Path in the result file |
|---|---|---|
| CPU | Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores | `context.cpu_name`, `context.cpu_logical_cores` |
| RAM | 34,289,475,584 bytes (31.9 GiB) | `context.ram_bytes` |
| OS and build | Windows 10.0.19045 | `context.os_name`, `context.os_version` |
| GPU | NVIDIA GeForce RTX 3080 Ti | `context.gpu_name` |
| GPU driver | NVIDIA 32.0.16.2147 | `context.gpu_driver_name`, `context.gpu_driver_version` |
| Display | 2560x1440 at 165.08 Hz | `context.screen_size`, `context.screen_refresh_hz` |
| Godot version and build type, editor binary (78 files) | 4.8-stable (steam); build type `debug`; `OS.is_debug_build()` true; editor build true | `context.engine_version`, `context.engine_build_type`, `context.is_debug_build`, `context.is_editor_build` |
| Godot version and build type, exported build (35 files) | 4.8-stable (official); build type `release`; `OS.is_debug_build()` false; editor build false | the same four paths |
| Renderer and driver | forward_plus on d3d12, API 12_0 | `context.rendering_method`, `context.rendering_driver`, `context.gpu_api_version` |
| Resolution | root viewport and window 1920x1080, windowed; 1280x720 in the three `res_720p` runs | `context.root_viewport_size`, `context.window_size`, `context.window_mode` |
| VSync and frame cap | VSync disabled; `Engine.max_fps` 0 (no cap) | `context.vsync_mode`, `context.max_fps` |
| Physics ticks per second | 60 | `context.physics_ticks_per_second` |
| Seed, warm-up, measured interval | 20261222; 5 s; 20 s | `context.seed`, `run.warmup_seconds`, `run.duration_seconds` |

## T2 Quality profiles, warm runs (editor binary)

Documents: report.

| Profile | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Hitches over 33 ms | Hitches over 50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | 9 | 1.4263 (1.3874–1.4358) | 1.383 (1.367–1.388) | 1.699 (1.637–1.724) | 2.006 (1.836–2.179) | inside (2.159 ms to spare) | 3.297 (2.960–3.820) | 422.11 (411.90–476.20) | 0 (0–0) | 0 (0–0) | 0.5043 (0.4732–0.5087) | 0.8530 (0.8105–0.8564) | 308 (307–308) | 58872 (58866–58873) | 360.1 (360.1–360.1) |
| `medium` | 3 | 1.2664 (1.2636–1.2710) | 1.248 (1.235–1.248) | 1.526 (1.525–1.547) | 1.809 (1.772–1.907) | inside (2.356 ms to spare) | 2.756 (2.674–3.720) | 504.06 (463.91–505.55) | 0 (0–0) | 0 (0–0) | 0.4442 (0.4420–0.4540) | 0.5278 (0.5266–0.5282) | 247 (247–247) | 45109 (45108–45109) | 228.4 (228.4–228.4) |
| `low` | 3 | 1.2338 (1.2216–1.2395) | 1.212 (1.205–1.214) | 1.485 (1.453–1.490) | 1.800 (1.763–1.827) | inside (2.365 ms to spare) | 2.874 (2.796–3.128) | 504.52 (481.14–505.46) | 0 (0–0) | 0 (0–0) | 0.4833 (0.4813–0.4910) | 0.3295 (0.3293–0.3328) | 232 (232–232) | 40576 (40576–40578) | 128.3 (128.3–128.3) |

## T3 The three blocks of the baseline configuration (editor binary)

Documents: report.

| Block | Scene ready, UTC | Warm runs | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|---|---|---|
| `quality_high_warm1` to `_warm3` | 03:50:11 to 03:51:04 | 3 | 1.4306 (1.3962–1.4309) | 1.700 (1.660–1.710) | 2.110 (1.882–2.128) | 416.64 (411.90–472.47) | 0.5055 (0.4806–0.5081) | 0.8194 (0.8105–0.8240) |
| `layers_7_fx_warm1` to `_warm3` | 04:03:52 to 04:04:45 | 3 | 1.4285 (1.4263–1.4358) | 1.704 (1.699–1.724) | 2.082 (2.002–2.179) | 422.11 (419.59–443.22) | 0.5046 (0.5043–0.5087) | 0.8562 (0.8552–0.8564) |
| `baseline_repeat_warm1` to `_warm3` | 04:27:21 to 04:28:14 | 3 | 1.4023 (1.3874–1.4242) | 1.674 (1.637–1.690) | 1.979 (1.836–2.006) | 447.57 (421.15–476.20) | 0.4819 (0.4732–0.5026) | 0.8530 (0.8383–0.8549) |

## T4 Cold runs beside the warm medians (editor binary)

Documents: report.

| Profile | Cold run | Scene ready ms: cold / warm median | Composition build ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measured interval: cold / warm median | Compilations inside the measured interval: cold | Cold frame mean ms | Cold p95 ms | Cold p99 ms | Cold max ms | Cold 1 % low FPS | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `quality_high_cold1.json` | 867 / 835 | 51.6 / 51.2 | 48.7 / 47.8 | 30.6 / 31.3 | 37 / 37 | 0 | 1.4259 | 1.696 | 2.057 | 3.471 | 418.05 | 0 |
| `medium` | `quality_medium_cold1.json` | 832 / 828 | 49.1 / 49.5 | 36.0 / 34.9 | 26.9 / 25.7 | 28 / 28 | 0 | 1.2623 | 1.535 | 1.841 | 2.994 | 492.96 | 0 |
| `low` | `quality_low_cold1.json` | 833 / 833 | 50.1 / 51.3 | 30.8 / 30.1 | 24.4 / 34.0 | 21 / 21 | 0 | 1.2380 | 1.466 | 1.717 | 2.476 | 524.24 | 0 |

## T5 Layers, cumulative (editor binary)

Documents: report.

| Layers | Nodes built | Mesh instances | MultiMesh instances | Particles | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `track` | 395 | 216 | 0 | 0 | 3 | 0.9134 (0.9043–0.9322) | 1.368 (1.340–1.400) | 668.69 (662.18–697.98) | 0.1993 (0.1969–0.2013) | 0.7087 (0.7007–0.7182) | 61 (61–61) | 2432 (2432–2432) | 152 (152–152) |
| + `facades` | 1092 | 888 | 160 | 0 | 3 | 1.1378 (1.1375–1.1457) | 1.559 (1.555–1.687) | 573.83 (539.86–589.80) | 0.3829 (0.3792–0.3836) | 0.8347 (0.8297–0.8387) | 243 (243–243) | 28807 (28801–28807) | 594 (594–594) |
| + `crowd` | 1165 | 936 | 360 | 0 | 3 | 1.1798 (1.1763–1.1803) | 1.638 (1.621–1.660) | 509.33 (474.68–545.00) | 0.4058 (0.4050–0.4129) | 0.8500 (0.8472–0.8505) | 266 (266–266) | 49701 (49701–49702) | 639 (639–639) |
| + `skyline` | 1190 | 936 | 456 | 0 | 3 | 1.2048 (1.1978–1.2076) | 1.709 (1.600–1.849) | 489.82 (437.24–561.50) | 0.4187 (0.4164–0.4188) | 0.8524 (0.8515–0.8541) | 276 (276–276) | 50416 (50416–50416) | 649 (649–649) |
| + `train` | 1202 | 943 | 456 | 0 | 3 | 1.2558 (1.2542–1.2641) | 1.764 (1.726–1.771) | 483.94 (480.60–516.78) | 0.4328 (0.4312–0.4337) | 0.8528 (0.8522–0.8537) | 283 (283–283) | 50518 (50518–50518) | 658 (658–658) |
| + `racers` | 1214 | 947 | 456 | 0 | 3 | 1.2824 (1.2784–1.2866) | 1.762 (1.750–1.847) | 502.74 (457.63–510.57) | 0.4458 (0.4447–0.4484) | 0.8578 (0.8563–0.8585) | 299 (299–299) | 58169 (58164–58169) | 674 (674–674) |
| + `fx` | 1223 | 947 | 456 | 352 | 9 | 1.4263 (1.3874–1.4358) | 2.006 (1.836–2.179) | 422.11 (411.90–476.20) | 0.5043 (0.4732–0.5087) | 0.8530 (0.8105–0.8564) | 308 (307–308) | 58872 (58866–58873) | 683 (683–683) |

## T6 What each layer adds: differences of the medians of T5

Documents: report.

| Layer added | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame |
|---|---|---|---|---|---|---|---|
| `facades` | +0.2244 | +0.191 | +0.1836 | +0.1260 | +182 | +26375 | +442 |
| `crowd` | +0.0420 | +0.079 | +0.0229 | +0.0153 | +23 | +20894 | +45 |
| `skyline` | +0.0250 | +0.071 | +0.0129 | +0.0024 | +10 | +715 | +10 |
| `train` | +0.0510 | +0.055 | +0.0141 | +0.0004 | +7 | +102 | +9 |
| `racers` | +0.0266 | -0.002 | +0.0130 | +0.0050 | +16 | +7651 | +16 |
| `fx` | +0.1439 | +0.244 | +0.0585 | -0.0048 | +9 | +703 | +9 |

## T7 Resolution and render scale (editor binary)

Documents: report.

| Root viewport and render scale | 3D pixels | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Video memory MiB | Texture memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1280x720, render scale 1.0 | 1280x720 = 921,600 | 3 | 1.3947 (1.3786–1.3977) | 1.364 (1.355–1.369) | 1.658 (1.630–1.662) | 1.945 (1.866–1.949) | 443.39 (435.84–469.97) | 0.4946 (0.4893–0.4947) | 0.4525 (0.4516–0.4531) | 220.3 (220.3–220.3) | 187.5 (187.5–187.5) |
| 1920x1080, render scale 1.0 | 1920x1080 = 2,073,600 | 9 | 1.4263 (1.3874–1.4358) | 1.383 (1.367–1.388) | 1.699 (1.637–1.724) | 2.006 (1.836–2.179) | 422.11 (411.90–476.20) | 0.5043 (0.4732–0.5087) | 0.8530 (0.8105–0.8564) | 360.1 (360.1–360.1) | 315.1 (315.1–315.1) |
| 1920x1080, render scale 2.0 (GPU-load proxy) | 3840x2160 = 8,294,400 | 3 | 3.1251 (3.0980–3.1258) | 3.072 (3.044–3.072) | 3.607 (3.587–3.612) | 3.839 (3.791–3.839) | 253.75 (252.91–257.05) | 0.5221 (0.5204–0.5356) | 2.6787 (2.6504–2.6795) | 1112.1 (1112.1–1112.1) | 999.7 (999.7–999.7) |

## T8 The four-times-pixel proxy on both presets (editor binary)

Documents: report.

| Preset | Render scale | Warm runs | Frame mean ms | p95 ms | p99 ms | Against 4.165 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `representative` | 1.0 | 9 | 1.4263 (1.3874–1.4358) | 1.699 (1.637–1.724) | 2.006 (1.836–2.179) | inside (2.159 ms to spare) | 422.11 (411.90–476.20) | 0.5043 (0.4732–0.5087) | 0.8530 (0.8105–0.8564) | 308 (307–308) | 58872 (58866–58873) | 360.1 (360.1–360.1) |
| `representative` | 2.0 (GPU-load proxy) | 3 | 3.1251 (3.0980–3.1258) | 3.607 (3.587–3.612) | 3.839 (3.791–3.839) | inside (0.326 ms to spare) | 253.75 (252.91–257.05) | 0.5221 (0.5204–0.5356) | 2.6787 (2.6504–2.6795) | 308 (308–308) | 58868 (58867–58873) | 1112.1 (1112.1–1112.1) |
| `heavy` | 1.0 | 3 | 1.5493 (1.5256–1.5556) | 1.836 (1.791–1.848) | 2.278 (1.999–2.281) | inside (1.887 ms to spare) | 398.13 (397.12–444.00) | 0.5791 (0.5434–0.5813) | 0.8806 (0.8801–0.8851) | 361 (361–361) | 109287 (109286–109287) | 360.1 (360.1–360.1) |
| `heavy` | 2.0 (GPU-load proxy) | 3 | 3.1979 (3.1963–3.2101) | 3.694 (3.690–3.712) | 3.936 (3.914–3.936) | inside (0.229 ms to spare) | 248.41 (247.38–248.43) | 0.6142 (0.6028–0.6161) | 2.7501 (2.7490–2.7561) | 361 (361–361) | 109287 (109287–109287) | 1112.1 (1112.1–1112.1) |

## T9 Density sweep at render scale 1.0 (editor binary)

Documents: report.

| Density | Warm runs | p99 ms | Against 4.165 ms | Frame mean ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | 3 | 1.856 (1.770–1.901) | inside (2.309 ms to spare) | 1.2843 (1.2778–1.2851) | 460.15 (442.81–496.35) | 0.4094 (0.4075–0.4133) | 0.8471 (0.8465–0.8495) | 271 (271–271) | 35002 (35001–35003) | 480 (480–480) | 889 (889–889) | 360.1 (360.1–360.1) |
| 1 | 9 | 2.006 (1.836–2.179) | inside (2.159 ms to spare) | 1.4263 (1.3874–1.4358) | 422.11 (411.90–476.20) | 0.5043 (0.4732–0.5087) | 0.8530 (0.8105–0.8564) | 308 (307–308) | 58872 (58866–58873) | 683 (683–683) | 1225 (1225–1225) | 360.1 (360.1–360.1) |
| 2 | 3 | 2.330 (1.984–2.390) | inside (1.835 ms to spare) | 1.5531 (1.5132–1.5536) | 384.08 (376.31–433.88) | 0.5759 (0.5424–0.5838) | 0.8822 (0.8819–0.8846) | 361 (361–361) | 109287 (109286–109287) | 1084 (1084–1084) | 1897 (1897–1897) | 360.1 (360.1–360.1) |
| 4 | 3 | 2.318 (2.255–2.647) | inside (1.847 ms to spare) | 1.6994 (1.6876–1.7348) | 378.25 (345.23–381.50) | 0.6720 (0.6651–0.7161) | 0.9411 (0.9391–0.9447) | 397 (397–397) | 209810 (209809–209811) | 1887 (1887–1887) | 3241 (3241–3241) | 360.1 (360.1–360.1) |
| 8 | 3 | 2.551 (2.507–2.848) | inside (1.614 ms to spare) | 1.9877 (1.9627–2.0248) | 348.47 (319.41–366.54) | 0.9078 (0.9031–0.9701) | 1.0094 (1.0091–1.0149) | 434 (434–434) | 414803 (414803–414850) | 3503 (3503–3503) | 5945 (5945–5945) | 361.1 (361.1–361.1) |
| 16 | 3 | 3.386 (3.199–3.615) | inside (0.779 ms to spare) | 2.6238 (2.6033–2.6654) | 253.71 (252.84–285.89) | 1.4249 (1.4194–1.5036) | 1.2239 (1.2214–1.2271) | 466 (466–466) | 822309 (822307–822734) | 6715 (6715–6715) | 11337 (11337–11337) | 363.8 (363.8–363.8) |
| 32 | 3 | 5.028 (4.978–5.109) | **exceeds** (by 0.863 ms) | 3.9620 (3.9419–3.9624) | 173.69 (167.14–177.35) | 2.6090 (2.5992–2.6182) | 1.5918 (1.5880–1.5918) | 505 (505–505) | 1635198 (1635195–1635572) | 13153 (13153–13153) | 22121 (22121–22121) | 369.0 (369.0–369.0) |

## T10 Density sweep at render scale 2.0, the GPU-load proxy (editor binary)

Documents: report.

| Density | Warm runs | p99 ms | Against 4.165 ms | Frame mean ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | 3 | 3.813 (3.785–3.831) | inside (0.352 ms to spare) | 3.0952 (3.0916–3.1016) | 255.17 (255.15–256.86) | 0.4172 (0.4156–0.4174) | 2.6428 (2.6386–2.6472) | 271 (271–271) | 35003 (35002–35003) | 480 (480–480) | 889 (889–889) | 1112.1 (1112.1–1112.1) |
| 1 | 3 | 3.839 (3.791–3.839) | inside (0.326 ms to spare) | 3.1251 (3.0980–3.1258) | 253.75 (252.91–257.05) | 0.5221 (0.5204–0.5356) | 2.6787 (2.6504–2.6795) | 308 (308–308) | 58868 (58867–58873) | 683 (683–683) | 1225 (1225–1225) | 1112.1 (1112.1–1112.1) |
| 2 | 3 | 3.924 (3.915–3.955) | inside (0.241 ms to spare) | 3.1975 (3.1916–3.2153) | 247.87 (245.61–248.43) | 0.6049 (0.6027–0.6183) | 2.7493 (2.7490–2.7598) | 361 (361–361) | 109287 (109286–109288) | 1084 (1084–1084) | 1897 (1897–1897) | 1112.1 (1112.1–1112.1) |
| 4 | 3 | 4.043 (4.038–4.064) | inside (0.122 ms to spare) | 3.3451 (3.3335–3.3495) | 239.72 (238.75–241.21) | 0.7397 (0.7390–0.7535) | 2.8783 (2.8762–2.8844) | 397 (397–397) | 209809 (209809–209810) | 1887 (1887–1887) | 3241 (3241–3241) | 1112.1 (1112.1–1112.1) |
| 8 | 3 | 4.253 (4.169–4.258) | **exceeds** (by 0.088 ms) | 3.5160 (3.4789–3.5399) | 229.47 (229.22–232.89) | 0.9921 (0.9606–1.0023) | 3.0488 (3.0296–3.0606) | 434 (433–434) | 414803 (414800–414851) | 3503 (3502–3503) | 5945 (5945–5945) | 1113.1 (1113.1–1113.1) |

## T11 The budget density (editor binary)

Documents: budgets, report.

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 1.856 (1.770–1.901) | 3.813 (3.785–3.831) | **yes** |
| 1 | 2.006 (1.836–2.179) | 3.839 (3.791–3.839) | **yes** |
| 2 | 2.330 (1.984–2.390) | 3.924 (3.915–3.955) | **yes** |
| 4 | 2.318 (2.255–2.647) | 4.043 (4.038–4.064) | **yes** |
| 8 | 2.551 (2.507–2.848) | 4.253 (4.169–4.258) | no |
| 16 | 3.386 (3.199–3.615) | not run | not established: not run at render scale 2.0 |
| 32 | 5.028 (4.978–5.109) | not run | no |

## T12 Scene budgets and the representative composition (editor binary)

Documents: budgets, report.

| Quantity | Path in the result | Provisional budget: density 4 | Representative composition: density 1 | Representative as a share of the budget | Changes with `--density` |
|---|---|---|---|---|---|
| Draw calls in a frame: mean of a run | `render_counts.draw_calls.mean` | 397 | 308 | 78 % | yes |
| Draw calls in a frame: highest snapshot | `render_counts.draw_calls.max` | 414 | 324 | 78 % | yes |
| Primitives in a frame: mean of a run | `render_counts.primitives.mean` | 209,811 | 58,873 | 28 % | yes |
| Primitives in a frame: highest snapshot | `render_counts.primitives.max` | 236,420 | 64,856 | 27 % | yes |
| Objects in a frame: mean of a run | `render_counts.objects.mean` | 1,887 | 683 | 36 % | yes |
| Distinct materials | `composition.distinct_materials` | 38 | 38 | 100 % | no |
| Mesh surfaces | `composition.mesh_surfaces` | 3,020 | 1,004 | 33 % | yes |
| Texture memory, bytes | `memory.texture_bytes.max` | 330,371,072 (315.1 MiB) | 330,371,072 (315.1 MiB) | 100 % | no |
| Video memory, bytes | `memory.video_bytes.max` | 377,622,528 (360.1 MiB) | 377,622,528 (360.1 MiB) | 100 % | yes |
| Lights | `composition.lights` | 1 | 1 | 100 % | no |
| Shadow-casting lights | `composition.shadow_casting_lights` | 1 | 1 | 100 % | no |
| Particle emitters | `composition.particle_emitters` | 9 | 9 | 100 % | no |
| Particles: sum of the emitter amounts | `composition.particle_count` | 352 | 352 | 100 % | no |
| Nodes in the scene tree: highest snapshot | `nodes.count.max` | 3,241 | 1,225 | 38 % | yes |
| Collision shapes | `colliders.collision_shapes` | 159 | 159 | 100 % | no |
| Physics bodies | `colliders.physics_bodies` | 13 | 13 | 100 % | no |

## T13 Memory at the budget density by render scale (editor binary)

Documents: budgets, report.

| Path in the result | Density 4 at render scale 1.0: the budget | Density 4 at render scale 2.0: the proxy, not a budget | Density 1 at render scale 1.0 | Density 1 at render scale 2.0 |
|---|---|---|---|---|
| `memory.video_bytes.max` | 377,622,528 (360.1 MiB) | 1,166,069,760 (1112.1 MiB) | 377,622,528 (360.1 MiB) | 1,166,069,760 (1112.1 MiB) |
| `memory.texture_bytes.max` | 330,371,072 (315.1 MiB) | 1,048,301,568 (999.7 MiB) | 330,371,072 (315.1 MiB) | 1,048,301,568 (999.7 MiB) |
| `memory.buffer_bytes.max` | 28,115,672 (26.8 MiB) | 98,618,072 (94.0 MiB) | 28,031,960 (26.7 MiB) | 98,534,360 (94.0 MiB) |
| `memory.static_bytes.max` | 147,628,168 (140.8 MiB) | 147,531,548 (140.7 MiB) | 137,134,780 (130.8 MiB) | 136,891,496 (130.5 MiB) |

## T14 Response of the frame to pixels, settings and scenery (editor binary)

Documents: report.

| Step | Frame mean ms: from, to (difference) | Render CPU ms: from, to (difference) | Render GPU ms: from, to (difference) |
|---|---|---|---|
| 1280x720 to 1920x1080 (2.25 times the pixels), density 1 | 1.3947, 1.4263 (+0.0316) | 0.4946, 0.5043 (+0.0097) | 0.4525, 0.8530 (+0.4005) |
| Render scale 1.0 to 2.0 (4 times the pixels), density 1 | 1.4263, 3.1251 (+1.6988) | 0.5043, 0.5221 (+0.0178) | 0.8530, 2.6787 (+1.8257) |
| Render scale 1.0 to 2.0, density 4 | 1.6994, 3.3451 (+1.6457) | 0.6720, 0.7397 (+0.0677) | 0.9411, 2.8783 (+1.9372) |
| Render scale 1.0 to 2.0, density 8 | 1.9877, 3.5160 (+1.5283) | 0.9078, 0.9921 (+0.0843) | 1.0094, 3.0488 (+2.0394) |
| Profile `high` to `medium`, 1920x1080 | 1.4263, 1.2664 (-0.1599) | 0.5043, 0.4442 (-0.0601) | 0.8530, 0.5278 (-0.3252) |
| Profile `high` to `low`, 1920x1080 | 1.4263, 1.2338 (-0.1925) | 0.5043, 0.4833 (-0.0210) | 0.8530, 0.3295 (-0.5235) |
| Layers: `track` alone to all seven | 0.9134, 1.4263 (+0.5129) | 0.1993, 0.5043 (+0.3050) | 0.7087, 0.8530 (+0.1443) |
| Density 1 to 4, render scale 1.0 | 1.4263, 1.6994 (+0.2731) | 0.5043, 0.6720 (+0.1677) | 0.8530, 0.9411 (+0.0881) |
| Density 4 to 32, render scale 1.0 | 1.6994, 3.9620 (+2.2626) | 0.6720, 2.6090 (+1.9370) | 0.9411, 1.5918 (+0.6507) |
| Density 1 to 8, render scale 2.0 | 3.1251, 3.5160 (+0.3909) | 0.5221, 0.9921 (+0.4700) | 2.6787, 3.0488 (+0.3701) |

## T15 The metric list of 09 for the baseline configuration (editor binary)

Documents: report.

| Metric | Path in the result | Median (min–max) of 9 warm runs |
|---|---|---|
| Frame time: mean, ms | `frame_time_ms.mean` | 1.4263 (1.3874–1.4358) |
| Frame time: median, ms | `frame_time_ms.median` | 1.383 (1.367–1.388) |
| Frame time: 95th percentile, ms | `frame_time_ms.p95` | 1.699 (1.637–1.724) |
| Frame time: 99th percentile, ms | `frame_time_ms.p99` | 2.006 (1.836–2.179) |
| Frame time: maximum, ms | `frame_time_ms.max` | 3.297 (2.960–3.820) |
| Mean FPS | `frame_time_ms.mean_fps` | 701.09 (696.47–720.77) |
| 1 % low FPS | `frame_time_ms.one_percent_low_fps` | 422.11 (411.90–476.20) |
| Hitches over 33 ms, frames | `frame_time_ms.hitches_over_33_ms` | 0 (0–0) |
| Hitches over 50 ms, frames | `frame_time_ms.hitches_over_50_ms` | 0 (0–0) |
| Render CPU time: mean of a run, ms | `render_cpu_ms.mean` | 0.5043 (0.4732–0.5087) |
| Render CPU time: 95th percentile of a run, ms | `render_cpu_ms.p95` | 0.574 (0.546–0.589) |
| Render GPU time: mean of a run, ms | `render_gpu_ms.mean` | 0.8530 (0.8105–0.8564) |
| Render GPU time: 95th percentile of a run, ms | `render_gpu_ms.p95` | 0.877 (0.827–0.881) |
| Physics time monitor: highest snapshot, ms | `physics.time_ms.max` | 0.297 (0.275–0.462) |
| Process time monitor: highest snapshot, ms | `process_time_monitor_ms.max` | 3.125 (2.687–3.296) |
| Draw calls in a frame: mean of a run | `render_counts.draw_calls.mean` | 308 (307–308) |
| Primitives in a frame: mean of a run | `render_counts.primitives.mean` | 58872 (58866–58873) |
| Objects in a frame: mean of a run | `render_counts.objects.mean` | 683 (683–683) |
| Nodes in the scene tree | `nodes.count.max` | 1225 (1225–1225) |
| Collision shapes | `colliders.collision_shapes` | 159 (159–159) |
| Physics bodies | `colliders.physics_bodies` | 13 (13–13) |
| Active physics objects: highest snapshot | `colliders.active_objects_max` | 0 (0–0) |
| Static memory (RAM of the engine allocator): highest snapshot, MiB | `memory.static_bytes.max` | 130.8 (130.8–130.8) |
| Static memory: peak, MiB | `memory.static_peak_bytes` | 130.9 (130.9–144.6) |
| Video memory (VRAM as the engine reports it), MiB | `memory.video_bytes.max` | 360.1 (360.1–360.1) |
| Texture memory, MiB | `memory.texture_bytes.max` | 315.1 (315.1–315.1) |
| Buffer memory, MiB | `memory.buffer_bytes.max` | 26.7 (26.7–26.7) |
| Pipeline compilations inside the measured interval | `pipeline_compilations.during_measurement.total` | 0 (0–0) |
| Frames measured | `frame_time_ms.samples` | 14022 (13930–14416) |
| Network rates | `network.status` | not applicable in Phase 00 |

## T16 Exported release build, warm runs

Documents: report.

| Density | Render scale | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB | Static memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 1.0 | 9 | 1.3914 (1.3708–1.4086) | 1.366 (1.345–1.383) | 1.647 (1.629–1.667) | 1.888 (1.833–1.915) | inside (2.277 ms to spare) | 3.402 (3.013–3.638) | 468.43 (432.97–502.00) | 0.4624 (0.4559–0.4645) | 0.8265 (0.8092–0.8498) | 308 (307–308) | 58873 (58867–58874) | 360.1 (360.1–360.1) | 0.0 (0.0–0.0) |
| 1 | 2.0 (GPU-load proxy) | 9 | 3.1281 (3.0767–3.1455) | 3.063 (3.008–3.078) | 3.639 (3.579–3.662) | 3.903 (3.843–3.946) | inside (0.262 ms to spare) | 4.445 (4.380–4.628) | 247.94 (245.36–249.64) | 0.5116 (0.5071–0.5157) | 2.6812 (2.6331–2.6952) | 307 (307–308) | 58872 (58851–58874) | 1112.1 (1112.1–1112.1) | 0.0 (0.0–0.0) |
| 4 | 1.0 | 3 | 1.6852 (1.6789–1.6874) | 1.666 (1.657–1.667) | 1.964 (1.962–1.971) | 2.199 (2.175–2.220) | inside (1.966 ms to spare) | 4.108 (3.915–4.108) | 398.89 (390.41–402.15) | 0.6515 (0.6513–0.6515) | 0.9066 (0.8990–0.9128) | 397 (397–397) | 209809 (209808–209810) | 360.1 (360.1–360.1) | 0.0 (0.0–0.0) |
| 4 | 2.0 (GPU-load proxy) | 3 | 3.3003 (3.2789–3.3213) | 3.239 (3.216–3.259) | 3.789 (3.781–3.826) | 4.073 (4.047–4.078) | inside (0.092 ms to spare) | 4.464 (4.463–4.634) | 237.87 (236.38–240.93) | 0.7300 (0.7250–0.7380) | 2.8446 (2.8268–2.8614) | 397 (397–397) | 209810 (209807–209811) | 1112.1 (1112.1–1112.1) | 0.0 (0.0–0.0) |
| 8 | 2.0 (GPU-load proxy) | 3 | 3.5094 (3.4977–3.5410) | 3.447 (3.432–3.471) | 4.018 (4.008–4.068) | 4.300 (4.254–4.300) | **exceeds** (by 0.135 ms) | 4.925 (4.812–5.012) | 225.87 (222.10–225.91) | 0.9820 (0.9636–0.9946) | 3.0475 (3.0403–3.0571) | 434 (434–434) | 414803 (414800–414849) | 1113.1 (1113.1–1113.1) | 0.0 (0.0–0.0) |

## T17 Exported release build, the cold runs beside the warm median

Documents: report.

| Profile | Cold run | Scene ready ms: cold / warm median | Composition build ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measured interval: cold / warm median | Compilations inside the measured interval: cold | Cold frame mean ms | Cold p95 ms | Cold p99 ms | Cold max ms | Cold 1 % low FPS | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `exported_high_cold1.json` | 741 / 732 | 48.0 / 43.4 | 2110.9 / 48.5 | 44.4 / 28.2 | 37 / 37 | 0 | 1.4605 | 1.841 | 2.337 | 3.519 | 395.98 | 0 |
| `high` | `exported_high_repeat_cold1.json` | 717 / 732 | 42.9 / 43.4 | 49.4 / 48.5 | 22.3 / 28.2 | 37 / 37 | 0 | 1.3942 | 1.649 | 1.885 | 3.345 | 462.20 | 0 |

## T18 Exported release build at density 1: the blocks in run order, one of them with one project setting off

Documents: report.

| Render scale | `multi_bounce_occlusion` | Runs | Scene ready, UTC | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|---|---|---|---|
| 1.0 | on (first block) | `exported_high_warm1` to `_warm3` | 04:34:44 to 04:35:36 | 3 | 1.3914 (1.3708–1.4086) | 1.874 (1.840–1.888) | 483.30 (474.48–488.84) | 0.4612 (0.4559–0.4645) | 0.8280 (0.8205–0.8321) |
| 1.0 | on | `exported_setting_on_scale1_warm1` to `_warm3` | 05:09:14 to 05:10:11 | 3 | 1.3998 (1.3898–1.4012) | 1.889 (1.874–1.915) | 449.53 (432.97–464.32) | 0.4632 (0.4605–0.4642) | 0.8186 (0.8092–0.8239) |
| 1.0 | **off** | `exported_setting_off_scale1_warm1` to `_warm3` | 05:12:05 to 05:12:59 | 3 | 1.3907 (1.3891–1.4491) | 1.976 (1.916–2.477) | 432.25 (353.25–452.53) | 0.4653 (0.4616–0.4974) | 0.8374 (0.8255–0.8412) |
| 1.0 | on again | `exported_setting_on_again_scale1_warm1` to `_warm3` | 05:15:15 to 05:16:08 | 3 | 1.3887 (1.3803–1.3956) | 1.895 (1.833–1.915) | 468.43 (445.21–502.00) | 0.4624 (0.4604–0.4634) | 0.8415 (0.8265–0.8498) |
| 2.0 (GPU-load proxy) | on (first block) | `exported_proxy_scale2_warm1` to `_warm3` | 04:36:03 to 04:36:55 | 3 | 3.1304 (3.1281–3.1455) | 3.903 (3.903–3.916) | 247.94 (245.90–248.16) | 0.5122 (0.5117–0.5125) | 2.6812 (2.6778–2.6952) |
| 2.0 (GPU-load proxy) | on | `exported_setting_on_scale2_warm1` to `_warm3` | 05:10:38 to 05:11:31 | 3 | 3.0962 (3.0767–3.1135) | 3.850 (3.843–3.871) | 249.47 (248.97–249.64) | 0.5096 (0.5071–0.5110) | 2.6518 (2.6331–2.6660) |
| 2.0 (GPU-load proxy) | **off** | `exported_setting_off_scale2_warm1` to `_warm3` | 05:13:26 to 05:14:19 | 3 | 3.1299 (3.1221–3.1326) | 3.897 (3.887–3.911) | 246.48 (246.05–249.03) | 0.5108 (0.5092–0.5126) | 2.6805 (2.6750–2.6831) |
| 2.0 (GPU-load proxy) | on again | `exported_setting_on_again_scale2_warm1` to `_warm3` | 05:16:34 to 05:17:27 | 3 | 3.1355 (3.1271–3.1388) | 3.915 (3.900–3.946) | 246.10 (245.36–247.64) | 0.5116 (0.5087–0.5157) | 2.6866 (2.6855–2.6901) |
