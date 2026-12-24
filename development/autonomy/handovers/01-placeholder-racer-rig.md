# Handover: 01-placeholder-racer-rig

## Goal
The one placeholder racer of Phase 01 as a rigged, animated `.glb` made by a Blender Python generator
(TD-019), imported through the editor path (settles A-027, KI-014), drawn by a racer visual that chooses the
clip from `RacerState`, in four colour variants, used by the race screen; captures labelled TEMPORARY ASSET;
documents. Acceptance criteria: the task prompt.

## Session history
- Session 1: reading, one Blender probe, design (COMMANDS.md section 1).
- Session 2: killed by the usage limit after 14 min; left the generator, a `.glb`, the report and licence
  rows in `docs/ASSET_LICENSES.md` (section 2.5) but NO record. Nothing of it is taken as evidence.
- Session 3 (now, Opus 5.5): re-ran everything; see "State" below.

## State (session 3)
DONE and recorded in `development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md` (sections 2, 3.1, 3.2):
- Generator `asset_sources/characters/placeholder_racer/generate_placeholder_racer.py` (written in session 2,
  reviewed in session 3, unchanged). Command:
  `tools/dev/blender --python-exit-code 1 --python asset_sources/characters/placeholder_racer/generate_placeholder_racer.py`
  Two runs: SHA-256 `6d55a5f76e2ade5a9c7763e2367a298fff5bf1fcd113883da68dee11ee67acc9`, 159 480 bytes, equal.
  Counts: 1 mesh, 4 surfaces, 704 triangles, 656 vertices, 4 materials (accent, dark, skin, boot), 1 skin,
  15 bones, 9 clips (idle 2.0 s loop, run 0.4 loop, jump 0.3, fall 0.4 loop, land 0.2, slide 0.5 loop,
  stumble 0.3333, crash 0.6, recover 0.5), no texture/image/external URI. Slide max height 0.691 m.
DONE, NOT YET WRITTEN INTO COMMANDS.md (write section 3.3 to 3.5 next):
- `tools/dev/import` (first, defaults): exit 0, no error line; it imported `placeholder_racer.glb` and wrote
  `assets/characters/placeholder_racer.glb.import` (47 lines, `_subresources={}`, `meshes/generate_lods=true`).
- Probe `development/autonomy/evidence/01-placeholder-racer-rig/import_probe.gd`, run with
  `tools/dev/godot --headless -s res://development/autonomy/evidence/01-placeholder-racer-rig/import_probe.gd`:
  scene root `placeholder_racer (Node3D)` > `Rig (Node3D)` > `Skeleton3D` > `Body (MeshInstance3D)`;
  `AnimationPlayer` (child of root, root_node `..`, one library `""`). Skeleton path `Rig/Skeleton3D`, 15 bones
  with the right parents; mesh ArrayMesh 4 surfaces 704 triangles, skin 15 binds, materials StandardMaterial3D
  named accent/dark/skin/boot; 9 clips, lengths right, 15 tracks each (1 position track `Rig/Skeleton3D:hips`
  type 1, 14 rotation tracks type 2; constant tracks removed), loop_mode 0 everywhere at first.
- Edited the `.import`: `meshes/generate_lods=false`, `_subresources` with `animations/<fall|idle|run|slide>/
  settings/loop_mode: 1`. `tools/dev/import` again: exit 0, no error line, it RE-IMPORTED the file (edited
  `.import` triggers a re-import: proven). Probe again: loop_mode 1 for fall, idle, run, slide; 0 for others.
  BUT the editor rewrote the `.import` to 8 273 lines / about 272 KB: it writes every default option of each
  animation subresource incl. 256 `slice_N/*` entries x 8 keys. Decision: keep it (engine behaviour, text,
  stable), record as a new KNOWN_ISSUES entry (KI-053) with the size.
- `git status --short --untracked-files=all` after the first import: only the expected files.
- `tools/dev/godot_docs` was run (docs in `.godot/engine_docs/`).

