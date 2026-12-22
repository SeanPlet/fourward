# Handover: 00-benchmark-harness

## Goal
Build the benchmark harness: `res://scenes/benchmark/benchmark.tscn` (seeded greybox stress corridor with the
layers `track,facades,crowd,skyline,train,racers,fx`), code in `scripts/benchmark/`, data in
`resources/benchmark/`, tools in `scripts/benchmark/tools/`, tests in `tests/benchmark/`,
`docs/BENCHMARKING.md`, evidence in `development/autonomy/evidence/00-benchmark-harness/`.

## State at the end of session 6 (2026-12-22): every deliverable exists; status complete
Session 6 changed no file under `scripts/`, `scenes/`, `resources/` or `tests/`. It wrote the documents and
the closing evidence:

- `docs/BENCHMARKING.md`: sections 1 to 14 (purpose; arguments; formulas with the phases of a run, the
  statistics, the metric-to-API table and validity; result file; procedure with the four canonical commands,
  cold runs, warm repeats, aggregation rule and storage; quality profiles; corridor; tests; tools and budget
  file; profiling setup; limits; exported builds; the five steps of 09 mapped to phases; files).
- `docs/TECHNICAL_PLAN.md`: `TD-025` appended after `TD-024` (insertions only): the two `SceneTree` tool entry
  scripts as an exception to TD-018/TD-023, the warm-up rule, the `not_available` rule, "recorded, not
  judged", paths in a result.
- `docs/DEVELOPMENT_STATUS.md`: the row of this task in the "Phase 00 task log"; the "last updated" line, two
  summary rows and one "Where to look" line now name this task.
- Evidence folder: `api_checks.md` (section 8 added: every API that the document names is listed),
  `run_tests.log`, `COMMANDS.md` sections 17 and 18 (the log is complete; no marker is left in it).

## Verification made in session 6 (all logged in `COMMANDS.md` sections 17 and 18)
- `tools/dev/import`: exit 0.
- `tools/dev/run_tests`: exit 0, `TESTS_SUMMARY suites=13 tests=138 failed=0`, `run_msec=2148`, no
  `SCRIPT ERROR:` or `Parse Error:` (complete output in `run_tests.log`).
- `tools/dev/run_tests -- --filter=tests/benchmark`: exit 0, `suites=5 tests=68 failed=0`.
- `tools/dev/godot --headless -s res://development/autonomy/evidence/00-benchmark-harness/evidence_check.gd`:
  exit 0, `EVIDENCE_CHECK_OK checks=115 failures=0`.
- `git diff HEAD -- project.godot`: no output, exit 0.
- `git diff HEAD --stat -- ...`: `docs/TECHNICAL_PLAN.md` 54 insertions and no deletion;
  `docs/DEVELOPMENT_STATUS.md` 5 insertions and 3 deletions; `tests/run_all.gd`, `tests/harness/` and
  `project.godot` unchanged.
- `bench/smoke_representative.png` was opened again: 1920x1080, all seven layers visible, as section 8 says.

## Evidence that exists (all final)
`COMMANDS.md`, `api_checks.md`, `run_tests.log`, `gpu_profile_excerpt.log`, `demo_strict_budget.json`,
`evidence_check.gd`, `quality_probe.gd`, and in `bench/`: ten result files (`smoke_representative`,
`smoke_representative_repeat`, `smoke_representative_repeat_2`, `smoke_track_only`, `headless_invalid`,
`start_mobile_d3d12`, `start_forward_plus_vulkan`, `start_compatibility_opengl`, `args_heavy_cold`,
`args_raw_samples`), five captures and `INDEX.md`.

## To delete (a worker cannot delete; listed in `delete_files` of the structured output)
`scratch_zoom_centre.png`, `scratch_look.png`, `scratch_headless.json` in the evidence folder: left-overs of
session 3, no evidence.

## Unverified items (stated in the documents)
- Exported builds: not exercised; no `export_presets.cfg` exists and the file is outside this task's scope
  (A-012, A-029, A-034). The command form of `docs/BENCHMARKING.md` section 12 is unverified.
- The unit of the render-time values (taken as milliseconds) was not confirmed by an independent profiler.
- `--gpu-profile` ran on Forward+ with D3D12 only. The interactive profilers cannot be used unattended.
- The GPU driver's own shader cache cannot be cleared: a cold run is cold for the engine cache only.
- The cause of slightly different means of draw calls between repeats (snapshot timing) is a reading of the
  code.
- No baseline, renderer comparison or budget exists: tasks `00-renderer-selection` and
  `00-performance-baseline` measure.

## Facts for the tasks that use the harness
- The interface, formulas, result paths, tools and procedure are in `docs/BENCHMARKING.md`; nothing else needs
  to be read to run a benchmark. Default seed 20261222; default composition hash `d95c160cd165...`.
- `tools/dev/capture` always selects D3D12; Vulkan and OpenGL candidates start with `tools/dev/godot`.
- `high` on Mobile runs without SSAO (`context.quality.not_available`), so a comparison between rendering
  methods at one profile must state the settings that differ (TD-025 item 3).
- The index aggregates only valid runs labelled `warm`, per configuration, and needs three of them.
- Budget files: schema `fourward.benchmark.budget/1`; `resources/benchmark/budget_09_reference_targets.json`
  holds the two frame-time targets of 09. The comparison tool exits with 1 on a breach, 2 on wrong input.
- Tool entry scripts extend `SceneTree` in `scripts/benchmark/tools/` with a `.gdignore` (TD-025); all logic is
  in `BenchCompare` and `BenchIndex`.
- The hygiene suite counts a tab as 4 columns; a typed `Array[PackedStringArray]` needs explicit
  `PackedStringArray([...])` elements.

## Open problems
None known.

## Exact state after the supervisor checkpoint (session 6): the closing steps are done
The three closing steps that were open at the checkpoint (context at 67 %) are finished:
1. The placeholder at the end of `COMMANDS.md` is replaced by sections 18.7 and 18.8. The file holds no
   marker any more and ends with the sentence "This is the end of the log."
2. Run once more after every document was written, each as its own call: `tools/dev/import` (exit 0),
   `tools/dev/run_tests` (exit 0, `TESTS_SUMMARY suites=13 tests=138 failed=0`, `run_msec=2152`) and the
   evidence check (exit 0, `EVIDENCE_CHECK_OK checks=115 failures=0`, 50 of 50 scanned texts clean).
3. These three runs are logged in `COMMANDS.md` sections 18.7 and 18.8.
Only section 18.8 of `COMMANDS.md`, this block and a correction of two words in `docs/BENCHMARKING.md`
section 7 were written after the last evidence check; all hold plain sentences without any path beside
`res://` paths.

## Next action
None for this task: the structured output is returned with status complete and `delete_files` = the three
`scratch_*` files of the evidence folder. If the supervisor's own checks fail, start with `tools/dev/import`,
then `tools/dev/run_tests`, and read the failing suite. If a review finds something, the facts needed to
repair a document are in `docs/BENCHMARKING.md` and in `COMMANDS.md`; no code change is pending.
