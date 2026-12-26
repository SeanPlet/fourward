# Handover 02-flow-audio-cues

## Goal
AudioManager in scripts/audio with run-time synthesised original cues (perfect dodge/slide, trick, clean landing,
Powerstep tiers 1/2/Gold Step, cashout, combo tier with rising pitch, boost, Overdrive, READY, OVERDRIVE READY, hit),
data under resources/audio/, pooled capped voices, hazard priority; race screen creates it; tests in tests/audio;
R6 scan of scripts/audio; CUES.md; rendered ten-race run with audio driver; docs.

## State (session 2)
Code is complete (session 1 files + session 2 tests):
- scripts/audio/*.gd (7 classes), resources/audio/feedback_cues.tres, race_screen/scripted_race_runs changes,
  tests/architecture R6 audio scan + fixture (pass: 32 tests).
- tests/audio/test_audio_cues.gd: 7 tests pass (data/synthesis, every event once, refused/repeat, combo pitch,
  Powerstep tiers differ, pool cap + hit priority, skilled 60 Hz race with audio == PINS of test_skilled_vs_safe).
- tests/app/test_race_screen.gd: audio checks (overdrive 1, hit == hits) added in the Phase 02 feedback test: pass.
- tests/audio/cue_report.gd: evidence tool (no file written). Run 1 output: 18 streams, digest
  f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a, build_usec 110216 / 119875, problems 0.
- Full run (session 2, before the hygiene fix): run_msec=58973, 115 suites, 855 tests, failed=1 (hygiene columns in
  test_audio_cues.gd, fixed; hygiene re-run passes).

Session 2 later: docs written: ARCHITECTURE (header, 1.1, 1.2, 1.3, 2.2, 3.3, 5 rows), TD-056 in TECHNICAL_PLAN,
ASSET_LICENSES 2.9, TESTING_GUIDE (update note, R6 note, 10.4 rows, section 16), KNOWN_ISSUES KI-007 appended.
STILL TO DO in docs: TESTING_GUIDE time note after line ~221 + rule 4 of 10.2 (run of this task); KNOWN_ISSUES
update note (after line 168), KI-066 append, section H row; DEVELOPMENT_STATUS Phase 02 task-log row (after the
02-flow-hud-feedback row, line ~338). COMMANDS.md sections 1-3 written (3.9 = hygiene fix).
Evidence compare tool written: development/autonomy/evidence/02-flow-audio-cues/compare_finish_logs.gd (paths
rendered_finish_runs.jsonl / finish_runs.jsonl; also checks audio_driver != Dummy and audio_cues == 0).
Rendered run started in background (session 2); races 1-4 clean, WASAPI, 0 cues, 253 nodes.
`git diff HEAD --stat -- project.godot`: empty.

## Next actions (in order)
1. Rendered run in background (`tools/dev/capture ... --script-runs=10 --out=res://development/autonomy/evidence/
   02-flow-audio-cues/rendered_finish_runs.jsonl`), then headless finish_runs to finish_runs.jsonl (after the
   rendered run, never in parallel); copy compare tool to evidence folder with own paths and run it.
2. Run cue_report a second time (second process) and write CUES.md with both digests.
3. Docs: ARCHITECTURE (header, 1.1 rows, 2.2 AudioManager row, 3.3 R6_FOLDERS, section 5 Audio row), TD-056 in
   docs/TECHNICAL_PLAN.md after TD-055, docs/ASSET_LICENSES.md (synthesised at run time, no file),
   docs/TESTING_GUIDE.md (tests/audio area, cue_report tool section 9.10, R6 note), DEVELOPMENT_STATUS task log
   row, KNOWN_ISSUES (KI-007 unverified hearing). `git diff HEAD -- project.godot` must stay empty.
4. Final import + full run_tests; COMMANDS.md sections 3+.

## Facts found (do not re-read)
- Events: scripts/race/race_events.gd. Refused grants publish no event. RaceEventBus drops ids <= last.
- Rendered run: `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10
  --out=res://development/autonomy/evidence/02-flow-audio-cues/rendered_finish_runs.jsonl` (~11 min, background).
  Headless: `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/
  evidence/02-flow-audio-cues/finish_runs.jsonl`. Clean scripts earn no FLOW and no hits: expect audio_cues 0.
- Compare tool template: development/autonomy/evidence/02-flow-hud-feedback/compare_finish_logs.gd.
- TESTING_GUIDE rule: suites that write files use a `.tmp` folder; LONG_TESTS constant for long tests.
