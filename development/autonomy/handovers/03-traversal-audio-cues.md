# Handover: 03-traversal-audio-cues (end of session 1, stopped at the SUPERVISOR 78 % message)

## Goal
Extend scripts/audio (TD-056) with synthesised cues for grind start, a bounded grind loop, rail transfer,
perfect route transition and a quiet draft start; routed from confirmed events of the local racer only.

## Baseline (before any change, session 1)
- `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0: suites=152 tests=1068 failed=0,
  **run_msec=59083** (about 0.9 s headroom under 60 s; KI-066). tests/audio/test_audio_cues.gd took 482 ms.

## What changed (written, NOT yet run: no import/test run since the edits)
- scripts/audio/audio_cue.gd: consts HOLD_SECONDS_MAX 2.0, TREMOLO_HZ_MAX 60.0; exports group
  "Loop and tremolo": `loop`, `hold_seconds`, `tremolo_hz`, `tremolo_depth`; `playing_seconds()` returns
  hold for a loop; problems(): tremolo range, loop = 1 note + sweep 1 + 0 < hold <= 2, hold only on a loop.
- scripts/audio/audio_cue_synth.gd: `_loop_values_of` (whole cycles per segment, periodic filtered noise,
  tremolo whole cycles), `_tremolo_gain`; one-shot tremolo only when depth > 0 (Phase 02 bytes must stay
  identical); `stream_of` sets LOOP_FORWARD, loop_begin 0, loop_end = samples for a loop cue.
- scripts/audio/audio_cue_bank.gd: fingerprint adds loop, tremolo_hz, tremolo_depth.
- scripts/audio/audio_voice_pool.gd: additive `renew(voice, seconds)`, `release(voice)`, `serial_of(voice)`.
- scripts/audio/audio_cue_set.gd: REQUIRED_CUES + grind_start, grind_loop, rail_transfer,
  route_transition, draft_start; consts GRIND_START_CUE ... DRAFT_START_CUE; problems(): only grind_loop
  is a loop.
- scripts/audio/audio_cue_router.gd: enum Loop {KEEP, START, STOP, RENEW}; Play gains `loop_change`
  (3rd ctor arg, default 0); `_grinding`, `_transfer_ids`; race_ended (no actor) handled before the
  actor filter; grind_started jump/route -> grind_start + START, transfer -> START only; grind_ended
  (not transfer), fell, finished, race_ended -> STOP if grinding; hit -> hit + STOP if grinding;
  transfer_started notes id; perfect_action route_transition -> rail_transfer if id noted else
  route_transition; draft_started -> draft_start; new `loop_for_state`, `is_grinding`, `transfer_ids`.
- scripts/audio/audio_manager.gd: signal `cue_stopped(cue_id, voice)`; `_loop_voice/_loop_serial/
  _loop_stops`; `_play` = STOP, one-shot (`_start`, returns voice), START; `_change_loop`; `_end_loop`;
  advance() ends a loop whose hold ran out; `_start` ends the loop if its voice is taken; getters
  `is_loop_playing`, `get_loop_voice`, `get_loop_stop_count`, `is_grinding`; show_state applies
  `loop_for_state` first.
- resources/audio/feedback_cues.tres: 5 new sub-resources appended + added to the cues array
  (grind_loop: 932.33 Hz, 0.24 s, noise 0.7, peak 0.35, -12 dB, hold 0.5, tremolo 25 Hz depth 0.35;
  draft_start: peak 0.3, -12 dB -> played about -22.5 dBFS).
- tests/audio/test_audio_cues.gd: stream check now expects LOOP_FORWARD only for the loop cue.
- tests/audio/test_traversal_cues.gd (NEW, 6 tests): data/synthesis (+ digest of the 18 Phase 02 streams
  pinned to f979c7d9... from 02 evidence), event fixtures, loop stops, cap/hit priority, refused/repeated
  transfer in a real rail-fixture race, two-racer scripted race (rival 5 m ahead, both grind A, transfer to
  B, local drafts) with per-tick hash equality with/without audio and loop==grinding per tick.

## Next actions (in order)
1. `tools/dev/import`, then `tools/dev/run_tests`; fix parse/test failures (watch: hygiene 100-column
   limit with tabs = 4; R6 scan of scripts/audio; whether run_all.gd discovers the new suite; the Phase 02
   digest pin; whether a transfer keeps mode GRINDING every tick; PackedStringArray.count).
2. Keep run_msec under 60 s (new suite must be cheap; measure its TEST_SUITE_TIME).
3. New data suite tests/data/test_traversal_cue_defaults.gd against a new TD-065 table in
   docs/TECHNICAL_PLAN.md (priorities SKILL, grind_loop loop + hold 0.5 s, draft_start played peak at least
   6 dB below the quietest one-shot cue); tests/data/test_audio_cue_defaults.gd may need no change.
4. tests/audio/cue_report.gd: add a loop column; run it twice
   (`tools/dev/godot --headless -s res://tests/audio/cue_report.gd`), write CUES.md and COMMANDS.md in
   development/autonomy/evidence/03-traversal-audio-cues/.
5. Docs: TD-065; docs/ASSET_LICENSES.md (synthesis of the 5 cues); docs/FLOW_SYSTEM.md sections 13,
   20.7, 20.12, 21.9, 22.8; docs/ARCHITECTURE.md rows at about lines 98, 214 and 5846; docs/KNOWN_ISSUES.md
   (KI-076 cue done, KI-066 run times, KI-007 unverified hearing, new KI-081: no cue for the paid rail grind,
   transfer identified by transfer_started, loop ends if its voice is taken or a frame > 0.5 s, stop
   click unverified); docs/DEVELOPMENT_STATUS.md Phase 03 task-log row.
