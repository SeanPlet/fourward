# Handover: 03-traversal-feedback-fix1-1 (end of session 2: PARTIAL, only two doc rows + final import left)

## Goal
Fix ISSUE-1 of REV-03-traversal-feedback (callout-flow-misattributed-at-rail-transfer): each skill callout
shows the FLOW of its own grant (rail transfer of route_technical, event tick 1915 / state tick 1916: GRIND
+10, RAIL TRANSFER +20); label alone only when its own grant paid 0; passive grants never on a callout.

## Design (implemented s1; invariant re-verified in code s2, COMMANDS.md 2.1)
k-th `flow_granted` of a racer = k-th key of `FlowComponent.ledger_keys`. `HudCalloutModel.update(state)`
(called in `RaceHud.show_state`, before `advance`) pairs each callout with the grant of its tick by id + action
code; GOLD STEP = j-th action-3 grant of its tick. Ledger mismatch -> labels alone. FIFO rejected.

## Done and verified (evidence: development/autonomy/evidence/03-traversal-feedback-fix1-1/COMMANDS.md 1.x, 2.1-2.8)
- Code/tests: scripts/ui/hud_callout_model.gd, scripts/ui/race_hud.gd, tests/ui/test_flow_hud.gd (new test of
  one tick of several grants, cases a-f + missing key), tests/ui/test_traversal_hud.gd,
  tests/racers/test_traversal_effects.gd (amount check restored). s2: 3 comment lines rewrapped (100-column rule).
- Long test: TRAVERSAL_RAIL_CALLOUTS "1915:GRIND +10 FLOW", "1915:RAIL TRANSFER +20 FLOW" (exit 0, failed=0).
- Docs: TECHNICAL_PLAN TD-054 item 5 note + TD-064 item 1/Alternatives/Status; FLOW_SYSTEM 19.1, 19.3, 22.2,
  22.7; ARCHITECTURE 4.32.
- Captures: rail_transfer.png retaken at 1920x1080/1280x720/2560x1080 (capture_rail_transfer.gd, my folder);
  6 sheets recomposed (compose_sheets.gd copy, my folder; 42 labels 0 overflows); all opened and correct;
  log capture_rail_transfer_log.txt; 03-traversal-feedback/CAPTURES.md updated.
- `tools/dev/import` exit 0 (before the comment rewrap). Full `tools/dev/run_tests` #2 (final code/tests): exit 0,
  suites=152 tests=1068 failed=0, engine_warnings=0, run_msec=59573.

## Next actions (fresh session, in order)
1. `tools/dev/import` (expect exit 0, no error line; only comments changed since the last import). Add
   "### 2.9 final import" to COMMANDS.md.
2. docs/KNOWN_ISSUES.md: line 671 is the last row of the section J task table (`| `03-traversal-feedback` |
   2027-01-01 | none | none | KI-071 ...`), line 672 empty. Append after it a row:
   `| `03-traversal-feedback-fix1-1` | 2027-01-01 | none (review finding ISSUE-1 of REV-03-traversal-feedback,
   callout-flow-misattributed-at-rail-transfer, is fixed by the repair and is no entry: each callout shows the FLOW
   of its own grant, TD-064 item 1) | none | KI-066 (default run 59.57 s on the final tree, 152 suites, 1068
   tests, failed=0; one test added, no saving needed) | `EV/03-traversal-feedback-fix1-1/COMMANDS.md`,
   `capture_rail_transfer_log.txt`; TD-064 item 1 |`. Do not Read the whole file (very long lines): get the
   tail of line 671 with Read offset=671 limit=1 and use its last ~60 chars as the Edit anchor.
3. docs/DEVELOPMENT_STATUS.md: add a task-log row after the `| `03-traversal-feedback` |` row (~line 539;
   columns: task | date | summary | commands | outcomes | evidence | open items), same facts as above plus the
   capture commands (COMMANDS.md 2.5) and the long-test result. Same anchor technique (Read that one line).
4. Structured output status complete; commit "fix(ui): show the FLOW of each callout's own grant at a rail transfer".
