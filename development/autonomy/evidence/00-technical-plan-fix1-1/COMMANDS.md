# Commands of task 00-technical-plan-fix1-1

Every command was run from the repository root. Output is copied from the tool result. Session 1 ran on
2026-12-22 at HEAD `f5c0906b9483c9d7ad4ee0129a183f7afa1579a7`. Session 2 ran on the same day at the same HEAD
and finished the repair: sections 3 to 9. Files of this folder: this log; `phase_tables_probe.gd`, the probe
that compares the phase tables of `docs/ARCHITECTURE.md`; `phase_tables_probe_output.txt`, its complete output;
`typing_probe.gd`, which compiles the two scripts of this folder under the typing level of TD-012 (section 10).
Session 3 ran on the same day at the same HEAD, edited no document and ran every check again: section 11.

## 1. Session 1: state before any edit

Command: `git rev-parse HEAD`

```
f5c0906b9483c9d7ad4ee0129a183f7afa1579a7
```

Exit status: 0.

Command: `git cat-file -t dfe532c5b060f8a87076c2a1fd2662dc429c42d9` (the snapshot that the review names)

```
commit
```

Exit status: 0.

Command: `git status --short --untracked-files=all`

Exit status: 0. Excerpt: the lines of the files that this task may write or must compare. The other lines were the
supervisor's ledgers and reports, the reviewer's evidence folder, handover and verdict file.

```
 M docs/DEVELOPMENT_STATUS.md
?? development/autonomy/evidence/00-technical-plan/COMMANDS.md
?? development/autonomy/evidence/00-technical-plan/api_checks.md
?? development/autonomy/evidence/00-technical-plan/api_names_probe.gd
?? development/autonomy/evidence/00-technical-plan/api_names_probe_output.txt
?? development/autonomy/evidence/00-technical-plan/interface_probe.gd
?? development/autonomy/evidence/00-technical-plan/interface_probe_generated.txt
?? development/autonomy/evidence/00-technical-plan/own_scripts_probe.gd
?? development/autonomy/evidence/00-technical-plan/plan_probe.gd
?? development/autonomy/evidence/00-technical-plan/settings_order_probe.godot
?? development/autonomy/evidence/00-technical-plan/untyped_fixture.gd
?? development/autonomy/handovers/00-technical-plan.md
?? docs/ARCHITECTURE.md
?? docs/DEVELOPMENT_ROADMAP.md
?? docs/TECHNICAL_PLAN.md
```

Command: `git ls-tree -r -l dfe532c5b060f8a87076c2a1fd2662dc429c42d9 -- docs/ARCHITECTURE.md docs/TECHNICAL_PLAN.md docs/DEVELOPMENT_ROADMAP.md docs/DEVELOPMENT_STATUS.md development/autonomy/evidence/00-technical-plan`

```
100644 blob a3ee4302e1dcf05215aaf42487bab6bdcb0547be   35094	development/autonomy/evidence/00-technical-plan/COMMANDS.md
100644 blob 1fc690fb1ced0a1d0c3716c2610eb312d449cc4f   18128	development/autonomy/evidence/00-technical-plan/api_checks.md
100644 blob 8c22f609ca95d10d899d7484cacc6c9963e4f769    5935	development/autonomy/evidence/00-technical-plan/api_names_probe.gd
100644 blob efef39d7bf7f14c91129c1929677db91e82bb910    3932	development/autonomy/evidence/00-technical-plan/api_names_probe_output.txt
100644 blob 00431130e640b3e39bd7fcd288747a2cb4c1bf52    5624	development/autonomy/evidence/00-technical-plan/interface_probe.gd
100644 blob 6b0ff696df023b65aafc05d726a67acd890b5bed    8505	development/autonomy/evidence/00-technical-plan/interface_probe_generated.txt
100644 blob 55e1526afa29d63a4dc6161d8add48447da7a395    3058	development/autonomy/evidence/00-technical-plan/own_scripts_probe.gd
100644 blob df60710f7141273770567ac1fd39c808ff4f818a    8121	development/autonomy/evidence/00-technical-plan/plan_probe.gd
100644 blob 8118a9aad23fd97aaf596da3451f2aa6b2c47d6b     838	development/autonomy/evidence/00-technical-plan/settings_order_probe.godot
100644 blob 45480e995b80721608747c978bbc79b9eb57513e     129	development/autonomy/evidence/00-technical-plan/untyped_fixture.gd
100644 blob c8969deedb55ae1c0969cfd3b0c32f5d5b04ccdd   47380	docs/ARCHITECTURE.md
100644 blob 18752759ebbd8880a54be4f9d9098401b86e4505   19802	docs/DEVELOPMENT_ROADMAP.md
100644 blob 1ae7e903e5b75d15b200312c13a829a20c28e5d2   16285	docs/DEVELOPMENT_STATUS.md
100644 blob 3bf02b71c6c8c1141294774e2adabe2b99abd1d1   72971	docs/TECHNICAL_PLAN.md
```