## Design (decided; build in this order)
1. `scripts/racers/racer_clip_selector.gd` `RacerClipSelector extends RefCounted` (pure): `configure(params,
   lengths)`, `reset()`, `choose(previous, current, current_tick, fraction) -> StringName`, `get_clip()`,
   `get_clip_time()`. Precedence: MAJOR -> crash then recover (ends with recovery); FALL -> recover held at
   frame 0 until it ends with the wait; SLIDING -> slide (before MINOR: only clip as low as the volume);
   MINOR -> stumble; AIRBORNE rising -> jump (time from vertical speed), else fall (time from -v/g, looped);
   GROUNDED: land for its length after AIRBORNE->GROUNDED (memory `_landed_tick`), idle below 0.5 m/s, else
   run with the cycle tied to distance (stride = base_speed * run length). Clock: drawn time
   `(current_tick - 1 + fraction) * tick_seconds`; elapsed in a recovery `(N - ticks_left) - 1 + fraction`.
2. `scripts/racers/racer_visual.gd` `RacerVisual extends RacerStandIn` (RaceScreen.get_racer() must stay
   typed `RacerStandIn`, used by `scripts/debug`, `tests/debug` outside the scope). Loads
   `scenes/characters/placeholder_racer.tscn` once (node count must not grow per race), hides the base box
   (`_body.visible = false`) or keeps it with `push_error` if the model fails. AnimationPlayer in
   `ANIMATION_CALLBACK_MODE_PROCESS_MANUAL`; each frame `play(clip)` + `seek(time, true)`. Variants
   `#EF4444 #A855F7 #FACC15 #38BDF8`: duplicate of the imported `accent` material, only `albedo_color`
   differs, `set_surface_override_material` on the accent surface. New method `show_racer(course, previous:
   RacerState, current: RacerState, current_tick, fraction)`.
3. Race screen: `RacerVisual.new()`, `set_variant(slot)`, `refresh_view` calls `show_racer` with `current.tick`.
4. Tests: `tests/racers/test_placeholder_racer_asset.gd`, `test_racer_clip_selector.gd`,
   `test_racer_visual.gd`; R6 scan `state_write_findings` in `tests/architecture/architecture_scan.gd` +
   fixture `tests/architecture/fixtures/r6_state_writes/` + project check in `test_layer_rules.gd` (folder
   `racers` only: `scripts/app` sets `RaceSetup.match_id` legitimately); race screen test.
5. Capture labels of `race_capture.gd`/`camera_capture.gd` -> "TEMPORARY ASSET: placeholder racer and greybox
   course blocks". New capture fixture `scripts/capture/racer_capture.gd` + `scenes/capture/racer_capture.tscn`
   + `tests/capture/test_racer_capture.gd`.
6. Rendered runs, then the documents (list in the old handover facts: ASSET_LICENSES section 2.5 references
   must be changed to COMMANDS sections 3.1/3.2; ART_ASSET_PLAN 1.2 and row 13 of section 11; ARCHITECTURE;
   TECHNICAL_PLAN A-050, TD-039; KNOWN_ISSUES KI-014 closed, KI-053 .import size, KI-054 RacerVisual extends
   RacerStandIn; DEVELOPMENT_STATUS log row after `01-follow-camera`; TESTING_GUIDE).

## Facts kept from session 1 (still valid)
- Racer volume 0.6 x 0.6 x 1.8 m (slide 0.7). Front = -Z of the node; model built facing Blender +Y -> -Z.
- 60 ticks/s, base 12 m/s; lane change 0.16 s; jump 0.6 s air, apex 1.5 m; slide 0.7 s; minor 0.35 s; major
  1.2 s; fall wait 1.5 s. `recovery_ticks_left` = N at the hit tick, counts down, recovery ends at 0.
- Test time budget: 52.6 s of 60 s before this task: keep new suites cheap.
- Never touch `Material.use_nodes` in Blender (prints an absolute path). Redact `<repo>` in copied output.
- Rendered runs need an unlocked desktop (hardware blocker otherwise, never headless).
- Ten rendered finishes: `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race
  --script-runs=10 --out=res://development/autonomy/evidence/01-placeholder-racer-rig/rendered_finish_runs.jsonl`
  then compare with a copy of `development/autonomy/evidence/01-follow-camera/compare_finish_logs.gd`.

