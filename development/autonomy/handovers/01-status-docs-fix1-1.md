# Handover 01-status-docs-fix1-1 (session 1, status complete)

Goal: repair review defects I1 to I5 of REV-01-status-docs. Documents only. HEAD 71e8c7abd177.

## Done
- I1: KI-042 row and "(22)" header in `docs/KNOWN_ISSUES.md` section G; "22" in `docs/DEVELOPMENT_STATUS.md` (Known issues paragraph, task-log row of `01-status-docs`); consistency_check section 5 and finding F-5.
- I2: `docs/GAME_DESIGN.md` intro paragraph says which tunables have a cited-table test (movement, simulation, camera, course, hazards) and that input and HUD values do not.
- I3: GAME_DESIGN section 8 describes the Restart button, section 5 has a "Restart" row (TD-040 item 7, TD-037 item 7, tests).
- I4: GAME_DESIGN section 4 says the scheduled blocker goes back and forth without end.
- I5: consistency_check sections 4 and 5 rewritten with file sources (project.godot, input_settings.gd, test_camera_defaults.gd, race_events.gd, file searches, racer_clip_selector.gd, roadmap section 3).
- Evidence: `development/autonomy/evidence/01-status-docs-fix1-1/COMMANDS.md` and `finish_runs.jsonl`. Import exit 0; run_tests 86 suites, 703 tests, 0 failed (run_msec=56604); smoke `BOOT_OK frames=120`; ten finishes clean=10.

## Not done / limits
- README rendered commands not re-run (README unchanged; results in 01-status-docs COMMANDS.md).

## Next action
None for this task; the supervisor runs godot_import and godot_tests.
