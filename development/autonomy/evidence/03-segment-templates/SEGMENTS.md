# Segments: the eight templates and the Phase 03 course as built (task 03-segment-templates)

What the data files hold and which test proves each acceptance criterion. The numbers of sections 1 to 3 are
those of the authoring table `tests/track_generation/segment_table.gd`; the data files are written from it and
`tests/track_generation/test_segment_registry.gd` compares every file with it in every run. The commands and
their outputs are in `COMMANDS.md` (the runs of session 6 in its section 5). The guide for authors is
`docs/TRACK_SEGMENT_GUIDE.md`; the decision is TD-060.

## 1. The writer tool, run in session 6 (2026-12-31)

`tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` -> exit 0. It writes the eight
templates, the registry, the major blocker and the layout, loads them back, assembles the course and each
template alone. Output as printed:

```
SEGMENTS_COURSE id=metro_phase03 length_m=700.0 finish_s=680.0 checkpoints=[138.0, 365.0, 580.0] routes=3 proxies=48 connectors=4 rails=3 transfers=1 anchors=20 opportunities=33 launches=1 fingerprint=093c39b7f605f596
SEGMENTS_PLACED position=0 id=S01 routes=[0] start_s=[0.0] first_stage=0 origin=(0.0, 0.0, 0.0)
SEGMENTS_PLACED position=1 id=U05 routes=[0] start_s=[60.0] first_stage=0 origin=(0.0, 0.0, -60.0)
SEGMENTS_PLACED position=2 id=U06 routes=[0, 1] start_s=[150.0, 0.0] first_stage=1 origin=(12.3837, 0.0, -148.2607)
SEGMENTS_PLACED position=3 id=R02 routes=[0, 1] start_s=[230.0, 30.0] first_stage=1 origin=(12.3837, 0.0, -228.2607)
SEGMENTS_PLACED position=4 id=R03 routes=[0, 1] start_s=[320.0, 120.0] first_stage=1 origin=(12.3837, 0.0, -318.2607)
SEGMENTS_PLACED position=5 id=R04 routes=[0, 1] start_s=[410.0, 210.0] first_stage=2 origin=(12.3837, 0.0, -408.2607)
SEGMENTS_PLACED position=6 id=F01 routes=[0, 2] start_s=[510.0, 0.0] first_stage=2 origin=(12.3837, 0.0, -508.2607)
SEGMENTS_PLACED position=7 id=F02 routes=[0] start_s=[630.0] first_stage=3 origin=(12.3837, 0.0, -616.2607)
SEGMENTS_ALONE id=S01 course=alone_s01 finish_s=105.0 routes=1 proxies=3 fingerprint=0a4acb13c31f63d6
SEGMENTS_ALONE id=U05 course=alone_u05 finish_s=215.0 routes=1 proxies=6 fingerprint=424beb4ed70a86ea
SEGMENTS_ALONE id=U06 course=alone_u06 finish_s=205.0 routes=2 proxies=4 fingerprint=7c725a8ca6d50ac8
SEGMENTS_ALONE id=R02 course=alone_r02 finish_s=215.0 routes=2 proxies=11 fingerprint=7506dca29190c930
SEGMENTS_ALONE id=R03 course=alone_r03 finish_s=215.0 routes=2 proxies=7 fingerprint=5eea717c8877b11d
SEGMENTS_ALONE id=R04 course=alone_r04 finish_s=225.0 routes=2 proxies=1 fingerprint=6028b436e588a5ff
SEGMENTS_ALONE id=F01 course=alone_f01 finish_s=245.0 routes=2 proxies=11 fingerprint=64b465e79b8adce9
SEGMENTS_ALONE id=F02 course=alone_f02 finish_s=130.0 routes=1 proxies=5 fingerprint=6fc005d862f38bd4
SEGMENTS_SUMMARY segments=8 failures=0 registry=res://resources/maps/segments/registry.tres layout=res://resources/maps/phase03_course.tres
```

Every line equals the run of session 3 (`COMMANDS.md` section 2.1): the same table gives the same files and the
same fingerprints. The fingerprint of the course, `093c39b7f605f596`, is the one that
`tests/track_generation/test_course_assembly.gd` pins.

## 2. The eight templates

Files under `resources/maps/segments/`. Lengths in metres along a track; rows as position and cells, lane 0
first (`L` low barricade, `O` overhead sign, `B` full blocker, `G` gap, `M` standing major blocker, `.` free).
"Elevated" is the branch `elevated`: three lanes at the grid lanes 2 to 4, on a deck 3.2 m above the main route.
Anchors as (track, position, lane). Every template has `max_supported_speed_mps` 18, `validation_version` 1,
validated speeds 12 and 18 m/s and validated tick rates 60 and 120.

