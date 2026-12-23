FOLDER bench json_files=78
FOLDER bench_exported json_files=29
FOLDER bench_exported_setting_off json_files=6
INTEGRITY files=113 editor=78 exported=35 cold=5 warm=108
MACHINE {"cpu_logical_cores":12.0,"cpu_name":"Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz","gpu_api_version":"12_0","gpu_driver_name":"NVIDIA","gpu_driver_version":"32.0.16.2147","gpu_name":"NVIDIA GeForce RTX 3080 Ti","max_fps":0.0,"os_name":"Windows","os_version":"10.0.19045","physics_ticks_per_second":60.0,"ram_bytes":34289475584.0,"rendering_driver":"d3d12","rendering_method":"forward_plus","screen_refresh_hz":165.08,"screen_size":[2560.0,1440.0],"seed":20261222.0,"vsync_mode":"disabled","window_mode":"windowed"}
WORST_FRAME run=density_32_scale1_warm1 max_ms=8.933
PEAKS static_bytes=262371944 video_bytes=1167118336 exported_static_bytes=0
RUN_WINDOW first=2026-12-23T03:48:27 last=2026-12-23T05:17:53
OVERLAP smallest_distance_between_scene_ready_stamps_s=26 pair=quality_high_warm2 -> quality_high_warm3
INDEX bench lists=78 of=78
INDEX bench_exported lists=29 of=29
INDEX bench_exported_setting_off lists=6 of=6

== Editor binary ==
ROW baseline (density 1, scale 1.0, high) warm_runs=9
  frame mean ms                                  1.4263 (1.3874–1.4358) found
  p99 ms                                         2.006 (1.836–2.179) found
  1 % low FPS                                    422.11 (411.90–476.20) found
  render CPU ms                                  0.5043 (0.4732–0.5087) found
  render GPU ms                                  0.8530 (0.8105–0.8564) found
  draw calls                                     308 (307–308) found
  primitives                                     58872 (58866–58873) found
  p99 median against 4.165 ms: inside (2.159 ms)
ROW profile medium warm_runs=3
  frame mean ms                                  1.2664 (1.2636–1.2710) found
  p99 ms                                         1.809 (1.772–1.907) found
  1 % low FPS                                    504.06 (463.91–505.55) found
  render CPU ms                                  0.4442 (0.4420–0.4540) found
  render GPU ms                                  0.5278 (0.5266–0.5282) found
  draw calls                                     247 (247–247) found
  primitives                                     45109 (45108–45109) found
  p99 median against 4.165 ms: inside (2.356 ms)
ROW profile low warm_runs=3
  frame mean ms                                  1.2338 (1.2216–1.2395) found
  p99 ms                                         1.800 (1.763–1.827) found
  1 % low FPS                                    504.52 (481.14–505.46) found
  render CPU ms                                  0.4833 (0.4813–0.4910) found
  render GPU ms                                  0.3295 (0.3293–0.3328) found
  draw calls                                     232 (232–232) found
  primitives                                     40576 (40576–40578) found
  p99 median against 4.165 ms: inside (2.365 ms)
ROW layers track warm_runs=3
  frame mean ms                                  0.9134 (0.9043–0.9322) found
  p99 ms                                         1.368 (1.340–1.400) found
  1 % low FPS                                    668.69 (662.18–697.98) found
  render CPU ms                                  0.1993 (0.1969–0.2013) found
  render GPU ms                                  0.7087 (0.7007–0.7182) found
  draw calls                                     61 (61–61) found
  primitives                                     2432 (2432–2432) found
  p99 median against 4.165 ms: inside (2.797 ms)
ROW layers +facades warm_runs=3
  frame mean ms                                  1.1378 (1.1375–1.1457) found
  p99 ms                                         1.559 (1.555–1.687) found
  1 % low FPS                                    573.83 (539.86–589.80) found
  render CPU ms                                  0.3829 (0.3792–0.3836) found
  render GPU ms                                  0.8347 (0.8297–0.8387) found
  draw calls                                     243 (243–243) found
  primitives                                     28807 (28801–28807) found
  p99 median against 4.165 ms: inside (2.606 ms)
