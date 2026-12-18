# Fourward development status

_Last updated: 2026-12-18 by task `00-repo-audit` (Phase 00). "Inherited" marks a statement that the Phase 00-A
setup session recorded and that has not been checked since._

## Summary

| Area | Status | Evidence |
|---|---|---|
| Phase 00-A: autonomy supervisor and backup | Built and tested (inherited):<br>- mock suite 81/81;<br>- real F/O/S/H smoke COMPLETE;<br>- real GitHub push and restore PASS.<br>**Armed and running** since 2026-12-18. | `development/autonomy/evidence/00A-supervisor/`; decision D-019 in `development/autonomy/DECISIONS.md`; `development/autonomy/HANDOVER.md` ("mission: RUNNING") |
| Phase 00: repository audit | **In progress.** The plan is done (`PLAN-00`, commit `324716b`). Task 1 of 8, `00-repo-audit`, has written its documents and evidence (task log below). Tasks 2 to 8 and the gate review have not started. | `docs/plans/PHASE_00.md`; `development/autonomy/tasks.json` |
| Phases 01 to 10 (game) | Not started. | `development/autonomy/tasks.json` (their plan tasks are pending) |
| Game content in the repository | The original Godot 4.8 project only, unchanged since commit `d8ccdcf`: `project.godot` (Forward+, Jolt Physics, D3D12), `icon.svg`, `new_script.gd`. No main scene, no input action, no test and no gameplay yet. | `docs/REPOSITORY_AUDIT.md` sections 1 and 4 to 6 |

## Environment (2026-12-18)

| Item | Value | Status | Evidence |
|---|---|---|---|
| Engine | Godot `4.8.stable.steam.6b1d9928d`, an editor build | verified by `00-repo-audit` | `docs/REPOSITORY_AUDIT.md` section 2 |
| Export templates | Reported not installed by the setup session, not re-verified; the real export command is run by task `00-performance-baseline` | inherited | `docs/KNOWN_ISSUES.md` KI-001 |
| Engine update mode | Automatic update was on at kickoff; the present setting is unknown | inherited; unverified | Decision D-013; KI-010 |
| Blender | 5.3.0 | verified by `00-repo-audit` | `docs/REPOSITORY_AUDIT.md` section 2 |
| ffmpeg, ffprobe | 9.0 (a GPL build; development tool only) | verified by `00-repo-audit` | `docs/ASSET_LICENSES.md` section 4 |
| Git, Python, Claude Code | Git 2.49 with LFS, Python 3.11 (uv), Claude Code 2.1.352 | inherited from Phase 00-A, not re-verified | KI-011 |
| Reference PC: operating system | Windows 10, version `10.0.19045` (the edition "Home" is inherited) | version verified by `00-repo-audit` | `engine_audit.json` [`os`] |
| Reference PC: graphics | NVIDIA GeForce RTX 3080 Ti, driver `32.0.16.2147` | verified by `00-repo-audit` | `render_probe_*.json` |
| Reference PC: processor and memory | Intel i7-8700K, 12 logical cores, 34,289,475,584 bytes of memory | measured by the planning task, not re-measured | `development/autonomy/evidence/PLAN-00/probe_headless.json` |
| Steam binding | None in the engine or the repository | verified by `00-repo-audit` | `docs/REPOSITORY_AUDIT.md` section 3.5; KI-005 |

**Not available here:** lower-spec hardware, a representative midrange PC agreed with the owner, Steam multiplayer
with real accounts, platform profilers and human playtesters. These are external or blocked items. They are listed
in `docs/KNOWN_ISSUES.md` (KI-003 to KI-007), reported as unverified and never claimed as done.

## Corrections made by `00-repo-audit`

The setup session wrote this file before the mission was armed. These statements were stale at audit time:

