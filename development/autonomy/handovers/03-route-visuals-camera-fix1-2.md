# Handover: 03-route-visuals-camera-fix1-2 (repair of REV-03-route-visuals-camera, cycle 1: ISS-6, ISS-7)

## Goal
Fix ISS-6 (superseded non-uw 2560x1080 captures kept) and ISS-7 (stale TD-063 / KI-050 sentences) of
development/autonomy/reviews/REV-03-route-visuals-camera-1.json with fresh evidence. Evidence folder:
development/autonomy/evidence/03-route-visuals-camera-fix1-2/.

## Facts found (session 1, 2027-01-01)
- Fix1-1 (PASSED, awaiting lineage re-review) already corrected TD-063 (U05 75-135 m in context; "two tests";
  decision 9 windows) and KI-050 (470 m; impact column), and marked the 13 superseded files in
  03-route-visuals-camera/CAPTURES.md lines 13-18 (CAPTURES.md is NOT in this task's scope).
- The 13 files are still on disk: p01..p10_phase03_<state>_2560x1080.png + p08_phase03_s-curve_1920x1080/_1280x720
  + uw_p08_phase03_s-curve_2560x1080. `git ls-files -- .../captures` prints nothing; `git status --short
  --untracked-files=all -- .../captures` lists every file as `??`.
- Why not deleted: supervisor.py:941-946 applies delete_files only to TRACKED files whose path matches the task
  scope by glob regex (util.py:188 glob_to_regex, anchored `$`); ".../captures/" matches no file below it. `rm`/`mv`
  denied in config.json. No deletion in my authority; do NOT delete via a Godot script (workaround).
- LEDGER_GLOBS (supervisor.py:25) = development/autonomy/** -> every untracked file there is committed at lineage
  acceptance (superseded files, new p08 f01-swing/p11/p12 files and SUPERSEDED.md alike).
- Course data verified: U05 knots 15/45/75 m local -> 75/105/135 m main (guide:168, 388); R04 blocker 470 m lane 2
  (guide:392); test_route_view.gd: 9 tests, 7 in LONG_TESTS -> default run 2. TD-063 constants verified vs code.

## DONE
1. ISS-6: wrote development/autonomy/evidence/03-route-visuals-camera/captures/SUPERSEDED.md (13 files, bytes,
   times, replacement, why not deleted). It cites "row 3 of ../../03-route-visuals-camera-fix1-2/COMMANDS.md" for
   the `ls -l` -> COMMANDS.md row 3 MUST be the ls -l row.
2. ISS-7: docs/KNOWN_ISSUES.md KI-050 description (test names: default 12 m/s 1/60 s; long 12+18 m/s four
   sequences) + resolution column ("Left ...: only a recorded script with a major hit"); KI-066 impact column
   prefix (59516, fix1-2); section J row for fix1-2 after the fix1-1 row. docs/TECHNICAL_PLAN.md TD-063 status +
   evidence line names fix1-2.
3. tools/dev/import exit 0; tools/dev/run_tests exit 0, suites=150 tests=1061 failed=0, run_msec=59516,
   TESTS_HELD files=89 changed=0, held_back=32, engine_warnings=0, test_route_view tests=2 (592 ms),
   test_route_visuals 3, test_route_camera 6. Log: evidence/.../logs/run_tests_session1.txt. (Run was AFTER the
   TECHNICAL_PLAN edit; later edits only KNOWN_ISSUES / DEVELOPMENT_STATUS, which no test reads.)

4. DONE after the checkpoint: DEVELOPMENT_STATUS.md row for fix1-2 (after the fix1-1 row, before "## Where to
   look"); evidence COMMANDS.md rows 1-10 (row 3 = ls -l, as SUPERSEDED.md cites). No further run: the files that
   tests read (TECHNICAL_PLAN.md) have not changed since the run of row 9.

5. Extra re-verification (same tree): `tools/dev/run_tests -- --filter=tests/camera/test_route_view --long` ->
   tests=9 failed=0 (21333 ms, included=7). `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080
   -- --run=race --course=phase03 --script-runs=2 --out=res://development/autonomy/evidence/03-route-visuals-camera-fix1-2/rendered_phase03_runs.jsonl`
   -> route_safe 3594 / 0.5373123040162597 / 2065c226dd4e67a6 (samples 3e1bee605094b788), route_technical 3386 /
   0.3637355731591779 / 7b220ce95c8d8d35 (0d90838da1b35d2a), clean=2, dropped_ticks=0, node_growth=0 (= pins).
   NEXT: ten greybox runs in background (`... -- --run=race --script-runs=10 --out=res://development/autonomy/
   evidence/03-route-visuals-camera-fix1-2/rendered_greybox_runs_10.jsonl`), expect each 3794 + pinned hash
   (tests/race/test_recorded_scripts.gd:56-60); then add COMMANDS.md rows 11-13 (long view, phase03, greybox).
   If the background run fails or hangs: finish without it and say so (fix1-1 rows 38-39 stand, same code).

6. DONE: headless `tools/dev/godot --headless --quit-after 120 -- --run=race --course=phase03` exit 0, SHELL_READY
   ... course=metro_phase03; COMMANDS.md rows 11-13 written. Greybox ten RUNNING (background id bkg1kt2ls; 1 of
   10 lines in rendered_greybox_runs_10.jsonl at 08:30 local). When done: COMMANDS.md row 14 (compare with pins
   clean_01 685b725b88fe0df4, 02 227648e83b2501a1, 03 5b161d21d5c9a284, 04 102edbdc317e58aa, 05 46a9259ef3be7632,
   06 22256d5bf93a9877, 07 4830efe1d86adde8, 08 6f7daae7d591afbd, 09 70f92251777209ce, 10 46d201c3802864bb).

7. DONE: greybox ten exit 0, RACE_RUNS_SUMMARY races=10 clean=10 node_growth=0 dropped_ticks=0; each 3794 with its
   pinned hash (all ten equal). COMMANDS.md row 14; DEVELOPMENT_STATUS row lists the re-verification.
   EVERYTHING IS DONE; the session returns the structured output (status complete).

## OPEN (exact next actions)
c. Structured output (now): status complete; delete_files = the 13 files (no-op while untracked; say so); changed_files
   = SUPERSEDED.md, docs/KNOWN_ISSUES.md, docs/TECHNICAL_PLAN.md, docs/DEVELOPMENT_STATUS.md, handover, evidence
   files; next_action: supervisor/owner deletes the 13 files + SUPERSEDED.md (delete_files cannot: untracked, and
   the scope entry ".../captures/" needs "captures/**"); commit msg "docs(route-visuals): mark the superseded
   captures and correct TD-063 and KI-050".