## Checkpoint (session 3, after the supervisor's periodic checkpoint)
- COMMANDS.md sections 3.3 (first import + git status), 3.4 (probe 1), 3.5 (settings, re-import, probes 2
  and 3: `.import` 8 273 lines / 279 118 bytes) are WRITTEN.
- WRITTEN, NOT YET IMPORTED OR TESTED: `scripts/racers/racer_clip_selector.gd` (helper is `_pick`, not
  `_set`: `_set` would override `Object._set`), `scenes/characters/placeholder_racer.tscn` (root
  `PlaceholderRacer`, child `Model` = instance of the .glb), `scripts/racers/racer_visual.gd`
  (`show_racer(course, previous: RacerState, current: RacerState, current_tick, fraction)`, `pose(...)`,
  `set_variant`, `variant_color`, getters; `model_scene_path` var for the fallback test).
- `sed` is denied in this session: use the Edit tool.

## Checkpoint 2 (context 67 %)
- DONE: race screen uses `RacerVisual` (`_racer: RacerVisual`, `set_variant(_slot)` in `start_race`,
  `show_racer(context.course, before, now, current.tick, fraction)`, new `get_racer_visual()`); header
  comments updated. `tools/dev/import` ran clean (registered RacerClipSelector, RacerVisual);
  `tools/dev/run_tests -- --filter=race_screen` -> 14 tests, 0 failed (node count stable over races).
- DONE: capture labels in `scripts/capture/race_capture.gd` and `camera_capture.gd` now
  "TEMPORARY ASSET: placeholder racer and greybox course blocks".
- DONE (untested): `tests/architecture/architecture_scan.gd` got `STATE_WRITING_METHODS`,
  `ASSIGNMENT_PATTERN`, `INDEX_PATTERN`, `FIELD_PATTERN`, `state_write_findings(root, folders,
  state_scripts)`, `state_fields(root, state_scripts)`. FIX FIRST: `FIELD_PATTERN` line is over 100 columns
  (hygiene suite `tests/hygiene/test_scripts.gd` limit 100, tab = 4 columns).
- NOT YET WRITTEN: fixture `tests/architecture/fixtures/r6_state_writes/scripts/race/fixture_state.gd`
  (vars s, mode, racers, finished + an indented local) and `.../scripts/racers/writes_state.gd` (findings on
  lines 9 s, 10 mode, 11 racers, 12 finished with spaces round the dot, 13 copy_from, 14 set, 24 s, 25
  finished; none on comparisons, declarations, own fields, comment, string, position.x, local_only); test in
  `test_architecture_scan.gd`; project test in `test_layer_rules.gd` (R6_FOLDERS ["racers"], STATE_SCRIPTS
  motion_state, racer_state, race_state).
- NOT YET WRITTEN: tests/racers/test_placeholder_racer_asset.gd (compare with the report json: counts,
  bones, clips, sha256; loop modes; size < 25 MB; track paths resolve), test_racer_clip_selector.gd (unit
  rules + recorded scripts clean_01 and recovery_minor/major/fall via tests/race/race_kit.gd `setup_for`,
  `make_race`, InputScriptPlayer), test_racer_visual.gd (model shown, box hidden, pose == animation sample,
  four variants share mesh/skin/library and differ only in albedo_color, fallback with bad
  `model_scene_path` + take_engine_errors, second configure keeps one model, drawing writes no state).

## Session 3 END STATE (wrap-up at context 75 %, status partial)
DONE and PASSING (filtered runs, not yet recorded in COMMANDS.md):
- R6 scan: FIELD_PATTERN split under 100 columns; fixture tree
  `tests/architecture/fixtures/r6_state_writes/scripts/{race/fixture_state.gd,racers/writes_state.gd}`;
  test `test_a_presentation_script_that_writes_simulation_state_is_found` in `test_architecture_scan.gd`;
  constants `R6_FOLDERS`, `STATE_SCRIPTS` and test `test_no_script_of_the_racer_visuals_writes_simulation_state`
  in `test_layer_rules.gd`. `tools/dev/run_tests -- --filter=architecture` -> 3 suites, 29 tests, 0 failed.
