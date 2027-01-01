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

## Session 3 (2027-01-01)

### 3.1 The order of "Streaks" fixed
Seen in `captures/phase02_effects_per_shape/frame_2350.png` against the merged one of 2.3: in
PER_SHAPE the accent band lies over the yellow trail streaks (the streaks show tinted by the band
colour); in MERGED (2.3) the yellow streaks lay over the band. Changed `RacerEffects._draw_merged`:
"Streaks" now holds the streaks of the trail first, then the bands of an Overdrive (a multimesh draws
its instances in order), with the comments; `_check_merged_data` of
`tests/racers/test_racer_effects.gd` checks that order.

`tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_effects.gd --resolution 1280x720 -- --label=merged --layout=merged`
(the PER_SHAPE pictures of 2.3 kept as the "before"): `saved=4 multimeshes_per_racer=3`, drawn counts
identical to 2.3 at all four frames.

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-feedback/compare_images.gd -- --before=per_shape --after=merged` exit 0:
```
IMAGE_DIFF frame=400 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0 box=none
IMAGE_DIFF frame=1250 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0 box=none
IMAGE_DIFF frame=2350 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0 box=none
IMAGE_DIFF frame=3290 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0 box=none
IMAGE_DIFF_DONE before=per_shape after=merged frames=4 missing=0
```
The four Phase 02 effect states are pixel-identical in both layouts (before the grind sparks).

### 3.2 Grind sparks, rail lean, rail callouts, draft indicator, progress binding (code)
Changed/new: `scripts/racers/racer_effects_config.gd` (grind spark tunables, script defaults only),
`racer_effects_model.gd` (grind spark pool), `racer_effects.gd` (MERGED draws them, star shape 3),
`assets/effects/racer_effect_spark_merged.gdshader` (comment), new `scripts/racers/racer_lean.gd`,
`racer_visual.gd` (roll of the model on a rail), `scripts/ui/hud_callout_model.gd` (GRIND, RAIL
TRANSFER, ROUTE TRANSITION), `hud_callout_row.gd`, new `scripts/ui/hud_draft_indicator.gd`,
`race_hud.gd`, `hud_format.gd` (`mapped_share`), `hud_view_model.gd` (progress = mapped share),
`scripts/capture/hud_capture.gd` (expectation), `resources/ui/fourward_theme.tres` (styles
callout_grind, callout_transfer, callout_route, draft_mark), `resources/ui/ui_text_en.tres` (4 texts);
tests `tests/racers/test_racer_effects.gd`, `tests/ui/test_flow_hud.gd`, `tests/ui/test_race_hud.gd`,
`tests/ui/test_hud_view_model.gd`.

- `tools/dev/run_tests -- --filter=res://tests/racers/test_racer_effects.gd` exit 0: tests=6 failed=0,
  459 ms; `RACER_EFFECTS_MERGED ... "GrindSparks": 12` (cap 16); Phase 02 line unchanged
  (`most={ &"sparks": 19, &"pips": 3, &"trail": 20, &"accent": 13 }`).
- `tools/dev/import` exit 0 twice (RacerLean, then HudDraftIndicator registered; no error line).
- `tools/dev/run_tests -- --filter=res://tests/ui` exit 0: suites=6 tests=29 failed=0
  (test_flow_hud 353 ms with the three rail callouts: own labels, own shapes, outside the centre
  corridor and inside the margin at 1920x1080, 1280x720, 2560x1080; test_race_hud 207 ms with the
  progress source = mapped share; test_hud_view_model 49 ms).
- NOT YET RUN: the full default run, the draft indicator test, the Phase 03 progress test, the F5
  read-out, the technical race test, captures and the draw-call probe.

## Session 4 (2027-01-01)

### 4.1 New tests: draft indicator, progress at merges, F5 read-out, lean and grind sparks
New: `tests/ui/test_traversal_hud.gd`, `tests/racers/test_traversal_effects.gd`. Changed:
`scripts/debug/skill_readout.gd` (`grind_line`, `draft_line`), `tests/debug/test_state_readout.gd`
(`_check_traversal_lines`), `tests/ui/test_ui_theme.gd` (the scan list names
`hud_draft_indicator.gd`).

