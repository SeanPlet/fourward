# PLAN-02: commands and their real output

Repository HEAD `a0948a0` on `dev/fourward-autonomy`. Every command was run from the repository root, each as its
own call, in session 1 (2026-12-25). Output that is long is quoted in the parts that matter; nothing is paraphrased
inside a code block.

## 1. Import (session 1, before any edit of a file that the import reads)

Command:

```
tools/dev/import
```

Exit code 0 (the tool reported no non-zero exit code). No `ERROR`, `SCRIPT ERROR:` or `Parse Error:` line. The
output is the engine banner and the two progress blocks `first_scan_filesystem` and `loading_editor_layout`, each
ending in `[ DONE ]`, identical in content to `development/autonomy/evidence/PLAN-01/COMMANDS.md` section 2.

## 2. Tests (session 1, before any edit)

Command:

```
tools/dev/run_tests
```

Exit code 0. Last three lines, verbatim:

```
TESTS_DURATION run_msec=59205 since_engine_start_msec=59395
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```

Three `ERROR:` blocks appear in the output; each is a probe that a test provokes on purpose and takes explicitly
(TD-022 item 3): `probe error of the error log test` and `probe error after the log was removed`
(`tests/app/test_scripted_race_runs.gd` lines 190 and 198), and `RacerVisual: the model scene
res://scenes/characters/no_such_racer.tscn does not exist` (`tests/racers/test_racer_visual.gd` line 141). No
`SCRIPT ERROR:` or `Parse Error:` line.

**Finding used by the plan (docs/plans/PHASE_02.md, risk P1 and task 1):** the default run took 59.205 s of the
60 s limit of TD-022 item 6 (KI-059). The Phase 01 gate recorded 57.165 s and 57.556 s for the same 86 suites
(`development/autonomy/evidence/01-status-docs/COMMANDS.md` sections 3 and 12), so the margin is 0.8 s on this
run and the run-to-run spread is about 2 s. Any Phase 02 suite added without first making the existing slow suites
faster would put the default run over its limit.

## 3. Check of the proposed tasks (session 2)

`proposed_tasks.json` in this folder holds the eleven task objects that are returned to the supervisor as
`proposed_tasks`. `check_proposed_tasks.gd` is a copy of `development/autonomy/evidence/PLAN-01/check_proposed_tasks.gd`
with `TASKS_FILE` and `PHASE` changed (and its header comment); it reads `development/autonomy/config.json`
(`max_plan_tasks`, `protected_paths`, `fable_required_scopes`) and applies the rules of the supervisor's
`apply_plan` as PLAN-01 recorded them: field types, slug ids, no duplicates, valid class, non-empty scope and
acceptance, no protected or unsafe scope, an F class for every scope that matches a Fable glob, existing
`spec_refs` and no future backlog, prerequisites that are earlier tasks of the plan, a `COMMANDS.md` in an
evidence folder named after the task.

Command:

```
tools/dev/godot --headless -s res://development/autonomy/evidence/PLAN-02/check_proposed_tasks.gd
```

