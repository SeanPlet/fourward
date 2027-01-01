# Handover: 03-traversal-audio-cues (session 1)

## Goal
Extend scripts/audio (TD-056) with synthesised cues for grind start, a bounded grind loop, rail transfer,
perfect route transition and a quiet draft start; routed from confirmed events of the local racer only.

## State (session 1, at the SUPERVISOR 65 % checkpoint)
- No code or data changed yet. Reading done; design decided (below).
- Baseline (before any change): `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0,
  suites=152 tests=1068 failed=0, **run_msec=59083** (only ~0.9 s headroom under 60 s; KI-066).
  tests/audio/test_audio_cues.gd took 482 ms (it already runs the skilled race of 3442 ticks with audio).

## Design (decided)
- New cues appended to resources/audio/feedback_cues.tres and to AudioCueSet.REQUIRED_CUES (order kept):
  `grind_start`, `grind_loop`, `rail_transfer`, `route_transition`, `draft_start`; all priority SKILL.
- Router (AudioCueRouter, additive only; play_for_event keeps its signature):
  - `grind_started` tag jump/route -> grind_start one-shot + loop START; tag transfer -> loop START only
    (no-op when the loop plays). Router keeps `_grinding` from events.
  - loop STOP (only if `_grinding`): grind_ended tags completed/hop/minor/major (not transfer), fell, hit,
    finished of the local racer, race_ended (no actor: check race id + event id before actor filter).
  - `transfer_started` of the local racer: remember its id (no cue). `perfect_action` tag
    route_transition: id in the remembered transfer ids -> rail_transfer, else route_transition.
    (HUD uses the course transfer ids; AudioManager.configure has no course, so transfer_started is used.)
  - `draft_started` -> draft_start (quiet). `perfect_action` rail_grind: no cue (not listed; note as limit).
  - Play gains a loop change (KEEP/START/STOP); new `loop_for_state(state)`: racer GRINDING -> renew,
    not GRINDING while `_grinding` -> STOP.
- AudioCue: new exports `loop` (bool), `hold_seconds` (bound: loop stops without a renewal, plan 0.5 s),
  `tremolo_hz`, `tremolo_depth` (0 = bytes of the 02 cues unchanged). problems(): a loop has 1 note,
  sweep 1, hold > 0.
- AudioCueSynth: separate loop path: harmonics quantised to whole cycles per loop segment, no envelope,
  noise filtered over two periods (periodic), tremolo whole cycles; stream_of sets LOOP_FORWARD with
  loop_end = sample count for a loop cue. One-shot path untouched (02 hashes must stay identical).
- AudioVoicePool: additive `renew(voice, seconds)`, `release(voice)`.
- AudioManager: `_loop_voice`; STOP first, then one-shot, then START; stop the loop player when its hold
  runs out in advance(); a voice taken by another cue ends the loop; signal `cue_stopped(cue_id, voice)`;
  `is_loop_playing()`. begin_race stops it.
- AudioCueBank.fingerprint_of: add the new fields.
- Tests: extend tests/audio/test_audio_cues.gd (loop stream check: LOOP_FORWARD only for the loop cue);
  new tests/audio/test_traversal_cues.gd: event fixtures (each cue once, rival/other race/prediction/
  repeated id nothing, refused transfer grant via real rail fixture race: hop during transfer =
  not_cleared -> no rail_transfer), loop stops at exit/hop/fall/hit/finish/race_ended/state copy/hold;
  pool: cap holds and hit never dropped for Phase 03 cues; scripted 2-racer race on
  tests/race/rail_kit.gd course (rival 5 m ahead on the same line, both jump onto rail A, transfer to B;
  local drafts) run without audio and replayed with audio: equal state hash every tick. Keep it short
  (~800 ticks at 60 only) because of the 60 s rule.
- New data suite tests/data/test_traversal_cue_defaults.gd against a new TD-065 table (priority SKILL,
  loop flag, hold 0.5 s, draft_start played peak at least 6 dB below every other cue).
- Docs: TD-065 in docs/TECHNICAL_PLAN.md, ASSET_LICENSES.md synthesis row, FLOW_SYSTEM.md sections 13,
  20.7, 20.12, 21.9, 22.8, ARCHITECTURE.md rows (line ~214, ~5846), KNOWN_ISSUES.md (KI-076 cue done,
  KI-066 times, KI-007 unverified, new KI-081 for limits), DEVELOPMENT_STATUS.md Phase 03 task-log row.
- Evidence: COMMANDS.md and CUES.md (run `tools/dev/godot --headless -s res://tests/audio/cue_report.gd`
  twice; compare digests).

## Next action
Implement AudioCue fields + synth loop path, then pool/router/manager, data file, tests; run import and
run_tests; record run_msec.
