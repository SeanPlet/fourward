# Handover: 01-collision-recovery (swept collision against proxies, three recoveries)

_Session 1, 2026-12-23, repository HEAD `bbde801` on `dev/fourward-autonomy`. Written at the supervisor's
66 % context message. **Nothing is written yet except this file: no script, test, data file or document was
changed.** The session so far read the plan, the architecture, the technical plan (TD-004, 005, 007, 028 to
030), 01, MASTER 9, 09 tier A, every script of `scripts/core` and `scripts/movement`, and the suites of
`tests/movement`, `tests/data`, `tests/architecture`. The design below is settled: implement it as written._

## STATE AT THE END OF SESSION 1 (status partial at the supervisor's 83 % message; READ THIS FIRST)

- **Written in session 1 (not compiled, not run: no Bash command was run in this session):**
  - `scripts/movement/movement_config.gd`: four pack exports after `lane_count` (`minor_recovery_seconds`
    0.35, `major_recovery_seconds` 1.2, `fall_recovery_seconds` 1.5, `recovery_protection_seconds` 0.75) and
    one plan export at the end (`minor_hit_speed_factor` 0.5); all five are in the finite-number table of
    `problems()`; new range checks after the `lane_count` check (the four durations "must be positive") and
    at the end (`minor_hit_speed_factor must be 0 to 1`).
  - `resources/movement/movement_config.tres`: the five values, in the order of the script.
- **Nothing else of the task exists.** No other script, no suite, no data file under `resources/obstacles/`,
  no document was changed.
- **Expected state of the default run now (NOT verified):** import exit 0; `tools/dev/run_tests` fails in
  three suites until their tables follow: `tests/data/test_movement_defaults.gd` (five exported properties
  without a row), `tests/movement/test_movement_config.gd` (table `REJECTED` does not name the five new
  tunables) and `tests/architecture/test_interface_document.gd` (the ARCH block of `MovementConfig` lacks
  the five declarations). The free-run pins are not affected by this edit.
- Evidence: `development/autonomy/evidence/01-collision-recovery/COMMANDS.md` says that session 1 ran no
  command. Session 2 starts it with real outputs.

## EXACT NEXT ACTION

0. `tools/dev/import`, then `tools/dev/run_tests`: record both outputs in COMMANDS.md as the start of
   session 2 (expect the three failing suites named above and nothing else).
1. Write the scripts of "Design" (sections D1 to D9) in this order (`movement_config.gd` and its `.tres`
   are done): `movement_params.gd`, `motion_state.gd`, `proxy_schedule.gd`, `collision_proxy.gd`,
   `recovery_anchor.gd`, `step_report.gd`, `hazard_field.gd`, `movement_integrator.gd`.
2. `tools/dev/import`, then `tools/dev/run_tests`. Expected failures until the suites and documents follow:
   `test_motion_state_bytes.gd` (table of fields, size 122, hex layout, mode pins), `test_free_run.gd` (pins:
   the byte layout changed on purpose), `tests/data/test_movement_defaults.gd` (rows), `test_movement_config.gd`
   (table REJECTED), `test_interface_document.gd` (ARCH blocks). Everything else must stay green: the old
   `step()` must behave exactly as before.
3. Repair those suites (lists in D10), re-pin the free run by the steps of `docs/TESTING_GUIDE.md` 9.3 (record
   old and new values in COMMANDS.md; old: 60 final `561dfafe82fa13c7` trace `30befea423589cf7`; 120 final
   `10d5c091e793cfee` trace `08678627d3b3a8c5`).
4. New suites (D10), data files under `resources/obstacles/` (D8), documents (D11), evidence
   `development/autonomy/evidence/01-collision-recovery/COMMANDS.md` (every command with its real output).

## Facts needed (do not re-read the big files)

- Harness: suite = `tests/<area>/test_<name>.gd`, first line `extends "res://tests/harness/suite.gd"`; checks
  `check`, `check_eq` (int and float differ), `check_ne`, `check_near`, `check_null`, `check_not_null`,
  `check_contains`, `fail`, `skip`; `get_timeout_msec()` default 5000 per test. Helpers must not start with
  `test_`. Hygiene: tabs, at most 100 columns (tab = 4), typed declarations everywhere, snake_case files,
  import before tests when a `class_name` is added.
- Movement suites: `const Fixture := preload("res://tests/movement/movement_fixture.gd")`; loop over
  `Fixture.RATES` (60, 120); every tick count from `fx.ticks(seconds)`; waits `fx.moment()`; no literal tick
  counts (TESTING_GUIDE 9.2). Fixture has `state`, `params`, `config`, `integrator`, `tick`, `events`,
  `multiplier`, `step(pressed, held)`, `run(count)`, `run_to(tick)`, `happened(bit)`, `place(lane, at_base)`.
