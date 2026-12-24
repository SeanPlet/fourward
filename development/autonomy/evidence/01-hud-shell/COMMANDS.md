# Commands of task 01-hud-shell

Every command of the task with its real outcome, in the order run. Run from the repository root.

## Session 1 (2026-12-24)

### 1.1 Offline API reference

```
tools/dev/godot_docs
```

Exit 0. Output (abridged to its first and last lines): `Godot Engine v4.8.stable.steam.6b1d9928d`,
`Loading docs...`, one `Loading docs from: .godot/engine_docs/...` line per module, `Merging docs...`,
`Generating new docs...`, `Deleting docs cache...`. The dump in `.godot/engine_docs/doc/classes/` holds
signatures only (no descriptions). Checked there: `StyleBoxFlat.skew` (Vector2), `FontVariation.base_font`,
`variation_embolden`, `variation_transform`, `spacing_glyph`, `Node.auto_translate_mode`,
`Control.theme_type_variation`, `TranslationServer.add_translation`, `has_translation`, `translate`,
`Translation.add_message`, `locale`.

No other engine command was run in session 1: `tools/dev/import` and `tools/dev/run_tests` have NOT been
run on the new files yet.

## Session 2 (2026-12-24)

### 2.1 Import of the session 1 files

`tools/dev/import`: exit 0. Registered HudConfig, HudRoster, UiText, UiTextCatalog, UiTheme; no error line.

### 2.2 Import after the HUD scripts and scene were written

`tools/dev/import`: exit 0. Registered FlowViewModel, HudAssignmentLog, HudConfig, HudCountdown, HudEndPanel,
HudFlowPanel, HudFormat, HudProgressBar, HudRacePanel, HudRankPanel, HudRankRow, HudSpeedPanel, HudViewModel,
RaceHud, UiTheme; no error line.

### 2.3 UI suites (filtered runs, in order)

1. `tools/dev/run_tests -- --filter=tests/ui` (theme suite only): exit 1, `TESTS_SUMMARY suites=1 tests=5
   failed=2`. Failures: the overhang check at an arbitrary 160 px height (`plate reaches 4.8 px beyond a 160
   px panel`, rows 8.8 px) and the regex `PackedColorArray(` matching the empty export default of
   `hud_roster.gd:13`. Both were test design errors; fixed in the test (overhang at the style's own height;
   that pattern removed, colours are still caught by `Color(`).
2. Same command: exit 0, `TESTS_SUMMARY suites=2 tests=13 failed=0` (theme 5, view model 8), run_msec=3182.
3. Same command with tests/ui/test_race_hud.gd added: exit 1, `suites=3 tests=19 failed=1`. Real layout
   findings: `RankPanel draws inside the margin ... [P: (31.6, 32.0), S: (360.8, 105.0)]` (the slant of the
   105 px rank plate reached 0.4 px into the margin) and `MAXIMILIANA-ALEXANDRA XV fits its label: 292.0 of
   280.0 px` at all three sizes. Fixed in the theme: rank_plate expand margins -10, rank_panel_width 368
   (19.17 % of 1920), row_number_width 24, row content margins 12.
4. Same command: exit 0, `TESTS_SUMMARY suites=3 tests=19 failed=0`, run_msec=3486.

### 2.4 Race screen wired to the HUD

`tools/dev/import`: exit 0 (RaceScreen re-registered), no error line.
`tools/dev/run_tests -- --filter=tests/app/test_race_screen`: exit 0, `TESTS_SUMMARY suites=1 tests=11
failed=0`, run_msec=3820.
`tools/dev/run_tests -- --filter=tests/capture`: exit 0, `TESTS_SUMMARY suites=3 tests=6 failed=0`,
run_msec=5580 (camera, race and racer capture fixtures; pinned ticks unchanged).

The full default run (`tools/dev/run_tests`) has NOT been run yet in session 2.

## Session 3 (2026-12-24)

### 3.1 First full default run

