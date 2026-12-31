# REV-03-segment-templates, cycle 2: re-review after repair `03-segment-templates-fix1-1`

Reviewer sessions 3 and 4, 2026-12-31 (claude-fable-5-2, effort max). Reviewed snapshot of session 4:
`858b6172ebb79c60cf896f3b2eef8a754b2572fb` (session 3 saw `58290f4`; the two differ in ledger files and this
file only, see C2). HEAD `dda06cf27fd4` on `dev/fourward-autonomy`.

**READ THIS FIRST IF YOU ARE A LATER SESSION.** The handover
`development/autonomy/handovers/REV-03-segment-templates.md` and `REVIEW.md` describe cycle 1 (snapshot
`de24a3e`, verdict NEEDS_FIX, three issues). They are history. The repair `03-segment-templates-fix1-1` has
been made since; the snapshot under review is a new one and needs a verdict of its own. This file is the
running record of cycle 2. The handover file lies outside the reviewer's writable folder and was not updated.

## Checkpoint log (newest last)

### C1 (session 3): state verified (no verdict yet)
- `git rev-parse HEAD` -> `dda06cf27fd42197ac5a6c8ca242fcd601067637`.
- `git diff --stat de24a3e 58290f4`: 48 files, +5282 -454: the repair (scripts/race, scripts/track_generation
  with the new `route_clearance.gd`, the data files, the suites with the new `test_route_clearance.gd`, the
  documents, the evidence folder of the repair).
- `git diff --stat 58290f4` (working tree against the snapshot): among tracked files only `RUN_LOG.jsonl` and
  `tasks.json` differ. Untracked files: `wc -c` of 39 files (all scripts, suites, data files, the guide, the
  evidence of the repair) equals the blob sizes of `git ls-tree -r -l 58290f4` for every one of them.
- `tests/race/setup_cost.gd` and its `.uid` are still in the snapshot and on disk (issue 3 of cycle 1).
  `tools/fourward_autonomy/fwa/supervisor.py:941-946` applies `delete_files` only to TRACKED files; both are
  untracked, so the builder's `delete_files` could not remove them.
- Read: this folder, both handovers, pack 01, 03, 05, 09, 13, `docs/plans/PHASE_03.md`.

### C2 (session 4): new snapshot verified, import done, whole run started
- `git rev-parse HEAD` -> `dda06cf27fd42197ac5a6c8ca242fcd601067637`.
- `git diff --stat 58290f4 858b617`: 4 files only (`development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`,
  `tasks.json`, this file): the code, data, tests and documents of the repair are the ones of session 3.
- `git diff --stat 858b617`: among tracked files only `RUN_LOG.jsonl` and `tasks.json` differ.
- `git ls-tree -r -l 858b617 -- <paths>` against `wc -c` of 33 files on disk (the guide, the layout, the eight
  templates, the registry, the shape, the ten scripts, the suites and helpers, `setup_cost.gd`,
  `case_times.gd`): every size is equal.
- `tools/dev/import` -> exit 0, both progress blocks `[ DONE ]`, no error line.

### C3 (session 4): whole run and the independent probe
- `tools/dev/run_tests` -> exit 0, `TESTS_SUMMARY suites=140 tests=1025 failed=0`,
  `TESTS_DURATION run_msec=59638 since_engine_start_msec=59861`, `TESTS_INFO passed=1025 skipped=0
  engine_warnings=0`, `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19 included=0`.
  test_course_assembly 9 (222 ms), test_phase03_course 12 (229), test_route_clearance 5 (42),
  test_segment_registry 10 (19), test_segment_safe_options 5 (736), test_architecture_scan 15,
  test_interface_document 6, test_layer_rules 12: each `failed=0`. Room under 60 s in this run: 362 ms.
- Read whole: `git diff HEAD -- scripts/race/course_route.gd scripts/race/race_course.gd` (the world mapping:
  `CourseRoute.plan_at`, `RaceCourse.plan_at`, the fast path of `centerline_transform`: the arc integration and
  the frame of a branch are right), `scripts/track_generation/route_clearance.gd`,
  `tests/track_generation/segment_table.gd`, `tests/track_generation/segment_kit.gd`.
- NEW reviewer probe `clearance_probe.gd` (this folder; brute force through `RaceCourse.centerline_transform`,
  no `RouteClearance`), run with `tools/dev/godot --headless -s
  res://development/autonomy/evidence/REV-03-segment-templates/clearance_probe.gd` -> exit 0, output in
  `clearance_probe_output.txt`. Result on the assembled course (every 0.25 m along, every 0.1 m across, every
  pair of routes, both ways): `neither_samples=0` for all six pairs; ground shared as ONE surface: routes 0/1
  at 190.00 to 214.25 m and 429.75 to 454.00 m of route 0 (0 to 23.50 m and 238.25 to 261.69 m of route 1),
  routes 0/2 at 544.00 to 555.50 m and 608.50 to 620.00 m of route 0 (0 to 13.75 m and 50.25 to 64.00 m of
  route 2); nowhere does one route lie over another (`apart_by_the_room_at=none`); no proxy footprint on
  ground of another route; all four connectors close (0.00000 m, 0.0000 degrees); no route near itself;
  centreline steps exact (error <= 0.00005 m); sharpest turn 3.009 degrees per metre at 556.5 m (the detour of
  F01, radius about 19 m). 16 stepped runs (RAMP, CLIMB, FORK, MERGE at 60 / 120 ticks/s and 12 / 18 m/s):
  0 ticks with a surface of another route inside the body or nearer than the room, hits=0 falls=0. The eight
  templates alone: `bad=0` each. `CLEAR_SUMMARY places_and_ticks_that_break_the_room=0`.
  => Issue 1 of cycle 1 (`branch-deck-intersects-main-lanes`) is FIXED in the world mapping (cycle 1 measured
  38 to 112 ticks inside the ramp and the deck).

### Still to do at C3
1. Pack 03 / plan 4.6 against the new side-by-side layout (elevated branch beside, not over, the main route).
2. Issue 2 (`assembler-ignores-registry-problems`): code and its negative test. Issue 3 (`setup_cost.gd`).
3. AC1 to AC5 on the new snapshot: the assertions of the re-pinned suites; an independent fact line of the
   course (probe); the guide (section 9 rule 19, section 4), TD-060 item 13, KI-077 item 8.
4. `tools/dev/run_tests -- --filter=hygiene` once the probe files are final.