`tools/dev/run_tests -- --filter=res://tests/ui/test_traversal_hud.gd` exit 0:
```
TRAVERSAL_HUD_CONNECTORS kinds={ 0: 2, 1: 2 }
TRAVERSAL_HUD_MERGES joins=2 steepest_slope=1.5000
TEST_SUITE res://tests/ui/test_traversal_hud.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_traversal_hud.gd msec=220
```
(The Phase 03 course has 2 forks and 2 merges, no connector of kind DROP. A first run failed
because the test read the draft with `copy_racer_to`, which copies motion and progress only; it
now reads `copy_state_to`.)

`tools/dev/run_tests -- --filter=res://tests/debug/test_state_readout.gd` exit 0: tests=1
failed=0, 441 ms.

`tools/dev/run_tests -- --long --filter=res://tests/racers/test_traversal_effects.gd` exit 0:
```
TRAVERSAL_GRIND_SPARKS full most=13 cap=16
TRAVERSAL_GRIND_SPARKS reduced most=4 cap=4
TRAVERSAL_TECHNICAL_RACE frames=3387 grind_frames=534 lean_frames=564 roll_most_deg=14.219 sparks_most=13 cap=16 route_changes=4 kinds={ 1: 3, 0: 5, 4: 1, 7: 1, 5: 3, 6: 1, 3: 1, 2: 1 }
TEST_SUITE res://tests/racers/test_traversal_effects.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_traversal_effects.gd msec=632
TESTS_LONG held_back=0 included=1
```
Kinds are `HudCalloutModel.Kind`: 5 GRIND x3, 6 RAIL TRANSFER x1, 7 ROUTE TRANSITION x1. A first
run failed on one check of the test itself: the RAIL TRANSFER callout of tick 1916 showed no
amount, because the GRIND of the rail left was paid in the same tick and the first callout of a
tick carries the FLOW (the 02 rule). The test now proves each rail callout by a granted record of
the skill log in the tick of its event (and no record was dropped). Default run of the suite (no
`--long`): tests=2, 177 ms.

### 4.2 Full default run after 4.1
`tools/dev/import` exit 0 (SkillReadout registered, no error line). `tools/dev/run_tests` exit 0:
```
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=59197 since_engine_start_msec=59417
TESTS_INFO passed=1067 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=152 tests=1067 failed=0
```
New suites in that run: test_traversal_hud 83 ms, test_traversal_effects 9 ms (the first suite of
a run pays the loading, hence 220 and 177 ms alone); test_state_readout 173 ms, test_flow_hud
202 ms, test_racer_effects 349 ms, test_scripts 4816 ms (KI-080). Under the rule of 60 s by 0.80 s
(KI-066).

### 4.3 Phase 02 effect states on the final code: PER_SHAPE, MERGED, and the committed pictures
`tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_effects.gd --resolution 1280x720 -- --label=per_shape --layout=per_shape`
and the same with `--label=merged --layout=merged` (D3D12, RTX 3080 Ti): both `saved=4`, drawn
counts of the nine parts of the four racers identical at all four frames (as 2.3),
`multimeshes_per_racer=9` and `=3`.

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-feedback/compare_images.gd -- --before=per_shape --after=merged` exit 0:
```
IMAGE_DIFF frame=400 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0 box=none
IMAGE_DIFF frame=1250 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0 box=none
IMAGE_DIFF frame=2350 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0 box=none
IMAGE_DIFF frame=3290 size=1280x720 pixels=921600 differing=0 beyond_2_levels=0 max_level=0 box=none
IMAGE_DIFF_DONE before=per_shape after=merged frames=4 missing=0
```
The committed pictures of the same scenario (task 02-phase02-performance-fix1-2, `captures_after3`,
same script arithmetic, same drawn counts in its COMMANDS.md lines 535-538) against MERGED, with
the new folder comparer `compare_dirs.gd`:
`tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-feedback/compare_dirs.gd -- --before=res://development/autonomy/evidence/02-phase02-performance-fix1-2/captures_after3 --after=res://development/autonomy/evidence/03-traversal-feedback/captures/phase02_effects_merged --diff=res://development/autonomy/evidence/03-traversal-feedback/comparisons/phase02_committed_vs_merged`
exit 0: the same four lines, `differing=0` at all four frames. So the three multimeshes with the
grind sparks draw the Phase 02 effect states exactly as the committed nine did.