- `tests/racers/test_placeholder_racer_asset.gd` (4 tests), `test_racer_clip_selector.gd` (8 tests, incl.
  real races clean_01 and the three recovery scripts), `test_racer_visual.gd` (6 tests).
  `tools/dev/run_tests -- --filter=racers/` -> 4 suites, 23 tests, 0 failed, run_msec=3466. One intended
  `ERROR: RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn does not exist...` line from
  the fallback test (consumed by `take_engine_errors`; no SCRIPT ERROR / Parse Error line).
- Selector got `TIME_EPSILON` (land window: 12 ticks of 1/60 s may sum to just under 0.2 s).
- Earlier: `tools/dev/run_tests -- --filter=race_screen` -> 14 tests, 0 failed.
NOT RUN in session 3: the FULL `tools/dev/run_tests` (time budget under 60 s unverified), any rendered run.

## Session 4 (Opus 5.5) progress
- `tools/dev/import`: exit 0, clean (registered RacerClipSelector). Full `tools/dev/run_tests`: exit 1,
  636 passed, 1 failed (hygiene: 6 lines over 100 columns in racer_clip_selector.gd:101,
  architecture_scan.gd:429, test_placeholder_racer_asset.gd:140, test_racer_clip_selector.gd:41,
  test_racer_visual.gd:97 and :170), run_msec=53174. All six lines split (Edit);
  `tools/dev/run_tests -- --filter=hygiene` -> 7 tests, 0 failed. NOT YET re-run: full suite.
- DONE: capture fixture `scripts/capture/racer_capture.gd` + `scenes/capture/racer_capture.tscn` (14 shots
  r01..r14: front/side/rear ortho, 9 key poses three-quarter, variants, race-rear at clean_01 tick 240;
  `--out-dir`, `--log`; checks pose == clip sample track by track) + `tests/capture/test_racer_capture.gd`
  (2 tests). Lesson: a non-looped clip seeked to its end FINISHES: `current_animation` is "" (pose stays).
  `tools/dev/import` clean; `tools/dev/run_tests -- --filter=capture/` -> 3 suites, 6 tests, 0 failed.
- DONE rendered: `tools/dev/capture res://scenes/capture/racer_capture.tscn --resolution 1920x1080 --
  --out-dir=res://development/autonomy/evidence/01-placeholder-racer-rig/captures
  --log=res://development/autonomy/evidence/01-placeholder-racer-rig/racer_capture_1920x1080.log` (and the
  same with 1280x720 / `racer_capture_1280x720.log`): both `shots=14 saved=14 failed_checks=0`, race tick
  240, clip run 0.3577 s. All 14 files at 1920x1080 OPENED and fine (descriptions go into CAPTURES.md).
- DONE: all 28 PNGs OPENED (both sizes identical in content; labels complete, top-left, 2 lines). Seen:
  r01 front ortho (red cap, dark visor, skin face, red torso/upper arms, skin forearms, dark wrists/shorts/
  legs, white boots red soles; shadow behind); r02 side from +x, faces picture-right, cap peak front;
  r03 back, no visor; r04 idle relaxed; r05 run stride, arms opposite; r06 jump end lead knee up, trail leg
  tucked sole back, shadow apart; r07 fall arms abducted; r08 land deep crouch; r09 slide lying back,
  one leg stretched toe-up, low; r10 stumble pitched forward, rear foot kicked up; r11 crash down on seat
  propped on elbows; r12 recover sitting up knees high; r13 four variants L->R red/purple/yellow/blue,
  colour only on accent parts (cap, torso, upper arms, soles); r14 racer from behind mid-stride middle lane,
  orange barricade ahead, blue/red blocks + cyan gate far, sky; racer small (as k01).
- Session 4 at context 66 % (supervisor checkpoint). NOT YET WRITTEN: CAPTURES.md, COMMANDS.md section 4.

