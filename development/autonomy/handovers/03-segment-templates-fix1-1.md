# Handover: 03-segment-templates-fix1-1 (repair of REV-03-segment-templates, cycle 1)

## Goal
Fix the three defects of the review `development/autonomy/evidence/REV-03-segment-templates/REVIEW.md`:
1. **major `branch-deck-intersects-main-lanes`**: no lane of a route may lie inside or under the surface of
   another route with less room than the jump envelope plus a slab; no proxy of one route reaches through the
   surface of another; rule in guide section 9, a check with a negative fixture, guide sections 4 and 8, TD-060,
   KI-077, re-pinned fingerprint and positions, `run_msec` recorded (room under 60 s is about 1 s).
2. **minor `assembler-ignores-registry-problems`**: `TrackAssembler.assemble` / `assemble_alone` list the
   registry-level findings (duplicate id, empty entry, unknown neighbour) without listing template problems
   twice; one negative test in tests/track_generation/test_course_assembly.gd.
3. **minor `unused-timing-probe-left-in-tests`**: tests/race/setup_cost.gd and its `.uid` go (no delete tool:
   list both in `delete_files` of the structured output).
Evidence folder: development/autonomy/evidence/03-segment-templates-fix1-1/ (nothing written yet).

## END OF SESSION 1 (returned `partial` on the supervisor's wrap-up at 77 % context; THIS IS THE TRUTH)
- **Defect 2 is DONE and verified.** Changed: scripts/track_generation/segment_registry.gd (new
  `entry_problems()`: empty entry, duplicate id, unknown neighbour; `problems()` gives the same reasons in the
  same order as before, through the private `_listed_ids` and `_neighbour_problems`),
  scripts/track_generation/track_assembler.gd (`assemble` and `assemble_alone` append `_registry_problems`,
  each reason with the prefix "registry: ", and hand out no course), tests/track_generation/
  test_course_assembly.gd (new test `test_a_registry_with_a_problem_of_its_own_yields_no_course`: 9 tests now),
  docs/ARCHITECTURE.md (the block of `SegmentRegistry` in section 4.29 names `entry_problems`).
- Commands after the last edit, all exit 0 (outputs in the evidence file COMMANDS.md section 1):
  `tools/dev/run_tests -- --filter=track_generation` -> `suites=5 tests=36 failed=0` (assembly 426 ms, course
  292, registry 61, safe options 783); `-- --filter=architecture` -> `suites=3 tests=33 failed=0`;
  `-- --filter=hygiene` -> `suites=1 tests=7 failed=0`.
- NOT run: `tools/dev/import` and the whole `tools/dev/run_tests` (no new script file in session 1).
- **Defect 1 is NOT started in code.** Its design is decided (section "DESIGN DECIDED" below). Nothing of it is
  half done: no file of scripts/race, no data file, no table value was touched.
- **Defect 3**: tests/race/setup_cost.gd and its `.uid` are still on disk; they go by `delete_files`.
- Still to write for defect 2 at the end: one sentence in TD-060 (item on the registry) and in the guide section
  5 (the assembler refuses a registry with an entry problem), with the documents of defect 1.

## STATE AT THE 67 % CONTEXT CHECKPOINT OF SESSION 1 (older than the section above)
No project file had been changed at that point. Session 1 read: the review and its probe, the nine scripts of
scripts/track_generation, scripts/race/{race_course,route_graph,course_route}.gd, scripts/movement/
{movement_integrator,hazard_field,collision_proxy,route_network}.gd, tests/track_generation (table, kit, writer,
test_course_assembly, test_phase03_course, test_segment_safe_options), docs/plans/PHASE_03.md, the ledger entry
of task `03-route-visuals-camera`. NOT read yet: tests/track_generation/test_segment_registry.gd,
docs/TRACK_SEGMENT_GUIDE.md, TD-060 / TD-057, KI-074 / KI-077, ARCH 4.16 / 4.26 / 4.29 blocks, the pack 03 / 01 /
09 texts (required reading; grep them for "invisible walls", "fake platforms", "elevated", "Skyline").