### 4.4 Draw calls of the effects: editor-binary smoke run of the stress corridor (not a gate)
Probe `probe_draw_calls.gd` (this folder; the stress corridor of preset `stress_flow` built as the
benchmark builds it, the effects of the harness off, four own `RacerEffects` in the layout asked,
the Phase 02 FLOW states forced). Commands and full output: `draw_calls_smoke.txt`.
`tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/probe_draw_calls.gd --resolution 1920x1080 -- --layout=<none|per_shape|merged>`:
mean draw calls of 720 frames 259.38 (none), 277.54 (per_shape, 9 multimeshes per racer), 271.38
(merged, 3). The effects: 18.16 draw calls (per phase 16.93 / 20.69 / 16.87) before, 12.00 in every
phase after; 6.16 fewer on average (34 %), the same 268 instances drawn at most. The benchmark
harness itself still builds PER_SHAPE (scripts/benchmark is outside this task), so a benchmark run
measures the nine until the harness switches (proposed follow-up).

### 4.5 Traversal feedback captures, first size (1920x1080)
Fixture `capture_traversal.gd` (this folder; the real shell with `--course=phase03` plays
route_technical tick by tick; then a two-racer draft race on the open greybox course).
`tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_traversal.gd --resolution 1920x1080 -- --size=1920x1080`
exit 0, `TRAVERSAL_CAPTURE_DONE size=1920x1080 saved=5`:
```
shot=route_transition tick=1137 route=1 s=7.34 mode=GROUNDED callouts=["ROUTE TRANSITION +40 FLOW"]
shot=grind tick=1430 route=1 s=69.43 mode=GRINDING rail=4801 roll_deg=-8.60 callouts=[]
shot=grind_callout tick=1633 route=1 s=113.04 mode=GROUNDED roll_deg=-0.52 callouts=["GRIND +10 FLOW"]
shot=rail_transfer tick=1922 route=1 s=170.86 mode=GRINDING rail=5802 roll_deg=-0.20 callouts=["RAIL TRANSFER ", "GRIND +30 FLOW"]
TRAVERSAL_DRAFT placed error=0 local_slot=0
shot=draft tick=45 route=0 s=269.00 draft_shown=true draft_ticks=45
```
(abridged from the `TRAVERSAL_SHOT` lines; pictures in `captures/traversal_1920x1080/`). Seen in
`grind.png`: the placeholder racer on the rail, pink star grind sparks at the shoes and behind,
the boost streaks, the in-engine label at the top, the HUD (FLOW x3, BOOST, COMBO 6). NOT YET: the
sizes 1280x720 and 2560x1080, the comparison sheets beside pitch page 7 and 17_live_race.png, and
CAPTURES.md.

## Session 5 (2027-01-01)

### 5.1 Starting state
`git status --short`: the files of the handover, nothing else. `tools/dev/import` exit 0 (no error
line).

### 5.2 The draft shot of `capture_traversal.gd` fixed
Seen in the session-4 `captures/traversal_1920x1080/draft.png`: the GO banner of the start still
covered the centre (tick 45 < 1 s), and the race screen draws the course of the shell (the Phase 03
course) while that draft race ran on the open test course of `tests/flow/flow_kit.gd`, so obstacles
were drawn that the simulated race did not hold. Changed the fixture: the draft pair now races on
the course of the shell (`context.course`, `metro_phase03`) with the rules and tunables of the shell,
both racers in lane 2 of route 0 from the first stretch that holds no obstacle reaching into lane 2,
no rail of lane 2 and no connector leaving route 0 (`_clear_stretch`), 5 m apart at the same speed,
shot at tick 120 (the GO banner has gone; the draft started at tick 30 and accrues until its cap at
tick 270).

