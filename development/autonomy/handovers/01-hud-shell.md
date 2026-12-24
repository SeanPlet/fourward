# Handover: 01-hud-shell

## Goal
Theme skeleton + pitch-style HUD shell (08 section 5 corner layout) on real race state, captures at
1920x1080 / 1280x720 / ultrawide, comparison sheets. Acceptance criteria: the task prompt (unchanged).

## SESSION 5 FINAL STATE
- DONE after the 66 % checkpoint: COMMANDS.md 5.4-5.6; TESTING_GUIDE section-1 paragraph;
  DEVELOPMENT_STATUS paragraph + `01-hud-shell` row. All acceptance work is done; only check left:
  whether a test reads the edited docs (res://docs/ paths in tests) -> if so, re-run run_tests.
  Then return status complete.

## SESSION 5 STATE (66 % checkpoint)
- DONE: ten-finish run COMPLETE (10/10 clean, exit 0) + compare (equal_lines=10 problems=0) + font
  probe (Open Sans SemiBold) -> COMMANDS.md 5.1-5.3, evidence logs written. Do NOT re-run them.
- DONE: ASSET_LICENSES 2.6 written. `tools/dev/import` exit 0, no error line. `tools/dev/run_tests`
  exit 0: `TESTS_SUMMARY suites=78 tests=661 failed=0`, `run_msec=55114`, engine_warnings=0, only the
  3 intended probe ERROR blocks; full output saved in evidence run_tests_final.log.
  `git diff --stat -- project.godot tests/project` = empty.
- LEFT (exact, in order): 1) COMMANDS.md new sections 5.4 (import) + 5.5 (run_tests, numbers above)
  + 5.6 (git diff empty); 2) TESTING_GUIDE: new paragraph after the 01-placeholder-racer-rig one in
  section 1 (line ~114): 78 suites/661 tests, 55.1 s, +4 suites/+22 tests (tests/ui 3/19,
  test_hud_capture 3; test_race_screen countdown test replaced), ~5 s left; 3) DEVELOPMENT_STATUS:
  paragraph "Since the seventh row below (task 01-hud-shell)" before the table (line ~245) + row
  after line 253 (KI unchanged: 55 entries); 4) return status complete.
- Found: rendered_finish_runs.jsonl had only 2 lines (session-4 re-run was stopped). Re-run STARTED
  again in background (id bjxarkl9b, same command). If this session also ends early: re-run it.
- Next while it runs: CAPTURES.md, docs rows; after it ends: compare script, import, run_tests.
- DONE session 5: opened ALL remaining pictures (1280: one, two, go, before, after, recovery, sheets
  page-02/page-06; uw: all 8 others). All correct: HUD in the 4 corners, 32 px margin, centre clear,
  labels present, values = log. Every capture is now opened (rule 4.7).
- DONE session 5: evidence CAPTURES.md written (4.6 fields, 27 capture rows, 6 sheet rows, 12
  differences with owners, smallest text 12.0/17.3 px). DONE: VRM 4.1 note; TESTING_GUIDE section 13
  (appended at the end). STILL: TESTING_GUIDE head note + 10.4 rows (app, capture, new ui) + section-1
  run note (needs final run numbers); font probe (after the run) + ASSET_LICENSES. NEXT was: docs DEVELOPMENT_STATUS row,
  ASSET_LICENSES rows, VRM 4.1 note, TESTING_GUIDE rows; then (after bjxarkl9b ends) compare,
  COMMANDS.md 3.4/5.x, import, run_tests.

## SESSION 4 STATE
- Found: rendered_finish_runs.jsonl had only 4 clean lines (the session-3 run was stopped). Re-run
  STARTED in background (id bin6oe24g, same command, file is truncated by FileAccess.WRITE).
  git status as in session 3; project.godot unchanged.
- Next: open unopened pictures, CAPTURES.md, docs, then compare script, import, full run_tests.
- Opened in session 4 (all fine, HUD in corners, labels present): 1920 one-racer (1ST/1, BLAZE red
  row, 00:10.000, red dot), before-swap (4TH/4, ECHO cyan row 4), sheets 17/page-02/page-06 (footer
  complete, 6 lines); 1280 long-name (name fits, shrunk), countdown-3 (big 3 centre, 000), finish
  (FINISH 01:00.242 + RESTART bottom centre, bar full, 027), sheet 17; uw after-swap (corners at the
  2560 edges, 32 px margin).