Exit code 0 (the tool reported no non-zero exit code). Output, verbatim:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TASK 02-test-time-budget class=O major=false visual=false prereqs=0 scope=20 fable_scopes=0 spec_refs=3 acceptance=8 evidence=2 description_chars=3216
TASK 02-flow-meter-boost class=F1 major=true visual=false prereqs=1 scope=23 fable_scopes=2 spec_refs=4 acceptance=12 evidence=1 description_chars=6148
TASK 02-perfect-dodge-slide class=F1 major=true visual=false prereqs=1 scope=24 fable_scopes=2 spec_refs=4 acceptance=9 evidence=2 description_chars=4532
TASK 02-powerstep-chain class=F0 major=true visual=false prereqs=1 scope=23 fable_scopes=2 spec_refs=4 acceptance=10 evidence=1 description_chars=4845
TASK 02-trick-landing class=F0 major=true visual=false prereqs=1 scope=30 fable_scopes=2 spec_refs=5 acceptance=10 evidence=1 description_chars=4607
TASK 02-skill-gate-suites class=F1 major=true visual=false prereqs=2 scope=23 fable_scopes=2 spec_refs=4 acceptance=10 evidence=2 description_chars=3753
TASK 02-skilled-vs-safe class=F1 major=true visual=false prereqs=1 scope=24 fable_scopes=2 spec_refs=4 acceptance=8 evidence=3 description_chars=4673
TASK 02-flow-hud-feedback class=F2 major=true visual=true prereqs=2 scope=31 fable_scopes=0 spec_refs=6 acceptance=11 evidence=5 description_chars=5377
TASK 02-flow-audio-cues class=O major=true visual=false prereqs=2 scope=17 fable_scopes=0 spec_refs=4 acceptance=7 evidence=3 description_chars=3285
TASK 02-phase02-performance class=F2 major=true visual=false prereqs=3 scope=29 fable_scopes=0 spec_refs=5 acceptance=9 evidence=3 description_chars=4462
TASK 02-status-docs class=S major=false visual=false prereqs=1 scope=6 fable_scopes=0 spec_refs=3 acceptance=9 evidence=5 description_chars=3587
PLAN_CHECK_OK tasks=11 max=12 protected_globs=26 fable_globs=7
```

The two Fable globs that tasks 2 to 7 hit are `scripts/core/**` and `tests/core/**` (`**/core/**`); the O and S
tasks 1, 9 and 11 hit none. The checker is an evidence script of this task, not the supervisor: the supervisor's
own `apply_plan` is authoritative.

Facts of the repository that the task texts rely on, checked in session 2 with Grep/Glob (no command output to
quote): `const SNAPSHOT_VERSION: int = 1` at `scripts/race/race_simulation.gd` line 15; `RaceSetup.speed_multipliers`
is used by `scripts/race` and three suites of `tests/race` only; race hashes are pinned in `tests/race`,
`tests/app` (`HEADLESS_FINAL_HASH`, `HEADLESS_FINISH_TICK {60: 3794}`), `tests/benchmark`, `tests/capture` and
`tests/debug`; the 14 Phase 01 scripts are `resources/maps/greybox_scripts/clean_01` to `clean_10`, `clean_18`
and `recovery_minor`, `recovery_major`, `recovery_fall`; the last TD entry is TD-043; the Phase 01 budget file is
`resources/benchmark/budget_phase01_stress_corridor.json`; `docs/ARCHITECTURE.md` section 1.2 already lists
`scripts/flow` (layer S) and `scripts/audio` (layer P) for Phase 02; `docs/VISUAL_REFERENCE_MAP.md` section 3.3
gives the first evidence of captures C06 and C07 (Powerstep, Overdrive; page 7) to Phase 02.

## 4. Import (session 2, after the last edit of every file of this task)

The files written in session 2 are `proposed_tasks.json` and `check_proposed_tasks.gd` in this folder, this file,
the handover and two edits of `docs/plans/PHASE_02.md` (section 5: row 8 names captures C05 to C07 and pages 2,
6 and 7; a bullet on the cashout variant). Command:

```
tools/dev/import
```

Exit code 0 (the tool reported no non-zero exit code). No `ERROR`, `SCRIPT ERROR:` or `Parse Error:` line. The
output is the engine banner `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org` and the two
progress blocks `first_scan_filesystem` and `loading_editor_layout`, each ending in `[ DONE ]`, as in section 1.

## 5. Tests (session 2, after the import of section 4)

Command:

```
tools/dev/run_tests
```

Exit code 0. Last three lines, verbatim:

```
TESTS_DURATION run_msec=56881 since_engine_start_msec=57066
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```

Every `TEST_SUITE` line reports `failed=0 skipped=0`. The only `ERROR:` blocks are the three probes that tests
provoke on purpose and take explicitly, as in section 2 (`tests/app/test_scripted_race_runs.gd` lines 190 and
198; `tests/racers/test_racer_visual.gd` line 141). No `SCRIPT ERROR:` or `Parse Error:` line. The run took
56.9 s against 59.2 s in section 2 on the same suites, which is the run-to-run spread of about 2 s that section 2
describes (KI-059), not a change made by this task: this task changed no test and no file that the run reads.