### 5.3 Traversal captures at the three sizes
`tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_traversal.gd --resolution 1920x1080 -- --size=1920x1080`
`tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_traversal.gd --resolution 1280x720 -- --size=1280x720`
`tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_traversal.gd --resolution 2560x1080 -- --size=2560x1080`
Each exit 0 (D3D12 12_0, Forward+, RTX 3080 Ti, Godot v4.8.stable), each
`TRAVERSAL_CAPTURE_DONE size=<W>x<H> saved=5 shots=["route_transition", "grind", "grind_callout", "rail_transfer", "draft"]`,
every `TRAVERSAL_SAVED ... image=<W>x<H> error=0` (the size asked is the size reached). The
`TRAVERSAL_SHOT` lines are the same at the three sizes except the size field:
```
shot=route_transition tick=1137 route=1 s=7.34 mode=GROUNDED rail=-1 transfer=-1 roll_deg=0.00 draft_shown=false draft_ticks=0 callouts=["ROUTE TRANSITION +40 FLOW"]
shot=grind tick=1430 route=1 s=69.43 mode=GRINDING rail=4801 transfer=-1 roll_deg=-8.60 draft_shown=false draft_ticks=0 callouts=[]
shot=grind_callout tick=1633 route=1 s=113.04 mode=GROUNDED rail=-1 transfer=-1 roll_deg=-0.52 draft_shown=false draft_ticks=0 callouts=["GRIND +10 FLOW"]
shot=rail_transfer tick=1922 route=1 s=170.86 mode=GRINDING rail=5802 transfer=-1 roll_deg=-0.20 draft_shown=false draft_ticks=0 callouts=["RAIL TRANSFER ", "GRIND +30 FLOW"]
TRAVERSAL_DRAFT course=metro_phase03 started=0 placed=0 local_slot=0 behind_s=35.0 rival_s=40.0 lane=2
shot=draft tick=120 route=0 s=59.00 mode=GROUNDED rail=-1 transfer=-1 roll_deg=0.00 draft_shown=true draft_ticks=120 callouts=[]
```
All 15 pictures opened and read (described in CAPTURES.md).

### 5.4 Comparison sheets
New fixture `compose_sheets.gd` (this folder; rendered, the labels are drawn text):
`tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/compose_sheets.gd --resolution 1920x1080`
exit 0 (run twice; the first run had two labels running past the right edge, fixed by a smaller
label font and shorter lines). Output of the second run:
```
SHEET_SAVED file=res://development/autonomy/evidence/03-traversal-feedback/comparisons/cmp_traversal_page-07_1920x1080.png size=1920x1807 error=0
SHEET_SAVED file=res://development/autonomy/evidence/03-traversal-feedback/comparisons/cmp_traversal_17-live-race_1920x1080.png size=1920x1421 error=0
SHEET_SAVED file=res://development/autonomy/evidence/03-traversal-feedback/comparisons/cmp_traversal_page-07_1280x720.png size=1920x1807 error=0
SHEET_SAVED file=res://development/autonomy/evidence/03-traversal-feedback/comparisons/cmp_traversal_17-live-race_1280x720.png size=1920x1421 error=0
SHEET_SAVED file=res://development/autonomy/evidence/03-traversal-feedback/comparisons/cmp_traversal_page-07_2560x1080.png size=1920x1699 error=0
SHEET_SAVED file=res://development/autonomy/evidence/03-traversal-feedback/comparisons/cmp_traversal_17-live-race_2560x1080.png size=1920x1313 error=0
SHEETS_DONE saved=6 failed=0
```
Sheets opened and read (CAPTURES.md section 2).

### 5.5 Final checks after the documents (no code or test change in session 5)
Documents written in session 5: `docs/KNOWN_ISSUES.md` (KI-071, KI-075, KI-076), `docs/TECHNICAL_PLAN.md`
(TD-064), `docs/FLOW_SYSTEM.md` (section 22 and pointers), `docs/ARCHITECTURE.md` (section 4.32), `CAPTURES.md`.

`tools/dev/import` exit 0 (no error line).

`tools/dev/run_tests` run 1, exit 0:
```
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=60071 since_engine_start_msec=60292
TESTS_INFO passed=1067 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=152 tests=1067 failed=0
```
**71 ms over the rule of 60 s.** The same code measured 59197 ms in session 4 (4.2).

