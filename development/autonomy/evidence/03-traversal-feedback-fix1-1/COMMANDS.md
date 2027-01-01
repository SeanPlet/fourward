# 03-traversal-feedback-fix1-1: commands and outcomes

## Session 1 (2027-01-01)

### 1.1 Root cause (read in the code)
- `scripts/ui/hud_callout_model.gd` (before): every `flow_granted` of the local racer in a tick was
  summed and given to the first callout of the tick (ISSUE-1).
- The FIFO of the review hypothesis is not exact: the validator pays a perfect dodge/slide/Powerstep
  first (`scripts/race/race_simulation.gd:323`), but its `perfect_action` events are published after
  those of the launch (329) and the rails (335) (line 370); a flow_only cashout is paid before the
  movement. Exact pairing used instead: the k-th `flow_granted` of a racer pays the k-th key of
  `FlowComponent.ledger_keys` (order of payment); the key holds the id and the action code.

### 1.2 Changes
- `scripts/ui/hud_callout_model.gd`: events wait; `update(state)` pairs each callout with the grant of
  its own key; `get_waiting_count`, `action_code_of`.
- `scripts/ui/race_hud.gd`: `show_state` calls `_callout_model.update(state)`.
- Tests: `tests/ui/test_flow_hud.gd` (fixture ledger; new test
  `test_each_callout_shows_the_flow_of_its_own_grant_in_a_tick_of_several_grants`, cases a-f and a
  missing key; `_play_script` checks each callout amount against the OUTCOME_GRANTED record of its
  key), `tests/ui/test_traversal_hud.gd` (covering state before the layout check),
  `tests/racers/test_traversal_effects.gd` (long test: amounts of every rail callout vs the skill log;
  the rail-transfer tick must show GRIND +10 FLOW and RAIL TRANSFER +20 FLOW).

### 1.3 `tools/dev/import`
Exit 0; first_scan_filesystem, update_scripts_classes (HudCalloutModel, RaceHud), loading_editor_layout
`[ DONE ]`; no error line.

### 1.4 `tools/dev/run_tests -- --filter=res://tests/ui/test_flow_hud.gd`
Exit 0:
```
FLOW_HUD_ASSIGNMENTS frames=600 ticks=500 { ... &"callout": 24, ... }
FLOW_HUD_WIDEST width=500.0 limit=512 texts=["FLOW", "×5", "100 / 100", "OVERDRIVE READY", "COMBO 199"]
TEST_SUITE res://tests/ui/test_flow_hud.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_flow_hud.gd msec=343
TESTS_DURATION run_msec=9625 since_engine_start_msec=9827
TESTS_SUMMARY suites=1 tests=4 failed=0
```
NOT YET RUN: test_traversal_hud.gd, the long test_traversal_effects.gd, the full default run.
