# REV-03-traversal-feedback: independent review log of task 03-traversal-feedback

## Session 3 (re-review after repair task 03-traversal-feedback-fix1-1): verdict **PASS**

Reviewed snapshot c2d59432b647d625b106aa3a6419694fbd77c1e2 (HEAD 6eeceea + uncommitted). The repair of ISSUE-1
(`callout-flow-misattributed-at-rail-transfer`, review record `development/autonomy/reviews/REV-03-traversal-feedback-1.json`)
is verified in code, in tests, in a fresh in-engine render and in the recomposed sheets.

### What the repair does (read in the code)
- `scripts/ui/hud_callout_model.gd`: `observe_event` keeps the local racer's `flow_granted` events (tick, FLOW) and
  its callout events (kind, tick, id; for GOLD STEP its number among the tick's `powerstep_qualified`); `update(state)`
  takes the state copy after their ticks and gives each callout the FLOW of the grant of its tick whose ledger key
  (`FlowComponent.ledger_keys[first + k]`) has its id and the action of its kind (`action_code_of`). If the new keys are
  not exactly the grants taken, labels alone (no unproven amount). `scripts/ui/race_hud.gd` `show_state` calls
  `update` before `advance`.
- Invariant checked in the simulation code: every ledger append (`flow_economy.gd:559` passive, `:604` skill) appends
  exactly one GRANTED change; a refused grant (incl. ledger full at 4096, `flow_economy.gd:551`) appends neither; the
  racer's GRANTED changes are published once at `race_simulation.gd:366-368` in append order; a draft point is
  published after them (`_add_draft_events`, `slipstream_judge.gd:220-232`). The driver publishes the events of tick T
  after copying the state of tick T+1 (`scripts/app/simulation_driver.gd:154-167`); `RaceScreen.refresh_view` hands
  that state to `show_state` (`race_screen.gd:220`). The benchmark (`bench_stress_actors.gd:588`) and every capture
  harness (`refresh_view`) also call `show_state`, so callouts still appear there.
- Tests: `tests/ui/test_flow_hud.gd` new case test (a) GRIND +10 / RAIL TRANSFER +20 in one tick, (b) draft point never
  added, (c) shared Gold Step label alone, (d) dodge paid before grind, (e) cashout never added, (f) two Powersteps,
  plus a missing ledger key; `_play_script` checks every callout amount against the skill log's GRANTED record.
  `tests/racers/test_traversal_effects.gd:260-290` checks every rail callout of the technical race against the skill
  log and asserts GRIND +10 FLOW and RAIL TRANSFER +20 FLOW at the transfer tick.

### Commands and outcomes (session 3)

| Command | Outcome |
|---|---|
| `tools/dev/import` | exit 0; first_scan_filesystem and loading_editor_layout [ DONE ]; no error line |
| `tools/dev/run_tests` | exit 0; TESTS_SUMMARY suites=152 tests=1068 failed=0; passed=1068 skipped=0 engine_warnings=0; TESTS_DURATION run_msec=59453; only the 3 deliberate probe ERROR blocks; RACER_EFFECTS_CAPS most={sparks 19, pips 3, trail 20, accent 13} caps={24,3,20,20}; TRAVERSAL_HUD_MERGES joins=2 steepest_slope=1.5000 |
| `tools/dev/run_tests -- --long --filter=res://tests/racers/test_traversal_effects.gd` | exit 0; tests=3 failed=0; TRAVERSAL_RAIL_CALLOUTS transfer_tick=1915 callouts=["1130:ROUTE TRANSITION +40 FLOW", "1626:GRIND +10 FLOW", "1915:GRIND +10 FLOW", "1915:RAIL TRANSFER +20 FLOW", "2108:GRIND +20 FLOW"]; TRAVERSAL_TECHNICAL_RACE frames=3387 roll_most_deg=14.219 sparks_most=13 cap=16 route_changes=4; reduced sparks most=4 cap=4 |
| `tools/dev/run_tests -- --long --filter=res://tests/capture/test_flow_capture.gd` | exit 0; tests=3 failed=0 (Phase 02 callout capture still works with `update`) |
| `tools/dev/capture res://development/autonomy/evidence/REV-03-traversal-feedback/capture_rail_transfer.gd --resolution 1920x1080 -- --size=1920x1080` | exit 0; every TRAVERSAL_SHOT line equal to the repair's log; rail_transfer tick=1922 callouts=["RAIL TRANSFER +20 FLOW", "GRIND +10 FLOW"]; saved=1 |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-traversal-feedback/compare_pair.gd -- --before=res://development/autonomy/evidence/03-traversal-feedback/captures/traversal_1920x1080/rail_transfer.png --after=res://development/autonomy/evidence/REV-03-traversal-feedback/captures/traversal_1920x1080/rail_transfer.png --diff=res://development/autonomy/evidence/REV-03-traversal-feedback/diff_rail_transfer_1920x1080.png` | exit 0; differing=0 of 2,073,600 (the retake is the current tree's picture) |
| `tools/dev/capture res://development/autonomy/evidence/REV-03-traversal-feedback/capture_effects.gd --resolution 1280x720 -- --label=merged_s3 --layout=merged` | exit 0; saved=4 multimeshes_per_racer=3; drawn counts as the PER_SHAPE record at all 4 frames |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-feedback/compare_dirs.gd -- --before=res://development/autonomy/evidence/02-phase02-performance-fix1-2/captures_after3 --after=res://development/autonomy/evidence/REV-03-traversal-feedback/captures/phase02_effects_merged_s3 --diff=res://development/autonomy/evidence/REV-03-traversal-feedback/diff_s3_merged_vs_committed` | exit 0; differing=0 beyond_2_levels=0 max_level=0 at 400/1250/2350/3290 |

