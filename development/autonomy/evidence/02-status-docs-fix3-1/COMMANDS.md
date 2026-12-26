# Commands of task 02-status-docs-fix3-1 (repair of REV-02-status-docs-3, 2026-12-27)

Run from the repository root. FX3 = this folder, SD2 = `development/autonomy/evidence/02-status-docs/`,
FX2 = `development/autonomy/evidence/02-status-docs-fix2-1/`. Defects: REV-02-SD3-1 (source cells of the consistency
check that name a span which does not hold the value) and REV-02-SD3-2 (the G4 count of `QUALITY_ISSUES.json`).
Only `docs/DEVELOPMENT_STATUS.md` line 117 (SD3-2) and the Source cells of section 11 of
`SD2/consistency_check.md` were edited; no other document line changed, so the hashes of the rows stay valid.
The ten-finish, guard and comparison tools were not run again: no file under scripts/, tests/, resources/ or assets/
changed (section 1), and the outputs of the same tree are in FX2 (`finish_runs.jsonl`, `skill_guards.jsonl`,
`skill_comparison.jsonl`, with their commands in `FX2/COMMANDS.md` sections 1 to 3).

## 1. Tree

`git rev-parse HEAD`
```text
10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3
```

`git status --short` (before the final import and test run; the only modified files are documents and the ledger files of the supervisor, no file of scripts/, tests/, resources/, assets/ or scenes/)
```text
 M README.md
 M development/autonomy/HANDOVER.md
 M development/autonomy/QUALITY_ISSUES.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_ROADMAP.md
 M docs/DEVELOPMENT_STATUS.md
 M docs/GAME_DESIGN.md
 M docs/KNOWN_ISSUES.md
?? development/autonomy/evidence/02-status-docs-fix1-1/
?? development/autonomy/evidence/02-status-docs-fix1-2/
?? development/autonomy/evidence/02-status-docs-fix2-1/
?? development/autonomy/evidence/02-status-docs-fix3-1/
?? development/autonomy/evidence/02-status-docs/
?? development/autonomy/evidence/REV-02-status-docs/
?? development/autonomy/handovers/02-status-docs-fix1-1.md
?? development/autonomy/handovers/02-status-docs-fix1-2.md
?? development/autonomy/handovers/02-status-docs-fix2-1.md
?? development/autonomy/handovers/02-status-docs-fix3-1.md
?? development/autonomy/handovers/02-status-docs.md
?? development/autonomy/handovers/REV-02-status-docs.md
?? development/autonomy/reports/DAILY-2026-12-27.md
?? development/autonomy/reviews/REV-02-status-docs-1.json
?? development/autonomy/reviews/REV-02-status-docs-2.json
?? development/autonomy/reviews/REV-02-status-docs-3.json
```

## 2. REV-02-SD3-1: the source cells of rows ST:55 and ST:57

Values read in this task (Grep and Read of the files named):

- `SD2/stress.json` lines 758-790 (the `context` record): `cpu_name` 759 (`Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz`),
  `cpu_logical_cores` 760 (12), `ram_bytes` 761 (34289475584), `os_version` 763 (`10.0.19045`), `gpu_name` 764
  (`NVIDIA GeForce RTX 3080 Ti`), `gpu_driver_version` 768 (`32.0.16.2147`), `engine_version` 769 (`4.8-stable (steam)`),
  `engine_build_type` 770 (`debug`), `window_size` 776-779 (1920, 1080), `screen_size` 785-788 (2560, 1440),
  `screen_refresh_hz` 789 (165.08).
- `development/autonomy/evidence/01-status-docs/bench/stress_status_smoke.json` lines 548-578: `cpu_name` 548,
  `cpu_logical_cores` 549 (12), `ram_bytes` 550, `os_version` 552, `gpu_name` 553, `gpu_driver_version` 557,
  `engine_version` 558, `engine_build_type` 559, `screen_size` 575-576 (2560, 1440), `screen_refresh_hz` 578 (165.08).
- The engine banner `Godot Engine v4.8.stable.steam.6b1d9928d` is at `FX2/COMMANDS.md` line 14 (inside the cited 9-26).