ROW layers +crowd warm_runs=3
  frame mean ms                                  1.1798 (1.1763–1.1803) found
  p99 ms                                         1.638 (1.621–1.660) found
  1 % low FPS                                    509.33 (474.68–545.00) found
  render CPU ms                                  0.4058 (0.4050–0.4129) found
  render GPU ms                                  0.8500 (0.8472–0.8505) found
  draw calls                                     266 (266–266) found
  primitives                                     49701 (49701–49702) found
  p99 median against 4.165 ms: inside (2.527 ms)
ROW layers +skyline warm_runs=3
  frame mean ms                                  1.2048 (1.1978–1.2076) found
  p99 ms                                         1.709 (1.600–1.849) found
  1 % low FPS                                    489.82 (437.24–561.50) found
  render CPU ms                                  0.4187 (0.4164–0.4188) found
  render GPU ms                                  0.8524 (0.8515–0.8541) found
  draw calls                                     276 (276–276) found
  primitives                                     50416 (50416–50416) found
  p99 median against 4.165 ms: inside (2.456 ms)
ROW layers +train warm_runs=3
  frame mean ms                                  1.2558 (1.2542–1.2641) found
  p99 ms                                         1.764 (1.726–1.771) found
  1 % low FPS                                    483.94 (480.60–516.78) found
  render CPU ms                                  0.4328 (0.4312–0.4337) found
  render GPU ms                                  0.8528 (0.8522–0.8537) found
  draw calls                                     283 (283–283) found
  primitives                                     50518 (50518–50518) found
  p99 median against 4.165 ms: inside (2.401 ms)
ROW layers +racers warm_runs=3
  frame mean ms                                  1.2824 (1.2784–1.2866) found
  p99 ms                                         1.762 (1.750–1.847) found
  1 % low FPS                                    502.74 (457.63–510.57) found
  render CPU ms                                  0.4458 (0.4447–0.4484) found
  render GPU ms                                  0.8578 (0.8563–0.8585) found
  draw calls                                     299 (299–299) found
  primitives                                     58169 (58164–58169) found
  p99 median against 4.165 ms: inside (2.403 ms)
ROW 1280x720 warm_runs=3
  frame mean ms                                  1.3947 (1.3786–1.3977) found
  p99 ms                                         1.945 (1.866–1.949) found
  1 % low FPS                                    443.39 (435.84–469.97) found
  render CPU ms                                  0.4946 (0.4893–0.4947) found
  render GPU ms                                  0.4525 (0.4516–0.4531) found
  draw calls                                     308 (307–308) found
  primitives                                     58872 (58866–58873) found
  p99 median against 4.165 ms: inside (2.220 ms)
ROW proxy representative scale 2.0 warm_runs=3
  frame mean ms                                  3.1251 (3.0980–3.1258) found
  p99 ms                                         3.839 (3.791–3.839) found
  1 % low FPS                                    253.75 (252.91–257.05) found
  render CPU ms                                  0.5221 (0.5204–0.5356) found
  render GPU ms                                  2.6787 (2.6504–2.6795) found
  draw calls                                     308 (308–308) found
  primitives                                     58868 (58867–58873) found
  p99 median against 4.165 ms: inside (0.326 ms)
ROW heavy scale 1.0 warm_runs=3
  frame mean ms                                  1.5493 (1.5256–1.5556) found
  p99 ms                                         2.278 (1.999–2.281) found
  1 % low FPS                                    398.13 (397.12–444.00) found
  render CPU ms                                  0.5791 (0.5434–0.5813) found
  render GPU ms                                  0.8806 (0.8801–0.8851) found
  draw calls                                     361 (361–361) found
  primitives                                     109287 (109286–109287) found
  p99 median against 4.165 ms: inside (1.887 ms)
