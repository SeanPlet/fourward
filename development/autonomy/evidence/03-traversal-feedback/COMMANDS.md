# 03-traversal-feedback: commands and outcomes

## Session 1 (2027-01-01)

### 1.1 Work of the session
- Read the task, the pack sections and the code of the effects, the HUD callouts, the progress and
  the benchmark harness (which reads the nine effect node names; scope conflict, see the handover).
- New: `assets/effects/racer_effect_spark_merged.gdshader`, `assets/effects/racer_effect_pip_merged.gdshader`.
- Changed: `scripts/racers/racer_effects.gd` (enum `Layout { PER_SHAPE, MERGED }`, default
  `PER_SHAPE` = the nine Phase 02 multimeshes, unchanged code path; `MERGED` = three multimeshes
  "Sparks", "Pips", "Streaks"; `merged_mesh`, `ring_mesh`, `_build_merged`, `_draw_merged`,
  `_draw_merged_pips`, `get_multimesh_nodes`; `get_drawn_count` answers the nine part names in
  `MERGED`), `scripts/app/race_screen.gd` (its effects use `MERGED`).

### 1.2 `tools/dev/import`
Exit 0. Registered classes RaceScreen, RacerEffects; no error printed.

### 1.3 `tools/dev/run_tests` (after 1.1)
Exit 0. Last lines:
```
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=32 included=0
TESTS_DURATION run_msec=58186 since_engine_start_msec=58407
TESTS_INFO passed=1061 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=150 tests=1061 failed=0
```
`tests/racers/test_racer_effects.gd` (PER_SHAPE): `RACER_EFFECTS_CAPS seconds=60.00 frames=3600 most={ &"sparks": 19, &"pips": 3, &"trail": 20, &"accent": 13 }`
(unchanged numbers). `tests/hygiene/test_scripts.gd` 4652 ms (KI-080).

Not yet verified: the pictures of `MERGED` (no rendered capture made yet), the draw calls, and no
test of `MERGED` exists yet.

## Session 2 (2027-01-01)

### 2.1 Starting state
`tools/dev/import` exit 0 (no error line). `tools/dev/run_tests` exit 0:
```
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=32 included=0
TESTS_DURATION run_msec=58284 since_engine_start_msec=58502
TESTS_INFO passed=1061 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=150 tests=1061 failed=0
```
(`test_racer_effects.gd` 323 ms in that run; `test_scripts.gd` 4668 ms.)

### 2.2 The test of the layout MERGED
Changed: `scripts/racers/racer_effects.gd` (`get_merged_buffer`: the data handed to "Sparks" or
"Streaks" last), `tests/racers/test_racer_effects.gd` (new
`test_the_merged_layout_draws_the_instances_of_the_nine_multimeshes_with_three`: three nodes named
Sparks, Pips, Streaks against nine; instances made = sums of the caps; 320 frames of a PER_SHAPE twin
and a MERGED node fed the same frames, every part of `PART_NAMES` with the same drawn count in every
frame; every 16 frames the merged buffers equal the part data float for float, alpha = 0.25 x tier
index).

`tools/dev/run_tests -- --filter=res://tests/racers/test_racer_effects.gd` exit 0:
```
RACER_EFFECTS_MERGED frames=320 most={ "SparksTier1": 18, "SparksTier2": 18, "SparksTier3": 18, "PipsTier1": 1, "PipsTier2": 2, "PipsTier3": 3, "PipsUnlit": 2, "Trail": 20, "Accent": 12 }
TEST_SUITE res://tests/racers/test_racer_effects.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_effects.gd msec=445
TESTS_SUMMARY suites=1 tests=6 failed=0
```
The Phase 02 line of the suite is unchanged: `RACER_EFFECTS_CAPS ... most={ &"sparks": 19, &"pips": 3,
&"trail": 20, &"accent": 13 }`.

### 2.3 Before/after captures of the Phase 02 effect states (first MERGED pictures)
Scripts (this folder): `capture_effects.gd` (the fix1-2 scenario with `--layout`), `compare_images.gd`.

`tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_effects.gd --resolution 1280x720 -- --label=per_shape --layout=per_shape`
and the same with `--label=merged --layout=merged`: both print `saved=4` (D3D12, RTX 3080 Ti), the
drawn counts of the nine parts of the four racers are identical in both at every frame
(`[24,0,0,1,0,0,2,20,0]` x4 at 400, `[0,24,0,0,2,0,1,20,0]` x4 at 1250, `[0,0,24,0,0,3,0,20,20]` x4
at 2350 and 3290), `multimeshes_per_racer=9` vs `=3`.

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-feedback/compare_images.gd -- --before=per_shape --after=merged` exit 0:
```
IMAGE_DIFF frame=400 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0 box=none
IMAGE_DIFF frame=1250 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0 box=none
IMAGE_DIFF frame=2350 size=1280x720 pixels=921600 differing=33389 beyond_2_levels=33338 max_level=162 box=0,460-1279,719
IMAGE_DIFF frame=3290 size=1280x720 pixels=921600 differing=32397 beyond_2_levels=32050 max_level=159 box=0,472-1279,719
IMAGE_DIFF_DONE before=per_shape after=merged frames=4 missing=0
```
Read: sparks, pips and trails without a band are pixel-identical in the merged layout (the shape
collapse of the merged shaders works). The Overdrive frames differ in the lower part only, where the
accent bands and the trail streaks overlap: in "Streaks" the bands are drawn first, then the streaks;
in PER_SHAPE the renderer sorted the two multimeshes. NOT FIXED YET (session 3): look at
`captures/phase02_effects_*/frame_2350.png` and `comparisons/phase02_effects_diff/diff_2350.png`, try
the streaks first and the bands after (or the order that PER_SHAPE drew), capture again, diff again.