Rows ST:55 and ST:57 of section 11 now cite those lines. The text of the document did not change.

### 2.1 Re-check of every other cited span of a data, JSON or evidence file

The coverage tool strips line ranges, so it cannot see a span that misses its value. `FX3/span_check.gd` reads section 11,
resolves every citation `path:a-b`, tests that the span lies inside the file, and lists the tokens of each row (numbers, hashes,
dates) that are found in none of its cited spans and none of its cited whole files:

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix3-1/span_check.gd -- --out=res://development/autonomy/evidence/02-status-docs-fix3-1/span_check_1.txt`
```text
SPAN_CHECK rows=162 rows_with_spans=161 spans=591 bad_spans=11 rows_with_tokens_not_in_spans=76
```
(`span_check_1.txt`: 11 spans past the end of their file and the rows whose tokens are in no span. Three
"Unicode parsing error ... Invalid UTF-8 leading byte" notices come from binary or Latin-1 bytes of a cited file and do not change the result.)

Defects found by it and by reading the cited lines, all repaired in the Source cells (the documents are unchanged):

| Row(s) | Before | After | What the line holds |
|---|---|---|---|
| GD:4-11, ST:48, ST:514, KI:366, RD:113 | `FX2/listings.txt:42-50` (file has 49 lines) | `:42-47` | the headings of GAME_DESIGN sections 10 to 15 and 16 (lines 42-47) |
| ST:25, ST:31, ST:117 | `FX2/listings2.txt:20-28` | `:16-23` | the ledger statuses (block 4 is lines 16-23; lines 17-19 hold the first tasks, which 20-28 missed) |
| ST:44, ST:85-102 | `FX2/listings2.txt:30-38` | `:25-31` | the captures: twelve race shots (26), 15 FLOW shots (27-29), 6 comparison sheets (30-31) |
| ST:44, ST:85-102, GD:428-437 | `FX2/listings2.txt:40-47` | `:33-38` | the opened image and its banner (block 6); 40-47 held the resource facts, not the image |
| GD:249-255, GD:331-337, GD:350-355, GD:357-363, GD:404-410 and others | `FX2/quote_check.txt:1-40` (file has 25 lines) | `:1-25` | the quotation locations |
| KI:366, KI:475 | `scripts/race/race_setup.gd:1-80` (file has 70 lines) | `:24-25` | the doc comment of `speed_scales` and the cap |
| RM:60, GD:383-389, ST:28 and others | `FX2/COMMANDS.md:51` | `:50-51` | the comparison numbers are on line 50, the verdict line is 51 |
| ST:27, RM:15-27 and others | `FX2/COMMANDS.md:26` | `:24-26` | `finish_tick` 3794 is on lines 24-25, the summary on 26 |
| GD:350-355 | `e1.jsonl:3` and `:7` | `e1.jsonl:3` | line 3 holds `multiplier_share` 0.6022065583818572 and `longest_multiplier_seconds` 2.2666666666666666; line 7 holds neither |
| GD:286-292 | (1.8 and 1.5 not sourced) | `flow_config.tres:32` and `:36` | `powerstep_chain_gap_seconds = 1.8`, `powerstep_lockout_seconds = 1.5` |
| GD:375-381 | (0.05 not sourced) | `greybox_opportunities.tres:558` | `trick_offset_seconds = 0.05` |
| GD:221-223 | `hud_config.tres:1-20`; captures not sourced | `:7-9` and the Glob of `EV/01-hud-shell/` | go 1.0, swap 0.18, digits 3; the captures at 1920x1080, 1280x720, 2560x1080 exist |
| GD:412-421 | (1.2, 2.0 and 1080 not sourced) | `hud_config.tres:10`, `hud_config.gd:40`, `project.godot:24-25` | `callout_seconds = 1.2`, `CALLOUT_SECONDS_MAX = 2.0`, viewport 1920 x 1080 |
| KI:312, KI:474 | `test_bench_flow_corridor.gd:1-60` | `:51` and `:89` | the two named tests (lines 51 and 89; the suite reports `tests=5` at `FX2/COMMANDS.md:118`) |
| KI:499 | (4.165 not sourced) | `tables3.md:13`, `stress_flow.json:134-163` with the lines | `The unreserved share in force is 4.165 ms`; draw calls 279/304 (136, 139), objects 404 (152), nodes 556 (162) |
| RD:133 | `git log -1` of PHASE_02.md | `git log --diff-filter=A` for PHASE_01.md and PHASE_02.md | section 2.2 below |
| 44 rows | `path:1` (line 1 is a title, the value is elsewhere) | `path` (the whole file) | `FX3/strip_line1_log.txt` lists the 44 changes |

