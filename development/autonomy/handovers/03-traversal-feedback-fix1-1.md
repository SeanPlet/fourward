# Handover: 03-traversal-feedback-fix1-1 (end of session 1: PARTIAL, code done, verification open)

## Goal
Fix ISSUE-1 of REV-03-traversal-feedback (callout-flow-misattributed-at-rail-transfer): each skill callout
shows the FLOW of its own grant (rail transfer tick of route_technical, about 1916: GRIND +10, RAIL
TRANSFER +20); label alone only when its own grant paid 0; passive grants never on a callout. Then
docs, captures, sheets, CAPTURES.md, import + run_tests green with run_msec < 60 s (margin 40-90 ms).

## Root cause and design (implemented)
- Old `hud_callout_model.gd` summed all `flow_granted` of a tick onto the first callout.
- Reviewer's FIFO is NOT exact: validator dodge/slide/Powerstep grants are paid first
  (race_simulation.gd:323) but their `perfect_action` events are published last (line 370, after launch
  329 and grind 335); a flow_only cashout is paid before the movement.
- Implemented exact pairing: the k-th `flow_granted` of a racer pays the k-th key of
  `FlowComponent.ledger_keys`. Model buffers local grants (tick, amount) and callout events; new
  `update(state)` (called in `RaceHud.show_state`, same frame before `advance`, so timing on screen is
  unchanged) gives each callout the amount of the grant of its tick whose key has its id and the action
  of its kind (`action_code_of`: dodge 1, slide 2, powerstep 3, trick 5, landing 6, rail 7, transition
  8); GOLD STEP = j-th powerstep (code 3) grant of its tick. Ledger window mismatch -> label alone.
  `get_waiting_count()`; MAX_WAITING_GRANTS 64.

## Files changed this session
- scripts/ui/hud_callout_model.gd (rewritten), scripts/ui/race_hud.gd (show_state -> update)
- tests/ui/test_flow_hud.gd (fixture ledger in test_each_callout...; new test
  test_each_callout_shows_the_flow_of_its_own_grant_in_a_tick_of_several_grants with cases a-f and a
  missing key; `_play_script` compares amounts with OUTCOME_GRANTED records; static helpers
  ledger_state, grant_key, _newest_texts, _observe)
- tests/ui/test_traversal_hud.gd (covering state + update before `_check_layout`)
- tests/racers/test_traversal_effects.gd (long test: callouts.update(states[1]); every rail callout
  amount = OUTCOME_GRANTED paid of its key; transfer tick shows GRIND +10 FLOW, RAIL TRANSFER +20 FLOW;
  prints TRAVERSAL_RAIL_CALLOUTS)
- evidence: development/autonomy/evidence/03-traversal-feedback-fix1-1/COMMANDS.md

## Verified
- `tools/dev/import` exit 0, no error line.
- `tools/dev/run_tests -- --filter=res://tests/ui/test_flow_hud.gd` exit 0, tests=4 failed=0 (343 ms).

## Next actions (in order)
1. `tools/dev/run_tests -- --filter=res://tests/ui/test_traversal_hud.gd`;
   `tools/dev/run_tests -- --long --filter=res://tests/racers/test_traversal_effects.gd` (expect
   TRAVERSAL_RAIL_CALLOUTS transfer_tick=1916 with GRIND +10 / RAIL TRANSFER +20); fix if failing.
2. Docs: docs/TECHNICAL_PLAN.md TD-054 item 5 (lines ~3155-3159: add a note that TD-064 item 1 narrows
   it) and TD-064 item 1 (lines ~4380-4385: own grant by ledger key; why not FIFO); docs/FLOW_SYSTEM.md
   19.3 (lines ~1447-1450), 22.2 (~2138-2141), 22.7 row (~2192); docs/KNOWN_ISSUES.md section J row +
   DEVELOPMENT_STATUS task-log row if the pattern of the builder requires it.
3. Captures: capture_traversal.gd (03-traversal-feedback evidence, NOT in scope) saves 5 shots per size;
   only rail_transfer.png is writable. Copy it to development/autonomy/evidence/03-traversal-feedback-fix1-1/
   capture_rail_transfer.gd saving only rail_transfer (keep printing every TRAVERSAL_SHOT line to show the
   other shots' callouts are unchanged), run with `tools/dev/capture <script> --resolution WxH --
   --size=WxH` for 1920x1080, 1280x720, 2560x1080. Read compose_sheets.gd first: it must write only into
   comparisons/; run `tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/compose_sheets.gd --resolution 1920x1080`.
   Open and check the pictures; update CAPTURES.md (line ~31 says GRIND +30).
4. `tools/dev/import`, full `tools/dev/run_tests` (record run_msec; must be < 60000; if over, look for a
   saving in scope that keeps every check), update COMMANDS.md, then structured output.
