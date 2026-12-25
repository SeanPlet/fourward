# REV-02-powerstep-chain: review record

Reviewed task 02-powerstep-chain at snapshot e63e3625a3b8268b24b35f9a038c503b8c1feea7 (working tree over HEAD
f08ff9a on dev/fourward-autonomy). Reviewer: claude-opus-5-5, effort max, fresh session. Verdict: NEEDS_FIX.

## Commands run by the reviewer (repository root)
| Command | Outcome |
|---|---|
| `git status`, `git rev-parse HEAD`, `git diff HEAD` (code, tests, docs) | HEAD f08ff9a; the 40 changed files of the task |
| `tools/dev/import` | Exit 0; first_scan_filesystem and loading_editor_layout [ DONE ]; no SCRIPT ERROR / Parse Error |
| `tools/dev/run_tests` | Exit 0; TESTS_SUMMARY suites=98 tests=780 failed=0; TESTS_DURATION run_msec=58698; engine_warnings=0; only the 3 deliberate ERROR probe blocks |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-powerstep-chain/probe_release_timing.gd` | Exit 0; output in `probe_release_timing.log` |

## Issues
1. `powerstep-qualifies-without-modifier-held-at-completion` (major): 01 "Perfect actions", Powerstep row:
   "Complete qualified transition while modifier held." A lane change with E down only in its press tick (E up 9
   / 18 ticks before the lane change completes) still qualifies: record `granted`, +10 FLOW, chain 1, charge 1
   (probe case B at 60 and 120). TD-049 item 2 and FLOW_SYSTEM 15 only require E at the start; no test covers a
   release before completion. Case D (release in the qualifying tick) strands a charge created with E up.
2. `repin-evidence-omits-28-script-pin-values` (minor): COMMANDS.md 4.6 lists old and new values for 6 race pins
   only; the 28 recorded-script pins are "the values of HEAD" -> "the 28 values of PINNED" with no values, while
   tests/race/test_recorded_scripts.gd says the old and new values are in COMMANDS.md (TESTING_GUIDE 9.3 step 4).

Everything else (AC1-AC8, AC10) passed with the evidence listed in the structured verdict.