The 44 `path:1` citations were rewritten with `FX3/strip_line1.gd`:

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix3-1/strip_line1.gd -- --check=res://development/autonomy/evidence/02-status-docs/consistency_check.md --out=res://development/autonomy/evidence/02-status-docs-fix3-1/strip_line1_log.txt`
```text
STRIP_LINE1 changed=44
```

Spans that were read and found to hold their values (no change): `flow_config.tres:24-26`, `:31-36`, `:38-42` (GD:294-308: 15, 15, 0.20,
10, 1.8, 3, 1.08/1.15/1.25, 0.8/1.2/1.8, 1.5, 0.40, 0.97, 0.3, 0, 8/24/60), `:43`, `:13-21`; `greybox_opportunities.tres:545-558`;
`SD2/COMMANDS.md:346, 348, 353, 354, 416, 780, 345, 417-425, 439-440`; `EV/02-test-time-budget/COMMANDS.md:147, 152, 277, 303`
(`run_msec` 57372, 47543, 47517); `EV/02-skill-gate-suites/COMMANDS.md:209` (60036); `EV/02-phase02-performance-fix1-2/COMMANDS.md:1968`
(60059) and `run_tests_session7.log:146` (59945); `EV/02-skilled-vs-safe/COMMANDS.md:163, 446, 451` (60358, 56377);
`tables3.md:13, 207-210, 279, 299, 449, 499`; `scripts/app/race_screen.gd:128`, `scripted_race_runs.gd:168`,
`bench_stress_race.gd:28, 75`, `tests/app/test_race_screen.gd:56`, `tests/harness/runner.gd:20`,
`tests/flow/test_perfect_windows.gd:17, 39`, `skill_skilled.tres:7-8`; `FX2/COMMANDS.md:38` (guards), `:24-26`, `:50-51`, `:64`,
`:67-92`, `:237-240`; `SD2/stress_flow.json:134-163, 875-877`; `git log --oneline --grep="accept phase 0"` (a0948a0, a731e76).
Tokens that the tool still lists after the repair are section numbers of pack or plan documents (4.1, 4.2, 4.3, 3.2, 3.3, 6.4, 16.13, 17.3),
phase numbers (01 to 09), roundings of a recorded value (57372 -> 57.4; 47543 -> 47.5; 60358 -> 60.4; 56377 -> 56.4; 60036 -> 60.0;
2.2667 -> 2.27; 9.727692 -> 9.7277; 54.3797 -> 54.380), arithmetic (60000 - 59868 = 132 ms; 394297344 - 394166272 = 131072;
5.0 x 60 = 300; 12 + 4 = 16; the sums of suite counts), the git hashes of `git log`, and dates of a header line.
The rerun after the repairs is `span_check_4.txt` (`bad_spans=0`).

### 2.2 Dates of the plans (row RD:133)

`git log --format=%ad --date=short --diff-filter=A -- docs/plans/PHASE_01.md`
```text
2026-12-23
```
`git log --format=%ad --date=short --diff-filter=A -- docs/plans/PHASE_02.md`
```text
2026-12-25
```
`git log --oneline --grep="accept phase 0"`
```text
a0948a0 docs(autonomy): accept phase 01 gate
a731e76 docs(autonomy): accept phase 00 gate
```

## 3. REV-02-SD3-2: the count of `QUALITY_ISSUES.json` (G4, `docs/DEVELOPMENT_STATUS.md` line 117)