`tools/dev/import`: exit 0, no error line.
`tools/dev/run_tests`: exit 1, `TESTS_SUMMARY suites=77 tests=658 failed=1`, `TESTS_DURATION
run_msec=54475 since_engine_start_msec=54696`, engine_warnings=0. The one failure was hygiene
(`test_scripts_are_indented_with_tabs_and_stay_inside_100_columns`): tests/ui/test_race_hud.gd:101 (102
columns), :251 (101), tests/ui/test_ui_theme.gd:65 (102), :159 (101). The two test names were shortened
and the two lines wrapped. The only `ERROR:` lines are the probes that tests/app/test_scripted_race_runs
and tests/racers/test_racer_visual push on purpose (present before this task).
`tools/dev/run_tests -- --filter=tests/hygiene`: exit 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`.

### 3.2 Capture fixture of the HUD

Written: scripts/capture/hud_capture.gd, scenes/capture/hud_capture.tscn, tests/capture/test_hud_capture.gd.
`tools/dev/import`: exit 0, no error line.
`tools/dev/run_tests -- --filter=tests/capture/test_hud_capture`: exit 1, `suites=1 tests=3 failed=1`. Real
findings: every shot was one tick late (`the countdown 3 is the first state of the race: expected <0> but got
<1>`, `the race of two at 10 s: expected <600> but got <601>`, `time at 10 s: expected <00:10.000> but got
<00:10.016>`) because `SimulationConfig.seconds_to_ticks(0.0)` gives at least one tick; and the smallest text
on the 64x64 headless window was 0.9 px (`size=64x64 canvas=1920x1920`), which says nothing. Fixed: a shot
moves by `after_seconds` only if it names one; the record keeps the font size on the canvas
(`smallest_font_size`) beside the size on the window.
Same command: exit 0, `TESTS_SUMMARY suites=1 tests=3 failed=0`, run_msec=3624.

### 3.3 Rendered captures

Base command (the `--resolution` and the log name change per size; the desktop was unlocked):

```
tools/dev/capture res://scenes/capture/hud_capture.tscn --resolution 1920x1080 --
  --out-dir=res://development/autonomy/evidence/01-hud-shell/captures
  --cmp-dir=res://development/autonomy/evidence/01-hud-shell/comparisons --commit=f140348-dirty
  --log=res://development/autonomy/evidence/01-hud-shell/hud_capture_1920x1080.log
