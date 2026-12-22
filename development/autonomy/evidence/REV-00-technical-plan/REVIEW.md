# Review record: REV-00-technical-plan (independent review of 00-technical-plan)

_Reviewer session 5, 2026-12-22. **Re-review after repair `00-technical-plan-fix1-1`.** Reviewed snapshot
`db960dd4c24179f17569d68123016036c45e02cd`, HEAD `f5c0906`. Read-only review: nothing of the builder and no
project file was changed. Sessions 2 and 3 reviewed snapshot `dfe532c5b060f8a87076c2a1fd2662dc429c42d9` in full
and returned NEEDS_FIX with two minor issues (section 6 keeps that record). This session checked the repair and
repeated the mechanical checks on the repaired tree._

**Final verdict of this review: PASS.** All eight criteria pass with evidence of this session; both issues of
the first review are fixed; the repair changed nothing outside the cells that the issues named. No check is open.

## 1. Commands run in session 5 (repository root) and outcomes

| Command | Outcome |
|---|---|
| `git status --short`, `git rev-parse HEAD` | HEAD `f5c0906b9483c9d7ad4ee0129a183f7afa1579a7`. Dirty paths: the supervisor's ledgers and reports, `docs/DEVELOPMENT_STATUS.md`, the three new documents, the evidence folders and handovers of `00-technical-plan` and `00-technical-plan-fix1-1`, the reviewer's handover and evidence folder |
| `git ls-tree -r -l db960dd... -- docs development/autonomy/evidence development/autonomy/handovers project.godot` | Blob ids of the reviewed snapshot; copied into `rev_snapshot_probe.gd` |
| `git hash-object <21 paths>` | Denied by the permission mode (not run). Replaced by `rev_snapshot_probe.gd`, which computes the same ids |
| `git diff --stat dfe532c... db960dd...` and `git diff --numstat ... -- <5 paths>` | 18 files. Builder files that differ: `docs/ARCHITECTURE.md` (45 insertions, 38 deletions), `docs/TECHNICAL_PLAN.md` (2, 2), `docs/DEVELOPMENT_STATUS.md` (3, 2), the builder's `COMMANDS.md` (230, 3); `docs/DEVELOPMENT_ROADMAP.md` does not differ. New: the four files of `evidence/00-technical-plan-fix1-1/` and the repair's handover. The rest: ledgers and the reviewer's own files |
| `git diff -U0 dfe532c... db960dd... -- docs/TECHNICAL_PLAN.md docs/DEVELOPMENT_STATUS.md` | Plan: one hunk, lines 626 and 627 (rows 09 and 10 of section 3, last cell only). Status: the "Last updated" line and one new row `00-technical-plan-fix1-1` |
| `git diff -U0 dfe532c... db960dd... -- docs/ARCHITECTURE.md` | Hunks at lines 98, 113, 117 (section 1.3), 146, 162 (section 2.2), 175, 182, 184 (section 2.3) and 630 (section 5). No hunk elsewhere; no `gdscript` block touched |
| `git diff -U0 dfe532c... db960dd... -- development/autonomy/evidence/00-technical-plan/COMMANDS.md` | Additions only: one sentence in the introduction, notes in sections 8, 8.1 and 8.2, the new section 12. No earlier evidence removed |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_snapshot_probe.gd` (constants renewed for `db960dd`; run at the start and again after every other command) | Exit 0 both times. `REV_SNAPSHOT_PROBE files=21 mismatches=0`: the working tree is the reviewed snapshot. `UNCHANGED_SINCE_DFE532C count=11` (roadmap, `api_checks.md`, both probe outputs, all probe scripts, the first handover); `CHANGED_SINCE_DFE532C count=4` (plan, architecture, status, builder's `COMMANDS.md`) |
| `... rev_interface_probe.gd` | Exit 0. `BLOCKS found=12`; both variants compile at the project levels and with `untyped_declaration` at 2; the control fails as it must; `NOT_WHOLE_AT_60 count=2`; `REV_INTERFACE_PROBE_OK`. Same as session 3 |
| `... rev_docs_probe.gd -- a` | Exit 0. 840 backticked tokens; `ENGINE_NAMES count=75`, missing in `api_checks.md`: `data` only (a test folder name); `SETTINGS count=14` missing 0; `FLAGS count=14` missing 0; ordinary words equal to a class name: Environment, JSON, Performance, Shader (checked again with Grep: a file format, headings, "Shader or pipeline compilation") |
| `... rev_docs_probe.gd -- b` | Exit 0. `line_refs=37 line_refs_declaring_the_cited_name=35 setting_rows=21 setting_rows_declared_on_cited_line=21 cited_class_files=42 cited_class_files_missing=0` |
| `... rev_docs_probe.gd -- cd` | Exit 0. Quotes P 71 (60 verbatim in the pack), A 19 (14), R 36 (30); `PHASE_ROWS total=11 verbatim_in_both=11`; `LIVING_DOCS in_master=16 rows_in_roadmap=16`; `SYSTEMS in_master=21 rows_in_architecture_2_2=21`; `LAYOUT_FOLDERS in_master=31 missing_in_architecture=0`; `ASSUMPTIONS rows=34 ... neither_word=[]`; `DECISIONS entries=20 with_all_six_fields=20`; `RISKS rows=16`; `PHASE_APPROACH rows=11`; `EXTERNAL_PREREQUISITES rows=9` |
| `... rev_plan_facts_probe.gd` | Exit 0. `HINT untyped_declaration hint_string=Ignore,Warn,Error project_value=0`; `NEW_SCRIPT ... fails_when_raised_to_2=["unused_parameter"]`; `CONTROL ... compiles_at_2=false`; `SAVE_CUSTOM error=0 ... equals_builder_file=true`; `ORDER application=8 debug=12 untyped=13 display=14 width=15 height=16 stretch_mode=17 stretch_aspect=18 gui=19`; `ADDITIVE ... equals_project_godot=true`; `RNG ... equals_values_logged_by_builder=true` |
| `... evidence/00-technical-plan-fix1-1/phase_tables_probe.gd` (the repair's probe; it writes no file, checked with Grep) | Exit 0. `SYSTEMS in_2_2=23 in_2_3=11 compared=34 equal=34`; `MODULES rows=23 with_brackets=5 union_equal=5 with_an_entry_per_phase=14 entries_equal=14`; `FOLDERS by_folder_column=36 equal=36 by_content=13 equal=13 cells_in_words=2 not_compared=0`; three controls `found=true`; `PHASE_TABLES_PROBE_OK failures=0 controls_found=3`. Equal to the output file of the repair |
| `... evidence/00-technical-plan-fix1-1/typing_probe.gd` | Exit 0. Both scripts of the repair compile with `untyped_declaration` at 2; control false; `TYPING_PROBE_OK project_untyped_level=0` |
| `tools/dev/import` | Exit 0; ends with `[ DONE ] loading_editor_layout`; no `Parse Error:` and no `SCRIPT ERROR:` line |
| `tools/dev/run_tests` | Exit 0; `tests/run_all.gd not present` (the harness belongs to task `00-executable-baseline`) |
| `git status --short --untracked-files=all` (after import and tests; once more for the reviewed paths and the six original files after the last probe) | No `*.import` or `*.uid` file appeared; `project.godot`, `new_script.gd`, `new_script.gd.uid`, `icon.svg`, `icon.svg.import` and `.editorconfig` are not listed; no file outside the scope of the two tasks, the supervisor's ledgers and the reviewer's folder |

Read in session 5: `docs/ARCHITECTURE.md` lines 1 to 200 and 596 to 667; `docs/TECHNICAL_PLAN.md` lines 480 to 507
and 606 to 631; `05_IMPLEMENTATION_PHASES.md` in full; `docs/VISUAL_REFERENCE_MAP.md` lines 376 to 427; the
repair's handover, sections 4, 5 and 11 of its `COMMANDS.md` and the head of its probe output; the task entries
of both tasks in `development/autonomy/tasks.json`. Searches with Grep: every "Phase nn" of the architecture
outside the tables; TD-017 key terms; Steam API names (none); backlog terms; the status rows.

Not run on purpose: the builder's `interface_probe.gd`, `api_names_probe.gd` and `plan_probe.gd` (each rewrites
a file of the builder's evidence folder).

## 2. The repair of issue 1 (`arch-module-phase-tables-disagree`), compared cell by cell by the reviewer

Section 5 now says "This table decides the phases" and has a column "Systems". Each system of section 2.2 (23
names in 21 rows) and each module of section 2.3 (11 rows) was compared by reading with its entry in section 5:

- 2.2: GameManager `01, 05, 09`; SceneTransitionManager `01, 09`; SettingsManager `09, 10`; SessionManager `05`;
  NetworkManager `05`; SteamService `05 (boundary only)`; LobbyManager `05, 07, 09`; MatchManager `05, 06`;
  RaceManager `01, 04, 05`; RaceProgressTracker `01, 03, 04`; TrackGenerator / Registry `03, 04`;
  PlayerController `01, 10`; MovementComponent `01, 03`; Momentum `01`; FlowComponent `02`;
  SkillActionValidator `02, 03`; AbilityController `06`; UpgradeManager / ModifierSystem / OfferGenerator `06`;
  AIController `04, 07`; RaceEventBus `01, 05`; BroadcastDirector `09`; CommentaryScheduler `09`; AudioManager
  `02, 09, 10`. Each equals the list of section 5 (module list, or the list in brackets). 23 of 23.
- 2.3: Core types `01`; Simulation driver `01`; Racer visual `01, 07`; Camera `01, 03, 09`; Environment `01, 08`;
  Interface `01, 02, 05, 06, 09, 10`; Debug tools `01 onward`; Capture fixtures `01 onward`; Benchmark harness
  `00, then every phase`; Boot `00`; Test harness `00`. 11 of 11.
- The five modules with brackets: the union of the lists in brackets equals the list of the module (Movement and
  collision `01, 03`; Race `01, 03, 04, 05`; Application shell and driver `01, 05, 09, 10`; FLOW and skills
  `02, 03`; Networking and session `05, 07, 09`), and "What each phase adds" names the same systems per phase.
- 1.2 (20 folders) and 1.3: every first phase is the first phase in which section 5 builds what the folder
  holds. The cells named by the first review: `scenes/pickups` is a row of its own with `04` (Race, phase 04);
  `scenes/menus`, `scenes/lobby`, `scenes/results` `05` now has Interface `05` ("first working menu, lobby and
  results screens on the skeleton"). The `assets/...` and `tests/<area>` cells are sentences now and contradict
  nothing (characters `01` = Racer visual `01`; the hygiene suite of Phase 00 is no longer given `01`).
- The phases added to section 5 against 05: Race 05 ("start on a shared future tick, finish grace and hard
  limit", "events received from the host") fits "start/countdown, race end" of Phase 05; Interface 05 fits
  "roster" and "race end" of Phase 05, the final screens stay in Phase 09; LobbyManager 07 ("AI fill and AI
  difficulty") fits "AI difficulty" of Phase 07; LobbyManager 09 ("the host settings of the lobby screen") fits
  "lobby" of Phase 09. No deliverable or gate of 05 is moved or dropped; the roadmap still quotes 05 verbatim.
- The other phase mentions of the architecture (section 4: "implemented in Phase 05", "Phase 02 adds the FLOW
  fields ...", section 4.10 "Decided by") date the proposed interfaces, not the modules, and name no phase that
  the owning module lacks.

Every pair named in the issue agrees now. The repair's own probe, run by the reviewer, says the same.

## 3. The repair of issue 2 (`plan-phase09-evidence-includes-c19`)

`docs/TECHNICAL_PLAN.md` section 3: row 09 "Captures C01 to C18 with state variants, and the sampled sequences
V01 and V02"; row 10 "Capture C19 (tutorial with a contextual prompt); ...". `docs/VISUAL_REFERENCE_MAP.md`
section 3.3: C18 phase 09, C19 phase 10, V01 "07 and 09", V02 09. Fixed as the first review expected.

## 4. Criteria

| ID | Result | Evidence |
|---|---|---|
| AC1 | PASS | PART_D of `rev_docs_probe.gd -- cd` on the repaired tree: 34 assumptions each verified with evidence or unverified, 20 decisions with all six fields, 11 phase rows with the gate of 05 verbatim, 16 risks, 9 external prerequisites; section 4 "Test strategy" present (line 629). The plan differs from the fully read snapshot in lines 626 and 627 only |
| AC2 | PASS | DECISION lines TD-001 to TD-016 cover every decision of the task description; TD-010 and TD-012 facts repeated by `rev_plan_facts_probe.gd`; no decision entry was touched by the repair |
| AC3 | PASS | TD-017 read again (lines 482 to 516): incumbent (item 1), conditions A, B, C (item 2), a candidate that cannot start (item 4), materiality of 0.83 ms against the 8.33 ms budget with non-overlapping ranges (item 5), "Task `00-renderer-selection` applies it unchanged" |
| AC4 | PASS | Section 2 above; `PHASE_TABLES_PROBE_OK failures=0`; `SYSTEMS in_master=21 rows_in_architecture_2_2=21`; `LAYOUT_FOLDERS ... missing_in_architecture=0`; twelve compiling interfaces labelled proposed (`REV_INTERFACE_PROBE_OK`); every row "not implemented", the Steam adapter "blocked" |
| AC5 | PASS | Roadmap byte-identical to the fully read snapshot; `PHASE_ROWS total=11 verbatim_in_both=11`; `LIVING_DOCS in_master=16 rows_in_roadmap=16`; section 5 "deferred, needs separate owner authorisation"; no backlog item planned |
| AC6 | PASS | PART_A and PART_B output; `api_checks.md` byte-identical; the repair added no backticked token (840); no Steam API name in the three documents |
| AC7 | PASS | Quote totals unchanged; the changed cells compared with 05 and with the visual reference map; no number, rule or scope of the pack changed |
| AC8 | PASS | Status listings above; import exit 0; rows `00-technical-plan` (line 67) and `00-technical-plan-fix1-1` (line 68) in `docs/DEVELOPMENT_STATUS.md`; `git status --short` logged in the builder's `COMMANDS.md` sections 9.3 and 12.5 and in the repair's `COMMANDS.md` |

## 5. Observations that are not issues

- Row 07 of the technical plan, section 3, names A01 to A06 and the fresh visual review but not V01, which the
  visual reference map gives to "07 and 09". Nothing contradicts the map, which stays the list of captures; the
  plan of Phase 07 takes V01 from it.
- 05 lists "character selection" for Phase 07. The plan names "athlete selection" in row 07; in the architecture
  the reservation of athletes is part of the roster of Phase 05 and Interface has no 07. If the selection screen
  changes in Phase 07, the plan of that phase adds 07 to Interface in section 5 (change control of section 6).
- The map gives C08 its final evidence from Phase 08; row 09 keeps the range "C01 to C18", row 08 names C08.
- R11 and TD-011 item 1 drop the words "unless justified" of 09 tier B: stricter than the pack, not weaker.
- The twelve interface blocks are signatures; six compile alone as written. The document says so.

## 6. Record of sessions 2 and 3 (snapshot `dfe532c`), kept for reference

Result then: AC1, AC2, AC3, AC5, AC6, AC7, AC8 pass; AC4 fails in one element. Issues: (1)
`arch-module-phase-tables-disagree` (minor): the phase cells of sections 1.3, 2.2, 2.3 and 5 of
`docs/ARCHITECTURE.md` disagreed for Camera, Interface, LobbyManager, RaceManager, RaceEventBus,
PlayerController / MovementComponent, Momentum / FlowComponent, the three tool modules, the screen folders and
`scenes/pickups`. (2) `plan-phase09-evidence-includes-c19` (minor): `docs/TECHNICAL_PLAN.md` section 3 row 09
said "Captures C01 to C19" while the visual reference map gives C19 to Phase 10. Read in full in session 3: the
three documents; `MASTER_PROMPT.md` and 01 to 10 and 13 of the pack; `docs/plans/PHASE_00.md`;
`docs/REPOSITORY_AUDIT.md`; sections 3 and 6 of `TASK_DEFINITIONS.md`; section 3 of the visual reference map;
the builder's `COMMANDS.md`, `api_checks.md` and `plan_probe.gd`. The repaired snapshot differs from that one
only in the lines listed in section 1, so those readings still hold for everything else.
