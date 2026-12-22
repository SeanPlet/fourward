# Handover: REV-00-benchmark-harness (independent review of 00-benchmark-harness)

_Written by the reviewer session 1 on 2026-12-22 after the supervisor's context notice (67 %)._

- Reviewed task id: `00-benchmark-harness`
- Reviewed snapshot (reviewed_sha): `c30cdb4684c5ed33b3f6ba928c3bdcaea06b9e49`; repository HEAD `7438bb0`
- Reviewer evidence folder: `development/autonomy/evidence/REV-00-benchmark-harness/`
- Verdict so far: **no defect found yet; not final.** Four checks are still open (see "Still to do").

## Read and judged so far

- Task contract (`development/autonomy/tasks.json`, description and ten acceptance criteria), 09, 13,
  `docs/plans/PHASE_00.md` sections 4.5 and 7, MASTER section 6 (camera) and section 5 (athlete colours),
  01 (18 m/s, 2.2 m), `docs/ART_ASSET_PLAN.md` section 13.
- All code under review: the 14 scripts of `scripts/benchmark/`, the two tool entry scripts, the scene, the six
  data files; of the tests: stats, args, fixture in full, corridor and result suites in the relevant parts.
- `docs/BENCHMARKING.md` in full, `api_checks.md` in full, the diffs of `docs/DEVELOPMENT_STATUS.md` and
  `docs/TECHNICAL_PLAN.md` (TD-025: 54 insertions, no deletion).
- Builder evidence: `bench/smoke_representative.json` in full, `bench/INDEX.md`, `gpu_profile_excerpt.log`,
  `run_tests.log`, `demo_strict_budget.json`; `bench/smoke_representative.png` opened and looked at.

## Reproduced by the reviewer (all from the repository root)

