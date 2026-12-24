# Handover: 01-follow-camera

## Goal
Replace the chase camera of the race screen by the follow camera of MASTER 6 and prove V1 to V7 of
`docs/plans/PHASE_01.md` section 4.3 (a builder may not change them). Acceptance criteria: the task prompt.

## Session 7 END STATE (2026-12-24): status `complete` returned
**Read this block first; it overrides every block below.**
- Every acceptance criterion is met as far as the worker's tools allow; nothing is left to do or to run.
- Final checks (COMMANDS.md section 13): `tools/dev/import` exit 0 without an error line;
  `tools/dev/run_tests` exit 0, `TESTS_SUMMARY suites=71 tests=621 failed=0`, `run_msec=52622`; the ten
  rendered finishes exit 0 and `compare_finish_logs.gd` exit 0 with `COMPARE_RESULT lines=10
  equal_lines=10 problems=0` (tick, fraction, hashes equal to the headless log and to the rendered log
  of task 01-playable-race-loop).
- Documents written after that test run (no test reads them): TESTING_GUIDE (note under the table of
  section 1, row `tests/app` 5/46, rule 4 of 10.2), KNOWN_ISSUES (one sentence in KI-043 + header note),
  DEVELOPMENT_STATUS (paragraph + row `01-follow-camera`). All three items of "EXACT NEXT ACTION" below
  are done.
- Handed to the supervisor in `delete_files`: `scripts/camera/chase_camera.gd`,
  `scripts/camera/chase_camera.gd.uid`, `tests/camera/test_chase_camera.gd`,
  `tests/camera/test_chase_camera.gd.uid` (nothing uses `ChaseCamera`; after the deletion the run has
  70 suites and 617 tests, and `tools/dev/import` must run before the tests).
- Reported as not seen / not verified: the `RACE_RUNS_SUMMARY` line of the background run; how the
  camera feels to a person; an exported build; whether the refused path `C:/run.log` (session 5) left a
  file (listing `C:/` was denied; the engine said "Can't open file").
- If the supervisor's checks fail and a session 8 starts: read COMMANDS.md sections 13 and 14 first.

## Session 7 (2026-12-24): running notes (older than the block above)
- Found at the start of session 7 (session 6 ended without an end state, probably the usage limit):
  - CAPTURES.md is **complete** (all 26 files opened; findings entered). Do not open captures again.
  - `docs/KNOWN_ISSUES.md` has KI-047 to KI-052 (header note line 48, rows in section C). Done.
  - `rendered_finish_runs.jsonl` held 3 of 10 lines: the session 6 run was cut off again. **No evidence.**
  - NOT done: COMMANDS.md sections 12+ (session 6 and 7), `docs/ARCHITECTURE.md`,
    `docs/TESTING_GUIDE.md`, `docs/DEVELOPMENT_STATUS.md`, final import + whole run_tests, comparison of
    the finish logs.
- Order of work in session 7: (1) `tools/dev/import`; (2) start the ten-finish run in the background
  (about 11 minutes: ten races of 63.25 s do not fit the 10 minute limit of a foreground command) and
  run NO engine command beside it; (3) documents while it runs; (4) compare the finish logs
  (`development/autonomy/evidence/01-playable-race-loop/compare_finish_logs.gd`, read its head);
  (5) import + whole run_tests into COMMANDS.md; (6) final output with `delete_files`.
- Session 7 progress: `tools/dev/import` exit 0, no error line (first command). Then the ten-finish run
  was **started in the background** (same command as in the session 6 block; the file is rewritten from
  line 1). Until "FINISH RUN DONE" stands in this block with its exit code, the file is no evidence
  and the run must be started again, alone. No engine command while it runs.
- **FINISH RUN DONE (session 7): the background command completed with exit code 0** (completion notice
  of the harness; its console output lies in a file outside the repository and was NOT read: the ten
  `RACE_RUN` lines are the ten lines of the file, the `RACE_RUNS_SUMMARY` line was not seen).
  `rendered_finish_runs.jsonl` holds ten lines and IS evidence now. Then
  `tools/dev/godot --headless -s res://development/autonomy/evidence/01-follow-camera/compare_finish_logs.gd`
  exit 0: `COMPARE_RESULT lines=10 equal_lines=10 problems=0 node_counts=[124] earlier_node_counts=[111]
  most_ticks_in_one_frame=3 earlier_most_ticks_in_one_frame=2`; every line `headless_keys=22
  unequal_keys=0 text_prefix_equal=true earlier_keys_compared=29 unequal_to_earlier=0 finish_tick=3794
  clean=true dropped_ticks=0 nodes=124/124`; frames per race 10427 to 10436; race 1 had one frame of 3
  ticks (first such frame ended at tick 9 of the countdown: KI-043), races 2 to 10 at most 1.
  **Do not run the ten-finish command again.**
- **FINAL CHECKS DONE (session 7), after the last edit that a test reads:** `tools/dev/import` exit 0,
  no error line; `tools/dev/run_tests` exit 0, `TESTS_SUMMARY suites=71 tests=621 failed=0`,
  `run_msec=52622` (alone; limit 60 s), only the two deliberate "probe error" `ERROR:` blocks. Per
  folder: app 5 suites 46 tests, camera 4/30 (3/26 without the chase camera suite), capture 2/4, data
  5/38, environment 1/8. COMMANDS.md sections 12, 13.1 to 13.5 and 14 are WRITTEN (complete).
- **EXACT STATE at the supervisor's checkpoint (context 66 %, session 7):** every engine command of the
  task is run and recorded; nothing is left to run. All code, tests, captures, CAPTURES.md, COMMANDS.md
  (sections 1 to 14), TD-038, KNOWN_ISSUES (KI-047 to KI-052), ARCHITECTURE and TESTING_GUIDE section 11
  + its header note + rows of 9.1/10.4 + the note under the table of section 1 (71 suites, 621 tests,
  52.6 s) are DONE.
