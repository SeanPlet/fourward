# Review record: REV-00-technical-plan (independent review of 00-technical-plan)

_Reviewer session 2, 2026-12-22. Reviewed snapshot `d72f2bc81cb2ae13f6dfcaa68b9ecc5dd41d4461`, HEAD `f5c0906`.
Read-only review: nothing of the builder and no project file was changed. **State: all checks are done; the
session was rotated at 75 % context before the final verdict was returned. The conclusion below is the conclusion
of session 2 and is provisional until a session returns it as final.**_

## 1. Commands run (repository root) and outcomes

| Command | Outcome |
|---|---|
| `git status --short`, `git rev-parse HEAD` | HEAD `f5c0906b9483`; dirty paths: the supervisor's ledgers and reports, `docs/DEVELOPMENT_STATUS.md`, the three new documents, the builder's evidence folder and handover, the reviewer's handover and evidence folder. `project.godot`, `new_script.gd`, `icon.svg` are not listed |
| `git diff --stat 23cce3b d72f2bc` | Only `HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json` and the reviewer handover differ between the snapshot of session 1 and this one |
| `git ls-tree -r -l d72f2bc -- docs development/autonomy/evidence/00-technical-plan development/autonomy/handovers` | Blob ids and sizes of the files under review |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_snapshot_probe.gd` | Exit 0. `REV_SNAPSHOT_PROBE files=15 mismatches=0`: each working file has the blob id of the snapshot |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_interface_probe.gd` | Exit 0. `BLOCKS found=12`; `VARIANT_ABSTRACT ... compiles_at_project_levels=true compiles_with_untyped_declaration_2=true`; `VARIANT_STUB ... true ... true`; `CONTROL untyped_member_added compiles_with_untyped_declaration_2=false`; `NOT_WHOLE_AT_60 count=2: 0.08 s = 4.8 -> 5, 0.16 s = 9.6 -> 10`; `NOT_WHOLE_AT_120 count=2: 0.08 s = 9.6 -> 10, 0.16 s = 19.2 -> 19`; `RACE_TICKS at_60 75s=4500 110s=6600`; `REV_INTERFACE_PROBE_OK` |
| `... rev_docs_probe.gd -- a` | Exit 0. `COLLECTED backticked_tokens=840 gdscript_block_lines=214`; `ENGINE_NAMES count=75`, `ENGINE_NAMES_MISSING_IN_API_CHECKS count=1: data` (a test folder name, not an engine name); `SETTINGS count=14`, missing 0; `FLAGS count=14`, missing 0; prose words equal to a class name and absent from `api_checks.md`: Environment, JSON, Performance, Shader (ordinary words) |
| `... rev_docs_probe.gd -- b` | Exit 0. `PART_B_SUMMARY line_refs=37 line_refs_declaring_the_cited_name=35 setting_rows=21 setting_rows_declared_on_cited_line=21 cited_class_files=42 cited_class_files_missing=0`. The two other line references are `PhysicsServer2DExtension.xml:936` and `PhysicsServer3DExtension.xml:1328`, both `<method name="_step" qualifiers="virtual required">`, as the row says |
| `... rev_docs_probe.gd -- cd` | Exit 0. Quotes: P 71 (60 verbatim in the pack, 5 in `CLAUDE.md` or the plan, 6 own labels), A 19 (14, 2, 3), R 36 (30, 3, 3); 52 quotes name their source directly before the quote and all 52 are in that source. `PHASE_ROWS total=11 verbatim_in_both=11`; `LIVING_DOCS in_master=16 rows_in_roadmap=16`; `SYSTEMS in_master=21 rows_in_architecture_2_2=21`; `LAYOUT_FOLDERS in_master=31 missing_in_architecture=0`; `ASSUMPTIONS rows=34 ... verified_only=16 unverified_only=17 verified_in_part=1 ["A-018"] neither_word=[]`; `DECISIONS entries=20 with_all_six_fields=20`; `RISKS rows=16`; `PHASE_APPROACH rows=11`; `EXTERNAL_PREREQUISITES rows=9` |
| `tools/dev/import` | Exit 0; ends with `[ DONE ] loading_editor_layout`; no `Parse Error:` and no `SCRIPT ERROR:` line |
| `tools/dev/run_tests` | Exit 0; `tests/run_all.gd not present` (the harness belongs to task `00-executable-baseline`) |
| `git status --short --untracked-files=all` (after the import) | No `*.import` or `*.uid` file appeared; only the paths named in the first row |
| `git diff HEAD -- docs/DEVELOPMENT_STATUS.md` | The row `00-technical-plan` is in the Phase 00 task log with all seven fields; "Last updated", the Phase 00 summary cell and "Where to look" were updated |

