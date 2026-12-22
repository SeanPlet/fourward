# Handover: 00-technical-plan-fix1-1 (repair of review findings, cycle 1)

## Goal
Fix ISS-1 (`arch-module-phase-tables-disagree`, `docs/ARCHITECTURE.md`) and ISS-2
(`plan-phase09-evidence-includes-c19`, `docs/TECHNICAL_PLAN.md` section 3) of review `REV-00-technical-plan`.
Change nothing else. Then re-run the builder's `interface_probe.gd` and `api_names_probe.gd`, update the builder's
`COMMANDS.md` and `api_names_probe_output.txt`, add a row to the Phase 00 task log of
`docs/DEVELOPMENT_STATUS.md`, and keep own evidence in `development/autonomy/evidence/00-technical-plan-fix1-1/`.

## State at the end of session 2 (2026-12-22, HEAD f5c0906): returned PARTIAL at the supervisor's request (75 % context)
**Factually no work is open.** Both defects are fixed, every check passed after the last document edit, and all
logs, the status row and this handover are written. The status is partial only because the supervisor asked for
it at the context limit. A fresh session confirms the state with the short list below and returns complete.

### What is on disk
- `docs/TECHNICAL_PLAN.md` section 3, evidence cells of rows 09 and 10 only (ISS-2): row 09 names C01 to C18
  with V01 and V02, row 10 names C19.
- `docs/ARCHITECTURE.md`, sections 1.3, 2.2, 2.3 and 5 only (ISS-1). Section 5 decides the phases: new intro
  paragraph, new column "Systems (sections 2.2 and 2.3)", lists in brackets per system for five modules; phases
  added: Race 05, Interface 05, Networking and session 07 and 09. Cells of 2.2 (two rows), 2.3 (five rows) and
  1.3 (pickups row of its own with 04, `assets/...` cell, `tests/<area>` cell) set to section 5.
- `docs/DEVELOPMENT_STATUS.md`: row `00-technical-plan-fix1-1` in the Phase 00 task log; "Last updated" line.
- Builder's `development/autonomy/evidence/00-technical-plan/COMMANDS.md`: one sentence in the introduction,
  notes in sections 8, 8.1 and 8.2, new section 12 (12.1 to 12.5).
- `development/autonomy/evidence/00-technical-plan-fix1-1/`: `COMMANDS.md` (sections 1 and 2 session 1, 3 to 10
  session 2), `phase_tables_probe.gd`, `phase_tables_probe_output.txt`, `typing_probe.gd`.
- Unchanged on purpose: `docs/DEVELOPMENT_ROADMAP.md`, `api_checks.md`, every `gdscript` block, Environment
  `01, 08`, row 07 of the technical plan. `api_names_probe_output.txt` and `interface_probe_generated.txt` were
  rewritten by the builder's probes with identical bytes.

### Results of session 2 (all after the last document edit)
- Phase tables probe: exit 0, `SYSTEMS in_2_2=23 in_2_3=11 compared=34 equal=34`, `MODULES rows=23
  with_brackets=5 union_equal=5 with_an_entry_per_phase=14 entries_equal=14`, `FOLDERS by_folder_column=36
  equal=36 by_content=13 equal=13 cells_in_words=2 not_compared=0`, three controls `found=true`,
  `PHASE_TABLES_PROBE_OK failures=0 controls_found=3`.
- Builder's `interface_probe.gd`: exit 0, `BLOCKS found=12`, `INTERFACE_PROBE_OK`. Builder's
  `api_names_probe.gd`: exit 0, `backticked_tokens=840`, counts 15 / 14 / 0 / 33 / 3 / 42 / 79,
  `API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0`.
- `typing_probe.gd`: exit 0, both scripts of this task compile with `untyped_declaration` at level 2,
  `TYPING_PROBE_OK project_untyped_level=0`.
- Blob-against-file diffs with the reviewed snapshot `dfe532c5b060f8a87076c2a1fd2662dc429c42d9`: nothing for
  the roadmap, `api_checks.md`, `api_names_probe_output.txt`, `interface_probe_generated.txt`;
  `docs/TECHNICAL_PLAN.md` 2 and 2; `docs/ARCHITECTURE.md` 45 insertions and 38 deletions.
- Reviewer probes that write no file (`rev_docs_probe.gd -- a`, `-- b`, `-- cd`, `rev_interface_probe.gd`):
  exit 0, the totals of the review.
- `tools/dev/import`: exit 0. `tools/dev/run_tests`: exit 0, `tests/run_all.gd not present`. `git status`: no
  `*.import` or `*.uid` file, `project.godot` not listed, only scope files written.
- Search for personal data over the written files: none.

## Exact next action (fresh session; about ten commands, no reading of the pack or of whole documents)
1. `git status --short --untracked-files=all`: expect the list of section 8 of this task's `COMMANDS.md` plus
   `typing_probe.gd`.
2. Run and compare with the results above: the phase tables probe
   (`tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe.gd`),
   the same form for `typing_probe.gd`, the builder's `interface_probe.gd` and `api_names_probe.gd`, then
   `tools/dev/import` and `tools/dev/run_tests`.
3. If every result is as above: change the heading "State at the end of session 2" of this file to say that
   session 3 confirmed it, and return the structured output with status complete. Write nothing else.
4. Only if a result differs: read section 12 of the builder's `COMMANDS.md` and sections 5 to 8 of this task's
   `COMMANDS.md`, find the difference, and repair it inside sections 1.3, 2.2, 2.3 and 5 of
   `docs/ARCHITECTURE.md`.

## Constraints (do not re-derive)
- `api_checks.md` and `interface_probe_generated.txt` are outside the write scope. `api_checks.md` says "840
  tokens", so every edit of the three documents must be neutral in backticked tokens.
- No `gdscript` block may change: `interface_probe_generated.txt` must keep blob id
  `6b0ff696df023b65aafc05d726a67acd890b5bed` after `interface_probe.gd` rewrites it.
- Exact diff of a file against the reviewed snapshot, also for untracked files:
  `git diff dfe532c5b060f8a87076c2a1fd2662dc429c42d9:docs/ARCHITECTURE.md docs/ARCHITECTURE.md` (blob against
  file). `git diff <commit> -- <path>` is useless here: it shows untracked files as deleted.
- Never copy the owner column of `ls -l` or the `Usage:` line of `--help` into evidence.
- The reviewer's `rev_docs_probe.gd` and `rev_interface_probe.gd` write no file and may be run as a regression
  check; `rev_plan_facts_probe.gd` writes into the reviewer's folder and must not be run.

## Open problems
- None. Observations for the re-review, not changed: (1) `docs/TECHNICAL_PLAN.md` section 4 starts the
  script-hygiene suite in Phase 00, while section 1.3 lists `hygiene` among the `tests/<area>` folders; the cell
  no longer gives one number for all of them. (2) Row 07 of the technical plan, section 3, does not name V01,
  which the map gives to "07 and 09"; the repair was limited to rows 09 and 10. (3) `tools/dev/import` was not
  run again after `typing_probe.gd` was added; `development/` has a `.gdignore`, so the import does not see it.