| Id | File | District | Main | Diff. | Time at 12 m/s | Next | Gates | Skill opp. |
|---|---|---|---:|---:|---:|---|---|---:|
| S01 | `s01_start_platform.tres` | station | 60 | 1 | 5.00 s | U05 | none | 2 |
| U05 | `u05_s_curve.tres` | railway | 90 | 2 | 7.50 s | U06 | gate at 78 | 6 |
| U06 | `u06_viaduct_split.tres` | railway | 80 | 3 | 6.67 s | R02 | none | 4 |
| R02 | `r02_rail_entry.tres` | rooftop | 90 | 3 | 7.50 s | R03 | none | 6 |
| R03 | `r03_rail_transfer.tres` | rooftop | 90 | 4 | 7.50 s | R04 | gate at 45 (main) and 45 (elevated) | 3 |
| R04 | `r04_drop_and_roll.tres` | rooftop | 100 | 4 | 8.33 s | F01 | none | 1 |
| F01 | `f01_skyline_fork.tres` | finale | 120 | 4 | 10.00 s | F02 | gate at 70 (main) and 24 (shortcut) | 6 |
| F02 | `f02_finish_straight.tres` | finale | 70 | 2 | 5.83 s | none | finish gate at 50 | 5 |

| Id | Tracks | Rows | Connectors, previews | Rails, launches (local ids) | Anchors |
|---|---|---|---|---|---|
| S01 | main 5 lanes; start lanes 2, 1, 3, 0 | 28 `..L..`, 46 `.O.O.` | none | none | (0, 8, 2) |
| U05 | main; centreline knots 15, 45, 75 m: 0, 24, 0 degrees | 24 `B.B..`, 42 `.B.B.`, 60 `B.B..` (lane 4 free in all three) | none | none | (0, 6, 4), (0, 68, 4) |
| U06 | main; elevated 30 m, starts at the fork, climbs 0 to 3.2 m between 4 and 24 m | main 24 `.O.O.`, 68 `B...B` | technical FORK main lanes 2, 3, 4 at 50 m to elevated lanes 0, 1, 2; preview marker at 10 m | route transition 871 | (0, 4, 0), (0, 56, 1), (1, 3, 1) |
| R02 | main; elevated 90 m on the deck | main 20 `.B.B.`, 42 `O.L.O`, 64 `B...B`; elevated 38 `L.O`, 60 `O.L` | none | rail 801: elevated lane 1, 20 to 70 m, entry at 22 m, 0.8 m high | (0, 6, 2), (1, 8, 1) |
| R03 | main; elevated 90 m on the deck | main 22 `O.B.O`, 66 `..G..`; elevated 24 `..L`, 62 `L.O` | none | rail 801: elevated lane 0, 12 to 52 m, entry at 14 m; rail 802: lane 1, 30 to 80 m, entry at 32 m; transfer 851 from 801 to 802 at 36 m | (0, 6, 1), (0, 56, 2), (1, 6, 2), (1, 54, 2) |
| R04 | main, height knots 6, 26, 68, 84 m: 0, 3.2, 3.2, 0 m; elevated 30 m on the deck, ends at the merge | main 46 `..M..` | MERGE elevated lanes 0, 1, 2 at 30 m to main lanes 2, 3, 4 at 30 m | launch: ramp (trick) 901 over the lanes 1 to 3 from 68 to the lip at 84 m, lip 3.2 m, launch speed 1.0 m/s; landing 902 on the lanes 1 to 3 from 84 to 98 m; reward group 900 | (0, 4, 0), (0, 36, 0), (1, 4, 1) |
| F01 | main, centreline knots 34, 53, 72, 91, 110 m: 0, 57.2, 0, -57.2, 0 degrees (rounded); shortcut 2 lanes at the grid lanes 0 and 1, 64 m, height knots 2, 14, 50, 62 m: 0, 3.2, 3.2, 0 m | main 16 `..L..`, 50 `.B.B.`, 80 `O.L.O`, 96 `B...B`; shortcut 20 `B.`, 29 `.B`, 42 `G.` | FORK main lanes 0, 1 at 34 m to the shortcut; MERGE shortcut at 64 m to main at 110 m; preview marker at 2 m | none | (0, 6, 2), (0, 60, 0), (1, 4, 0), (1, 34, 0) |
| F02 | main | 14 `.O.O.`, 32 `B.B.B` | none | none | (0, 4, 2) |

Counts: 48 proxies in 26 rows (S01 3, U05 6, U06 4, R02 11, R03 7, R04 1, F01 11, F02 5), 20 anchors, 33 skill
opportunities (12 slides and 21 dodges, all on track 0: KI-073), three rails, one rail transfer, one technical
connector, one marked drop.