## SESSION 3 END STATE (returned `partial` at the supervisor's 75 % stop)
- Ten-finish rendered run (background id bwd7sbfj7) was RUNNING when the session ended; race 1 was
  clean (`finish_tick 3794`, `final_hash 23abd347a94d1d27`, `samples_hash 0b6eb0e8f9e399b0`,
  `hashes_equal true`, `nodes_at_start/end 187`, `engine_errors 0`). The process may have been
  stopped with the session: check that evidence `rendered_finish_runs.jsonl` has 10 lines; if not,
  RE-RUN it (command in the 66 % block below, nothing else beside it, ~11 min), then
  `tools/dev/godot --headless -s res://development/autonomy/evidence/01-hud-shell/compare_finish_logs.gd`
  and record both in COMMANDS.md (new section 3.4).
- Full `tools/dev/run_tests` NOT yet run after tests/capture/test_hud_capture.gd was added (+~0.9 s;
  last full run 54.5 s) and after the docs edits (architecture suite reads ARCHITECTURE.md).
- Remaining, in order: 1) ten-finish check above; 2) open the unopened pictures (1920: one-racer,
  before-swap, the 3 sheets with the new footer; all 1280x720 files; all uw_ files) and note what
  is seen; 3) evidence CAPTURES.md (4.6 fields per capture; see facts below); 4) docs:
  DEVELOPMENT_STATUS log row, ASSET_LICENSES rows (generated PNGs + logs of this evidence folder),
  VISUAL_REFERENCE_MAP 4.1 ultrawide note ("2560x1080 reached by task 01-hud-shell"), TESTING_GUIDE
  rows (tests/ui, tests/capture/test_hud_capture, the capture command); 5) `tools/dev/import`, full
  `tools/dev/run_tests` (< 60 s, no `SCRIPT ERROR:`/`Parse Error:`) into COMMANDS.md.
- Facts for CAPTURES.md: scene res://scenes/capture/hud_capture.tscn; commit f140348 with the HUD
  files uncommitted (label `f140348-dirty`); seeds: one-racer 20261201, two-racers 20261205, four
  races 20261209, recovery 20261213; settings Windows, D3D12 12_0, Forward+, RTX 3080 Ti, engine
  4.8.stable.steam.6b1d9928d, windowed, default quality; camera = follow camera of TD-038 (7.2 m
  behind, 4.5 m above, FOV 62, pitch 15.5 down); environment = race screen sun + colour sky.
  Ticks: countdown-3 0, go 195, before-swap 393 (4TH/4), after-swap 424 (3RD/4, rows VEX BOLT ECHO
  BLAZE), finish 3802 (FINISH 01:00.242), one/two/long-name 780, recovery-major 2256 (BLAZE 4TH/4,
  000, purple crash obstacle fills the foreground). Page crops: page-02 40,155,719x404; page-06
  40,152,778x439. Smallest text 1280x720: 12.0 px (long name, 18 canvas px), else 17.3 px.
  Differences + owning phase: as `DIFFERENCES` in scripts/capture/hud_capture.gd, plus: row order
  differs from the art (only slot 0 has hit scripts), rivals not drawn in the world, racer pose is
  the temporary rig's (after-swap frame: arms out, shadow apart = in the air).

## SESSION 3 STATE
- Step 1 below DONE: full run 77 suites / 658 tests, 54.5 s; the one failure (hygiene: 4 lines over
  100 columns in tests/ui) fixed, `--filter=tests/hygiene` PASS. Recorded in COMMANDS.md 3.1.
- Step 2 DONE: scripts/capture/hud_capture.gd + scenes/capture/hud_capture.tscn +
  tests/capture/test_hud_capture.gd (3 tests PASS, headless runs 2 shots only: `--shots=`).
  Passes: one-racer (clean_01), two-racers (local clean_05 slot 1 + clean_01), four-racers (local
  ECHO clean_09 slot 3 + recovery_minor/clean_05/clean_07), four-racers-long-name, four-racers-
  recovery (local recovery_major). Shots by state: countdown-3, go, one-racer, two-racers,
  four-racers-before-swap, four-racers-after-swap (compared), long-name, recovery-major, finish.
  Files `c04|c05_race-hud_<state>_<w>x<h>.png`, ultrawide `uw_c05_race-hud-<state>_<w>x<h>.png`,
  sheets `cmp_c05_{17-live-race,page-02,page-06}_<w>x<h>.png` (pages cropped to the picture by
  `picture_rect`).
- Step 3 IN PROGRESS (checkpoint): rendered run at 1920x1080 done twice (command in COMMANDS.md
  pattern: `tools/dev/capture res://scenes/capture/hud_capture.tscn --resolution 1920x1080 --
  --out-dir=res://development/autonomy/evidence/01-hud-shell/captures
  --cmp-dir=res://development/autonomy/evidence/01-hud-shell/comparisons --commit=f140348-dirty
  --log=res://development/autonomy/evidence/01-hud-shell/hud_capture_1920x1080.log`): exit 0,
  `shots=9 comparisons=3 saved=12 of=12 failed_checks=0`. Fixed after run 1: `HudRoster.with_name`
  mutated the cached placeholder (packed arrays are shared by `duplicate()`; now copies the
  arrays; test_race_hud asserts the original is unchanged); layout re-measured after the grab
  (`_measure_layout`); rows' names checked against the HUD roster. tests/ui 19 PASS,
  test_hud_capture 3 PASS after the fixes.
  Seen: after-swap capture (3RD/4 ECHO cyan row; RACE 1; 043 KM/H; FLOW empty) and the sheets
  17-live-race and page-02 (page crop 40,155,719x404 correct). Racer shows its rest pose (T) in
  captures (temporary rig; note in CAPTURES.md).