`git grep -c "\"status\": \"CLOSED_BY_PASSING_REVIEW\"" HEAD -- development/autonomy/QUALITY_ISSUES.json`
```text
HEAD:development/autonomy/QUALITY_ISSUES.json:36
```
`git grep -c "\"status\": " HEAD -- development/autonomy/QUALITY_ISSUES.json`
```text
HEAD:development/autonomy/QUALITY_ISSUES.json:36
```
`git diff HEAD --stat -- development/autonomy/QUALITY_ISSUES.json`
```text
 development/autonomy/QUALITY_ISSUES.json | 241 +++++++++++++++++++++++++++++++
 1 file changed, 241 insertions(+)
```
`git grep -n "\"id\": \"REV-02-SD" -- development/autonomy/QUALITY_ISSUES.json`
```text
development/autonomy/QUALITY_ISSUES.json:745:      "id": "REV-02-SD-1",
development/autonomy/QUALITY_ISSUES.json:763:      "id": "REV-02-SD-2",
development/autonomy/QUALITY_ISSUES.json:782:      "id": "REV-02-SD-3",
development/autonomy/QUALITY_ISSUES.json:800:      "id": "REV-02-SD-4",
development/autonomy/QUALITY_ISSUES.json:820:      "id": "REV-02-SD-5",
development/autonomy/QUALITY_ISSUES.json:838:      "id": "REV-02-SD-6",
development/autonomy/QUALITY_ISSUES.json:856:      "id": "REV-02-SD-7",
development/autonomy/QUALITY_ISSUES.json:874:      "id": "REV-02-SD2-1",
development/autonomy/QUALITY_ISSUES.json:892:      "id": "REV-02-SD2-2",
development/autonomy/QUALITY_ISSUES.json:911:      "id": "REV-02-SD2-3",
development/autonomy/QUALITY_ISSUES.json:930:      "id": "REV-02-SD2-4",
development/autonomy/QUALITY_ISSUES.json:949:      "id": "REV-02-SD3-1",
development/autonomy/QUALITY_ISSUES.json:967:      "id": "REV-02-SD3-2",
```
`git grep -c "\"status\": \"OPEN\"" -- development/autonomy/QUALITY_ISSUES.json`
```text
development/autonomy/QUALITY_ISSUES.json:13
```
`git grep -c "\"status\": \"CLOSED_BY_PASSING_REVIEW\"" -- development/autonomy/QUALITY_ISSUES.json`
```text
development/autonomy/QUALITY_ISSUES.json:36
```
(The Grep tool showed the same: 36 `CLOSED_BY_PASSING_REVIEW` at lines 21-737 and 13 `OPEN` at lines 756-979.)

Statement now in G4: the file held 36 issues at HEAD `10729bc`, all `CLOSED_BY_PASSING_REVIEW` (36 of 36 `status` lines at HEAD);
the reviews of this task add `REV-02-SD-1` to `-7`, `REV-02-SD2-1` to `-4`, `REV-02-SD3-1` and `-2` (13 entries, all `OPEN`, when the line was
written); they stay open until this task passes its review, so the gate snapshot holds more than 36 closed issues. `QUALITY_ISSUES.json` was not edited.

## 4. Coverage index: regenerate, verify, negative control

The diff of the five documents was made again (`git diff HEAD -U0 --output=development/autonomy/evidence/02-status-docs-fix3-1/docs_diff_u0.txt -- README.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md docs/GAME_DESIGN.md docs/DEVELOPMENT_ROADMAP.md`, no output), then:

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix2-1/claim_coverage.gd -- --mode=skeleton --diff=res://development/autonomy/evidence/02-status-docs-fix3-1/docs_diff_u0.txt --sources=res://development/autonomy/evidence/02-status-docs-fix3-1/sources_ST117.txt --out=res://development/autonomy/evidence/02-status-docs/consistency_check.md`
```text
SKELETON units=431 rows=162 todo=0 bad_keys=0 diff_stale=0
```
(`sources_ST117.txt` holds the new source of row ST:117, the only row whose document line changed; every other row was kept because its hash still matches, with the Source cells corrected by hand in section 2.1.)

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix2-1/claim_coverage.gd -- --mode=verify --diff=res://development/autonomy/evidence/02-status-docs-fix3-1/docs_diff_u0.txt --out=res://development/autonomy/evidence/02-status-docs-fix3-1/verify_1.txt` (exit 0)
```text
UNITS_PER_DOC RM=39 GD=180 ST=157 KI=45 RD=10
COVERAGE units=431 rows=162 diff_stale=0 missing=0 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 no_claim=1 dup=0
COVERAGE_OK
```
(`no_claim=1` is the same as in `FX2/verify_4.txt`: the one row whose source reads "no claim", a table header.)