Exit status: 0. These are the blob ids and sizes of the reviewed files.

Command: `git diff --stat dfe532c5b060f8a87076c2a1fd2662dc429c42d9:docs/ARCHITECTURE.md docs/ARCHITECTURE.md`

No output. Exit status: 0. The command compares the blob of the snapshot with the working file. Before the first
edit of this task the working file was identical to the reviewed one.

A command that does not help: `git diff --stat dfe532c5b060f8a87076c2a1fd2662dc429c42d9 -- docs development/autonomy/evidence/00-technical-plan development/autonomy/handovers/00-technical-plan.md`
exited with status 0 and listed every untracked file of the task as deleted in full (for example
`docs/ARCHITECTURE.md | 661 ---`), because git does not compare untracked files in that form. Its output is not
evidence of a change. `docs/DEVELOPMENT_STATUS.md`, which is tracked, was not in its list: it was identical to
the snapshot.

## 2. Session 1: edits made, and what was not run

Four edits were made with the Edit tool; each one reported success:

1. `docs/ARCHITECTURE.md` section 1.3: the row of `scenes/obstacles`, `scenes/pickups` became two rows
   (`scenes/obstacles`, first phase 01; `scenes/pickups`, first phase 04).
2. `docs/ARCHITECTURE.md` section 1.3: the "First phase" cell of the `assets/...` row.
3. `docs/TECHNICAL_PLAN.md` section 3, row 09, evidence cell: "Captures C01 to C18 with state variants, and the
   sampled sequences V01 and V02; ...".
4. `docs/TECHNICAL_PLAN.md` section 3, row 10, evidence cell: "Capture C19 (tutorial with a contextual prompt);
   ...".

**Not run in session 1 after these edits:** `interface_probe.gd`, `api_names_probe.gd`, `tools/dev/import`,
`tools/dev/run_tests`, the diffs against the snapshot and the closing `git status`. Session 1 stopped at the
supervisor's request before the remaining edits of `docs/ARCHITECTURE.md` (sections 1.3, 2.2, 2.3 and 5) were
made. The remaining steps are listed in `development/autonomy/handovers/00-technical-plan-fix1-1.md`.

## 3. Session 2: state at the start

