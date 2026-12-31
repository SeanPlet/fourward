# REV-03-segment-templates: independent review of task 03-segment-templates

Reviewer sessions 1 and 2, 2026-12-31 (claude-fable-5-2, effort max). Reviewed snapshot
`de24a3e5a3a9225d75166956e3d802f5c8f9274f` on HEAD `dda06cf27fd4` (`dev/fourward-autonomy`).
**Verdict: NEEDS_FIX.** The five acceptance criteria pass; the authored course breaks a rule of the pack that
the later tasks cannot repair inside their scope (one major issue), and there are two minor issues.

## 1. What was reviewed and how
- The snapshot of session 1 (`234fd4e`) and the one of session 2 differ in four ledger files only
  (`git diff --stat 234fd4e de24a3e`: `HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`, the reviewer handover), so
  the files that session 1 read whole are the files under review. Among tracked files the working tree
  differs from the snapshot in `RUN_LOG.jsonl` and `tasks.json` only. `git hash-object` on the untracked
  files was denied; their identity with the snapshot rests on the task statement and the line counts.
- Read whole over the two sessions: pack 01, 03, 05, 09, 13; `docs/plans/PHASE_03.md`; the task entry; the
  builder handover (session 1) and `COMMANDS.md`; `SEGMENTS.md`; `docs/TRACK_SEGMENT_GUIDE.md`; TD-057 item 12
  and TD-060; KI-073 to KI-077; the row of `docs/DEVELOPMENT_STATUS.md`; the nine scripts of
  `scripts/track_generation`; `tests/track_generation` (table, kit, writer, four suites); the diffs of
  `tests/race` and `tests/architecture`; the data files of U06 and R04 and the rows and heights of the others.

