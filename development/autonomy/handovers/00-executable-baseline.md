# Handover: 00-executable-baseline

## Goal

Test entry point `tests/run_all.gd` with an in-repo harness, the engineering boot scene as main scene, the additive
`project.godot` changes (main scene, TD-010, TD-012), preservation tests, `docs/TESTING_GUIDE.md`, evidence.

## State (session 1, 2026-12-22)

- Read: task, `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, `docs/plans/PHASE_00.md`, 05, wrappers, DECISIONS.
- `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`: empty
  (before any edit).
- API reference present in `.godot/engine_docs/`; `Logger`, `OS.add_logger`, `Script.can_instantiate`,
  `ProjectSettings.get_global_class_list` exist. `GDScriptFunctionState` has no reference file: not used.
- Nothing written yet except this file.

## Plan

1. Probes in the evidence folder: script load failure behaviour, await and timeout behaviour, `Logger`; a nested
   probe project for autoload and `class_name` under `-s`.
2. Harness (`tests/harness/`, `tests/run_all.gd`), fixtures, self-tests.
3. Boot scene and script; shared user-argument utility (TD-014 item 3).
4. `project.godot` additions; import; diff check; `save_custom` order check.
5. Preservation, boot and hygiene suites.
6. Headless and rendered runs, capture, logs; A-026 check at 1280x720.
7. `docs/TESTING_GUIDE.md`, append to `docs/TECHNICAL_PLAN.md`, row in `docs/DEVELOPMENT_STATUS.md`, `COMMANDS.md`.

## Open problems

- `docs/ARCHITECTURE.md` is outside the write scope; its section 5 state column cannot be updated by this task.

## Next action

Write and run the probes of step 1.
