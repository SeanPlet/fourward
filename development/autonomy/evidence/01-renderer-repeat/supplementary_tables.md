# Supplementary condition D of task 01-renderer-repeat (outside TD-017)

Written by `supplementary_tables.gd` from the 16 files of `supplementary/`. Do not edit by
hand. **Exported release build** `builds/renderer_repeat/renderer_repeat.exe`;
`--preset=stress_heavy --render-scale=2.0 --quality=medium`. Cells are `median (min–max)` of
the three warm runs (nearest rank). Not a condition of TD-017 and not part of its test.

## Warm runs, exported release build

| Configuration | p99 ms | Frame mean ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | `not_available` | p99 median minus incumbent, ms | Ranges overlap with the incumbent |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ on D3D12 (incumbent) | 2.885 (2.863–2.902) | 2.2137 (2.2070–2.2333) | 314.93 (310.62–321.47) | 0.3827 (0.3813–0.3831) | 1.8126 (1.8015–1.8204) | 226 (226–226) | [] | – | – |
| Mobile on D3D12 | 2.159 (2.136–2.205) | 1.3995 (1.3907–1.4107) | 419.76 (405.92–431.11) | 0.3232 (0.3201–0.3265) | 1.0750 (1.0602–1.0790) | 213 (213–213) | [] | -0.726 | no |
| Forward+ on Vulkan | 2.777 (2.772–2.804) | 2.1055 (2.0968–2.1118) | 346.25 (343.03–346.66) | 0.3953 (0.3952–0.3982) | 1.8002 (1.7987–1.8049) | 226 (226–226) | [] | -0.108 | no |
| Compatibility on OpenGL | 2.913 (2.825–3.094) | 2.0085 (1.9850–2.0229) | 298.59 (285.80–309.05) | 1.4345 (1.4147–1.4430) | 1.5046 (1.5032–1.5111) | 260 (260–260) | [] | +0.028 | yes |

## The listed settings that each configuration recorded (`context.quality`)

| Configuration | Recorded settings (identical in its four runs) |
|---|---|
| Forward+ on D3D12 (incumbent) | `{"directional_shadow":{"atlas_size":2048.0,"directional_shadow_max_distance":100.0,"directional_shadow_mode":1.0,"shadow_enabled":true,"soft_shadow_filter_quality":2.0},"environment":{"glow_enabled":true,"sdfgi_enabled":false,"ssao_enabled":false,"ssil_enabled":false,"volumetric_fog_enabled":false},"name":"medium","not_available":[],"provisional":true,"viewport":{"msaa_3d":1.0,"screen_space_aa":0.0,"use_debanding":true,"use_taa":false}}` |
| Mobile on D3D12 | `{"directional_shadow":{"atlas_size":2048.0,"directional_shadow_max_distance":100.0,"directional_shadow_mode":1.0,"shadow_enabled":true,"soft_shadow_filter_quality":2.0},"environment":{"glow_enabled":true,"sdfgi_enabled":false,"ssao_enabled":false,"ssil_enabled":false,"volumetric_fog_enabled":false},"name":"medium","not_available":[],"provisional":true,"viewport":{"msaa_3d":1.0,"screen_space_aa":0.0,"use_debanding":true,"use_taa":false}}` |
| Forward+ on Vulkan | `{"directional_shadow":{"atlas_size":2048.0,"directional_shadow_max_distance":100.0,"directional_shadow_mode":1.0,"shadow_enabled":true,"soft_shadow_filter_quality":2.0},"environment":{"glow_enabled":true,"sdfgi_enabled":false,"ssao_enabled":false,"ssil_enabled":false,"volumetric_fog_enabled":false},"name":"medium","not_available":[],"provisional":true,"viewport":{"msaa_3d":1.0,"screen_space_aa":0.0,"use_debanding":true,"use_taa":false}}` |
| Compatibility on OpenGL | `{"directional_shadow":{"atlas_size":2048.0,"directional_shadow_max_distance":100.0,"directional_shadow_mode":1.0,"shadow_enabled":true,"soft_shadow_filter_quality":2.0},"environment":{"glow_enabled":true,"sdfgi_enabled":false,"ssao_enabled":false,"ssil_enabled":false,"volumetric_fog_enabled":false},"name":"medium","not_available":[],"provisional":true,"viewport":{"msaa_3d":1.0,"screen_space_aa":0.0,"use_debanding":true,"use_taa":false}}` |

Configurations whose recorded settings differ from the incumbent's: 0.