| Command | Outcome |
|---|---|
| `tools/dev/run_tests` | exit 0, `TESTS_SUMMARY suites=13 tests=138 failed=0`, `run_msec=2157`, no `SCRIPT ERROR:` / `Parse Error:` |
| `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --run-kind=warm --label=smoke --out=<rev>/bench/rev_smoke_representative.json --capture=<rev>/bench/rev_smoke_representative.png` | exit 0, exactly one `BENCH_RESULT` line, `valid=true`, viewport 1920x1080, hash `d95c160cd165` (the builder's), 308 draw calls, 58874 primitives; JSON complete (VSync `disabled`, `max_fps` 0, every metric non-null, network not applicable) |
| `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=1 --duration=2 --label=rev-headless --out=<rev>/bench/rev_headless_invalid.json` | exit 0, `valid=false reason="headless display server: nothing is rendered"`, every number printed as `-` |
| `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --bogus --quality=ultra --layers=track,roads` | exit 1, one `BENCH_ERROR` line that names all three problems |
| `tools/dev/capture ... -- --preset=representative --layers=track --run-kind=warm --label=rev-track --warmup=2 --duration=5 --out=<rev>/bench/rev_track_only.json --capture=<rev>/bench/rev_track_only.png` | exit 0, 62 draw calls and 2495 primitives (full run: 308 and 58874), hash `b19401d9a87c` (the builder's) |
| `compare_results.gd -- --a=<builder smoke> --b=<rev track only>` | exit 0, delta table of 31 metrics, four differing conditions named |
| `compare_results.gd -- --result=<rev smoke> --budget=<builder demo_strict_budget.json>` | exit 1, `BENCH_BUDGET_BREACH limits=3 breaches=3` |
| `compare_results.gd -- --result=<rev smoke> --budget=res://resources/benchmark/budget_09_reference_targets.json` | exit 0, `BENCH_BUDGET_OK` |
| `compare_results.gd -- --result=<rev headless> --budget=<09 budget>` | exit 1, both limits `NOT MEASURED` |
| `index_results.gd -- --dir=<builder bench> --out=<rev>/rev_index_of_builder_bench.md` | exit 0, `files=10 valid=9 invalid=1`; the text equals the builder's `bench/INDEX.md`; headless run listed as **INVALID** |
| `index_results.gd -- --dir=<rev>/bench` | exit 0, headless run listed as **INVALID** without numbers |
| `tools/dev/capture ... --gpu-profile -- --warmup=1 --duration=2 --label=rev-gpu-profile` | exit 0, three `GPU PROFILE` blocks with the same passes as the builder's excerpt (total about 0.97 ms beside harness `gpu_ms` 0.93: supports the millisecond reading) |
| `git diff HEAD -- project.godot` | empty |

`<rev>` = `res://development/autonomy/evidence/REV-00-benchmark-harness`.

Images inspected with the Read tool: the builder's `bench/smoke_representative.png`, the reviewer's
`bench/rev_smoke_representative.png` (same scenario moment; track with five lanes, ramp, obstacle and barriers;
facade shells with window bands, trees, banner, gantry; crowd stand with coloured figures; skyline towers in the
haze; white train with blue stripe at the right; four capsule racers red, purple, yellow, blue; particle trails
and sparks) and `bench/rev_track_only.png` (track only).

## Criteria state

| Id | State | Note |
|---|---|---|
| AC1 | passes so far | Seven layers, camera 8 m / 4.5 m / FOV 62 / pitch 18 down, 18 m/s by scenario time, all 13 arguments parsed; `project.godot` diff empty. Still to confirm: that the diff is logged in `COMMANDS.md` |
| AC2 | PASS | Reproduced; builder JSON read in full |
| AC3 | passes so far | Picture and track-only numbers confirmed. Still to confirm: the worker's own description in `COMMANDS.md` |
| AC4 | passes so far | Same hash in all representative runs; unit test for another seed exists and passes. Still to do: compare the composition block of `smoke_representative_repeat.json` |
| AC5 | PASS | Hand-computed fixtures checked by hand (20, 200 and 101 samples); 138 tests pass in 2.2 s |
| AC6 | PASS | Reproduced; builder file marked invalid; index labels it |
| AC7 | PASS | Reproduced; unit tests exist (`test_bench_tools.gd`) |
| AC8 | PASS | Reproduced; excerpt is real output |
| AC9 | PASS | All eleven items present; the engine APIs the document names are in `api_checks.md`; spot check of 40 names in the engine docs found each |
| AC10 | open | Status row present. Still to do: personal-data and path scan, typing scan |

## Observations that are not defects (for the verdict notes)

- `Performance.PHYSICS_3D_ACTIVE_OBJECTS` and `PHYSICS_3D_COLLISION_PAIRS` read 0 in every run; the document
  states it (section 11) and the collider counts come from the tree census.
- `api_checks.md` omits a few names used only by tests (`Camera3D.keep_aspect`, `DirAccess.remove_absolute`).
  AC9 asks for the APIs that `docs/BENCHMARKING.md` names, which are all listed.
- `docs/DEVELOPMENT_STATUS.md`: beside the row, the "last updated" line, two summary rows and one "Where to look"
  line were updated; the file is in the task's scope.
- Three scratch files remain in the builder's evidence folder (`scratch_headless.json`, `scratch_look.png`,
  `scratch_zoom_centre.png`); not yet scanned.

## Still to do (next action)

1. AC10: search the result files, `docs/BENCHMARKING.md`, `COMMANDS.md`, `api_checks.md`, the handover and the
   scratch files for a user name, a user-profile or drive path, a machine name or an e-mail address; search the
   scripts for untyped declarations and for `@warning_ignore` of the typing rule.
2. AC4: read the `composition` block of `bench/smoke_representative_repeat.json` and compare it with the full run.
3. AC1 / AC3 / AC6 / AC7: targeted searches in `COMMANDS.md` (do not read the 77 KB file in full) for the logged
   `git diff HEAD -- project.godot`, the worker's description of the capture, the headless run and the two
   comparison commands.
4. `git status --short --untracked-files=all`: confirm that the reviewer changed nothing outside its evidence
   folder and this handover.
5. Return the structured verdict (`task_id` `REV-00-benchmark-harness`, `reviewed_task_id`
   `00-benchmark-harness`, `reviewed_sha` as above). If the four checks find nothing: PASS.
