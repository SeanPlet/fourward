# REV-02-flow-audio-cues: independent review of task 02-flow-audio-cues

Reviewer session: claude-opus-5-5, effort max, 2026-12-26. Reviewed snapshot `9b02e4263c4f1a6f6f16234d5839e4a1f9b3c1ae`
(working tree on HEAD `a23db224b7b5`, branch `dev/fourward-autonomy`). Read-only; this folder is the reviewer's own.

**Verdict: PASS.** AC1 to AC7 pass on current evidence, much of it reproduced by the reviewer. The task is not visual
(`visual: false`), so no capture was judged.

## What was read
The original task (tasks.json: description, scope, acceptance), docs/plans/PHASE_02.md, MASTER, 01, 05, 13. All of
`scripts/audio` (7 classes), `resources/audio/feedback_cues.tres`, the diff of `scripts/app/race_screen.gd` and
`scripted_race_runs.gd`, `tests/audio/test_audio_cues.gd`, `tests/audio/cue_report.gd`,
`tests/data/test_audio_cue_defaults.gd`, the R6 fixture and the test diffs (architecture, app). TD-056, ASSET_LICENSES
2.9, the ARCHITECTURE rows (1.1-1.3, 2.2, 3.3, 5), the KI-007/KI-066/section H entries, the DEVELOPMENT_STATUS task-log
row, the TESTING_GUIDE diff, and the builder's COMMANDS.md, CUES.md, both jsonl logs and the compare tool.

Cross-checked the simulation's real event shapes against the router: `perfect_action` carries the kind as
`context_tags[0]` (`perfect_dodge`, `perfect_slide`, `trick`, `perfect_landing`); `powerstep_qualified` carries
`FlowEconomy.tier_tag` (`powerstep`, `hyperstep`, `gold_step`); `combo_changed` carries `step` with the new combo as
the magnitude, or a crash/overdrive/finish cause with 0. Refused boosts and cashouts publish no event, only a skill-log
record. Event ids are handed out in publication order at the end of each tick, and `RaceEventBus` and the router both
drop ids that are not above the last one taken.

## Reproduced commands (outputs in this folder)
| Command | Result |
|---|---|
| `tools/dev/import` | exit 0; no `SCRIPT ERROR:` / `Parse Error:` |
| `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=116 tests=857 failed=0`; `run_msec=59033`; only the 3 known deliberate probe `ERROR:` blocks |
| `tools/dev/godot --headless -s res://tests/audio/cue_report.gd` | exit 0; digest `f979c7d9...2513912a` and all 18 per-stream SHA-256 values equal to CUES.md, so a third process gives the same samples (`cue_report_reviewer_run.txt`) |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/02-flow-audio-cues/compare_finish_logs.gd` | exit 0; `COMPARE_RESULT lines=10 equal_lines=10 problems=0 audio_drivers=["WASAPI"]` |
| `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/REV-02-flow-audio-cues/finish_runs_reviewer.jsonl` | exit 0; 10/10 clean; every `final_hash` / `samples_hash` equal to the builder's rendered log (and to the pins of `tests/race/test_recorded_scripts.gd`) |
| `tools/dev/godot --headless --audio-driver WASAPI -s res://development/autonomy/evidence/REV-02-flow-audio-cues/real_driver_probe.gd` | rev 1: exit 1, a probe-design error (events published in `SceneTree._initialize`, before the root is in the tree); rev 2: exit 0, cues play on the real WASAPI driver with the Master bus muted (`real_driver_probe_output.txt`) |
| `git diff HEAD -- project.godot` | empty |
| `tools/dev/godot_docs AudioStreamWAV` | DENIED (requires approval); engine API checked in `.godot/engine_docs/doc/classes/*.xml` with Grep instead |