- **EXACT NEXT ACTION (only documents that no test reads; do them in this order, then finish):**
  1. `docs/TESTING_GUIDE.md` section 10.4: row `tests/app` "5, 45" -> "5, 46" (this task added
     `test_the_camera_runs_on_the_interval_that_the_owner_of_the_driver_hands_over` to
     `test_race_screen.gd`). Section 10.2 rule 4: append one sentence on the run of this task (ten clean
     races, same tick/fraction/hashes, 124 nodes, 10427 to 10436 frames, at most 3 ticks in one frame in
     race 1 ending at tick 9, no dropped tick; FC sections 13.2 and 13.3).
  2. `docs/KNOWN_ISSUES.md`: KI-043 (line 121) gains one sentence with those numbers; the header note of
     this task (line 48 to 53) says "No other entry was changed": change it to name KI-043.
  3. `docs/DEVELOPMENT_STATUS.md`: a paragraph after the one that ends "takes about 51 s of its 60 s."
     and one row after the row `01-playable-race-loop` (its last cell ends "The task has not been
     reviewed independently yet |", then an empty line and "## Where to look"). Never Read those rows.
  4. Final structured output: status complete, `delete_files` = `scripts/camera/chase_camera.gd`,
     `scripts/camera/chase_camera.gd.uid`, `tests/camera/test_chase_camera.gd`,
     `tests/camera/test_chase_camera.gd.uid`; report that the `RACE_RUNS_SUMMARY` line was not seen and
     the `C:/run.log` note of session 5.
  If a session ends before item 4: the task is complete except for the items above that are not ticked
  here; no command has to be repeated.
- `docs/ARCHITECTURE.md` is **DONE** (header note, 1.1, 1.3 rows `resources/camera` and capture scenes,
  2.3 note + row, 2.4 paragraph, 4.18 rows `RaceScreen`/`ChaseCamera`, new 4.19 as tables, section 5
  intro + rows Camera, Environment, Capture fixtures, Application shell). It says that the ten rendered
  finishes keep tick, fraction and hashes (rows Camera of section 5, end of 4.19) and cites
  `docs/TESTING_GUIDE.md` section 11.3: **correct both if the run or the guide turns out otherwise.**
- `docs/TESTING_GUIDE.md`: DONE are the header note, 9.1 row `tests/data`, 10.4 rows `tests/camera`,
  `tests/environment`, `tests/capture`, and the new section 11 (11.1 commands, 11.2 suites, 11.3
  "Captures of the follow camera", 11.4 limits). It cites **FC section 13** = COMMANDS.md section 13
  (session 7: ten finishes, comparison, final import and tests): keep that number. STILL OPEN in the
  guide: the note under the table of section 1 (final count and time of the default run) and the last
  sentence of rule 4 in section 10.2 (the ten-finish run of this task) - both need the final runs.
- Written in session 7 while the run went on: `development/autonomy/evidence/01-follow-camera/
  compare_finish_logs.gd` (compares the new log with the headless log of 01-race-simulation AND with the
  rendered log of 01-playable-race-loop; run it with `tools/dev/godot --headless -s res://development/
  autonomy/evidence/01-follow-camera/compare_finish_logs.gd`; **not run yet**); COMMANDS.md section 12
  (session 6) and 13.1 (first import of session 7); TD-038 gained one sentence on KI-051/KI-052 and the
  link "KI-047 to KI-052". Still to write in COMMANDS.md: 13.2 (the run), 13.3 (comparison), 13.4
  (final import), 13.5 (whole run_tests), section 14 (what was not run), and its head line (line 3 says
  "sessions 1 to 4 ... task not finished").
- Then `docs/DEVELOPMENT_STATUS.md` (a paragraph before the Phase 01 table and one row appended after
  the row `01-playable-race-loop`, whose last cell ends "The task has not been reviewed independently
  yet |"; the rows are huge: never Read them, use Grep -o), then COMMANDS.md sections 12 (session 6)
  and 13 (session 7).

## Session 6 (2026-12-24): running notes (older than the block above)
**Where it speaks it overrides the session 5 block below.**
- Start of session 6: the old `rendered_finish_runs.jsonl` held 7 lines and did not grow (the old
  process is gone). The ten-finish run was started again in the background, alone
  (`tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10
  --out=res://development/autonomy/evidence/01-follow-camera/rendered_finish_runs.jsonl`). **Until its
  result (ten `RACE_RUN` lines + `RACE_RUNS_SUMMARY`, exit code) is written below, the file is no
  evidence.** No engine command may run beside it.
- Order of work in session 6: (1) open the 8 files at 1920x1080 and finish CAPTURES.md; (2) documents
  (KNOWN_ISSUES, ARCHITECTURE, TESTING_GUIDE, DEVELOPMENT_STATUS); (3) compare the finish logs;
  (4) import + whole run_tests into COMMANDS.md sections 12+; (5) final output with `delete_files`.

## Session 5 END STATE (2026-12-24): status `partial` returned at the supervisor's wrap-up (context 76 %)
- Green on disk: whole `tools/dev/run_tests` exit 0, `suites=71 tests=621 failed=0 run_msec=53314`
  (measured while a rendered run was still running beside it, so an upper estimate; limit 60 s).
  No `tools/dev/import` after the last small edits of the fixture (no new file, no class name).
- Done in session 5: the capture fixture (`scripts/capture/camera_capture.gd`,
  `scenes/capture/camera_capture.tscn`), its test (`tests/capture/test_camera_capture.gd`, 2 tests),
  the final captures at both sizes (13 files each: 10 shots k01 to k09 and k12, sheets k10 and k11,
  `comparisons/cmp_k01_17-live-race_<size>.png`; both runs `saved=13 of=13 failed_checks=0`; logs
  `camera_capture_1920x1080.log` and `camera_capture_1280x720.log` with the 34 frame lines each),
  **CAPTURES.md (written, marked incomplete)** and COMMANDS.md sections 10 and 11.
- **Still open, in this order:**
  1. Open the 8 final files at 1920x1080 that were not opened (k06, k07, k08, k09, k12, both `_sheet`
     files, the comparison), then change their "Opened" cells and the state line at the head of
     CAPTURES.md. All 13 files at 1280x720 and k01 to k05 at 1920x1080 are done; do not open them again.
  2. The rendered ten-finish run was started in the background in session 5 and was NOT finished (2 of
     10 lines) when the session ended; the worker could not stop it. **`rendered_finish_runs.jsonl` in
     the evidence folder is no evidence. Run the command again, alone, with nothing beside it** (about
     eleven minutes; first make sure no Godot window of the old run is still open):
     `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race
     --script-runs=10 --out=res://development/autonomy/evidence/01-follow-camera/rendered_finish_runs.jsonl`
     and compare finish tick, fraction and hashes of its ten lines with
     `development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl` (that folder has
     a `compare_finish_logs.gd`; read its head for the usage). Record it as COMMANDS.md section 12.
  3. Documents (none written yet): `docs/ARCHITECTURE.md` (header note, 1.1 `resources` gains `camera`,
     2.3 note, 2.4 text, 4.18 row `ChaseCamera`, new 4.19 as a TABLE of the camera classes (never a
     gdscript block), section 5 rows Camera, Environment, Capture fixtures, Application shell);
     `docs/TESTING_GUIDE.md` (rows `tests/camera` 3 suites once the chase camera suite is deleted,
     `tests/capture` 2 suites, `tests/data`, `tests/environment` 8 tests; a section "Captures of the
     follow camera" with the two capture commands and `--log`: `tests/capture/test_camera_capture.gd`
     cites that heading); `docs/DEVELOPMENT_STATUS.md` (Phase 01 task log row);
     `docs/KNOWN_ISSUES.md`: KI-047 to KI-050 as TD-038 names them (check that KI-046 is still the last
     entry) plus two new entries from CAPTURES.md "Findings" 1 and 2 (the overhead sign box hides the
     racer during a slide; the scheduled blocker passes under the camera in the major recovery).
     CAPTURES.md ends with a sentence that these are "not done yet": remove it when they are entered.
  4. `tools/dev/import`, whole `tools/dev/run_tests` (alone: expect about 52.5 s) into COMMANDS.md;
     correct the sentence in the introduction of COMMANDS.md section 10 about "the last import" if a
     final import is then quoted; final structured output with `delete_files`:
     `scripts/camera/chase_camera.gd`, `scripts/camera/chase_camera.gd.uid`,
     `tests/camera/test_chase_camera.gd`, `tests/camera/test_chase_camera.gd.uid`.
- To report in the final output: a first version of `--log` tried to open the refused path
  `C:/run.log` during a test run; the engine said "Can't open file"; listing `C:/` to confirm was denied.
- Do not spend context on: re-deriving the capture design, re-opening the 18 files already recorded,
  reading `stable_view_report.txt` or the two capture logs in full (Grep single ids instead).

## Session 5 (2026-12-24): notes written during the session (older than the block above)
- Written and green: `scripts/capture/camera_capture.gd`, `scenes/capture/camera_capture.tscn`,
  `tests/capture/test_camera_capture.gd` (2 tests; `--filter=tests/capture/test_camera_capture` ->
  `tests=2 failed=0 run_msec=3731`, about 1.0 s above the fixed overhead; hygiene 7 of 7).
  Shots k01 running (tick 240), k02 jump apex (396), k03 slide (695), k04 lane change (1056), k05 minor
  (recovery_minor 403), k06 major (recovery_major 2256), k07 last frame before the fall ends
  (recovery_fall 1686), k08 respawn (1688, the one cut), k09 jump apex reduced motion (396), sheets k10
  jump (377 + 6k, 12 frames) and k11 lane change (1051 + 4k, 12 frames), comparison `cmp_k01_...`.
  Fact: the screen draws a put-back racer at its new place at once, so the frame with the tick pair
  (1687, 1688) already shows tick 1688 and is the cut frame.
- Commands: `tools/dev/capture res://scenes/capture/camera_capture.tscn --resolution 1920x1080 --
  --out-dir=res://development/autonomy/evidence/01-follow-camera/captures
  --cmp-dir=res://development/autonomy/evidence/01-follow-camera/comparisons
  --commit=a162213+uncommitted
  --log=res://development/autonomy/evidence/01-follow-camera/camera_capture_1920x1080.log`, then the
  same with 1280x720 (and `..._1280x720.log`). With `--log` the 33 frame lines go to the file only.
- **STATE AT THE 65 % CONTEXT CHECKPOINT (session 5), newest first; this paragraph overrides the older
  checkpoint text below it:**
  - Fixture final: 10 single shots (k01 to k09 and **k12 recovery-major-hit, recovery_major tick 2221**),
    2 sheets (k10, k11), 1 comparison = 13 files per size; report line `shots=10 sheets=2 comparisons=1
    frames=34 saved=13 of=13`. `--log=<res path>` writes every line to a file and keeps the 34 frame
    lines off the console; a refused `--log` path is never opened (bug found by the test and fixed: the
    first version tried to open `C:/run.log`; the engine said "Can't open file", so nothing was written,
    but listing `C:/` to confirm was denied by the permission rules: say so in the final report).
    Comparison layout 1920x1350 (label strips above the panels, `CMP_MARKS_LABEL_PX` 100). Label font 24
    (at 28 the label of k09 was cut off at the right edge).
  - Tests after the last test-relevant edit: `--filter=tests/capture` 4 of 4 (`run_msec=4665`),
    `--filter=tests/hygiene` 7 of 7. The label font change (28 -> 24, `_add_label`) came after them: it
    touches no test, but run `--filter=tests/capture` and `tests/hygiene` once more.
  - Rendered runs: **1280x720 is final** (run after the font change: `saved=13 of=13 failed_checks=0`,
    log `camera_capture_1280x720.log`). **1920x1080 must be run once more** (its files on disk still have
    the 28 px label and the comparison with the clipped third label line).
  - Opened and judged so far (earlier renders, same content except label size): k01 racer at the lower
    centre, horizon 26.9 %, hazards far ahead small; k02 racer above the orange low barricade, in frame;
    k03 **the blue overhead sign box stands between camera and racer and hides the racer's upper part
    and the centre of the view ahead** (inherent: camera 4.45 m up, sign 1 to 3 m; record as a known
    issue for the hazard art, not a V1-V7 failure); k04 racer left of centre passing a red blocker, gate
    ahead; k05 racer at an orange barricade at rest pose; k12 racer against the magenta scheduled
    blocker, fully visible; k06 **the scheduled blocker has moved back under the camera and hides all
    but the top of the racer** (greybox schedule artefact: it travels along the route through the
    waiting racer; record as a known issue); k07 racer over the dark gap, 4 cm sunk; k08 racer back at
    the anchor, gap about 8 m ahead, camera at rest pose (the one cut); k09 like k02 with the racer
    higher in the picture (y 0.407..0.617 against 0.442..0.650); sheets k10 and k11 readable with
    captions; comparison: reference athlete 13 % x 41 % of the frame and horizon 40 %, in-engine racer
    3.8 % x 20.1 % and horizon 26.9 %: the reference framing is closer and flatter than the ranges of
    MASTER 6 allow (KI-049). The four pack values stay.
  - **Every final file must still be opened once (26 files) before CAPTURES.md is written.**
  - Exact next action: (1) `tools/dev/capture ... --resolution 1920x1080 ... --log=...1920x1080.log`
    (command above); (2) start the rendered ten-finish run (docs/TESTING_GUIDE.md 10.2) and, while it
    runs, open the 26 files and write CAPTURES.md (fields of VISUAL_REFERENCE_MAP 4.6) and COMMANDS.md
    sections 10+ (session 5 commands; nothing of session 5 is recorded yet); (3) compare the finish log
    with `development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`; (4) documents:
    ARCHITECTURE (header note, 1.1, 2.3, 2.4, new 4.19 table, section 5 rows), TESTING_GUIDE (rows
    `tests/camera`, `tests/capture` now 2 suites, `tests/data`, `tests/environment`; the capture
    commands), DEVELOPMENT_STATUS task log row, KNOWN_ISSUES KI-047 to KI-050 plus two new ones (overhead
    sign and scheduled blocker hide the racer); (5) whole `tools/dev/import` and `tools/dev/run_tests`
    (expected about 52.5 s) into COMMANDS.md; (6) final output with `delete_files` (four chase camera
    files).
- Older checkpoint state (session 5): the first rendered run at 1920x1080 (without
  `--log`) saved 12 of 12 files with `failed_checks=0` (desktop unlocked, D3D12, RTX 3080 Ti). Opened so
  far: k01 (racer lower centre x 0.481..0.519, y 0.563..0.764, horizon 0.269, labelled greybox), both
  sheets k10 and k11 (readable, captions per cell), and the comparison. The comparison had overlapping
  labels and a cut-off footer, so its layout was changed AFTER that run (label strips above the panels,
  1920x1338) and `--log` was added. **These two edits are NOT yet imported or run**: the files in
  `captures/` and `comparisons/` at 1920x1080 are from before the edits and must be made again.
  Judgement on the captures so far: the four pack values stay (7.2 m, 4.5 m, FOV 62, pitch 15.5).
- Not yet recorded in COMMANDS.md: everything of session 5 (import x3 exit 0; the headless fixture run
  with 2 failed checks at k07/k08 that led to `offset`/`cut` counting; `--filter=tests/capture/
  test_camera_capture` 2 of 2 `run_msec=3731`; `--filter=tests/hygiene` 7 of 7 `run_msec=3682`; the
  first rendered run).
- Exact next action: `tools/dev/import`; `tools/dev/run_tests -- --filter=tests/capture` (add a refusal
  check for `--log=C:/x.log` to `tests/capture/test_camera_capture.gd` first) and `--filter=tests/hygiene`;
  the two capture commands above; open all 24 files; write CAPTURES.md; then the rendered ten-finish run
  (TESTING_GUIDE 10.2) while writing the documents (ARCHITECTURE, TESTING_GUIDE, DEVELOPMENT_STATUS,
  KNOWN_ISSUES KI-047 to KI-050), COMMANDS.md sections 10+, whole import + run_tests, final output with
  `delete_files` (the four chase camera files).

## Session 4 (2026-12-24): status `partial` returned at the supervisor's wrap-up (context 76 %)
**State on disk: whole `tools/dev/run_tests` exit 0, `suites=70 tests=619 failed=0 run_msec=51488`
(8.5 s left under the 60 s limit; the three new suites cost about 0.45 s together). `tools/dev/import`
exit 0 without an error line as the last command of the session, after that run; no script changed
between the two.** COMMANDS.md sections 8 and 9 hold every command of the session.

Done in session 4, all green: V1 (`test_follow_camera_model.gd`, `tests/data/test_camera_defaults.gd`),
V6 (`test_camera_avoidance.gd`: passed in its first run; Jolt sees new static bodies after two
`physics_frame`s, `cast_motion` gives exactly 1.0 for a free line, the share at the overhead fixture is
about 0.53 and at the lane wall about 0.6), V7 from every pose, gate colliders in `CourseVisuals` with
their test, and **TD-038 in `docs/TECHNICAL_PLAN.md`** (complete; it names KI-047 to KI-050, which do NOT
exist yet in `docs/KNOWN_ISSUES.md`: KI-047 V2/V7 measured at 16:9, a narrower window shows less to the
sides; KI-048 the pull-in of the avoidance is a step; KI-049 the framing of `17_live_race.png` is not
reachable inside the ranges of MASTER 6; KI-050 the major hit of the greybox course never moves the racer
sideways, the cut at a safe placement is measured on the second course of the kit. The last existing
entry is KI-046: check the number before writing). TD-038 also cites `docs/ARCHITECTURE.md` section 4.19,
which is not written yet, and CAPTURES.md, which does not exist yet.

**The files of session 4 (all ran green):**
- `tests/camera/test_follow_camera_model.gd` (new, 10 tests: V1 ranges on data file and script defaults,
  rest pose, cut rules of `advance` and `follow_states`, a frame that crosses a tick = two frames, frame
  without time, reduced motion, V7 for all 70 proxies from the 4 corner poses at 2 m and 27 m ahead,
  `DampedSpring` closed form, `ViewProjection` against `FollowCamera.unproject_position` in a
  `SubViewport` of 1920x1080, `place_bounds`/`edge_margins`/`horizon_y`).
- `tests/camera/test_camera_avoidance.gd` (new, 6 tests, V6: three `StaticBody3D` boxes on layer 2 (wall
  flush with the track edge s 10..30; wall in lane 3 s 50..65 lateral 1.1..3.3; overhead s 105..109
  underside 3.4 m), racer in lane 4 from s 0 to 150 at 12 and 18 m/s with the four sequences; per frame
  box distance >= 0.2 m and a Jolt `intersect_shape` sphere of 0.2 m finds nothing; control with
  `avoidance_enabled = false`; direct `FollowCameraAvoidance.resolve` test; near plane inside the free
  sphere; camera outside the tree; the real race screen: `intersect_point` finds the gate beam collider,
  share 1.0 under the first gate, below 0.95 with a config duplicate at beam height). It awaits two
  `physics_frame`s after building bodies.
- `tests/data/test_camera_defaults.gd` (new, 7 tests): the 14 values against MASTER 6 (ranges) and the
  rows of TD-038; a change of a value changes the script default, the `.tres`, this table and TD-038.
- `scripts/environment/course_visuals.gd`: one `StaticBody3D` `TierAColliders` (`COLLIDER_LAYERS` 2, mask
  0) with a `BoxShape3D` per gate post and beam (`_add_box(..., solid = true)`), `collider_body()`,
  `collider_boxes()`. Hazards get none on purpose. `tests/environment/test_course_visuals.gd` gained
  `test_the_gates_have_colliders_for_the_camera_and_the_hazards_have_none` (+ two path constants).

**Not started:** the capture fixture (`scenes/capture/camera_capture.tscn`, `scripts/capture/
camera_capture.gd`, `tests/capture/test_camera_capture.gd`), all captures, the two contact sheets, the
comparison, the rendered ten-finish run, CAPTURES.md, and every document except TD-038: ARCHITECTURE
(header note, 1.1, 2.3, 2.4, new 4.19 as a table, section 5 rows), TESTING_GUIDE (row `tests/camera`: 3
suites after the chase camera suite is deleted, `tests/data`, `tests/environment` 8 tests, the capture
commands), DEVELOPMENT_STATUS (Phase 01 task log row), KNOWN_ISSUES (KI-047 to KI-050). Design decisions
of session 4 for the fixture are under "Design for what is left" items 5a to 5d below.

## State at the end of session 3 (2026-12-24): status `partial` returned at the supervisor's wrap-up
HEAD `a162213`; nothing committed. The race screen uses the follow camera (session 2). **Session 3 wrote
`tests/camera/test_stable_view.gd` (9 tests: recordings, frame sequences, V2, V3, V4, V5 twice, V7,
reduced motion) and extended `tests/camera/camera_kit.gd` with the measurements: V2 to V5, V7 and
reduced motion hold on the model with the unchanged values at 12 and 18 m/s with all four frame
sequences (9 of 9 green). Every command of the session is in COMMANDS.md sections 6 and 7. No capture,
no document, no V1/V6 suite yet.**

Last runs: `tools/dev/import` exit 0, no error line. `tools/dev/run_tests` (whole run) exit 1 with ONE
failure, `suites=67 tests=594 failed=1 run_msec=51119`: five lines of the new suite were longer than 100
columns (hygiene). They were shortened; then `--filter=tests/hygiene` (7 of 7) and `--filter=tests/camera`
(13 of 13) passed. **The whole default run was not repeated after that fix: run it first in the next
session** (expected `suites=67 tests=594 failed=0`, about 51 s: the new suite did not lengthen the run
measurably, so the 60 s limit has about 8 s left).

The first runs of the session, for the record:

**Update after the checkpoint (same session): both defects are fixed and the suite is green.**
`tools/dev/run_tests -- --filter=tests/camera/test_stable_view` -> `tests=9 failed=0`,
`run_msec=3686`. A filtered run has a fixed overhead: `--filter=tests/camera/test_chase_camera` (4
trivial tests) takes `run_msec=2731`. So the suite itself costs about 0.95 s (the report tool measures
recordings 241 ms, replays 204 ms for 16774 frames, view facts 541 ms, other facts 23 ms). **About 7.3 s
are left under the 60 s limit for the other new suites.** Do not read
`development/autonomy/evidence/01-follow-camera/stable_view_report.txt` again (170 long lines, it costs
context); its worst values over both speeds and all four sequences are:

| Criterion | Measured (worst) | Limit |
|---|---|---|
| V2 band on the ground | x 0.3632 to 0.6371, y 0.5675 to 0.7787 | x 0.35 to 0.65, y 0.55 to 0.85 |
| V2 margin in the air | 0.2040 of the height | at least 0.10 |
| V3 camera rise in a jump of 1.5000 m | 0.4329 m | at most 0.75 m |
| V3 overshoot after landing; rest 0.5 s after it | 0.0000 m; 0.0103 m | 0.05 m; settled = 0.02 m |
| V3 slide changes the camera height | 0.0596 m | 0.1 m |
| V3 overshoot after a lane change and after the sweep; rest | 0.0000 m; 0.00025 m | 0.11 m; 0.02 m |
| V4 against 1/120 s | 0.00332 m (irregular), 0.00109 m (1/165 s), 0 (1/60 s); 0 degrees | 0.05 m, 0.5 degrees |
| V5 moves, minor, major (greybox) | 0 cut frames, 0 step frames | continuous |
| V5 fall, placement | 1 step frame = the first cut frame; rest error 0.000000 m | one cut |
| V5 racer outside the viewport | 0 frames; smallest margin 0.2028 | none |
| V7 surface 10 to 80 m; hazards 2 to 27 m | margins 0.2741 and 0.1491, 0 frames outside | inside |
| Reduced motion | lift exactly 0; band y 0.5736 to 0.7466; air margin 0.2358; hazards 0.1497 | V2, V7 |

Windows now: moves 6.45 s (12 m/s) and 4.52 s (18 m/s), minor 1.5 s, fall 2.5 s, major 2.7 s,
placement 2.7 s. Marks at 12 / 18 m/s: minor at s 119.69 / 119.79, fall back to 290.0 (state 1695 /
1199), major at s 413.65 / 411.48 (the racer stands up there 72 ticks later, lateral 0), placement
course: crash at s 59.2, stands up at lateral -2.2.

New files of session 3: `tests/camera/test_stable_view.gd`, `tests/camera/stable_view_report.gd` (tool:
`tools/dev/godot --headless -s res://tests/camera/stable_view_report.gd -- --out=res://development/
autonomy/evidence/01-follow-camera/stable_view_report.txt`, prints only its four time lines), and the
report file itself. `scripts/camera/view_projection.gd` gained `place_bounds` and `edge_margins`.
COMMANDS.md section 6 holds every session 3 command with its output.

Fact found in session 3: **the major hit of the greybox course never moves the racer sideways.** Only the
scheduled blocker (proxy 202) is `major`; it moves back and forth (24 m in 2 s each way) and has moved on
when the racer stands up after 1.2 s, so `_free_lane` keeps the racer's own lane (distance 0 comes first).
A sideways placement on the greybox course would need the crash inside a window of about 4 ticks of the
4 s cycle. So the kit has a second recording, `Kit.placement_recording(speed)`: `RaceKit.load_open_course`
with one standing copy of the scheduled blocker (schedule null) in the start lane at 60 m, no press; the
racer crashes, waits, and is put into the lane beside it. Its window is `placement`. The recordings test
asserts both facts (greybox: stands up where it crashed; placement: sideways within one tick). Say this
in TD-038 and KNOWN_ISSUES.

Last full runs (COMMANDS.md section 4, session 2): `tools/dev/import` exit 0; `tools/dev/run_tests` exit
0, `suites=66 tests=585 failed=0 run_msec=51690` (51.1 s before the task: **about 8.3 s are left under
the 60 s limit**). The two `ERROR:` blocks "probe error ..." are the deliberate ones of
`tests/app/test_scripted_race_runs.gd`. Session 3 ran `tools/dev/import` once (exit 0, no error line).

### Code that exists and is used (all in the write scope)
- `scripts/camera/follow_camera_config.gd` (`FollowCameraConfig`, 14 values, `problems()`) and
  `resources/camera/follow_camera_config.tres`. Pack values: **7.2 m behind, 4.5 m above, FOV 62, pitch
  15.5**. Plan values: `lateral_follow_share` 0.7, `lateral_rate` 20, `jump_follow_share` 0.35,
  `slide_drop_m` 0.06, `vertical_rate` 10, `placement_lateral_speed_mps` 40, `focus_height_m` 1.5,
  `avoidance_radius_m` 0.3, `avoidance_release_rate` 4, `collision_mask` 2. Computed with them: feet y
  0.747, volume centre 0.663, head 0.574, horizon 0.269; V2 x at most 0.633; V7 far-lane hazard corner
  2 m ahead x 0.928, hazard bottom 2 m ahead y 0.655, track 10 m ahead y 0.488, 80 m ahead y 0.315.
  **Still to be judged on captures** (MASTER 6: "tune with in-engine screenshots").
- `scripts/camera/damped_spring.gd` (`DampedSpring`: `position`, `speed`, `target`, `snap`, `follow`).
- `scripts/camera/follow_camera_model.gd` (`FollowCameraModel extends RefCounted`): `_init(config, course)`,
  `reduced_motion`, `reset()`, `follow_states(previous, current, fraction, tick_seconds, frame_seconds)`,
  `advance(route_id, s, lateral, height, low_share, placed, frame_seconds)`, `was_cut()`, `get_transform()`,
  `get_fov()`, `get_focus_point()`, `get_route_id()`, `get_camera_s()`, `get_camera_lateral()`,
  `get_camera_height()`, `get_lift()`, `get_config()`. Rigid along the route; lateral and lift through
  springs. A frame that crossed a tick boundary is advanced in two parts (to `previous` over
  `frame_seconds - fraction * tick_seconds`, then to the interpolated state). Cut rules: the tick pair
  shows a placement (route changed, `s` lower, sideways faster than `placement_lateral_speed_mps`), or the
  same compared with the frame before (catches a placement tick that a long frame skipped), or first
  frame after `reset()`. `frame_seconds <= 0`: rigid part follows, springs stand still (a sideways move
  without time is a cut). `reduced_motion`: lift target 0 (no jump follow, no slide drop).
- `scripts/camera/view_projection.gd` (`ViewProjection`, static): `view_of`, `tan_half`, `place` (x share,
  y share from the top, depth), `place_from`, `is_inside(placed, margin_x, margin_y)`, `horizon_y`.
- `scripts/camera/follow_camera_avoidance.gd` (`FollowCameraAvoidance`): `resolve(space, focus, wanted,
  frame_seconds, cut) -> Vector3` (one `cast_motion` of a sphere from the focus point; the share drops at
  once and returns with `exp(-avoidance_release_rate * dt)`), `get_share()`, `get_free_share()`, `reset()`.
- `scripts/camera/follow_camera.gd` (`FollowCamera extends Camera3D`): `CONFIG_PATH`, `NEAR_M`, `FAR_M`,
  `avoidance_enabled`, `reduced_motion`, `configure(config, course)`, `get_config()`, `get_model()`,
  `get_avoidance()`, `reset()`, `follow_states(...)`.
- `scripts/app/app_context.gd` (`camera_config`, `reduced_motion`), `scripts/app/game_manager.gd` (loads
  `FollowCamera.CONFIG_PATH`; a config with `problems()` is `SHELL_FAILED`), `scripts/app/race_screen.gd`
  (`_camera: FollowCamera`; `refresh_view(frame_seconds: float = 0.0)`; `_process` passes `delta` only
  while `_driver.auto_advance`; `start_race` resets the camera), `scripts/capture/race_capture.gd`
  (`refresh_view(tick_seconds)` after every advance; result line from `get_camera().get_config()`; label
  no longer calls the camera a stand-in), `tests/app/test_race_screen.gd` (11 tests, green).
- `tests/camera/camera_kit.gd` (helper, **runs since session 3**): `Kit.recording(speed)` and
  `Kit.placement_recording(speed) -> Recording` (`states[i]` = motion after `i` steps, `marks` by the
  `MARK_*` names (`MARK_MAJOR_END` = first state after the crash without a recovery; there is no
  `MARK_MAJOR_PLACED` any more), `windows` by `WINDOW_*` as `Vector2i(first, last current state)`,
  `problems`, row boxes with `row_near_max` and `row_corners`, `drawn_seconds(i) = (i + 1) * tick`),
  `Kit.recording_of(speed, window)`, `Kit.is_placed_sideways(source, index)`,
  `Kit.replay(speed, window, sequence, reduced_motion) -> Replay` (`source`, `config`, `times`, `ticks`,
  `fractions`, `transforms`, `fovs`, `route_s`, `laterals`, `lifts`, `cuts`; frame 0 is the reset cut at
  `window.x * tick`), the measurements, each cached: `view_facts(speed, window, sequence, reduced) ->
  ViewFacts` (V2 band and air margin, racer, surface and hazard margins and outside counts),
  `motion_facts(speed, sequence) -> MotionFacts` (V3), `path_facts(speed, window, sequence) -> PathFacts`
  (V4 against `SEQUENCE_120`; across the first cut frame of the reference the path before it is
  continued), `step_facts(speed, window, sequence, mark) -> StepFacts` (V5: cut frames, step frames,
  rest error at the first cut), `lane_change_speed`, `drawn_racer`, `is_on_ground` (both states
  GROUNDED or SLIDING), `is_in_air`, `box_corners`, `racer_corners`, `surface_corners`,
  `moving_corners`, `next_interval`; constants `SPEEDS`, `SEQUENCES`, `ASPECT`, `WINDOWS` (moves, minor,
  fall, major, placement), `RECOVERY_WINDOWS`, `SETTLED_M` 0.02, `SETTLE_LIMIT_SECONDS` 0.5. The race of
  a recording: fixed plan (sweep 2 -> 0 -> 4 once at base speed, jump, lane change 4 -> 3, slide, minor
  hit at the low barricade of row 120 lane 3), then the recording pilot (`home_lane` 2, blind to
  proxies 142 and 202) until `RECOVERY_TAIL_SECONDS` after the racer stood up from the major hit.
- `tests/camera/test_stable_view.gd` (session 3; see the state above): limits as constants at its head;
  `get_timeout_msec()` 30000; a model that cuts calls every frame of the placement tick a cut, so the
  test demands ONE step frame (the first cut frame) and that all cut frames draw one tick.

### Still on disk, to be deleted by the supervisor (`delete_files` of the final structured output)
`scripts/camera/chase_camera.gd`, `scripts/camera/chase_camera.gd.uid`,
`tests/camera/test_chase_camera.gd`, `tests/camera/test_chase_camera.gd.uid`. Nothing uses `ChaseCamera`
any more; both files still compile and the old suite passes. Write no test that fails while they exist.

## Facts found (do not re-derive)
- Racer motion at 60 Hz: lane change linear, 10 ticks (2.2 m, 13.2 m/s), `max_queued_lane_shifts` 1; jump
  apex 1.5 m, air 0.6 s; slide 0.7 s with `height` 0 and `low_profile`; base speed reached exactly after
  about 1.05 s. Minor hit halves the speed, position continuous. Major hit (only proxy 202, the scheduled
  blocker of row 424, lane 2): stop, 1.2 s, then put into a free lane within ONE tick (`s` unchanged).
  Fall (gap proxy 142, row 300 lane 2; anchor 290 m lane 2): put BACK along the route, then 1.5 s wait.
  Proxy id = `(row index + 1) * 10 + lane`. Racer box 0.6 x 0.6 m, 1.8 m standing, 0.7 m sliding.
- The driver draws one tick late: a frame at time `t` has `n = floor(t / tick + 1e-9)`, `previous =
  states[n - 1]`, `current = states[n]`, `fraction = t / tick - n`. `SimulationConfig`: 60 ticks per
  second, `max_ticks_per_frame` 4.
- Hazards: L 0.6 m high, O 1.0 to 3.0 m, B and T 3.0 m, boxes 2.0 m wide; gate beams 6.0 to 6.5 m, posts
  outside lateral 6.4 m: on the greybox course the avoidance never has to act.
- Projection (pitch p, T = tan(half FOV), D behind, H above, point `a` m ahead at height h, d = a + D):
  depth = d cos p + (H-h) sin p; up = d sin p - (H-h) cos p; y = 0.5 - up/(2 T depth);
  x = 0.5 + offset/(2 T (16/9) depth); horizon y = 0.5 - tan p/(2 T).
- Reference `17_live_race.png`: horizon 0.40, athlete 0.48 to 0.89 of the height: NOT reachable inside the
  ranges of MASTER 6 (horizon at most 0.29; racer at most about 19 % tall). Stay inside the ranges (V1),
  record the difference in the comparison and in CAPTURES.md, call nothing final.
- Critically damped spring = weighted mean of past targets: no overshoot. Expected: camera rise in a jump
  below 0.525 m (V3 allows 0.75); about 0.009 m left 0.5 s after landing; 0.0002 m left 0.5 s after a
  single lane change; largest sideways distance racer to camera 2.24 m at the end of a four-lane sweep.
- `tests/architecture/test_interface_document.gd` reads EVERY gdscript block of ARCHITECTURE.md: describe
  the camera classes in a table, not in a gdscript block. `scripts/camera` is already layer P.
- `tests/hygiene`: tabs, at most 100 columns (a tab counts 4), every `class_name` registered (run import).
- `tests/data/default_table.gd` is the helper for the defaults table (see `test_movement_defaults.gd`).
- A suite test has 5 s by default (`get_timeout_msec()` to raise it); every test runs on a fresh suite
  instance; build one `check` per replay, not per frame (message formatting is the cost).
- TD-037 item 9 calls the driver "the one place where frame time enters the game": TD-038 must say that
  the camera is the second reader of the frame interval, for its smoothing only (R7).

## Design for what is left
1. `tests/camera/test_stable_view.gd` (next file; `get_timeout_msec()` about 20000), per speed of
   `Kit.SPEEDS` and sequence of `Kit.SEQUENCES`, one `check` per replay with the worst value in the text:
   - recordings: `problems` empty; sweep reaches lateral -4.4 and +4.4 at the base speed; jump apex near
     1.5 m; slide low; minor (speed drops, `s` continuous); fall (`s` lower); major placed (lateral jump).
   - V2, every window: if `Kit.is_on_ground`, feet point and volume centre inside x 0.35 to 0.65 and
     y 0.55 to 0.85; if `Kit.is_in_air`, all 8 racer corners inside with margins x `0.1 / ASPECT`, y 0.1.
   - V3, window `moves`: with `t_x = drawn_seconds(mark)`: largest lift during the jump at most half of
     the apex; lift at least -0.05 after landing; `|lift| <= 0.02` (constant `SETTLED_M`, say that the
     plan gives no number) from landing + 0.5 s to the lane change; `|lift| <= 0.1` in the slide; after
     `lane_end` and after `sweep_end`: overshoot past the final lateral (`lane centre * share`) at most
     0.11 m, and within 0.02 m from + 0.5 s to the next event.
   - V4, every window: each other sequence against `SEQUENCE_120`: for a frame at time t take
     `u = (t - t0) * 120`, `j = floor(u + 1e-6)`, `w = u - j`; `w <= 1e-6`: reference frame j; reference
     frame j + 1 is a cut: extrapolate from j - 1 and j; else lerp. Position at most 0.05 m, angle between
     the bases at most 0.5 degrees.
   - V5: window `minor`: no cut after frame 0, step per frame at most `speed * dt + 0.02`; windows `fall`
     and `major`: exactly one cut after frame 0, at the first frame with `t >= mark * tick`
     (`MARK_FALL`, `MARK_MAJOR_PLACED`), and in that frame lateral = `states[mark].lateral * share` and
     lift 0 (do not demand rest later: the pilot heads for lane 2 again); in every frame of the three
     recovery windows all 8 corners of the drawn racer inside the viewport.
   - V7, every window: `Kit.surface_corners` and `Kit.hazard_corners` for the drawn racer `s` inside the
     viewport; count the hazard frames (must be above 0).
   - Reduced motion (`Kit.replay(..., true)` on `moves`): every lift exactly 0; V2 and V7 again.
2. `tests/camera/test_follow_camera_model.gd`: V1 ranges on the data file; rest pose (position through
   `to_world`, pitch, no roll); cut rules of `advance` and `follow_states`; zero-time frame; reduced
   motion; V7 static sweep (racer in each lane at rest, every proxy 2 to 27 m ahead in steps, lift at the
   jump maximum and at the slide drop); `DampedSpring` against its closed form and two half steps = one
   step; `ViewProjection.place_from` against `Camera3D.unproject_position` of a camera in the tree.
   `tests/data/test_camera_defaults.gd`: each default against a table citing MASTER 6 and TD-038.
3. `tests/camera/test_camera_avoidance.gd` (V6): `FollowCamera` in the tree, `StaticBody3D` with
   `BoxShape3D` on layer 2: (a) a wall flush with the track edge (lateral 5.5 to 6.1), racer in lane 4;
   (b) a wall in the lane beside the racer (lateral 2.2 to 3.5, 6 m high, 20 m long) where the rest place
   of the camera (lateral 3.08) lies inside; (c) an overhead structure (underside 3.4 m, 4 m long) across
   the track. Await two `physics_frame`s, then step frames synchronously at 12 and 18 m/s with the four
   sequences; in every frame the camera point is outside every box by at least the near-plane corner
   distance (0.16 m at 16:9; radius 0.3) and `intersect_shape` of a 0.2 m sphere at the camera finds
   nothing; control with `avoidance_enabled = false` is inside (b) and (c); the share returns to 1 after.
   Also a test on the real race screen: the camera share stays 1 through the checkpoint gate at 190 m.
4. `scripts/environment/course_visuals.gd`: one `StaticBody3D` with a `BoxShape3D` per gate post and beam
   on physics layer 2; hazards get none on purpose (the camera stands above them; a cast would hit a
   blocker beside the racer). Extend `tests/environment/test_course_visuals.gd`.
5. `scenes/capture/camera_capture.tscn` + `scripts/capture/camera_capture.gd` (pattern of
   `race_capture.gd`, `refresh_view(tick_seconds)` per tick): running, jump apex, slide, middle of a lane
   change, minor, major, fall, jump apex with reduced motion, at 1920x1080 and 1280x720; frames for two
   contact sheets (jump, lane change; `tools/dev/ffmpeg` or an `Image` built in the fixture); the labelled
   side-by-side with `17_live_race.png` (`Image.load_from_file` on the pack path, panels at least 960
   wide, labels of VISUAL_REFERENCE_MAP 4.5, "greybox, framing only"). Embedded headless test in
   `tests/capture/`. Then judge the four pack values on the captures.
   Session 4 decisions for the fixture (not yet written):
   5a. Passes, each `screen.start_race(ScriptedRaceRuns.setup_for(recording, context), recording)`:
       `clean_01` (k01 running, k02 jump apex, k03 slide, k04 lane-change middle, with the rules of
       `race_capture.gd.matches`; plus the frames of the two sheets), `recovery_minor` (k05, recovery MINOR
       half over), `recovery_major` (k06, recovery MAJOR half over), `recovery_fall` (k07, first tick with
       recovery FALL = the cut), `clean_01` with `context.reduced_motion = true` (k08 jump apex). Advance
       one tick per call with `refresh_view(tick_seconds)`, as `race_capture.gd` does.
   5b. Contact sheets k09 (jump: every 0.1 s from 0.1 s before take-off to 0.5 s after landing) and k10
       (lane change: 12 frames to 0.5 s after it): frames scaled to 480x270, shown as `TextureRect` +
       `Label` in a grid inside a `SubViewport` (1920 wide), rendered once, saved as
       `<id>_follow-camera_<state>_<w>x<h>_sheet.png`.
   5c. Comparison `comparisons/cmp_k01_17-live-race_<w>x<h>.png` from a `SubViewport` 1920 wide: row 1
       reference (scaled uniformly to 960x540, `Image.load_from_file(ProjectSettings.globalize_path(...))`)
       beside the capture scaled to 960x540; row 2 the same two with marks (horizon line, racer box).
       Labels of VISUAL_REFERENCE_MAP 4.5: `REFERENCE (concept art, not in-engine): 17_live_race.png` and
       `IN-ENGINE: 01-follow-camera k01 <commit> <w>x<h> seed <n>` + "GREYBOX, FRAMING ONLY"; pass the
       commit as `--commit=a162213+uncommitted`. Reference numbers by eye (VISUAL_REFERENCE_MAP 2.2):
       athlete 47 to 60 % of the width, 48 to 89 % of the height, vanishing point 52 % / 40 %.
   5d. Arguments `--out-dir`, `--cmp-dir`, `--commit`; lines `CAMERA_CAPTURE_SHOT` with the measured
       framing (feet y, head y, x, horizon y via `ViewProjection`) and `CAMERA_CAPTURE_RESULT`. Commands:
       `tools/dev/capture res://scenes/capture/camera_capture.tscn --resolution 1920x1080 -- --out-dir=
       res://development/autonomy/evidence/01-follow-camera/captures --cmp-dir=res://development/autonomy/
       evidence/01-follow-camera/comparisons --commit=a162213+uncommitted`, then the same at 1280x720.
6. Documents: ARCHITECTURE (header note, 1.1 `resources` gains `camera`, 2.3 note, 2.4 text, 4.18 row
   `ChaseCamera`, new 4.19 table of the camera classes, section 5 rows Camera, Environment, Capture
   fixtures, Application shell), TECHNICAL_PLAN new TD-038 (camera values as `| \`name\` | value |` rows;
   second reader of the frame interval; cut at a placement; never the words "**added** to
   `project.godot`"), TESTING_GUIDE (row `tests/camera`, capture commands), DEVELOPMENT_STATUS (Phase 01
   task log row), KNOWN_ISSUES (the pull-in of the avoidance is a step; reference framing not reachable
   inside the ranges; the stand-in draws a placement tick in between while the camera has cut).
7. Evidence: `COMMANDS.md` (every command with real output), `CAPTURES.md` (fields of section 4.6, each
   file opened and described), `captures/`, `comparisons/`, rendered ten-finish log (command form in
   `docs/TESTING_GUIDE.md` section 10.2; compare finish tick, fraction and hashes with
   `development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`).

## Open problems
- Test time budget: about 8.3 s free. Estimate for the camera suites 2 to 3 s; measure with
  `tools/dev/run_tests -- --filter=tests/camera`.
- A locked desktop blocks the captures and the rendered ten-finish run: hardware blocker, never headless.
- Not verified yet: any behaviour of the camera beyond `tests/app/test_race_screen.gd`; whether the pilot
  reaches the fall and the major hit at 18 m/s without another hit; whether Jolt sees a new `StaticBody3D`
  before a physics frame; what `cast_motion` returns when the sphere starts inside a collider.

## Exact next action (written at the end of session 4)
1. `tools/dev/import` (must exit 0 without an error line). The tests are green; do not re-run the whole
   run before new code exists.
2. Write the capture fixture (items 5a to 5d; pattern `scripts/capture/race_capture.gd`, which already
   advances the camera with `refresh_view(tick_seconds)`), its embedded headless test
   `tests/capture/test_camera_capture.gd` (keep it cheap: it plays `clean_01` to about tick 1100 twice and
   three recovery scripts), then the captures at both sizes; open every file; judge the four pack values
   (if one changes: script default, `.tres`, `tests/data/test_camera_defaults.gd`, TD-038 table, then all
   camera suites again). A locked desktop is a hardware blocker, never a headless substitute.
3. The rendered ten-finish run (TESTING_GUIDE 10.2, about eleven minutes, nothing beside it) into
   `development/autonomy/evidence/01-follow-camera/rendered_finish_runs.jsonl`; compare with the log of
   task 01-playable-race-loop by a copy of its `compare_finish_logs.gd` in this evidence folder. Write
   the documents while it runs (no engine command meanwhile).
4. Whole `tools/dev/import` and `tools/dev/run_tests` (under 60 s; 51.05 s before the new suites) into
   COMMANDS.md; CAPTURES.md; final structured output with `delete_files` (the four chase camera files).

## Earlier next-action list (session 3), kept for its notes
1. Denied in session 3 and not to be tried again: `sed`, and reading
   tool-result files outside the repository (use the Read tool with offset and limit; let tools write
   long output into the evidence folder with `--out`).
2. Design item 1 is done. Design items 2 to 7 in that order (item 2 also: a test that
   `ViewProjection.place_bounds` agrees with `place` point by point, and V7 over EVERY pose: for each
   proxy box and the surface corners, the 8 combinations of camera lateral -/+ share * outer lane
   centre, lift -slide_drop / +jump_follow_share * apex, hazard near face 2 m / 27 m ahead; the camera
   position is affine in these and the viewport is convex, so the corners prove all poses). Optional
   evidence tool `tests/camera/stable_view_report.gd` (SceneTree script printing every fact).
3. Full `tools/dev/import` and `tools/dev/run_tests` (under 60 s) into `COMMANDS.md`; update this file
   after each step.
