# Decision tables of task 01-renderer-repeat

Written by `check_runs.gd` from the 48 result files of `bench/`. Do not edit by hand.
**Build type of every number below: the exported release build** `builds/renderer_repeat/renderer_repeat.exe`
(engine `4.8-stable (official)`, `is_debug_build` false, `is_editor_build` false); no number
of the editor binary is in this file. Each warm cell is `median (min–max)` of the three warm
runs; the median is taken by nearest rank (`BenchStats.median_of`), so it is a measured value.
Video memory is `memory.video_bytes.mean` divided by 1048576.

## Condition A: `--preset=stress_representative`, warm runs, exported release build

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1.6361 (1.6260–1.6563) | 2.241 (2.229–2.272) | 2.627 (2.596–2.655) | 338.65 (337.41–348.43) | 0.4641 (0.4625–0.4692) | 0.8852 (0.8826–0.8880) | 264 (264–264) | 375.7 (375.4–375.9) | 3 |
| Mobile on D3D12 | 1.2970 (1.2932–1.3019) | 1.850 (1.823–1.865) | 2.157 (2.093–2.171) | 421.11 (409.97–439.43) | 0.3741 (0.3737–0.3747) | 0.3889 (0.3876–0.3892) | 212 (212–212) | 250.4 (250.4–250.5) | 3 |
| Forward+ on Vulkan | 1.2287 (1.2243–1.2291) | 1.670 (1.665–1.682) | 1.933 (1.920–1.938) | 472.77 (469.87–473.52) | 0.4444 (0.4404–0.4450) | 0.8691 (0.8662–0.8729) | 264 (264–264) | 339.8 (339.6–339.8) | 3 |
| Compatibility on OpenGL | 2.0815 (2.0799–2.0818) | 2.565 (2.558–2.576) | 2.893 (2.871–2.952) | 310.95 (296.21–311.41) | 1.5049 (1.5041–1.5055) | 1.0928 (1.0902–1.0957) | 303 (303–303) | 117.5 (116.9–121.5) | 3 |

## Condition B: `--preset=stress_heavy`, warm runs, exported release build

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1.6453 (1.6267–1.6487) | 2.225 (2.215–2.239) | 2.591 (2.538–2.664) | 346.44 (324.73–368.29) | 0.4652 (0.4567–0.4679) | 0.9171 (0.9165–0.9171) | 267 (267–267) | 375.5 (375.5–375.5) | 3 |
| Mobile on D3D12 | 1.3140 (1.3105–1.3204) | 1.881 (1.872–1.887) | 2.214 (2.186–2.228) | 408.92 (408.18–412.20) | 0.3811 (0.3773–0.3828) | 0.4040 (0.4039–0.4044) | 213 (213–213) | 250.1 (250.1–250.5) | 3 |
| Forward+ on Vulkan | 1.2503 (1.2503–1.2529) | 1.703 (1.702–1.706) | 1.969 (1.930–2.009) | 451.93 (437.37–472.48) | 0.4497 (0.4445–0.4529) | 0.9034 (0.8989–0.9062) | 267 (267–267) | 339.9 (339.7–339.9) | 3 |
| Compatibility on OpenGL | 2.0752 (2.0680–2.0817) | 2.543 (2.524–2.566) | 2.833 (2.817–2.878) | 310.16 (303.68–319.29) | 1.5048 (1.4999–1.5071) | 1.1121 (1.1092–1.1137) | 306 (306–306) | 117.5 (115.9–118.7) | 3 |

