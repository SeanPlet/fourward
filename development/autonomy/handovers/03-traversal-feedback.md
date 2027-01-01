# Handover: 03-traversal-feedback (end of session 4, stopped at 76 % context by SUPERVISOR)

## Goal
Phase 03 feedback: GRIND / RAIL TRANSFER / ROUTE TRANSITION callouts, rail lean + grind sparks, draft
indicator (only while a draft accrues; off with reduced effects), HUD progress bound to the shared
mapped progress (no jump at a merge), F5 read-out with grind and draft state, FLOW effects of one racer
in <= 3 MultiMeshInstance3D (KI-071), before/after captures with pixel diffs, draw calls before/after
in an editor-binary smoke run of the stress corridor, captures at 1920x1080, 1280x720, 2560x1080 beside
pitch p7 (RAIL GRIND panel) and 17_live_race.png, KI-071 updated, import + tests green, run_msec < 60 s.

## Budget facts
- Default run 59197 ms (session 4, 152 suites, 1067 tests, failed=0) = 0.80 s under 60 s (KI-066).
- Benchmark harness (scripts/benchmark, OUT OF SCOPE) builds RacerEffects in the default PER_SHAPE
  layout and fetches the nine node names: it cannot run MERGED without a harness change -> propose a
  follow-up task (harness to MERGED via `get_drawn_count`/`get_multimesh_nodes`) before
  03-phase03-performance measures KI-071.
- RacerEffectsConfig fields added here are script defaults only, never in any .tres.

## DONE (uncommitted, on disk; all tests PASS)
Code: merged layout (3 multimeshes Sparks/Pips/Streaks; race_screen uses MERGED), grind sparks
(cap 16 / reduced 4), RacerLean (cap 16 deg) in racer_visual, callouts GRIND/RAIL_TRANSFER/
ROUTE_TRANSITION, HudDraftIndicator, HudFormat.mapped_share + HudViewModel progress,
SkillReadout.grind_line/draft_line. Tests: test_racer_effects, test_flow_hud, test_race_hud,
test_hud_view_model, test_ui_theme, NEW tests/ui/test_traversal_hud.gd, NEW
tests/racers/test_traversal_effects.gd (LONG technical race PASS with --long),
tests/debug/test_state_readout.gd.
Evidence (COMMANDS.md 1-4.5): 4.2 full run 59197 ms; 4.3 per_shape vs merged 0 px and committed
fix1-2 `captures_after3` vs merged 0 px (`compare_dirs.gd`); 4.4 draw calls (`probe_draw_calls.gd`,
`draw_calls_smoke.txt`): effects 18.16 -> 12.00 mean, totals 277.54 / 271.38, none 259.38;
4.5 `capture_traversal.gd` at 1920x1080: 5 shots saved (grind, grind_callout, rail_transfer,
route_transition, draft) in captures/traversal_1920x1080/.

## NEXT ACTIONS (in order)
1. Run `capture_traversal.gd` at the other sizes:
   `tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_traversal.gd --resolution 1280x720 -- --size=1280x720`
   and the same with 2560x1080. Look at each picture (Read) before describing it.
2. Comparison sheets (evidence script, e.g. `compose_sheets.gd`, headless Image ops): per size,
   the shots beside `Fourward_Development_Pack_V5_3/references/approved_pitch/page-07.png` (RAIL GRIND
   panel) and `.../references/17_live_race.png` (check exact paths with Glob; see
   docs/VISUAL_REFERENCE_MAP.md) into comparisons/traversal_<size>_<ref>.png. Then CAPTURES.md
   (each picture: what it shows, what matches/differs from the references, temporary labels).
3. Docs: TD-064 in docs/TECHNICAL_PLAN.md (next free number; check), KI-071 row (docs/KNOWN_ISSUES.md,
   row near line 447-448: add the change + draw calls of 4.4 + harness follow-up), KI-066 row (add
   this task's run times), docs/FLOW_SYSTEM.md, docs/ARCHITECTURE.md, docs/DEVELOPMENT_STATUS.md.
4. Final `tools/dev/import` + `tools/dev/run_tests` (record run_msec; must be < 60000), COMMANDS.md
   final section, structured output (complete if all done; propose the harness follow-up task).
