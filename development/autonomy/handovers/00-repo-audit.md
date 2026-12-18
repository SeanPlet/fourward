# Handover: 00-repo-audit

_Session 2, 2026-12-18. Repository HEAD `324716bb2ca6ed1ff8e81e2d3da701077bce6a1a` on `dev/fourward-autonomy`.
Checkpoint written at the supervisor's 67 % context message of session 2._

## Goal

Phase 00 audit: `docs/REPOSITORY_AUDIT.md`, `docs/ASSET_LICENSES.md`, `docs/KNOWN_ISSUES.md`, updated
`docs/DEVELOPMENT_STATUS.md`, `.gdignore` hygiene, evidence in `development/autonomy/evidence/00-repo-audit/`
(`COMMANDS.md`, `engine_audit.gd`, `engine_audit.json`).

## State of the files

| File | State |
|---|---|
| `development/.gdignore`, `docs/.gdignore` | DONE (empty; confirmed in session 2 with the Read tool and `ls -s`) |
| `evidence/00-repo-audit/engine_audit.gd`, `engine_audit.json`, four `render_probe_*.json` | DONE in session 1 (`generated_utc` 2026-12-18T15:05:58). Session 2 read the script and the JSON completely and cross-checked every engine fact of the audit against the JSON: all match |
| `docs/REPOSITORY_AUDIT.md` | WRITTEN in session 1, re-checked in session 2. Small edits still wanted (see "Next action" 4) |
| `docs/ASSET_LICENSES.md` | **DONE in session 2** (7 sections; cites "CMD section 7" for the session-2 commands and KI-001, KI-008, KI-009, KI-018, KI-021) |
| `docs/KNOWN_ISSUES.md` | **NOT WRITTEN YET** (design below) |
| `docs/DEVELOPMENT_STATUS.md` | **NOT UPDATED YET** (still the setup-session text) |
| `evidence/00-repo-audit/COMMANDS.md` | Sections 1 to 6 and 8 from session 1. **Section 7 is still a placeholder**: it must receive the session-2 commands below and the final checks |

## Session-2 commands already run (all exit 0; log them in COMMANDS.md section 7)

1. `git status --short --untracked-files=all` at the start: three supervisor ledger files modified
   (`HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`), untracked: `development/.gdignore`, `docs/.gdignore`,
   `docs/REPOSITORY_AUDIT.md`, the handover and the seven evidence files. No `*.import` or `*.uid` path.
2. `git ls-files -- "*.png" "*.jpg" "*.jpeg" "*.webp" "*.svg" "*.pdf" "*.ttf" "*.otf" "*.woff" "*.woff2" "*.wav" "*.ogg" "*.mp3" "*.flac" "*.glb" "*.gltf" "*.bin" "*.fbx" "*.blend" "*.tscn" "*.scn" "*.tres" "*.res" "*.gdshader" "*.mp4" "*.ogv" "*.zip" "*.exe" "*.dll" "*.pck" "*.ico" "*.exr" "*.hdr"`
   (33 patterns): 32 files = the 24 PNG and the PDF under `Fourward_Development_Pack_V5_3/references/`, five PNG and
   `probe_scene.tscn` under `development/autonomy/evidence/PLAN-00/`, and `icon.svg`.
3. `git ls-files -- "*LICENSE*" "*LICENCE*" "*COPYING*" "*NOTICE*" "*COPYRIGHT*" "*license*" "*licence*" "*copying*" "*notice*" "*copyright*"`:
   no output (no licence or notice file is tracked).
4. `git ls-files -- tools` (37 files), `git ls-files -- development` (35 files),
   `git ls-files -- Fourward_Development_Pack_V5_3` (44 files): the hand counts of the audit are right.
5. `git ls-tree -r -l HEAD -- development/autonomy/evidence/PLAN-00 icon.svg`: 18 entries. The PNG sizes and blob
   ids are copied into `docs/ASSET_LICENSES.md` section 2.3; `icon.svg` is 995 bytes, blob `c6bbb7d8...`.
6. `git log --oneline --diff-filter=A -- Fourward_Development_Pack_V5_3/references`:
   `4cb7009 chore(autonomy): add supervisor, task ledger and design pack`.
7. `git log --oneline --diff-filter=A -- icon.svg development/autonomy/evidence/PLAN-00`:
   `324716b docs(plan): plan phase 00 repository audit` and `d8ccdcf first commit`.
8. `ls -s development/.gdignore docs/.gdignore Fourward_Development_Pack_V5_3/.gdignore`: `0` for each of the three.
9. Grep tool, `.gitattributes`, pattern `lfs`, case-insensitive: "No matches found".
10. Grep tool, `.godot/engine_docs/doc/classes/ProjectSettings.xml`: the defaults of the audit's settings table are
    right (`stretch/mode` "disabled", `stretch/aspect` "keep", `auto_focus_strategy` 0,
    `ignore_joypad_on_unfocused_application` false, `physics_engine` "DEFAULT", `driver.windows` "vulkan",
    `multi_bounce_occlusion/enabled` false, viewport 1152 x 648); both non-default settings have an empty
    description.
11. Read tool: the five PNG files of `evidence/PLAN-00/` were opened (four show a red box on a plane, one a text
    line); `tasks.json` shows `PLAN-00` PASSED with commit `324716bb...` and the external criteria of gates 00, 01,
    05, 08, 10 (lower-spec hardware; real Steam accounts; human playtest).

## Design of `docs/KNOWN_ISSUES.md` (ids are already cited by other documents; keep them)

Columns: id, item, impact, status, what unblocks it, owning phase.

