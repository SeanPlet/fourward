# Task 03-traversal-audio-cues: commands and outputs

All commands were run from the repository root on the reference PC by the worker of task `03-traversal-audio-cues`
(sessions 1 to 3, 2027-01-01), repository HEAD `504df15696b5` on `dev/fourward-autonomy` with the uncommitted
changes of this task. Sections 3 and 4 quote the real output verbatim where marked. Sections 1 and 2 are the
figures that the handover of sessions 1 and 2 recorded from those runs (their whole console output was not kept):
they are the real outputs of those runs, copied into the handover when they ended, not reconstructed.

## 1. Session 1: before the first change

- `tools/dev/import`: exit code 0.
- `tools/dev/run_tests` (the time rule: `run_msec` before the task): exit code 0, `suites=152 tests=1068 failed=0`,
  **`run_msec=59083`**; `tests/audio/test_audio_cues.gd` 482 ms.

Session 1 then wrote the code of the task (`scripts/audio`: `audio_cue.gd` loop, hold and tremolo fields,
`audio_cue_synth.gd` loop values, `audio_cue_bank.gd` fingerprint, `audio_voice_pool.gd` renew, release and serial,
`audio_cue_set.gd` five cues, `audio_cue_router.gd` the loop and the grind and transfer routing, `audio_manager.gd`
the loop voice and `cue_stopped`; five cues in `resources/audio/feedback_cues.tres`; the loop mode in
`tests/audio/test_audio_cues.gd`) and ended at the context limit before a full run of it.

## 2. Session 2: the suites of the task

- `tools/dev/import`: exit code 0 (session start).
- Full run A, `tools/dev/run_tests`: exit code 1, `failed=3`: two checks of the new suite
  `tests/audio/test_traversal_cues.gd` and the column check of `tests/hygiene/test_scripts.gd` (five lines over 100
  columns); `run_msec=59614`, hygiene suite 4775 ms. Fixed: `AudioManager._change_loop` ends a stale loop first on a
  START; the suite's checks; the five lines wrapped.
- `tools/dev/run_tests -- --filter=tests/hygiene`: the load test took 5048 ms and failed by time (limit 5000), suite
  5333 ms (KI-080; no code of this task in that test; not repeated in a whole run).
- Full run B, `tools/dev/run_tests`: exit code 0, 153 suites, 1074 tests, `failed=0`, **`run_msec=60570`**,
  `tests/audio/test_traversal_cues.gd` 857 ms, hygiene 4789 ms: over the rule of 60 s.
- Savings inside the task's own suite, every statement kept: a second generation only of the five new streams (the
  Phase 02 suite makes the whole set again), the scripted race as two races in lockstep with one state copy per tick,
  ended at the landing of the local racer's hop off rail B (`Rails.HOP_S`), and a plain `RaceState` for the renewals
  of the loop (857 to 379 ms). New data suite `tests/data/test_traversal_cue_defaults.gd` (3 tests; TD-065 item 7).
  `tests/audio/cue_report.gd`: a loop column and the `CUE_SET_FIRST` digest of the first 18 streams.
- Full run C, `tools/dev/run_tests`: exit code 0, 154 suites, 1077 tests, `failed=0`, **`run_msec=60598`**;
  `tests/audio/test_traversal_cues.gd` 379 ms, `tests/data/test_traversal_cue_defaults.gd` 60 ms, hygiene 4935 ms.
  Without the two new suites this run took about 60.16 s: the machine read about 1.1 s slower than at the
  baseline of section 1 on an unchanged rest of the tree.
- `tools/dev/run_tests -- --filter=cue`: exit code 0, 5 suites, 19 tests, `failed=0`.

## 3. The cue report (two processes)

### 3.1 `tools/dev/godot --headless -s res://tests/audio/cue_report.gd` (first process, session 2)

Exit code 0; 23 rows, the same as section 3.2. Last lines as recorded:

```
CUE_SET streams=23 digest=f3c78cfaf4e61cd628b251872b7ec3a71340d338a0c7e5148f2708f72c05329d build_usec_1=113947 build_usec_2=158772
CUE_SET_FIRST streams=18 digest=f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a
CUE_RESULT problems=0
```

### 3.2 `tools/dev/godot --headless -s res://tests/audio/cue_report.gd` (second process, session 3)

Exit code 0. The 23 table rows are copied verbatim into `CUES.md`; the last three lines, verbatim:

```
CUE_SET streams=23 digest=f3c78cfaf4e61cd628b251872b7ec3a71340d338a0c7e5148f2708f72c05329d build_usec_1=143828 build_usec_2=143830
CUE_SET_FIRST streams=18 digest=f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a
CUE_RESULT problems=0
```

Both digests equal those of the first process. `CUE_SET_FIRST` equals the `CUE_SET` digest of the 18 streams of task
`02-flow-audio-cues` (its `COMMANDS.md` sections 3.4 and 4.4): the Phase 02 cues are unchanged to the byte.

## 4. Session 3: the final runs

### 4.1 `tools/dev/import` (session start)

Exit code 0. `first_scan_filesystem` (5 steps) `[ DONE ]`, `update_scripts_classes` (4 steps, `AudioManager`)
`[ DONE ]`, `loading_editor_layout` (5 steps) `[ DONE ]`. No `SCRIPT ERROR:` and no `Parse Error:` line.

