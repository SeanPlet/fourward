# Track segment guide

_Written by task `03-segment-templates` on 2026-12-31 (Phase 03; MASTER 16; 03 "Segment data and assembly";
`docs/plans/PHASE_03.md` section 4.6; decision TD-060 in `docs/TECHNICAL_PLAN.md`; interfaces in
`docs/ARCHITECTURE.md` section 4.29). It describes what exists: the data model of a segment template, the eight
authored templates, the registry, the assembler with its id scheme, the fixed Phase 03 course and the rules for
authors. The seeded generator, the manifest, the validation by simulation and the seed sweep of 03 are Phase 04
and are not described here._

_Updated by repair task `03-segment-templates-fix1-1` on 2026-12-31 (review REV-03-segment-templates). The first
layout laid the elevated branch over the lanes that it forked from: its ramp rose through open lanes of the main
route and its deck hung 3.2 m above them, within reach of a jump. Now the routes part and join on one level
surface and differ in height only where they lie beside each other: U06, R04 and the shortcut of F01 changed
(sections 4 and 8), a branch track can move across the lane grid (`lane_shift`, section 3.1), the course holds the
knots of its centrelines (section 6.5), and rule 19 of section 9 with its check `RouteClearance` keeps the room
between routes. A registry with a problem of its own no longer yields a course (section 5)._

_Updated by task `03-route-runs` on 2027-01-01 (TD-062; gate criterion G1 of `docs/plans/PHASE_03.md` section
4.1): section 13 records the recorded runs of the whole course and KI-079. No template, row, rail or connector was
changed, so the course, its fingerprint and the pins of the traversal suites are those of task
`03-traversal-validation`._

## 1. What a segment template is

Metro Madness is assembled from **segment templates** (03: 28 of them, four districts). A template is one
`TrackSegmentDefinition`: a `Resource` file that holds a stretch of the course as data: lanes, heights, hazard
rows, gates, forks and merges, rails, skill opportunities, recovery anchors, and the data that the presentation
needs to place it in the world. A course is an **ordered list of template ids**; `TrackAssembler` turns the list
into the `RaceCourse` that a race runs on. Nothing in a race knows segments: the assembler runs once, before the
race, and the race gets a course like the hand-authored greybox course of Phase 01.

| What | Where |
|---|---|
| Classes (layer S: no node, no clock, no random call, no file access) | `scripts/track_generation/` (ten scripts) |
| The eight templates | `resources/maps/segments/*.tres` |
| The registry (names the eight files) | `resources/maps/segments/registry.tres` |
| The standing major blocker (shape key "M") | `resources/maps/shapes/major_blocker.tres` |
| The fixed Phase 03 course (a `SegmentCourseLayout`) | `resources/maps/phase03_course.tres` |
| The authoring table and the tool that writes the files from it | `tests/track_generation/segment_table.gd`, `write_segments.gd` |
| Tests | `tests/track_generation/` (five suites), `tests/architecture/` |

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
| `centerline_s`, `centerline_heading_deg` | packed floats | The shape of the main track seen from above: knots along it and the heading at each, in degrees to the right of the entrance, linear between the knots and constant beyond them. Empty: straight. Presentation data: a curve changes nothing in a race. A branch track has knots of its own (section 3.1) |
| `length_m` | `float` | "length": the length of the main track |
| `stage_range` | `Vector2i` | "logical stage range": `(0, number of gates inside the segment)` |
| `finish_gate` | `bool` | True if the last gate of the segment is the finish gate: the segment ends a course |
| `start_lanes` | packed ints | The start lane of each of the four slots; a segment that holds them starts a course |
| `tracks` | `Array[SegmentTrack]` | "lane indices", "branch IDs", "checkpoint gates", "hazard slots": the pieces of the routes (section 3). Track 0 is the main route |
| `connectors` | `Array[RouteConnector]` | "branch exit/rejoin compatibility": forks, merges and drops between the tracks; `from_route` and `to_route` are track indices |
| `previews` | `Array[BranchPreview]` | The branch preview of each fork: where its marker stands and the reaction time that it must leave (section 3.3) |
| `collision_bounds` | `AABB` | "collision bounds": a box in the local space that holds every track along its own centreline, with 3 m of headroom. Presentation data |
| `allowed_next` | `Array[StringName]` | "allowed neighbours": the ids of the templates that may follow |
| `difficulty` | `int` | "difficulty": 1 to 5 |
| `traversal_seconds` | `float` | "traversal time estimate": the time on the main track at the base speed (12 m/s) |
| `anchors` | `Array[RecoveryAnchor]` | "recovery anchors": `route_id` is the track index |
| `opportunities` | `Array[SkillOpportunity]` | "skill opportunity IDs and timings": the perfect dodges and slides, on track 0 (KI-073), with local ids and local proxy ids |
| `launches` | `Array[LaunchOpportunity]` | The marked launches and drops with their trick, landing id and landing surface, on track 0 (KI-073) |
| `rails`, `rail_transfers` | `Array[GrindRail]`, `Array[RailTransfer]` | The rails (`route_id` is the track index) and the transfers between them |
| `max_supported_speed_mps` | `float` | "max supported speed": 18.0, the speed cap of 01 |
| `validation_version`, `validated_speeds_mps`, `validated_tick_rates` | `int`, packed | "validation metadata": the version of the checks that the template passed (2: rules I1 to I7 and C1 to C7 of section 10, task `03-traversal-validation`; 1 was the safe-option check of task `03-segment-templates`), and the speeds (12, 18 m/s) and tick rates (60, 120) of those checks |

Not built: "pickup slots" (pickups are Phase 06; the task that builds them adds the field).

