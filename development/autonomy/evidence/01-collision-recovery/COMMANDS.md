# Commands of task 01-collision-recovery

Every command of the task with its real output. Nothing here is copied from memory or estimated.

## Session 1 (2026-12-23, repository HEAD `bbde801`)

**No command was run in this session.** The session read the specification, the plan and the existing code
with the file tools, wrote the design into the handover
(`development/autonomy/handovers/01-collision-recovery.md`), and edited two files:

- `scripts/movement/movement_config.gd`: five new tunables (`minor_recovery_seconds` 0.35,
  `major_recovery_seconds` 1.2, `fall_recovery_seconds` 1.5, `recovery_protection_seconds` 0.75,
  `minor_hit_speed_factor` 0.5) with their checks in `problems()`.
- `resources/movement/movement_config.tres`: the same five values.

Then the supervisor's context message ended the session. **Not verified:** that the edited script compiles,
and the state of the test run. The handover names the three suites that are expected to fail until their
tables follow (`tests/data/test_movement_defaults.gd`, `tests/movement/test_movement_config.gd`,
`tests/architecture/test_interface_document.gd`). `tools/dev/import` and `tools/dev/run_tests` were **not
run** by this session; session 2 starts with both and records their output here.
