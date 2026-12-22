# Handover: 00-technical-plan

## Goal
Write `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_ROADMAP.md`; add this task's row to the
`Phase 00 task log` of `docs/DEVELOPMENT_STATUS.md`; evidence `COMMANDS.md` and `api_checks.md` in
`development/autonomy/evidence/00-technical-plan/`. Documents only: no game code, no `project.godot` change.

## State at the end of session 4 (2026-12-22, HEAD f5c0906): COMPLETE

Checkpoints were written on the supervisor's request (66 % context, then the periodic one). All deliverables, the
evidence files, the status row and the closing checks are done and logged. Both document probes and the closing
checks (`tools/dev/import`, `tools/dev/run_tests`, `git status --short`) were run after the last edit of the files
under `docs/`, and the last search for personal data was run over the final files (nothing found). Session 4
returns the structured output: status complete, commit message
`docs(plan): add technical plan, architecture and development roadmap`.

If a later session finds this task still open: do NOT redo the work. Confirm that `git status --short` shows only
the files listed under "Exact commands and outcomes" and return the structured output.

## What exists
- `docs/TECHNICAL_PLAN.md`: sections 0 rules, 1 assumptions `A-001` to `A-034` (each verified with evidence, or
  unverified), 2 decisions `TD-001` to `TD-020` (six fields each), 3 approach per phase with the 05 gates, 4 test
  strategy, 5 risks `TR-01` to `TR-16`, 6 external prerequisites.
- `docs/ARCHITECTURE.md`: sections 0 to 6 (1 layout, 2 modules with the 21 systems of MASTER 15, 3 layer rules R1
  to R12, 4 proposed interfaces with twelve `gdscript` blocks, 5 implementing phase, 6 change control). Design
  only; every module is "not implemented".
- `docs/DEVELOPMENT_ROADMAP.md`: sections 0 to 6 (1 phases with the 05 texts, 2 Phase 00, 3 the 16 living
  documents, 4 external prerequisites, 5 future backlog as deferred, 6 change control).
- `docs/DEVELOPMENT_STATUS.md`: the row of `00-technical-plan` in the Phase 00 task log, the "Last updated" line,
  the Phase 00 summary cell (tasks 1 to 3 of 8) and one line under "Where to look".
- Evidence folder: `COMMANDS.md` (sections 1 to 11, all real), `api_checks.md`, `plan_probe.gd`,
  `untyped_fixture.gd`, `settings_order_probe.godot`, `interface_probe.gd`, `interface_probe_generated.txt`,
  `api_names_probe.gd`, `api_names_probe_output.txt`, `own_scripts_probe.gd`.

## Session 4: what was done
- Read the three documents in full and spot-checked them against 05 (all eleven deliverables and gates, word for
  word), MASTER 15 to 17, plan sections 2, 4.3 to 4.8 and 7, the durations of 01 (TD-002 item 5), D-022 and
  D-025. No disagreement found.
- Edits of the documents: the status legend of the assumptions register is two-valued (verified / unverified);
  A-009, A-010 and A-011 are "verified ... from stored evidence" and name the PLAN-00 result files that were
  read; A-012 is "unverified by a worker"; A-030 is "unverified (a planning assumption)"; TR-02 says "Client
  replay after a correction"; one comment line of the `InputFrame` block says "client replay". No decision and
  no number changed.
- New evidence script `own_scripts_probe.gd`: the four probe scripts of this task compile with
  `untyped_declaration` at level 2 (`OWN_SCRIPTS_PROBE_OK`). A-016 and one sentence of TD-012 item 3 were extended
  to name this evidence (`COMMANDS.md` section 8.3).
- `api_checks.md` rewritten: 840 tokens; a row for `FileAccess`, `Image`, `ResourceLoader`, `Window`; a row for
  `--gpu-profile`; rows for the physics-step search and for `export_presets.cfg`; every line number confirmed by
  fresh searches, which are reproduced in `COMMANDS.md` section 10.

## Exact commands and outcomes of session 4 (all exit 0)
- `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/api_names_probe.gd`
  (last run, after the last document edit): `backticked_tokens=840`, counts 15 / 14 / 0 / 33 / 3 / 42 / 79,
  `API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0`.
- `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/interface_probe.gd`
  (last run, after the last document edit): `BLOCKS found=12`, twelve `CLASS` lines, `INTERFACE_PROBE_OK`.
- `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/own_scripts_probe.gd`:
  four `SCRIPT` lines with `compiles_with_untyped_declaration_2=true`, control `false`, `OWN_SCRIPTS_PROBE_OK`.
- `tools/dev/import`: no `Parse Error:` or `SCRIPT ERROR:` line.
- `tools/dev/run_tests`: `tests/run_all.gd not present`.
- `git status --short`: the supervisor's five ledgers and three daily reports; ` M docs/DEVELOPMENT_STATUS.md`;
  untracked: the evidence folder, this handover, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_ROADMAP.md`,
  `docs/TECHNICAL_PLAN.md`. No `*.import` or `*.uid` file appeared.
- `git diff --stat -- docs/DEVELOPMENT_STATUS.md project.godot new_script.gd`: only
  `docs/DEVELOPMENT_STATUS.md` (6 insertions, 2 deletions).
- Search for personal data (Grep tool) over the four docs files, the evidence folder and this handover: nothing
  found; the only matches are the file names `@GlobalScope.xml` and `@GDScript.xml` and two git format
  placeholders in the row of task `00-repo-audit`.

## Rules for anyone who edits these documents again
- After any edit of one of the three documents, run both probes again and update `COMMANDS.md` section 8 and the
  token count in `api_checks.md` ("How the list was made").
- Do not re-run `plan_probe.gd` unless a decision about `project.godot` changes: its logged output of 2026-12-19
  is the evidence of A-013 to A-020.
- Never copy the `Usage:` line of `tools/dev/godot --help` or the owner column of an `ls -l` listing into
  evidence: both show a user name or a user-profile path.
- Later tasks append to the registers; they never rewrite an entry.

## Facts worth keeping
- `DECISIONS.md` supersedes the audit on export templates and exported builds (D-022), the pinned engine copy
  (D-024) and the hardware targets (D-025, a delegated assumption; the owner's own agreement stays open).
- Unverified after this task: A-005, A-007, A-012, A-021 to A-034, A-018 for an editor save; the tick rate
  (proposed until Phase 01); nothing of the architecture is implemented; Steam.
- Task `00-executable-baseline` applies TD-010 (two viewport keys), TD-012 (one warning key) and TD-013, and
  records what it observes for A-018, A-026, A-031 and A-033.

## Open problems
- None.

## Exact next action
- None for this task. If the independent review asks for a repair, start from its findings and follow the rules
  above.