Command: `git status --short`

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RECOVERY_MANIFEST.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/reports/FINAL_REPORT.md
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
?? development/autonomy/QUALITY_ISSUES.json
?? development/autonomy/evidence/00-technical-plan-fix1-1/
?? development/autonomy/evidence/00-technical-plan/
?? development/autonomy/evidence/REV-00-technical-plan/
?? development/autonomy/handovers/00-technical-plan-fix1-1.md
?? development/autonomy/handovers/00-technical-plan.md
?? development/autonomy/handovers/REV-00-technical-plan.md
?? development/autonomy/reports/DAILY-2026-12-20.md
?? development/autonomy/reports/DAILY-2026-12-21.md
?? development/autonomy/reports/DAILY-2026-12-22.md
?? development/autonomy/reviews/
?? docs/ARCHITECTURE.md
?? docs/DEVELOPMENT_ROADMAP.md
?? docs/TECHNICAL_PLAN.md
```

Exit status: 0.

Command: `ls -R development/autonomy/evidence/00-technical-plan-fix1-1 development/autonomy/evidence/00-technical-plan development/autonomy/evidence/REV-00-technical-plan development/autonomy/reviews`

Exit status: 0. It listed file names only: this folder held `COMMANDS.md`; the builder's folder its ten files;
the reviewer's folder `REVIEW.md`, four probe scripts and `rev_settings_order.godot`; the review folder
`REV-00-technical-plan-1.json`.

Command: `git diff dfe532c5b060f8a87076c2a1fd2662dc429c42d9:docs/ARCHITECTURE.md docs/ARCHITECTURE.md`

Exit status: 0. Two hunks, both in section 1.3: the row of `scenes/obstacles` and `scenes/pickups` replaced by
two rows, and the first-phase cell of the `assets/...` row. These are edits 1 and 2 of section 2.

Command: `git diff dfe532c5b060f8a87076c2a1fd2662dc429c42d9:docs/TECHNICAL_PLAN.md docs/TECHNICAL_PLAN.md`

Exit status: 0. One hunk: rows 09 and 10 of section 3, changed in their last cell only. These are edits 3 and 4
of section 2.

## 4. Session 2: what was read before the remaining edits

No command. With the Read and Grep tools: the review verdict and the reviewer's `REVIEW.md`;
`docs/ARCHITECTURE.md` in full; `05_IMPLEMENTATION_PHASES.md` and `04_MULTIPLAYER_AND_MATCH_FLOW.md` of the pack
in full; section 3 of `docs/TECHNICAL_PLAN.md`; section 3.3 and 3.4 of `docs/VISUAL_REFERENCE_MAP.md`;
section 12 of `docs/ART_ASSET_PLAN.md`; the builder's two probe scripts. What they gave:

- ISS-2: the map assigns C19 to Phase 10, C18 to 09, V01 to "07 and 09" and V02 to 09; C01 to C17 have their
  final evidence in Phase 09 except C08, which has it in 08. The cells of session 1 follow the wording that the
  review expects. Row 07 does not name V01; it was not changed, because the finding limits the repair to rows 09
  and 10.
- ISS-1, the phases added to section 5. Race 05: 05 lists "start/countdown, race end" for Phase 05, and 04
  says "Start on shared future authoritative tick". Interface 05: section 1.3 gives the menu, lobby and results
  scenes the first phase 05, and the art plan says for Phase 05 "No new art (lobby and network screens use the
  skeleton)". Networking and session 07 and 09 for LobbyManager: 05 lists "character selection, AI difficulty"
  for Phase 07 and "Paddock menu, lobby" for Phase 09; 04 gives the lobby "optional AI fill to four total" and
  the host settings.

## 5. Session 2: edits

All in `docs/ARCHITECTURE.md`, with the Edit tool; each reported success.

1. Section 1.3: first-phase cell of the `tests/<area>` row.
2. Section 2.2: the two lines of the introduction; the phase cells of the rows "PlayerController /
   MovementComponent" and "Momentum / FlowComponent".
3. Section 2.3: the introduction line; the phase cells of Camera, Interface, Debug tools, Capture fixtures and
   Benchmark harness.
4. Section 5: a new paragraph after the introduction; the header and separator rows (new column "Systems
   (sections 2.2 and 2.3)"); one new cell in each of the 23 rows; new phase cells and texts in the rows Movement
   and collision, Race, Application shell and driver, Interface, FLOW and skills, Networking and session.
5. After the first probe runs and a full reading of the diff, two changes of wording: in the `scenes/pickups`
   row of section 1.3 "are simulation data" became "are part of the simulation"; in the new paragraph of
   section 5 the sentence about the column "Systems" now says "the systems of section 2.2 and the modules of
   section 2.3".

Compared with the design that session 1 left in the handover: the same cells and lists. Two differences of
wording: the new paragraph of section 5 is phrased in shorter sentences, and the text of Movement and collision
says "swept collision against obstacle proxies", so that section 5 names obstacles in Phase 01, where section
1.3 puts `scenes/obstacles` and `resources/obstacles`.

In `docs/DEVELOPMENT_STATUS.md`: the row `00-technical-plan-fix1-1` in the Phase 00 task log and the "Last
updated" line. In the builder's `COMMANDS.md`: one sentence in the introduction, notes in sections 8, 8.1 and
8.2, and the new section 12.

## 6. Session 2: probes

Every probe was run twice: after edit 4 and after edit 5. The two runs of each probe printed the same lines.
The outputs below are those of the second run; no document was edited after it.

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe.gd`