## Facts found (do not look up again)
- Hit model (scripts/movement, OUT of scope): a minor hit is a stumble and the racer runs on THROUGH the proxy
  (a lane change turns back only if the proxy covers the centre of the target lane); a major hit stops the racer
  and `_free_lane` stands it up in the nearest lane whose centre is free; during recovery and protection no hit
  is detected at all (protection lasts while a proxy is overlapped). So a wall cannot keep every racer out.
- A wall that closes a lane under the low part of a ramp is taller than the ramp there: it "reaches through the
  surface" (the reviewer's own `PROBE_PROXY` would list it). Walls cannot satisfy the expectation. REJECTED.
- Task `03-route-visuals-camera` (ledger): "CourseVisuals draws every route of a multi-route course through
  centerline_transform ... fork and merge dividers"; acceptance "the world positions of the two sides of every
  fork, merge and drop coincide within a stated tolerance". Its scope has NO scripts/race, no resources/maps, no
  scripts/track_generation. Today `RaceCourse.centerline_transform` is straight for route 0 and puts a branch
  straight over the lanes it forked from: the F01 shortcut (64 m) ends at 608 m while its merge is at 620 m. So
  the true world mapping (curves and branch shapes) must be built HERE (scripts/race is in this scope).
- Movement tunables seen in the probe output: standing 1.8 m, jump apex 1.5 m (envelope 3.3 m), lane change
  0.16 s, cap 18 m/s, lane width 2.2 m. Blocker shape: lateral -1.0..1.0, s -0.5..0.5, 3.0 m high.
- `TrackSegmentDefinition._flat_centerline(s)` already integrates a heading profile exactly (arc pieces):
  across += (cos a - cos b) * len / turn; along += (sin b - sin a) * len / turn; straight pieces by sin/cos.
- Layer order: race may not name track_generation; track_generation may name race. A new script of
  scripts/track_generation must be added to `KNOWN_SIMULATION_SCRIPTS` (tests/architecture/test_layer_rules.gd)
  and to `IMPLEMENTED` + an ARCH 4.29 block (tests/architecture/test_interface_document.gd checks that the ARCH
  blocks hold every public declaration of RaceCourse, CourseRoute and the track_generation classes).
- The harness holds every .tres of resources/ (never mutate loaded data); `Resource.duplicate()` shares lists.
- tests assemble: `Segments.course()` and `Segments.alone(id)` are cached; test_course_assembly assembles about
  14 more times (fresh x2, 8 alone repeats, fixtures). A check inside `TrackAssembler._build` is paid each time:
  it must cost only a few ms (measure with `tools/dev/godot --headless -s res://tests/race/case_times.gd --
  --suite=res://tests/track_generation/test_course_assembly.gd`).

## DESIGN DECIDED (layout B: a branch runs BESIDE the main route wherever the heights differ)
Root cause: a branch piece has no plan shape, so it lies on the lanes it forked from, and the templates climb
there. Fix: give every branch piece a plan shape; routes part and join on one shared level surface and differ in
height only where they do not share ground. No wall, no raised deck: `DECK_M` stays 3.2 m, so the marked drop,
its windows and the stepped drop test stay as they are.

### Rule (guide section 9, new rule; TD-060 new item; KI-077 entry)
Where two routes cover the same ground in the world mapping, their surfaces are one surface (heights equal
within a tolerance) or at least `headroom_m` apart (plan value 3.6 m = jump apex 1.5 + standing height 1.8 +
slab 0.3; a data test compares it with the movement tunables). No proxy (solid box or gap) of one route stands
on ground that another route covers inside the room of that route (its surface up to `headroom_m` above it).
Both sides of every merge and drop coincide in plan, and the headings are equal at every fork and merge.

### Data model (additive; empty knots = straight = today's behaviour to the bit)
- scripts/race/course_route.gd: `@export var centerline_s`, `centerline_heading_deg` (PackedFloat64Array; knots
  of the heading of the branch along it, degrees to the right of the start of the course); a static
  `plan_offset(knots_s, knots_deg, s) -> Vector2` (across, along: the integral of the heading profile from 0 to
  s, the maths of `_flat_centerline`) so that race and track_generation share one integration.
