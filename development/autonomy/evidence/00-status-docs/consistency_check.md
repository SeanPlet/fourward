# Cross-document consistency check of task `00-status-docs`

**State: session 1 of the task (2026-12-23, HEAD `de0d621`). This is the check of the documents as they were
before `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md` and `README.md` were rewritten. Section 7 lists what
is still owed: the fixes in those three files and the re-run of the probe on the final documents.**

## 1. Method

- Documents checked (16): `README.md`, the 14 files `docs/*.md` and `docs/plans/PHASE_00.md`.
- Instrument: `consistency_probe.gd` in this folder, run with
  `tools/dev/godot --headless -s res://development/autonomy/evidence/00-status-docs/consistency_probe.gd`
  (exit status 0, `CONSISTENCY_PROBE_DONE documents=16 output_lines=496`). It reads files inside the repository
  only and writes its complete record to `consistency_probe_output.txt` in this folder. Every search pattern is
  a constant at the top of the script and is repeated in the output file.
- Reference values: the banner of `tools/dev/godot` and the context record of `bench_final_smoke.json` of this
  session (engine, hardware), `project.godot` (renderer), the two budget files in `resources/benchmark/`, the
  task ledger `development/autonomy/tasks.json` (task ids), the file list of `tools/dev/` (wrappers).
- The probe finds strings. Whether a statement is right was judged by the worker from the printed lines; what
  was read and what was not is said in each row.

## 2. Results