- 66 % CHECKPOINT: step 3 DONE. Footer fixed; final rendered runs (COMMANDS.md 3.3, all exit 0,
  failed_checks=0): 1920x1080 saved 12/12, 1280x720 saved 12/12 (canvas 1920x1080), 2560x1080
  saved 9/9 (root reached 2560x1080, canvas 2560x1080, `uw_` files, no sheets). Logs:
  evidence hud_capture_{1920x1080,1280x720,2560x1080}.log. Smallest text at 1280x720: 12.0 px
  (long name fitted to 18 canvas px); otherwise 17.3 px (26 canvas px). 08 sets no minimum px.
  Opened at 1920: after-swap, countdown-3, finish, long-name, go, recovery-major (purple crash
  obstacle fills the foreground, racer hidden; HUD 4TH/4, 000), two-racers, sheets 17/page-02
  (old footer). NOT yet opened: 1920 one-racer + before-swap + 3 new sheets; all 1280 files; all
  uw files. Racer shows a T/rest pose in some frames (temporary rig).
- After 66 %: ten-finish run STARTED in background (task id bwd7sbfj7; writes evidence
  rendered_finish_runs.jsonl); compare tool copied to evidence compare_finish_logs.gd (EARLIER =
  01-placeholder-racer-rig log). Run after it ends: `tools/dev/godot --headless -s
  res://development/autonomy/evidence/01-hud-shell/compare_finish_logs.gd`. DONE docs: TD-040 in
  TECHNICAL_PLAN; ARCHITECTURE section 5 (state line, Interface row, shell row, capture row).
  STILL TO DO docs: DEVELOPMENT_STATUS row, ASSET_LICENSES rows, VRM 4.1 note, TESTING_GUIDE.
- NEXT (exact, in order): a) open the unopened pictures (at least one per size + the sheets)
  and note what is seen; b) write evidence CAPTURES.md (4.6 fields, commit f140348 + uncommitted
  HUD files, seeds 20261201/05/09/13, settings, camera = follow camera defaults, fixture states,
  command, result, smallest text, differences + owning phases); c) ten-finish run in background
  (`tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race
  --script-runs=10 --out=res://development/autonomy/evidence/01-hud-shell/rendered_finish_runs.jsonl`)
  then compare hashes (copy compare_finish_logs.gd of 01-follow-camera evidence); d) docs (TD-040,
  ARCH 5, DEVELOPMENT_STATUS, ASSET_LICENSES, VRM 4.1 note, TESTING_GUIDE); e) final import +
  run_tests into COMMANDS.md.

## SESSION 2 END STATE (returned `partial` at the supervisor's 76 % stop)
Done and verified (commands + outputs in evidence COMMANDS.md section 2):
- HUD built: theme, texts, HudFormat, HudViewModel (state + confirmed `finished`/`race_ended`),
  FlowViewModel (no source), components, RaceHud + scenes/ui/race_hud.tscn. tests/ui: 3 suites,
  19 tests PASS (theme/palette/type scale/colour-literal scan; view models; layout at the 3 sizes,
  rows 1-4 racers + local highlight, swap <= 250 ms + reduced motion, no LAP / module hidden / FLOW
  empty, theme use, 600-frame update test with a real 4-racer race).
- RaceScreen wired: overlay = CanvasLayer "Overlay" > RaceHud "Hud"; `start_race(setup, recording,
  rivals: Array[RaceInputScript] = [])` (rival slots must be in the set-up and not the shown slot,
  else ERR_INVALID_PARAMETER); `get_hud()`; get_countdown_text/get_result_text/get_restart_button
  delegate to the HUD; GO_SECONDS, TEXT_*, static countdown_text/result_text REMOVED. Callers fixed:
  camera_capture.gd, racer_capture.gd, tests/capture/test_camera_capture.gd,
  tests/app/test_race_screen.gd (new test `test_the_screen_shows_the_hud_of_its_race_from_its_first_tick`).
  tests/app/test_race_screen (11) and tests/capture (6) PASS.
NOT done (exact next actions, in order):
1. Full `tools/dev/run_tests` (must stay < 60 s; was ~53.6 s before; UI suites add ~0.5 s) and
   check no other suite breaks (hygiene: tabs, <= 100 columns; architecture: interface document).
   Record output in COMMANDS.md.
