# Decision tables of task 00-renderer-selection

Written by `check_runs.gd` from the result files of `bench/`. Do not edit by hand.
Each warm cell is `median (min–max)` of the three warm runs; the median is taken by
nearest rank (`BenchStats.median_of`), so it is a measured value. Video memory is
`memory.video_bytes.mean` divided by 1048576.

## Condition A: `--preset=representative`

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1.4230 (1.4207–1.4270) | 1.683 (1.681–1.686) | 1.978 (1.953–1.998) | 457.57 (445.39–457.96) | 0.5034 (0.5028–0.5036) | 0.8228 (0.8176–0.8240) | 308 (308–308) | 360.1 (360.1–360.1) | 3 |
| Mobile on D3D12 | 1.3495 (1.3094–1.3622) | 1.604 (1.563–1.616) | 1.840 (1.779–1.959) | 471.13 (445.00–489.43) | 0.4805 (0.4752–0.5211) | 0.3641 (0.3544–0.3692) | 593 (593–593) | 221.0 (221.0–221.0) | 3 |
| Forward+ on Vulkan | 1.0844 (1.0739–1.0990) | 1.386 (1.365–1.415) | 1.565 (1.560–1.613) | 598.27 (560.94–602.00) | 0.4761 (0.4751–0.4776) | 0.8518 (0.8408–0.8591) | 308 (308–308) | 346.3 (346.3–346.3) | 3 |
| Compatibility on OpenGL | 1.9410 (1.9362–1.9461) | 2.277 (2.259–2.285) | 2.907 (2.723–2.947) | 300.50 (291.38–319.18) | 1.5920 (1.5886–1.5981) | 0.6448 (0.6434–0.6471) | 683 (683–683) | 105.8 (105.8–105.8) | 3 |

## Condition B: `--preset=heavy`

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1.4894 (1.4871–1.5522) | 1.742 (1.725–1.858) | 1.990 (1.914–2.315) | 413.97 (386.35–482.24) | 0.5419 (0.5375–0.5803) | 0.8543 (0.8525–0.8642) | 361 (361–361) | 360.1 (360.1–360.1) | 3 |
| Mobile on D3D12 | 1.6941 (1.6552–1.7514) | 2.002 (1.967–2.048) | 2.179 (2.149–2.611) | 416.37 (344.09–423.01) | 0.6160 (0.6119–0.6943) | 0.4609 (0.4502–0.4722) | 957 (957–957) | 221.0 (221.0–221.0) | 3 |
| Forward+ on Vulkan | 1.1242 (1.0958–1.1435) | 1.402 (1.356–1.462) | 1.605 (1.530–1.713) | 571.50 (549.69–605.89) | 0.5366 (0.5301–0.5671) | 0.8730 (0.8629–0.8864) | 361 (361–361) | 346.3 (346.3–346.3) | 3 |
| Compatibility on OpenGL | 2.3232 (2.3216–2.3261) | 2.694 (2.677–2.703) | 3.529 (3.474–3.582) | 254.08 (253.15–255.21) | 1.9627 (1.9598–1.9636) | 0.6910 (0.6909–0.6935) | 1084 (1084–1084) | 105.8 (105.8–105.8) | 3 |

## Condition C: `--preset=heavy --render-scale=2.0` (GPU-load proxy)

| Candidate | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Video memory MiB | Warm runs |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 3.0833 (3.0711–3.1005) | 3.581 (3.569–3.606) | 3.833 (3.822–3.853) | 253.32 (253.03–253.50) | 0.6015 (0.5975–0.6044) | 2.7185 (2.7143–2.7243) | 361 (361–361) | 1112.1 (1112.1–1112.1) | 3 |
| Mobile on D3D12 | 1.7976 (1.7541–1.8063) | 2.137 (2.073–2.143) | 2.587 (2.306–2.736) | 343.36 (332.12–357.12) | 0.6848 (0.6210–0.6849) | 1.1761 (1.1734–1.1806) | 957 (957–957) | 625.7 (625.7–625.7) | 3 |
| Forward+ on Vulkan | 3.0785 (3.0611–3.0937) | 3.563 (3.550–3.577) | 3.793 (3.766–3.815) | 236.93 (235.63–239.24) | 0.6178 (0.6010–0.6185) | 2.8282 (2.8158–2.8366) | 361 (361–361) | 1095.6 (1095.6–1095.6) | 3 |
| Compatibility on OpenGL | 2.3241 (2.3070–2.3623) | 2.734 (2.677–2.798) | 3.255 (3.166–3.585) | 270.86 (252.56–279.83) | 1.9622 (1.9343–1.9799) | 1.4190 (1.4160–1.4432) | 1084 (1084–1084) | 351.0 (351.0–351.0) | 3 |

## Cold runs beside the warm medians