- KI-001 export templates, UNVERIFIED ("reported not installed by the setup session, not re-verified; the real
  export command is run by task `00-performance-baseline`"); Phase 00, performance gates, Phase 10.
- KI-002 running an exported build, BLOCKED (wrappers start the editor binary only; O-5).
- KI-003 lower-spec hardware, BLOCKED (external criterion of gates 00, 01, 08, 10).
- KI-004 agreement of a representative midrange PC, BLOCKED (owner away; O-10).
- KI-005 Steam binding and real Steam tests, BLOCKED (Phase 05, gate 10; O-8).
- KI-006 platform profilers, BLOCKED (only script instrumentation and `--gpu-profile`).
- KI-007 human playtests, BLOCKED (external criterion of gate 10; 06).
- KI-008 licensed fonts, music and voices, BLOCKED (phases 09, 10).
- KI-009 origin and licence terms of the reference images, UNVERIFIED (O-12).
- KI-010 engine update mode, UNVERIFIED (D-013; O-6).
- KI-011 tool versions and remote facts inherited from Phase 00-A, UNVERIFIED.
- KI-012 local networking proven by class presence only, UNVERIFIED (Phase 05).
- KI-013 Jolt determinism and single precision, UNVERIFIED (`00-technical-plan`, Phase 01).
- KI-014 asset pipeline (Blender to Godot) and `opengl3_angle` not exercised, UNVERIFIED (Phase 07).
- KI-015 UI base size 1152x648 against the 1920x1080 base of 08 section 3, OPEN (`00-technical-plan`).
- KI-016 no main scene and no automated tests, OPEN (`00-executable-baseline`).
- KI-017 input map empty, Space bound to `ui_accept` and `ui_select`, controllers ignored when unfocused, OPEN
  (phases 01, 05, 09).
- KI-018 the project icon is the engine logo, OPEN (Phase 09 or 10).
- KI-019 two non-default settings without offline description, OPEN (measured in Phase 00, tested in Phase 09).
- KI-020 large-file strategy (no LFS path, 25 MB cap, 20 binary rules only), OPEN (O-1, O-2, O-3; phases 07, 08).
- KI-021 no licence file in the public repository, OPEN (owner; O-11).
- KI-022 rendered runs need an unlocked desktop, OPEN (`PREFLIGHT.md` step 6).
- KI-023 09 metrics that need systems which do not exist yet, OPEN (Phase 01 onward).
- KI-024 starting several instances for network tests within the wrapper rules, OPEN (Phase 05 plan).
- KI-025 offline API reference has no descriptions, OPEN (every task; plan risk R9).

## Facts for `docs/DEVELOPMENT_STATUS.md` (stale statements and their evidence)

- "Not armed": the mission runs. Evidence: decision D-019 (owner approval), commit `6d8731e`, the supervisor's
  `development/autonomy/HANDOVER.md` ("mission: RUNNING"), `tasks.json` (`PLAN-00` PASSED, commit `324716b`). The
  arm record in `runtime/` is not readable by workers.
- "Phases 00-10: Not started": Phase 00 is in progress (plan committed in `324716b`; this task); phases 01 to 10
  are not started (their plan tasks are PENDING in `tasks.json`).
- "Export templates are not installed": reported by the setup session, not re-verified (KI-001).
- "Steam auto-update is on": true at kickoff (D-013); present state unverified (KI-010).
- Tools: Godot, Blender 5.3.0 and ffmpeg 9.0 verified in this task; Git 2.49 with LFS, Python 3.11 and Claude Code
  2.1.352 inherited, not re-verified.
- Reference PC: OS version `10.0.19045` and GPU with driver `32.0.16.2147` verified in this task; CPU and RAM from
  `evidence/PLAN-00/probe_headless.json`; the Windows edition is inherited.
- Add the "Phase 00 task log" table (task id, date, what now exists, exact verification commands, result, evidence
  path, unverified items) with the row of `00-repo-audit`.

## Privacy rules for whoever continues

- `ls -la` prints the local account name in the owner column: never copy that output. Use plain `ls` or `ls -s`.
- Do not write the remote URL, tool install paths or profile-relative paths into documents; refer to the keys of
  `development/autonomy/config.json` instead.
- The commit trailer in `config.json` contains an e-mail address: do not quote it.
- Do not quote copyright lines of the engine help or licence texts.
- `git show --stat d8ccdcf` without `--format` prints the author's name and address: use the `--format` form of
  COMMANDS.md section 5.

## Open problems

None. No tool call was denied in either session.

## Exact next action

1. Write COMMANDS.md section 7 (replace the placeholder) with the session-2 commands above.
2. Write `docs/KNOWN_ISSUES.md` from the design above.
3. Update `docs/DEVELOPMENT_STATUS.md` from the facts above.
4. Edit `docs/REPOSITORY_AUDIT.md`: add owner recommendations O-11 (licence file) and O-12 (document the origin and
   terms of the reference images) to section 7.7, and add the KI ids to the "Where it is handled" column of
   section 10 (A-5 KI-010, A-6 KI-019, A-7 and A-14 KI-017, A-8 KI-015, A-9 KI-013, A-10 KI-020, A-11 KI-018, A-12
   KI-025, A-13 KI-012).
5. Final checks, each logged at the end of COMMANDS.md section 7: `tools/dev/import`; `tools/dev/run_tests`;
   `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
   (must be empty); `git status --short --untracked-files=all`; `git status --short`; a privacy Grep of the files
   written (account names, profile and drive paths, e-mail addresses, environment variables).
6. Update this handover and return the structured result.