## Condition C: `--preset=stress_heavy --render-scale=2.0` (GPU-load proxy), warm runs, exported release build

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 3.2428 (3.2402–3.2573) | 3.725 (3.718–3.743) | 3.969 (3.956–3.989) | 242.99 (241.36–243.16) | 0.4730 (0.4700–0.4731) | 2.7699 (2.7680–2.7803) | 267 (267–267) | 1127.4 (1127.4–1127.7) | 3 |
| Mobile on D3D12 | 1.5390 (1.5329–1.5414) | 2.012 (2.008–2.021) | 2.241 (2.241–2.275) | 414.44 (390.27–417.77) | 0.3624 (0.3610–0.3664) | 1.2160 (1.2096–1.2178) | 213 (213–213) | 655.1 (654.8–655.2) | 3 |
| Forward+ on Vulkan | 3.2131 (3.1943–3.2414) | 3.755 (3.688–3.756) | 4.046 (3.952–4.074) | 227.47 (227.34–229.77) | 0.5032 (0.4901–0.5059) | 2.8894 (2.8846–2.9197) | 267 (267–267) | 1088.9 (1088.9–1089.2) | 3 |
| Compatibility on OpenGL | 2.2970 (2.2863–2.3021) | 2.768 (2.751–2.781) | 3.025 (3.017–3.032) | 300.27 (299.62–303.68) | 1.5242 (1.5184–1.5372) | 1.9911 (1.9835–1.9980) | 306 (306–306) | 366.8 (366.8–366.8) | 3 |

## Cold runs beside the warm medians, exported release build

| Condition | Candidate | Scene ready ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measurement: cold / warm median | Compilations inside the measurement: cold | Cold p99 ms | Cold 1 % low FPS | Cold max ms | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|---|
| A | Forward+ on D3D12 (incumbent) | 1012 / 1001 | 51.3 / 51.3 | 31.1 / 27.0 | 74 / 74 | 0 | 2.622 | 347.10 | 4.020 | 0 |
| A | Mobile on D3D12 | 887 / 891 | 40.3 / 41.3 | 27.5 / 21.5 | 54 / 54 | 0 | 2.137 | 431.37 | 3.663 | 0 |
| A | Forward+ on Vulkan | 1056 / 1042 | 50.9 / 49.9 | 3.3 / 2.9 | 74 / 74 | 0 | 2.010 | 430.49 | 3.789 | 0 |
| A | Compatibility on OpenGL | 1022 / 1048 | 93.9 / 97.1 | 21.9 / 21.0 | 0 / 0 | 0 | 2.840 | 312.09 | 4.881 | 0 |
| B | Forward+ on D3D12 (incumbent) | 993 / 984 | 49.8 / 52.8 | 71.6 / 33.4 | 74 / 74 | 0 | 2.515 | 366.36 | 4.005 | 0 |
| B | Mobile on D3D12 | 911 / 886 | 42.7 / 41.7 | 32.5 / 32.8 | 54 / 54 | 0 | 2.218 | 404.50 | 3.668 | 0 |
| B | Forward+ on Vulkan | 1056 / 1059 | 51.7 / 49.9 | 3.2 / 3.2 | 74 / 74 | 0 | 1.979 | 462.27 | 3.146 | 0 |
| B | Compatibility on OpenGL | 1043 / 1026 | 96.2 / 93.9 | 20.7 / 20.9 | 0 / 0 | 0 | 2.894 | 309.97 | 4.728 | 0 |
| C | Forward+ on D3D12 (incumbent) | 1054 / 979 | 84.2 / 82.4 | 58.5 / 36.0 | 74 / 74 | 0 | 3.971 | 244.57 | 4.718 | 0 |
| C | Mobile on D3D12 | 889 / 883 | 59.9 / 60.0 | 29.8 / 28.9 | 54 / 54 | 0 | 2.238 | 418.40 | 3.764 | 0 |
| C | Forward+ on Vulkan | 1064 / 1051 | 86.9 / 77.5 | 4.8 / 4.3 | 74 / 74 | 0 | 4.049 | 222.78 | 6.018 | 0 |
| C | Compatibility on OpenGL | 1035 / 1024 | 101.1 / 98.5 | 21.1 / 20.1 | 0 / 0 | 0 | 3.022 | 302.03 | 4.827 | 0 |

## Settings of the `high` profile that a candidate lacks, exported release build