| Condition | Candidate | Scene ready ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measurement: cold / warm median | Compilations inside the measurement: cold | Cold p99 ms | Cold max ms | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|
| A | Forward+ on D3D12 (incumbent) | 849 / 820 | 48.9 / 46.6 | 32.1 / 32.0 | 37 / 37 | 0 | 1.927 | 3.209 | 0 |
| A | Mobile on D3D12 | 805 / 720 | 42.2 / 40.8 | 27.2 / 31.2 | 29 / 29 | 0 | 1.854 | 3.000 | 0 |
| A | Forward+ on Vulkan | 1343 / 869 | 41.4 / 41.0 | 5.8 / 5.8 | 37 / 37 | 0 | 1.557 | 2.425 | 0 |
| A | Compatibility on OpenGL | 849 / 833 | 112.0 / 64.7 | 28.5 / 15.7 | 0 / 0 | 0 | 2.874 | 4.097 | 0 |
| B | Forward+ on D3D12 (incumbent) | 836 / 826 | 52.7 / 53.4 | 25.8 / 32.4 | 37 / 37 | 0 | 1.950 | 3.048 | 0 |
| B | Mobile on D3D12 | 746 / 747 | 45.8 / 44.8 | 28.8 / 23.5 | 29 / 29 | 0 | 2.210 | 3.640 | 0 |
| B | Forward+ on Vulkan | 881 / 908 | 48.1 / 49.7 | 7.8 / 7.1 | 37 / 37 | 0 | 1.559 | 2.615 | 0 |
| B | Compatibility on OpenGL | 836 / 843 | 61.8 / 65.9 | 16.0 / 14.9 | 0 / 0 | 0 | 3.511 | 4.662 | 0 |
| C | Forward+ on D3D12 (incumbent) | 895 / 857 | 86.0 / 84.0 | 27.5 / 33.2 | 37 / 37 | 0 | 3.804 | 5.852 | 0 |
| C | Mobile on D3D12 | 732 / 725 | 59.2 / 59.6 | 29.1 / 33.6 | 29 / 29 | 0 | 2.269 | 3.900 | 0 |
| C | Forward+ on Vulkan | 916 / 940 | 73.9 / 70.3 | 9.3 / 9.1 | 37 / 37 | 0 | 3.721 | 5.820 | 0 |
| C | Compatibility on OpenGL | 817 / 833 | 70.6 / 73.5 | 15.2 / 15.4 | 0 / 0 | 0 | 3.651 | 5.347 | 0 |

## Settings of the `high` profile that a candidate lacks

| Candidate | `context.quality.not_available` |
|---|---|
| Forward+ on D3D12 (incumbent) | [] |
| Mobile on D3D12 | ["ssao_enabled"] |
| Forward+ on Vulkan | [] |
| Compatibility on OpenGL | [] |

## TD-017 item 5: each candidate against the incumbent

| Condition | Candidate | p99 ms: median (min–max) | Incumbent p99 ms: median (min–max) | Candidate minus incumbent, ms | At least 0.83 ms apart | Ranges overlap | Material | Lower p99 median | 1 % low FPS median: candidate / incumbent |
|---|---|---|---|---|---|---|---|---|---|
| A | Mobile on D3D12 | 1.840 (1.779–1.959) | 1.978 (1.953–1.998) | -0.138 | no | yes | no | candidate | 471.13 / 457.57 |
| A | Forward+ on Vulkan | 1.565 (1.560–1.613) | 1.978 (1.953–1.998) | -0.413 | no | no | no | candidate | 598.27 / 457.57 |
| A | Compatibility on OpenGL | 2.907 (2.723–2.947) | 1.978 (1.953–1.998) | +0.929 | yes | no | **yes, for the incumbent** | incumbent | 300.50 / 457.57 |
| B | Mobile on D3D12 | 2.179 (2.149–2.611) | 1.990 (1.914–2.315) | +0.189 | no | yes | no | incumbent | 416.37 / 413.97 |
| B | Forward+ on Vulkan | 1.605 (1.530–1.713) | 1.990 (1.914–2.315) | -0.385 | no | no | no | candidate | 571.50 / 413.97 |
| B | Compatibility on OpenGL | 3.529 (3.474–3.582) | 1.990 (1.914–2.315) | +1.539 | yes | no | **yes, for the incumbent** | incumbent | 254.08 / 413.97 |
| C | Mobile on D3D12 | 2.587 (2.306–2.736) | 3.833 (3.822–3.853) | -1.246 | yes | no | **yes, for the candidate** | candidate | 343.36 / 253.32 |
| C | Forward+ on Vulkan | 3.793 (3.766–3.815) | 3.833 (3.822–3.853) | -0.040 | no | no | no | candidate | 236.93 / 253.32 |
| C | Compatibility on OpenGL | 3.255 (3.166–3.585) | 3.833 (3.822–3.853) | -0.578 | no | no | no | candidate | 270.86 / 253.32 |

## TD-017 items 3, 4, 6 and 10: what the measurements give per candidate

"Valid runs" counts the runs that pass the rule of TD-017 item 3 and carry the intended
conditions, as `cold + warm` per condition. The last condition of item 6 (every capability
the approved look needs is shown by evidence) is not a measurement and is not in this table.

| Candidate | Valid runs in A / B / C | Eligible (item 4) | Material advantage over the incumbent in | The incumbent's material advantage over it in | 1 % low FPS median not lower in each condition of its material advantage | The four measured conditions of item 6 hold | Lower p99 median than the incumbent in (item 10) |
|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 1 + 3 / 1 + 3 / 1 + 3 | yes | – | – | – | – | – |
| Mobile on D3D12 | 1 + 3 / 1 + 3 / 1 + 3 | yes | C | none | yes | **yes** | A, C |
| Forward+ on Vulkan | 1 + 3 / 1 + 3 / 1 + 3 | yes | none | none | no material advantage | no | A, B, C |
| Compatibility on OpenGL | 1 + 3 / 1 + 3 / 1 + 3 | yes | none | A, B | no material advantage | no | C |