```

1. 1920x1080, run 1: exit 0, `HUD_CAPTURE_RESULT shots=9 comparisons=3 saved=12 of=12 failed_checks=0
   size=1920x1080 canvas=1920x1080 ultrawide=false display=Windows driver=d3d12 method=forward_plus
   tick_rate=60`. Reading the log showed two faults that the checks had not caught: the shot
   `recovery-major` (race five) still showed the long name of race four in the row of slot 3, and the
   panel rects of the first shot of a race were measured before the containers laid out (rank panel
   368x209 instead of 368x313). Causes and fixes: `HudRoster.with_name` changed the cached placeholder
   roster, because `Resource.duplicate()` shares packed arrays (packed arrays are passed by reference); it
   now gives the copy arrays of its own, and tests/ui/test_race_hud.gd asserts that the copied roster
   keeps its name. The fixture measures the panels again after the frames of the picture
   (`_measure_layout`) and checks each row name against the roster of the HUD.
   `tools/dev/run_tests -- --filter=tests/ui`: exit 0, `suites=3 tests=19 failed=0`, run_msec=3575.
   `tools/dev/run_tests -- --filter=tests/capture/test_hud_capture`: exit 0, `suites=1 tests=3 failed=0`.
2. 1920x1080, run 2: exit 0, same result line. Names and rects correct in the log. The comparison
   sheets cut off the last line of the differences: `CMP_FOOTER_LINE_PX` 26 -> 32, `CMP_HEADER_PX` 64 -> 72.
3. 1920x1080, run 3 (final): exit 0, `shots=9 comparisons=3 saved=12 of=12 failed_checks=0
   size=1920x1080 canvas=1920x1080 ultrawide=false display=Windows driver=d3d12 method=forward_plus
   tick_rate=60 commit=f140348-dirty`.
4. `--resolution 1280x720`, log hud_capture_1280x720.log: exit 0, `shots=9 comparisons=3 saved=12 of=12
   failed_checks=0 size=1280x720 canvas=1920x1080 ultrawide=false display=Windows driver=d3d12`.
5. `--resolution 2560x1080`, log hud_capture_2560x1080.log: exit 0, `shots=9 comparisons=0 saved=9 of=9
   failed_checks=0 size=2560x1080 canvas=2560x1080 ultrawide=true display=Windows driver=d3d12`. The root
   viewport reached the requested 2560x1080.

Engine line of every rendered run: `Godot Engine v4.8.stable.steam.6b1d9928d`, `D3D12 12_0 - Forward+ -
Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`.

### 3.4 Ten rendered finishes, first two attempts (incomplete)

```
tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-hud-shell/rendered_finish_runs.jsonl
```

Started in the background at the end of session 3; the session ended while it ran, and the file held four
clean lines (race 1: `finish_tick 3794`, `final_hash 23abd347a94d1d27`, `samples_hash 0b6eb0e8f9e399b0`,
`hashes_equal true`, `nodes_at_start/end 187`, `engine_errors 0`). Started again in session 4 (the run
truncates the file); that session ended after two races, so session 5 found two clean lines. Neither attempt is
used as evidence: the complete run is section 5.1.

## Session 4 (2026-12-24)

No command finished in session 4 apart from the two races above. Opened and described: the captures listed in
`CAPTURES.md` (1920x1080 one-racer and before-swap, the three 1920x1080 sheets, 1280x720 long-name, countdown-3,
finish and the 17-live-race sheet, the ultrawide after-swap).

## Session 5 (2026-12-24)

Opened and described the remaining captures (every 1280x720 shot and sheet not opened before, every ultrawide
shot, and again five 1920x1080 shots); wrote `CAPTURES.md`.

### 5.1 Ten rendered finishes with the HUD visible

```
tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-hud-shell/rendered_finish_runs.jsonl
```

Run alone (nothing else ran beside it), desktop unlocked, about 11 minutes. Exit 0. Last line:
`RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=187 nodes_most=187 node_growth=0
max_ticks_in_frame=4 dropped_ticks=0 time_scale=1.0 display=Windows`. Every race: `finish_tick 3794`,
`finish_fraction 0.537312303970785`, `hashes_equal true`, `engine_errors 0`, `problems []`, `clean true`,
`nodes_at_start 187`, `nodes_at_end 187`, `viewport 1920x1080`, `driver d3d12`. Files:
`rendered_finish_runs.jsonl` (written by the run) and `rendered_finish_runs_console.log`.

### 5.2 Hashes against the headless log and the rendered log before the HUD

```
tools/dev/godot --headless -s res://development/autonomy/evidence/01-hud-shell/compare_finish_logs.gd
```

Exit 0. `COMPARE_RESULT lines=10 equal_lines=10 problems=0 node_counts=[187] earlier_node_counts=[131]
most_ticks_in_one_frame=4 earlier_most_ticks_in_one_frame=2`. Each of the ten lines: the 22 keys of the
headless line of task 01-race-simulation equal and in the same text order (`text_prefix_equal=true`), the 29
compared keys of the rendered line of task 01-placeholder-racer-rig equal (`unequal_to_earlier=0`), so the
final and sample hashes are unchanged with the HUD visible. The screen has 187 nodes with the HUD against 131
with the old overlay, the same at the start and the end of every race. The 4 ticks in one frame are the first
frames of race 1 (`max_ticks_frame_end_tick 4`, the start-up); `dropped_ticks 0`. Output:
`compare_finish_logs_output.txt`.

### 5.3 Font of the HUD theme

```
tools/dev/godot --headless -s res://development/autonomy/evidence/01-hud-shell/font_probe.gd
```

Exit 0. `FALLBACK_FONT class=FontFile family="Open Sans SemiBold" style="SemiBold" weight=600`;
`HUD_FONT name=display base_font=none class=FontVariation family="Open Sans SemiBold" style="SemiBold"
weight=600`; the same for `plain`; `HUD_FONT_PROBE_OK fonts=2 resolve_to_fallback=true`. The two fonts of the
theme have no font file of their own and draw the engine's built-in Open Sans SemiBold (docs/ASSET_LICENSES.md
section 2.6).

### 5.4 Final import

`tools/dev/import`: exit 0. The scan, the registration of the global classes and the editor layout each end
with `[ DONE ]`; no `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` line.

### 5.5 Final default test run

`tools/dev/run_tests` (after 5.4, run alone): exit 0.
`TESTS_DURATION run_msec=55114 since_engine_start_msec=55298`,
`TESTS_INFO passed=661 skipped=0 engine_warnings=0 filter=<none>`,
`TESTS_SUMMARY suites=78 tests=661 failed=0`. Under the 60 s limit by about 4.9 s. No `SCRIPT ERROR:` or
`Parse Error:` line. The three `ERROR:` blocks are the probes that `tests/app/test_scripted_race_runs.gd` (two)
and `tests/racers/test_racer_visual.gd` (one) push on purpose; they were there before this task. New against
the run before the task (74 suites, 639 tests): `tests/ui` 3 suites with 19 tests (`test_ui_theme` 5,
`test_hud_view_model` 8, `test_race_hud` 6) and `tests/capture/test_hud_capture.gd` with 3; in
`tests/app/test_race_screen.gd` the countdown-text test was replaced by
`test_the_screen_shows_the_hud_of_its_race_from_its_first_tick` (11 tests as before). Whole output:
`run_tests_final.log`.

### 5.6 `project.godot` and the project suite

`git diff --stat -- project.godot tests/project`: no output. No key was added to `project.godot`
(`gui/theme/custom` is not set: TD-040), so `tests/project` is unchanged.