2. Capture fixture `scenes/capture/hud_capture.tscn` + `scripts/capture/hud_capture.gd` (pattern:
   camera_capture.gd; args --out-dir --cmp-dir --commit --log): real shell; races via
   `ScriptedRaceRuns.setup_for(local_recording, context)` with `racer_slots` set to all slots and
   `start_race(setup, local, rivals)`. Plan: 1 racer (clean_01); 2 racers (local slot 0 clean_01 +
   clean_05); 4 racers local slot 2 clean_07 + rivals recovery_minor (slot 0), clean_05, clean_09:
   countdown 3 (tick 0), GO (start tick + a few), 3RD/4 before the swap, 2ND/4 after the swap (slot 0
   hit near s 40), finish (run to end; end panel); long name via
   `screen.get_hud().set_roster(roster.with_name(0, "MAXIMILIANA-ALEXANDRA XV"))`; hit/recovery:
   local slot 0 recovery_major + clean_05/07/09 rivals. Label each "IN-ENGINE ... TEMPORARY ASSET".
   Comparison sheets: four-racer capture beside 17_live_race.png, page-02.png, page-06.png (labels of
   VISUAL_REFERENCE_MAP 4.5). Headless test in tests/capture (cheap: plan + 1 race).
3. Rendered captures: `tools/dev/capture res://scenes/capture/hud_capture.tscn --resolution
   1920x1080 -- --out-dir=res://development/autonomy/evidence/01-hud-shell/captures
   --cmp-dir=res://development/autonomy/evidence/01-hud-shell/comparisons --commit=<short HEAD>`,
   same at 1280x720 and 2560x1080 (record root size reached). Open and describe each image.
4. Rendered ten finishes with the HUD (handover facts below), log in evidence, compare hashes.
5. Docs: TD-040 entry in docs/TECHNICAL_PLAN.md (theme on HUD root, no gui/theme/custom; texts
   registered at run time; HudConfig; project.godot unchanged); ARCHITECTURE section 5 rows (table,
   no gdscript block); DEVELOPMENT_STATUS log row; ASSET_LICENSES rows for generated PNGs;
   VISUAL_REFERENCE_MAP 4.1 ultrawide note; TESTING_GUIDE rows; CAPTURES.md (4.6 fields, smallest
   text at 1280x720 = 18 px x 0.667 = 12 px for the long name, differences + owning phases:
   portraits/emblems P07, licensed font KI-008, FLOW values P02, module icon P06, scenery P08,
   final HUD art P09, rivals not drawn in the world, no YOU chip).
6. Final `tools/dev/import` + `tools/dev/run_tests` into COMMANDS.md.

## SESSION 2 STATE (read first; overrides the session 1 blocks below where they differ)
- `tools/dev/import` run twice in session 2: exit 0, no errors (classes registered).
- Changed from session 1: `HudConfig.go_seconds` = **1.0** (not 0.5: camera/racer capture tests pin
  ticks that need GO for 1 s); `UiTheme.PALETTE_HEX` removed (now `PALETTE_NAMES`; the hex values
  belong in the theme test, so no colour literal is in scripts/ui); text key HUD_YOU removed (no YOU
  chip: the local row is filled with its athlete colour as in the pitch, so 24-char names fit);
  theme: new constants row_number_width 30, row_accent_width 6, pill_height 52, module_slot_size 64,
  flow_panel_width 480, name_size_min 18; new styles track (dark), track_fill (cyan); speed style
  accent cyan; HudDisplayXL 96; new Label types HudRankOrdinal (yellow 76), HudRowName (26),
  HudRowNameLocal (ink 26).
- Written in session 2 (imported, NOT yet tested): scripts/ui/hud_format.gd, hud_view_model.gd
  (state + confirmed events `finished`/`race_ended`), flow_view_model.gd, hud_assignment_log.gd,
  hud_rank_row.gd, hud_rank_panel.gd, hud_progress_bar.gd, hud_race_panel.gd, hud_flow_panel.gd,
  hud_speed_panel.gd, hud_end_panel.gd, hud_countdown.gd, race_hud.gd; scenes/ui/race_hud.tscn.
- **After 65 %:** tests/ui (3 suites, 19 tests: test_ui_theme, test_hud_view_model, test_race_hud)
  ALL PASS (`tools/dev/run_tests -- --filter=tests/ui`, run_msec 3486). Theme fixes from the layout
  test: rank_panel_width 368, row_number_width 24, row content margins 12, rank_plate expand -10.
  NOW: wiring RaceScreen (scripts/app/race_screen.gd), then fix camera_capture.gd:211,
  racer_capture.gd:188, tests/capture/test_camera_capture.gd:248, tests/app/test_race_screen.gd.
