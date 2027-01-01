# Handover: REV-03-traversal-feedback (independent review of 03-traversal-feedback) — session 1 PARTIAL

reviewed_sha 7b949a3f68446e178d3b660a433912b5c73d3a27; reviewed_task_id 03-traversal-feedback; HEAD 6eeceea + uncommitted.
Read-only review. Own evidence folder: development/autonomy/evidence/REV-03-traversal-feedback/ (holds
diff_committed_vs_merged/diff_{400,1250,2350,3290}.png from compare_dirs.gd). Session 1 stopped at 75% context by
SUPERVISOR instruction and returned status partial.

## Done in session 1 (do not repeat)
- Read: 13, 08, 01, 05, 09, docs/plans/PHASE_03.md, docs/VISUAL_REFERENCE_MAP.md, tasks.json entry (AC1-AC5, scope),
  builder handover, CAPTURES.md, COMMANDS.md, draw_calls_smoke.txt, probe_draw_calls.gd, capture_effects.gd,
  compare_dirs.gd, KI-071 row (updated with MERGED + 259.38/277.54/271.38, 18.16 -> 12.00: OK), TD-054, TD-064.
- Code diff reviewed in full: racer_effects.gd (MERGED Sparks/Pips/Streaks; spark pool is ONE ring of spark_cap
  shared by tiers, so Sparks = spark_cap + grind_spark_cap is enough), racer_effects_model.gd (grind pool 16/4),
  racer_effect_spark_merged/pip_merged shaders (same arithmetic; other shapes collapsed to one point; alpha 1
  equivalent), racer_effects_config.gd, racer_lean.gd (clamped 16 deg, eased), racer_visual.gd, race_screen.gd
  (MERGED), hud_callout_model.gd, hud_callout_row.gd, hud_format.gd (mapped_share), hud_view_model.gd,
  hud_draft_indicator.gd (draft_started..draft_ended, hidden with reduced effects), race_hud.gd, hud_capture.gd,
  skill_readout.gd (grind_line, draft_line); tests test_traversal_hud.gd, test_traversal_effects.gd, test_racer_effects.gd
  merged test. No simulation file changed (pinned hashes safe).
- Images opened: references page-07.png, 17_live_race.png; captures traversal_1920x1080/{grind, grind_callout,
  rail_transfer, route_transition, draft}.png, traversal_2560x1080/rail_transfer.png; sheets
  cmp_traversal_page-07_1920x1080.png, cmp_traversal_17-live-race_1920x1080.png. Real in-engine, labelled PROTOTYPE;
  corner HUD kept; callouts + DRAFT plate bottom-left outside the centre corridor; lean and pink "+" sparks visible.

## Commands run (session 1) and outcomes
- tools/dev/import: exit 0, both phases [ DONE ], no error line.
- tools/dev/run_tests: exit 0; suites=152 tests=1067 failed=0; run_msec=59909 (under 60 s by 91 ms; builder runs
  59197/60071/59486/59773/58778/59159); only the 3 deliberate probe ERROR blocks; RACER_EFFECTS_CAPS line unchanged.
- tools/dev/run_tests -- --long --filter=res://tests/racers/test_traversal_effects.gd: exit 0, tests=3 failed=0;
  frames=3387 grind_frames=534 lean_frames=564 roll_most_deg=14.219 sparks_most=13 cap=16 route_changes=4
  kinds GRIND x3, RAIL TRANSFER x1, ROUTE TRANSITION x1 (matches builder).
- tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-feedback/compare_dirs.gd --
  --before=res://development/autonomy/evidence/02-phase02-performance-fix1-2/captures_after3
  --after=res://development/autonomy/evidence/03-traversal-feedback/captures/phase02_effects_merged
  --diff=res://development/autonomy/evidence/REV-03-traversal-feedback/diff_committed_vs_merged:
  exit 0, differing=0 at 400/1250/2350/3290.

## Findings so far
- ISSUE `callout-flow-misattributed-at-rail-transfer` (recommend severity minor; makes verdict NEEDS_FIX):
  at every rail transfer the grind of the rail left (10) and the transfer (20) are paid in one tick;
  HudCalloutModel gives the whole tick's FLOW to the first callout, so the HUD shows "GRIND +30 FLOW" and
  "RAIL TRANSFER" with no amount (rail_transfer.png at all 3 sizes; CAPTURES.md row rail_transfer). Against
  VISUAL_REFERENCE_MAP s5 item 7 ("value actually awarded") and 08 s5 ("UI state is real"); visual matrix
  "real state binding". Builder relaxed its own test (COMMANDS.md 4.1) instead of fixing. Same code also adds
  passive `draft`-tagged flow_granted points of the tick to a skill callout. Fix hypothesis: in
  scripts/ui/hud_callout_model.gd keep the tick's flow_granted amounts in order (excluding tag `draft`) and
  give each perfect_action callout its own grant (FIFO); keep TD-054's label-alone rule only for a shared
  reward group (Gold Step); update TD-064, tests/ui/test_flow_hud.gd + the long test to assert per-callout
  amounts (GRIND +10, RAIL TRANSFER +20 at tick 1916), recapture rail_transfer at 3 sizes.
- Benchmark harness still PER_SHAPE: outside scope, documented (KI-071, TD-064) -> not a defect here.
- AC1, AC2, AC3, AC5 look PASS on evidence so far; AC4 pending the checks below.

## Next action (fresh session)
1. Open: captures/traversal_1280x720/rail_transfer.png and draft.png; comparisons/cmp_traversal_page-07_1280x720.png,
   cmp_traversal_17-live-race_2560x1080.png; captures/phase02_effects_merged/frame_2350.png and
   comparisons/phase02_effects_diff/diff_2350.png.
2. Optional fresh render of MERGED (rule out stale pictures): copy capture_effects.gd into the REV folder with EV =
   res://development/autonomy/evidence/REV-03-traversal-feedback, run
   tools/dev/capture res://development/autonomy/evidence/REV-03-traversal-feedback/capture_effects.gd --resolution 1280x720 -- --label=merged --layout=merged,
   then compare_dirs.gd against 02-phase02-performance-fix1-2/captures_after3 (diff into the REV folder).
3. Return final StructuredOutput (task_id REV-03-traversal-feedback): expected NEEDS_FIX with the issue above
   unless new evidence changes it; every AC1-AC5 with evidence.
