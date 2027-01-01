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
NOT YET RUN in session 1: test_traversal_hud.gd, the long test_traversal_effects.gd, the full
default run.

## Session 2 (2027-01-01)

### 2.1 Invariant re-checked in the code (read only)
- Every ledger append (`flow_economy.gd:559` passive, `:604` skill; no other writer but `read_from`)
  appends exactly one GRANTED change to the economy's `_changes`; `_changes` is cleared only by
  `FlowEconomy.begin` (`race_simulation.gd:275` per racer, `:586` refusals only,
  `slipstream_judge.gd:220` before a draft point). The racer's GRANTED changes are published once per
  racer per tick (`race_simulation.gd:366-368`), the draft point after the loop
  (`_add_draft_events`, behind the racer's own events of the type). The ledger is append-only
  (`flow_component.gd`). So the k-th `flow_granted` of a racer pays the k-th ledger key.
- `SimulationDriver._step_one_tick` publishes the events of a tick right after the step and the copy
  of the state (`simulation_driver.gd:159-167`); the state after tick T has tick T+1, so
  `RaceHud.show_state(current)` after `advance` pairs every event taken.

### 2.2 `tools/dev/run_tests -- --filter=res://tests/ui/test_traversal_hud.gd`
Exit 0:
```
TRAVERSAL_HUD_CONNECTORS kinds={ 0: 2, 1: 2 }
TRAVERSAL_HUD_MERGES joins=2 steepest_slope=1.5000
TEST_SUITE res://tests/ui/test_traversal_hud.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_traversal_hud.gd msec=150
TESTS_DURATION run_msec=9456 since_engine_start_msec=9659
TESTS_SUMMARY suites=1 tests=3 failed=0
```

### 2.3 `tools/dev/run_tests -- --long --filter=res://tests/racers/test_traversal_effects.gd`
Exit 0 (the amount check of every rail callout against the OUTCOME_GRANTED record of its key, and
the rail-transfer tick check, are restored):
```
TRAVERSAL_GRIND_SPARKS full most=13 cap=16
TRAVERSAL_GRIND_SPARKS reduced most=4 cap=4
TRAVERSAL_RAIL_CALLOUTS transfer_tick=1915 callouts=["1130:ROUTE TRANSITION +40 FLOW", "1626:GRIND +10 FLOW", "1915:GRIND +10 FLOW", "1915:RAIL TRANSFER +20 FLOW", "2108:GRIND +20 FLOW"]
TRAVERSAL_TECHNICAL_RACE frames=3387 grind_frames=534 lean_frames=564 roll_most_deg=14.219 sparks_most=13 cap=16 route_changes=4 kinds={ 1: 3, 0: 5, 4: 1, 7: 1, 5: 3, 6: 1, 2: 1, 3: 1 }
TEST_SUITE res://tests/racers/test_traversal_effects.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_traversal_effects.gd msec=655
TESTS_LONG held_back=0 included=1
TESTS_DURATION run_msec=10133 since_engine_start_msec=10336
TESTS_SUMMARY suites=1 tests=3 failed=0
```
The ticks printed are the event ticks (`RaceEvent.tick`); the state after the step of tick 1915
has tick 1916 (`race_simulation.gd:407`), the tick that the builder's note and the review name.
+40 and +20 at 1130 and 2108 are grants at combo tier x2, equal to their OUTCOME_GRANTED records
(checked by the test).

### 2.4 Documents
`docs/TECHNICAL_PLAN.md` (TD-054 item 5: note that TD-064 item 1 narrows it; TD-064 item 1: the FLOW of the
own grant by ledger key; Alternatives: why not first in, first out, why not the skill log; Status: the tests),
`docs/FLOW_SYSTEM.md` (19.1 row, 19.3, 22.2, 22.7 rows), `docs/ARCHITECTURE.md` (4.32, the `HudCalloutModel`
bullet: `update`, `get_waiting_count`, `action_code_of`, `MAX_WAITING_GRANTS`).

### 2.5 Captures and sheets
Full commands and output: `capture_rail_transfer_log.txt` (this folder). Fixtures `capture_rail_transfer.gd` and
`compose_sheets.gd` (this folder; copies of the builder's, see their headers). Three captures, each exit 0, each
`TRAVERSAL_CAPTURE_DONE ... saved=1`; every shot line equal to the builder's (`03-traversal-feedback/COMMANDS.md`
5.3) but the callouts of `rail_transfer`: `["RAIL TRANSFER +20 FLOW", "GRIND +10 FLOW"]` (was
`["RAIL TRANSFER ", "GRIND +30 FLOW"]`). Sheets: exit 0, `SHEET_TEXT_CHECKED labels=42 overflows=0`,
`SHEETS_DONE saved=6 failed=0`. The 3 pictures and the 6 sheets were opened and read. `CAPTURES.md` of
`03-traversal-feedback` updated (retake note, table row, what was seen, superseded and recomposed notes).

### 2.6 `tools/dev/import` (after every code and test change but the comment rewrap of 2.7)
Exit 0; `first_scan_filesystem` and `loading_editor_layout` `[ DONE ]`; no error line.

### 2.7 Full default run #1: `tools/dev/run_tests`
Exit 1: `TESTS_SUMMARY suites=152 tests=1068 failed=1`, `TESTS_INFO passed=1067 skipped=0 engine_warnings=0`,
`TESTS_DURATION run_msec=59568`. The failing test was in the truncated middle of the output; found with
`tools/dev/run_tests -- --filter=res://tests/hygiene/` (exit 1):
```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_every_script_loads_without_an_error -- took 5086 ms, over its limit of 5000 ms
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://scripts/ui/hud_callout_model.gd:24 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... res://scripts/ui/hud_callout_model.gd:28 has 102 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... res://tests/ui/test_flow_hud.gd:309 has 101 columns (limit 100, a tab counts as 4)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=2 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=5379
TESTS_DURATION run_msec=11404 since_engine_start_msec=11606
```
The column findings are comment lines written in session 1: rewrapped (no code changed). The load-time finding
appears only when the suite runs first and alone (it pays the loading of the engine); in both full runs the suite
took 4823 and 4836 ms and passed (KI-080, not caused by this task).

### 2.8 Full default run #2: `tools/dev/run_tests` (final code and tests)
Exit 0:
```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=4836
TEST_SUITE res://tests/ui/test_flow_hud.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_flow_hud.gd msec=213
TEST_SUITE res://tests/ui/test_traversal_hud.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_traversal_hud.gd msec=87
TEST_SUITE res://tests/racers/test_traversal_effects.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_traversal_effects.gd msec=8
RACER_EFFECTS_CAPS seconds=60.00 frames=3600 most={ &"sparks": 19, &"pips": 3, &"trail": 20, &"accent": 13 } caps={ &"sparks": 24, &"pips": 3, &"trail": 20, &"accent": 20 } ...
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=59573 since_engine_start_msec=59792
TESTS_INFO passed=1068 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=152 tests=1068 failed=0
```
Only the three deliberate probe ERROR blocks (test_scripted_race_runs x2, test_racer_visual x1). One test more
than the builder's final tree (1067): `test_each_callout_shows_the_flow_of_its_own_grant_in_a_tick_of_several_grants`.
Under the rule of 60 s by 0.43 s (KI-066); the builder's and the reviewer's runs of the tree before were
59159 to 59960 ms.

## Session 3 (2027-01-01)

### 3.1 State checked
`git status --short`: the files of 1.2/2.4/2.5 modified as listed there; `scripts/ui/hud_callout_model.gd` read
again (`update` pairs each callout by ledger key, `_amount_of`; as described in 1.2 and 2.1);
`scripts/ui/race_hud.gd:141-145` calls `_callout_model.update(state)` in `show_state`.

### 3.2 Final import: `tools/dev/import` (only comments changed since 2.6)
Exit 0; `first_scan_filesystem`, `update_scripts_classes` (HudCalloutModel) and `loading_editor_layout`
`[ DONE ]`; no error line.

### 3.3 Whole long run: `tools/dev/run_tests -- --long`
Why: the callouts now wait for the state (`update`), and long tests of other tasks drive the HUD callouts
(`tests/capture/test_flow_capture.gd`, `tests/benchmark/test_bench_flow_corridor.gd`). Exit 0:
`TESTS_SUMMARY suites=152 tests=1101 failed=0`, `TESTS_INFO passed=1101 skipped=0 engine_warnings=0`,
`TESTS_LONG held_back=0 included=33`, `TESTS_DURATION run_msec=133012`; `test_flow_capture.gd` tests=3
failed=0 (5071 ms); the rail callouts line equal to 2.3. Relevant lines: `long_run_session3.txt` (this folder).

### 3.4 Documents
`docs/KNOWN_ISSUES.md` (section J row `03-traversal-feedback-fix1-1`), `docs/DEVELOPMENT_STATUS.md` (task-log row
after `03-traversal-feedback`). No test reads either file (the suites read only `ARCHITECTURE.md`,
`TECHNICAL_PLAN.md` and `FLOW_SYSTEM.md`: grep of `"res://docs/` in `tests/`).

### 3.5 Full default run #3 on the final tree: `tools/dev/run_tests`
Exit 0:
```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=4836
TEST_SUITE res://tests/ui/test_flow_hud.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_traversal_hud.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_traversal_effects.gd tests=2 failed=0 skipped=0
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=59470 since_engine_start_msec=59691
TESTS_INFO passed=1068 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=152 tests=1068 failed=0
```
Only the three deliberate probe ERROR blocks. 0.53 s under the rule of 60 s (KI-066).
