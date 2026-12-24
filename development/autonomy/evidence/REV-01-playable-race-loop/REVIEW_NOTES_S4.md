# REV-01-playable-race-loop: reviewer notes of session 4 (final verdict: PASS)

Reviewed snapshot: 3ea9bde359a00783a2c2ec472ab8f0a5568caec7 (working tree on HEAD 87a509f).
Session 4: 2026-12-24. Every command below was run in this session from the repository root, each as its
own call. Nothing outside this folder was written; `git status --short` at the end equals the one at the
start.

## State check
- `find scripts scenes resources tests docs project.godot tools Fourward_Development_Pack_V5_3 -type f -newer
  development/autonomy/handovers/01-playable-race-loop.md`: no output. The tree is the one that sessions 2
  and 3 reviewed; the snapshots differ in reviewer and supervisor files only.
- `git status --short -- scripts/core scripts/movement scripts/race scripts/benchmark resources
  Fourward_Development_Pack_V5_3 tools`: no output.

## Commands and outcomes
| Command | Outcome |
|---|---|
| `tools/dev/import` | exit 0, two DONE blocks, no `ERROR`, `SCRIPT ERROR:` or `Parse Error:` line |
| `tools/dev/run_tests` | exit 0; `TESTS_DURATION run_msec=51111`; `TESTS_INFO passed=584 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=66 tests=584 failed=0`; the two deliberate `ERROR: probe error` blocks of `tests/app/test_scripted_race_runs.gd:190` and `:198`; no `SCRIPT ERROR:`, no `Parse Error:` |
| `tools/dev/godot --headless -- --smoke-frames=120` | `BOOT_OK frames=120 ...`, exit 0 |
| `tools/dev/godot --headless -- --run=bogus` | `BOOT_FAILED unknown target: bogus (--run=<target> knows: benchmark, race)`, exit 1 |
| `tools/dev/godot --headless -- --run=benchmark --warmup=0 --duration=1` | one `BENCH_RESULT` line (`valid=false`, headless by design), exit 0 |
| `git diff HEAD --numstat -- project.godot` | `366 0` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/01-playable-race-loop/compare_finish_logs.gd` | `COMPARE_RESULT lines=10 equal_lines=10 problems=0 node_counts=[111] most_ticks_in_one_frame=2`, exit 0 |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-01-playable-race-loop/probe_playable.gd` | `SHELL_READY screen=race mode=local ...`; lane 2 -> 1 after an injected A; airborne (height 0.458) three ticks after an injected W; `REV_PROBE_RESULT problems=0`, exit 0 |
| `tools/dev/capture res://development/autonomy/evidence/REV-01-playable-race-loop/probe_playable_rendered.gd --resolution 1920x1080` | rendered window 1920x1080, D3D12, time scale 1.0; `mode=local`; lane 2 -> 1 (A), airborne height 1.333 twelve ticks after W, sliding and low eight ticks after S; three images saved; `frames=904 ticks=338 max_ticks_in_frame=4 dropped_ticks=3`; `REV_PROBE_RESULT problems=0`, exit 0 |
| `sed -i ...` on the reviewer's own probe | denied by the harness; not needed (the probe ran as written) |

## What the rendered probe adds
The builder said honestly that the playable race without a script was never started as a command. This
session started it: the boot scene without arguments, the driver on the frame time of the engine, the input
sampler as the provider, keys injected the way a device sends them. All three presses moved the racer in a
real window. Images (reviewer evidence, greybox, no label because the label belongs to the capture fixture):
`probe_unscripted_countdown_1920x1080.png` (the "2" of the countdown, equal to the builder's g01 without the
label), `probe_unscripted_jump_1920x1080.png` (racer one lane to the left and in the air above its shadow),
`probe_unscripted_slide_1920x1080.png` (racer drawn low).

The long frame of the probe (four ticks stepped, three dropped) lies in the countdown, directly after the
probe itself loads the boot scene inside a frame. It is the behaviour that KI-043 records and that AC4 asks
of the driver; the ten-race logs of the builder and of the reviewer show at most two ticks in one frame and
no dropped tick.

## Read in this session (fresh, not from memory)
`project.godot` section `[input]` (all ten actions and every key code, axis and button against 01 "Inputs");
`docs/TECHNICAL_PLAN.md` TD-035; `tests/project/test_project_settings.gd`; `scripts/input/race_input_sampler.gd`;
`tests/input/test_race_input_sampler.gd` (lines 1 to 210); `tests/input/input_kit.gd`;
`scripts/app/simulation_driver.gd`; `tests/app/test_simulation_driver.gd` (lines 1 to 165);
`tests/app/test_race_screen.gd`; `scripts/boot/boot.gd`; `tests/boot/test_boot_scene.gd` (lines 78 to 192);
`scripts/app/game_manager.gd` (lines 40 to 174); `tests/app/test_game_manager.gd` (lines 60 to 107);
`tests/environment/test_course_visuals.gd`; `scripts/app/scripted_race_runs.gd`;
`scripts/app/race_screen.gd` (lines 56 to 187, 256 to 285); `tests/architecture/test_layer_rules.gd`;
the builder's `CAPTURES.md` and `COMMANDS.md` section 8.2; `docs/VISUAL_REFERENCE_MAP.md` sections 4.1 to 4.7;
`docs/KNOWN_ISSUES.md` rows KI-017, KI-026, KI-038, KI-040, KI-043, KI-044; `docs/TESTING_GUIDE.md` sections
1, 2 and 10.1; the reviewer's `rendered_finish_runs_review_s3.jsonl` (all ten lines by field).

## Images opened in this session (27)
The builder's 24 captures g01 to g12 at 1920x1080 and at 1280x720, and the three probe images above. Each
capture shows the state that `CAPTURES.md` names and the complete label `TEMPORARY GREYBOX: stand-in racer,
course blocks and camera | not production art | <id> <state> tick <n> | clean_01`.

## Verdict
AC1 to AC12: PASS. No issue. Notes that are no defect of this task: the two deliberate `ERROR:` blocks of the
default run (declared, documented in TESTING_GUIDE section 2); 51 s of the 60 s of the default run are used;
an exported build (KI-026), a physical controller (KI-007, KI-044) and a person playing are unverified and
are owned by later tasks.