- DONE: CAPTURES.md written (complete, 28 files described). `git rev-parse HEAD` =
  9ca7e9ce8f4967e8c8841f1b219ed124b7819e86.
- RUNNING (started session 4, background id bv21uwcer): the ten rendered finishes of step 3 below. If the
  session ended before it finished, check whether `rendered_finish_runs.jsonl` holds 10 lines; if not,
  run it again (it overwrites the file).

## Session 4 END STATE (wrap-up at context 75 %, status partial) - READ THIS FIRST
DONE and written in session 4 (files on disk):
- Six long lines split (hygiene); `scripts/capture/racer_capture.gd`, `scenes/capture/racer_capture.tscn`,
  `tests/capture/test_racer_capture.gd`; 28 captures + `racer_capture_1920x1080.log`,
  `racer_capture_1280x720.log`; CAPTURES.md COMPLETE; COMMANDS.md sections 4.1 to 4.5 WRITTEN.
- `docs/ASSET_LICENSES.md` 2.5: references corrected to RIG 3.1/3.2 and 3.4 (+ note). `docs/ART_ASSET_PLAN.md`
  1.2: paragraph "Verified by task 01-placeholder-racer-rig" (counts 704 tri, 656 vert, 4 surfaces,
  4 materials, 15 bones, 9 clips); section 11 row 13 now VERIFIED.
RUNNING when the session ended (background id bv21uwcer, started after the 66 % checkpoint): `tools/dev/capture
res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10
--out=res://development/autonomy/evidence/01-placeholder-racer-rig/rendered_finish_runs.jsonl`. Its console
output was NOT captured by this session. NEXT SESSION: if the file lacks 10 lines, or to have the console output,
RUN IT AGAIN in the background (it overwrites the file; ~11 min; no other engine command meanwhile) and record
output + exit code in COMMANDS.md 4.6. Then compare: copy `development/autonomy/evidence/01-follow-camera/
compare_finish_logs.gd` into this evidence folder, set RENDERED to this task's log and EARLIER to
`01-follow-camera/rendered_finish_runs.jsonl` (header comments too), run `tools/dev/godot --headless -s
res://development/autonomy/evidence/01-placeholder-racer-rig/compare_finish_logs.gd`, record as 4.7.
NOT DONE (do next, in this order):
1. `docs/KNOWN_ISSUES.md`: move the KI-014 row (section B, "Asset pipeline not exercised") to section E as
   resolved (evidence RIG 3.3 to 3.5; remaining: LOD/shadow meshes/extracted materials unexercised; the
   `opengl3_angle` driver still not started); add to section C after KI-052: KI-053 (the editor rewrites the
   `.import` to 8 273 lines / 279 118 bytes once loop modes are set: every default of each animation
   subresource incl. 256 slices; text, stable, kept) and KI-054 (`RacerVisual extends RacerStandIn` so that
   `RaceScreen.get_racer()` keeps its type for `scripts/debug` and `tests/debug`, outside this task's scope;
   a rename/flattening needs them in scope); add an "Updated by task" paragraph after line 54; counts after:
   6 BLOCKED, 8 UNVERIFIED, 28 OPEN, 12 resolved = 54 entries.
2. `docs/TECHNICAL_PLAN.md`: A-027 verified (editor import works; evidence RIG 3.3-3.5); TR-08 settled (the
   editor path is used, no run-time load); a TD note if needed for the clip selector (check numbering first).
3. `docs/ARCHITECTURE.md` section 5 (and 2.3 "Racer visual"): RacerVisual (extends RacerStandIn),
   RacerClipSelector (pure RefCounted, rules in its header), scenes/characters/placeholder_racer.tscn, R6
   scan `state_write_findings` in tests/architecture.
4. `docs/DEVELOPMENT_STATUS.md`: task log row after `01-follow-camera`. `docs/TESTING_GUIDE.md`: section
   "Captures of the placeholder racer" with the two capture commands (test_racer_capture.gd cites it).
5. COMMANDS.md: header "State of this file" -> session 4; 4.6 ten finishes, 4.7 compare, 4.8 final
   `tools/dev/import` + FULL `tools/dev/run_tests` (NOT run since the hygiene fixes; must be < 60 s; the
   last full run was 53.2 s before test_racer_capture.gd was added, which took about 1-2 s in the filter run).
