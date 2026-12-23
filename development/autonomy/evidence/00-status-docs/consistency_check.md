# Cross-document consistency check of task `00-status-docs`

**State: final (session 4 of the task, 2026-12-23, HEAD `082a925`).** The check was first made in session 1 on
the documents as they were before `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md` and `README.md` were
rewritten (HEAD `de0d621`). It was repeated in session 4 on the final documents; every number below is that of
the final run. Between the two commits one file differs, `development/autonomy/DECISIONS.md` (one inserted line,
decision D-027; `COMMANDS.md` section 15.2), so the thirteen documents outside this task's scope are the same in
both runs.

## 1. Method

- Documents checked (16): `README.md`, the 14 files `docs/*.md` and `docs/plans/PHASE_00.md`.
- Instrument: `consistency_probe.gd` in this folder, run with
  `tools/dev/godot --headless -s res://development/autonomy/evidence/00-status-docs/consistency_probe.gd`
  (exit status 0, last line `CONSISTENCY_PROBE_DONE documents=16 output_lines=531`; `COMMANDS.md` section 15.5).
  It reads files inside the repository only and writes its complete record to `consistency_probe_output.txt` in
  this folder. Every search pattern is a constant at the top of the script and is repeated in the output file.
- Reference values: the banner of `tools/dev/godot` and the context record of `bench_final_smoke.json`
  (engine, hardware), `project.godot` (renderer), the two budget files in `resources/benchmark/`, the task
  ledger `development/autonomy/tasks.json` (task ids), the file list of `tools/dev/` (wrappers).
- The probe finds strings. Whether a statement is right was judged by the worker from the printed lines; what
  was read and what was not is said in each row.

## 2. Results