- `tests/architecture/test_interface_document.gd`: every `gdscript` block of ARCH section 4 of an existing
  class must hold every public declaration (and `_init`) of its script, as the same text; new classes go
  into its `IMPLEMENTED` list and get a block that says "Implemented by task `01-collision-recovery`".
  R2 allow-list: S scripts may name only `RefCounted`, `Resource`, `RandomNumberGenerator` engine classes.
- Data suites: each exported tunable needs a row `{property, value, file, clause, fragment, group}`; the
  fragment must stand verbatim in the file. Pack rows cite 01: `| Minor recovery | 0.35 s |`,
  `| Major recovery | 1.2 s |`, `| Fall recovery | 1.5 s |`, `| Recovery protection | 0.75 s, until safe if
  needed |`. Plan rows cite the new TD entry of `docs/TECHNICAL_PLAN.md` (registers end at A-047, TD-030:
  new entries are **TD-031** collision and recovery, **TD-032** the cross-check of the sweep).
  `test_movement_defaults.gd` checks `ROWS.size()` (18 today) and the exact list of pack rows; update both.
  `tests/movement/test_movement_config.gd` table `REJECTED` must name every tunable.
- Existing tick order of `MovementIntegrator.step` (TD-028): (A) slide end, (B) latch presses, (C) actions,
  (D) move, (E) lane-change end, landing, loss of ground, (F) kept presses age. Jump samples lie on the
  parabola: height after j of N air ticks = 4 * apex * (j/N) * (1 - j/N).
- Racer volume (MovementParams): `racer_width` 0.6, `racer_length` 0.6, `standing_height` 1.8,
  `sliding_height` 0.7; box centred on `s` and `lateral`, standing on `height`.

## Design (settled)

### D1 Geometry and the sweep
- Within one tick every position is linear in u in [0, 1]: the racer box moves on the straight line from its
  position before the move to its position after it (s, lateral, height); a proxy box moves from its position
  at `tick` to its position at `tick + 1`. The racer shape of a tick is fixed after step (C): low for exactly
  the slide ticks p..p+S-1, standing in tick p+S. Relative motion is linear, so the test is the slab test of
  two boxes: per axis the interval of u in which the open intervals overlap; a hit if the intersection with
  [0, 1] is not empty; entry time = its start. **Overlap is open: touching faces are not a hit.** An overlap
  that exists at u = 0 is a hit at u = 0 (a slide that ends under an overhead proxy hits on the first
  standing tick: decided, no hold rule).
- The earliest entry over all solid proxies wins; ties: lower index in the field.

### D2 Tags (`CollisionProxy`)
`blocks`, `low`, `overhead`: solid boxes (the tag names the intended action: change lane, jump, slide).
`gap`: no solid box; its footprint (s range, lateral range) has no ground. `major`: modifier of a solid, the
hit is a major impact; a solid without it is a minor hit. `problems()`: finite numbers, min < max, known
tags, exactly one of blocks/low/overhead/gap, `major` only on a solid, schedule problems.

### D3 Schedule (`ProxySchedule`, pure function of the race tick)
Fields in seconds and metres: `start_seconds`, `travel_seconds`, `delta_s`, `delta_lateral`,
`delta_height`, `returns: bool`. Converted once: `start_tick = roundi(start * rate)` (may be 0),
`travel_ticks = seconds_to_ticks(travel)`. Fraction at tick t: before start 0; one-way: min(1, (t - start) /
travel); returning (ping-pong): phase = (t - start) mod (2 * travel); phase / travel if phase <= travel else
(2 * travel - phase) / travel. Offset = fraction * delta. Turning points lie on tick boundaries, so the
motion inside every tick is linear.

### D4 State (`MotionState`, appended in this order; canonical bytes)
`Mode` gains `RECOVERING` (3): immobile on the ground (major crash, fall respawn). New
`enum Recovery { NONE, MINOR, MAJOR, FALL }`, `RECOVERY_COUNT = 4`. New fields after `slide_ticks_left`:
`recovery: Recovery` (u8), `recovery_ticks_left: int`, `protection_ticks_left: int`,
`spent_proxy_id: int = -1`, `ground_lost_proxy_id: int = -1`, `ground_lost_s: float`. `BYTE_SIZE` 163.
`is_protected()` = recovery or protection ticks left. `read_from` rejects a recovery value >= 4.