ROW proxy heavy scale 2.0 warm_runs=3
  frame mean ms                                  3.1979 (3.1963–3.2101) found
  p99 ms                                         3.936 (3.914–3.936) found
  1 % low FPS                                    248.41 (247.38–248.43) found
  render CPU ms                                  0.6142 (0.6028–0.6161) found
  render GPU ms                                  2.7501 (2.7490–2.7561) found
  draw calls                                     361 (361–361) found
  primitives                                     109287 (109287–109287) found
  p99 median against 4.165 ms: inside (0.229 ms)
ROW density 0p5 scale 1.0 warm_runs=3
  frame mean ms                                  1.2843 (1.2778–1.2851) found
  p99 ms                                         1.856 (1.770–1.901) found
  1 % low FPS                                    460.15 (442.81–496.35) found
  render CPU ms                                  0.4094 (0.4075–0.4133) found
  render GPU ms                                  0.8471 (0.8465–0.8495) found
  draw calls                                     271 (271–271) found
  primitives                                     35002 (35001–35003) found
  p99 median against 4.165 ms: inside (2.309 ms)
ROW density 2 scale 1.0 warm_runs=3
  frame mean ms                                  1.5531 (1.5132–1.5536) found
  p99 ms                                         2.330 (1.984–2.390) found
  1 % low FPS                                    384.08 (376.31–433.88) found
  render CPU ms                                  0.5759 (0.5424–0.5838) found
  render GPU ms                                  0.8822 (0.8819–0.8846) found
  draw calls                                     361 (361–361) found
  primitives                                     109287 (109286–109287) found
  p99 median against 4.165 ms: inside (1.835 ms)
ROW density 4 scale 1.0 warm_runs=3
  frame mean ms                                  1.6994 (1.6876–1.7348) found
  p99 ms                                         2.318 (2.255–2.647) found
  1 % low FPS                                    378.25 (345.23–381.50) found
  render CPU ms                                  0.6720 (0.6651–0.7161) found
  render GPU ms                                  0.9411 (0.9391–0.9447) found
  draw calls                                     397 (397–397) found
  primitives                                     209810 (209809–209811) found
  p99 median against 4.165 ms: inside (1.847 ms)
ROW density 8 scale 1.0 warm_runs=3
  frame mean ms                                  1.9877 (1.9627–2.0248) found
  p99 ms                                         2.551 (2.507–2.848) found
  1 % low FPS                                    348.47 (319.41–366.54) found
  render CPU ms                                  0.9078 (0.9031–0.9701) found
  render GPU ms                                  1.0094 (1.0091–1.0149) found
  draw calls                                     434 (434–434) found
  primitives                                     414803 (414803–414850) found
  p99 median against 4.165 ms: inside (1.614 ms)
ROW density 16 scale 1.0 warm_runs=3
  frame mean ms                                  2.6238 (2.6033–2.6654) found
  p99 ms                                         3.386 (3.199–3.615) found
  1 % low FPS                                    253.71 (252.84–285.89) found
  render CPU ms                                  1.4249 (1.4194–1.5036) found
  render GPU ms                                  1.2239 (1.2214–1.2271) found
  draw calls                                     466 (466–466) found
  primitives                                     822309 (822307–822734) found
  p99 median against 4.165 ms: inside (0.779 ms)
ROW density 32 scale 1.0 warm_runs=3
  frame mean ms                                  3.9620 (3.9419–3.9624) found
  p99 ms                                         5.028 (4.978–5.109) found
  1 % low FPS                                    173.69 (167.14–177.35) found
  render CPU ms                                  2.6090 (2.5992–2.6182) found
  render GPU ms                                  1.5918 (1.5880–1.5918) found
  draw calls                                     505 (505–505) found
  primitives                                     1635198 (1635195–1635572) found
  p99 median against 4.165 ms: EXCEEDS (0.863 ms)
