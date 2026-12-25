# Handover 01-status-docs-diagnose (end of session 1, status partial at SUPERVISOR 75 % context)

Goal: root-cause triage of the recurring review fingerprint `consistency-check-incomplete-and-indirect`
(REV-01-status-docs-1 I5, -2 S2-I5, -3 S3-I6) and a substantially different repair plan in
`development/autonomy/evidence/01-status-docs-diagnose/DIAGNOSIS.md`. Evidence/handover writes only; no game file.

## Done
- DIAGNOSIS.md: title, short root cause and the full 7-step repair plan, ending with the marker line
  `<!-- END OF THE PART GIVEN TO REPAIR PROMPTS -->`. Size 5603 bytes (must stay the first part; repair prompts get
  only the first 6000 characters, supervisor.py:1474). DO NOT insert anything above the marker.
- COMMANDS.md sections 1-5: git diff (docs_diff_u0.txt), git cat-file, 13 git grep results (all statements named by
  reviews 2 and 3 were in the snapshot of review 1, 11ab6f2c), wc -c.
- docs_diff_u0.txt in the evidence folder.

## Facts for the evidence section (all read this session; cite them)
- E1 recurrence: tasks.json fingerprints of 01-status-docs (`consistency-check-incomplete-and-indirect`: 3); issues I5
  (rows on TECHNICAL_PLAN text; missing 14 scripts, 4 stress scripts, 9 clips, 10 of 16), S2-I5 (KI-030-only source;
  missing 4 variants, one preset, 10/5 ticks, HUD vs racers, 65 s / 11 min, EXT1 target), S3-I6 (7 missing).
- E2 sampling of a fixed backlog: COMMANDS.md section 3 table.
- E3 list-driven repairs: ledger history fix1-1 06:20:28-06:24:16, fix1-2 06:25:22-06:26:52, fix2-1 06:37:24-06:40:09,
  all claude-sonnet-5-5/high; fix2-1 summary "cites a file or command output for each of the seven statements the
  reviewer named"; review fix_hypothesis of I5 and S2-I5 was "Add the missing rows"; repair acceptance template
  "All listed defects are fixed with fresh evidence" (review.py:155).
- E4 structure: check sections 1-5 by source type, 80 table rows, no per-line index; builder handover line 10
  ("consistency_check.md (complete except rendered-run rows depend on CMD 7)"), line 37 ("add any rows for the
  rendered run"): rows added for facts just verified, not per statement.
- E5 unlisted claims still present (manual audit): README:3 (Jolt, D3D12), :4 (single map), :35 (engine version
  string), :56 (BREACH exit 1); GAME_DESIGN:48 (two input contexts), :49 (last five do nothing yet), :92 (boosts
  always 1), :142 (one to four racers), :150 (180 ticks; presses dropped in countdown), :172 (one sphere cast),
  :210 (km/h), :227 (F3/F4, debug build only); STATUS G3 per-suite counts 14/6/5/5/5, test_camera_defaults 7,
  G2 test_race_screen 11.
- E6 residual indirect rows: check section 3 rows "Entry 2: 104 runs" (PERFORMANCE_REPORT only), "Twelve of the
  seventeen limits", "No breach of section 7" (PERFORMANCE_BUDGETS only).
- E7 Phase 00 twin 00-status-docs: class F0 (Fable max), 4 sessions, check built with
  evidence/00-status-docs/consistency_probe.gd (pattern classes, 634 path tokens), AC scoped to named categories.
- E8 mechanics: review.py:116-121 (4th occurrence blocks the lineage); tasks.py:168 (fix3-1 before fix3-2);
  config.json:38 (S = sonnet high); prompts.py review_prompt has no diagnosis (so the check itself must state the
  method and the verify command); population sizes: GAME_DESIGN 173 units (189 non-blank minus 16 separators),
  STATUS head about 142 plus 16 added lines after it, README about 80, KNOWN_ISSUES about 60; PHASE_01.md P13.
- Why substantially different: previous = add the named rows (3 cycles); new = rule-fixed population, per-line index,
  machine verify with exit code, source-kind rules, re-sourcing of indirect rows.

## Next action (exact)
1. Append below the marker of DIAGNOSIS.md: "## Evidence" (E1-E8 above, concise, with file:line), "## Why this plan
   is substantially different", "## Risks" (git diff denied -> use the regions of step 2 by headings and Grep line
   numbers; line drift -> verify after the last edit; S budget -> 2-3 sessions; reviewer may sample sources ->
   step 4 rules).
2. `tools/dev/import`, then `tools/dev/run_tests` (each its own call); add outputs to COMMANDS.md section 5.
3. Return structured output, status complete, commit message `docs(autonomy): diagnose the recurring consistency
   check defect of 01-status-docs`.
