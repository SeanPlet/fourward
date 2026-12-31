# Track segment guide

_Written by task `03-segment-templates` on 2026-12-31 (Phase 03; MASTER 16; 03 "Segment data and assembly";
`docs/plans/PHASE_03.md` section 4.6; decision TD-060 in `docs/TECHNICAL_PLAN.md`; interfaces in
`docs/ARCHITECTURE.md` section 4.29). It describes what exists: the data model of a segment template, the eight
authored templates, the registry, the assembler with its id scheme, the fixed Phase 03 course and the rules for
authors. The seeded generator, the manifest, the validation by simulation and the seed sweep of 03 are Phase 04
and are not described here._

## 1. What a segment template is

Metro Madness is assembled from **segment templates** (03: 28 of them, four districts). A template is one
`TrackSegmentDefinition`: a `Resource` file that holds a stretch of the course as data: lanes, heights, hazard
rows, gates, forks and merges, rails, skill opportunities, recovery anchors, and the data that the presentation
needs to place it in the world. A course is an **ordered list of template ids**; `TrackAssembler` turns the list
into the `RaceCourse` that a race runs on. Nothing in a race knows segments: the assembler runs once, before the
race, and the race gets a course like the hand-authored greybox course of Phase 01.

| What | Where |
|---|---|
| Classes (layer S: no node, no clock, no random call, no file access) | `scripts/track_generation/` (nine scripts) |
| The eight templates | `resources/maps/segments/*.tres` |
| The registry (names the eight files) | `resources/maps/segments/registry.tres` |
| The standing major blocker (shape key "M") | `resources/maps/shapes/major_blocker.tres` |
| The fixed Phase 03 course (a `SegmentCourseLayout`) | `resources/maps/phase03_course.tres` |
| The authoring table and the tool that writes the files from it | `tests/track_generation/segment_table.gd`, `write_segments.gd` |
| Tests | `tests/track_generation/` (four suites), `tests/architecture/` |

Phase 03 has **no scene per segment**: `scene_path` is empty and the greybox will be drawn from this data by task
`03-route-visuals-camera`. Until then the Phase 03 course exists as data and in tests; the application still
plays the greybox course.

## 2. The data fields of a template (`TrackSegmentDefinition`)

Everything in a template is **local**: positions are metres along one of its tracks, heights are metres above the
entrance of its main track, ids are local ids (section 7). The third column names the field of 03 "Segment data
and assembly" that the property stands for.

| Property | Type | Field of 03, and what it holds |
|---|---|---|
| `id` | `StringName` | "ID": the id of 03 (`&"S01"`), unique in a registry |
| `title` | `String` | The name of 03 ("Start platform") |
| `district` | `StringName` | "district": `&"station"`, `&"railway"`, `&"rooftop"`, `&"finale"` |
| `scene_path` | `String` | "scene": a path that only the presentation loads. Empty in Phase 03. A `String`, because layer S may not name `PackedScene` |
| `entrance_transform`, `exit_transform` | `Transform3D` | "entrance/exit transforms": the frame of the entrance in the local space, and of the exit of the main track. Presentation data; the exit must be the end of the centreline |
| `centerline_s`, `centerline_heading_deg` | packed floats | The shape of the main track: knots along it and the heading at each, in degrees to the right of the entrance, linear between the knots and constant beyond them. Empty: straight. Presentation data: a curve changes nothing in a race |
| `length_m` | `float` | "length": the length of the main track |
| `stage_range` | `Vector2i` | "logical stage range": `(0, number of gates inside the segment)` |
| `finish_gate` | `bool` | True if the last gate of the segment is the finish gate: the segment ends a course |
| `start_lanes` | packed ints | The start lane of each of the four slots; a segment that holds them starts a course |
| `tracks` | `Array[SegmentTrack]` | "lane indices", "branch IDs", "checkpoint gates", "hazard slots": the pieces of the routes (section 3). Track 0 is the main route |
| `connectors` | `Array[RouteConnector]` | "branch exit/rejoin compatibility": forks, merges and drops between the tracks; `from_route` and `to_route` are track indices |
| `previews` | `Array[BranchPreview]` | The branch preview of each fork: where its marker stands and the reaction time that it must leave (section 3.3) |
| `collision_bounds` | `AABB` | "collision bounds": a box in the local space that holds every track with 3 m of headroom. Presentation data |
| `allowed_next` | `Array[StringName]` | "allowed neighbours": the ids of the templates that may follow |
| `difficulty` | `int` | "difficulty": 1 to 5 |
| `traversal_seconds` | `float` | "traversal time estimate": the time on the main track at the base speed (12 m/s) |
| `anchors` | `Array[RecoveryAnchor]` | "recovery anchors": `route_id` is the track index |
| `opportunities` | `Array[SkillOpportunity]` | "skill opportunity IDs and timings": the perfect dodges and slides, on track 0 (KI-073), with local ids and local proxy ids |
| `launches` | `Array[LaunchOpportunity]` | The marked launches and drops with their trick, landing id and landing surface, on track 0 (KI-073) |
| `rails`, `rail_transfers` | `Array[GrindRail]`, `Array[RailTransfer]` | The rails (`route_id` is the track index) and the transfers between them |
| `max_supported_speed_mps` | `float` | "max supported speed": 18.0, the speed cap of 01 |
| `validation_version`, `validated_speeds_mps`, `validated_tick_rates` | `int`, packed | "validation metadata": the version of the checks that the template passed (1), and the speeds (12, 18 m/s) and tick rates (60, 120) of that check |