6. Return complete only after all of the above pass.

## Session 6 (Opus 5.5) progress - READ THIS FIRST
- `git status --short --untracked-files=all`: as expected (state of session 5 END STATE).
- `tools/dev/import`: exit 0, clean, nothing re-imported (only first_scan_filesystem + loading_editor_layout).
- FULL `tools/dev/run_tests`: exit 0, 74 suites, 639 tests, 0 failed, run_msec=53622
  (since_engine_start 53809); saved verbatim as `full_tests_session6_final.log`. Includes the edited
  race-screen test (11 tests passed).
- DONE TESTING_GUIDE: "Updated by" paragraph (after the 01-follow-camera one), section 1 note (74/639,
  53622 ms, cites "RIG section 6.2"), 9.1 row tests/architecture 3, 29, 9.5 bullet R6, 10.2 rule 4 run
  of this task (cites "RIG sections 5.2 and 5.3").
- DONE DEVELOPMENT_STATUS: paragraph "Since the sixth row below" + task log row (after 01-follow-camera).
- Checked this session: no `*.blend*` file (Glob); `wc -c`: .gdignore 0, .glb 159480, .import 279118;
  `sha256sum` .glb = 6d55a5f7...acc9 (same as generator). `grep` with `{0,90}` via Bash was DENIED: use Grep.
- DONE COMMANDS.md: header (end of session 6, task finished), 4.6 (first ten-race try, no evidence),
  section 5 (5.1-5.4), section 6 (6.1 import verbatim, 6.2 full run, 6.3 wc/sha256/no .blend, 6.4 git
  status, 6.5 acceptance criteria -> sections). Re-opened r14 1280x720: matches CAPTURES.md, label ok.
- `git status --short --untracked-files=all` (6.4): only expected files.
- TASK COMPLETE (session 6). Nothing left to do in scope. Possible follow-up (not in scope): rename or
  flatten RacerVisual/RacerStandIn with scripts/debug + tests/debug in scope (KI-054).

## Session 5 (Opus 5.5) progress
- Found: `rendered_finish_runs.jsonl` of session 4 had only 5 lines (run killed with the session).
- `tools/dev/import`: exit 0, clean, nothing re-imported. FULL `tools/dev/run_tests`: exit 0, 74 suites,
  639 tests, 0 failed, run_msec=53890 (< 60 s); saved verbatim as `full_tests_session5_first.log`.
- STARTED (background id b6kg9b9lq): the ten rendered finishes (same command as below, overwrites the
  jsonl). Next: documents meanwhile (no engine command), then compare script, final import + tests,
  COMMANDS.md section 5.
- DONE (docs): KNOWN_ISSUES (update paragraph; KI-014 removed from B -> must still be ADDED to section E;
  KI-055 added end of B; KI-053, KI-054 added end of C). Count 6/9/28/12 = 55.
- DONE (test, NOT YET RUN): `tests/app/test_race_screen.gd` test_the_racer_and_the_camera_... now checks
  `get_racer_visual() == get_racer()`, model shown, variant == slot, clip run.

## Session 5 END STATE (wrap-up at context 75 %, status partial) - READ THIS FIRST
DONE and stored as evidence in session 5 (all real outputs, files in the evidence folder):
- `full_tests_session5_first.log`: FULL `tools/dev/run_tests` exit 0, 74 suites, 639 tests, 0 failed,
  run_msec=53890 (BEFORE the race-screen test edit and the docs; `tools/dev/import` before it: exit 0, clean,
  nothing re-imported - write that into COMMANDS.md 5.1 from this note).
- `rendered_finish_console.log` + `rendered_finish_runs.jsonl` (10 lines): exit 0, `RACE_RUNS_SUMMARY
  races=10 clean=10 not_clean=0 ... nodes_first=131 nodes_most=131 node_growth=0 max_ticks_in_frame=2
  dropped_ticks=0`; every race finish_tick 3794, fraction 0.537312303970785; first race max 2 ticks/frame
  ending at tick 2 (KI-043 pattern), races 2-10 max 1.
