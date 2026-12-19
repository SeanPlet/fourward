# Fourward development status

_Last updated: 2026-12-19 by task `00-visual-reference-map` (Phase 00). "Inherited" marks a statement that the Phase 00-A
setup session recorded and that has not been checked since._

## Summary

| Area | Status | Evidence |
|---|---|---|
| Phase 00-A: autonomy supervisor and backup | Built and tested (inherited):<br>- mock suite 81/81;<br>- real F/O/S/H smoke COMPLETE;<br>- real GitHub push and restore PASS.<br>**Armed on 2026-12-18.** The supervisor has worked through the task queue since then. It pauses while a subscription usage limit resets and then resumes by itself. | `development/autonomy/evidence/00A-supervisor/`; decision D-019 in `development/autonomy/DECISIONS.md`; the supervisor's `development/autonomy/RUN_LOG.jsonl`, `tasks.json` and `HANDOVER.md` (see "Corrections" below) |
| Phase 00: repository audit | **In progress.** The plan is done (`PLAN-00`, commit `324716b`). Tasks 1 and 2 of 8, `00-repo-audit` and `00-visual-reference-map`, have written their documents and evidence (task log below). Tasks 3 to 8 and the gate review have not started. | `docs/plans/PHASE_00.md`; `development/autonomy/tasks.json` |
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

The setup session wrote this file before the mission was armed. The statements below were stale or unsupported
at audit time. The first column describes the earlier text; its exact wording is the committed version of this
file at `324716b` (blob `a37563b4`), which is reproduced in `COMMANDS.md` section 7.3. "`COMMANDS.md`" in this
table is `development/autonomy/evidence/00-repo-audit/COMMANDS.md`.

| What the earlier text said | Statement now | Evidence |
|---|---|---|
| The supervisor was built and tested but had not been armed yet: it was waiting for the owner's preflight and approval | Armed on 2026-12-18; the task queue is being worked through, with pauses while a usage limit resets | The owner's approval is decision D-019 (commit `6d8731e`). `RUN_LOG.jsonl` starts with `supervisor_start` at 2026-12-18T12:56:19Z and records `plan_applied` and `green_commit` for `PLAN-00` (commit `324716b`) at 14:57:09Z. `tasks.json` lists this task as `RUNNING` in its third session. The supervisor's `HANDOVER.md` states the mission state at the moment it was written (`WAITING_USAGE` with a resume time when this task read it). `COMMANDS.md` section 7.3. The arm record itself is in the supervisor's runtime folder, which workers cannot read |
| One status for all game phases together, 00 to 10: none had started | Phase 00 is in progress; phases 01 to 10 are not started | `tasks.json`: `PLAN-00` is `PASSED` with commit `324716b`, `00-repo-audit` is `RUNNING`, every other task is `PENDING`, and phase `00` is `OPEN` (started 2026-12-18T12:56:21Z). `git log --oneline` in `COMMANDS.md` section 5 |
| Export templates were listed as missing under the heading "Verified environment" | Reported not installed by the setup session, not re-verified | A worker may not list the engine's data folder, which is outside the repository. KI-001 |
| The engine's automatic update through its store client was on, to be changed by the owner's preflight | On at kickoff; present setting unknown | Decision D-013; `development/autonomy/PREFLIGHT.md` step 3; KI-010 |
| All tools were listed together as verified | Godot, Blender and ffmpeg verified again; Git, Python and Claude Code inherited | `COMMANDS.md` section 4; workers cannot run the other version commands (KI-011) |
| The reference PC was given in one line (operating system with edition, processor, graphics card) | Split by source: operating-system version and graphics adapter verified, processor and memory from the planning probe, edition inherited | `engine_audit.json` [`os`]; `render_probe_*.json`; `evidence/PLAN-00/probe_headless.json` |
| The game content was described as the original project with no gameplay | Still true; now with evidence, and with the missing main scene, input actions and tests named | `docs/REPOSITORY_AUDIT.md` sections 4 to 6 |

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
| `00-visual-reference-map` | 2026-12-18; closing checks 2026-12-19 | `docs/VISUAL_REFERENCE_MAP.md`: one entry for each of the 24 reference PNGs, the 13 screens of 08 section 4 and the 5 areas of 13 section 3 mapped to references and captures, the capture catalogue with the minimum screenshot lists, the capture-setup conventions, 21 illustrative elements with their overriding clauses. `docs/ART_ASSET_PLAN.md`: nine asset categories with 09 tier or budget class, production approach, owning phase and provenance rule; 15 blocked, external or unverified items with their fallback; the stress-scene composition estimate. Four evidence probes with their results (reference images, Blender export and bake, glTF load, engine font) | `tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/reference_probe.gd`<br>`tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/font_probe.gd`<br>`tools/dev/blender --python development/autonomy/evidence/00-visual-reference-map/blender_probe.py`<br>`tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/glb_probe.gd`<br>`tools/dev/ffmpeg -hide_banner -h filter=flite`<br>`tools/dev/import`<br>`tools/dev/run_tests`<br>`git status --short -- Fourward_Development_Pack_V5_3`<br>`git status --short --untracked-files=all` | All 24 PNGs were opened, and opened again on 2026-12-19 for a comparison with the map (no contradiction); the PDF has 12 pages that match the page PNGs. Reference probe: `REFERENCE_PROBE_OK`, `pngs_loaded=24/24 crops_identical=4/4`. Font probe: `FONT_PROBE_OK`, the built-in font is Open Sans SemiBold. Blender probe: `BLENDER_PROBE_OK essential=True realtime_render=True`. glTF probe: `GLB_PROBE_OK`. Import: no `Parse Error:` or `SCRIPT ERROR:`. `run_tests`: `tests/run_all.gd not present`. The design-pack status command printed nothing. All without a non-zero exit status | `development/autonomy/evidence/00-visual-reference-map/` (`COMMANDS.md`, `images_inspected.md`, `reference_probe.json`, `blender_probe.json`, `glb_probe.json`, `font_probe.json` and the four probe scripts) | Every count in the stress-scene estimate is an estimate from concept art. The editor import of `.glb` files (KI-014); how the emboldened and slanted built-in font looks, and whether an exported build draws it; the licence of the `flite` voices in ffmpeg; trademark clearance of invented names; whether a 2560x1080 window opens at full size; how any audio sounds. Decision D-022 records that export templates are installed and exported builds can be run; the rows for KI-001 and KI-002 above and in `docs/KNOWN_ISSUES.md` were written before it and were not changed by this task |

## Where to look

- Specification (binding, read-only): `Fourward_Development_Pack_V5_3/`, starting at `MASTER_PROMPT.md`.
- Phase 00 plan: `docs/plans/PHASE_00.md`.
- Audit: `docs/REPOSITORY_AUDIT.md`. Licences: `docs/ASSET_LICENSES.md`. Known issues: `docs/KNOWN_ISSUES.md`.
- Approved references, screen by screen: `docs/VISUAL_REFERENCE_MAP.md`. Asset plan: `docs/ART_ASSET_PLAN.md`.
- Autonomy decisions and owner controls: `development/autonomy/DECISIONS.md`, `development/autonomy/PREFLIGHT.md`.
