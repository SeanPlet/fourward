# Handover: 00-technical-plan

## Goal
Write `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_ROADMAP.md`; add this task's row to the
`Phase 00 task log` of `docs/DEVELOPMENT_STATUS.md`; evidence `COMMANDS.md` and `api_checks.md` in
`development/autonomy/evidence/00-technical-plan/`. Documents only: no game code, no `project.godot` change.

## State at the end of session 3 (2026-12-22, HEAD f5c0906; stopped by the supervisor at 79 % context; partial)

The three documents are COMPLETE and were reviewed against their sources in session 3. Nine review fixes were
applied to them (list below). **What remains is only the closing work (steps 1 to 6 below): about one short
session. Do NOT re-read the pack or re-review the documents.**

Verified in session 3 by re-reading the sources (do not repeat):
- Every deliverable and gate quoted in the roadmap (section 1) and in the plan (section 3) is word for word the
  text of `05_IMPLEMENTATION_PHASES.md`.
- The quotes and numbers taken from MASTER, 01, 02, 03, 04, 07, 08, 09, 11 and 13 are exact.
- The cited sections of the audit, `KNOWN_ISSUES.md`, `DECISIONS.md` (D-013, D-020, D-022, D-024, D-025),
  `ART_ASSET_PLAN.md` and `VISUAL_REFERENCE_MAP.md` (capture ids A01 to A06, E01 to E05, C01 to C19) exist and say
  what the documents claim.
- TD-017 agrees with plan section 7.5 and with the definition of `00-renderer-selection`; TD-010 and TD-012 agree
  with the definition of `00-executable-baseline`; TD-020 agrees with D-022 and the worker contract.