Negative control: `tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix2-1/claim_coverage.gd -- --mode=control --check=res://development/autonomy/evidence/02-status-docs/consistency_check.md --out=res://development/autonomy/evidence/02-status-docs-fix3-1/check_minus_row.md`
```text
CONTROL_WROTE dropped=RM:54
```
`tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix2-1/claim_coverage.gd -- --mode=verify --diff=res://development/autonomy/evidence/02-status-docs-fix3-1/docs_diff_u0.txt --check=res://development/autonomy/evidence/02-status-docs-fix3-1/check_minus_row.md --out=res://development/autonomy/evidence/02-status-docs-fix3-1/verify_control.txt` (exit 1, as it must)
```text
MISSING RM:54
UNITS_PER_DOC RM=39 GD=180 ST=157 KI=45 RD=10
COVERAGE units=431 rows=161 diff_stale=0 missing=1 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 no_claim=1 dup=0
```

## 5. Final `tools/dev/import` and `tools/dev/run_tests` (after the last edit of the documents and of the consistency check; exit 0 each; no `SCRIPT ERROR:` and no `Parse Error:` line in either output)

`tools/dev/import`: the output was the editor start-up progress, `first_scan_filesystem` ... `[ DONE ]` and `loading_editor_layout` ... `[ DONE ]`, nothing else.

`tools/dev/run_tests` (118 suites; the three `ERROR:` blocks are the intended probes of `test_scripted_race_runs.gd` (twice) and `test_racer_visual.gd`):
```text
TESTS_SLOWEST rank=1 msec=5442 suite=res://tests/race/test_recorded_scripts.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59585 since_engine_start_msec=59776
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```
(The full list of the 118 `TEST_SUITE` lines was printed in this call; all 118 read `failed=0 skipped=0`. `run_msec=59585` is 0.415 s under the 60 s limit of `docs/TESTING_GUIDE.md`; this is one more run next to the four that the documents name, KI-066 stays OPEN. The runner enforces no limit.)

## 6. Files changed by this task

`docs/DEVELOPMENT_STATUS.md` (line 117 only), `development/autonomy/evidence/02-status-docs/consistency_check.md` (Source cells of section 11,
section 12 added), this folder and `development/autonomy/handovers/02-status-docs-fix3-1.md`. No file under scripts/, tests/, resources/, scenes/ or
assets/ changed (`git status --short` in section 1). `git diff HEAD --stat -- docs/DEVELOPMENT_STATUS.md` is shown in section 7.

## 7. Last checks (after the last edit)

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix2-1/claim_coverage.gd -- --mode=verify --diff=res://development/autonomy/evidence/02-status-docs-fix3-1/docs_diff_u0.txt --out=res://development/autonomy/evidence/02-status-docs-fix3-1/verify_final.txt` (exit 0)
```text
UNITS_PER_DOC RM=39 GD=180 ST=157 KI=45 RD=10
COVERAGE units=431 rows=162 diff_stale=0 missing=0 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 no_claim=1 dup=0
COVERAGE_OK
```
`git diff HEAD --stat -- README.md docs scripts scenes resources tests assets` (no file of scripts/, scenes/, resources/, tests/ or assets/; the diff to HEAD is the whole Phase 02 close of the documents, of which this task changed line 117 of STATUS)
```text
 README.md                   |  64 ++++++-----
 docs/DEVELOPMENT_ROADMAP.md |  20 ++--
 docs/DEVELOPMENT_STATUS.md  | 204 ++++++++++++++++++++++++++++++---
 docs/GAME_DESIGN.md         | 268 ++++++++++++++++++++++++++++++++++++++------
 docs/KNOWN_ISSUES.md        |  61 +++++++++-
 5 files changed, 532 insertions(+), 85 deletions(-)
```