Not built: "pickup slots" (pickups are Phase 06; the task that builds them adds the field).

Functions that an author or a tool uses: `problems(lane_width_m)` (every reason why no course can be assembled
from the template; empty when one can), `preview_problems(speed, lane_change_seconds)` (rule I4, section 3.3),
`entrance_ports()` and `exit_ports()` (section 6.2), `local_ids()`, `centerline_transform(s)` and
`derived_bounds(lane_width_m)` (what `exit_transform` and `collision_bounds` must agree with).

## 3. Tracks, connectors and previews

### 3.1 Tracks (`SegmentTrack`)

A template holds one track per **piece of a route**. Track 0 is the piece of the main route: five lanes, the lane
grid, `lane_offset` 0, entering at 0 m of height. Every other track is the piece of a **branch**.

| Property | What it holds |
|---|---|
| `branch` | `&"main"` for track 0, else the branch id (`&"elevated"`, `&"shortcut"`). The tracks of one branch id in consecutive segments are one route of the course |
| `lane_count`, `lane_offset` | The lanes of the piece (2 to 5), and the lane of the main lane grid that its lane 0 lies in: together the "lane indices" of its entrance and exit. The elevated branch has three lanes at offset 2: the grid lanes 2, 3 and 4 |
| `length_m` | The length of the piece |
| `enters`, `leaves` | `enters`: the piece comes in from the segment before (else it starts at a fork of this segment). `leaves`: it goes on into the segment after (else it ends at a merge or a drop of this segment) |
| `elevation_s`, `elevation_m` | Knots of the height of the surface above the entrance of the main track: linear between the knots, level beyond them. Empty: level at 0 m. This is simulation data (drops, levels) |
| `row_s`, `row_cells` | The hazard rows: a position and one character per lane, a shape key of the layout or `.` for a free lane |
| `gate_s` | One entry per gate of the segment: the position of the gate on this track, or `SegmentTrack.NO_GATE` (-1) if the track is not active at that gate |

The shape keys of the Phase 03 layout: `L` low barricade (jump), `O` overhead sign (slide), `B` full blocker
(change lane), `G` gap (jump, or a fall), `M` the standing major blocker.

### 3.2 Connectors (`RouteConnector` of `scripts/movement`)

A **fork** sends the racers of a lane range of one track on to another track that starts there; a **merge** ends
a branch track level on the main route; a **drop** ends it above. In a template `from_route` and `to_route` are
track indices and the positions are local to those tracks. A fork leads to a track listed after its own, a merge
or a drop to a track listed before; a track that does not enter the segment has exactly one fork into it, a
track that does not leave it exactly one merge or drop out of it; and a lane map may not move a lane sideways in
the lane grid (lane 2 of the main route continues as lane 0 of a track at offset 2). A connector marked
`technical` is a route transition with its own id and reward (TD-058): the fork of U06.