### D5 Tunables
`MovementConfig` pack group (after `lane_count`): `minor_recovery_seconds` 0.35, `major_recovery_seconds`
1.2, `fall_recovery_seconds` 1.5, `recovery_protection_seconds` 0.75. Plan group (end):
`minor_hit_speed_factor` 0.5 (share of the forward speed kept after a minor hit; 0 to 1). `MovementParams`:
`minor_recovery_ticks`, `major_recovery_ticks`, `fall_recovery_ticks`, `protection_ticks`,
`minor_hit_speed_factor`.

### D6 Rules of hits and recoveries
- **Protected** = `recovery_ticks_left > 0 or protection_ticks_left > 0`. A protected racer is affected by
  no proxy: no sweep, and gaps count as ground.
- **Spent proxy**: the proxy of the racer's last hit or fall (`spent_proxy_id`) never affects that racer
  again; a recovery caused by another proxy replaces it. This is the guarantee "the same proxy id hits at
  most once" (returning scheduled blocker; the gap after a respawn behind it is crossed as if it had ground).
- **Minor hit** (solid without `major`), in tick t: no position changes. Forward speed times
  `minor_hit_speed_factor`; queue, jump buffer, slide buffer and coyote time cleared; a running lane change
  **reverses** if the racer at the centre of the target lane would overlap the hit proxy laterally (swap
  from/to, done = L - done; if it completed in this tick, a full change back), otherwise it continues; a
  queued change that started in this tick is cancelled. Motion mode stays (ground, air, slide go on).
  `recovery = MINOR`, `recovery_ticks_left = minor_recovery_ticks`. While it runs no action starts (lane
  presses are dropped, jump and slide presses are kept by their buffers).
- **Major hit** (solid with `major`): the racer is put at the contact position (s and lateral at the entry
  time), height 0, speeds 0, slide off, lane change cancelled (`lane_from = lane_to =` lane nearest to the
  contact lateral), `mode = RECOVERING`, `recovery = MAJOR`, `recovery_ticks_left = major_recovery_ticks`.
  It does not move. When the recovery ends: **safe placement**: lanes in order of distance from that lane
  (ties: lower index first); the first lane whose centre gives a standing volume that overlaps no solid
  proxy and whose point is in no gap footprint at that tick; none free: stay. Lateral = that lane centre,
  `mode = GROUNDED`.
- **Fall**: ground is lost (not protected) when (a) a grounded racer's point path (s, lateral) enters the
  open footprint of an unspent gap (swept, moving gaps included) or the old `GroundProfile` has no ground at
  the end position: `LEFT_GROUND`, coyote time as before; (b) an airborne racer comes down through height 0
  where there is no ground (no landing). In both cases `ground_lost_proxy_id` = gap id (or -1) and
  `ground_lost_s` = min(s at the start of that tick, gap s_min at that tick). The **fall** is declared in
  the first tick that ends with `mode == AIRBORNE`, `height < 0`, `vertical_speed <= 0`,
  `coyote_ticks_left == 0`, and only in `step_on_course` (the old `step` keeps falling as before). Then:
  anchor = the one with the largest s among anchors with `s <= ground_lost_s` (same route; first in list
  on ties); none: s = `ground_lost_s`, lane = `lane_to`. Racer at the anchor (lane centre, height 0, speeds
  0, no lane change), `mode = RECOVERING`, `recovery = FALL`, `recovery_ticks_left = fall_recovery_ticks`,
  `spent_proxy_id` = the gap id.
- **Counters.** After the hit or fall tick t the state has `recovery_ticks_left = R`. Each later tick takes
  one off at its end; the tick in which it reaches 0 returns `RECOVERY_ENDED`, sets `recovery = NONE` (after
  the safe placement of a major) and `protection_ticks_left = P`. Each later tick takes one off; when it
  would reach 0 and the racer (end-of-tick volume against the boxes at `tick + 1`; its point against gap
  footprints; the spent proxy included) overlaps a proxy, it stays 1; else 0 with `PROTECTION_ENDED`. So R
  states are in recovery and at least P states are protected after it.
- **Order inside a tick**: A, B, C (no action while `recovery_ticks_left > 0`; RECOVERING: no move), D,
  lane-change end, then if not protected: sweep of the solids; on a hit the recovery starts and nothing else
  of E happens in this tick; otherwise E (landing, loss of ground) and the fall check; then F and the
  counters. Racers never interact: a step reads one state and the shared immutable field.