ROW density 0p5 scale 2.0 warm_runs=3
  frame mean ms                                  3.0952 (3.0916–3.1016) found
  p99 ms                                         3.813 (3.785–3.831) found
  1 % low FPS                                    255.17 (255.15–256.86) found
  render CPU ms                                  0.4172 (0.4156–0.4174) found
  render GPU ms                                  2.6428 (2.6386–2.6472) found
  draw calls                                     271 (271–271) found
  primitives                                     35003 (35002–35003) found
  p99 median against 4.165 ms: inside (0.352 ms)
ROW density 2 scale 2.0 warm_runs=3
  frame mean ms                                  3.1975 (3.1916–3.2153) found
  p99 ms                                         3.924 (3.915–3.955) found
  1 % low FPS                                    247.87 (245.61–248.43) found
  render CPU ms                                  0.6049 (0.6027–0.6183) found
  render GPU ms                                  2.7493 (2.7490–2.7598) found
  draw calls                                     361 (361–361) found
  primitives                                     109287 (109286–109288) found
  p99 median against 4.165 ms: inside (0.241 ms)
ROW density 4 scale 2.0 warm_runs=3
  frame mean ms                                  3.3451 (3.3335–3.3495) found
  p99 ms                                         4.043 (4.038–4.064) found
  1 % low FPS                                    239.72 (238.75–241.21) found
  render CPU ms                                  0.7397 (0.7390–0.7535) found
  render GPU ms                                  2.8783 (2.8762–2.8844) found
  draw calls                                     397 (397–397) found
  primitives                                     209809 (209809–209810) found
  p99 median against 4.165 ms: inside (0.122 ms)
ROW density 8 scale 2.0 warm_runs=3
  frame mean ms                                  3.5160 (3.4789–3.5399) found
  p99 ms                                         4.253 (4.169–4.258) found
  1 % low FPS                                    229.47 (229.22–232.89) found
  render CPU ms                                  0.9921 (0.9606–1.0023) found
  render GPU ms                                  3.0488 (3.0296–3.0606) found
  draw calls                                     434 (433–434) found
  primitives                                     414803 (414800–414851) found
  p99 median against 4.165 ms: EXCEEDS (0.088 ms)

== Exported release build ==
ROW exported density 1 scale 1.0 warm_runs=9
  frame mean ms                                  1.3914 (1.3708–1.4086) found
  p99 ms                                         1.888 (1.833–1.915) found
  1 % low FPS                                    468.43 (432.97–502.00) found
  render CPU ms                                  0.4624 (0.4559–0.4645) found
  render GPU ms                                  0.8265 (0.8092–0.8498) found
  draw calls                                     308 (307–308) found
  primitives                                     58873 (58867–58874) found
  p99 median against 4.165 ms: inside (2.277 ms)
ROW exported density 1 scale 2.0 warm_runs=9
  frame mean ms                                  3.1281 (3.0767–3.1455) found
  p99 ms                                         3.903 (3.843–3.946) found
  1 % low FPS                                    247.94 (245.36–249.64) found
  render CPU ms                                  0.5116 (0.5071–0.5157) found
  render GPU ms                                  2.6812 (2.6331–2.6952) found
  draw calls                                     307 (307–308) found
  primitives                                     58872 (58851–58874) found
  p99 median against 4.165 ms: inside (0.262 ms)
ROW exported density 4 scale 1.0 warm_runs=3
  frame mean ms                                  1.6852 (1.6789–1.6874) found
  p99 ms                                         2.199 (2.175–2.220) found
  1 % low FPS                                    398.89 (390.41–402.15) found
  render CPU ms                                  0.6515 (0.6513–0.6515) found
  render GPU ms                                  0.9066 (0.8990–0.9128) found
  draw calls                                     397 (397–397) found
  primitives                                     209809 (209808–209810) found
  p99 median against 4.165 ms: inside (1.966 ms)