- **65 % checkpoint state:** `tools/dev/run_tests -- --filter=tests/ui` ran once: theme suite 5 tests,
  3 passed; the 2 failures were fixed in the test (overhang now checked at the style's own height;
  regex `PackedColorArray(` removed) but NOT re-run. Engine font fallback of FontVariation works
  (string size > 0). tests/ui/test_hud_view_model.gd written (8 tests), NOT run. In it, fix
  `rate / 2` (integer division) -> `roundi(24.5 * rate)` before running.
  **Exact next action:** run `tools/dev/run_tests -- --filter=tests/ui`, fix failures; then write
  tests/ui/test_race_hud.gd (design below), then RaceScreen wiring, captures, docs.
- Checkpoint (supervisor): tests/ui/test_ui_theme.gd written (palette by name vs 08 hex, measures,
  type scale, slanted panels, catalogue + TranslationServer, colour-literal regex scan of scripts/ui
  and scenes/ui), NOT yet run. Exact next action: run
  `tools/dev/run_tests -- --filter=tests/ui` and fix; then write tests/ui/test_hud_view_model.gd
  (HudFormat + HudViewModel + FlowViewModel with hand-made RaceState/RaceEvent) and
  tests/ui/test_race_hud.gd (layout at canvas 1920x1080 / 1920x1080 (from 1280x720) / 2560x1080,
  overlap + centre + margin, 24-char name fit, 600-frame update test with a 4-racer RaceSimulation
  of recorded scripts (slot 0 recovery_minor, slots 1..3 clean_05/07/09; local slot 2), swap,
  no LAP / module hidden / FLOW empty, theme use).
- Next: tests/ui suites; RaceScreen wiring (replace overlay; keep getters get_countdown_text /
  get_result_text / get_restart_button delegating to the HUD; remove GO_SECONDS + static
  countdown_text/result_text and fix camera_capture.gd:211, racer_capture.gd:188,
  tests/capture/test_camera_capture.gd:248, tests/app/test_race_screen.gd 227-262/285-287).

## SESSION 1 END STATE (status `partial` returned at the supervisor's 75 % wrap-up)
**Read this block first; it overrides the older state block below.**
- Files written in session 1, **never imported, compiled or tested** (run `tools/dev/import` first;
  fix any parse error before anything else):
  - `resources/ui/fourward_theme.tres` (hand-written Theme): palette type `FourwardPalette` (9 colours),
    `FourwardLayout` constants (margin 32, space_s/m/l 8/16/24, rank_panel_width 360,
    rank_plate_height 92, row_height 44, race_panel_width 320, progress_height 26, flow_panel_width 440,
    flow_segments 10, flow_segment_height 22, speed_panel_width 300, end_panel_width 640,
    name_size_min 22), `FourwardFonts` fonts display (FontVariation embolden 0.75, transform
    `Transform2D(1, 0.2, 0, 1, 0, 0)` = italic slant, spacing 1, no base_font = engine font) and plain,
    `FourwardStyles` styles plate, rank_plate (gold top edge), row, local_row, flow (cyan bottom edge),
    segment_empty, speed (pink bottom edge), end, track; Label variations HudCountdown 220, HudDisplayXL
    112, HudDisplayL 76, HudDisplayM 44, HudDisplayS 30, HudPlainM 26, HudPlainS 22; PanelContainer
    variations HudPanel, HudRankPlate, HudFlowPanel, HudSpeedPanel, HudEndPanel; Button styles (focus
    = pink border only). All StyleBoxFlat panels have `skew = Vector2(0.16, 0)` and NEGATIVE
    expand_margin_left/right so the drawn slant stays inside the rect (`UiTheme.overhang` computes the
    remaining reach). **Unverified:** that the file loads, that a FontVariation without base_font uses
    the engine font, the direction of the slant: probe it (load + `get_color`/`get_font_size`, and look
    at the first capture).
  - `scripts/ui/ui_theme.gd` (`UiTheme`: THEME_PATH, PALETTE/LAYOUT/FONTS/STYLES type names,
    `PALETTE_HEX` (the 08 hex values for the palette test), TYPE_* and PANEL_* names, `get_theme()`,
    `color()`, `measure()`, `font()`, `style()`, `font_size()`, `type_font()`, `overhang(box, height)`,
    `prepare_label(label, type)` (variation, auto-translate disabled, mouse ignore)).
  - `scripts/ui/ui_text_catalog.gd` (`UiTextCatalog`: locale, keys, texts, `to_translation()`,
    `problems()`), `resources/ui/ui_text_en.tres` (14 keys: HUD_ORDINAL_1..4 = 1ST..4TH, HUD_RANK_OF
    "/ {count}", HUD_RANK "{place} {of}", HUD_RACE "RACE {index}", HUD_YOU, HUD_KMH "KM/H", HUD_FLOW,
    HUD_GO, HUD_FINISH, HUD_TIME_LIMIT, HUD_RESTART).
  - `scripts/ui/ui_text.gd` (`UiText.ensure_registered()` adds the catalogue as a Translation to the
    TranslationServer once; `text(key)`, `format(key, values)` via `TranslationServer.translate`).
  - `scripts/ui/hud_config.gd` (`HudConfig`: go_seconds 0.5, swap_seconds 0.18 (problems() caps 0.25),
    speed_digits 3; CONFIG_PATH) + `resources/ui/hud_config.tres`.
  - `scripts/ui/hud_roster.gd` (`HudRoster`: names, colors per slot, `name_of`, `color_of` (theme
    secondary for a missing slot), `with_name(slot, name)`, PLACEHOLDER_PATH) +
    `resources/ui/hud_roster_placeholder.tres` (BLAZE #EF4444, VEX #A855F7, BOLT #FACC15, ECHO #38BDF8 =
    `RacerVisual.VARIANT_COLORS` of slots 0..3).
  - `development/autonomy/evidence/01-hud-shell/COMMANDS.md` (section 1.1: godot_docs).
