# Handover: REV-00-benchmark-harness (independent review of 00-benchmark-harness)

_Updated by reviewer session 2 on 2026-12-23 after the supervisor's context notice (65 %). Session 1 wrote the
first version on 2026-12-22._

- Reviewed task id: `00-benchmark-harness`
- Reviewed snapshot (reviewed_sha) of session 2: `e850566204ea7e1bcc42b4e9d104e29a38cb17d7`; repository HEAD
  `7438bb0`. Session 1 reviewed `c30cdb4684c5ed33b3f6ba928c3bdcaea06b9e49`.
  `git diff --stat c30cdb4 e850566` lists 12 files only: the reviewer's own evidence folder, this handover, the
  supervisor's ledgers (`HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`) and the daily report. **No file of the
  builder differs between the two snapshots**, so the findings of session 1 hold for the snapshot of session 2.
  The builder's files in the working tree were last modified on 2026-12-22 between 19:56 and 21:30 (+0200),
  before both snapshots (`ls -l --time-style=full-iso`).
- Reviewer evidence folder: `development/autonomy/evidence/REV-00-benchmark-harness/`
- **Verdict: PASS. All ten criteria pass with current evidence; no defect found.** Every check that session 1
  left open is closed (see below). The only step left is to return the structured verdict.

## Reproduced in session 2 (all from the repository root)