`tools/dev/run_tests` run 2, directly after, exit 0:
```
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=59486 since_engine_start_msec=59711
TESTS_INFO passed=1067 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=152 tests=1067 failed=0
```
514 ms under 60 s. The suites of this task in run 2: test_racer_effects 344 ms, test_flow_hud 198, test_race_hud 198,
test_state_readout 178, test_traversal_hud 86, test_traversal_effects 8, test_hud_view_model 3; test_scripts 4791
(KI-080). The margin to 60 s is within the spread between runs of one tree (KI-066, OPEN under D-030).

## Session 6 (2027-01-01)

### 6.1 Starting state (no code, test, scene or resource changed in this session)
`git status --short`: the files of the handover, nothing else. `tools/dev/import` exit 0 (no error line).

`tools/dev/run_tests` run 1, exit 0:
```
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=59773 since_engine_start_msec=59998
TESTS_INFO passed=1067 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=152 tests=1067 failed=0
```
227 ms under 60 s. Suites of this task: test_racer_effects 396 ms, test_flow_hud 202, test_race_hud 199,
test_state_readout 169, test_traversal_hud 114, test_traversal_effects 9, test_hud_view_model 3; test_scripts 4854
(KI-080). The only `ERROR:` blocks are the three deliberate probes (two of `tests/app/test_scripted_race_runs.gd`,
one of `tests/racers/test_racer_visual.gd`).

`tools/dev/run_tests` run 2, directly after, exit 0:
```
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=58778 since_engine_start_msec=58996
TESTS_INFO passed=1067 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=152 tests=1067 failed=0
```
1222 ms under 60 s. Suites of this task: test_racer_effects 367 ms, test_flow_hud 196, test_race_hud 190,
test_state_readout 173, test_traversal_hud 85, test_traversal_effects 8, test_hud_view_model 3; test_scripts 4819.

Default runs of the final code and tests (sessions 4 to 6, 152 suites, 1067 tests, each exit 0 and `failed=0`):
59197, 60071, 59486, 59773 and 58778 ms: 0.07 s over to 1.22 s under the rule of 60 s (KI-066). No saving was
made. The eight suites that this task added or extended (the seven above and test_ui_theme, 23 to 24 ms) take 1.05
to 1.12 s of a run together, most of it checks of earlier tasks; read for a saving in this session:
`tests/racers/test_racer_effects.gd` (its merged test steps two effect nodes over 320 frames, some tens of ms,
below the spread) and `tests/app/test_race_screen.gd` (707 ms; it builds the whole shell for each of its 13 tests,
and sharing one shell would change what each test isolates). The spread between runs of this one tree (1.29 s) is
larger than what a cheaper form of the task's own tests could save. No test of another task was moved or
shortened.

### 6.2 Documents of session 6
`docs/DEVELOPMENT_STATUS.md` (the task-log row after `03-route-visuals-camera-fix1-2`), `docs/KNOWN_ISSUES.md`
(KI-066: the task in the description and the present state; section J: the row of this task). No test reads
either file (only comments of four test files name `docs/KNOWN_ISSUES.md`).

Spot check of the pictures in this session (opened): `captures/traversal_2560x1080/rail_transfer.png` (the label at
the top; GRIND +30 FLOW above RAIL TRANSFER, both above the FLOW panel at the bottom left; the racer on rail 5802
under the gantry with pink star sparks at the shoes; the centre free of UI) and
`comparisons/cmp_traversal_page-07_1920x1080.png` (reference and in-engine panels labelled; the RAIL GRIND card
enlarged beside the callouts and the FLOW panel; the footer of known differences): as `CAPTURES.md` describes them.

### 6.3 Final checks after the last document edit
`tools/dev/import` exit 0 (no error line).

`tools/dev/run_tests` exit 0:
```
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=59159 since_engine_start_msec=59389
TESTS_INFO passed=1067 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=152 tests=1067 failed=0
```
841 ms under 60 s. Suites of this task: test_racer_effects 359 ms, test_flow_hud 199, test_race_hud 188,
test_state_readout 171, test_traversal_hud 85, test_ui_theme 23, test_traversal_effects 8, test_hud_view_model 3;
test_scripts 4774 (KI-080). Only the three deliberate probe `ERROR:` blocks. Default runs of the final code and
tests: 59197, 60071, 59486, 59773, 58778 and 59159 ms (the documents name the first five and point to this
section for the runs after the last document edit).
