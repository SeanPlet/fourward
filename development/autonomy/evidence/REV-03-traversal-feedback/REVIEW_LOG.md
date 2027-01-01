# REV-03-traversal-feedback: independent review log of task 03-traversal-feedback

Reviewed snapshot 05ef57af28664c51efcc6896b98d2d68fc7b84ed (HEAD 6eeceea + uncommitted). Verdict: **NEEDS_FIX**
(one issue, `callout-flow-misattributed-at-rail-transfer`). Session 1 (partial, snapshot 7b949a3) and session 2.

Snapshot change 7b949a3 -> 05ef57a: every file of the builder (scripts, tests, docs, evidence) has a modification
time before the session-1 review artifacts (builder code 09:38-10:02, docs 10:27-10:42, builder handover 10:45;
reviewer diffs 10:53, reviewer handover 10:55; only supervisor ledgers are newer). The change is the reviewer's own
session-1 files, so the session-1 findings apply unchanged.

## Commands and outcomes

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

## Issue: callout-flow-misattributed-at-rail-transfer (major)

At every rail transfer the grind of the rail left (`rail_grind_flow = 10`) and the transfer (`route_transition_flow
= 20`, `resources/flow/flow_config.tres:31-32`) are paid in one tick as two separate reward groups (+30 = 10 + 20,
nothing shared; `flow_economy.gd` `_grant_skill`). `HudCalloutModel.observe_event`
(`scripts/ui/hud_callout_model.gd:119-131`) sums every `flow_granted` of the tick and gives it to the first callout,
so the HUD shows "GRIND +30 FLOW" and "RAIL TRANSFER" with no amount (captures `traversal_*/rail_transfer.png` at
all three sizes; `COMMANDS.md` lines 229 and 268 `callouts=["RAIL TRANSFER ", "GRIND +30 FLOW"]`). The builder's
first long-test run failed on this (`COMMANDS.md` 4.1, lines 167-171); the test was relaxed
(`tests/racers/test_traversal_effects.gd:252-254`, "the amount shown is no proof") instead of fixed. The same sum
would add a passive draft point (tag `draft`) or a token paid in the tick of a skill callout to that callout.

Against: `docs/VISUAL_REFERENCE_MAP.md` section 5 item 7 ("Callouts drawn by the UI with the value actually
awarded"); 08 section 5 ("UI state is real"); MASTER section 10 ("Brief skill callouts ... Use actual host-confirmed
race state"); 13 section 3, UI and HUD row ("real state binding"). TD-054 item 5's label-alone rule was justified by a
Gold Step that shares the reward group of a perfect dodge (paid nothing more); at a rail transfer the second callout
was paid 20, so the rule no longer shows the value awarded.

Expected: tick 1916 of the technical race shows "GRIND +10 FLOW" and "RAIL TRANSFER +20 FLOW"; a label alone only
when that callout's own grant paid 0; passive grants never added to a skill callout.

## Images opened (both sessions)

References: `approved_pitch/page-07.png`, `approved_pitch/17_live_race.png`. Captures: `traversal_1920x1080/{grind,
grind_callout, rail_transfer, route_transition, draft}.png`, `traversal_2560x1080/rail_transfer.png`,
`traversal_1280x720/{rail_transfer, draft}.png`, `phase02_effects_merged/frame_2350.png`; sheets
`cmp_traversal_page-07_{1920x1080,1280x720}.png`, `cmp_traversal_17-live-race_{1920x1080,2560x1080}.png`; diff
`phase02_effects_diff/diff_2350.png` (black); fresh render `REV-03-traversal-feedback/captures/phase02_effects_merged/frame_400.png`.