`capture_rail_transfer.gd` in this folder is a copy of the repair's fixture with only the output folder changed (and
the folder made before the save); the in-engine label is kept identical so the pictures compare pixel by pixel.
`compare_pair.gd` is a two-file version of `compare_dirs.gd` (same arithmetic).

### Images opened (session 3)
Captures `03-traversal-feedback/captures/traversal_{1920x1080,1280x720,2560x1080}/rail_transfer.png` (GRIND +10 FLOW over
RAIL TRANSFER +20 FLOW, bottom left above the FLOW panel, centre corridor clear), `traversal_1920x1080/{draft,grind}.png`;
all six sheets `comparisons/cmp_traversal_{page-07,17-live-race}_{1920x1080,1280x720,2560x1080}.png`; fresh renders
`REV-03-traversal-feedback/captures/traversal_1920x1080/rail_transfer.png` and `captures/phase02_effects_merged_s3/frame_2350.png`.

---

## Sessions 1 and 2 (first review): verdict NEEDS_FIX

Reviewed snapshot 05ef57af28664c51efcc6896b98d2d68fc7b84ed (HEAD 6eeceea + uncommitted). Verdict: **NEEDS_FIX**
(one issue, `callout-flow-misattributed-at-rail-transfer`). Session 1 (partial, snapshot 7b949a3) and session 2.

Snapshot change 7b949a3 -> 05ef57a: every file of the builder (scripts, tests, docs, evidence) has a modification
time before the session-1 review artifacts (builder code 09:38-10:02, docs 10:27-10:42, builder handover 10:45;
reviewer diffs 10:53, reviewer handover 10:55; only supervisor ledgers are newer). The change is the reviewer's own
session-1 files, so the session-1 findings apply unchanged.

### Commands and outcomes