ROW exported density 4 scale 2.0 warm_runs=3
  frame mean ms                                  3.3003 (3.2789–3.3213) found
  p99 ms                                         4.073 (4.047–4.078) found
  1 % low FPS                                    237.87 (236.38–240.93) found
  render CPU ms                                  0.7300 (0.7250–0.7380) found
  render GPU ms                                  2.8446 (2.8268–2.8614) found
  draw calls                                     397 (397–397) found
  primitives                                     209810 (209807–209811) found
  p99 median against 4.165 ms: inside (0.092 ms)
ROW exported density 8 scale 2.0 warm_runs=3
  frame mean ms                                  3.5094 (3.4977–3.5410) found
  p99 ms                                         4.300 (4.254–4.300) found
  1 % low FPS                                    225.87 (222.10–225.91) found
  render CPU ms                                  0.9820 (0.9636–0.9946) found
  render GPU ms                                  3.0475 (3.0403–3.0571) found
  draw calls                                     434 (434–434) found
  primitives                                     414803 (414800–414849) found
  p99 median against 4.165 ms: EXCEEDS (0.135 ms)
ROW exported setting off scale 1.0 warm_runs=3
  frame mean ms                                  1.3907 (1.3891–1.4491) found
  p99 ms                                         1.976 (1.916–2.477) found
  1 % low FPS                                    432.25 (353.25–452.53) found
  render CPU ms                                  0.4653 (0.4616–0.4974) found
  render GPU ms                                  0.8374 (0.8255–0.8412) found
  draw calls                                     308 (308–308) found
  primitives                                     58874 (58874–58874) NOT FOUND
  p99 median against 4.165 ms: inside (2.189 ms)
ROW exported setting off scale 2.0 warm_runs=3
  frame mean ms                                  3.1299 (3.1221–3.1326) found
  p99 ms                                         3.897 (3.887–3.911) found
  1 % low FPS                                    246.48 (246.05–249.03) found
  render CPU ms                                  0.5108 (0.5092–0.5126) found
  render GPU ms                                  2.6805 (2.6750–2.6831) found
  draw calls                                     308 (307–308) found
  primitives                                     58874 (58868–58874) NOT FOUND
  p99 median against 4.165 ms: inside (0.268 ms)

== Cold runs (single runs, never aggregated) ==
COLD quality_high_cold1 ready_ms=867 first_frame_ms=48.7 worst_warmup_ms=30.6 compiled_before=37 mean=1.4259 p99=2.057
  cold mean | p95 | p99 of quality_high_cold1    | 1.4259 | 1.696 | 2.057 | found
COLD quality_medium_cold1 ready_ms=832 first_frame_ms=36.0 worst_warmup_ms=26.9 compiled_before=28 mean=1.2623 p99=1.841
  cold mean | p95 | p99 of quality_medium_cold1  | 1.2623 | 1.535 | 1.841 | found
COLD quality_low_cold1 ready_ms=833 first_frame_ms=30.8 worst_warmup_ms=24.4 compiled_before=21 mean=1.2380 p99=1.717
  cold mean | p95 | p99 of quality_low_cold1     | 1.2380 | 1.466 | 1.717 | found
COLD exported_high_cold1 ready_ms=741 first_frame_ms=2110.9 worst_warmup_ms=44.4 compiled_before=37 mean=1.4605 p99=2.337
  cold mean | p95 | p99 of exported_high_cold1   | 1.4605 | 1.841 | 2.337 | found
COLD exported_high_repeat_cold1 ready_ms=717 first_frame_ms=49.4 worst_warmup_ms=22.3 compiled_before=37 mean=1.3942 p99=1.885
  cold mean | p95 | p99 of exported_high_repeat_cold1 | 1.3942 | 1.649 | 1.885 | found

