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