Functions that an author or a tool uses: `problems(lane_width_m)` (every reason why no course can be assembled
from the template; empty when one can), `preview_problems(speed, lane_change_seconds)` (rule I4, section 3.3),
`entrance_ports()` and `exit_ports()` (section 6.2), `local_ids()`, `centerline_transform(s)` and
`derived_bounds(lane_width_m)` (what `exit_transform` and `collision_bounds` must agree with), and
`track_plan(index, s, lane_width_m)` (where the centreline of a track is seen from above: metres to the right of
the centre of the entrance, metres along its direction, and the heading).

## 3. Tracks, connectors and previews

### 3.1 Tracks (`SegmentTrack`)

A template holds one track per **piece of a route**. Track 0 is the piece of the main route: five lanes, the lane
grid, `lane_offset` 0, entering at 0 m of height. Every other track is the piece of a **branch**.

| Property | What it holds |
|---|---|
| `branch` | `&"main"` for track 0, else the branch id (`&"elevated"`, `&"shortcut"`). The tracks of one branch id in consecutive segments are one route of the course |
| `lane_count`, `lane_offset` | The lanes of the piece (2 to 5), and the lane of the main lane grid that its lane 0 lies in **where the piece starts**: together the "lane indices" of its entrance. The lane grid goes on beyond the five lanes of the main route: the deck of the elevated branch has three lanes at offset 5, the grid lanes 5, 6 and 7, beside lane 4 of the main route |
| `lane_shift` | The lanes that the piece moves across the lane grid between its start and its end, positive to the right: its exit lies at `lane_offset + lane_shift`. 0 for a piece that keeps its lanes. The branch of U06 starts in the grid lanes 2 to 4 (offset 2) and ends in 5 to 7 (`lane_shift` 3); it runs straight on, and it is the main route, and with it the lane grid, that swings three lanes to the left |
| `centerline_s`, `centerline_heading_deg` | The shape of a **branch** piece seen from above: knots along it and the heading at each, in degrees to the right of the entrance of the segment, linear between the knots, constant beyond them. Empty: the piece runs straight on, in the direction of the entrance or of the track that it leaves at its fork. The main track leaves them empty: its knots are those of the definition (section 2). Presentation data. Together with the knots of the main track they must make the move of `lane_shift` (rule 8) |
| `length_m` | The length of the piece |
| `enters`, `leaves` | `enters`: the piece comes in from the segment before (else it starts at a fork of this segment). `leaves`: it goes on into the segment after (else it ends at a merge or a drop of this segment) |
| `elevation_s`, `elevation_m` | Knots of the height of the surface above the entrance of the main track: linear between the knots, level beyond them. Empty: level at 0 m. This is simulation data (drops, levels) |
| `row_s`, `row_cells` | The hazard rows: a position and one character per lane, a shape key of the layout or `.` for a free lane |
| `gate_s` | One entry per gate of the segment: the position of the gate on this track, or `SegmentTrack.NO_GATE` (-1) if the track is not active at that gate |

The shape keys of the Phase 03 layout: `L` low barricade (jump), `O` overhead sign (slide), `B` full blocker
(change lane), `G` gap (jump, or a fall), `M` the standing major blocker.

**A swing** is how a route moves sideways: two arcs of equal length, the first turning out to a peak heading and
the second back. `SegmentTrack.swing_heading_rad(across_m, half_length_m)` gives the peak heading for a move of
`across_m` metres over two arcs of `half_length_m` each, and `swing_forward_m(heading_rad, half_length_m)` the
metres that such a swing travels forward, which is less than its length. The authored swings move three lanes
(6.6 m) over two arcs of 13 m: a peak of about 29.75 degrees, and 24.85 m forward for 26 m of route. A straight
piece beside a swing is therefore 1.15 m shorter than the swinging one (rule 19 of section 9 says why routes
swing apart at all).

### 3.2 Connectors (`RouteConnector` of `scripts/movement`)

A **fork** sends the racers of a lane range of one track on to another track that starts there; a **merge** ends
a branch track level on the main route; a **drop** ends it above. In a template `from_route` and `to_route` are
track indices and the positions are local to those tracks. A fork leads to a track listed after its own, a merge
or a drop to a track listed before; a track that does not enter the segment has exactly one fork into it, a
track that does not leave it exactly one merge or drop out of it; and a lane map may not move a lane sideways in
the lane grid (lane 2 of the main route continues as lane 0 of a track at offset 2; a merge or a drop counts
from the end of its track, `lane_offset + lane_shift`). A connector marked `technical` is a route transition
with its own id and reward (TD-058): the fork of U06.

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
needed. U06 gives 1.618 s (marker 8 m, fork 40 m) and so does F01 (marker 2 m, fork 34 m): 29.12 m at 18 m/s.
The simulation does not read a preview; the presentation will draw the marker.

## 4. The eight templates

In the district order of 03. Lengths are those of the main track; "elevated" is the branch of three lanes on a
deck 3.2 m above the level of the main route. The deck lies **beside** the main route, in the grid lanes 5 to 7,
and nowhere over it: 3.2 m is less than the room of 3.6 m that a route needs above its surface (rule 19 of section
9), so no lane of the main route runs under the deck and no hazard stands under it. The two routes share ground
only where they part (behind the fork of U06) and where they join (before the merge of R04), and there they are
one level surface. Rows are written as position and cells, lane 0 first. Every template lists the one that may
follow it; F02 lists none.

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
stands at 8 m. At 40 m the **technical fork** takes the grid lanes 2, 3 and 4 on to the elevated branch; the
lanes 0 and 1 stay on the main route. Behind the fork the **main route swings three lanes to the left** on the
level (heading knots at 40, 53 and 66 m: 0, about -29.75 and 0 degrees), and the branch (track 1: three lanes,
`lane_offset` 2, `lane_shift` 3, 38.85 m, starts at the fork) runs straight on. For the first 23.75 m of the
branch the two routes are one level surface, which the main route leaves lane by lane; from there on the branch
lies beside the main route, in the grid lanes 5 to 7, and only there does it climb: from 0 m at 26 m to the deck
height of 3.2 m at 38 m. The second row of the main route stands behind the swing, clear of the shared ground.
The route transition has the local id 871. Anchors: main 4 m lane 0 and 56 m lane 1; elevated 3 m lane 1. Four
skill opportunities.