- `compare_finish_logs.gd` (copy; RENDERED = this task, EARLIER = 01-follow-camera) + `compare_finish_logs.log`:
  exit 0, `COMPARE_RESULT lines=10 equal_lines=10 problems=0 node_counts=[131] earlier_node_counts=[124]`
  (7 more nodes than before: the model).
- Docs written: KNOWN_ISSUES (complete: KI-014 to E, KI-053, KI-054, KI-055, counts 6/9/28/12 = 55);
  TECHNICAL_PLAN (complete: A-027 note, A-050, TD-039, TR-08 note); ARCHITECTURE (complete incl. section 5
  rows Racer visual + Capture fixtures, new 4.20); TESTING_GUIDE (section 12 + label notes + 10.4 rows).
NOT DONE (next session, in this order):
1. `tools/dev/import`, then FULL `tools/dev/run_tests` (first run since the edit of
   `tests/app/test_race_screen.gd` - 4 new checks in test_the_racer_and_the_camera_are_drawn_between_the_last_two_ticks;
   if it fails, fix the check, not the code, unless the code is wrong). Check < 60 s; save as
   `full_tests_session5_final.log` (or session 6).
2. TESTING_GUIDE: "_Updated by task `01-placeholder-racer-rig`..._" paragraph after the 01-follow-camera
   paragraph (line ~32: sections 1 note, 10.3, 10.4 rows racers/capture, 11.3, new 12); note under the table
   of section 1 with the final suites/tests/run_msec (pattern lines 82-88).
3. DEVELOPMENT_STATUS: paragraph "Since the sixth row below..." after line 235 (KNOWN_ISSUES 55 entries:
   6 BLOCKED, 9 UNVERIFIED, 28 OPEN, 12 resolved; test count/time) + task log row after `01-follow-camera`
   (columns: Task id | Date | What now exists | Exact verification commands | Result | Evidence path |
   Unverified items; pattern of the 01-follow-camera row).
4. COMMANDS.md: header "State of this file" -> session 5; new section 5 (5.1 import + first full run;
   5.2 rendered ten finishes = rendered_finish_console.log; 5.3 compare = compare_finish_logs.log; 5.4 the
   race-screen test edit; 5.5 final import + full run; 5.6 `git status --short --untracked-files=all`).
5. Return complete if all pass.

## Session 5 CHECKPOINT (context 65 %) - superseded by the END STATE above
DONE on disk (session 5):
- KNOWN_ISSUES: update paragraph; KI-014 moved to section E; KI-055 (end of B); KI-053, KI-054 (end of C).
- TECHNICAL_PLAN: A-027 "Superseded by A-050"; A-050 row; TD-039 entry (before section 3); TR-08 note.
- ARCHITECTURE: header, status, 1.1 rows (scenes/assets/asset_sources), 1.3 rows, 2.3 intro + TD-039,
  2.4 paragraph, 3.3 R6 bullet + review line, 4.18 RacerStandIn note, NEW 4.20. NOT YET: section 5 (intro
  "State on" line + its sixth task; rows "Racer visual", "Capture fixtures", maybe "Application shell").
- TESTING_GUIDE: NEW section 12 (12.1-12.4); labels notes in 10.3/11.3; 10.4 rows racers + capture.
  NOT YET: top "_Updated by task 01-placeholder-racer-rig..._" paragraph after line 32; note under the
  table of section 1 with the final count/time (from the final run); 10.4 row tests/app count (5, 46 stays:
  one test was extended, none added).
- Rendered ten finishes (b6kg9b9lq): 9 of 10 lines seen clean in the task output file
  `C:\Users\Sean\AppData\Local\Temp\claude\...\tasks\b6kg9b9lq.output`; all finish_tick 3794, fraction
  0.537312303970785, hashes_equal true, nodes 131/131, engine_errors 0.
NEXT ACTIONS (in order):
1. When b6kg9b9lq ends: check `rendered_finish_runs.jsonl` has 10 lines; save the console output as
   `rendered_finish_console.log` (Write) with the exit code.