- TD number for the new decision: **TD-040** (TD-039 is the last entry; re-check with Grep `^### TD-0`).
  The scripts above already cite TD-040: write that entry (theme local to the HUD root, no
  `gui/theme/custom`; translations at run time, no project.godot key; HudConfig values).
- Next files to write (design items 4 and 5 below): `scripts/ui/hud_format.gd` (static: ordinal/rank
  text, time text from ticks `ms = ticks*1000/tps` + finish fraction, kmh = roundi(speed*3.6), speed
  text zero-padded to speed_digits, race text, countdown value), `scripts/ui/hud_view_model.gd`,
  `scripts/ui/flow_view_model.gd`, the components, `scripts/ui/race_hud.gd`, `scenes/ui/race_hud.tscn`;
  then tests/ui, RaceScreen wiring (+ rival recordings), tests/app update, fixture, captures, docs.

## State (session 1, written at the supervisor's 66 % checkpoint)
- **Nothing is built yet. No file of the task exists except this handover.** No evidence folder yet.
- Done: all required reading (PHASE_01 3/4.4, 08, 13, MASTER 1B/10, VISUAL_REFERENCE_MAP, TD-009/010/
  024, ARCH 1-3 and 5, race/sim/driver/screen/shell/capture code). `tools/dev/godot_docs` was run:
  API dump in `.godot/engine_docs/doc/classes/*.xml` (signatures only, NO descriptions).
- Do NOT re-read: the pack docs, VISUAL_REFERENCE_MAP, ARCHITECTURE sections 1-3, the follow-camera
  handover. Everything needed is below.

## Facts found (do not re-derive)
- Default test run: 74 suites, 639 tests, about 53.6 s of the 60 s limit (REV-01-placeholder-racer-rig).
  **About 5 s left for new tests.** A filtered run has about 2.7 s fixed overhead. Never build the full
  shell (GameManager + race screen, loads the .glb) in more than one or two tests; test the HUD scene
  alone with hand-made `RaceState` objects.
- Rendered ten-finish run (about 11 min, run_in_background, NOTHING else beside it):
  `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10
  --out=res://development/autonomy/evidence/01-hud-shell/rendered_finish_runs.jsonl`; compare with a copy
  of `development/autonomy/evidence/01-follow-camera/compare_finish_logs.gd` (read its head for usage;
  copy it into this evidence folder and point it at the new file). Expected finish_tick 3794 etc.
- Stretch: base 1920x1080, `canvas_items`, aspect `expand`. 1280x720 window -> canvas 1920x1080 at scale
  0.6667 (A-036). Ultrawide 2560x1080 -> canvas 2560x1080 scale 1; 1720x720 -> canvas 2580x1080. Real
  values: `get_tree().root.size`, `get_viewport().get_visible_rect().size`,
  `get_viewport().get_stretch_transform().get_scale().x` (as boot.gd prints them).
- `RaceState`: tick, phase {COUNTDOWN, RACING, ENDED}, start_tick, race_id, racers (RacerState), ranking
  (slots in rank order), `racer_of_slot`, `place_of(slot)` (1-based). `RacerState`: slot, motion
  (`MotionState`: forward_speed m/s, mode, recovery {NONE, MINOR, MAJOR, FALL}), stage_index,
  stage_progress (0..1 in stage), finished, finish_tick, finish_fraction, did_not_finish.
  Race time of a tick = (tick - start_tick) / tps; finish time = (finish_tick - start_tick +
  finish_fraction) / tps. `RaceCourse`: checkpoints (190, 370, 550), finish_s 720, `stage_count()`,
  `gate_s(stage)`, start_lanes (2, 1, 3, 0) for slots 0..3. Events: `RaceEvents` (race_started,
  checkpoint_passed, hit, fell, recovered, finished, race_ended), bus `RaceEventBus.event_confirmed`.
