# Handover: REV-01-follow-camera (independent review of 01-follow-camera)

Reviewed snapshot: `908276830cd1ad7127e81650617819b1dbb7a643`; reviewed task id `01-follow-camera`.
Repository HEAD `a162213bef5e` on `dev/fourward-autonomy`; the work under review is uncommitted in the
working tree. The reviewer is read-only except `development/autonomy/evidence/REV-01-follow-camera/**`
and this file (written on the supervisor's instruction).

## Session 1 END STATE (2026-12-24): returned at the supervisor's 75 % context wrap-up

**Every criterion AC1 to AC11 has been judged, and each passes on current evidence. No defect was
found; the issue list is empty.** The session was closed at the supervisor's request while ONE optional
item was unfinished: the reviewer's own repeat of the ten rendered races (below). No criterion depends
on it: AC9 is carried by the builder's stored log, which the reviewer read line by line and compared.

### The one unfinished item
`tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/REV-01-follow-camera/rendered_finish_runs.jsonl`
was started in the background (id `bj5iqosj6`, about 11 minutes). When the session ended, 2 of 10
`RACE_RUN` lines had been printed and read: `clean_01` and `clean_02`, each `clean=true`,
`finish_tick` 3794, `finish_fraction` 0.537312303970785, `final_hash` `23abd347a94d1d27` /
`66782f5c00fb5108`, `samples_hash` `0b6eb0e8f9e399b0` / `28289a6bbee6d5a7`, `dropped_ticks` 0, nodes
124/124, viewport 1920x1080, D3D12 on the RTX 3080 Ti: equal to the builder's log. **The exit code and
the `RACE_RUNS_SUMMARY` line were NOT seen.** The file in the reviewer's folder is evidence only for the
lines it holds; if it holds fewer than ten lines the process was cut off.

### Commands run by the reviewer (repository root)
| Command | Outcome |
|---|---|
| `git status --short`, `git rev-parse HEAD`, `git diff HEAD --stat`, `git diff HEAD -- <code and test files>` | HEAD `a162213bef5e0c951395069f363c854052320ea5`; the four chase camera files are deleted in the tree; every changed file lies inside the task scope |
| `tools/dev/import` | exit 0, progress lines only, no `ERROR`, `SCRIPT ERROR:` or `Parse Error:` line |
| `tools/dev/run_tests` | exit 0, `TESTS_DURATION run_msec=52434`, `TESTS_INFO passed=617 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=70 tests=617 failed=0`; the only `ERROR:` lines are the two deliberate probe errors of `tests/app/test_scripted_race_runs.gd` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/01-follow-camera/compare_finish_logs.gd` | exit 0, ten `COMPARE_LINE ... ok`, `COMPARE_RESULT lines=10 equal_lines=10 problems=0 node_counts=[124] earlier_node_counts=[111] most_ticks_in_one_frame=3 earlier_most_ticks_in_one_frame=2` |
| the rendered ten-finish run above | unfinished, 2 of 10 lines read |

### Read in full
Required reading (13, 05, 08, `docs/plans/PHASE_01.md`, `docs/VISUAL_REFERENCE_MAP.md`); the builder's
handover and task entry; all of `scripts/camera/*.gd`; `resources/camera/follow_camera_config.tres`;
`scripts/app/race_screen.gd`, `simulation_driver.gd`, `scripted_race_runs.gd`; the diff of the other
changed scripts; all of `tests/camera/*.gd` and `tests/data/test_camera_defaults.gd`; the diff of
`tests/app/test_race_screen.gd` and `tests/environment/test_course_visuals.gd`; `CAPTURES.md`; both
rendered finish logs. By Grep only: `COMMANDS.md` (sections 13.4 and 13.5 hold the final import and test
output), `docs/ARCHITECTURE.md` (section 4.19 at line 2239, rows Camera / Environment / Capture fixtures
of section 5 at lines 2304 to 2308), `docs/DEVELOPMENT_STATUS.md` (row `01-follow-camera`, line 243),
`docs/KNOWN_ISSUES.md` (KI-047 to KI-052), `docs/TECHNICAL_PLAN.md` (TD-038, line 1874).

### Images opened by the reviewer
The reference `17_live_race.png`; `cmp_k01_17-live-race_1920x1080.png` and `_1280x720.png`;
`k01_..._1920x1080.png`; `k02`, `k03`, `k04`, `k05`, `k06`, `k07`, `k08`, `k09`, `k12` at 1280x720;
`k10_..._1920x1080_sheet.png`; `k11_..._1280x720_sheet.png`. All 26 files exist (`ls`). Every picture
carries the yellow label "TEMPORARY GREYBOX: stand-in racer and course blocks | not production art" with
the camera values; what `CAPTURES.md` says of each matches what is seen.

### Reviewer's own arithmetic (agrees with the builder's numbers)
Rest pose 7.2 m / 4.5 m / FOV 62 / pitch 15.5: feet y 0.747, head y 0.574, horizon 0.269; surface 10 m
ahead y 0.488 and far corner x 0.726 (margin 0.274); far-lane blocker corner 2 m ahead x 0.928; head x
at the end of the five-lane sweep 0.637 (limit 0.65); V6 shares 0.606 (lane wall) and 0.533 (overhead).

### Verdict per criterion
AC1 to AC11: PASS (evidence in the structured output of this session).

### Observations that are not failures (all recorded by the builder as known issues)
- KI-049: the framing of `17_live_race.png` (athlete 41 % of the height, horizon 40 %) cannot be reached
  inside the ranges of MASTER 6, which AC1 makes binding; in-engine racer 20 %, horizon 26.9 %; the
  racer is at the lower centre in both. Tuning against production art needs a new TD entry later.
- KI-051 / KI-052: the solid overhead sign box (slide, k03) and the scheduled blocker (major recovery,
  k06) hide the racer for a moment; V2 and V5 ask for "inside the viewport", which holds. Owner: hazard
  art or a later camera task.
- KI-047: V2 and V7 are measured at 16:9, the narrowest size the pack names. At 16:10 the head would
  reach about x 0.652 at the end of a five-lane sweep.
- KI-048: the pull-in of the avoidance is a step; V6 asks only "never inside".
- The reading of "settles" in V3 is 0.02 m (the plan gives no number); the measured rest 0.5 s after a
  landing is 0.0103 m.

## Exact next action (only if the supervisor starts another review session)
1. Read `development/autonomy/evidence/REV-01-follow-camera/rendered_finish_runs.jsonl`. Ten lines, each
   `clean=true` with finish tick 3794 and the hashes of the builder's log
   (`development/autonomy/evidence/01-follow-camera/rendered_finish_runs.jsonl`): the repeat confirms AC9.
   Fewer than ten lines: the process was cut off; either run the command above again, alone (about 11
   minutes, background), or rely on the builder's log, which already carries AC9.
2. Return the structured verdict: `task_id` `REV-01-follow-camera`, `reviewed_task_id` `01-follow-camera`,
   `reviewed_sha` `908276830cd1ad7127e81650617819b1dbb7a643`, AC1 to AC11 PASS, no issues. Nothing else
   is open; do not open the images or read the suites again.
