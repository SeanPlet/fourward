# Review record: REV-00-technical-plan (independent review of 00-technical-plan)

_Reviewer session 3, 2026-12-22. Reviewed snapshot `dfe532c5b060f8a87076c2a1fd2662dc429c42d9`, HEAD `f5c0906`.
Read-only review: nothing of the builder and no project file was changed. **Final verdict of this review:
NEEDS_FIX** (AC4 fails in one element; everything else passes). Session 3 repeated the checks and read the
sources itself; it did not rely on the record of session 2._

## 1. Commands run in session 3 (repository root) and outcomes

| Command | Outcome |
|---|---|
| `git status --short`, `git rev-parse HEAD` | HEAD `f5c0906b9483`. Dirty paths: the supervisor's ledgers and reports, `docs/DEVELOPMENT_STATUS.md`, the three new documents, the builder's evidence folder and handover, the reviewer's handover and evidence folder |
| `git diff --stat d72f2bc dfe532c` | Only ledgers and the reviewer's own files differ between the snapshot of session 2 and this one |
| `git ls-tree -r -l dfe532c -- docs development/autonomy/evidence/00-technical-plan development/autonomy/handovers ...` | The 15 builder files have the blob ids that `rev_snapshot_probe.gd` holds |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_snapshot_probe.gd` | Exit 0. `REV_SNAPSHOT_PROBE files=15 mismatches=0`: the working tree is the reviewed snapshot |
| `... rev_interface_probe.gd` | Exit 0. `BLOCKS found=12`; `VARIANT_ABSTRACT` and `VARIANT_STUB` compile at the project levels and with `untyped_declaration` at 2; `CONTROL untyped_member_added compiles_with_untyped_declaration_2=false`; `NOT_WHOLE_AT_60 count=2: 0.08 s = 4.8 -> 5, 0.16 s = 9.6 -> 10`; `NOT_WHOLE_AT_120 count=2`; `RACE_TICKS at_60 75s=4500 110s=6600`; `REV_INTERFACE_PROBE_OK` |
| `... rev_docs_probe.gd -- a` | Exit 0. 840 backticked tokens; `ENGINE_NAMES count=75`, missing in `api_checks.md`: `data` only (a test folder name); `SETTINGS count=14`, missing 0; `FLAGS count=14`, missing 0; ordinary words equal to a class name: Environment, JSON, Performance, Shader |
| `... rev_docs_probe.gd -- b` | Exit 0. `line_refs=37 line_refs_declaring_the_cited_name=35 setting_rows=21 setting_rows_declared_on_cited_line=21 cited_class_files=42 cited_class_files_missing=0`; the two other references are the `_step` lines that the row describes |
| `... rev_docs_probe.gd -- cd` | Exit 0. Quotes: P 71 (60 verbatim in the pack), A 19 (14), R 36 (30); the others are in `CLAUDE.md`, the plan or are own labels. `PHASE_ROWS total=11 verbatim_in_both=11`; `LIVING_DOCS in_master=16 rows_in_roadmap=16`; `SYSTEMS in_master=21 rows_in_architecture_2_2=21`; `LAYOUT_FOLDERS in_master=31 missing_in_architecture=0`; `ASSUMPTIONS rows=34 ... neither_word=[]`; `DECISIONS entries=20 with_all_six_fields=20`; `RISKS rows=16`; `PHASE_APPROACH rows=11`; `EXTERNAL_PREREQUISITES rows=9` |
| `... rev_plan_facts_probe.gd` (new in session 3) | Exit 0. Independent repeat of the builder's PROBE facts: `HINT untyped_declaration hint_string=Ignore,Warn,Error project_value=0`; `LEVEL_SETTINGS count=50`; `NEW_SCRIPT ... fails_when_raised_to_2=["unused_parameter"]`; `CONTROL untyped_source ... compiles_at_2=false`; `NEW_SCRIPT compiles_with_untyped_declaration_2=true`; the builder's four scripts compile at level 2; `SAVE_CUSTOM error=0 ... equals_builder_file=true`; `ORDER application=8 debug=12 untyped=13 display=14 width=15 height=16 stretch_mode=17 stretch_aspect=18 gui=19`; `ADDITIVE ... saved_file_without_the_four_new_lines_equals_project_godot=true`; `NUMBERS scalar_float_keeps_16777217=true vector3_component_keeps_16777217=false`; `RNG ... equals_values_logged_by_builder=true`. It wrote `rev_settings_order.godot` into this folder |
| `tools/dev/import` | Exit 0; ends with `[ DONE ] loading_editor_layout`; no `Parse Error:` and no `SCRIPT ERROR:` line |
| `tools/dev/run_tests` | Exit 0; `tests/run_all.gd not present` (the harness belongs to task `00-executable-baseline`) |
| `git status --short --untracked-files=all` (after the import and after the probes) | No `*.import` or `*.uid` file appeared; `project.godot` and the five preserved files are not listed |
| `git diff HEAD -- docs/DEVELOPMENT_STATUS.md` | The row `00-technical-plan` is in the Phase 00 task log with all seven fields; "Last updated", the Phase 00 summary cell and "Where to look" were updated |

Read in full in session 3: the three documents; `MASTER_PROMPT.md` and 01 to 10 and 13 of the pack;
`docs/plans/PHASE_00.md`; `docs/REPOSITORY_AUDIT.md`; sections 3 and 6 of
`development/autonomy/evidence/PLAN-00/TASK_DEFINITIONS.md`; section 3 of `docs/VISUAL_REFERENCE_MAP.md`; the
builder's `COMMANDS.md`, `api_checks.md` and `plan_probe.gd`. Searches with the Grep tool: Steam names in the
three documents (only the project's own `SteamService`); backlog terms (only client replay and the statement
"This decision plans no replay feature for players"); D-022 and D-025 in `development/autonomy/DECISIONS.md`;
gate and task entries of `development/autonomy/tasks.json`.

Not run on purpose: the builder's `interface_probe.gd`, `api_names_probe.gd` and `plan_probe.gd` (each rewrites
a file of the builder's evidence folder).

## 2. Criteria

| ID | Result | Evidence |
|---|---|---|
| AC1 | PASS | `docs/TECHNICAL_PLAN.md` sections 1 to 6 read in full; PART_D output: 34 assumptions each verified with evidence or unverified, 20 decisions with all six fields, 11 phase rows with the gate of 05 verbatim, test strategy, 16 risks, 9 external prerequisites |
| AC2 | PASS | Every decision of the task description has an entry: TD-001; TD-002 and TD-003; TD-004; TD-005; TD-006; TD-007; TD-008; TD-009 and TD-010; TD-011; TD-012; TD-013; TD-014; TD-015; TD-016. TD-010 and TD-012 give exact keys, values and file positions, repeated by `rev_plan_facts_probe.gd`; TD-012 keeps `unused_parameter` at 1 because of `new_script.gd` |
| AC3 | PASS | TD-017: incumbent (item 1); 0.83 ms against 8.33 ms with non-overlapping ranges (item 5); conditions A, B, C (item 2); the rule for a candidate that cannot start (item 4); "Task `00-renderer-selection` applies it unchanged". Equal to plan section 7.5; consistent with `TASK_DEFINITIONS.md` section 6 |
| AC4 | **FAIL (one element)** | Layout, 21 of 21 systems, rules R1 to R12, twelve compiling interfaces labelled proposed, every module "not implemented": all present. The implementing phase is given with different values in sections 1.3, 2.2, 2.3 and 5 for several modules: issue 1 |
| AC5 | PASS | PHASE_ROWS and LIVING_DOCS output; nine external prerequisites with what continues; roadmap section 5; no backlog item planned; the lower-spec criterion is external in GATE-00, 01, 08 and 10 of `tasks.json`, as section 4 says |
| AC6 | PASS | PART_A and PART_B output; `api_checks.md` read in full; no Steam API named |
| AC7 | PASS | Quote check; durations of 01 at 60 and 120 ticks; 110 s, 0/50/100/150 ms, 8.33 ms, 1 % low 90 and 50, 33 and 50 ms, 4 to 6 s, 32 px, 8/16/24 read in 04, 08 and 09; paths of plan section 7.1 in architecture section 1; TD-015 equals D-025; A-012 and TD-020 follow D-022; TD-004 is the recorded decision for audit risk A-9 |
| AC8 | PASS | Import, status and diff rows above; the builder's `COMMANDS.md` section 9.3 logs `git status --short` |

## 3. Issues

1. **`arch-module-phase-tables-disagree`** (minor), `docs/ARCHITECTURE.md`. Section 2.2 defines "Phase" as "the
   phase that builds the module; several numbers mean that the module grows over several phases (section 5 has
   the detail)"; section 0 defines "implemented" as "all of its phases have passed". The tables disagree:
   Camera `01` (2.3) against `01, 03, 09` (5); Interface `01, 09` against `01, 02, 06, 09, 10`; LobbyManager
   `05, 07, 09` against Networking and session `05`; RaceManager `01, 04, 05` and RaceEventBus `01, 05` against
   Race `01, 03, 04`; PlayerController / MovementComponent `01` against Input `01, 10` and Movement and collision
   `01, 03`; Momentum / FlowComponent `01, 02` against Movement `01, 03` and FLOW and skills `02, 03`; Debug
   tools, Capture fixtures and Benchmark harness `01`, `01`, `00` against "01 onward", "01 onward", "00, then
   every phase". Of the same kind, in section 1.3: `scenes/menus`, `scenes/lobby`, `scenes/results` have first
   phase 05 while Interface lists no 05 in either table, and `scenes/pickups` has first phase 01 while section 5
   puts pickups into Phase 04. Expected: one answer per module. Fix: make the phase cells of sections 1.3, 2.2,
   2.3 and 5 agree, then re-run the builder's probes and update its evidence files.
2. **`plan-phase09-evidence-includes-c19`** (minor), `docs/TECHNICAL_PLAN.md` section 3, row 09 (line 626):
   "Captures C01 to C19". `docs/VISUAL_REFERENCE_MAP.md` section 3.3 gives C19 (tutorial prompt) to Phase 10, and
   05 puts the tutorial into Phase 10. Expected: row 09 names the captures the map assigns to Phase 09 (C01 to
   C18 with the state variants, and V01 and V02 where the map assigns them); row 10 names C19. It fails no
   criterion by itself and is fixed in the same repair.

## 4. Observations that are not issues

- R11 and TD-011 item 1 drop the words "unless justified" of 09 tier B: stricter than the pack, not weaker.
- A-018 is "verified for `ProjectSettings.save_custom`; unverified for an editor save": precise, and task
  `00-executable-baseline` is named as the checker.
- The twelve blocks are signatures: six compile alone as written, the others need the other proposed classes or
  bodies. The document says so.
- The builder's PROBE output is from 2026-12-19; `rev_plan_facts_probe.gd` shows the same facts on 2026-12-22.

## 5. Conclusion

NEEDS_FIX, for issue 1 only (AC4, the implementing phase of each module); issue 2 is fixed in the same repair.
A re-review can reuse the reviewer probes: it sets the new blob ids in `rev_snapshot_probe.gd` (or skips that
probe), runs the others unchanged, reads `docs/ARCHITECTURE.md` sections 1.3, 2.2, 2.3 and 5 and rows 09 and 10
of `docs/TECHNICAL_PLAN.md` section 3, and checks that nothing else of the three documents changed.