- `SimulationDriver`: `get_previous_state()`, `get_current_state()`, `tick_completed(tick)`,
  `advance(delta)`, `auto_advance`. `RaceScreen` (scripts/app/race_screen.gd, Node3D) builds an overlay
  in `_add_overlay()` (CanvasLayer "Overlay" > Control "Frame" > Labels Countdown/Result, Button Restart);
  `refresh_view(frame_seconds)` per frame; static `countdown_text`/`result_text`; getters
  `get_countdown_text`, `get_result_text`, `get_restart_button`; `start_race(setup, recording=null)` takes
  ONE recording (one scripted racer). `context.reduced_motion` exists. tests/app/test_race_screen.gd
  tests those texts/button (update them when the overlay is replaced).
- Recorded scripts (resources/maps is NOT in scope; only use them): slot 0: clean_01..04, clean_18 (18
  m/s), recovery_minor (minor hit at proxy 12, first row s 40), recovery_major (proxy 202, s ~424),
  recovery_fall (gap 142, s 300); slot 1: clean_05, clean_06; slot 2: clean_07, clean_08; slot 3:
  clean_09, clean_10. `InputScriptPlayer.new(recording, config, start_tick).write_frame(tick, inputs)`
  writes at index `recording.slot`. Ranking ties (equal s) break by stage_entry_tick then slot.
- Scripted runs (`ScriptedRaceRuns.setup_for`) use ONE racer; the HUD must not change hashes (it only
  reads).
- Capture pattern: `scripts/capture/camera_capture.gd` (`_grab`, `_save_png`, `_fit_panel` scales the
  reference uniformly into 960x540 and pads, `_render_layout` renders a Control in a SubViewport,
  `Image.load_from_file(ProjectSettings.globalize_path("res://Fourward_Development_Pack_V5_3/references/
  approved_pitch/17_live_race.png"))`, `--out-dir`, `--cmp-dir`, `--commit`, `--log`). Labels:
  `REFERENCE (concept art, not in-engine): <file>` and `IN-ENGINE: 01-hud-shell <id> <commit> <w>x<h>
  seed <n>`; every capture labelled "TEMPORARY ASSET ... not production art".
- Reference HUD of 17_live_race.png (by eye): rank plate 1.5-16 % x, 3-12 % y (gold edge), rows to 32 % y,
  local row cyan; top right 83-99 % x, 3-15 % y, progress to 43 % y; FLOW 1.5-29 % x, 85-96 % y; speed
  84-98.5 % x, 81-95 % y. Pages 2 and 6 are 1200x675 (16:9); 17 is 835x470.
- Architecture suite: `tests/architecture/test_layer_rules.gd` has the layer table; `scripts/ui` is
  already layer P in ARCH 1.2 (check the table holds `ui`; add it if the suite demands an existing
  folder). `test_interface_document.gd` reads EVERY gdscript block of ARCHITECTURE.md: describe UI
  classes in a TABLE, never a gdscript block. Hygiene: tabs, <= 100 columns (tab = 4), every
  `class_name` needs `tools/dev/import` before tests.

## Design decisions (made in session 1)
1. **No project.godot change.** New TD entry (next free number after TD-039: check with Grep
   `^### TD-0`) decides: `gui/theme/custom` NOT set in Phase 01 (theme assigned on the HUD root only, so
   boot, benchmark, debug and capture labels keep their look); translations registered at run time, no
   `internationalization/locale/translations` key. tests/project untouched.
2. Theme `resources/ui/fourward_theme.tres` (hand-written; verify by a load test): palette as colours of
   theme type `FourwardPalette` named ink, panel, white, secondary, pink, cyan, purple, yellow, red (hex of
   08 section 3); constants of type `FourwardLayout`: margin 32, space_s 8, space_m 16, space_l 24;
   fonts: FontVariation display (embolden, `variation_transform` skew for italic, base = engine font) and
   plain; type scale as Label type variations (e.g. HudDisplayXL speed ~128, HudDisplayL rank/countdown,
   HudDisplayM, HudPlainM, HudPlainS) with `base_type = &"Label"`; StyleBoxFlat panels with `skew`,
   translucent panel colour, thin accent border, subtle shadow. Check `StyleBoxFlat.skew`,
   `FontVariation.variation_transform/variation_embolden/base_font` in the API dump first.