## 3. The Phase 03 course (`resources/maps/phase03_course.tres`, course id `metro_phase03`)

| Route | Lanes | Length | Where | Gates by stage | Anchors |
|---|---:|---:|---|---|---:|
| 0 main | 5 | 700 m | finish gate at 680 m: 56.7 s at 12 m/s | 138, 365, 580, 680 | 13 |
| 1 elevated | 3 | 240 m | from the fork at 200 m to the merge at 440 m of route 0 | none, 165, none, none | 5 |
| 2 shortcut | 2 | 64 m | from the fork at 544 m to the merge at 620 m of route 0 (76 m of main route) | none, none, 24, none | 2 |

Connectors of the course, in order: 0 the technical FORK 0 to 1 at 200 m (lanes 2, 3, 4 to 0, 1, 2; preview
marker at 160 m); 1 the MERGE 1 to 0 at 240 m of route 1 and 440 m of route 0; 2 the FORK 0 to 2 at 544 m (lanes 0
and 1; preview marker at 512 m); 3 the MERGE 2 to 0 at 64 m of route 2 and 620 m of route 0.

Ids (`(position + 1) * 1000 + local id`): route transition 3871; rail of R02 4801 (route 1, 50 to 100 m); rails of
R03 5801 (132 to 172 m) and 5802 (150 to 200 m), transfer 5851 at 156 m; drop of R04: group 6900, trick 6901,
landing 6902 (deck 478 to 494 m, landing surface 494 to 508 m of route 0). The standing major blocker: lane 2 at
456 m of route 0 (KI-050). Branch previews at 18 m/s with a lane change of 0.16 s: U06 2.062 s and F01 1.618 s
from the marker to the commit point, 1.48 s needed (`min_reaction_seconds` 1.0 s and three lane changes).

## 4. Acceptance criteria and their proof

Results of the runs of session 6 (`COMMANDS.md` section 5).

| Criterion | Proof | Result |
|---|---|---|
| Eight definition files with the 03 ids and the roles of plan 4.6 load; the registry refuses duplicate ids and unknown neighbours | `tests/track_generation/test_segment_registry.gd` (9 tests: ids, names, districts, roles per district, files against the table, the registry of the data, duplicate id, unknown neighbour, six broken templates) | pass |
| The assembler builds the course deterministically; stable ids; no problem; a neighbour mismatch is refused with a named reason | `tests/track_generation/test_course_assembly.gd` (8 tests: equal bytes and the pinned fingerprint on a repeat, for the course and each template alone; ids from position and local id; "lane count mismatch", "lane index mismatch", "height mismatch", "route mismatch", "neighbour not allowed" on negative fixtures) | pass |
| Each template alone and the course pass the safe-option check of every proxy on every route at 12 and 18 m/s and at 60 and 120 ticks per second | `tests/track_generation/test_segment_safe_options.gd` (5 tests: 48 proxy runs and 3 drop runs per speed and rate, for the course and for the eight templates alone; a free lane and room for two lane changes in all 26 rows) | pass |
| The course holds every element of the description | `tests/track_generation/test_phase03_course.gd` (12 tests: main route 56.7 s; the fork of U06 with its preview and the technical connector; the 3-lane elevated branch with the rail of R02, the two rails and the one transfer of R03; the marked drop with perfect landing and the merge of R04; the 2-lane shortcut of F01, shorter and with its rejoin; the curve of U05 as presentation data; gates on every active route with one inside the elevated branch; anchors on every route; the standing major hazard with a major hit and a sideways placement; stable ids of the skill opportunities; and three stepped runs) | pass |
| `scripts/track_generation` is scanned by the architecture suite; the guide exists; import and the default run exit 0 with `failed=0`; `run_msec` under 60 s | `tests/architecture/` (33 tests; `SIMULATION_ORDER`, the nine known scripts, the fixture tree `track_layer`, the nine blocks of ARCHITECTURE section 4.29); `docs/TRACK_SEGMENT_GUIDE.md`; `COMMANDS.md` section 5 | pass; the run times are in `COMMANDS.md` section 5 |

## 5. What these tests do not show

- No picture: nothing draws a template, a curve, a rail or a preview marker yet, and the application does not
  play this course (task `03-route-visuals-camera`). KI-050 therefore has its hit and placement in a stepped
  test, not yet in a capture.
- No whole run of the course by a recorded script (task `03-route-runs`); the stepped checks place a racer in
  front of the element that they test.
- No grind and no route transition on this course: the rails, the transfer and the technical fork are checked as
  data here and by rule on the fixture courses of task `03-rail-grinding`. Reachability (rules I1 to I7 of the
  plan) is task `03-traversal-validation`.
- The safe-option check drives the plain recording pilot; it is not a search over the reachable set.
