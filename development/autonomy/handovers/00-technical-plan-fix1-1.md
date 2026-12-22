# Handover: 00-technical-plan-fix1-1 (repair of review findings, cycle 1)

## Goal
Fix ISS-1 (`arch-module-phase-tables-disagree`, `docs/ARCHITECTURE.md`) and ISS-2
(`plan-phase09-evidence-includes-c19`, `docs/TECHNICAL_PLAN.md` section 3) of review `REV-00-technical-plan`.
Change nothing else. Then re-run the builder's `interface_probe.gd` and `api_names_probe.gd`, update the builder's
`COMMANDS.md` and `api_names_probe_output.txt`, add a row to the Phase 00 task log of
`docs/DEVELOPMENT_STATUS.md`, and keep own evidence in `development/autonomy/evidence/00-technical-plan-fix1-1/`.

## State in session 2 (2026-12-22, HEAD f5c0906): all document edits applied; verification NOT yet run
Session 1 log and session 2 log: `development/autonomy/evidence/00-technical-plan-fix1-1/COMMANDS.md`.

### Done
- `docs/TECHNICAL_PLAN.md` section 3, evidence cells of rows 09 and 10 only (ISS-2, session 1). Checked in
  session 2 against `docs/VISUAL_REFERENCE_MAP.md` section 3.3: C01 to C18 are Phase 09 or earlier, V01 is
  "07 and 09", V02 is 09, C19 is 10.
- `docs/ARCHITECTURE.md` (ISS-1), session 1: section 1.3 row of obstacles and pickups split (01; 04); the
  `assets/...` first-phase cell.
- `docs/ARCHITECTURE.md` (ISS-1), session 2, steps A to F of the session 1 design, all applied:
  A. 1.3 `tests/<area>` first-phase cell. B. 2.2 intro: "Phase" repeats section 5. C. 2.2 cells of the two
  two-system rows (`PlayerController: 01, 10; MovementComponent: 01, 03` and `Momentum: 01; FlowComponent: 02`).
  D. 2.3 intro and cells: Camera `01, 03, 09`; Interface `01, 02, 05, 06, 09, 10`; Debug tools and Capture
  fixtures `01 onward`; Benchmark harness `00, then every phase`. E. Section 5 intro paragraph "This table
  decides the phases". F. Section 5 table: new column "Systems (sections 2.2 and 2.3)"; changed phase cells and
  texts of Movement and collision, Race (+05), Application shell and driver, Interface (+05), FLOW and skills,
  Networking and session (+07, +09 for LobbyManager).
- Two small deviations from the session 1 texts: the E paragraph was reworded (same content); the Movement row
  says "swept collision against obstacle proxies" so that section 5 names obstacles in Phase 01, as section 1.3
  does for `scenes/obstacles` and `resources/obstacles`.
- Deliberately unchanged: Environment stays `01, 08` in sections 2.3 and 5; sections 1.1, 1.2, 1.4, 3, 4 and 6;
  `docs/DEVELOPMENT_ROADMAP.md`; row 07 of the technical plan (the map gives V01 to "07 and 09"; the repair is
  limited to rows 09 and 10).

### Constraints (do not re-derive)
- `api_checks.md` and `interface_probe_generated.txt` are outside the write scope. `api_checks.md` says "840
  tokens", so every edit must be neutral in backticked tokens: the names probe must print
  `backticked_tokens=840` and the counts 15 / 14 / 0 / 33 / 3 / 42 / 79.
- No `gdscript` block may change: `interface_probe_generated.txt` must keep blob id
  `6b0ff696df023b65aafc05d726a67acd890b5bed` after `interface_probe.gd` rewrites it.
- The reviewed snapshot is commit `dfe532c5b060f8a87076c2a1fd2662dc429c42d9`. Exact diff of a file against it,
  also for untracked files: `git diff dfe532c5b060f8a87076c2a1fd2662dc429c42d9:docs/ARCHITECTURE.md docs/ARCHITECTURE.md`
  (blob against file). `git diff <commit> -- <path>` is useless here: it shows untracked files as deleted.
- Never copy the owner column of `ls -l` or the `Usage:` line of `--help` into evidence.
- The reviewer's `rev_docs_probe.gd` and `rev_interface_probe.gd` write no file and may be run as a regression
  check; `rev_plan_facts_probe.gd` writes into the reviewer's folder and must not be run.

## Exact next action
1. Write `development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe.gd` (typed GDScript,
   `extends SceneTree`, reads only `res://docs/ARCHITECTURE.md`): for every row of sections 2.2 and 2.3 find the
   one row of section 5 whose "Systems" cell names it (the two-part rows of 2.2 by each part), take the bracket
   list of that system or else the module list, and compare phase numbers and the words "onward", "every phase",
   "boundary only" with the cell of 2.2 or 2.3; check that the module list is the union of its systems; compare
   the first phases of the folders of 1.2 and 1.3 that section 5 lists; print one line per system and
   `PHASE_TABLES_PROBE_OK` or a failure with exit code 1. Run it with
   `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe.gd`.
2. Run the builder's `interface_probe.gd` and `api_names_probe.gd` (expect `BLOCKS found=12`,
   `INTERFACE_PROBE_OK`, `backticked_tokens=840`, `API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0`).
3. Run the blob-against-file diffs of the three documents (the roadmap must print nothing), `tools/dev/import`,
   `tools/dev/run_tests`, `git status --short`.
4. Update the builder's `COMMANDS.md` (intro lines, section 8 with the new runs, a new section 12 for this
   repair), add the row of this task to the Phase 00 task log of `docs/DEVELOPMENT_STATUS.md` (and its "Last
   updated" line), extend `COMMANDS.md` of this task's evidence folder, update this handover and return the
   structured output with status complete.

## Open problems
- None. Observations for the re-review, not changed: (1) `docs/TECHNICAL_PLAN.md` section 4 starts the
  script-hygiene suite in Phase 00, while section 1.3 lists `hygiene` among the `tests/<area>` folders; the cell
  no longer gives one number for all of them. (2) Row 07 of the technical plan, section 3, does not name V01.