Not run on purpose: the builder's `interface_probe.gd`, `api_names_probe.gd` and `plan_probe.gd` (each rewrites a
file of the builder's evidence folder). Searches with the Grep tool: Steam API names in the three documents (no
match); backlog terms in the three documents (one match, "This decision plans no replay feature for players");
`tasks.json` (`PLAN-00`, `00-repo-audit`, `00-visual-reference-map` are `PASSED`, `00-technical-plan` is
`REVIEW`, as roadmap section 2 says).

## 2. Criteria

| ID | Result | Evidence |
|---|---|---|
| AC1 | PASS | `docs/TECHNICAL_PLAN.md` sections 1 to 6; PART_D output above |
| AC2 | PASS | TD-001 to TD-017 read in full: every decision of the task description has an entry; TD-010 and TD-012 give exact keys, values and file positions (equal to the `SETTINGS_ORDER` block of `COMMANDS.md` section 4); TD-012 keeps `unused_parameter` at 1 because of `new_script.gd`; TD-006 states Steam as blocked; TD-015 states the three limits and the open agreement; TD-016 is the renderer entry |
| AC3 | PASS | TD-017: incumbent (item 1), 0.83 ms against 8.33 ms with non-overlapping ranges (item 5), conditions A, B, C (item 2), cannot-start rule (item 4), "applies it unchanged" (first paragraph). Equal to plan section 7.5; consistent with `TASK_DEFINITIONS.md` section 6 |
| AC4 | **FAIL (one element)** | Layout, 21 of 21 systems, rules R1 to R12, twelve interfaces labelled proposed and compiling, every module "not implemented": all present. The implementing phase of seven modules is given twice with different values: issue 1 |
| AC5 | PASS | PHASE_ROWS, LIVING_DOCS above; nine external prerequisites with what continues; section 5 of the roadmap; no backlog item planned |
| AC6 | PASS | PART_A and PART_B above; `api_checks.md` section 7 and the Steam search |
| AC7 | PASS | Quote check above; paths of plan section 7.1 in `docs/ARCHITECTURE.md` section 1; TD-015 equals D-025; A-012 and TD-020 equal D-022; 110 s, 0/50/100/150 ms, 8.33 ms, 1 % low 90 and 50, 33 ms, 4 to 6 s, 32 px, 8/16/24 read in 04, 08 and 09; TD-004 is the recorded decision for the audit's expectation of Jolt collision (audit risk A-9) |
| AC8 | PASS | Import, status and diff rows above; `COMMANDS.md` section 9.3 logs `git status --short` |

## 3. Issues

1. **`arch-module-phase-tables-disagree`** (minor), `docs/ARCHITECTURE.md`. Section 2.2 says "section 5 has the
   detail", and section 0 defines "implemented" as "all of its phases have passed". The two places give different
   phases: Camera `01` (2.3) against `01, 03, 09` (5); Interface `01, 09` against `01, 02, 06, 09, 10`;
   PlayerController / MovementComponent `01` against Movement `01, 03` and Input `01, 10`; LobbyManager
   `05, 07, 09` against Networking and session `05`; RaceManager `01, 04, 05` and RaceEventBus `01, 05` against
   Race `01, 03, 04`; Debug tools, Capture fixtures and Benchmark harness `01`, `01`, `00` against "01 onward",
   "01 onward", "00, then every phase". Expected: one answer per module. Fix: make sections 2.2, 2.3 and 5 agree
   (add the missing phases on each side, or keep the numbers only in section 5 and say so), then re-run the
   builder's probes and update `COMMANDS.md` and `api_names_probe_output.txt`.
2. **`plan-phase09-evidence-includes-c19`** (minor), `docs/TECHNICAL_PLAN.md` section 3, row 09: "Captures C01 to
   C19". `docs/VISUAL_REFERENCE_MAP.md` section 3.3 gives C19 (tutorial) to Phase 10 and C08 to Phase 08, and 05
   puts the tutorial into Phase 10. Expected: the Phase 09 row names the captures that Phase 09 owns (C01 to C07,
   C09 to C18) and the Phase 10 row names C19. It fails no criterion by itself; it is fixed in the same repair.

## 4. Observations that are not issues

- R11 and TD-011 item 1 drop the words "unless justified" of 09 tier B: stricter than the pack, not weaker.
- A-018 is "verified for `ProjectSettings.save_custom`; unverified for an editor save": precise, and both halves
  name their evidence or their checker.
- `docs/ARCHITECTURE.md` writes "suggested boundaries" in lower case where MASTER 15 has a capital letter.
- The twelve blocks are signatures: six compile alone as written, the others need the other proposed classes or
  bodies. The document says so.

## 5. Conclusion of session 2 (provisional)

NEEDS_FIX, for issue 1 only (AC4, the implementing phase of each module); issue 2 rides along. Everything else
passed with current evidence. A re-review can reuse the three reviewer probes: after the repair it sets the new
blob ids in `rev_snapshot_probe.gd` (or skips that probe), runs the other two unchanged and reads
`docs/ARCHITECTURE.md` sections 2.2, 2.3 and 5 and the row 09 of `docs/TECHNICAL_PLAN.md` section 3.
