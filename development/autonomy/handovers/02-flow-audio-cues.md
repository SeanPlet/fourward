# Handover 02-flow-audio-cues

## Goal
AudioManager in scripts/audio with run-time synthesised original cues (perfect dodge/slide, trick, clean landing,
Powerstep tiers 1/2/Gold Step, cashout, combo tier with rising pitch, boost, Overdrive, READY, OVERDRIVE READY, hit),
data under resources/audio/, pooled capped voices, hazard priority; race screen creates it; tests in tests/audio;
R6 scan of scripts/audio; CUES.md; rendered ten-race run with audio driver; docs.

## State at the end of session 1 (stopped by SUPERVISOR at 75 % context)
Baseline (before any change): import exit 0; run_tests exit 0, `run_msec=58695`, 114 suites, 847 tests
(evidence COMMANDS.md section 1). **Only ~1.3 s left of 60 s.**

Written (all compile: `tools/dev/import` exit 0 registered the 7 new classes;
`tools/dev/run_tests -- --filter=tests/hygiene` -> 7 tests, failed=0, after fixing three 101+ column lines):
- scripts/audio/audio_cue.gd (AudioCue Resource, Priority SKILL/ALERT/HAZARD, problems(), seconds(),
  playing_seconds()), audio_cue_set.gd (AudioCueSet: sample_rate 44100, voice_cap 8, bus Master,
  combo_tier_ratios, cues, REQUIRED_CUES, COMBO_CUE, cue_of, problems, load_default), audio_cue_synth.gd
  (AudioCueSynth: samples_of, stream_of, sample_count, peak_of, dbfs_of, sha256_of; LCG noise),
  audio_cue_bank.gd (AudioCueBank: static cache for_set by fingerprint_of, build, key_of(id, tier) ->
  "combo_tier_3", keys, stream_of, cue_of, tier_of, get_build_usec), audio_voice_pool.gd (AudioVoicePool: request,
  advance, clear, active_count, is_active, cue_of, priority_of, seconds_left, NO_VOICE), audio_cue_router.gd
  (AudioCueRouter with inner class Play(cue_id, tier); play_for_event, play_for_state, tier_level, get_combo),
  audio_manager.gd (AudioManager Node: configure(cue_set, flow) -> problems, begin_race(bus, slot, race_id),
  show_state, advance, signals cue_played/cue_dropped, getters get_voice_cap/get_active_voices/get_most_voices/
  get_played_count/get_dropped_count/get_count_of(key)/get_player/get_voice_cue/is_voice_active, static
  get_audio_driver()).
- resources/audio/feedback_cues.tres (14 cues; combo ratios 0,2,4,5,7 semitones). Loading it is NOT yet tested.
- scripts/app/race_screen.gd: creates `_audio` in _ready (configure with AudioCueSet.load_default(),
  context.flow_config; push_error per problem), begin_race in start_race, show_state+advance in refresh_view,
  get_audio().
- scripts/app/scripted_race_runs.gd: line keys `audio_driver`, `audio_cues`; tests/app/test_scripted_race_runs.gd:
  RENDERED_KEYS has both, checks audio_driver == AudioServer.get_driver_name() and audio_cues == 0.
- tests/architecture/test_layer_rules.gd: R6_FOLDERS = ["racers", "audio"]; new test
  test_no_script_of_the_audio_writes_simulation_state. Negative fixture
  tests/architecture/fixtures/r6_state_writes/scripts/audio/plays_cues.gd; expected findings (lines 9, 10, 11, 12)
  added in tests/architecture/test_architecture_scan.gd (uses `expected + audio_expected`).

NOT run yet: tests/architecture, tests/app, full run_tests after the changes. Unknown: the synthesis cost
(AudioCueBank.build at first race screen of a process; cached afterwards) and its effect on run_msec.

## Next actions (in order)
1. `tools/dev/run_tests -- --filter=tests/architecture` and `-- --filter=tests/app`; fix failures. Check that
   feedback_cues.tres loads (AudioCueSet.load_default().problems() empty) and measure get_build_usec(); if it is
   large, lower sample_rate (e.g. 22050) in the data and say why in TD-056.
2. tests/audio/test_audio_cues.gd (cheap, synthetic events through a RaceEventBus into an AudioManager in the tree):
   every listed event plays its cue exactly once (+ READY/OVERDRIVE READY via RaceState/RacerState copies with
   flow.meter 40/100); repeated event id plays nothing; a real grant via tests/flow/flow_kit.gd open_race +
   submit_skill_event: first grant -> combo_tier tier 1 cue, same key again (rejected) -> nothing; combo pitch:
   ratios strictly rising and zero-crossing count of the 5 tier streams strictly rising; powerstep/hyperstep/
   gold_step samples differ (sha256); peaks < 1.0; two builds equal; data problems() empty.
   Pool test: 100 skill events in one tick -> active voices <= cap after each; then a hit plays (cue_played with
   hit) and its player volume_db equals the cue gain. Determinism: play skill_skilled (tests/flow/
   test_skilled_vs_safe.gd PINS) at 60 Hz with the manager on the bus vs. pinned hash; keep the 120 Hz run in
   LONG_TESTS if time is short.
3. Tool tests/audio/cue_report.gd (extends SceneTree, `--out=`): per cue key: event, length s, samples, sample rate,
   peak share and dBFS, sha256 of two fresh builds; run it twice (two processes) -> write CUES.md in evidence.
4. Full `tools/dev/run_tests`; keep run_msec < 60000 (move costly tests to LONG_TESTS).
5. Headless finish runs + rendered ten races in background (commands in section "Facts"), compare tool copied
   from development/autonomy/evidence/02-flow-hud-feedback/compare_finish_logs.gd with own paths.
6. Docs: ARCHITECTURE (header, section 1.1 assets/resources rows, 2.2 AudioManager row, 3.3 R6 paragraph
   R6_FOLDERS, section 5 Audio row ~line 3794), TD-056 in docs/TECHNICAL_PLAN.md after TD-055 (synthesis,
   pool cap 8, priority, Master bus, no ducking), docs/ASSET_LICENSES.md section 2.9 (cues synthesised at run time,
   no file), docs/TESTING_GUIDE.md (update note, tests/audio area, R6 note), DEVELOPMENT_STATUS Phase 02 task log
   row, KNOWN_ISSUES (KI-007: what a person hears is unverified; update note). `git diff HEAD -- project.godot`
   must stay empty.

## Facts found (do not re-read)
- Events: scripts/race/race_events.gd (perfect_action tags, powerstep_qualified tags, powerstep_cashout,
  boost_started, overdrive_started, hit, combo_changed magnitude=combo after, tag step|crash|overdrive|finished,
  combo_expired). Refused grants publish no event. RaceEventBus drops ids <= last.
- FlowViewModel.status_of / tier_of (scripts/ui) used by the router. Driver states are copies.
- R6 state field names to avoid as dotted assignment targets in scripts/audio: s, mode, tick, phase, slot, flow,
  motion, racers, finished, height, lateral, recovery, ranking, launch, skills, race_id, match_id, start_tick.
- Rendered run: `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10
  --out=res://development/autonomy/evidence/02-flow-audio-cues/rendered_finish_runs.jsonl` (~11 min, background).
  Headless: `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/
  evidence/02-flow-audio-cues/finish_runs.jsonl`. Clean scripts earn no FLOW and no hits: expect audio_cues 0.
- TESTING_GUIDE rule: suites that write files use a `.tmp` folder; LONG_TESTS constant for long tests.
