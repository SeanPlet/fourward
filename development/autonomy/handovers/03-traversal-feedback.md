# Handover: 03-traversal-feedback (session 5, at 65 % context by SUPERVISOR checkpoint)

## Goal
Phase 03 feedback: GRIND / RAIL TRANSFER / ROUTE TRANSITION callouts, rail lean + grind sparks, draft
indicator (only while a draft accrues; off with reduced effects), HUD progress bound to the shared
mapped progress (no jump at a merge), F5 read-out with grind and draft state, FLOW effects of one racer
in <= 3 MultiMeshInstance3D (KI-071), before/after captures with pixel diffs, draw calls before/after
in an editor-binary smoke run of the stress corridor, captures at 1920x1080, 1280x720, 2560x1080 beside
pitch p7 (RAIL GRIND panel) and 17_live_race.png, KI-071 updated, import + tests green, run_msec < 60 s.

## Budget facts
- Default run 59197 ms (session 4, 152 suites, 1067 tests, failed=0) = 0.80 s under 60 s (KI-066).
- Benchmark harness (scripts/benchmark, OUT OF SCOPE) builds RacerEffects in PER_SHAPE and reads the
  nine node names -> propose follow-up task (harness to MERGED via get_drawn_count/get_multimesh_nodes)
  before 03-phase03-performance.
- RacerEffectsConfig fields added here are script defaults only, never in any .tres.

## DONE (uncommitted, on disk)
Code + tests: all done in sessions 1-4 (see COMMANDS.md 1-4). No code/test change in session 5.
Session 5:
- import exit 0 at start.
- `capture_traversal.gd` draft part fixed (races on the Phase 03 course, lane 2 of route 0 from s=35,
  rival 40, shot at tick 120: no GO banner, draft accrues, FLOW 4). COMMANDS.md 5.2.
- Captures at all three sizes (5 shots each, identical TRAVERSAL_SHOT lines): captures/traversal_<size>/.
  COMMANDS.md 5.3. All opened and read.
- `compose_sheets.gd` -> 6 sheets comparisons/cmp_traversal_{page-07,17-live-race}_<size>.png, opened,
  labels fit. COMMANDS.md 5.4.
- Docs written: KNOWN_ISSUES.md KI-071 (next-fix paragraph with draw calls + next-action harness note),
  KI-075 (item 4 update), KI-076 (item 1 update); TECHNICAL_PLAN.md TD-064 (new, before "## 3.");
  FLOW_SYSTEM.md: header paragraph, section 13 rows, 19.3 table rows, 20.7, 20.12, 21.9 pointers.

## DONE after the checkpoint (session 5)
FLOW_SYSTEM.md section 22 appended; CAPTURES.md written; ARCHITECTURE.md section 4.32 added (before "## 5.").
REMAINING: step 4 below only (final import + tests, then DEVELOPMENT_STATUS.md Phase 03 row after line 538
`03-route-visuals-camera-fix1-2` with before run_msec=59516 and the after value, KI-066 row, COMMANDS 5.5).

## NEXT ACTIONS (in order; 1-3 DONE)
1. FLOW_SYSTEM.md: APPEND new "## 22. Traversal feedback (task `03-traversal-feedback`; TD-064)" at the
   END of the file (after 21.9, last bullet "The loop of the leaders swaps by a restore"), subsections
   22.1 where the code is, 22.2 rail callouts, 22.3 lean + grind sparks, 22.4 draft indicator + read-out,
   22.5 mapped progress, 22.6 three multimeshes, 22.7 tests, 22.8 limits. (Sections 13/19.3/20.7/21.9
   already point to 22.2 and 22.4.) Facts: TD-064 in docs/TECHNICAL_PLAN.md.
2. CAPTURES.md (evidence folder): per picture/sheet: what it shows, reference, matches/differences,
   temporary labels; settings (D3D12 12_0 Forward+, RTX 3080 Ti, Godot 4.8.stable, requested = reached
   size), camera (follow camera: 7.2 m behind, 4.5 m above, FOV 62, pitch 15.5), light (sun -52/-38,
   bg 0.56/0.69/0.84), seeds (route_technical 20270101, draft 20261224), commit 6eeceea + uncommitted,
   commands (COMMANDS.md 5.3/5.4, 4.3 for phase02 effect pairs: 0 px diff).
3. ARCHITECTURE.md (short mention: RacerLean, HudDraftIndicator, RacerEffects layouts) and
   DEVELOPMENT_STATUS.md (task line).
4. Final `tools/dev/import` + `tools/dev/run_tests` (run_msec < 60000), then KI-066 row (append run
   time of this task), COMMANDS.md section 5.5 final, structured output (complete; propose harness
   follow-up task).