### 3.3 Branch previews (`BranchPreview`), rule I4

Every fork has one preview: `connector` (the index of the fork), `marker_s` (where the marker stands on the track
that the fork leaves) and `min_reaction_seconds` (plan value 1.0 s; never below 0.5 s; TD-060 item 7). The rule,
checked at the speed cap of 18 m/s with the lane change time of 0.16 s:

```
commit point = fork position - speed x lane change time            (2.88 m before the fork at 18 m/s)
(commit point - marker_s) / speed >= min_reaction_seconds + lane changes needed x lane change time
```

"Lane changes needed" is the most that a racer in any lane needs to reach the lanes of either route of the fork:
three for both forks of the Phase 03 course (from lane 4 to lane 1, or from lane 0 to lane 3), so 1.48 s are
needed. U06 gives 2.062 s (marker 10 m, fork 50 m), F01 1.618 s (marker 2 m, fork 34 m). The simulation does not
read a preview; the presentation will draw the marker.

## 4. The eight templates

In the district order of 03. Lengths are those of the main track; "elevated" is the branch of three lanes at grid
lanes 2 to 4 on a deck 3.2 m above the main route (a 3.0 m blocker stands under it). Rows are written as position
and cells, lane 0 first. Every template lists the one that may follow it; F02 lists none.

| Id | Name, district | Length | Difficulty | Role in Phase 03 (plan section 4.6) |
|---|---|---:|---:|---|
| S01 | Start platform, station | 60 m | 1 | Five lanes, the start grid, two warm-up rows |
| U05 | S-curve, railway | 90 m | 2 | Curved centreline; a Powerstep sequence beside a safe line; gate 0 |
| U06 | Viaduct split, railway | 80 m | 3 | The fork with its preview, through a technical connector on to the elevated branch |
| R02 | Rail entry, rooftop | 90 m | 3 | Elevated: a rail entered by a jump, with a normal path beside it. Main: ordinary rows |
| R03 | Rail transfer, rooftop | 90 m | 4 | Two rails and the one transfer between them; gate 1 on both routes |
| R04 | Drop and roll, rooftop | 100 m | 4 | The merge, the standing major hazard, the marked drop with its perfect landing |
| F01 | Skyline fork, finale | 120 m | 4 | The risky two-lane shortcut beside the safe route, and its rejoin; gate 2 on both routes |
| F02 | Finish straight, finale | 70 m | 2 | The last boost opportunities and the finish gate |

**S01 Start platform** (`s01_start_platform.tres`). Start lanes of the slots 0 to 3: lanes 2, 1, 3, 0. Rows: 28 m
`..L..` (a jump), 46 m `.O.O.` (two slides). Anchor: 8 m, lane 2. Two skill opportunities (the slides).

**U05 S-curve** (`u05_s_curve.tres`). The centreline turns 24 degrees to the right and back (knots at 15, 45 and
75 m: 0, 24, 0 degrees), which moves the track about 12.4 m to the right. Rows 18 m apart: 24 m `B.B..`, 42 m
`.B.B.`, 60 m `B.B..`: a racer in lane 1 or 2 changes lane at every row (the Powerstep sequence 2 to 1, 1 to 2,
2 to 1, or its mirror), and lane 4 stays free through all three: the safe line. Gate 0 at 78 m. Anchors: 6 m and
68 m, lane 4. Six skill opportunities (a dodge of every blocker).

**U06 Viaduct split** (`u06_viaduct_split.tres`). Main rows: 24 m `.O.O.`, 68 m `B...B`. The preview marker
stands at 10 m. At 50 m the **technical fork** takes the grid lanes 2, 3 and 4 on to the elevated branch (track
1: 30 m, starts at the fork, climbs from 0 m at 4 m to 3.2 m at 24 m); the lanes 0 and 1 stay on the main route.
The route transition has the local id 871. Anchors: main 4 m lane 0 and 56 m lane 1; elevated 3 m lane 1. Four
skill opportunities.