- All 21 systems of MASTER section 15 have a row in ARCHITECTURE 2.2; the roadmap lists all 16 living documents.
- Privacy Grep (pattern for the owner's name, user-profile paths, e-mail addresses, machine names) over the four
  docs files and the evidence folder, run BEFORE the fixes: no real match (the only hits were the file names
  `@GlobalScope.xml` and `@GDScript.xml` in `api_checks.md`). The fixes added no such data.

Fixes applied in session 3 (all confirmed on disk by a Grep count: 20 `### TD-` headings, 20 `Consequences`):
- `docs/TECHNICAL_PLAN.md`: header line now names both dates and HEADs; a `Consequences` bullet added to TD-009,
  TD-011, TD-013, TD-014, TD-015, TD-016, TD-017, TD-018, TD-019, TD-020 (every decision now has all six fields);
  A-026 extended (window opened without a size argument is 1920x1080); new rows **A-033** (`class_name` usable by
  name in a `-s` run after import; unverified; task `00-executable-baseline` records it) and **A-034**
  (`OS.is_debug_build()` false in an exported release build; unverified; first exported release build records
  it); TD-002 consequences reworded (no replay feature for players is planned); TD-004 Links gained "API (the 3D
  physics server has no step method that a script can call)"; TD-010 consequences marked expected and checked by
  task 4; TD-012 context quotes MASTER 2 and `CLAUDE.md` separately, cites the PROBE for level-1 warnings, and
  names `untyped_fixture.gd` as the deliberate untyped control; TD-017 item 8 clarified (provisional reference
  takes the incumbent's place, rules 5 to 7 apply, nothing selected if no candidate qualifies) and its Links give
  the full path of `TASK_DEFINITIONS.md`; section 6 column header is "Status on 2026-12-22".
- `docs/ARCHITECTURE.md`: section 4.7 heading is now "The seam to the presentation: driver and event bus" with one
  sentence on the layer of `SimulationDriver` (P, `scripts/app`) and `RaceEventBus` (S, `scripts/race`); the
  AIController row cites "(MASTER 12; 04)". **No `gdscript` block was changed.**
- `docs/DEVELOPMENT_ROADMAP.md`: the voices row of section 4 cites `docs/ART_ASSET_PLAN.md` sections 10 and 11.

## REMAINING, in this order (checkpoint the handover after each step)

1. **Re-run both probes** (the documents changed, so their logged output is stale):
   `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/api_names_probe.gd`
   Expect `API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0`. The token count (was 807) and maybe the
   list counts change: update `COMMANDS.md` section 8.2 (first line, last line, the counts sentence) and the number
   807 in `api_checks.md` ("How the list was made"). If `missing_members` or `setting_like_unknown` is not 0, a
   fix introduced an unknown name: read the output file and correct the document.
   `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/interface_probe.gd`
   Expect `BLOCKS found=12`, twelve `CLASS` lines, `INTERFACE_PROBE_OK`. Update `COMMANDS.md` section 8.1 only if
   a line differs, and replace its closing sentence "It ran before the paragraph ... was added" by the statement
   that it was re-run on 2026-12-22 after the last edit of the document. Do NOT re-run `plan_probe.gd`.
2. **Update `api_checks.md`** (small edits):
   - section 2 or 6: add the negative check behind TD-004: Grep of `.godot/engine_docs/doc/classes/` files
     `PhysicsServer*.xml` for `method name="[a-z_]*step[a-z_]*"` found only `PhysicsServer2DExtension.xml:936` and
     `PhysicsServer3DExtension.xml:1328` (the virtual `_step` of a server implementation); `PhysicsServer3D.xml`
     has no method whose name contains `step` (run in session 3);
   - section 5: add a row for the roadmap's prose mention "the engine's own GPU profile output": help line
     `--gpu-profile  R  Show a GPU profile of the tasks that took the most time during frame rendering.`
     (in `COMMANDS.md` section 7); and put the backticks back around `OS.get_cmdline_user_args()` in the quoted
     `--` line (then drop the sentence that says they were left out);
   - note that A-034 uses `OS.is_debug_build` (already listed; its value in a release build is unverified) and
     A-033 uses `class_name` and `-s` (already listed);
   - change the date line to say the list was re-checked after the session-3 fixes.
3. **Status row**: add this task's row to the `Phase 00 task log` table of `docs/DEVELOPMENT_STATUS.md`, directly
   after the `00-visual-reference-map` row (columns: task id; date `2026-12-19 to 2026-12-22`; what now exists;
   exact verification commands; result; evidence path; unverified items). Change the "Last updated" line to name
   this task and 2026-12-22, and the Phase 00 cell of the Summary table to: tasks 1 to 3 of 8 (`00-repo-audit`,
   `00-visual-reference-map`, `00-technical-plan`) have written their documents and evidence; tasks 4 to 8 and the
   gate review have not started. Touch nothing else in that file.
   Commands for the row: the `plan_probe.gd` command (`COMMANDS.md` section 4), the two probe commands of step 1,
   `tools/dev/godot --help`, `tools/dev/import`, `tools/dev/run_tests`, `git status --short`.
   Unverified items for the row: every assumption marked unverified in the plan (A-005, A-007, A-021 to A-029,
   A-031 to A-034), A-018 for an editor save, the tick rate (proposed until Phase 01), that nothing of the
   architecture is implemented, the owner's agreement of the hardware targets, Steam.
4. **Closing checks**: run `tools/dev/import`, then `tools/dev/run_tests` (expected `tests/run_all.gd not present`,
   exit 0), then `git status --short`. In `COMMANDS.md`: replace section 9 with the three real outputs and exit
   statuses; add a short section for session 3 (start `git status --short`: same list as section 6 plus
   `docs/ARCHITECTURE.md` and `docs/DEVELOPMENT_ROADMAP.md` untracked; the review, the fixes listed above, the two
   Greps); remove the sentence "**This log is not complete yet** ..." from its first paragraph. The final status
   must show only: the supervisor's ledgers and reports, this handover, the evidence folder, and the four docs
   files (`TECHNICAL_PLAN.md`, `ARCHITECTURE.md`, `DEVELOPMENT_ROADMAP.md` untracked; `DEVELOPMENT_STATUS.md`
   modified). No `*.import` or `*.uid` file may appear.
5. **Privacy Grep again** over the four docs files and the evidence folder (pattern used in session 3:
   `(?i)(<owner name>|users[\\/]|appdata|localappdata|userprofile|@[a-z0-9-]+\.[a-z]{2,}|desktop-[a-z0-9]+)`).
   Never copy the `Usage:` line of `tools/dev/godot --help` into evidence (it prints a user-profile path).
6. **Self-check** the eight acceptance criteria against the files and return the structured output: `task_id`
   `00-technical-plan`, status complete, commit message
   `docs(plan): add technical plan, architecture and development roadmap`.

## Files
- `docs/TECHNICAL_PLAN.md`: sections 0 rules, 1 assumptions `A-001` to `A-034`, 2 decisions `TD-001` to `TD-020`,
  3 approach per phase with the 05 gates, 4 test strategy, 5 risks `TR-01` to `TR-16`, 6 external prerequisites.
- `docs/ARCHITECTURE.md`: sections 0 to 6 (1 layout, 2 modules, 3 layer rules R1 to R12, 4 proposed interfaces with
  twelve `gdscript` blocks, 5 implementing phase, 6 change control). The plan cites its sections 1, 2.1, 3 and 4.
- `docs/DEVELOPMENT_ROADMAP.md`: sections 0 to 6 (1 phases, 2 Phase 00, 3 living documents, 4 external
  prerequisites, 5 future backlog, 6 change control). The plan cites its section 4.
- Evidence folder: `COMMANDS.md` (sections 1 to 8 real; section 8 is stale until step 1; section 9 is a stub),
  `api_checks.md` (complete for the state before the session-3 fixes; step 2 brings it up to date),
  `plan_probe.gd`, `untyped_fixture.gd`, `settings_order_probe.godot`, `interface_probe.gd`,
  `interface_probe_generated.txt`, `api_names_probe.gd`, `api_names_probe_output.txt`.

## Facts worth keeping
- `DECISIONS.md` supersedes the audit on export templates and exported builds (D-022), the pinned engine copy
  (D-024) and the hardware targets (D-025, a delegated assumption; the owner's own agreement stays open).
- Ledger state on 2026-12-22: `PLAN-00`, `00-repo-audit`, `00-visual-reference-map` passed; this task running;
  tasks 4 to 8, `GATE-00` and all later plan and gate tasks pending.
- No command was run in session 3 except `git status --short` at the start (output: the five modified supervisor
  ledgers and reports; untracked: the evidence folder, this handover, `reports/DAILY-2026-12-20/21/22.md`,
  `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/TECHNICAL_PLAN.md`; exit 0).

## Open problems
- None blocking.
