# REV-02-trick-landing: reviewer log

Reviewed task `02-trick-landing`, snapshot 79f2ba58d627e351c978529ce01ac75ef11c269b (working tree on HEAD c67ebbd).
Reviewer session: claude-opus-5-5, effort max, read-only apart from this folder and the handover the supervisor asked for.

## Commands run by the reviewer (from the repository root)

| Command | Outcome |
|---|---|
| `git status` | 35 modified tracked files and 22 untracked files, matching the list of changed files under review |
| `git log --oneline -8` | HEAD c67ebbd (02-powerstep-chain) |
| `git diff HEAD --stat` | 35 files, 2097 insertions, 201 deletions; `tests/movement/test_free_run.gd` and `tests/movement/test_hazard_run.gd` not in the diff |
| `git diff HEAD -- scripts/movement/movement_integrator.gd scripts/movement/ground_profile.gd` | Ramp following, `_launch` on one parabola from the lip, landing on a ramp surface; the common-tick checks inlined (no arithmetic change) |
| `git diff HEAD -- scripts/race/race_simulation.gd scripts/flow/skill_action_validator.gd` | `take_air_press` before the movement removes a taken JUMP_CONTEXT press; `after_launch` after the movement; `finish_launch`; SNAPSHOT_VERSION 5; `_launch_belongs` on restore |
| `git diff HEAD -- tests/race/test_recorded_scripts.gd tests/race/test_race_determinism.gd tests/app/test_scripted_race_runs.gd` | Only the PINNED (4 + 28) and HEADLESS_FINAL_HASH (2) values changed, with old values in comments; they match `repin_first_run.txt`; FINISHES is not in the diff |
| `git diff HEAD -- tests/race/test_course_safe_options.gd` | Every run uses the course ground with the ramp; one run per ramp lane must take off and pass with no hit or fall; called at base speed and at the speed cap |
| `git diff HEAD -- resources/maps/greybox_opportunities.tres resources/flow/flow_config.tres scripts/flow/flow_config.gd` | Ramp 1001 in lane 0 from 642 to 648 m (lip 0.8 m, 10 m/s); landing surface 1002 over lanes 0 to 4 from 648 to 672 m; offset 0.05 s; group 1000; pack values 10/15/0.30/0.15; plan value 0.85 |
| `git diff HEAD -- scripts/race/race_course.gd scripts/flow/skill_opportunity_set.gd scripts/race/racer_state.gd scripts/race/race_events.gd scripts/flow/flow_change.gd scripts/core/input_frame.gd` | Course refuses proxies on the ramp or the landing surface and anchors on the ramp; ids share one name space; LaunchState in RacerState; events skill_missed and landing_penalty |
| `git diff HEAD -- scripts/environment/course_visuals.gd` and `-- tests/environment/test_course_visuals.gd` | Wedge per ramp lane and landing marking per lane, drawn from the data with no collider; the test checks bounds, wedge corners against `surface_height`, colours and that there is no collider |
| `tools/dev/import` | Exit 0; no `SCRIPT ERROR:` or `Parse Error:` line |
| `tools/dev/run_tests` | Exit 0; `TESTS_SUMMARY suites=101 tests=809 failed=0`; `TESTS_DURATION run_msec=59218`; `TESTS_LONG held_back=7 included=0`; only the three intentional probe `ERROR:` blocks; no `SCRIPT ERROR:`, `Parse Error:` or `TEST_FAIL` line (checked with Grep on the output). Suites of the task: test_trick_landing 17/0 failed, test_launch_ramp 6/0, test_launch_view 3/0, test_course_visuals 9/0, test_course_safe_options 3/0, test_free_run 5/0, test_hazard_run 7/0, test_recorded_scripts 9/0, test_race_determinism 5/0 |

## Observation carried forward

KI-067: on the ramp (the last metre before the lip) the head-top point of the grounded racer projects to y 0.505,
0.045 above the Phase 01 V2 ground band (0.55 to 0.85), for about 0.1 s. AC8 binds V2 for the launch to the apex
margin, which holds (0.1895 against 0.1), and the Phase 01 camera suites pass unchanged. This is recorded as a minor,
non-blocking issue. Of the resolution options listed in KI-067, writing into PHASE_01 4.3 that the band is a
flat-ground criterion would lower a requirement; the acceptable fix is a camera change checked with the camera suite.
