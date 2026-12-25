# Handover: 02-flow-meter-boost (session 5, supervisor checkpoint at 66 % context)

## State
- **All code, tests and documents are done.** Final tree verified in session 5:
  - `tools/dev/import`: exit 0, every step `[ DONE ]`, no `SCRIPT ERROR:` / `Parse Error:`.
  - `tools/dev/run_tests` (full): **exit 0, `TESTS_SUMMARY suites=93 tests=752 failed=0`, `TESTS_DURATION
    run_msec=56641`**, `TESTS_LONG held_back=6 included=0`. Slowest: recorded_scripts 8044, no_tunnelling 5856,
    recovery 4455, race_determinism 3114, hazard_run 2445, race_simulation 2396, hygiene 2307, race_progress 2077,
    hazard_field 2016, course_safe_options 1669. run_msec BEFORE the task: **47489** (COMMANDS.md 1.2).
- COMMANDS.md has section 5.1-5.5 (import, architecture 31/31, the failing full run 55064 with 1 failure =
  hygiene 101 columns at tests/flow/test_flow_state.gd:40, the fix, hygiene 7/7 and flow 34/34 after it).
- Docs done in session 5: ARCHITECTURE section 5 intro; docs/FLOW_SYSTEM.md (new, sections 0-13); TESTING_GUIDE
  (header note, 3 item 1, 9.1, 9.3 re-pin note, 9.5 R12); KNOWN_ISSUES (header note, KI-064 C, KI-065 D, H row).

## Next actions (in order)
1. COMMANDS.md: append 5.6 (second import: exit 0, no error line) and 5.7 (the passing full run above, with the
   slowest list) and 5.8 "run_msec before 47489, after 56641 (+9.2 s): new suites tests/flow ~2.9 s, race
   suites +3.6 s (FLOW per tick in step and copy_state_to: FlowComponent.copy_from duplicates two packed arrays
   per racer per tick), rest noise; under 60 s, margin 3.4 s".
2. docs/DEVELOPMENT_STATUS.md: one row in "Phase 02 task log" after the row `02-test-time-budget` (line ~330),
   same columns (task id, date, what now exists, commands, result, evidence path, unverified items). Say: the
   margin to 60 s is 3.4 s; `--long` not run in full by this task (only test_flow_speed --long, COMMANDS 3.6).
3. Optional only if context allows: `tools/dev/run_tests -- --long` (full long run) -> COMMANDS 5.9.
4. Return complete; propose a follow-up task to cut the per-tick copy cost (FlowComponent.copy_from) if wanted.

## Notes
- Bash: `sed` denied; backticks inside a grep pattern are denied (use Grep tool). Long outputs are cut: use
  `--filter=<area>`.
- Interface test compares ARCH blocks with scripts after normalisation; do not edit the blocks.