| Command | Outcome |
|---|---|
| `tools/dev/run_tests` | exit 0, `TESTS_SUMMARY suites=13 tests=138 failed=0`, `run_msec=2451`, `engine_warnings=0`, no `SCRIPT ERROR:` / `Parse Error:` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/00-benchmark-harness/evidence_check.gd` | exit 0, `EVIDENCE_CHECK_OK checks=115 failures=0` (the builder's claim reproduces; the script only reads) |
| `git diff HEAD -- project.godot` | empty |
| `git diff HEAD --stat -- project.godot docs/TECHNICAL_PLAN.md docs/DEVELOPMENT_STATUS.md tests/run_all.gd tests/harness tools Fourward_Development_Pack_V5_3 CLAUDE.md .gitignore .gitattributes` | only `docs/DEVELOPMENT_STATUS.md` (8 lines) and `docs/TECHNICAL_PLAN.md` (54 insertions, 0 deletions): no protected path touched |
| `git diff --stat e850566 -- docs/DEVELOPMENT_STATUS.md docs/TECHNICAL_PLAN.md project.godot` | empty: the tracked files equal the snapshot |
| `git cat-file -t` on both snapshot ids | `commit` |

Not possible in this session: `git hash-object` on the untracked files was denied by the permission layer (not
retried). The modification times above stand in for it.

The reproductions of session 1 (smoke run with capture, headless run, wrong arguments, track-only run, both
comparison modes, the index tool, the `--gpu-profile` run) are listed in the table at the end; their outputs are
in the reviewer evidence folder.

## Read and judged in session 2 (fresh context, files on disk)

- Task contract in `development/autonomy/tasks.json` (description, ten criteria, scope, evidence list).
- Code read in full: `benchmark.gd`, `bench_recorder.gd`, `bench_stats.gd`, `bench_args.gd`, `bench_context.gd`,
  `bench_result.gd`, `bench_quality_profile.gd`, `bench_preset.gd`, `bench_corridor.gd`, `bench_actors.gd`,
  `bench_kit.gd`, `bench_census.gd`, `bench_compare.gd`, the two tool entry scripts, `benchmark.tscn`, both preset
  files, the budget file. Not read again in session 2 (session 1 read them): `bench_index.gd`, the three quality
  `.tres` files, `test_bench_tools.gd`, `test_bench_args.gd`, `bench_fixture.gd`.
- Tests read: `test_bench_stats.gd` in full (fixtures recomputed by hand: 20 and 200 samples), the determinism,
  layer, camera, motion, loop, racer and particle tests of `test_bench_corridor.gd`, lines 1 to 260 of
  `test_bench_result.gd`, `tests/hygiene/test_scripts.gd`.
- `docs/BENCHMARKING.md` sections 3, 4, 5 and 10 to 14; `api_checks.md` in full; the diffs of
  `docs/TECHNICAL_PLAN.md` (TD-025) and `docs/DEVELOPMENT_STATUS.md`; `docs/plans/PHASE_00.md` sections 4.5 and
  7.4; `docs/ART_ASSET_PLAN.md` section 13; 09 in full.
- Builder evidence: `bench/smoke_representative.json` in full, the composition block of
  `bench/smoke_representative_repeat.json`, `bench/INDEX.md`, `COMMANDS.md` sections 8 to 12 and 18 and the
  command and exit-status lines of sections 15 and 16.
- Images opened with the Read tool in session 2: the builder's `bench/smoke_representative.png`,
  `bench/start_compatibility_opengl.png`, `bench/start_mobile_d3d12.png` (all 1920x1080, the same scenario moment;
  every layer visible). Session 1 opened the reviewer's own `rev_smoke_representative.png` and
  `rev_track_only.png`.

## Criteria state (final)

| Id | State | Evidence in short |
|---|---|---|
| AC1 | PASS | Seven layers built from seeded streams; camera 8 m behind, 4.5 m above, FOV 62 (keep height), pitch -18; `reference_distance = fposmod(18 * seconds, loop)` driven by `Time.get_ticks_usec()`; corridor repeats every 480 m; 13 arguments in `BenchArgs.KNOWN`; `project.godot` diff empty and logged in `COMMANDS.md` 18.1 |
| AC2 | PASS | Session 1 reproduced the command (exit 0, one `BENCH_RESULT` line); builder JSON read in full in session 2: viewport 1920x1080, VSync `disabled`, `max_fps` 0, valid true, every named metric non-null, start-up, composition and context records complete, network not applicable with `null` rates |
| AC3 | PASS | Capture opened: 1920x1080, all seven layers; worker's description in `COMMANDS.md` section 8; track-only 61 draw calls and 2432 primitives against 308 and 58873 (reviewer run: 62 and 2495) |
| AC4 | PASS | Composition block of the repeat compared line by line with the first run: hash `d95c160c...85ad`, layer hashes, instances per layer and all 13 census counts identical; `test_another_seed_changes_the_hash_but_not_the_counts` asserts `check_ne` on the hash and passes |
| AC5 | PASS | Hand-computed fixtures verified by hand against PHASE_00 section 7.4; argument, determinism, layer, schema, validity and tool tests exist; 138 tests pass in 2.5 s; `run_tests.log` present |
| AC6 | PASS | Logged in `COMMANDS.md` section 11; `headless_invalid.json` invalid with reason; `INDEX.md` row shows `**INVALID**` and no number; reproduced in session 1 |
| AC7 | PASS | `COMMANDS.md` 15.1 (exit 0, 31 metrics), 15.4 (exit 1, `BENCH_BUDGET_BREACH`), 16.2 (index of 10 files); `INDEX.md` lists all ten run files; unit tests in `test_bench_tools.gd`; reproduced in session 1 |
| AC8 | PASS | `COMMANDS.md` section 12 and `gpu_profile_excerpt.log`; reproduced in session 1 |
| AC9 | PASS | All eleven items found in sections 3, 5, 10, 11, 12 and 13; a search of the document gave 69 `Class.member` hits, each listed in `api_checks.md` with its XML file; 37 names checked in `.godot/engine_docs/doc/classes/` in session 2, all found |
| AC10 | PASS | Search for user name, profile and drive paths, machine names, e-mail addresses and environment variables: no hit in the builder's evidence folder, `docs/BENCHMARKING.md`, the builder's handover, scripts, tests and data (only the invented `D:/private/...` paths of unit tests). No untyped declaration found by search; `untyped_declaration=2` makes one a parse error and every script loads; `@warning_ignore` only for `integer_division`. No UI class, input or art asset in `scripts/benchmark/`. Status row present |

## Observations that are not defects (for the verdict notes)

- Racers 1 to 3 sway around the reference point (up to about 1.4 m/s relative speed); the camera and racer 0 move
  at exactly 18 m/s and every position is a pure function of scenario time. AC1 asks for the camera at 18 m/s.
- `Performance.PHYSICS_3D_ACTIVE_OBJECTS` and `PHYSICS_3D_COLLISION_PAIRS` read 0 in every run; section 11 of the
  document says so and the collider counts come from the tree census.
- Skyline "cards" are unshaded, shadowless MultiMesh boxes in two depth layers: a greybox reading of tier C.
- `api_checks.md` omits a few names used only by tests; AC9 asks for the APIs that the document names.
- `docs/DEVELOPMENT_STATUS.md`: beside the row, the "last updated" line, two summary rows and one "Where to look"
  line were updated; the file is in the task's scope.
- Three scratch files remain in the builder's evidence folder (`scratch_headless.json`, `scratch_look.png`,
  `scratch_zoom_centre.png`); the text file is covered by the personal-data search (no hit).
- Exported builds were not exercised and are stated as unverified in the document; no criterion asks for them.

## Next action

1. `git status --short --untracked-files=all` once more: confirm that the reviewer changed nothing outside its
   evidence folder and this handover.
2. Return the structured verdict: `task_id` `REV-00-benchmark-harness`, `reviewed_task_id`
   `00-benchmark-harness`, `reviewed_sha` `e850566204ea7e1bcc42b4e9d104e29a38cb17d7`, verdict **PASS**, no issue.
   No further file needs to be read.

## Reproductions of session 1 (kept for the verdict)

| Command | Outcome |
|---|---|
| `tools/dev/run_tests` | exit 0, `TESTS_SUMMARY suites=13 tests=138 failed=0`, `run_msec=2157` |
| `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --run-kind=warm --label=smoke --out=<rev>/bench/rev_smoke_representative.json --capture=<rev>/bench/rev_smoke_representative.png` | exit 0, exactly one `BENCH_RESULT` line, `valid=true`, viewport 1920x1080, hash `d95c160cd165` (the builder's), 308 draw calls, 58874 primitives; JSON complete |
| `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=1 --duration=2 --label=rev-headless --out=<rev>/bench/rev_headless_invalid.json` | exit 0, `valid=false reason="headless display server: nothing is rendered"`, every number printed as `-` |
| `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --bogus --quality=ultra --layers=track,roads` | exit 1, one `BENCH_ERROR` line that names all three problems |
| `tools/dev/capture ... -- --preset=representative --layers=track --run-kind=warm --label=rev-track --warmup=2 --duration=5 --out=<rev>/bench/rev_track_only.json --capture=<rev>/bench/rev_track_only.png` | exit 0, 62 draw calls and 2495 primitives, hash `b19401d9a87c` (the builder's) |
| `compare_results.gd -- --a=<builder smoke> --b=<rev track only>` | exit 0, delta table of 31 metrics, four differing conditions named |
| `compare_results.gd -- --result=<rev smoke> --budget=<builder demo_strict_budget.json>` | exit 1, `BENCH_BUDGET_BREACH limits=3 breaches=3` |
| `compare_results.gd -- --result=<rev smoke> --budget=res://resources/benchmark/budget_09_reference_targets.json` | exit 0, `BENCH_BUDGET_OK` |
| `compare_results.gd -- --result=<rev headless> --budget=<09 budget>` | exit 1, both limits `NOT MEASURED` |
| `index_results.gd -- --dir=<builder bench> --out=<rev>/rev_index_of_builder_bench.md` | exit 0, `files=10 valid=9 invalid=1`; the text equals the builder's `bench/INDEX.md`; headless run listed as **INVALID** |
| `index_results.gd -- --dir=<rev>/bench` | exit 0, headless run listed as **INVALID** without numbers |
| `tools/dev/capture ... --gpu-profile -- --warmup=1 --duration=2 --label=rev-gpu-profile` | exit 0, three `GPU PROFILE` blocks with the same passes as the builder's excerpt (total about 0.97 ms beside harness `gpu_ms` 0.93) |

`<rev>` = `res://development/autonomy/evidence/REV-00-benchmark-harness`.