== Budget values: largest value of any warm run at density 4 ==
BUDGET_FILE provisional=true limits=17
  frame_time_ms.p99                    limit=4.165 (one half of 8.33)
  render_counts.draw_calls.mean        limit=397 runs_max=397 representative_max=308 share=78% equal
  render_counts.draw_calls.max         limit=414 runs_max=414 representative_max=324 share=78% equal
  render_counts.primitives.mean        limit=209811 runs_max=209811 representative_max=58873 share=28% equal
  render_counts.primitives.max         limit=236420 runs_max=236420 representative_max=64856 share=27% equal
  render_counts.objects.mean           limit=1887 runs_max=1887 representative_max=683 share=36% equal
  composition.distinct_materials       limit=38 runs_max=38 representative_max=38 share=100% equal
  composition.mesh_surfaces            limit=3020 runs_max=3020 representative_max=1004 share=33% equal
  memory.texture_bytes.max             limit=330371072 runs_max=330371072 representative_max=330371072 share=100% equal
  memory.video_bytes.max               limit=377622528 runs_max=377622528 representative_max=377622528 share=100% equal
  composition.lights                   limit=1 runs_max=1 representative_max=1 share=100% equal
  composition.shadow_casting_lights    limit=1 runs_max=1 representative_max=1 share=100% equal
  composition.particle_emitters        limit=9 runs_max=9 representative_max=9 share=100% equal
  composition.particle_count           limit=352 runs_max=352 representative_max=352 share=100% equal
  nodes.count.max                      limit=3241 runs_max=3241 representative_max=1225 share=38% equal
  colliders.collision_shapes           limit=159 runs_max=159 representative_max=159 share=100% equal
  colliders.physics_bodies             limit=13 runs_max=13 representative_max=13 share=100% equal

== Frame mean minus render GPU mean (medians), render scale 2.0 ==
  density 0p5: 0.4524 ms
  density 1: 0.4464 ms
  density 2: 0.4482 ms
  density 4: 0.4668 ms
  density 8: 0.4672 ms
== The same at render scale 1.0 ==
  density 0p5: 0.4372 ms
  density 32: 2.3702 ms
== Composition of the layer rows ==
  layers_1_track nodes=395 mesh_instances=216 multimesh_instances=0 particles=0 objects=152 (152–152)
  layers_2_facades nodes=1092 mesh_instances=888 multimesh_instances=160 particles=0 objects=594 (594–594)
  layers_3_crowd nodes=1165 mesh_instances=936 multimesh_instances=360 particles=0 objects=639 (639–639)
  layers_4_skyline nodes=1190 mesh_instances=936 multimesh_instances=456 particles=0 objects=649 (649–649)
  layers_5_train nodes=1202 mesh_instances=943 multimesh_instances=456 particles=0 objects=658 (658–658)
  layers_6_racers nodes=1214 mesh_instances=947 multimesh_instances=456 particles=0 objects=674 (674–674)
  layers_7_fx nodes=1223 mesh_instances=947 multimesh_instances=456 particles=352 objects=683 (683–683)
== Composition hashes ==
  heavy_scale1      d3e12cf57f9d720dc90e899229787e8a4e13c7f8a14494521b01d44af13eedba
  density_2_scale1  d3e12cf57f9d720dc90e899229787e8a4e13c7f8a14494521b01d44af13eedba
== Counts that the sweep varies, per density at render scale 1.0 (median) ==
  density 0p5 objects=480 (480–480) nodes=889 (889–889) video_MiB=360.1 (360.1–360.1)
  density 2 objects=1084 (1084–1084) nodes=1897 (1897–1897) video_MiB=360.1 (360.1–360.1)
  density 4 objects=1887 (1887–1887) nodes=3241 (3241–3241) video_MiB=360.1 (360.1–360.1)
  density 8 objects=3503 (3503–3503) nodes=5945 (5945–5945) video_MiB=361.1 (361.1–361.1)
  density 16 objects=6715 (6715–6715) nodes=11337 (11337–11337) video_MiB=363.8 (363.8–363.8)
  density 32 objects=13153 (13153–13153) nodes=22121 (22121–22121) video_MiB=369.0 (369.0–369.0)

CELLS checked=215 found_in_documents=213
PROBLEMS 2
PROBLEM cell not found in the document(s): primitives = 58874 (58874–58874)
PROBLEM cell not found in the document(s): primitives = 58874 (58868–58874)