### D7 Integrator interface
New event bits: `HIT_MINOR = 1 << 7`, `HIT_MAJOR = 1 << 8`, `FELL = 1 << 9`, `RECOVERY_ENDED = 1 << 10`,
`PROTECTION_ENDED = 1 << 11`. New:
`func step_on_course(state: MotionState, input: InputFrame, speed_multiplier: float, tick: int,
hazards: HazardField, anchors: Array[RecoveryAnchor], report: StepReport) -> int`. `step()` keeps its
signature and behaviour (free movement: no proxies, no fall recovery). `StepReport` (RefCounted, plain
data, filled by the step): `tick`, `events`, `proxy_id` (-1), `contact_fraction`, `contact_s`,
`contact_lateral`, `contact_height`, `anchor_index` (-1), `clear()`.

### D8 Data
`HazardField` (RefCounted): built once from `Array[CollisionProxy]` and `SimulationConfig`; packed arrays;
methods for the box of a proxy at a tick, the first solid hit of a moving racer box, the first gap entry of
a moving point, and "overlaps any proxy". `RecoveryAnchor` (Resource): `route_id`, `s`, `lane`.
`resources/obstacles/`: `low_barricade.tres`, `overhead_sign.tres`, `full_blocker.tres`, `gap.tres`,
`scheduled_blocker.tres` (shapes at the origin of the middle lane; a test or the course places a shifted
copy: `CollisionProxy.placed(new_id, s_offset, lateral_offset)`).

### D9 Hand-computed formulas (tests derive them from the tunables; t in ticks from the start of tick 0)
Racer at constant speed v, per tick d = v * tick_seconds; front edge reaches the proxy at
t_in = (b_min - L/2 - s_start) / d (closing speed v + w for an oncoming scheduled proxy).
- Low (height hb): a = j + (hb - h_j) / (h_j+1 - h_j) with h_j < hb <= h_j+1 on the jump samples; last
  safe jump tick P = floor(t_in - a); a jump at P + 1 hits in tick floor(t_in).
- Overhead (underside between sliding and standing height): last safe slide tick P = floor(t_in); a slide
  at P + 1 hits in tick floor(t_in).
- Blocker in the racer's lane (lateral half width B, racer width W, lane width G, change ticks C): lateral
  share f = (B + W/2) / G; last safe lane press P = floor(t_in - f * C); at P + 1 the hit is in tick
  floor(t_in). Lane change into a blocker beside: hit tick p + floor(f' * C) with f' = (gap between racer
  edge and blocker edge) / G.
- Place proxies so that t_in is not near a whole tick.

### D10 Suites to write or change
Change: `tests/movement/movement_fixture.gd` (optional `hazards`, `anchors`, `report`; `step` calls
`step_on_course` when hazards are set), `test_motion_state_bytes.gd` (table, size 163, hex, pins of Mode and
Recovery), `test_free_run.gd` (re-pin), `test_movement_params.gd` (new ticks), `test_movement_config.gd`
(REJECTED rows), `tests/data/test_movement_defaults.gd` (rows, counts),
`tests/architecture/test_interface_document.gd` (IMPLEMENTED), `test_layer_rules.gd` (known scripts).
New in `tests/movement`: `test_collision_proxy.gd`, `test_hazard_field.gd`, `test_sweep_cases.gd`
(hand-computed, 12 and 18 m/s, both rates), `test_lane_change_hits.gd`, `test_no_tunnelling.gd` (at least
10,000 seeded cases per rate against a reference that tests box overlap at the midpoints between the sorted
critical times), `test_slide_volume.gd`, `test_recovery.gd`, `test_hazard_run.gd` (pinned per rate, every
hit type; bytes round trip inside each recovery; two overlapping racers). New `tests/data/test_obstacle_data.gd`.

### D11 Documents
ARCH: section 1.1 (`resources/obstacles` exists), 3.3 if a class is added to the allow-list (none planned),
4.4 note (Mode), 4.10 rows (Mode values, racer below the surface: decided), 4.12 blocks of the four changed
classes and the tick table, new 4.14 "Collision and recovery" (blocks of the five new classes, tag table,
rules of D6), 4.13-style refinement note, section 5 row "Movement and collision". TECHNICAL_PLAN: TD-031
(decisions of D1 to D7 with the plan-value table row `` | `minor_hit_speed_factor` | 0.5 | ``), TD-032
(cross-check of the sweep against hand-computed cases: TD-004 item 6, first part), append only.
DEVELOPMENT_STATUS: one row in "Phase 01 task log" and the counts paragraph above it. TESTING_GUIDE:
section 9 (new suites, pins). KNOWN_ISSUES: only if something stays open.

## Not verified yet
Everything: no code of this task exists.