| Session | Command | Outcome |
|---|---|---|
| 1 | `tools/dev/import` | exit 0; both phases [ DONE ]; no error line |
| 1 | `tools/dev/run_tests` | exit 0; suites=152 tests=1067 failed=0; run_msec=59909 |
| 1 | `tools/dev/run_tests -- --long --filter=res://tests/racers/test_traversal_effects.gd` | exit 0; tests=3 failed=0; frames=3387 roll_most_deg=14.219 sparks_most=13 cap=16 route_changes=4 |
| 1 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-feedback/compare_dirs.gd -- --before=res://development/autonomy/evidence/02-phase02-performance-fix1-2/captures_after3 --after=res://development/autonomy/evidence/03-traversal-feedback/captures/phase02_effects_merged --diff=res://development/autonomy/evidence/REV-03-traversal-feedback/diff_committed_vs_merged` | exit 0; differing=0 at 400/1250/2350/3290 |
| 2 | `tools/dev/run_tests` | exit 0; TESTS_SUMMARY suites=152 tests=1067 failed=0; passed=1067 skipped=0 engine_warnings=0; TESTS_DURATION run_msec=59960 since_engine_start_msec=60228; only the 3 deliberate probe ERROR blocks; RACER_EFFECTS_CAPS most={sparks 19, pips 3, trail 20, accent 13} caps={24, 3, 20, 20} |
| 2 | `tools/dev/capture res://development/autonomy/evidence/REV-03-traversal-feedback/capture_effects.gd --resolution 1280x720 -- --label=merged --layout=merged` | exit 0; saved=4 multimeshes_per_racer=3; drawn [24,0,0,1,0,0,2,20,0]x4 @400, [0,24,0,0,2,0,1,20,0]x4 @1250, [0,0,24,0,0,3,0,20,20]x4 @2350 and @3290 (identical to the builder's PER_SHAPE record, COMMANDS.md 2.3) |
| 2 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-feedback/compare_dirs.gd -- --before=res://development/autonomy/evidence/02-phase02-performance-fix1-2/captures_after3 --after=res://development/autonomy/evidence/REV-03-traversal-feedback/captures/phase02_effects_merged --diff=res://development/autonomy/evidence/REV-03-traversal-feedback/diff_fresh_merged_vs_committed` | exit 0; differing=0 beyond_2_levels=0 max_level=0 at all four frames (fresh render of the current tree) |
| 2 | `tools/dev/run_tests -- --long --filter=res://tests/racers/test_traversal_effects.gd` | exit 0; tests=3 failed=0; TRAVERSAL_TECHNICAL_RACE frames=3387 grind_frames=534 lean_frames=564 roll_most_deg=14.219 sparks_most=13 cap=16 route_changes=4; reduced sparks most=4 cap=4 |
| 2 | `tools/dev/import` | exit 0; both phases [ DONE ]; no error line |

`capture_effects.gd` in this folder is a copy of the builder's fixture with only `EV` changed (fresh render).

### Issue: callout-flow-misattributed-at-rail-transfer (major) — repaired, verified in session 3

At every rail transfer the grind of the rail left (`rail_grind_flow = 10`) and the transfer (`route_transition_flow
= 20`, `resources/flow/flow_config.tres:31-32`) are paid in one tick as two separate reward groups (+30 = 10 + 20,
nothing shared; `flow_economy.gd` `_grant_skill`). `HudCalloutModel.observe_event` summed every `flow_granted` of the
tick and gave it to the first callout, so the HUD showed "GRIND +30 FLOW" and "RAIL TRANSFER" with no amount.

Against: `docs/VISUAL_REFERENCE_MAP.md` section 5 item 7 ("Callouts drawn by the UI with the value actually
awarded"); 08 section 5 ("UI state is real"); MASTER section 10 ("Brief skill callouts ... Use actual host-confirmed
race state"); 13 section 3, UI and HUD row ("real state binding").

### Images opened (sessions 1 and 2)

References: `approved_pitch/page-07.png`, `approved_pitch/17_live_race.png`. Captures: `traversal_1920x1080/{grind,
grind_callout, rail_transfer, route_transition, draft}.png`, `traversal_2560x1080/rail_transfer.png`,
`traversal_1280x720/{rail_transfer, draft}.png`, `phase02_effects_merged/frame_2350.png`; sheets
`cmp_traversal_page-07_{1920x1080,1280x720}.png`, `cmp_traversal_17-live-race_{1920x1080,2560x1080}.png`; diff
`phase02_effects_diff/diff_2350.png` (black); fresh render `REV-03-traversal-feedback/captures/phase02_effects_merged/frame_400.png`.