| Subject | Pattern or source | Result |
|---|---|---|
| Engine version | `4\.\d+[.\-](?:stable\|dev\|beta\|rc)...`, `Godot \d\.\d+` | Four forms, no other version: `4.8.stable.steam.6b1d9928d` (the binary, 8 times), `4.8-stable (steam)` (the engine's own version text of the editor build, 5), `4.8-stable (official)` (the exported release build, 3), `4.8.stable` (the export templates, 6); "Godot 4.8" 6 times. They name the same engine. **Consistent** |
| Reference PC | CPU, GPU, RAM, OS, driver, display and core patterns | `i7-8700K` (7 documents), `RTX 3080 Ti` (8), `34,289,475,584` bytes (7), `10.0.19045` or `build 19045`, driver `32.0.16.2147` (NVIDIA `621.47`), `2560x1440` at `165.08 Hz` (once rounded to `165 Hz`), `12 logical cores`: equal to the context record of this session's benchmark run. The other hardware names (`Ryzen 5 3600`, `i5-10400`, `RTX 3060`, `RX 6600`, `GTX 1650`, `GTX 1060`, 16 GB, 8 GB, 6 GB) appear in `docs/PERFORMANCE_BUDGETS.md` and `docs/TECHNICAL_PLAN.md` only and are the classes of D-025. **Consistent** |
| Renderer decision | `project.godot`; the four configuration names; switch wording | `project.godot` selects the D3D12 driver and carries the feature `Forward Plus`; no rendering-method override. Three lines use switch wording, all read: `docs/RENDERER_DECISION.md` line 484 ("would have selected Mobile on D3D12. What stops the switch is the capability condition"), line 548 ("Forward+ on D3D12 (selected)") and `docs/TECHNICAL_PLAN.md` line 806 (alternative "Selecting Mobile ...: rejected"). No document says that another configuration was selected. **Consistent** |
| Frame-time targets | `8\.3\d* ms`, `16\.6\d* ms`, `4\.165\d* ms`, `at least \d+ FPS`, `120 FPS`, `60 FPS` | `8.33 ms` (16 times), `16.67 ms` (4), `4.165 ms` (17), "at least 90 FPS" (3), "at least 50 FPS" (3). `8.333 ms` and `16.667 ms` appear in `docs/BENCHMARKING.md` only, as bounds of the frame-time histogram (its section 3.2 explains them). No other target value. **Consistent** |
| Budget numbers | The limits of `budget_09_reference_targets.json` (2) and `budget_phase00_greybox_scene.json` (17), searched as text with and without thousands separators | Every limit value is found in `docs/PERFORMANCE_BUDGETS.md`. Limit of this check: for the small values (1, 9, 13, 38) a text search proves nothing; the large values (397, 414, 209,811, 236,420, 1,887, 3,020, 330,371,072, 377,622,528, 352, 3,241, 159, 4.165) are meaningful. The comparison tool was also run against both files (`COMMANDS.md` section 7). **Consistent** |
| Paths | Backticked tokens under the repository's folders and root files; existence | 565 distinct path tokens checked. 9 are missing where a path must exist, none of them wrong: seven living documents that later phases own (`docs/GAME_DESIGN.md`, `MULTIPLAYER_SETUP.md`, `UPGRADE_CATALOG.md`, `TRACK_SEGMENT_GUIDE.md`, `FLOW_SYSTEM.md`, `BROADCAST_AND_COMMENTARY.md`, `BALANCE_NOTES.md`; named in `docs/DEVELOPMENT_ROADMAP.md`, the last also in `docs/TECHNICAL_PLAN.md`), the placeholder `docs/plans/PHASE_nn.md`, and a test id written with `::` in `docs/TESTING_GUIDE.md`. 55 more tokens lie in planned or git-ignored areas (`assets/`, `addons/`, `asset_sources/`, planned folders of `scripts/`, `scenes/`, `resources/`, `builds/`); they are listed in the output file and were **not read one by one**. In the three files of this task's scope every path existed (README 5 of 5, status 63 of 63, known issues 25 of 25) |
| Task ids | `(REV-)?00-<slug>`, `PLAN-nn`, `GATE-nn` against the ledger | 12 distinct ids used in the documents, **none unknown to the ledger** |
| Command forms | `tools/dev/<name>` against the files of `tools/dev/` | Ten wrappers named (`godot`, `import`, `run_tests`, `capture`, `godot_docs`, `export`, `run_build`, `blender`, `ffmpeg`, `ffprobe`), all exist. The probe line `tools/dev/paths exists=false` is an artefact: the documents name the helper file `tools/dev/paths.sh`, which exists. The distinct command forms per document are in the output file (`COMMAND_FORM` lines) and were **not compared one by one in session 1** |
| Document links | `docs/<name>.md` and Markdown link targets | 119 checked, 9 missing: the same seven future living documents (8 mentions) and the placeholder. No link to a document of Phase 00 is broken |
| Living documents of MASTER section 16 | Existence | 9 of 16 exist: `README.md`, `docs/ARCHITECTURE.md`, `DEVELOPMENT_ROADMAP.md`, `DEVELOPMENT_STATUS.md`, `ASSET_LICENSES.md`, `TESTING_GUIDE.md`, `KNOWN_ISSUES.md`, `PERFORMANCE_REPORT.md`, `PERFORMANCE_BUDGETS.md`. The other seven are assigned to later phases by `docs/DEVELOPMENT_ROADMAP.md` section 3 |
| Captures of this task | `Image.load_from_file` | `boot_final_1080p.png` 1920x1080, `bench_final_smoke.png` 1920x1080 |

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
| `00-status-docs` | build, F0 | no | RUNNING (this task) | none yet | none scheduled |
| `GATE-00` | gate, F2 | no | PENDING | none | the gate review itself |

All six record files exist and are marked `valid` true; every record of a PASS verdict lists 0 issues. Phase
`00` is `OPEN` in the ledger.

## 4. Search for future-backlog scope, extra maps or modes

Patterns (case-insensitive; exact text in the script and the output file):

| Name | Pattern | Hits |
|---|---|---|
| backlog | `10_FUTURE_BACKLOG\|future[- ]backlog\|\bbacklog\b` | 9 |
| campaign | `Road to Glory\|\bcareer\b\|\bcampaign\b\|\bstory\b` | 4 |
| economy_and_services | `\bendless\b\|ranked\|matchmaking\|battle pass\|microtransaction\|cosmetic shop\|persistent currenc\|dedicated server\|host migration\|open[- ]world\|\bhub\b` | 2 |
| parked_features | `\breplays?\b\|highlight\|Perfect Launch\|boot customi[sz]ation\|\bmastery\b\|rivalr\|team identit\|long-term cosmetic` | 22 |
| extra_maps | `(second\|third\|additional\|new\|more\|extra\|other\|multiple\|further\|future\|next) (map\|maps\|circuit\|circuits\|venue\|venues\|track\|tracks)\b\|seven separate maps` | 2 |
| extra_modes | `(extra\|additional\|new\|optional\|other\|more\|further\|future) (game )?modes?\b\|time trial\|battle mode\|\bco-?op\b\|split[- ]screen\|team (mode\|race)` | 1 |

All 40 hits were read by the worker in the probe output (each with 160 characters of context on both sides):

- **Statements that defer or exclude (18 hits).** `docs/ARCHITECTURE.md` line 667 ("Nothing from
  `10_FUTURE_BACKLOG.md` is designed here"); `docs/ART_ASSET_PLAN.md` lines 151, 219 (two hits), 248 (three
  hits), 262 and 347 (rows headed "Not part of this slice"); `docs/DEVELOPMENT_ROADMAP.md` lines 151 and 153
  (section "Future backlog": "deferred, needs ..."); `docs/VISUAL_REFERENCE_MAP.md` lines 559 ("Nothing. It is
  not part of this slice") and 563 (quoted prohibitions of the pack); `docs/plans/PHASE_00.md` lines 26 (two
  hits, the text of criterion G8) and 489 (list "Out of scope for Phase 00"); `docs/TECHNICAL_PLAN.md` lines
  101 ("rejected, out of scope (no dedicated servers, MASTER 17)") and 146 ("This decision plans no replay
  feature for players").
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

Not edited (outside the write scope). To be listed in `docs/KNOWN_ISSUES.md` by this task.

| # | Document | Finding | How it was established |
|---|---|---|---|
| C-1 | `docs/ARCHITECTURE.md` | Sections 1.1, 1.2, 1.3, 2.3 and 5 still describe the test harness and the boot scene as not existing, and `scripts/boot/user_args.gd` is not listed | Reported by the review record `development/autonomy/reviews/REV-00-executable-baseline-1.json` and by the task-log row of `00-executable-baseline`. **Not re-read in session 1**: confirm with a search before listing |
| C-2 | `docs/TECHNICAL_PLAN.md`, TD-018 | The entry carries no note "superseded by TD-023" or "exception TD-022 / TD-025", although TD-022, TD-023 and TD-025 each change one of its sentences and section 0 asks for such a note | TD-018 (lines 552 to 569) and TD-022, TD-023, TD-025 read in session 1 |
| C-3 | `docs/TECHNICAL_PLAN.md`, section 6 | The row "Export templates and a way to start an exported build" says "not yet exercised by a worker (A-012)". The table is dated 2026-12-22; since 2026-12-23 A-042 records an export and 36 starts of an exported build | Line 941 and A-042 (line 77) read in session 1 |
| C-4 | `docs/TECHNICAL_PLAN.md`, section 4 | The row "Project preservation" names the additions TD-010 and TD-012 and not TD-021 (the main scene), which the suite also asserts | Line 888 read; the suite `tests/project/` passed in this session |

Not contradictions under the register rules (an entry is never rewritten; a later entry supersedes or confirms
it): TD-016 has the status "Pending task `00-renderer-selection`" and is confirmed by TD-026; the consequences
of TD-025 call A-029 unverified, and A-029 carries the note "Superseded by A-043".

## 6. Contradictions found in the three files of this task's scope (to be fixed by this task)

| File | Finding |
|---|---|
| `docs/DEVELOPMENT_STATUS.md` | The summary says that Phase 00 is in progress and that task 8 has not started; the environment table is dated 2026-12-18; five task-log rows end with "has not been reviewed independently yet" although the ledger records a PASS verdict for each; the row of `00-technical-plan-fix1-1` says "The repair has not been reviewed again yet" |
| `docs/KNOWN_ISSUES.md` | KI-015 (UI base size) and KI-016 (no main scene, no tests) are OPEN although task `00-executable-baseline` resolved both (TD-010, TD-021; 142 tests pass); KI-004 says that nothing is agreed, while D-025 names the midrange and lower-spec classes as a delegated assumption (the owner's own agreement stays open); KI-010 calls the update mode unknown, while D-024 pins a private engine copy for the mission; KI-001 and KI-002 have the status RESOLVED, which is not one of the three statuses that the consolidated file uses for open entries |
| `README.md` | No contradiction; it lacks the commands and the links that this task adds |

## 7. Still owed (next session)

1. Fix section 6 in the three files; list C-1 to C-4 in `docs/KNOWN_ISSUES.md`; confirm C-1 by a search first.
2. Compare the command forms of the rewritten `README.md` and `docs/DEVELOPMENT_STATUS.md` with
   `docs/TESTING_GUIDE.md` section 1 and `docs/BENCHMARKING.md` sections 5.2, 9 and 12.
3. Re-run the probe on the final documents, replace the note at the top of this file by the final state, and
   record the final numbers (paths of the three files, links, scope hits).
