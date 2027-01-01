# REV-03-traversal-audio-cues: reviewer commands and outcomes

Reviewer session 1, 2027-01-01, repository root, HEAD 504df15 on dev/fourward-autonomy with the uncommitted
changes of task 03-traversal-audio-cues (reviewed snapshot 9d10ed54c96e7d5e2ae56ac85bd1baf2f03a19cd).

| # | Command | Outcome |
|---|---|---|
| 1 | `git status`, `git diff HEAD --stat`, `git diff HEAD -- scripts/audio/* tests/audio/* docs/*` | Changes only in scripts/audio, resources/audio, tests/audio, tests/data, six docs, the evidence and the handover (plus supervisor ledgers); no simulation, budget or project file |
| 2 | `tools/dev/import` | Exit 0; first_scan_filesystem and loading_editor_layout DONE; no SCRIPT ERROR / Parse Error |
| 3 | `tools/dev/run_tests` | Exit 0; `TESTS_SUMMARY suites=154 tests=1077 failed=0`; `TESTS_DURATION run_msec=59869`; `engine_warnings=0`; test_traversal_cues 6 tests 380 ms; test_traversal_cue_defaults 3 tests 65 ms; test_audio_cues 7; test_layer_rules 12 (R6 scan of scripts/audio); test_architecture_scan 15; only the three deliberate probe ERROR blocks |
| 4 | `tools/dev/godot --headless -s res://tests/audio/cue_report.gd` (third process) | Exit 0; `CUE_SET streams=23 digest=f3c78cfaf4e61cd628b251872b7ec3a71340d338a0c7e5148f2708f72c05329d`; `CUE_SET_FIRST streams=18 digest=f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a` (= 02-flow-audio-cues COMMANDS.md lines 132 and 256); `CUE_RESULT problems=0`; all 23 rows `equal to build 2: yes`; max peak 0.7000 |
| 5 | `tools/dev/godot_docs AudioStreamWAV` | Denied (no approval surface); `.godot/engine_docs/doc/classes/AudioStreamWAV.xml` read instead |
| 6 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-traversal-audio-cues/course_audio_probe.gd` | Exit 0, `PROBE_RESULT problems=0 driver=Dummy`. Phase 03 course, committed scripts, lockstep with and without audio: route_technical 60/120: 3387/6773 ticks, hashes_differ 0, grind_start 2, grind_loop 2, rail_transfer 1, route_transition 1 (each equal to the local racer's events, the transfer told by the course ids), loop_ticks_wrong 0 of 534/1068 grind ticks, dropped 0, most voices 5; route_recovery 60/120: 3425/6850 ticks, hashes_differ 0, grind_start 2, loop 2, rail_transfer 0, route_transition 1, loop_ticks_wrong 0, dropped 0. Exit warning "4 ObjectDB instances were leaked" comes from the probe's static test-kit caches, not from the reviewed code |

Observation (not an acceptance failure): `AudioManager.configure` resets `_loop_voice` without stopping a player
that plays the loop; only `RaceScreen._ready` calls it, once, before any race, so no reachable path leaves a loop
playing. Rail grind grant without its own cue, and the loop silenced by a frame longer than 0.5 s, are documented
in KI-081.