| Candidate | `context.quality.not_available` |
|---|---|
| Forward+ on D3D12 (incumbent) | [] |
| Mobile on D3D12 | ["ssao_enabled"] |
| Forward+ on Vulkan | [] |
| Compatibility on OpenGL | [] |

## TD-017 item 5: each candidate against the incumbent, exported release build

| Condition | Candidate | p99 ms: median (min–max) | Incumbent p99 ms: median (min–max) | Candidate minus incumbent, ms | At least 0.83 ms apart | Ranges overlap | Material | Lower p99 median | 1 % low FPS median: candidate / incumbent |
|---|---|---|---|---|---|---|---|---|---|
| A | Mobile on D3D12 | 2.157 (2.093–2.171) | 2.627 (2.596–2.655) | -0.470 | no | no | no | candidate | 421.11 / 338.65 |
| A | Forward+ on Vulkan | 1.933 (1.920–1.938) | 2.627 (2.596–2.655) | -0.694 | no | no | no | candidate | 472.77 / 338.65 |
| A | Compatibility on OpenGL | 2.893 (2.871–2.952) | 2.627 (2.596–2.655) | +0.266 | no | no | no | incumbent | 310.95 / 338.65 |
| B | Mobile on D3D12 | 2.214 (2.186–2.228) | 2.591 (2.538–2.664) | -0.377 | no | no | no | candidate | 408.92 / 346.44 |
| B | Forward+ on Vulkan | 1.969 (1.930–2.009) | 2.591 (2.538–2.664) | -0.622 | no | no | no | candidate | 451.93 / 346.44 |
| B | Compatibility on OpenGL | 2.833 (2.817–2.878) | 2.591 (2.538–2.664) | +0.242 | no | no | no | incumbent | 310.16 / 346.44 |
| C | Mobile on D3D12 | 2.241 (2.241–2.275) | 3.969 (3.956–3.989) | -1.728 | yes | no | **yes, for the candidate** | candidate | 414.44 / 242.99 |
| C | Forward+ on Vulkan | 4.046 (3.952–4.074) | 3.969 (3.956–3.989) | +0.077 | no | yes | no | incumbent | 227.47 / 242.99 |
| C | Compatibility on OpenGL | 3.025 (3.017–3.032) | 3.969 (3.956–3.989) | -0.944 | yes | no | **yes, for the candidate** | candidate | 300.27 / 242.99 |

## TD-017 items 3, 4, 6 and 10: what the measurements give per candidate, exported release build

"Valid runs" counts the runs that pass the rule of TD-017 item 3 and carry the intended
conditions (preset, seed, quality, warm-up, duration, render scale, composition hash, build
type, user arguments), as `cold + warm` per condition. The last condition of item 6 (every
capability the approved look needs is shown by evidence) is not a measurement and is not in
this table.

| Candidate | Valid runs in A / B / C | Eligible (item 4) | Material advantage over the incumbent in | The incumbent's material advantage over it in | 1 % low FPS median not lower in each condition of its material advantage | The four measured conditions of item 6 hold | Lower p99 median than the incumbent in (item 10) |
|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1 + 3 / 1 + 3 / 1 + 3 | yes | – | – | – | – | – |
| Mobile on D3D12 | 1 + 3 / 1 + 3 / 1 + 3 | yes | C | none | yes | **yes** | A, B, C |
| Forward+ on Vulkan | 1 + 3 / 1 + 3 / 1 + 3 | yes | none | none | no material advantage | no | A, B |
| Compatibility on OpenGL | 1 + 3 / 1 + 3 / 1 + 3 | yes | C | none | yes | **yes** | C |

## TD-017 item 7: warm-run median of p99 in condition B, exported release build

| Candidate | Condition B p99 ms: median (min–max) |
|---|---|
| Forward+ on D3D12 (incumbent) | 2.591 (2.538–2.664) |
| Mobile on D3D12 | 2.214 (2.186–2.228) |
| Forward+ on Vulkan | 1.969 (1.930–2.009) |
| Compatibility on OpenGL | 2.833 (2.817–2.878) |