## Per criterion
- **AC1 PASS.** Typed classes `AudioManager`, `AudioCueRouter`, `AudioVoicePool`, `AudioCueBank`, `AudioCueSynth`,
  `AudioCue`, `AudioCueSet` in `scripts/audio`; data `resources/audio/feedback_cues.tres`. `LAYERS["audio"] = "P"`,
  `R6_FOLDERS = ["racers", "audio"]`. The negative fixture `fixtures/r6_state_writes/scripts/audio/plays_cues.gd`
  gives exactly the findings at lines 9-12 and none at 13-17. The real scan of `scripts/audio` finds 0. The code
  review confirms reads only (state copies via `racer_of_slot`, `flow.meter`, `flow.boost.kind`; event fields).
- **AC2 PASS.** Additive synthesis plus seeded LCG noise into 16-bit mono `AudioStreamWAV` data at run time; no file;
  no clock or global RNG in the synthesis. CUES.md lists all 18 streams with event, seconds, samples, 44 100 Hz,
  peak 0.45-0.70 FS (at most -3.10 dBFS) and the SHA-256 from two processes; the reviewer's third process matches.
  ASSET_LICENSES 2.9 states the run-time synthesis.
- **AC3 PASS.** `test_every_listed_event_plays_its_cue_exactly_once` covers all 13 event cues plus the READY and
  OVERDRIVE READY chimes, and the negatives (other types, other racer, other race, predicted).
  `test_a_refused_or_repeated_grant_plays_nothing` uses a real `submit_skill_event` refusal plus repeated and older
  ids. The combo ratios rise strictly (1, 2^(2/12), 2^(4/12), 2^(5/12), 2^(7/12)), the zero crossings of tiers 1-5
  rise strictly, and a climbing combo plays tiers 1-5 once each. Powerstep, Hyperstep and Gold Step have distinct
  hashes, 1/2/4 notes and 0.07/0.12/0.24 s.
- **AC4 PASS.** 100 skill events with no frame time between them: the pool never exceeds the cap, and the manager
  holds exactly `voice_cap` (8) players with `max_polyphony` 1, so no more than 8 can sound. A hit plays in a pool
  full of skill cues at its own volume; a skill cue is dropped rather than take a hit's voice; nothing is ducked.
- **AC5 PASS.** The skilled G2 script with the manager on its bus gives the pinned finish tick, final hash and
  sample digest of `test_skilled_vs_safe.gd`, and its perfect actions play their cues once each with no drops. The
  rendered ten races are clean, 253 nodes, no dropped tick, `audio_driver` WASAPI in every line, hashes equal to
  headless (reproduced).
- **AC6 PASS.** `project.godot` diff empty; Master bus only; buses of MASTER 14, ducking and music recorded as
  Phase 09/10 work (TD-056 item 4, ARCHITECTURE 2.2 and 5); KI-007 says what a person hears is unverified.
- **AC7 PASS.** ARCHITECTURE (1.1-1.3, 2.2, 3.3, 5), TD-056, TESTING_GUIDE (1, 9.5, 10.2, 10.4, 16) and the task-log
  row are written. `run_msec` 58695 before; 58822/59222/59064 after; reviewer 59033, all under 60 s. Import and
  test outputs are in COMMANDS.md 1.1, 1.2, 4.5, 4.7, 5.1-5.3.

## Non-blocking observations (not acceptance defects)
1. `AudioManager._play` increments `get_played_count()` / `get_count_of()` and emits `cue_played` even when the
   player is not inside the tree, where `play()` is skipped. Unreachable for the race screen's manager, which is
   always in the tree; it only makes the counter inexact in that corner case (seen with probe revision 1).
2. `AudioCueBank.for_set` shares a bank by a fingerprint of the sample-shaping values only, and `_play` takes
   `volume_db`, `pitch_scale` and `priority` from `bank.cue_of(key)`. A second `AudioCueSet` with equal samples but
   other volumes or priorities would use the first set's values. Unreachable with the one data file.
3. A fall (`fell`) plays no cue; the task lists a hit cue only, so this is acceptable for Phase 02. Worth a look
   when Phase 09/10 audio work extends hazard sounds.
4. The default run stands at about 59.0-59.2 s of its 60 s (KI-066 OPEN): the next task that adds tests has less
   than 1 s of room.
5. No cue has been heard on a device (KI-007, honestly reported). The reviewer's muted probe shows engine-level
   playback on WASAPI only.