### 4.2 `tools/dev/run_tests` (full run D, the code and tests of the task; before the last document edits)

Exit code 0. Every suite `failed=0 skipped=0`; the three `ERROR:` blocks are the deliberate probes of
`tests/app/test_scripted_race_runs.gd` (lines 299 and 307) and `tests/racers/test_racer_visual.gd` (line 141).
Suites of this task: `tests/audio/test_audio_cues.gd` 511 ms, `tests/audio/test_traversal_cues.gd` 391 ms,
`tests/data/test_traversal_cue_defaults.gd` 51 ms, `tests/data/test_audio_cue_defaults.gd` 43 ms,
`tests/architecture/test_architecture_scan.gd` (R6 scan of `scripts/audio`) 15 tests 178 ms,
`tests/architecture/test_layer_rules.gd` 1058 ms. The last lines, verbatim:

```
TESTS_HELD files=89 changed=0
TESTS_SLOWEST rank=1 msec=4753 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=2 msec=3167 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=3 msec=2145 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=4 msec=1972 suite=res://tests/track_generation/test_checkpoint_guards.gd
TESTS_SLOWEST rank=5 msec=1782 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=1684 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1554 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=1366 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=9 msec=1348 suite=res://tests/camera/test_stable_view.gd
TESTS_SLOWEST rank=10 msec=1086 suite=res://tests/benchmark/test_bench_stress_corridor.gd
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=59250 since_engine_start_msec=59473
TESTS_INFO passed=1077 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=154 tests=1077 failed=0
```

**`run_msec=59250`, 0.75 s under the rule of 60 s** (59083 before the task, section 1).

After this run: `CUES.md` and this file written, one comment line of `tests/audio/test_traversal_cues.gd` corrected
(the section of the Phase 02 evidence: 4.4, not 4.3; no code), `docs/KNOWN_ISSUES.md` (section J) and
`docs/DEVELOPMENT_STATUS.md` (the task-log row) edited.

### 4.3 `tools/dev/import` (after those edits)

Exit code 0. `first_scan_filesystem` (5 steps) `[ DONE ]`, `loading_editor_layout` (5 steps) `[ DONE ]`. No
`SCRIPT ERROR:` and no `Parse Error:` line.

### 4.4 `tools/dev/run_tests` (full run E, after those edits)

Exit code 0. Every suite `failed=0 skipped=0`; the same three deliberate probe `ERROR:` blocks as in section 4.2.
Suites of this task: `tests/audio/test_audio_cues.gd` 493 ms, `tests/audio/test_traversal_cues.gd` 396 ms,
`tests/data/test_traversal_cue_defaults.gd` 53 ms, `tests/data/test_audio_cue_defaults.gd` 42 ms,
`tests/architecture/test_architecture_scan.gd` 15 tests 186 ms, `tests/architecture/test_layer_rules.gd` 1060 ms;
hygiene 4824 ms. The last lines, verbatim:

```
TESTS_HELD files=89 changed=0
TESTS_SLOWEST rank=1 msec=4824 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=2 msec=3152 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=3 msec=2197 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=4 msec=1924 suite=res://tests/track_generation/test_checkpoint_guards.gd
TESTS_SLOWEST rank=5 msec=1899 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=1627 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1575 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=1374 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=9 msec=1359 suite=res://tests/camera/test_stable_view.gd
TESTS_SLOWEST rank=10 msec=1098 suite=res://tests/benchmark/test_bench_stress_corridor.gd
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=59753 since_engine_start_msec=59968
TESTS_INFO passed=1077 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=154 tests=1077 failed=0
```

**`run_msec=59753`, 0.25 s under the rule of 60 s**, on code and tests equal to those of section 4.2 (59250) but for
one comment line: the spread of runs of one tree (KI-066).

After this run: the figure 59753 written into `docs/KNOWN_ISSUES.md` (section J, KI-066) and
`docs/DEVELOPMENT_STATUS.md` (the task-log row), Markdown only.

### 4.5 `tools/dev/import`, then `tools/dev/run_tests` (full run F, the final tree)

Import: exit code 0, the same output as section 4.3, no `SCRIPT ERROR:` and no `Parse Error:` line. Tests: exit code
0, every suite `failed=0 skipped=0`, the same three deliberate probe `ERROR:` blocks; `tests/audio/test_audio_cues.gd`
501 ms, `tests/audio/test_traversal_cues.gd` 369 ms, `tests/data/test_traversal_cue_defaults.gd` 57 ms,
`tests/architecture/test_architecture_scan.gd` 15 tests 185 ms, hygiene 4869 ms. The last lines, verbatim:

```
TESTS_HELD files=89 changed=0
TESTS_LONG held_back=33 included=0
TESTS_DURATION run_msec=59011 since_engine_start_msec=59232
TESTS_INFO passed=1077 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=154 tests=1077 failed=0
```

**`run_msec=59011`, 0.99 s under the rule of 60 s.** Three runs of the final code and tests: 59250, 59753 and 59011.
After this run only this file and the handover were written (Markdown only).