| Subject | Pattern or source | Result |
|---|---|---|
| Engine version | `4\.\d+[.\-](?:stable\|dev\|beta\|rc)...`, `Godot \d\.\d+` | Four forms and no other version: `4.8.stable.steam.6b1d9928d` (the binary; 9 documents, among them `README.md`), `4.8-stable (steam)` (the engine's own version text of the editor build; 6 documents), `4.8-stable (official)` (the exported release build; 2 documents), `4.8.stable` (the export templates; 5 documents); "Godot 4.8" in 6 documents. They name the same engine. **Consistent** |
| Reference PC | CPU, GPU, RAM, OS, driver, display and core patterns | `i7-8700K` (7 documents), `RTX 3080 Ti` (8), `34,289,475,584` bytes (7; "32 GB" twice as its rounded class), `10.0.19045` or `build 19045`, driver `32.0.16.2147` (NVIDIA `621.47`), `2560x1440` at `165.08 Hz` (once rounded to `165 Hz`), `12 logical cores`: equal to the context record of this task's benchmark run. The other hardware names (`Ryzen 5 3600`, `i5-10400`, `RTX 3060`, `RX 6600`, `GTX 1650`, `GTX 1060`, 16 GB, 8 GB, 6 GB) appear in `docs/PERFORMANCE_BUDGETS.md` and `docs/TECHNICAL_PLAN.md` only and are the classes of D-025. **Consistent** |
| Renderer decision | `project.godot`; the four configuration names; switch wording | `project.godot` selects the D3D12 driver and carries the feature `Forward Plus`; no rendering-method override. Three lines use switch wording, all read: `docs/RENDERER_DECISION.md` line 484 ("would have selected Mobile on D3D12. What stops the switch is the capability condition"), line 548 ("Forward+ on D3D12 (selected)") and `docs/TECHNICAL_PLAN.md` line 806 (alternative "Selecting Mobile ...: rejected"). No document says that another configuration was selected; `README.md` and `docs/DEVELOPMENT_STATUS.md` say that Forward+ on D3D12 stays. **Consistent** |
| Frame-time targets | `8\.3\d* ms`, `16\.6\d* ms`, `4\.165\d* ms`, `at least \d+ FPS`, `120 FPS`, `60 FPS` | `8.33 ms`, `16.67 ms`, `4.165 ms`, "at least 90 FPS" and "at least 50 FPS", with `120 FPS` and `60 FPS`. `8.333 ms` and `16.667 ms` appear in `docs/BENCHMARKING.md` only, as bounds of the frame-time histogram (its section 3.2 explains them). No other target value. **Consistent** |
| Budget numbers | The limits of `budget_09_reference_targets.json` (2) and `budget_phase00_greybox_scene.json` (17), searched as text with and without thousands separators | Every limit value is found in `docs/PERFORMANCE_BUDGETS.md` (`quoted_in_budgets_document=true` for all 19). Limit of this check: for the small values (1, 9, 13, 38) a text search proves nothing; the large values (397, 414, 209,811, 236,420, 1,887, 3,020, 330,371,072, 377,622,528, 352, 3,241, 159, 4.165) are meaningful. The comparison tool was also run against both files (`COMMANDS.md` sections 7 and 14.13). Both files are marked provisional. **Consistent** |
| Test totals | `<n> suites and <n> tests`, `suites=<n> tests=<n> failed=<n>` | The present total, 14 suites and 142 tests with `failed=0`, is in `docs/DEVELOPMENT_STATUS.md` and `docs/KNOWN_ISSUES.md` and equals the three full runs of this task (`COMMANDS.md` sections 3, 13.2 and 16.2). The other totals are dated records: 8 suites and 70 tests (task `00-executable-baseline`; also the column "Result on 2026-12-22" of `docs/TESTING_GUIDE.md` section 1), 13 suites and 138 tests (tasks `00-benchmark-harness` and `00-renderer-selection`), the filtered runs (1 suite 11 tests, 2 suites 8 tests, 5 suites 68 tests) and the self-test run that fails on purpose (9 suites, 74 tests, 3 failed). **Consistent**; see observation O-2 |
| Paths | Backticked tokens under the repository's folders and root files; existence | 634 distinct path tokens checked. 9 are missing where a path must exist, none of them wrong and none in a file of this task's scope: seven living documents that later phases own (`docs/GAME_DESIGN.md`, `MULTIPLAYER_SETUP.md`, `UPGRADE_CATALOG.md`, `TRACK_SEGMENT_GUIDE.md`, `FLOW_SYSTEM.md`, `BROADCAST_AND_COMMENTARY.md`, `BALANCE_NOTES.md`; named in `docs/DEVELOPMENT_ROADMAP.md`, the last also in `docs/TECHNICAL_PLAN.md`), the placeholder `docs/plans/PHASE_nn.md`, and a test id written with `::` in `docs/TESTING_GUIDE.md`. 55 more tokens lie in planned or git-ignored areas (`assets/`, `addons/`, `asset_sources/`, planned folders of `scripts/`, `scenes/`, `resources/`, `builds/`); they are listed in the output file and were **not read one by one**. **In the three files of this task's scope every path exists:** `README.md` 23 of 23, `docs/DEVELOPMENT_STATUS.md` 92 of 92, `docs/KNOWN_ISSUES.md` 47 of 47 (tokens with a placeholder such as `<task-id>` are skipped: 6, 60 and 5) |
| Task ids | `(REV-)?00-<slug>`, `PLAN-nn`, `GATE-nn` against the ledger | 19 distinct tokens. 13 are ids of the ledger. The 6 others (`TASK_ID_NOT_IN_LEDGER`) are no task ids: they are the file names of the six verdict records, `REV-00-<task>-<n>`, which `docs/DEVELOPMENT_STATUS.md` and `docs/KNOWN_ISSUES.md` now cite by path; each file exists (`REVIEW_RECORD` lines). **No task id is unknown to the ledger** |
| Command forms | `tools/dev/<name>` against the files of `tools/dev/`; the `COMMAND_FORM` lines | Ten wrappers named (`godot`, `import`, `run_tests`, `capture`, `godot_docs`, `export`, `run_build`, `blender`, `ffmpeg`, `ffprobe`), all exist. The probe line `tools/dev/paths exists=false` is an artefact: the documents name the helper file `tools/dev/paths.sh`, which exists. **Compared one by one in session 4:** the eight command forms of `README.md` (the probe counts nine: the ninth is the path `tools/dev/README.md`) and the forms of the head of `docs/DEVELOPMENT_STATUS.md` against `docs/TESTING_GUIDE.md` section 1 (import, all tests, a filtered run, the headless boot run, the rendered boot run, the rendered boot run with a capture) and `docs/BENCHMARKING.md` sections 5.2 (the canonical command for Forward+ on D3D12 with the example arguments) and 9 (a result against a budget file). They are the same forms; where the guide has a concrete path, `README.md` has a placeholder. The forms inside the task-log rows are the records of the earlier tasks and were not changed. **Consistent**; see observation O-1 |
| Document links | `docs/<name>.md` and Markdown link targets | 142 checked, 9 missing: the same seven future living documents (8 mentions) and the placeholder, all in `docs/DEVELOPMENT_ROADMAP.md` and `docs/TECHNICAL_PLAN.md`. No link to a document of Phase 00 is broken. The links of `README.md` and of `docs/DEVELOPMENT_STATUS.md` all resolve |
| Living documents of MASTER section 16 | Existence | 9 of 16 exist: `README.md`, `docs/ARCHITECTURE.md`, `DEVELOPMENT_ROADMAP.md`, `DEVELOPMENT_STATUS.md`, `ASSET_LICENSES.md`, `TESTING_GUIDE.md`, `KNOWN_ISSUES.md`, `PERFORMANCE_REPORT.md`, `PERFORMANCE_BUDGETS.md`; `README.md` links each of the eight others. The other seven are assigned to later phases by `docs/DEVELOPMENT_ROADMAP.md` section 3 |
| Captures and evidence of this task | `Image.load_from_file`; existence | `boot_final_1080p.png` 1920x1080, `bench_final_smoke.png` 1920x1080; `COMMANDS.md`, `consistency_check.md`, `boot_final_1080p.png` and `bench_final_smoke.json` exist |

Observations that are no contradiction and are not listed as issues:

- **O-1.** The command for Mobile on D3D12 is written with the option `--rendering-method mobile` before the
  options `--resolution 1920x1080 --disable-vsync` in `docs/RENDERER_DECISION.md` section 1, in the task-log row
  of `00-renderer-selection` and in plan section 2.4, and after them in `docs/BENCHMARKING.md` section 5.2. The
  options are the same; both documents record runs that wrote valid results.
- **O-2.** `docs/TESTING_GUIDE.md` section 1 has a column "Result on 2026-12-22" with the totals of that day
  (8 suites, 70 tests). The column carries its date, and the commands of the table are still the valid ones;
  the present totals are in `docs/DEVELOPMENT_STATUS.md`.

## 3. Task ledger and review records (for gate criterion G5)

Printed by the probe from `development/autonomy/tasks.json` and `development/autonomy/reviews/*.json`
(`LEDGER` and `REVIEW_RECORD` lines of the output file).

| Task | Kind, class | Major | Status | Commit | Review verdicts (reviewed snapshot, record) |
|---|---|---|---|---|---|
| `PLAN-00` | plan, F0 | no | PASSED | `324716b` | none scheduled |
| `00-repo-audit` | build, F0 | no | PASSED | `6aa656f` | none scheduled |
| `00-visual-reference-map` | build, F2 | no | PASSED | `3ab7e8a` | none scheduled |
| `00-technical-plan` | build, F0 | yes | PASSED | `4738bc3` | `REV-00-technical-plan`: NEEDS_FIX at `dfe532c` (`development/autonomy/reviews/REV-00-technical-plan-1.json`, 7 criteria PASS, 1 FAIL, 2 issues), then PASS at `db960dd` (`REV-00-technical-plan-2.json`, 8 PASS) after the repair `00-technical-plan-fix1-1` (repair, PASSED) |
| `00-executable-baseline` | build, F0 | yes | PASSED | `7438bb0` | `REV-00-executable-baseline`: PASS at `297de51` (`REV-00-executable-baseline-1.json`, 11 PASS, 1 N/A) |
| `00-benchmark-harness` | build, F2 | yes | PASSED | `dc2d171` | `REV-00-benchmark-harness`: PASS at `e850566` (`REV-00-benchmark-harness-1.json`, 10 PASS) |
| `00-renderer-selection` | build, F2 | yes | PASSED | `6642d28` | `REV-00-renderer-selection`: PASS at `197a8df` (`REV-00-renderer-selection-1.json`, 10 PASS, 2 N/A) |
| `00-performance-baseline` | build, F2 | yes | PASSED | `de0d621` | `REV-00-performance-baseline`: PASS at `7daf8f9` (`REV-00-performance-baseline-1.json`, 8 PASS) |
| `00-status-docs` | build, F0 | no | RUNNING (this task, session 4) | none yet | none scheduled |
| `GATE-00` | gate, F2 | no | PENDING | none | the gate review itself |

All six record files exist and are marked `valid` true; every record of a PASS verdict lists 0 issues. Phase
`00` is `OPEN` in the ledger. The ledger holds 36 tasks: the 16 above (with the five review tasks and the
repair), and `PLAN-01` to `GATE-10`, all `PENDING`. It holds a review task for each of the five major builds and
for no other task of Phase 00, and no follow-up task for an entry of `docs/KNOWN_ISSUES.md`.

## 4. Search for future-backlog scope, extra maps or modes

Patterns (case-insensitive; exact text in the script and the output file):

| Name | Pattern | Hits |
|---|---|---|
| backlog | `10_FUTURE_BACKLOG\|future[- ]backlog\|\bbacklog\b` | 13 |
| campaign | `Road to Glory\|\bcareer\b\|\bcampaign\b\|\bstory\b` | 4 |
| economy_and_services | `\bendless\b\|ranked\|matchmaking\|battle pass\|microtransaction\|cosmetic shop\|persistent currenc\|dedicated server\|host migration\|open[- ]world\|\bhub\b` | 2 |
| parked_features | `\breplays?\b\|highlight\|Perfect Launch\|boot customi[sz]ation\|\bmastery\b\|rivalr\|team identit\|long-term cosmetic` | 22 |
| extra_maps | `(second\|third\|additional\|new\|more\|extra\|other\|multiple\|further\|future\|next) (map\|maps\|circuit\|circuits\|venue\|venues\|track\|tracks)\b\|seven separate maps` | 5 |
| extra_modes | `(extra\|additional\|new\|optional\|other\|more\|further\|future) (game )?modes?\b\|time trial\|battle mode\|\bco-?op\b\|split[- ]screen\|team (mode\|race)` | 2 |

All 48 hits were read by the worker in the probe output (each with 160 characters of context on both sides).
The 40 hits of the first run are unchanged; the 8 new ones are all in the rewritten
`docs/DEVELOPMENT_STATUS.md`. `README.md` and `docs/KNOWN_ISSUES.md` have no hit.

- **Statements that defer or exclude (26 hits).** `docs/ARCHITECTURE.md` line 667 ("Nothing from
  `10_FUTURE_BACKLOG.md` is designed here"); `docs/ART_ASSET_PLAN.md` lines 151, 219 (two hits), 248 (three
  hits), 262 and 347 (rows headed "Not part of this slice"); `docs/DEVELOPMENT_ROADMAP.md` lines 151 and 153
  (section "Future backlog": "deferred, needs ..."); `docs/VISUAL_REFERENCE_MAP.md` lines 559 ("Nothing. It is
  not part of this slice") and 563 (quoted prohibitions of the pack); `docs/plans/PHASE_00.md` lines 26 (two
  hits, the text of criterion G8) and 489 (list "Out of scope for Phase 00"); `docs/TECHNICAL_PLAN.md` lines
  101 ("rejected, out of scope (no dedicated servers, MASTER 17)") and 146 ("This decision plans no replay
  feature for players"). **New, `docs/DEVELOPMENT_STATUS.md` (8 hits):** line 124, row G8 of the matrix (four
  hits: the text of the criterion, "no future-backlog scope, extra maps or modes", and the sentence that
  describes this search); line 178, "Next steps" ("Nothing of `10_FUTURE_BACKLOG.md` is planned or started,
  and the approved scope stays one map, Metro Madness"); line 207, the row of this task in the task log (three
  hits in one sentence: "none presents future-backlog scope, an extra map or an extra mode as planned work").
- **The same word with another meaning (22 hits).** "Replay" as the re-simulation of stored inputs on a client
  after a correction, which is part of the prediction and reconciliation that 05 requires for Phase 05, not the
  parked replay and highlight feature: `docs/ARCHITECTURE.md` lines 74, 155, 208, 318, 333, 481 and 656;
  `docs/TECHNICAL_PLAN.md` lines 142, 190, 197, 231, 232, 247, 874, 917 and 918 (two hits). "Measurement
  campaign": `docs/PERFORMANCE_REPORT.md` lines 3 and 5. Quoted titles of pitch pages ("rivalries", "story"):
  `docs/VISUAL_REFERENCE_MAP.md` lines 77, 165 and 176.

**Result: no future-backlog item, no extra map and no extra mode is presented as planned work in the 16
documents, as far as these patterns reach.** Limit: a backlog item described in words that no pattern holds
would not be found.

## 5. Contradictions and stale statements in documents outside this task's scope

Not edited (outside the write scope). Each is listed in `docs/KNOWN_ISSUES.md` section D. None changes a
decision, a budget or a measured value.

| # | Document | Finding | How it was established | Listed as |
|---|---|---|---|---|
| C-1 | `docs/ARCHITECTURE.md` | The status line and sections 1.1, 1.2 and 5 describe the state of 2026-12-22: the test harness, the boot scene and the benchmark harness are "not implemented", and `scripts/boot/user_args.gd` is not listed | Reported by the review record `development/autonomy/reviews/REV-00-executable-baseline-1.json` and by the task-log row of `00-executable-baseline`; the lines were read in session 2; a search in session 4 finds the column "State on 2026-12-22" (line 44) and "State on 2026-12-22: **every module is not implemented.**" (line 625) | KI-032 |
| C-2 | `docs/TECHNICAL_PLAN.md`, TD-018 | The entry carries no note "superseded by TD-023" or "exception TD-022 / TD-025", although TD-022, TD-023 and TD-025 each change one of its sentences and section 0 asks for such a note | TD-018 and TD-022, TD-023, TD-025 read in sessions 1 and 2 | KI-033 |
| C-3 | `docs/TECHNICAL_PLAN.md`, section 6 | The row "Export templates and a way to start an exported build" says "not yet exercised by a worker (A-012)". The table is headed "Status on 2026-12-22"; since 2026-12-23 A-042 supersedes A-012 and records an export and 36 starts of an exported build | Lines 938 and 941 found again by a search in session 4; A-012 carries the note "Superseded by A-042" (line 47) | KI-034 |
| C-4 | `docs/TECHNICAL_PLAN.md`, section 4 | The row "Project preservation" names the additions TD-010 and TD-012 and not TD-021 (the main scene), which the suite also asserts | Line 888 read in session 1; the suites of `tests/project/` pass (`COMMANDS.md` section 14.9) | KI-034 |
| C-5 | `docs/DEVELOPMENT_ROADMAP.md` | The state columns of sections 1, 3 and 4 are headed "State on 2026-12-22" (lines 38, 109 and 139): section 2 shows the tasks after `00-technical-plan` as not started, and section 3 shows `docs/TESTING_GUIDE.md`, `docs/PERFORMANCE_REPORT.md` and `docs/PERFORMANCE_BUDGETS.md` as "Does not exist" (lines 123, 125 and 126) and says below the table that `docs/BENCHMARKING.md` and `docs/RENDERER_DECISION.md` do not exist yet (lines 130 and 131). All five exist. Section 6 of the roadmap says that a gate changes the state columns | Read in session 2; the headings found again by a search and lines 103 to 131 read again in session 4 | KI-035 |
| C-6 | `docs/PERFORMANCE_REPORT.md`, entry 1 section 14 | The last row says "Independent review of this entry: **Not done yet**" (line 664). `development/autonomy/reviews/REV-00-performance-baseline-1.json` records a PASS verdict for snapshot `7daf8f9` | Line found by a search in session 4; the record is printed by the probe (`REVIEW_RECORD` line) | KI-036 |
| C-7 | `docs/RENDERER_DECISION.md`, section 13 | "The decision has not been reviewed independently yet" (line 620). `development/autonomy/reviews/REV-00-renderer-selection-1.json` records a PASS verdict for snapshot `197a8df` | Line found by a search in session 4; the record is printed by the probe | KI-037 |

Not contradictions under the register rules (an entry is never rewritten; a later entry supersedes or confirms
it): TD-016 has the status "Pending task `00-renderer-selection`" and is confirmed by TD-026; the consequences
of TD-025 call A-029 unverified, and A-029 carries the note "Superseded by A-043".

**Outside the 16 documents, found while row G5 was written:** `development/autonomy/DECISIONS.md` words the
review rule in two ways. D-008: "Every major build and every O/S build gets an independent Fable max review."
D-027 (added by commit `082a925`), under "Unchanged": "Every task still gets an independent Fable max review"
and "No controller change". The ledger holds review tasks for the five major builds of Phase 00 only (section
3). Not edited: a worker never edits a decision. Listed as KI-041; row G5 of the gate-readiness matrix quotes
both entries.

## 6. Contradictions found in the three files of this task's scope, and how they were fixed

| File | Finding (session 1) | Fix |
|---|---|---|
| `docs/DEVELOPMENT_STATUS.md` | The summary said that Phase 00 was in progress and that task 8 had not started; the environment table was dated 2026-12-18; four task-log rows ended with "has not been reviewed independently yet" and the row of `00-technical-plan-fix1-1` said "The repair has not been reviewed again yet", although the ledger records a PASS verdict for each | The head was rewritten (summary, what exists, verified environment, final verification, captures and links, gate-readiness matrix, known issues and external dependencies, next steps); the old head was removed with `cut_old_head.gd` (`COMMANDS.md` section 15.4). The task-log rows are kept as the records of their day: a table above the rows names the statements that later tasks changed, and each of the five rows carries a bracketed note with the verdict record |
| `docs/KNOWN_ISSUES.md` | KI-015 (UI base size) and KI-016 (no main scene, no tests) were OPEN although task `00-executable-baseline` resolved both; KI-004 said that nothing is agreed, while D-025 names the hardware classes as a delegated assumption; KI-010 called the update mode unknown, while D-024 pins a private engine copy; KI-001 and KI-002 had the status RESOLVED among the open entries | Consolidated: one table row for each issue with description, impact, status (BLOCKED, UNVERIFIED or OPEN), what unblocks it and the owning phase; the four resolved entries stand apart in section E with their evidence; KI-004, KI-010, KI-013, KI-014, KI-022, KI-026 and KI-030 were brought up to date; KI-032 to KI-041 are new; no entry was removed. 41 entries: 6 BLOCKED, 8 UNVERIFIED, 23 OPEN, 4 resolved |
| `README.md` | No contradiction; it lacked the commands and the links | The twelve original lines are kept; the state, the import, run, test and benchmark commands and links to the 15 other documents and to the decision log were added |

## 7. What this check does not show

- That the content of a document is right. The documents of the other tasks were written and checked by their
  tasks and reviewed where the ledger marks the task as major; this check compares them with each other and with
  the reference values of section 1.
- Anything about the 55 path tokens in planned or git-ignored areas, which were listed and not read one by one.
- A backlog item, an extra map or an extra mode that is described in words outside the six pattern groups.