2. Copy `development/autonomy/evidence/01-follow-camera/compare_finish_logs.gd` to this evidence folder
   (RENDERED = this task's jsonl, EARLIER = 01-follow-camera/rendered_finish_runs.jsonl), run
   `tools/dev/godot --headless -s res://development/autonomy/evidence/01-placeholder-racer-rig/compare_finish_logs.gd`.
3. ARCHITECTURE section 5 rows; DEVELOPMENT_STATUS task log row after `01-follow-camera`.
4. `tools/dev/import`, then FULL `tools/dev/run_tests` (< 60 s), save log; TESTING_GUIDE count note.
5. COMMANDS.md section 5 (session 5: import, first full run 53890 ms, rendered run, compare, final runs,
   git status); header "State of this file" -> session 5, task complete.
6. Return complete.

## Exact next action (session 4, after the 66 % checkpoint; superseded by the END STATE above)
1. (done) CAPTURES.md.
2. Write COMMANDS.md section 4 (import, full run 53174 ms with 1 hygiene failure, fixes, filtered runs,
   capture runs; logs are `racer_capture_<size>.log` in the evidence folder).
3. Ten rendered finishes in the BACKGROUND (run_in_background, ~11 min): `tools/dev/capture
   res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10
   --out=res://development/autonomy/evidence/01-placeholder-racer-rig/rendered_finish_runs.jsonl`; no other
   engine command meanwhile. Then copy `01-follow-camera/compare_finish_logs.gd` to this evidence folder with
   RENDERED = this task's log, EARLIER = `01-follow-camera/rendered_finish_runs.jsonl` (RUN_DEPENDENT keeps
   nodes_at_start/end: the rigged racer adds nodes), run it with `tools/dev/godot --headless -s <path>`.
4. Documents (old list below), then full `tools/dev/import` + `tools/dev/run_tests` (< 60 s).

## Older plan (sessions 3/4)

## Exact next action (session 4)
1. `tools/dev/import`, then the full `tools/dev/run_tests`; check TESTS_DURATION < 60 000 ms; write both
   outputs plus the filtered runs above into COMMANDS.md section 4 (session 4).
2. Capture fixture: `scripts/capture/racer_capture.gd` + `scenes/capture/racer_capture.tscn` (copy the pattern
   of `scripts/capture/race_capture.gd`: `_save_capture`, label layer, headless = skipped): r01 front, r02 side,
   r03 rear of the model (own Camera3D + light, model posed `idle` at a fixed time), r04 to r12 one key pose
   per clip (`RacerVisual.pose` with hand-made states or `AnimationPlayer.seek`), r13 the four variants side by
   side, r14 rear view in the race (shell + race screen, like race_capture); label "TEMPORARY ASSET" on every
   picture; `--out-dir`, `--resolution` via tools/dev/capture `--resolution 1920x1080` and `1280x720`.
   `tests/capture/test_racer_capture.gd` (headless run: plan and checks, no image).
3. Rendered: captures at both sizes (`tools/dev/capture res://scenes/capture/racer_capture.tscn --resolution
   1920x1080 -- --out-dir=res://development/autonomy/evidence/01-placeholder-racer-rig/captures`), open every
   PNG with Read and describe it in CAPTURES.md (fields of VISUAL_REFERENCE_MAP 4.6); the ten rendered finishes
   (command in "Facts kept") + a copy of `development/autonomy/evidence/01-follow-camera/compare_finish_logs.gd`.
4. Documents (design item 6). ASSET_LICENSES section 2.5 cites "RIG sections 2.1 to 2.3": change to 3.1/3.2
   and add a row or note for `scenes/characters/placeholder_racer.tscn` + the `.import` file (rule 8: no row).
   KNOWN_ISSUES: KI-014 closed (section E), KI-053 `.import` 279 118 bytes / 8 273 lines, KI-054
   `RacerVisual extends RacerStandIn` (rename needs scripts/debug + tests/debug in scope) — check the last KI
   number first. Propose follow-up task for the rename.