3. Texts: `UiTextCatalog` Resource (parallel PackedStringArrays keys/texts, locale "en") in
   `resources/ui/ui_text_en.tres`; `UiText.ensure_registered()` builds a `Translation` (`add_message`)
   and `TranslationServer.add_translation` once (`has_translation`); texts via `tr(key)`. Keys like
   HUD_ORDINAL_1..4 ("1ST".."4TH"), HUD_RANK_OF ("/ {count}"), HUD_RACE ("RACE {index}"), HUD_KMH
   ("KM/H"), HUD_FLOW ("FLOW"), HUD_YOU ("YOU"), HUD_GO ("GO"), HUD_FINISH, HUD_TIME_LIMIT,
   HUD_RESTART. Labels `auto_translate_mode` disabled (texts already translated).
4. View models (RefCounted, scripts/ui), updated from RaceState copies (+ confirmed events), emit a signal
   only on change: rank (place, count, rows in RaceState.ranking order, local slot), race info (race_id,
   time text mm:ss.mmm from ticks with integer math `ms = ticks*1000/tps`, frozen at the local finish
   time), progress (stage_index, stage_progress, overall = start_frac + stage_progress * stage_frac with
   fractions gate_s/finish_s), speed (`roundi(forward_speed * 3.6)`, text 3 digits "043" like the pitch's
   "087"), countdown (ceil(left/tps) for 3,2,1; GO for HudConfig.go_seconds 0.5 after start; then
   empty), FLOW (no source in Phase 01: `has_value()` false; `set_source` hook for Phase 02), module slot
   hidden.
5. HUD scene `scenes/ui/race_hud.tscn` (script `scripts/ui/race_hud.gd`, Control full rect, theme set)
   with components: rank panel (top left, ~336 px = 17.5 % of 1920; big ordinal + "/ 4"; rows: number,
   accent bar in athlete colour, name with fit-to-width font shrink (min size kept readable), YOU tag,
   local row tinted with its athlete colour), race panel (top right ~320 px: RACE n, time, slim progress
   bar drawn in `_draw` with stage markers), FLOW panel (bottom left, empty state: title + unlit
   segments, no number), speed panel (bottom right: number + KM/H; hidden module slot), countdown
   (centre), race-end panel at bottom centre below y 0.80 (FINISH, time or TIME LIMIT, RESTART button)
   replacing the old centre texts. Every component counts its assignments (for the update test). Rows
   are positioned by the rank panel (no container re-sort); swap animation `HudConfig.swap_seconds`
   0.18 s via explicit `advance(delta)` (instant with reduced motion). Athlete names/colours passed as
   data: a placeholder roster resource in `resources/ui/` (BLAZE red, VEX purple, BOLT yellow, ECHO
   cyan/blue - check `scripts/racers/racer_visual.gd` variant colours so slot colours match).
6. Tests: tests/ui (view models; layout at canvas sizes from 1920x1080, 1280x720, 2560x1080 by the stretch
   rule; overlap/centre/margin; 24-char name and four names fit; colour-literal scan of scripts/ui and
   scenes/ui; no LAP; module hidden; FLOW empty; 600-frame update test with assignment counts and stable
   instance ids; swap reorder on the tick + <= 250 ms); keep total under ~3 s. tests/app race screen
   test updated. tests/capture embedded headless test of the fixture (cheap).
7. Capture fixture `scenes/capture/hud_capture.tscn` + `scripts/capture/hud_capture.gd`: real shell +
   race screen; races of 1, 2, 4 racers with rivals by recorded scripts of their slots (e.g. local slot
   0 + clean_05/clean_07/clean_09; a rival on a recovery script gives the rank swap and the hit); needs
   `RaceScreen.start_race` to accept rival recordings (add an optional `Array[RaceInputScript]`).
   Shots: countdown 3, GO, 1/2/4 racers, before/after swap, long name, hit/recovery, finish, ultrawide
   (`uw_...`), then comparison sheets beside 17_live_race.png, page-02.png, page-06.png.

## Exact next action (session 2)
1. `tools/dev/import` (record in COMMANDS.md section 2). Fix any error in the session 1 files. Then a
   quick probe (a tests/ui suite is best: `tests/ui/test_ui_theme.gd` loading the theme, checking the
   nine colours by `to_html(false)` against `UiTheme.PALETTE_HEX`, the type scale sizes, the styles, the
   catalogue `problems()` empty and `UiText.text(&"HUD_ORDINAL_3") == "3RD"`), run with
   `tools/dev/run_tests -- --filter=tests/ui`.
2. Write hud_format, view models, components, HUD scene (items 4 and 5 of the design); import; tests/ui
   (keep them cheap: about 5 s left in the 60 s run).
3. Wire the HUD into RaceScreen (replace `_add_overlay` texts/button), update tests/app.
4. Fixture, captures, comparisons, CAPTURES.md; ten-finish run; docs (TD entry, ARCH 5 row
   Interface, DEVELOPMENT_STATUS log row, ASSET_LICENSES rows, VISUAL_REFERENCE_MAP 4.1 ultrawide note,
   TESTING_GUIDE rows); final import + run_tests into COMMANDS.md.
