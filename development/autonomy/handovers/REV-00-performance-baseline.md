# Handover: REV-00-performance-baseline (independent review of 00-performance-baseline)

Reviewed snapshot `7daf8f9f02cb9bfc6179f8a00c8c2e8e13cbfb3a`; repository HEAD `6642d28b538f9547ae8e7031bd4db47acf7cea5e`
with the task's files uncommitted in the working tree. Reviewer evidence folder:
`development/autonomy/evidence/REV-00-performance-baseline/` (`REVIEW_NOTES.md`, `verify_numbers.gd`,
`recomputed.md`). Nothing outside that folder and this handover was written by the reviewer.

## State: review finished in session 1 (2026-12-23). Verdict returned in this session: PASS

The supervisor's message at 77 % context asked for a handover and a return with status partial. When it
arrived, every review step was already done and logged. The verdict schema of a review has no partial status
(only PASS, NEEDS_FIX, BLOCKED), and neither of the other two values would be true, so the finished verdict
was returned at once and no work was started after the message. **Nothing is left for a fresh session.**

What was done (details and the command table: `REVIEW_NOTES.md`):

1. `verify_numbers.gd` over all 113 raw result files: integrity, one machine record, no overlap, every file
   listed in the index of its folder; 213 of 215 recomputed cells stand unchanged in the documents. The two
   cells not found are primitives cells of the two "setting off" diagnostic rows, whose table in the report
   (section 11.5) has no primitives column: an artefact of the reviewer's script (hence its exit status 1), not
   a finding. The 16 count limits of the budget file equal the largest values of the density-4 runs.
2. `EV/captures/quality_high.png` and `quality_low.png` opened: real 1920x1080 greybox captures.
3. Reproduced: `git diff HEAD -- project.godot` empty; `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0
   with `TESTS_SUMMARY suites=14 tests=142 failed=0`; the comparison tool with `quality_high_warm3.json` against
   the budget file gives `BENCH_BUDGET_OK limits=17 breaches=0`, identical to the report.
4. The working tree equals the reviewed snapshot for the tracked deliverables and the two performance
   documents; no evidence file was deleted between the first checkpoint of the task and the snapshot.

Result per criterion: AC1 to AC8 PASS. No issue opened.

Not read line by line (context limit; neither decides a criterion): the diff of `docs/BENCHMARKING.md` (its
status paragraph, test counts and section 12 were checked by search) and `tests/benchmark/test_bench_export.gd`
(executed: 3 tests pass; the builder's logged control shows it failing on a planted path and credential).

Observations passed on in the verdict (none is a defect of this task):
- Exported-build numbers trace to `bench_exported/INDEX.md` and `bench_exported_setting_off/INDEX.md`,
  editor-binary numbers to `bench/INDEX.md`; the builds never share an index or a table (TD-020).
- The margin that decides the budget density is narrow (0.122 ms; 0.092 ms on the exported build) and depends
  on the assumed reserved share A-041; the documents state both (KI-029), and Phase 01 derives the budgets again.
- `tools/dev/export` was denied to the builder although D-022 says it is on the allow list (KI-030).
- KI-026: the follow-up proposed by the builder (a recorded way to start the benchmark scene in an exported
  build without a hand-written `override.cfg`) is worth scheduling before the Phase 01 gate.

## Exact next action

None for this review. If a later session is started for it anyway: read `REVIEW_NOTES.md`, run
`git status --short` (a changed deliverable needs a new review), optionally read the two files named above,
and return the structured verdict PASS with `reviewed_sha` `7daf8f9f02cb9bfc6179f8a00c8c2e8e13cbfb3a`.