| Earlier statement | Statement now | Evidence |
|---|---|---|
| "Not armed. Waiting for the owner's preflight and approval." | Armed and running | The owner's approval is decision D-019 (commit `6d8731e`). The supervisor's `development/autonomy/HANDOVER.md` reports "mission: RUNNING". The supervisor has finished `PLAN-00` (commit `324716b`) and started this task. The arm record itself is in the supervisor's runtime folder, which workers cannot read |
| "Phases 00–10 (game): Not started." | Phase 00 is in progress; phases 01 to 10 are not started | `development/autonomy/tasks.json`: `PLAN-00` is PASSED with commit `324716b`, `00-repo-audit` is running, every other task is pending. `git log --oneline` in `development/autonomy/evidence/00-repo-audit/COMMANDS.md` section 5 |
| "Export templates are not installed." (under "Verified environment") | Reported not installed by the setup session, not re-verified | A worker may not list the engine's data folder, which is outside the repository. KI-001 |
| "Steam auto-update is on; the owner preflight changes this." | On at kickoff; present setting unknown | Decision D-013; `development/autonomy/PREFLIGHT.md` step 3; KI-010 |
| Tools listed together as verified | Godot, Blender and ffmpeg verified again; Git, Python and Claude Code inherited | `COMMANDS.md` section 4; workers cannot run the other version commands |
| "Reference PC: Windows 10 Home 19045, i7-8700K, RTX 3080 Ti." | Split by source: operating-system version and graphics adapter verified, processor and memory from the planning probe, edition inherited | `engine_audit.json` [`os`]; `render_probe_*.json`; `evidence/PLAN-00/probe_headless.json` |
| "Game content ... No gameplay yet." | Still true; now with evidence, and with the missing main scene, input actions and tests named | `docs/REPOSITORY_AUDIT.md` sections 4 to 6 |

## Known risks

- **Subscription usage limits** set the pace of development. The mission ends at **2027-01-03 23:59 SAST**
  whether or not all phases are done (decisions D-014 and D-016).
- **Visual capture** needs an unlocked desktop session (KI-022). Four rendered probes worked on 2026-12-18.
- **Only an editor build can be run by workers**, and the only machine is far above midrange (KI-001 to KI-004).
- The full lists are `docs/KNOWN_ISSUES.md` and section 10 of `docs/REPOSITORY_AUDIT.md`.

## Phase 00 task log

Each Phase 00 task adds one row.

| Task id | Date | What now exists | Exact verification commands | Result | Evidence path | Unverified items |
|---|---|---|---|---|---|---|
| `00-repo-audit` | 2026-12-18 | `docs/REPOSITORY_AUDIT.md`, `docs/ASSET_LICENSES.md`, `docs/KNOWN_ISSUES.md`; this file corrected; empty `development/.gdignore` and `docs/.gdignore`; the engine audit script with its result and four renderer start-up probes | `tools/dev/import`<br>`git status --short --untracked-files=all`<br>`tools/dev/godot --headless -s res://development/autonomy/evidence/00-repo-audit/engine_audit.gd`<br>`git ls-files -s -- . ":(exclude)Fourward_Development_Pack_V5_3" ":(exclude)tools" ":(exclude)development"`<br>`git log --oneline`<br>`git show --stat --format="commit %H%nsubject: %s%ncommitter date: %cI" d8ccdcf`<br>`git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`<br>`git diff --stat d8ccdcf HEAD -- .gitignore .gitattributes`<br>`tools/dev/godot --version`<br>`tools/dev/blender --version`<br>`tools/dev/ffmpeg -version`<br>`tools/dev/run_tests` | Import: exit 0, no `Parse Error:` or `SCRIPT ERROR:`. No `*.import` or `*.uid` file under `development/` or `docs/`. Engine audit: `ENGINE_AUDIT_OK`, exit 0. Twelve tracked files outside the pack, `tools/` and `development/`. The diff against `d8ccdcf` is empty. `run_tests`: `tests/run_all.gd not present`, exit 0 | `development/autonomy/evidence/00-repo-audit/` (`COMMANDS.md`, `engine_audit.gd`, `engine_audit.json`, `render_probe_*.json`) | Export templates; running an exported build; lower-spec and midrange hardware; Steam; platform profilers; human playtests; the tool versions and remote facts inherited from Phase 00-A; the licence terms of the reference images (`docs/KNOWN_ISSUES.md` KI-001 to KI-014) |

## Where to look

- Specification (binding, read-only): `Fourward_Development_Pack_V5_3/`, starting at `MASTER_PROMPT.md`.
- Phase 00 plan: `docs/plans/PHASE_00.md`.
- Audit: `docs/REPOSITORY_AUDIT.md`. Licences: `docs/ASSET_LICENSES.md`. Known issues: `docs/KNOWN_ISSUES.md`.
- Autonomy decisions and owner controls: `development/autonomy/DECISIONS.md`, `development/autonomy/PREFLIGHT.md`.