**R02 Rail entry** (`r02_rail_entry.tres`). Main rows: 20 m `.B.B.`, 42 m `O.L.O`, 64 m `B...B`. Elevated (90 m,
level on the deck): the rail 801 runs 0.8 m above lane 1 from 20 to 70 m, with its entry volume around 22 m: a
jump in lane 1 lands on it. The rows of the branch, 38 m `L.O` and 60 m `O.L`, leave lane 1 free: the normal
path jumps and slides in the lanes beside the rail. Anchors: main 6 m lane 2; elevated 8 m lane 1. Six skill
opportunities (main).

**R03 Rail transfer** (`r03_rail_transfer.tres`). Main rows: 22 m `O.B.O`, 66 m `..G..` (a gap). Elevated (90 m,
deck): rail 801 above lane 0 from 12 to 52 m (entry around 14 m), rail 802 above lane 1 from 30 to 80 m (entry
around 32 m), and the **one transfer** 851 from 801 to 802 at 36 m (01: "Begin with two rails and one
transition"). Rows of the branch: 24 m `..L`, 62 m `L.O`. **Gate 1 at 45 m on both tracks**: the gate inside the
elevated branch, under the rails. Anchors: main 6 m lane 1 and 56 m lane 2; elevated 6 m and 54 m, lane 2. Three
skill opportunities (main).

**R04 Drop and roll** (`r04_drop_and_roll.tres`). The main route climbs from 0 m at 6 m to the deck height of
3.2 m at 26 m. The elevated branch (track 1, 30 m, ends inside the segment) **merges level at 30 m** into the
grid lanes 2 to 4. On the terrace, at 46 m, the row `..M..`: the **standing major blocker** in lane 2 (a hit is a
major hit and the racer stands up in the lane beside it: KI-050). The **marked drop**: from 68 to 84 m the
surface falls back to 0 m while a launch ramp over the lanes 1 to 3 rises by the same 3.2 m, so those lanes are a
level deck that ends 3.2 m above the surface; a racer runs off its lip with a hop of 1.0 m/s, has its trick
window in the air (local id 901) and its perfect landing (902) on the landing surface from 84 to 98 m; reward
group 900. The lanes 0 and 4 follow the slope: the baseline path. Anchors: main 4 m and 36 m, lane 0; elevated
4 m lane 1. One skill opportunity (the dodge of the major blocker).

**F01 Skyline fork** (`f01_skyline_fork.tres`). Main rows: 16 m `..L..`, 50 m `.B.B.`, 80 m `O.L.O`, 96 m
`B...B`; gate 2 at 70 m. The preview marker stands at 2 m. At 34 m the **plain fork** takes the lanes 0 and 1 on
to the shortcut (track 1, `&"shortcut"`, two lanes, 64 m, starts at the fork and ends at the merge), which climbs
to 3.2 m (2 to 14 m), holds two blockers 9 m apart and a gap (20 m `B.`, 29 m `.B`, 42 m `G.`), descends (50 to
62 m) and **merges at 110 m** of the main track. Its gate 2 is at 24 m. Between fork and merge the main route
swings out and back over 76 m (heading knots at 34, 53, 72, 91 and 110 m: 0, about 57.2, 0, about -57.2 and 0
degrees), and the shortcut is the chord of that detour: 64 m against 76 m, one second at the base speed, paid
for with two lanes and three tight rows. Anchors: main 6 m lane 2 and 60 m lane 0; shortcut 4 m and 34 m, lane
0. Six skill opportunities (main).

**F02 Finish straight** (`f02_finish_straight.tres`). Rows: 14 m `.O.O.`, 32 m `B.B.B`. The **finish gate** at
50 m, then 20 m of run-out. Anchor: 4 m, lane 2. Five skill opportunities.

The skill opportunities of a template are derived by the authoring table, not typed: a slide under every overhead
sign and a dodge of every blocker that has a free lane beside it in its row (the rules of
`tests/flow/opportunity_author.gd`), on track 0 only.

## 5. The registry (`SegmentRegistry`)

`resources/maps/segments/registry.tres` lists the eight template files in the district order. A caller loads that
one file and hands the registry to the assembler; the simulation layer loads nothing itself.

- `add(definition)` returns the reason of a refusal, or an empty text: a registry holds every id once
  ("duplicate id: the registry already holds the segment 'S01'").
- `find(id)`, `has_id(id)`, `ids()`.
- `problems(lane_width_m)`: an empty entry, an id that stands twice ("duplicate id"), a neighbour in
  `allowed_next` that the registry does not hold ("unknown neighbour: the segment 'S01' allows 'X99', which the
  registry does not hold"), and the problems of every template.

## 6. From a list to a course

### 6.1 The layout (`SegmentCourseLayout`)

What a course needs beside its segments: `course_id`, the ordered `segment_ids`, `lane_width_m` (2.2),
`countdown_seconds` (3.0), `time_limit_seconds` (110.0), and `shape_keys` with `shapes` (the proxy shape of each
character of the hazard rows). Phase 04 replaces the fixed list by the list of a seeded manifest; the rest stays.

### 6.2 Neighbours

A **port** (`SegmentPort`) is one route at the entrance or the exit of a template: its branch id, lane count, lane
offset and height relative to the main route on the same side. `B` may follow `A` only if
`TrackAssembler.neighbour_problems(A, B)` is empty. Each refusal carries its name:

| Reason | When |
|---|---|
| `neighbour not allowed` | `A.allowed_next` does not hold the id of `B` |
| `route mismatch` | A route leaves `A` and does not enter `B`, or enters `B` and does not leave `A` |
| `lane count mismatch` | The route leaves with another number of lanes than it enters with |
| `lane index mismatch` | The route leaves from other lanes of the lane grid than it enters at (`lane_offset`) |
| `height mismatch` | The route leaves at another height above the main route than it enters at |

A segment with start lanes can follow nothing, and nothing can follow a segment with the finish gate.

### 6.3 The assembler (`TrackAssembler`)

`TrackAssembler.assemble(layout, registry)` returns a `CourseAssembly`:

- The main tracks follow each other on **route 0**. A branch track that starts at a fork opens a **new route** of
  the course; the tracks of the same branch in the following segments continue that route until a merge or a
  drop ends it. The main route may climb inside a segment: the assembler carries the height from segment to
  segment.
- Gate g of a segment ends the stage `first_stage + g` of the course, on every track that gives a position for
  it. The gates before the last are checkpoints; the last gate of the last segment is the finish gate.
- `course` is the `RaceCourse` (null if the segments could not be joined at all). `problems` lists every reason
  why no race can run on it: those of the layout, of each template, of each pair of neighbours, and
  `RaceCourse.problems()` of the result. `is_valid()` is true when there is a course without a problem.
- `placements` holds one `SegmentPlacement` per segment: its position in the list, the route and the start of
  each of its tracks (`course_s(track, local_s)`), its first stage, its entrance transform in the world of the
  course, and `proxy_id(track, row, lane)`.
- `previews` and `centerline_s` / `centerline_heading_deg` are the previews and the centreline of route 0 in the
  coordinates of the course: presentation data that a `RaceCourse` does not hold.
- `to_bytes()` writes every value of the assembly in a fixed order and `fingerprint()` hashes it: **equal lists
  give equal bytes**. The fingerprint of the Phase 03 course is pinned in
  `tests/track_generation/test_course_assembly.gd`.

### 6.4 One template alone

03: "Every template independently playable". `TrackAssembler.assemble_alone(id, layout, registry)` wraps a
template with two generated segments (`SegmentPlacement.generated` is true for them):

- a **lead-in** `LEAD_IN` of 80 m with the start lanes, unless the template holds them itself (S01). For every
  branch that the template is entered by (the elevated branch of R02, R03 and R04) it holds a plain fork at 50 m
  with its marker at 8 m, on to a piece that climbs to the height of the entrance and holds an anchor;
- a **finish** `FINISH` of 60 m with the finish gate at 45 m, unless the template holds the gate itself (F02).
  Every branch that leaves the template (U06, R02, R03) gets a piece that descends, holds an anchor and merges
  at 30 m.

The course id is `alone_<id in lower case>`. Alone, a template stands at position 1 (S01 at position 0), which
decides its ids (section 7).

## 7. The id scheme

- **Local ids.** Inside a template every id is a number from 1 to 999, unique in the template, in one name space
  for skill opportunities, the trick (the ramp id) and the landing of a launch, rails, rail transfers and route
  transitions. Reward groups are local numbers from 1 to 999 too. `problems()` refuses an id outside the range
  or one that stands twice.
- **Ids of a course.** `TrackAssembler.course_id_of(position, local_id) = (position + 1) * 1000 + local_id`,
  where `position` is the index of the segment in the list. The id of anything in a course is decided by the
  position of its segment and its local id alone: a change inside one segment moves no id of another segment,
  and a template that stands twice in a list gets two sets of ids.
- **Proxy ids** are those of `RaceCourse`: `route * 100000 + (row of the route + 1) * 10 + lane`. A skill
  opportunity names its proxies by the rows of track 0 of its template (`(row + 1) * 10 + lane`), and the
  assembler rewrites them to the rows of the course.
- **The convention of the authored templates** (of the authoring table, not a rule of the class): a hazard
  opportunity has the local proxy id of its hazard as its id and its group (below 800); rails are 801 and 802; a
  rail transfer is 851; a route transition is 871; a drop has the group 900, the trick 901 and the landing 902.

Examples from the Phase 03 course (R02 is at position 3, R03 at 4, R04 at 5):

| Thing | Local id | Id in the course |
|---|---:|---:|
| The slide under the sign of S01, row 1, lane 1 | 21 | 1021 |
| The dodge of the blocker of U05, row 0, lane 0 | 10 | 2010 |
| The route transition of the fork of U06 | 871 | 3871 |
| The rail of R02 | 801 | 4801 |
| The rails and the transfer of R03 | 801, 802, 851 | 5801, 5802, 5851 |
| The drop of R04: group, trick, landing | 900, 901, 902 | 6900, 6901, 6902 |
| The rail of R02 alone (position 1) | 801 | 2801 |

## 8. The Phase 03 course

`resources/maps/phase03_course.tres`: course id `metro_phase03`, the list S01, U05, U06, R02, R03, R04, F01, F02.
Assembled: 700 m of main route, the finish gate at 680 m (**56.7 s at 12 m/s**; the plan asks for 45 to 75 s),
three routes, four stages, 48 proxies in 26 rows, four connectors, three rails and one transfer, one marked drop,
20 recovery anchors, 33 skill opportunities.

| Position | Segment | Main route | Other route |
|---:|---|---|---|
| 0 | S01 | 0 to 60 m | |
| 1 | U05 | 60 to 150 m; gate 0 at 138 m | |
| 2 | U06 | 150 to 230 m; marker at 160 m, fork at 200 m | route 1 (elevated) 0 to 30 m |
| 3 | R02 | 230 to 320 m | route 1, 30 to 120 m; rail 4801 from 50 to 100 m |
| 4 | R03 | 320 to 410 m; gate 1 at 365 m | route 1, 120 to 210 m; gate 1 at 165 m; rails 5801 (132 to 172 m) and 5802 (150 to 200 m), transfer 5851 at 156 m |
| 5 | R04 | 410 to 510 m; merge at 440 m; major blocker at 456 m, lane 2; drop deck 478 to 494 m, landing to 508 m | route 1, 210 to 240 m (its end) |
| 6 | F01 | 510 to 630 m; marker at 512 m, fork at 544 m; gate 2 at 580 m; merge at 620 m | route 2 (shortcut) 0 to 64 m; gate 2 at 24 m |
| 7 | F02 | 630 to 700 m; finish gate at 680 m | |

| Route | Lanes | Length | Gates by stage | Anchors |
|---|---:|---:|---|---:|
| 0 main | 5 | 700 m | 138, 365, 580, 680 (finish) | 13 |
| 1 elevated | 3 (grid lanes 2 to 4), 3.2 m above the main route | 240 m, from 200 m to 440 m of the main route | none, 165, none, none | 5 |
| 2 shortcut | 2 (grid lanes 0 and 1) | 64 m, from 544 m to 620 m of the main route (76 m) | none, none, 24, none | 2 |

Every stage boundary has a gate on every route that is active there: the elevated branch is active at the second
boundary only and has its gate inside R03; the shortcut is active at the third. The skill opportunities are 12
slides and 21 dodges, all on the main route (KI-073); with the trick and the landing of the drop, three rails, one
transfer and one route transition the course holds 40 ids that can pay a reward.

## 9. Authoring rules

Checked by `TrackSegmentDefinition.problems` (a template that breaks one cannot be assembled):

1. An id and a district. Track 0 is the main route, and only track 0: `&"main"`, `lane_offset` 0, entering at 0 m,
   entering and leaving the segment. `length_m` is its length.
2. Every branch id has one track. A track has 2 to 5 lanes, is at least 2 m long, has one height per elevation
   knot and one cell row per row position; rows lie inside the track.
3. `stage_range` is `(0, gates)`. Every track has one `gate_s` entry per gate (a position inside the track, each
   beyond the one before, or `NO_GATE`); the main track gives a position for every gate.
4. Connectors join two tracks of the segment with a lane map that fits both lane counts and moves no lane
   sideways in the lane grid. A fork leads to a later track, a merge or a drop to an earlier one. A track that
   does not enter has exactly one fork into it; a track that does not leave has exactly one merge or drop out.
5. Every fork has exactly one preview, and a preview names a fork.
6. Anchors and rails lie on a track of the segment; skill opportunities and launches lie on track 0 (KI-073).
7. Local ids and reward groups are 1 to 999; no local id stands twice.
8. `exit_transform` is the end of the centreline of the main track; `collision_bounds` encloses
   `derived_bounds(lane_width)`; the centreline knots lie on the main track in rising order.
9. `difficulty` is 1 to 5; `traversal_seconds` and `max_supported_speed_mps` are positive; a validated speed is not
   above the supported speed; no neighbour stands twice in `allowed_next`.

Rules of the course that an author keeps from the start. Where a rule names its check, a course that breaks it
is refused (`RaceCourse.problems` of the assembled course: the rules of TD-034, TD-057 and TD-058) or fails a
suite of section 11; a rule marked *convention* is what the authored set does and no check enforces yet:

10. **A free lane in every row**, and **room between rows**: from the end of the reach of one row to the start of
    the next at least two lane changes at the speed cap and the length of the racer
    (`2 x 0.16 s x 18 m/s + 0.6 m = 6.36 m`). Check: `test_segment_safe_options.gd`. The authored rows are 9 m
    apart or more.
11. **Around a connector**: no proxy, anchor or gate within 1 m of an end of a connector (`RaceCourse.problems`).
    *Convention:* the first row of a branch lies at least 18 m beyond its fork, one second at the speed cap, so
    that a racer which has just arrived can react.
12. **Anchors**: every route has one (`RaceCourse.problems`; *convention:* every track has one near its start),
    clear of every proxy, not on a launch ramp and before the finish gate; and before every gap, in the direction
    of travel, an anchor with no proxy between the two, so that a racer which falls is put back in front of the
    gap and meets nothing before it (`RaceCourse.problems`).
13. **A gate on every active route** at every stage boundary (`RaceCourse.problems`; rule 3 makes the author
    decide it per track), and a connector never leads into another stage.
14. **Rails**: no solid proxy reaches into the clearance of 1.8 m above a rail, two rails do not overlap in one
    lane, and a rail does not cross a launch ramp (`RaceCourse.problems`); a transfer lies where both of its
    rails run. *Convention:* the lane of a rail is free in every row along it, the entry volume lies 2 m beyond
    the start of the rail where a baseline jump reaches it, and the lanes beside the rail are a normal path (03:
    "All mandatory access points have baseline alternative"). Whether an entry is reachable is rule I5 of the
    plan, checked from task `03-traversal-validation` on.
15. **A marked drop** is a launch from a level deck with its landing surface on the same route (TD-060 item 6):
    no proxy on the ramp or the landing surface, and a reward group that no hazard opportunity has
    (`RaceCourse.problems`). *Convention:* the lanes beside the deck follow the slope and are the baseline path.
    A merge joins surfaces of one height; a change of height at a join needs a drop connector.
16. **A fork's preview** holds rule I4 at 18 m/s (section 3.3): move the marker towards the entrance, or the fork
    away from it, until `preview_problems(18.0, 0.16)` is empty.
17. **Neighbours**: the exit ports equal the entrance ports of every template in `allowed_next` (section 6.2).
18. **Safe options**: every proxy of every route has a safe option for the plain pilot at 12 and 18 m/s and at 60
    and 120 ticks per second, in the template alone and in the course (`test_segment_safe_options.gd`). The
    reachability checker of task `03-traversal-validation` replaces this check with the rules I1 to I7 of the
    plan.

## 10. Changing or adding a template

The `.tres` files are written from one table; do not edit them by hand.

1. Edit `tests/track_generation/segment_table.gd` (one function per template; a new template also needs its
   entry in `FILES` and in `allowed_next` of its neighbour).
2. Write the files: `tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd`. The tool
   saves the templates, the registry, the major blocker and the layout, loads them back, assembles the course and
   every template alone, and prints `SEGMENTS_COURSE`, one `SEGMENTS_PLACED` per segment, one `SEGMENTS_ALONE` per
   template and `SEGMENTS_SUMMARY segments=8 failures=0`.
3. Run `tools/dev/run_tests -- --filter=track_generation`. `test_segment_registry.gd` compares every file with
   the table; `test_course_assembly.gd` pins the fingerprint and several ids, and `test_phase03_course.gd` the
   positions of section 8: a deliberate change of the course changes those pins in the same commit.
4. Update sections 4 and 8 of this guide.

## 11. Tests

| Suite | What it proves |
|---|---|
| `tests/track_generation/test_segment_registry.gd` | The eight files load with the ids, names and districts of 03 and the roles of plan section 4.6; the files equal the authoring table; the registry refuses a duplicate id and names an unknown neighbour; six broken templates name their problem |
| `tests/track_generation/test_course_assembly.gd` | The course is assembled without a problem; a repeat gives equal bytes and the pinned fingerprint, for the course and for each template alone; ids come from the segment position and the local id; every neighbour mismatch is refused by name (negative fixtures); lists that are no course are refused; rule I4 holds and a short preview is refused; each template alone is wrapped by its lead-in and finish |
| `tests/track_generation/test_segment_safe_options.gd` | Every proxy of every route of the course and of each template alone has a safe option at 12 and 18 m/s, at 60 and 120 ticks per second, and every lane of the drop deck takes off and lands; every row leaves a lane free with room for two lane changes at the cap |
| `tests/track_generation/test_phase03_course.gd` | Every element of the course as data (section 8), and three stepped checks at both rates: the crash into the major blocker of R04 with the sideways placement (KI-050), the marked drop with its trick and perfect landing at 12 and 18 m/s, and a run through the fork, the gate of the elevated branch and the merge |
| `tests/architecture/` | `scripts/track_generation` is scanned as layer S (R1, R2), stands after `scripts/race` in the order of R12 (with a fixture tree), and every public declaration of its nine classes is in `docs/ARCHITECTURE.md` section 4.29 |

## 12. What is open

Listed in `docs/KNOWN_ISSUES.md` as KI-077 (segments), KI-050 (the placement is not yet captured in a rendered
race), KI-073 (skill opportunities and launches on route 0 only) and KI-074 (a branch has no shape of its own in
the world yet):

- Nothing draws a template yet and the application does not play the Phase 03 course: task
  `03-route-visuals-camera`. The curves, the previews and the bounds are data that no picture has shown.
- The safe-option check is not the reachability checker: rules I1 to I7 of the plan are task
  `03-traversal-validation`, which may change rows or anchors of a template that it finds too tight.
- No recorded script runs the course from start to finish yet (task `03-route-runs`); the stepped tests place a
  racer before the element that they test.
- No test of this task grinds a rail of the course or pays its route transition: the three rails, the transfer
  and the technical fork are checked as data (`RaceCourse.problems` and the data tests), and their rules are
  proven on the fixture courses of task `03-rail-grinding`. Their reachability on this course is rule I5, task
  `03-traversal-validation`.
- `difficulty`, `traversal_seconds`, `min_reaction_seconds` (1.0 s), the lengths and the rows are plan values that
  no person has played (KI-007).
- The `DROP` connector is used by no template (TD-060 item 6).
- The generator, the manifest, the seed sweep, the fallback course and the other 20 templates of 03: Phase 04.