- scripts/race/race_course.gd: the same two exported fields for route 0; `centerline_transform(route, s)`
  integrates them (basis `Basis(Vector3.UP, -heading)`, origin.y = elevation); a branch starts in the frame of
  its parent at the fork, moved across by the lane map (today's `_branch_origin`, turned by the parent's heading)
  and then follows its own knots. With no knots anywhere the result must equal today's (straight) exactly.
  Do NOT put the closure of merges into `RaceCourse.problems()`: fixture courses of tests/race have branches
  whose straight mapping does not close.
- scripts/track_generation/segment_track.gd: `centerline_s`, `centerline_heading_deg` (knots of a branch piece,
  degrees to the right of the entrance of the segment; track 0 leaves them empty, its knots are those of the
  definition), `lane_shift: int` (lanes that the piece moves across the lane grid between its start and its end;
  its knots must make that move). Static helpers for a swing: the peak heading for a sideways move of `across_m`
  over two arcs of `half_length_m` (bisection on 2 l (1 - cos t) / t), and its forward travel 2 l sin t / t.
- segment_port.gd / track_segment_definition.gd: the exit port has `lane_offset + lane_shift`; the lane-grid
  check of a connector uses the END offset of the track that a merge leaves; `derived_bounds` covers the paths
  of all tracks; new shape problems for a branch piece: its heading at its start equals the heading of the main
  track there, a leaving piece ends on the exit line at its exit lane offset with the exit heading, a piece that
  ends inside ends where its merge joins (tolerance `SHAPE_TOLERANCE_M`).
- segment_course_layout.gd: `@export var headroom_m: float = 3.6` (plan value, TD-060).
- course_assembly.gd: drop `centerline_s` / `centerline_heading_deg` (they move into the course: one mapping).
- track_assembler.gd: writes the knots of route 0 into the course and the knots of each branch piece (offset by
  the start of the piece on its route, plus the heading of the segment entrance) into its `CourseRoute`; runs the
  new check after `RaceCourse.problems()` is empty and appends its findings as "course: ..."; lists the registry
  findings (defect 2); generated lead-in and finish use the swing (constants below).
- NEW scripts/track_generation/route_clearance.gd, `class_name RouteClearance` (RefCounted, static
  `problems(course: RaceCourse, headroom_m: float) -> PackedStringArray`): stations every 0.5 m per route with
  frame and surface height; broad phase by chunks of 8 m with plan boxes (strict overlap less a tolerance, so
  that strips that touch edge to edge do not enter the narrow phase); narrow phase: the lane-edge points of each
  station of one route projected on to the nearest station of the other (s and lateral), covered if inside its
  strip less 1 cm; then the surface rule, the proxy rule (footprint corners of every proxy), the closure of each
  merge and drop (1 cm) and the headings at forks and merges (0.01 degree). Named reasons, each starting with
  "surface clearance:", "proxy clearance:", "connector %d:".

### Numbers of the new layout (tests/track_generation/segment_table.gd; then write_segments.gd)
- Swing: half length 13.0 m, 3 lanes (6.6 m): peak heading about 29.9 degrees, forward about 24.84 m of 26 m.
- U06: marker 8 m (was 10), technical fork of the lanes 2 to 4 at **40 m** (was 50; I4 gives (40 - 2.88 - 8) /
  18 = 1.618 s of 1.48 s). Elevated piece: `lane_offset` 2, `lane_shift` +3, heading knots 0 / 13 / 26 m -> 0 /
  peak / 0, elevation knots 28 / 40 m -> 0 / 3.2, length 40 + (26 - forward) (about 41.16 m, derived). Main rows
  24 ".O.O." and 68 "B...B" stay (the lane-4 blocker now stands beside the ramp, behind the end of the swing at
  about 64.8 m); anchors stay.
- R02 / R03 decks (`_deck`): `lane_offset` 5 (beside the main route), level at 3.2 m, straight.
- R04: main elevation knots 4 / 16 / 68 / 84 m -> 0 / 3.2 / 3.2 / 0; elevated piece enters at offset 5, level at
  3.2 m, `lane_shift` -3, swing over its last 26 m (knots L-26 / L-13 / L -> 0 / -peak / 0), length L = 44 +
  (26 - forward); MERGE at main **44 m** (was 30) on to the lanes 2 to 4; "M" row at **60 m** (was 46); main
  anchors 4 m lane 0 and **50 m** lane 0 (was 36); drop 68 / 84 / 98 unchanged.
