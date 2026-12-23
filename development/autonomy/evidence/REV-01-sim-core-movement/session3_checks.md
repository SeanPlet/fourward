# REV-01-sim-core-movement: checks of reviewer session 3

_2026-12-23, model `claude-fable-5-2`. Reviewed snapshot `a9959997beb011bfe2e545b385f049919a4f17f5`, task
`01-sim-core-movement`, repository HEAD `b71c817` on `dev/fourward-autonomy`. Every command was run from the
repository root in this session; nothing below is quoted from an earlier session._

## 1. State

| Command | Outcome |
|---|---|
| `git rev-parse HEAD` | `b71c817dba5fc1d11f20c24f4091628d0669d9ef` |
| `git status --short` (start and end) | The same 19 lines both times: 8 modified tracked files, 11 untracked paths |
| `git diff --stat 016ea441dda16db51b0af61022acd689a8b09637 a9959997beb011bfe2e545b385f049919a4f17f5` | 4 files: `development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json` and the reviewer handover. No file under `scripts/`, `resources/`, `tests/` or `docs/`: the work that session 2 read in full is the work of this snapshot |
| `git diff --stat a9959997beb011bfe2e545b385f049919a4f17f5` | No tracked file under `docs/` differs from the snapshot (only `RUN_LOG.jsonl` and `tasks.json` do; untracked paths show as deleted, which this command cannot compare) |
| `git diff --exit-code --stat a9959997...:<path> <path>` for the 14 scripts of `scripts/core` and `scripts/movement` and the 2 files of `resources/movement` | 16 runs, each exit 0 with no output: the working tree holds exactly the snapshot content of every simulation and data file |

## 2. Reproduction

| Command | Outcome |
|---|---|
| `tools/dev/import` | Exit 0. Banner `Godot Engine v4.8.stable.steam.6b1d9928d`; blocks `first_scan_filesystem` and `loading_editor_layout` each end with `[ DONE ]`; no `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` line |
| `tools/dev/run_tests` | Exit 0. 37 `TEST_SUITE` lines, each `failed=0`; `TESTS_DURATION run_msec=6214`; `TESTS_INFO passed=335 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=37 tests=335 failed=0` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-01-sim-core-movement/review_probe.gd` | Ends with `REVIEW_PROBE_DONE`. At 60 / 120 ticks per second: lane change 10 / 19 ticks, 2.2 m, monotonic, no overshoot; three presses end two lanes on, completions `[9, 19]` / `[18, 37]`; no change from the last lane; airborne change completes airborne; apex 1.5 m; buffered presses 0..6 / 0..12 ticks before the landing tick jump on it; coyote presses 1..5 / 1..10 ticks after the edge tick jump; 42 / 84 low states; 12 m/s reached at 0.95 s without overshoot; highest speed 18.0 with 0 ticks above; 10 s cover 120 m and 180 m within 4e-12 m; opposite presses give no event; scripted minute `0b1fdb730987d258` / `7e14ad5f7d71e640`, twice equal |

## 3. Read in this session (sampled, not the whole tree)

- `scripts/movement/movement_integrator.gd`, `movement_params.gd`, `motion_state.gd`, `movement_config.gd`;
  `scripts/core/simulation_config.gd`, `input_frame.gd`, `random_streams.gd`; both data files. Typed throughout;
  no node, clock, device or unseeded random call. The order of a tick gives the windows that the criteria ask for
  (worked through by hand: buffer `k <= jump_buffer_ticks`, coyote `1 <= j <= coyote_ticks`, `slide_ticks` low
  states, lateral position computed from lane centres and never accumulated, speed clamped by `minf` to target
  and cap).
- `tests/data/default_table.gd`, `test_movement_defaults.gd`, `test_simulation_defaults.gd`: 18 + 3 rows; script
  default and data file both compared by type and value; each cited fragment must stand in its source. Checked
  by eye against `01_FLOW_AND_MOVEMENT.md` lines 20 to 29, `MASTER_PROMPT.md` line 101 and
  `docs/TECHNICAL_PLAN.md` lines 119, 124 and 234.
- `tests/movement/movement_fixture.gd`; `test_jump.gd` lines 1 to 195; `test_lane_change.gd` lines 1 to 206;
  `test_speed.gd` lines 1 to 166; `test_slide.gd` lines 1 to 36; `test_press_semantics.gd` lines 1 to 98;
  `test_free_run.gd` lines 1 to 110. Every test loops over `Fixture.RATES` = [60, 120]; tick counts come from
  `fx.ticks(seconds)`. A search of `tests/movement` for literal tick counts in waits found none.
- `tests/core/test_random_streams.gd` in full; `tests/architecture/test_architecture_scan.gd` lines 1 to 180;
  `test_layer_rules.gd` in full; `test_interface_document.gd` lines 1 to 80.
- `docs/TECHNICAL_PLAN.md`: rows A-021, A-046, A-047; TD-002; TD-006 item 1; the note under TD-018; the headings
  TD-028 to TD-030. `git grep` at HEAD against the working tree for the three changed lines: row A-021 (text kept,
  "**Superseded by A-046**" appended), "Project preservation" (TD-021 added), "Export templates and a way to
  start an exported build" (A-042 and the 36 starts). `git diff --numstat HEAD -- docs`: 212 added, 3 removed.
- `git diff -U0 HEAD -- docs/KNOWN_ISSUES.md docs/DEVELOPMENT_STATUS.md` in full.
- `docs/ARCHITECTURE.md` section 4.13; `git grep` at HEAD: the proposed `SimulationConfig` already held
  `ticks_per_second = 60`, `max_ticks_per_frame = 4`, `max_replay_ticks = 30`.
- Builder's `COMMANDS.md` section 1.1 and section 6.7 (lines 784 to 859).

## 4. Result

No defect found. Every criterion AC1 to AC11 passes; the notes of the handover section 3 stand (none is a
defect). Verdict: PASS.