Exit status: 0. Complete output: `phase_tables_probe_output.txt` in this folder. Its summary lines:

```
SYSTEMS in_2_2=23 in_2_3=11 compared=34 equal=34
MODULES rows=23 with_brackets=5 union_equal=5 with_an_entry_per_phase=14 entries_equal=14
FOLDERS by_folder_column=36 equal=36 by_content=13 equal=13 cells_in_words=2 not_compared=0 
CONTROL camera_cell_of_2_3_back_to_01 text_changed=true mismatches=1 found=true
CONTROL interface_row_of_5_without_05 text_changed=true mismatches=4 found=true
CONTROL pickups_folder_of_1_3_back_to_01 text_changed=true mismatches=1 found=true
PHASE_TABLES_PROBE_OK failures=0 controls_found=3
```

What the probe does not show: that a phase is the right one (section 4 says what that was read against); the
two first-phase cells that are words (`assets/...` and `tests/<area>`), which it prints and does not compare.
The table `CONTENT_FOLDERS` in the script, which maps 13 folders that no "Folder" cell of section 5 lists to a
module, is a choice of the author of the probe.

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/interface_probe.gd`

Exit status: 0. Complete output: section 12.2 of the builder's `COMMANDS.md`. Key lines:

```
BLOCKS found=12
GENERATED written=true file=res://development/autonomy/evidence/00-technical-plan/interface_probe_generated.txt lines=234
COMPILE project_untyped_level=0 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
CONTROL untyped_member_added compiles_with_untyped_declaration_2=false
INTERFACE_PROBE_OK
```

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/api_names_probe.gd`

Exit status: 0. Complete output: `development/autonomy/evidence/00-technical-plan/api_names_probe_output.txt`,
which the run wrote. First and last line:

```
API_NAMES_PROBE engine=4.8-stable (steam) backticked_tokens=840 documents=P:TECHNICAL_PLAN,A:ARCHITECTURE,R:DEVELOPMENT_ROADMAP
API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0
```

Counts: 15 flag-like, 14 settings, 0 unknown setting-like, 33 engine names, 3 annotations, 42 other capitalised,
79 lower-case. These are the numbers of the reviewed state, so `api_checks.md` needed no change.

The reviewer's probes that write no file, run unchanged as a regression check; each exited with status 0:

| Command | Lines of the output (the totals are those that the review records) |
|---|---|
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_docs_probe.gd -- a` | `COLLECTED backticked_tokens=840 gdscript_block_lines=214`; `ENGINE_NAMES count=75`; `ENGINE_NAMES_MISSING_IN_API_CHECKS count=1: data`; `SETTINGS count=14`; `SETTINGS_MISSING_IN_API_CHECKS count=0`; `FLAGS count=14`; `FLAGS_MISSING_IN_API_CHECKS count=0`; `WORDS_THAT_ARE_ENGINE_CLASS_NAMES count=34 not_in_api_checks=4: Environment{PA}, JSON{P}, Performance{P}, Shader{P}` |
| `... rev_docs_probe.gd -- b` | `PART_B_SUMMARY line_refs=37 line_refs_declaring_the_cited_name=35 setting_rows=21 setting_rows_declared_on_cited_line=21 cited_class_files=42 cited_class_files_missing=0` |
| `... rev_docs_probe.gd -- cd` | `QUOTES_SUMMARY P total=71` with 60 `PACK_EXACT`, `A total=19` with 14, `R total=36` with 30; `PHASE_ROWS total=11 verbatim_in_both=11`; `LIVING_DOCS in_master=16 rows_in_roadmap=16`; `SYSTEMS in_master=21 rows_in_architecture_2_2=21`; `LAYOUT_FOLDERS in_master=31 missing_in_architecture=0`; `ASSUMPTIONS rows=34`; `DECISIONS entries=20 with_all_six_fields=20`; `RISKS rows=16`; `PHASE_APPROACH rows=11`; `EXTERNAL_PREREQUISITES rows=9` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_interface_probe.gd` | `BLOCKS found=12`; `VARIANT_ABSTRACT project_level=0 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true`; `VARIANT_STUB` the same; `CONTROL untyped_member_added compiles_with_untyped_declaration_2=false`; `NOT_WHOLE_AT_60 count=2: 0.08 s = 4.8 -> 5, 0.16 s = 9.6 -> 10`; `REV_INTERFACE_PROBE_OK` |

