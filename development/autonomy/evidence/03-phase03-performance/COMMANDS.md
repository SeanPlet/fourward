# COMMANDS: 03-phase03-performance (Phase 03 performance on exported builds, gate criterion G6)

Short names: **EV3** `development/autonomy/evidence/02-phase02-performance` (R1 to R14, its section 7); **EVF1**
`development/autonomy/evidence/02-phase02-performance-fix1-1` (R16 to R20, its section 3; R21, its section 12);
**EVF2** `development/autonomy/evidence/02-phase02-performance-fix1-2` (R22, its section 6.2; S = 0.496 ms, its
section 6.1). Every command below was run from the repository root, one per tool call.

## 1. Session 1 (2027-01-01): reading, and KI-064 (no export, no measured run)

### 1.1 KI-064: the Phase 01 race of the corridor and the cost mode take the FLOW data file

Changed (nothing else of the Phase 01 tree):

- `resources/benchmark/stress_race.tres` (the Phase 01 race of `stress_representative`): `flow =
  res://resources/flow/flow_config.tres` (was null: the defaults of `FlowConfig`, which equal the data file value
  for value by `tests/data/test_flow_defaults.gd`).
- `scripts/benchmark/latency_cost.gd`: `FLOW_CONFIG_PATH` and `_setup.flow = load(FLOW_CONFIG_PATH)`, with a
  problem named when it does not load and the `problems()` of the file.
- `tests/benchmark/test_bench_flow_corridor.gd`: the check that the Phase 01 race keeps null is replaced by a check
  that it takes the data file, and that the cost mode names the data file.

$ tools/dev/import

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[ DONE ] first_scan_filesystem
[   0% ] update_scripts_classes | LatencyCost
[ DONE ] update_scripts_classes
[ DONE ] loading_editor_layout
```

Exit 0; no `SCRIPT ERROR` or `Parse Error` line.

$ tools/dev/run_tests -- --filter=tests/benchmark

```
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=13 failed=0 skipped=0
TESTS_LONG held_back=1 included=0
TESTS_DURATION run_msec=12410 since_engine_start_msec=12612
TESTS_INFO passed=115 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=14 tests=115 failed=0
```

Exit 0 (14 suites, 115 tests, failed 0). Whether the state hash of the Phase 01 race is unchanged by the data file
is not shown by this run (the suite checks that two runs give the same hash). It is to be checked before the
export by a probe that steps the Phase 01 race with `flow` null and with the data file side by side and compares the
state hashes of every tick (the hashes recorded in Phase 01 and 02 do not apply: the race state of Phase 03 has
another layout). The probe `probe_ki064.gd` of this folder:

$ tools/dev/godot --headless -s res://development/autonomy/evidence/03-phase03-performance/probe_ki064.gd

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

KI064_PROBE flow_file=res://resources/flow/flow_config.tres ticks=6600 first_difference_tick=-1 hash_file=76367dbc078f26ac hash_null=76367dbc078f26ac
```

Exit 0: in all 6600 ticks (the limit of the race) the state hashes of the two races are equal, so the Phase 01 race
behaves the same with the data file as with the defaults; KI-064 changes nothing that a run of the Phase 01
composition measures except the record `flow.tunables` (now the path of the data file instead of "defaults of
FlowConfig").

The rules of the campaign (section 2, to be written) come before the first export and the first measured run.