## 2. Commands of the reviewer (repository root) and their outcomes
| Command | Outcome |
|---|---|
| `tools/dev/import` | exit 0; `first_scan_filesystem` and `loading_editor_layout` both `[ DONE ]`; no error line |
| `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=139 tests=1018 failed=0`; `TESTS_DURATION run_msec=58961`; `TESTS_HELD files=84 changed=0`; `engine_warnings=0`; `TESTS_LONG held_back=19`. test_course_assembly 8, test_phase03_course 12, test_segment_registry 9, test_segment_safe_options 5, test_architecture_scan 15, test_interface_document 6, test_layer_rules 12, each `failed=0`. (Session 1, same code: 58733 ms.) |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-segment-templates/overlap_probe.gd` | exit 0; output in `overlap_probe_output.txt` (section 4) |
| `git status --short`, `git rev-parse HEAD`, `git cat-file -t` (both snapshots), `git diff --stat` (twice), `git ls-tree -r de24a3e -- <paths>`, `git diff HEAD -- docs/KNOWN_ISSUES.md` | as described in section 1 |
| `git hash-object <untracked files>` | denied by the permission mode; not retried |

Not run: `tests/track_generation/write_segments.gd` (it writes the data files), any long run.

## 3. Criteria
| Id | Status | Evidence |
|---|---|---|
| AC1 | PASS | `tests/track_generation/test_segment_registry.gd` (9 tests, failed=0): ids, names, districts, the roles of plan 4.6 per template, files equal to the authoring table, `add` refuses a duplicate id, `problems` names "duplicate id" and "unknown neighbour", six broken templates |
| AC2 | PASS | `tests/track_generation/test_course_assembly.gd` (8 tests, failed=0): `course.problems()` empty (line 95), equal bytes on a repeat and the pinned fingerprint `093c39b7f605f596` (lines 147 to 158), ids `(position + 1) * 1000 + local id`, the refusals "lane count mismatch", "lane index mismatch", "height mismatch", "route mismatch", "neighbour not allowed" |
| AC3 | PASS | `tests/track_generation/test_segment_safe_options.gd` with `segment_kit.gd::safe_option_failures`: every route, 48 proxy runs and 3 drop-lane runs counted per speed (12, 18 m/s) and rate (60, 120), for the course and for the eight templates alone; 5 tests, failed=0 |
| AC4 | PASS | `tests/track_generation/test_phase03_course.gd` (12 tests, failed=0): 680 m / 56.7 s; the technical fork with its preview; the branch of three lanes; rails 4801, 5801, 5802 and transfer 5851; merge at 440 m and the drop 6900 to 6902; shortcut 64 m against 76 m with its rejoin; the curve knots; gates 138/365/580/680, 165 on route 1, 24 on route 2; anchors 13/5/2; the major blocker with the sideways placement. Three rails (one in R02, two in R03) is a fair reading of "two rails and one transfer (R02, R03)"; the drop as a launch deck on route 0 behind a level merge is forced by KI-073 and stated in TD-060 item 6 |
| AC5 | PASS | Architecture suites 15 + 6 + 12 (layer S scan, order after `race`, fixture tree `track_layer`, nine blocks of ARCH 4.29); the guide: fields section 2, templates 4, ids 7, rules 9; import exit 0; whole run exit 0, failed=0, 58961 ms. One sentence of the guide is false (section 5 below) |
| X1 | FAIL | Added by the reviewer from the references of the task: 03 "Routes diverge and rejoin visibly without invisible walls or camera clipping"; 09 tier A "no invisible holes, fake platforms on playable routes"; the task and plan 4.6: "the greybox is drawn from data". Issue `branch-deck-intersects-main-lanes` |

Test helpers (`race_kit.gd::run_side_by_side`, the pilot search): worker threads step whole races only; the
set-up, every check and every pinned hash are kept (read in session 1; all pins hold in the run above).

## 4. The reviewer probe (measured on the assembled course of the data files)
`overlap_probe.gd` reads the course through `tests/track_generation/segment_kit.gd`, compares the surfaces of
route 1 and route 0 with `RaceCourse.to_world` and `RouteGraph.elevation`, and steps a race of one racer
(`tests/flow/launch_kit.gd::race_at`) at 60 and 120 ticks/s and at 12 and 18 m/s. Its output, shortened:

```
PROBE_COURSE id=metro_phase03 fork_s=200.0 merge_s=440.0 branch_length_m=240.0 standing_m=1.8 apex_m=1.5 jump_envelope_m=3.3
PROBE_PLAN main_lanes=[2, 3, 4] samples=961 max_dx_m=0.0 max_dz_m=0.0
PROBE_GAP branch surface above the main surface by less than standing 1.8 m: main_s=204.25 to 215.00 m, 425.00 to 435.75 m
PROBE_GAP branch surface above the main surface by less than a jump 3.3 m: main_s=204.25 to 435.75 m
PROBE_PROXY id=74 kind=blocks s=217.5..218.5 lateral=4.4 top_m=3.0 branch_surface_above_m=2.16 reaches_through_m=0.84 asks_for_a_jump=false
PROBE_PROXY id=92 kind=low s=271.8..272.2 lateral=0.0 top_m=0.6 branch_surface_above_m=3.2 reaches_through_m=0.0 asks_for_a_jump=true
PROBE_PROXY id=122 kind=gap s=383.5..388.5 lateral=0.0 top_m=0.0 branch_surface_above_m=3.2 reaches_through_m=0.0 asks_for_a_jump=true
PROBE_OPPORTUNITY id=3024 lanes=[4] approach_s=205.5 clearance_s=218.5 branch_surface_below_standing_height_at=205.50 to 215.00 m
PROBE_RAMP rate=60 speed=12.0 routes=[0] highest_lane=3 presses=2 ticks_with_the_ramp_surface_inside_the_body=56 from_s=204.20 to_s=215.20 hits=0 falls=0
PROBE_CLIMB rate=60 speed=12.0 routes=[0] lanes=[3] height_above_its_surface_max_m=0.0 ticks_with_the_deck_inside_the_body=56 from_s=424.80 to_s=435.80 hits=0 falls=0
PROBE_JUMP rate=60 speed=12.0 barricade_id=92 s=271.8..272.2 lane=2 feet_max_m=1.5 head_max_m=3.3 deck_surface_m=3.2 ticks_with_the_head_above_the_deck_surface=9 from_s=271.40 to_s=273.00 hits=0 falls=0
```

The other three blocks (60/18, 120/12, 120/18) read the same with 37 to 112 ticks (file
`overlap_probe_output.txt`).

## 5. Issue 1, major: `branch-deck-intersects-main-lanes`
**What the data says.** The elevated branch lies exactly over the main lanes 2 to 4 (`PROBE_PLAN`), by the
builder's design: `tests/track_generation/segment_table.gd:45-47` ("a full blocker of 3.0 m stands under their
decks"), guide section 4 ("on a deck 3.2 m above the main route (a 3.0 m blocker stands under it)"),
`test_phase03_course.gd:87`. The main route keeps all five lanes behind a fork and before a merge, and the
simulation keeps routes apart, so nothing stops a main-route racer where the two surfaces meet:
1. **U06, the ramp** (`u06_viaduct_split.tres:92-103`): from 204 to 215.2 m a main-route racer in the lanes 2
   to 4 runs with the ramp surface of the branch inside its body (`PROBE_RAMP`: 38 to 112 ticks, no hit).
2. **U06, the lane-4 blocker of the row `B...B` at 218 m**: 3.0 m tall under a ramp surface of 2.16 to
   2.32 m, so 0.7 to 0.84 m of it stand out of the ramp in lane 2 of the branch, where it is no hazard of the
   branch; its perfect dodge 3024 is approached inside the ramp. The guide's sentence is false there.
3. **R04, the climb** (`r04_drop_and_roll.tres:66-86`): all five main lanes climb to the deck height while
   the deck lies over the lanes 2 to 4; from 424.8 to 435.9 m a main-route racer in those lanes passes
   through the deck (`PROBE_CLIMB`: 37 to 112 ticks, no input, no hit). This is the safe baseline route.
4. **Under the deck**: a baseline jump puts the head at 3.3 m, above the deck surface at 3.2 m
   (`PROBE_JUMP`); the main rows at 272 m (low barricade, lane 2) and 386 m (gap, lane 2) ask for that jump.
5. **F01** (by arithmetic; the course holds no curve): the same pattern for about 7.6 m (lane 1) and 12.5 m
   (lane 0) behind the fork at 544 m and before the merge at 620 m, where the shortcut ramp leaves and joins
   in the open main lanes 0 and 1.

**Why it is a defect of this task and not an open item of another.** KI-074 and TD-057 item 12 leave the
centreline shapes of routes to task `03-route-visuals-camera`. That task draws "from data" and its scope
holds neither `resources/maps/**` nor `scripts/track_generation/**` nor `scripts/race/**`; with a straight
main route between a fork and a merge 240 m apart and a branch of 240 m no shape can move the branch off the
main lanes. Drawn as authored, a racer clips through a ramp and a deck, or the ramp is a fake platform:
03 ("Routes diverge and rejoin visibly without invisible walls or camera clipping") and 09 tier A ("no
invisible holes, fake platforms on playable routes"). The builder treated the vertical layout as a constraint
of this task (the 3.0 m blocker under the 3.2 m deck) and checked that one case. No rule of guide section 9
and no check covers it, and KI-077 does not list it. Tasks `03-traversal-validation` and `03-route-runs` pin
this course (checker reports, recorded scripts, comparison times) before task 8 draws it, so the repair is
cheapest now and changes the fingerprint only once.

**Expected.** No open lane of a route lies under or inside the surface of another route with less room than
the jump envelope (apex + standing height, plus the slab), no proxy of one route reaches through the surface
of another, and the rule is written in the guide and held by a check with a negative fixture.

**Fix hypothesis** (the repair worker chooses; all inside the scope of the task): close the lanes of the
lower route with solid authored proxies (a wall shape under `resources/maps/shapes/`, spanning the stretch)
wherever the other surface is nearer than the envelope, or re-lay the ramp of U06 and the climb of R04 so
that no open lane lies under them; move the lane-4 blocker of U06 and its opportunity out of the ramp;
raise `DECK_M` above 1.5 + 1.8 m plus a slab, or keep jump hazards out of the lanes under a deck (the drop
height, its windows and the stepped drop test follow `DECK_M`); treat the two ends of the F01 shortcut the
same way; add the rule to guide section 9 and a check (`CourseAssembly.problems` or a suite of
`tests/track_generation/`) with a negative fixture; write the files from the table, re-pin the fingerprint
and the positions in the same change, update guide sections 4 and 8, TD-060 and KI-077. `overlap_probe.gd`
can serve as the before/after measure.

## 6. Minor issues
- `assembler-ignores-registry-problems`: `TrackAssembler.assemble` (`track_assembler.gd:70-88`) asks the
  layout, each template, each pair of neighbours and the course, never `SegmentRegistry.problems()`; a
  registry file with a duplicate id or an unknown neighbour assembles (`find` returns the first,
  `segment_registry.gd:31-36`). Expected: the assembly lists the problems of the registry among its own.
- `unused-timing-probe-left-in-tests`: `tests/race/setup_cost.gd` and `setup_cost.gd.uid`, an unused timing
  probe that the builder lists for deletion; delete it with the repair.

## 7. Notes that are no issues
- The room of the default run under 60 s is about 1.0 to 1.3 s on this machine (58733, 58961 here; KI-066
  says so). A repair that adds a check should record `run_msec` again.
- At 18 m/s the safe-option run into the lane-4 blocker of U06 starts at 199.5 m, before the fork; on the
  one-route view that is a run of the main route, on the course a racer in lane 4 there takes the branch.
- Not judged here, by the plan: reachability (I1 to I7, task `03-traversal-validation`), whole runs (task
  `03-route-runs`), anything drawn (task `03-route-visuals-camera`), feel (KI-007).