Not run: `rev_snapshot_probe.gd` (it holds the blob ids of the reviewed snapshot and would report the three
changed files) and `rev_plan_facts_probe.gd` (it writes a file into the reviewer's folder).

## 7. Session 2: comparison with the reviewed snapshot

Each command has the form `git diff --stat dfe532c5b060f8a87076c2a1fd2662dc429c42d9:<path> <path>` and exited
with status 0. Run after the last probe run.

| Path | Output |
|---|---|
| `docs/ARCHITECTURE.md` | ` docs/ARCHITECTURE.md \| 83 ++++++++++++++++++++++++++++------------------------` and ` 1 file changed, 45 insertions(+), 38 deletions(-)` |
| `docs/TECHNICAL_PLAN.md` | ` docs/TECHNICAL_PLAN.md \| 4 ++--` and ` 1 file changed, 2 insertions(+), 2 deletions(-)` (run after edit 4; the file was not touched in session 2) |
| `docs/DEVELOPMENT_ROADMAP.md` | none (run after edit 4; the file was never touched by this task) |
| `development/autonomy/evidence/00-technical-plan/api_checks.md` | none (run after edit 4; the file is outside this task's scope) |
| `development/autonomy/evidence/00-technical-plan/api_names_probe_output.txt` | none, after each of the two probe runs |
| `development/autonomy/evidence/00-technical-plan/interface_probe_generated.txt` | none, after each of the two probe runs |

Command: `git diff --unified=0 dfe532c5b060f8a87076c2a1fd2662dc429c42d9:docs/ARCHITECTURE.md docs/ARCHITECTURE.md`

Exit status: 0. Run after edit 4 and read in full. Its hunks: lines 98, 112 and 116 of the snapshot (section
1.3); 145 to 146 and 161 to 162 (section 2.2); 174, 181 and 183 to 186 (section 2.3); 629 to 653 (section 5:
the new paragraph, the header, the separator and the 23 rows). No other line differed. Edit 5 changed two lines
that were already part of these hunks; the line counts stayed 45 and 38.

## 8. Session 2: closing checks

Command: `tools/dev/import`

Exit status: 0. Without the colour escape sequences, and without the progress lines between the lines shown:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[ DONE ] first_scan_filesystem
[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[ DONE ] loading_editor_layout
```

The output holds no `Parse Error:` and no `SCRIPT ERROR:` line.

Command: `tools/dev/run_tests`

```
tests/run_all.gd not present
```

Exit status: 0.

Command: `git rev-parse HEAD`

```
f5c0906b9483c9d7ad4ee0129a183f7afa1579a7
```

Exit status: 0.

Command: `git status --short --untracked-files=all` (run again after the last file of this folder was created)

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RECOVERY_MANIFEST.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/reports/FINAL_REPORT.md
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
?? development/autonomy/QUALITY_ISSUES.json
?? development/autonomy/evidence/00-technical-plan-fix1-1/COMMANDS.md
?? development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe.gd
?? development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe_output.txt
?? development/autonomy/evidence/00-technical-plan/COMMANDS.md
?? development/autonomy/evidence/00-technical-plan/api_checks.md
?? development/autonomy/evidence/00-technical-plan/api_names_probe.gd
?? development/autonomy/evidence/00-technical-plan/api_names_probe_output.txt
?? development/autonomy/evidence/00-technical-plan/interface_probe.gd
?? development/autonomy/evidence/00-technical-plan/interface_probe_generated.txt
?? development/autonomy/evidence/00-technical-plan/own_scripts_probe.gd
?? development/autonomy/evidence/00-technical-plan/plan_probe.gd
?? development/autonomy/evidence/00-technical-plan/settings_order_probe.godot
?? development/autonomy/evidence/00-technical-plan/untyped_fixture.gd
?? development/autonomy/evidence/REV-00-technical-plan/REVIEW.md
?? development/autonomy/evidence/REV-00-technical-plan/rev_docs_probe.gd
?? development/autonomy/evidence/REV-00-technical-plan/rev_interface_probe.gd
?? development/autonomy/evidence/REV-00-technical-plan/rev_plan_facts_probe.gd
?? development/autonomy/evidence/REV-00-technical-plan/rev_settings_order.godot
?? development/autonomy/evidence/REV-00-technical-plan/rev_snapshot_probe.gd
?? development/autonomy/handovers/00-technical-plan-fix1-1.md
?? development/autonomy/handovers/00-technical-plan.md
?? development/autonomy/handovers/REV-00-technical-plan.md
?? development/autonomy/reports/DAILY-2026-12-20.md
?? development/autonomy/reports/DAILY-2026-12-21.md
?? development/autonomy/reports/DAILY-2026-12-22.md
?? development/autonomy/reviews/REV-00-technical-plan-1.json
?? docs/ARCHITECTURE.md
?? docs/DEVELOPMENT_ROADMAP.md
?? docs/TECHNICAL_PLAN.md
```

Exit status: 0. Files that this task wrote: `docs/ARCHITECTURE.md`, `docs/TECHNICAL_PLAN.md`,
`docs/DEVELOPMENT_STATUS.md`, the builder's `COMMANDS.md`, the three files of this folder and this task's
handover: all inside the permitted scope. `api_names_probe_output.txt` and `interface_probe_generated.txt` were
rewritten by the builder's probes with unchanged content (section 7). The ledgers, reports, the review folder
and the reviewer's files are not this task's. No `*.import` and no `*.uid` file appeared, and `project.godot`
is not listed.

## 9. Session 2: search for personal data

Tool: Grep, without regard to case, over the four documents under `docs/` that the task could write, the
builder's `COMMANDS.md`, this folder and this task's handover. The pattern looks for the owner's names and
account name, fragments of user-profile paths, e-mail-like text, paths that begin with a drive letter,
environment-variable forms, machine-name forms and long hexadecimal ids with dashes. It is not written here,
because it contains the names.

Result: no personal data. The only matches were a four-letter fragment of a name inside the word "complete"
and its forms (a second search for that fragment without the letter before it found nothing), and the two
format placeholders of a git command in the row of task `00-repo-audit` in `docs/DEVELOPMENT_STATUS.md`, which
the builder's log already names. The search over this file was made before this section was written; the
section adds no path, name or id.

## 10. Session 2: the scripts of this folder under the typing level of TD-012

Written and run last, after the logs above. `typing_probe.gd` compiles the source of `phase_tables_probe.gd`
and of itself at the project's warning levels and with `debug/gdscript/warnings/untyped_declaration` at level 2
(TD-012). Settings are changed in memory only; it writes no file.

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan-fix1-1/typing_probe.gd`

Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TYPING_PROBE engine=4.8-stable (steam)
SCRIPT name=phase_tables_probe.gd source_chars=20059 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
SCRIPT name=typing_probe.gd source_chars=2553 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
CONTROL untyped_source compiles_with_untyped_declaration_2=false
TYPING_PROBE_OK project_untyped_level=0
```

Exit status: 0. The control (a source with one untyped variable) was compiled with error printing switched off;
`false` is the expected result.

Command: `git status --short --untracked-files=all -- development/autonomy/evidence/00-technical-plan-fix1-1 development/autonomy/evidence/00-technical-plan docs development/autonomy/handovers`

Exit status: 0. For these paths it printed the lines of section 8 and one more line,
`?? development/autonomy/evidence/00-technical-plan-fix1-1/typing_probe.gd`. No `*.import` and no `*.uid` file.
`tools/dev/import` was not run again after this file was added: the folder `development/` has a `.gdignore`,
and the supervisor runs the import check itself.

## 11. Session 3: every check run again, no document edited

Session 3 wrote two files only: this log (the sentence in the introduction and this section) and this task's
handover. It wrote nothing under `docs/` and nothing in the builder's folder with the Write or Edit tool. The
two output files of the builder's probes were rewritten by the probes with unchanged content, as the diffs
below show. Every command of this section exited with status 0.

Command: `git status --short --untracked-files=all` (at the start)

It printed the list of section 8 and one more line,
`?? development/autonomy/evidence/00-technical-plan-fix1-1/typing_probe.gd`.

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe.gd`

The probe writes no file. Its output was compared by reading with lines 3 to 114 of
`phase_tables_probe_output.txt` (the output of session 2): the same `SYSTEM`, `MODULE_UNION`, `MODULE_TEXT`,
`FOLDER`, `FOLDER_BY_CONTENT` and `FOLDER_TEXT` lines in the same order, every one of them with the same cells.
Its summary lines:

```
SYSTEMS in_2_2=23 in_2_3=11 compared=34 equal=34
MODULES rows=23 with_brackets=5 union_equal=5 with_an_entry_per_phase=14 entries_equal=14
FOLDERS by_folder_column=36 equal=36 by_content=13 equal=13 cells_in_words=2 not_compared=0 
CONTROL camera_cell_of_2_3_back_to_01 text_changed=true mismatches=1 found=true
CONTROL interface_row_of_5_without_05 text_changed=true mismatches=4 found=true
CONTROL pickups_folder_of_1_3_back_to_01 text_changed=true mismatches=1 found=true
PHASE_TABLES_PROBE_OK failures=0 controls_found=3
```

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/interface_probe.gd`

Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

INTERFACE_PROBE engine=4.8-stable (steam) document=res://docs/ARCHITECTURE.md
BLOCKS found=12
CLASS name=SimulationConfig extends=Resource lines=15 signatures_without_body=0
CLASS name=InputFrame extends=RefCounted lines=24 signatures_without_body=0
CLASS name=RacerState extends=RefCounted lines=30 signatures_without_body=0
CLASS name=RaceState extends=RefCounted lines=10 signatures_without_body=0
CLASS name=RaceEvent extends=RefCounted lines=24 signatures_without_body=0
CLASS name=RaceSetup extends=RefCounted lines=11 signatures_without_body=0
CLASS name=RaceSimulation extends=RefCounted lines=23 signatures_without_body=7
CLASS name=SimulationDriver extends=Node lines=14 signatures_without_body=3
CLASS name=RaceEventBus extends=RefCounted lines=9 signatures_without_body=1
CLASS name=MatchRequest extends=RefCounted lines=12 signatures_without_body=0
CLASS name=SkillActionId extends=RefCounted lines=12 signatures_without_body=1
CLASS name=NetTransport extends=RefCounted lines=30 signatures_without_body=7
GENERATED written=true file=res://development/autonomy/evidence/00-technical-plan/interface_probe_generated.txt lines=234
COMPILE project_untyped_level=0 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
CONTROL untyped_member_added compiles_with_untyped_declaration_2=false
INTERFACE_PROBE_OK
```

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/api_names_probe.gd`

Complete output: `development/autonomy/evidence/00-technical-plan/api_names_probe_output.txt`, which the run wrote
again. First and last line, and the counts of the lines between them:

```
API_NAMES_PROBE engine=4.8-stable (steam) backticked_tokens=840 documents=P:TECHNICAL_PLAN,A:ARCHITECTURE,R:DEVELOPMENT_ROADMAP
API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0
```

`FLAG_LIKE count=15`, `SETTINGS_KNOWN_TO_ENGINE count=14`, `SETTING_LIKE_UNKNOWN count=0`,
`ENGINE_CLASS_NAMES count=33`, `ANNOTATIONS count=3`, `OTHER_CAPITALISED count=42`, `LOWER_CASE count=79`: the
numbers of the reviewed state, so `api_checks.md` needs no change.

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan-fix1-1/typing_probe.gd`

Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TYPING_PROBE engine=4.8-stable (steam)
SCRIPT name=phase_tables_probe.gd source_chars=20059 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
SCRIPT name=typing_probe.gd source_chars=2553 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
CONTROL untyped_source compiles_with_untyped_declaration_2=false
TYPING_PROBE_OK project_untyped_level=0
```

Comparison with the reviewed snapshot, run after the four probes. Each command has the form
`git diff --stat dfe532c5b060f8a87076c2a1fd2662dc429c42d9:<path> <path>`, except the one for the technical
plan, which was run without `--stat`.

| Path | Output |
|---|---|
| `development/autonomy/evidence/00-technical-plan/api_names_probe_output.txt` | none |
| `development/autonomy/evidence/00-technical-plan/interface_probe_generated.txt` | none |
| `docs/ARCHITECTURE.md` | ` docs/ARCHITECTURE.md \| 83 ++++++++++++++++++++++++++++------------------------` and ` 1 file changed, 45 insertions(+), 38 deletions(-)` |
| `docs/TECHNICAL_PLAN.md` | one hunk, `@@ -623,8 +623,8 @@`: the rows 09 and 10 of section 3 removed and added, different in their last cell only (row 09: "Captures C01 to C18 with state variants, and the sampled sequences V01 and V02; ..."; row 10: "Capture C19 (tutorial with a contextual prompt); ...") |
| `docs/DEVELOPMENT_ROADMAP.md` | none |
| `development/autonomy/evidence/00-technical-plan/api_checks.md` | none |

Command: `git diff --unified=0 dfe532c5b060f8a87076c2a1fd2662dc429c42d9:docs/ARCHITECTURE.md docs/ARCHITECTURE.md`

Read in full again. The hunks are those of section 7: `@@ -98 +98,2 @@`, `@@ -112 +113 @@`, `@@ -116 +117 @@`
(section 1.3); `@@ -145,2 +146,2 @@`, `@@ -161,2 +162,2 @@` (section 2.2); `@@ -174 +175 @@`, `@@ -181 +182 @@`,
`@@ -183,4 +184,4 @@` (section 2.3); `@@ -629,25 +630,31 @@` (section 5). No other line differs.

Read again with the Read and Grep tools, no command: sections 0, 1.2, 1.3, 2.2, 2.3 and 5 of
`docs/ARCHITECTURE.md` and every other line of it that names a phase number (sections 1.1, 3.3 and 4: none
gives a module a phase that section 5 does not have); section 3 of `docs/TECHNICAL_PLAN.md`; section 3.3 of
`docs/VISUAL_REFERENCE_MAP.md`, where C18 has phase 09, C19 phase 10, V01 "07 and 09" and V02 09, and where C08
alone of C01 to C17 has its final evidence from phase 08 (row 09 keeps the range "C01 to C18" that the review
expects; row 08 of the plan names C08 too).

Command: `tools/dev/import` (the first run since `typing_probe.gd` was added)

Without the colour escape sequences, and without the progress lines between the lines shown:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[ DONE ] first_scan_filesystem
[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[ DONE ] loading_editor_layout
```

The output holds no `Parse Error:` and no `SCRIPT ERROR:` line.

Command: `tools/dev/run_tests`

```
tests/run_all.gd not present
```

Command: `git status --short --untracked-files=all` (after the import and the tests)

The same lines as at the start of this section: the list of section 8 and the line of `typing_probe.gd`. No
`*.import` and no `*.uid` file appeared, and `project.godot` is not listed.

Command: `git rev-parse HEAD`

```
f5c0906b9483c9d7ad4ee0129a183f7afa1579a7
```

Search for personal data, with the Grep tool as in section 9, over this folder and this task's handover after
the texts of session 3 were written (this paragraph was added after it and holds no path, name or id): the
only matches were the four-letter fragment inside the word "complete" and its forms. No personal data.

Command: `git status --short --untracked-files=all -- docs development/autonomy/evidence/00-technical-plan development/autonomy/evidence/00-technical-plan-fix1-1 development/autonomy/handovers project.godot`
(after the last write of session 3)

For these paths it printed the lines of section 8 and the line of `typing_probe.gd`, as before: session 3
created no file, and `project.godot` is not listed.