- F01: the shortcut is LEVEL (no elevation knots), straight, `lane_shift` 0: in plan the main route swings clear
  of it 11.6 m behind the fork and before the merge; the rows of both routes already lie outside those zones.
- Generated wrap (TrackAssembler): `LEAD_FORK_S` 40 (was 50), piece = the shape of U06's (swing 26 m, climb 28 to
  40 m to the height of the port); the fork leaves the main lanes clampi(port offset, 0, main lanes - count);
  `FINISH_MERGE_S` 40 (was 30), piece = descend over 1 to 13 m, swing over its last 26 m, merge 5 m before the
  gate at 45 m.
- Expected course: main route 700 m, finish 680 m, checkpoints 138 / 365 / 580 unchanged; fork 190 m, merge
  454 m; route 1 about 266.3 m; its gate at about 41.16 + 90 + 45 = 176.16 m; "M" at 470 m.

### Pins and texts that change (re-pin in the same change)
- test_course_assembly.gd: `COURSE_FINGERPRINT`, piece starts [0, 30, 120, 210] and lengths [240, 64], gate
  165, port pins (`[&"elevated", 3, 2, 3.2]` -> offset 5), the refusal texts with "lane 2 / lane 1", preview pins
  (marker 160 -> 158, 37.12 / 18 -> 29.12 / 18), lead-in fork 50 / finish merge 30 / heights at 30 m.
- test_phase03_course.gd: fork 200 -> 190, merge 440 -> 454, branch length, elevation samples, rails (start of
  R02 on route 1), gate 165, "M" 455.5..456.5 -> 469.5..470.5, the shortcut "skyline" check, the test "the course
  holds no heading" (now: the course holds the knots; `centerline_transform` is turned by the curve; both sides of
  each connector coincide), anchors count (20) if an anchor moves only.
- test_segment_safe_options.gd: PROXIES 48 and rows 26 stay if no row is added.
- docs: guide sections 2, 3, 4, 8, 9 (and the false sentence "a 3.0 m blocker stands under it"), TD-060, KI-074
  (mapping now built), KI-077, ARCH 4.16 / 4.26 / 4.29 blocks, DEVELOPMENT_STATUS row.

## EXACT NEXT ACTION (session 2)
0. Read first, briefly, what session 1 did not read and defect 1 touches: the pack lines that the review cites
   (grep 03 for "invisible walls" and "Skyline", 09 for "fake platforms"), docs/TRACK_SEGMENT_GUIDE.md sections
   3, 4, 8 and 9, TD-060 and TD-057 item 12 in docs/TECHNICAL_PLAN.md, KI-074 and KI-077 in docs/KNOWN_ISSUES.md,
   tests/track_generation/test_segment_registry.gd, and the tests of tests/race that pin `centerline_transform`
   or `to_world` (grep for both names). Then re-read the scripts to be edited.
1. DONE in session 1: defect 2 (see "END OF SESSION 1").
2. Defect 1 in this order, running the filter `track_generation` after each: (a) course_route.gd +
   race_course.gd mapping (then `tools/dev/run_tests -- --filter=tests/race/`: every old pin must hold);
   (b) segment_track / port / definition / layout; (c) route_clearance.gd + assembler; (d) the table, then
   `tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` (prints the new fingerprint);
   (e) the suites (re-pins, the negative fixtures: a climb inside the swing, a blocker on the shared apron, a
   shortcut 1 m too long, a registry with a duplicate id); (f) architecture lists and ARCH blocks; (g) a probe in
   the evidence folder (the reviewer's probe plus a plan-overlap condition: its `_gap` matches positions along
   the routes only, which is no measure once the branch lies beside the main route) and its output; (h) documents;
   (i) `tools/dev/import`, hygiene filter, whole `tools/dev/run_tests` (failed=0, `run_msec` under 60000).
3. Structured output: `delete_files` tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid.