**R02 Rail entry** (`r02_rail_entry.tres`). Main rows: 20 m `.B.B.`, 42 m `O.L.O`, 64 m `B...B`. Elevated (90 m,
level on the deck, `lane_offset` 5: beside the main route): the rail 801 runs 0.8 m above lane 1 from 20 to 70 m,
with its entry volume around 22 m: a
jump in lane 1 lands on it. The rows of the branch, 38 m `L.O` and 60 m `O.L`, leave lane 1 free: the normal
path jumps and slides in the lanes beside the rail. Anchors: main 6 m lane 2; elevated 8 m lane 1. Six skill
opportunities (main).

**R03 Rail transfer** (`r03_rail_transfer.tres`). Main rows: 22 m `O.B.O`, 66 m `..G..` (a gap). Elevated (90 m,
deck, `lane_offset` 5): rail 801 above lane 0 from 12 to 52 m (entry around 14 m), rail 802 above lane 1 from 30
to 80 m (entry around 32 m), and the **one transfer** 851 from 801 to 802 at 36 m (01: "Begin with two rails and
one transition"). Rows of the branch: 24 m `..L`, 62 m `L.O`. **Gate 1 at 45 m on both tracks**: the gate inside
the elevated branch, under the rails. Anchors: main 6 m lane 1 and 56 m lane 2; elevated 6 m and 54 m, lane 2.
Three skill opportunities (main).

**R04 Drop and roll** (`r04_drop_and_roll.tres`). The main route climbs from 0 m at 4 m to the deck height of
3.2 m at 16 m, beside the branch, and then **swings three lanes to the right** on that level (heading knots at
18, 31 and 44 m: 0, about 29.75 and 0 degrees), on to the lanes of the branch. The elevated branch (track 1:
`lane_offset` 5, `lane_shift` -3, 42.85 m, level on the deck, ends inside the segment) runs straight on and
**merges level at 44 m** into the grid lanes 2 to 4; over its last 23.9 m the two routes are one level surface.
On the terrace, at 60 m, the row `..M..`: the **standing major blocker** in lane 2 (a hit is a major hit and the
racer stands up in the lane beside it: KI-050). The **marked drop**: from 68 to 84 m the
surface falls back to 0 m while a launch ramp over the lanes 1 to 3 rises by the same 3.2 m, so those lanes are a
level deck that ends 3.2 m above the surface; a racer runs off its lip with a hop of 1.0 m/s, has its trick
window in the air (local id 901) and its perfect landing (902) on the landing surface from 84 to 98 m; reward
group 900. The lanes 0 and 4 follow the slope: the baseline path. Anchors: main 4 m and 50 m, lane 0; elevated
4 m lane 1. One skill opportunity (the dodge of the major blocker).

**F01 Skyline fork** (`f01_skyline_fork.tres`). Main rows: 16 m `..L..`, 50 m `.B.B.`, 80 m `O.L.O`, 96 m
`B...B`; gate 2 at 70 m. The preview marker stands at 2 m. At 34 m the **plain fork** takes the lanes 0 and 1 on
to the shortcut (track 1, `&"shortcut"`, two lanes, 64 m, starts at the fork and ends at the merge), which runs
straight on, **on the level of the main route**, holds two blockers 9 m apart and a gap (20 m `B.`, 29 m `.B`,
42 m `G.`) and **merges at 110 m** of the main track. Its gate 2 is at 24 m. Between fork and merge the main
route swings out to the right and back over 76 m (heading knots at 34, 53, 72, 91 and 110 m: 0, about 57.2, 0,
about -57.2 and 0 degrees), and the shortcut is the chord of that detour: 64 m against 76 m, one second at the
base speed, paid for with two lanes and three tight rows. The two routes are one level surface for the first and
the last 13.75 m of the shortcut (11.5 m of the main route behind the fork and before the merge); every row of
both routes stands outside that ground. Anchors: main 6 m lane 2 and 60 m lane 0; shortcut 4 m and 34 m, lane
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
- `entry_problems()`: the reasons of `problems` that lie in the registry itself and in no template (the empty
  entry, the id that stands twice, the unknown neighbour). **A registry with one of them yields no course:**
  `TrackAssembler.assemble` and `assemble_alone` list them as "registry: ..." among the problems of every
  assembly, whichever templates the list names, because `find` hands out the first of two templates with one id
  without a word. The problems of a template are named once, with the template (section 6.3).

## 6. From a list to a course

### 6.1 The layout (`SegmentCourseLayout`)

What a course needs beside its segments: `course_id`, the ordered `segment_ids`, `lane_width_m` (2.2),
`countdown_seconds` (3.0), `time_limit_seconds` (110.0), `shape_keys` with `shapes` (the proxy shape of each
character of the hazard rows), and `headroom_m` (3.6): the room that a route needs above its surface where
another route crosses over it, which is the apex of a jump (1.5 m), the standing height of a racer (1.8 m) and a
slab (0.3 m). It is a plan value of TD-060 that `tests/track_generation/test_route_clearance.gd` compares with the
movement tunables; section 6.5 says what reads it. Phase 04 replaces the fixed list by the list of a seeded
manifest; the rest stays.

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
  why no race can run on it: those of the layout, of the registry itself ("registry: ...", section 5), of each
  template of the list ("segment 'U06' at position 2: ..."), of each pair of neighbours, `RaceCourse.problems()`
  of the result and, for a course that this validation accepts, `RouteClearance.problems` of it (section 6.5);
  the last two are named "course: ...". `is_valid()` is true when there is a course without a problem.
- `placements` holds one `SegmentPlacement` per segment: its position in the list, the route and the start of
  each of its tracks (`course_s(track, local_s)`), its first stage, its entrance transform in the world of the
  course, and `proxy_id(track, row, lane)`.
- `previews` are the previews in the coordinates of the course: presentation data that a `RaceCourse` does not
  hold. The knots of the centrelines are data of the course itself (section 6.5).
- `to_bytes()` writes every value of the assembly in a fixed order and `fingerprint()` hashes it: **equal lists
  give equal bytes**. The fingerprint of the Phase 03 course is pinned in
  `tests/track_generation/test_course_assembly.gd`.

### 6.4 One template alone

03: "Every template independently playable". `TrackAssembler.assemble_alone(id, layout, registry)` wraps a
template with two generated segments (`SegmentPlacement.generated` is true for them):

- a **lead-in** `LEAD_IN` of 80 m with the start lanes, unless the template holds them itself (S01). For every
  branch that the template is entered by (the elevated branch of R02, R03 and R04) it holds a plain fork at 40 m
  with its marker at 8 m, out of the lanes 2 to 4 of the main route, on to a piece of 41.15 m that swings on the
  level to the lanes of the entrance (its first 26 m: three lanes to the right, into the grid lanes 5 to 7),
  climbs there to the height of the entrance (from 28 to 40 m) and holds an anchor at 3 m;
- a **finish** `FINISH` of 60 m with the finish gate at 45 m, unless the template holds the gate itself (F02).
  Every branch that leaves the template (U06, R02, R03) gets a piece of 41.15 m that descends beside the main
  route (from 2 to 14 m), swings on the level on to its lanes 2 to 4 (its last 26 m), holds an anchor at 3 m and
  merges at 40 m.

Here it is the generated branch piece that swings and the main route that runs straight: the other of the two
ways to keep rule 19 (the authored templates let the main route swing). The numbers are the constants `LEAD_*`,
`FINISH_*` and `WRAP_*` of `TrackAssembler`. The course id is `alone_<id in lower case>`. Alone, a template
stands at position 1 (S01 at position 0), which decides its ids (section 7).

### 6.5 The world mapping, and the room between routes (`RouteClearance`)

The assembler writes the shape of every route into the course: `RaceCourse.centerline_s` and
`centerline_heading_deg` are the knots of the heading of route 0, counted from the direction of the start, and
`CourseRoute.centerline_s` and `centerline_heading_deg` those of a branch, counted from the direction in which
the route that it leaves runs at its fork. A route without a turn keeps no knots. `RaceCourse.centerline_transform`
and `to_world` are the one mapping from track-local to world coordinates, and `RaceCourse.plan_at(route, s)` is
the same centreline seen from above in full precision: route 0 starts at the origin, a branch starts at its fork
so that every lane of the fork goes on where it was, and each follows its knots (`CourseRoute.plan_at`: every
stretch between two knots is an arc). All of it is presentation data (ARCHITECTURE R4): no step of the
simulation and no problem of `RaceCourse` reads a knot, and a course without knots is mapped exactly as before.

The simulation keeps the routes apart by their ids, so nothing in it stops a course whose routes lie in each
other in the world. `RouteClearance.problems(course, headroom_m)` reads the mapping and names such places; the
assembler asks it for every course that `RaceCourse.problems()` accepts. Its three rules are rule 19 of
section 9, and each of its reasons starts with the name of its rule:

| Reason | Example |
|---|---|
| `route closure:` | "route closure: connector 1 joins lanes that lie 1.00 m apart in the world: route 1 at 101.0 m and route 0 at 150.0 m" |
| `surface clearance:` | "surface clearance: route 1 from 5.0 m to 95.0 m lies on ground of route 0 with as little as 0.27 m between the two surfaces: they must be one surface or at least 3.6 m apart" |
| `proxy clearance:` | "proxy clearance: proxy 74 of route 0 stands on ground of route 1, at 10.5 m of it, inside its room: from its surface to 3.6 m above it" |

How it measures: every route is a strip, its lanes along its centreline, with a station every metre. Where two
strips of two routes overlap, the edges of each are looked up on the other and the heights of the two elevation
profiles are compared there; six points of the reach of every hazard are looked up the same way. It resolves
1 m along a route and 1 cm across it, and strips that touch edge to edge share no ground. What it does not
read is listed in section 12.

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
| 2 | U06 | 150 to 230 m; marker at 158 m, fork at 190 m; swings three lanes to the left from 190 to 216 m | route 1 (elevated) 0 to 38.85 m; climbs to the deck from 26 to 38 m |
| 3 | R02 | 230 to 320 m | route 1, 38.85 to 128.85 m; rail 4801 from 58.85 to 108.85 m |
| 4 | R03 | 320 to 410 m; gate 1 at 365 m | route 1, 128.85 to 218.85 m; gate 1 at 173.85 m; rails 5801 (140.85 to 180.85 m) and 5802 (158.85 to 208.85 m), transfer 5851 at 164.85 m |
| 5 | R04 | 410 to 510 m; climbs to the terrace from 414 to 426 m; swings three lanes to the right from 428 to 454 m; merge at 454 m; major blocker at 470 m, lane 2; drop deck 478 to 494 m, landing to 508 m | route 1, 218.85 to 261.69 m (its end) |
| 6 | F01 | 510 to 630 m; marker at 512 m, fork at 544 m; gate 2 at 580 m; merge at 620 m | route 2 (shortcut) 0 to 64 m; gate 2 at 24 m |
| 7 | F02 | 630 to 700 m; finish gate at 680 m | |

| Route | Lanes | Length | Gates by stage | Anchors |
|---|---:|---:|---|---:|
| 0 main | 5 | 700 m | 138, 365, 580, 680 (finish) | 13 |
| 1 elevated | 3; on its deck in the grid lanes 5 to 7, beside the main route and 3.2 m above its level | 261.69 m, from 190 m to 454 m of the main route (264 m) | none, 173.85, none, none | 5 |
| 2 shortcut | 2 (grid lanes 0 and 1 at the fork), on the level of the main route | 64 m, from 544 m to 620 m of the main route (76 m) | none, none, 24, none | 2 |

**Where two routes share ground** (measured through `RaceCourse.to_world` by the probe of the repair,
`development/autonomy/evidence/03-segment-templates-fix1-1/after_probe_output.txt`): the main route and the
elevated branch from 190 to 214.75 m and from 429.25 to 454 m of the main route (the first 23.75 m and the last
23.9 m of the branch), the main route and the shortcut from 544 to 555.5 m and from 608.5 to 620 m (the first and
the last 13.75 m of the shortcut). Everywhere there the two surfaces are one surface (the largest difference
found is 0.0 m), and none of the 48 proxies stands on ground of another route. The branch is 2.31 m shorter than
the 264 m of main route beside it: the two swings of the main route. Its progress is mapped piecewise through its
gate (`RouteGraph`), so its gate at 173.85 m is the progress 365 m of the main route.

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
   `derived_bounds(lane_width)`; the centreline knots lie on the main track in rising order, and those of a
   branch track on that track. Seen from above (`track_plan`), a branch track starts in the direction of the
   entrance, or of the track that it leaves at its fork, and ends in the direction and on the lanes of the exit
   (`lane_offset + lane_shift`), or where its merge or drop joins the other track: `lane_shift` and the knots of
   both tracks must agree to the millimetre ("track 1 does not end on where connector 0 joins track 0: its
   centreline ends 1.153 m from there" is the reason for a branch that is as long as the swing beside it).
9. `difficulty` is 1 to 5; `traversal_seconds` and `max_supported_speed_mps` are positive; a validated speed is not
   above the supported speed; no neighbour stands twice in `allowed_next`.

Rules of the course that an author keeps from the start. Where a rule names its check, a course that breaks it
is refused (`RaceCourse.problems` of the assembled course: the rules of TD-034, TD-057 and TD-058) or fails a
suite of section 12; a rule marked *convention* is what the authored set does and no check enforces yet:

10. **A free lane in every row**, and **room between rows**: from the end of the reach of one row to the start of
    the next at least two lane changes at the speed cap and the length of the racer
    (`2 x 0.16 s x 18 m/s + 0.6 m = 6.36 m`). Check: `test_segment_safe_options.gd`. That is the least: the
    checker of section 10 asks for the lateral bound beyond the line of a row and then the lane changes that the
    next row needs, so a row that needs a lane change out of the lane that the row before it leaves needs more
    (the F01 shortcut: `B.` and `.B` 9 m apart failed at 18 m/s; now 11 m). The authored rows are 11 m apart or
    more.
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
    A merge joins surfaces of one height; a change of height at a join needs a drop connector, and a branch that
    ends at a drop lies over ground of the route below, so rule 19 asks for the whole room between the two there
    (no template uses a drop connector yet).
16. **A fork's preview** holds rule I4 at 18 m/s (section 3.3): move the marker towards the entrance, or the fork
    away from it, until `preview_problems(18.0, 0.16)` is empty.
17. **Neighbours**: the exit ports equal the entrance ports of every template in `allowed_next` (section 6.2).
18. **Safe options**: every row of every route has a safe continuation with baseline movement from every state
    of the reachable set at 12 and 18 m/s and at 60 and 120 ticks per second, in the template alone and in the
    course: rules I1 to I7, section 10. The checker replaced the pilot runs of `test_segment_safe_options.gd`
    (task `03-traversal-validation`), which keeps the check of rule 10.
19. **Room between routes** (03: "Routes diverge and rejoin visibly without invisible walls or camera clipping";
    09 tier A: no "fake platforms on playable routes"). The simulation keeps routes apart by their ids, so it
    lets a racer of one route run through the ramp, the deck or a hazard of another; the world must not. Check:
    `RouteClearance.problems`, which the assembler asks for every course that can be raced, so a list that breaks
    the rule is no valid course ("course: surface clearance: ...", section 6.5); negative fixtures in
    `test_route_clearance.gd` and `test_course_assembly.gd`. Three parts:
    - **Surfaces.** Where two routes cover the same ground, their surfaces are **one surface** (equal heights,
      within 1 mm) or lie **at least `headroom_m` apart** (3.6 m: a jump of 1.5 m, a standing racer of 1.8 m and
      a slab of 0.3 m). A ramp between the two heights therefore never lies on ground of another route.
    - **Hazards.** No proxy of one route, solid or gap, stands on ground that another route covers, inside the
      room of that route: from its surface to `headroom_m` above it. On shared ground a hazard of one route
      would stand in the lanes of the other, whose racers it cannot hit.
    - **Connectors.** The lanes that a connector joins coincide in the world (within 1 cm), and the two routes
      run in one direction there (within 0.01 degree): a branch ends where its merge or drop says.

    How the authored set keeps it, and what an author does: routes **part and join on one level surface**, and
    a branch changes its height only where it lies **beside** every other route. Behind a fork one of the two
    routes swings away over the level ground (section 3.1: the main route in U06, the generated branch piece of
    a lead-in), and the climb starts only behind the last ground that the two share, with a little room (U06:
    shared to 23.75 m of the branch, climb from 26 m). Before a merge the same in reverse (R04: the main route
    climbs beside the branch, then swings on to it on the level of the terrace). Hazard rows stay off shared
    ground (*convention:* the first row of either route stands behind it). A deck lower than `headroom_m` (the
    3.2 m of the elevated branch) can never lie over a route; a bridge over one needs 3.6 m of room and ramps
    that rise beside it.

## 10. Validation: rules I1 to I7 and C1 to C7

Task `03-traversal-validation` validates the Phase 03 course and every template alone (section 6.4) at 60 and 120
ticks per second and at 12 and 18 m/s, 36 configurations, against `docs/plans/PHASE_03.md` sections 4.2 (C1 to
C7, gate criterion G2) and 4.3 (I1 to I7, G3). The definitions there bind; this section says how they are
checked. A template that breaks a rule is a defect of the template: it is fixed in the table (section 11) with a
test, never by a looser check. Found so far: the F01 shortcut, whose second blocker stood 9 m behind the first
and is now 11 m behind it (rule 10 below).

### 10.1 The reachability checker (`TraversalChecker`; rules I1, I2 and I6)

`scripts/track_generation/traversal_checker.gd`, layer S. It moves racers with `TraversalProbe`
(`traversal_probe.gd`): `MovementIntegrator.step_on_course` with the hazard field, the route network, the rail
field, the launch ramps and the grind state of the course, as `RaceSimulation` steps them, and the landing
penalty of a marked launch (x 0.85) as `LaunchJudge` applies it.

- **Rows and lines.** The proxies of a route grouped by row. The *contact* of a row is where the swept front of a
  racer can first touch it (reach start, less half a body and one tick at the cap); its *line* is where no part of
  the body is past its reach (reach end, plus half a body and one tick at the cap). Rail ends, launch lips, drops
  and the start grid (where its racers reach the base speed) are lines too.
- **The reachable set before a row**, from the last line of every path that leads to it (through connectors):
  free racers in every lane from the *lateral bound* beyond the line ((1 + queue cap) x lane-change ticks: a lane
  change and the one queued behind it); racers in the air from a jump or a buffered re-jump started before the
  line (the *vertical bound*: air time + jump buffer) and in a slide or a buffered re-slide (the *slide bound*);
  the states after an event, stepped through it in every lane; racers on a rail that spans the stretch; racers
  put back at every anchor after a fall, with their protection; before the grid line, the racers of the grid.
- **Plans** of baseline movement only (lane presses, JUMP, SLIDE; never two contradictory presses in a tick): a
  target lane and nothing, a jump or a slide, pressed from a position until it starts. A plan counts only if it
  clears the row at three sub-tick phases of its start (the conservative timing buffer at the speed cap of 03).
- **Paths.** Every proven start class leaves a safe path (start motion, rail, presses, end motion). Every path is
  replayed in `RaceSimulation` (`tests/track_generation/traversal_kit.gd`): no hit, no fall during its presses,
  and the end motion of the checker byte for byte.
- **Named reasons** in `problems`: `I1: route r row i at x m is unsolvable with baseline movement` (no plan even
  from free racers with all the room they want), `I1: ... has no safe continuation with baseline movement from
  <state>`, `I2: ... lies d m after <line>, less than the m m in which a lane change and the one queued behind
  it end`, `I2: ... lies too close to the start grid ...`, `I1: the states after <event> are not free before
  ...`, `I1: ... is reached from no line and not from the start grid`.

### 10.2 The rules that are not proven row by row (`TraversalRules`; I3 to I6)

`scripts/track_generation/traversal_rules.gd`, layer S, on the probe and the checker of the same configuration:

- **I3 widths.** Every window kept in seconds (perfect, trick, landing, route transition, rail transfer) is at
  least one tick (`SimulationConfig.seconds_to_ticks`); a window along the route holds that many ticks at its
  fastest speed (the stretch of a transfer at the cap of its rail; the entry volume of a rail one tick at the
  cap). `I3: the window of transfer %d is zero ticks wide`.
- **I3 perfect windows** (`tests/track_generation/test_traversal_windows.gd`): for every opportunity of a perfect
  dodge or slide and each lane of its hazard, the validator's window closes at the last safe initiation of the
  formula of `tests/flow/perfect_kit.gd`, opens after the approach trigger and where the whole reachable set is
  free (`TraversalChecker.free_from`), and the movement clears the hazard from its first and last tick and hits
  it one tick later; on the course a race pays the first and the last tick, pays nothing one tick early
  (`outside_window`, safe) and hits one tick late.
- **I3 route transitions** (same suite): on the course and on U06 alone, from every lane of the technical fork,
  a race pays the perfect route transition (20 FLOW) for a jump that takes off on the first tick of the window
  (window - 1 ticks before the tick of the crossing) and on its last, the tick of the crossing itself
  (`docs/FLOW_SYSTEM.md` section 20.6), pays nothing for a take-off one tick before it (`outside_window`) or
  for a crossing on the ground (`not_airborne`), and every one lands on the branch without a hit.
- **I4** is `CourseAssembly.preview_problems(18, 0.16)` (section 3.3).
- **I5.** From a free racer in the lane of each rail a baseline jump snaps on (`I5: the entry of rail %d at %.2f
  m is out of the reach of a baseline jump`); a lane press in the first and the last tick of a transfer window
  transfers before the other rail ends, one tick before or after it is missed (`I5: transfer %d needs a lane
  change faster than ...`); every rail end lands on a surface or falls into an I6 recovery; no solid proxy stands
  in the clearance of a rail; every technical connector leaves a route that goes on past it.
- **I6.** Every gap has an anchor of its route at or behind it that its stage may use; every anchor can be used
  in its stage (`I6: the anchor at ... of route r lies beyond the gate of stage k`). The checker adds the anchor
  starts: a racer put back there is not hit during its protection and has a safe continuation before the next
  row.

### 10.3 The checkpoint guards (C1 to C7)

The judge `tests/track_generation/gate_judge.gd` knows a course only as the numbers of its data: the gates of
every route, the connectors, the anchors and the route lengths. It computes the stage of every position and its
own mapped progress, observes every racer in every tick and counts every violation of C1 to C5 and C7 by rule.
`tests/track_generation/test_checkpoint_guards.gd` runs it over placed windows (`gate_windows.gd`): every gate
of every route, the same gate a stage behind, a gate of another route, every connector and the lanes beside each
fork, two racers into every merge in one tick, a hit on every route, a fall into every gap, every rail (a gate
under it, its end, the jump on to it, a hop, every transfer), and a seeded sample of random inputs (C6). The
data side of C2: a connector that joins two stages is refused by `RouteGraph` and `RaceCourse.problems`
(`connector %d leads into another stage`).

### 10.4 Negative fixtures (I7 and C2)

`tests/track_generation/test_traversal_fixtures.gd`, each a copy of a course with one value changed, at the four
configurations:

| Fixture | Refused by, with |
|---|---|
| S01 row 1 made `BBBBB` | the checker: `I1: route 0 row 1 at ... is unsolvable with baseline movement` |
| S01 rows `BB.BB` and `BBB.B` 3.2 m apart | the checker: `I2: route 0 row 1 at ... less than the ...` |
| The transfer window of R03 0.005 s | the rules: `I3: the window of transfer %d is zero ticks wide` |
| The rail of R02 at 2.5 m | the rules: `I5: the entry of rail %d ... is out of the reach of a baseline jump` |
| The second rail of R03 ends 0.5 m after the window | the rules: `I5: transfer %d needs a lane change faster than` |
| An anchor of F02 5 m beyond its finish gate | the course (`anchor %d must lie between the start and the finish gate`) and the rules (I6) |
| A preview marker 2 m before the fork (course, U06) | `BranchPreview`: `the preview is too short` |
| R02 with an elevated piece of two lanes after U06 | `TrackAssembler`: `lane count mismatch on the route 'elevated'` |
| The merge of the shortcut 10 m before the last gate | `RouteGraph` and the course: `connector %d leads into another stage` (C2) |

Two more copies give the checker the start kinds that no row of the data needs, and both are solved: a row
before the grid line (grid starts) and an overhead row closer behind another than the slide bound (slide starts).

### 10.5 The guard tool

```
tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=<file>
    [--inject=gate_skip_connector,impossible_row] [--sequences=<n>] [--alone=<n>]
```

One JSON line per check and configuration, then a summary line with the verdict: `i1_i2_reachability`,
`i1_replay` (every safe path of every configuration), `i3_i5_i6_rules`, `i4_preview`, `c2_c5_course_data` (the
validation of the course, its graph and the race, and the judge's own reading: every connector joins one stage,
the finish gate spans every route that reaches it), `c1_c7_windows` (with 32 random placements per
configuration) and `c6_fuzz`: whole races of four racers from the grid with seeded random inputs (E, Shift and
JUMP_CONTEXT included; `gate_fuzz.gd`), judged in every tick, `--sequences` per rate on the course (default and
gate 2,000, half at each speed) and `--alone` per configuration of each template (default 64); every route must be
taken, no run may finish without every checkpoint, and the FLOW of a run stays at or below 40 for each distinct
reward group that it reached plus the encounter cap for each draft. Fewer than 2,000 course sequences per rate
fail. `--inject=gate_skip_connector` adds the course with the merge of the shortcut moved before its last gate,
`--inject=impossible_row` S01 with row 1 `BBBBB`; their lines fail with the named reasons and the tool exits 1.
Exit 0 only if every line passes, 2 for a wrong argument. The evidence of the task holds the runs
(`development/autonomy/evidence/03-traversal-validation/`).

### 10.6 What an author does with a refusal

Read the named reason: it names the route, the row, the line before it or the rail, transfer, anchor or
connector. Move the row (more room behind the line before it), free a lane, lower a rail, widen a window, move an
anchor behind its gap, or move a connector into one stage; write the files again (section 11), and rerun
`tools/dev/run_tests -- --filter=track_generation` and the tool.

## 11. Changing or adding a template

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

## 12. Tests

| Suite | What it proves |
|---|---|
| `tests/track_generation/test_segment_registry.gd` | The eight files load with the ids, names and districts of 03 and the roles of plan section 4.6; the files equal the authoring table; the registry refuses a duplicate id and names an unknown neighbour; six broken templates name their problem |
| `tests/track_generation/test_course_assembly.gd` | The course is assembled without a problem; a repeat gives equal bytes and the pinned fingerprint, for the course and for each template alone; ids come from the segment position and the local id; every neighbour mismatch is refused by name (negative fixtures); lists that are no course are refused; rule I4 holds and a short preview is refused; each template alone is wrapped by its lead-in and finish |
| `tests/track_generation/test_segment_safe_options.gd` | Rule 10: every row leaves a lane free with room for two lane changes at the cap. Its pilot runs were retired by task `03-traversal-validation`: the checker of section 10 proves every row from every reachable state, and the launch test of `test_traversal_rules.gd` every lane of the drop deck |
| `tests/track_generation/test_traversal_reachability.gd` | Rules I1 and I2 (section 10.1) on the course and each template alone at 60 and 120 ticks per second and 12 and 18 m/s: no problem, every row checked, one safe path per start class; the bounds of the checker are those of the movement; on open ground a baseline racer has the pace of a free racer whatever its lane and its presses (the argument of section 10.1); no path presses anything but baseline movement; every safe path of the course is replayed in `RaceSimulation` without a hit or a fall, ending in the motion of the checker byte for byte |
| `tests/track_generation/test_traversal_rules.gd` | Rules I3 (widths), I4, I5 and I6 (section 10.2) on the 36 configurations; the rails, transfer, technical connector and gaps of the course are each checked; every lane of every launch takes off without a press and lands without a hit |
| `tests/track_generation/test_traversal_windows.gd` | Rule I3 for the perfect windows: each closes at the last safe initiation, opens after its approach where the reachable set is free, and the first and last tick clear while one tick later hits; on the course a race pays inside, nothing before and hits after. Rule I3 for the route transitions: a take-off on the first or the last tick of the window (the tick of the crossing) is paid, one a tick early or a crossing on the ground is not, and each lands on the branch |
| `tests/track_generation/test_traversal_fixtures.gd` | Rule I7 and the C2 fixture (section 10.4): each broken copy is refused with its named reason; the GRID and SLIDING start kinds are solved |
| `tests/track_generation/test_checkpoint_guards.gd` | Rules C1 to C5 and C7 (section 10.3) by placed windows on the 36 configurations, judged tick by tick by `gate_judge.gd` from course data alone, and a seeded C6 sample; the full C6 fuzz is the tool `traversal_guards.gd` (section 10.5) |
| `tests/track_generation/test_phase03_course.gd` | Every element of the course as data (section 8), and three stepped checks at both rates: the crash into the major blocker of R04 with the sideways placement (KI-050), the marked drop with its trick and perfect landing at 12 and 18 m/s, and a run through the fork, the gate of the elevated branch and the merge |
| `tests/track_generation/test_route_clearance.gd` | Rule 19: the course and each template alone keep the room between their routes; `headroom_m` is the apex of a jump, a standing racer and a slab of the movement tunables. Negative fixtures, small courses made by hand: the layout that the review found (a branch that climbs straight over the lanes that it forked from, also on a main route that has turned), the threshold of 3.6 m, a blocker and a gap on ground that two routes share, a branch that does not end where its merge joins, and U06 with its climb 12 m earlier, refused by the assembler in the course and alone |
| `tests/architecture/` | `scripts/track_generation` is scanned as layer S (R1, R2), stands after `scripts/race` in the order of R12 (with a fixture tree), and every public declaration of its ten classes is in `docs/ARCHITECTURE.md` section 4.29 |

Since the repair, `test_segment_registry.gd` also names a branch track whose shape does not fit its lanes (rule
8), `test_course_assembly.gd` a registry with a problem of its own (section 5) and a hazard on shared ground,
and `test_phase03_course.gd` checks that both sides of every connector of the course coincide in the world.
Task `03-traversal-validation` adds the three classes of `docs/ARCHITECTURE.md` section 4.30 to the scan and to
the interface document.

## 13. What is open

Listed in `docs/KNOWN_ISSUES.md` as KI-077 (segments), KI-078 (what the reachability checker and the guards do
not cover), KI-050 (the placement is not yet captured in a rendered race), KI-073 (skill opportunities and
launches on route 0 only), KI-074 (the world mapping of a course with branches is data that a check reads;
nothing draws it yet) and KI-079 (`CleanFinishChecker` counts every fork tick as a tick without progress; the
route kits of `tests/track_generation` measure the way along the route graph instead):

- Nothing draws a template yet and the application does not play the Phase 03 course: task
  `03-route-visuals-camera`. The curves, the swings, the previews and the bounds are data that no picture has
  shown; that no racer clips through a ramp or a deck is shown by `RouteClearance` and by a probe through
  `RaceCourse.to_world`, not by a rendered race.
- What `RouteClearance` does not read: it compares the elevation profiles of two **different** routes and the
  hazard proxies. A route that crosses itself is not looked for; rails, launch ramps, anchors and gates are not
  compared with another route; it resolves 1 m along a route and 1 cm across it; strips that touch edge to edge
  share no ground, so the side of the deck stands directly beside lane 4 of the main route.
- Rules I1 to I7 and C1 to C7 are checked (section 10, task `03-traversal-validation`; it moved the second
  blocker of the F01 shortcut from 29 m to 31 m, the one defect that the checker found). What the checker does
  not cover (KI-078): it proves baseline movement in the lanes and modes that the movement has, at the base
  speeds 12 and 18 m/s and at three sub-tick phases, not every speed between; the C6 fuzz is random, not
  exhaustive.
- Recorded runs of the whole course: done by task `03-route-runs` (TD-062; gate criterion G1 of
  `docs/plans/PHASE_03.md` section 4.1). Four scripts of `resources/maps/phase03_scripts/`, pressed by the pilot
  `tests/track_generation/route_run_pilot.gd`, reach a validated finish at 60 and 120 ticks per second and are
  replayed to pinned finishes and hashes by `tests/track_generation/test_route_runs.gd`: `route_safe` and
  `route_safe_cap` (18 m/s) on the main route, `route_technical` (the U06 technical connector, the rails of R02
  and R03, the R03 transfer, the R04 merge and drop, the F01 shortcut) and `route_recovery` (one minor hit on the
  elevated branch, recovered on it). `tests/track_generation/route_comparison.gd` compares the routes
  (`docs/BALANCE_NOTES.md` section 6). Left open: no run with a major hit or a fall (KI-050), and no run of a
  person (KI-007). A template change that moves a row, a rail or a connector changes those finishes: record the
  scripts again (`tests/track_generation/record_route_runs.gd`) and re-pin the suite (its head says how).
- The rails, the transfer and the technical fork of the course are reached and left by baseline movement (rule
  I5, `test_traversal_rules.gd`) and crossed by the placed windows of `test_checkpoint_guards.gd`; their FLOW
  rules are proven on the fixture courses of task `03-rail-grinding`, and on this course in the technical run of
  task `03-route-runs` (every rail, the transfer and the route transition credited once, at both rates).
- `difficulty`, `traversal_seconds`, `min_reaction_seconds` (1.0 s), the lengths and the rows are plan values that
  no person has played (KI-007).
- The `DROP` connector is used by no template (TD-060 item 6).
- The generator, the manifest, the seed sweep, the fallback course and the other 20 templates of 03: Phase 04.
