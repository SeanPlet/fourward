# Handover: 02-perfect-dodge-slide (end of session 2, wrap-up at 79 % context)

## Goal
Perfect dodge / perfect slide as the first FLOW sources (task prompt is binding; plan sections 3, 4.1, 4.4).

## Exact state at the end of session 2 (NOTHING of session 2 was imported or tested)
Files changed in session 2 (none is referenced by the game yet):
- `scripts/flow/flow_config.gd`: pack values `perfect_dodge_flow` 15, `perfect_slide_flow` 15,
  `perfect_window_seconds` 0.2 (after `token_flow`) + their problems(). NOT yet in
  `resources/flow/flow_config.tres`, NOT yet rows in `tests/data/test_flow_defaults.gd` -> that suite is
  expected to FAIL until session 3 adds 3 rows (18 -> 21 rows, pack values 17 -> 20) and the .tres values.
- `scripts/flow/skill_log_entry.gd`: `opportunity_id`, `start_tick`, `last_safe_tick` (-1) + copy_from.
- `docs/ARCHITECTURE.md` 4.22: the FlowConfig block has the 3 exports; the SkillLogEntry block the 3 vars.
- NEW `scripts/flow/skill_state.gd` (SkillState: parallel packed arrays opportunity_ids, start_ticks,
  last_safe_ticks, verdicts, resolved; add/index_of/is_resolved/copy_from/write_to/read_from; ENTRY_BYTES 26,
  EMPTY_BYTES 4, MAX_ENTRIES 4096, VERDICT_COUNT 3). No ARCH block yet.
- NEW `scripts/flow/skill_action_validator.gd` (SkillActionValidator: Verdict enum, OUTCOMES, REASON_*,
  `_init(opportunity_set, hazards, params, economy, simulation, race_id)`, window_ticks, horizon_ticks,
  opportunity_count, opportunity_at, index_of, changes, last_safe_offset(...), after_movement(tick,
  racing_tick, slot, skills, flow, motion, bits, s0, lateral0, lane_from0, lane_to0, moves0, protected0);
  internals _start_dodge, _attempt, _match, _judge, _first_contact, _lateral_at, _resolve, _grant, _key,
  _record). In `_grant` the line that appends the `perfect_action` FlowChange is REMOVED (comment "Session 3
  appends ...") because `FlowChange.Kind.PERFECT_ACTION` does not exist yet: add the Kind, then restore
  `_changes.append(FlowChange.create(FlowChange.Kind.PERFECT_ACTION, opportunity.id,
  OUTCOMES[opportunity.action], key))`. No ARCH block yet.
- Evidence: `run_before.txt` (run_msec before 55389), COMMANDS.md sections 1 and 2.

## First actions of session 3
1. `tools/dev/import` (check for SCRIPT ERROR/Parse Error in the two new scripts), fix, then the 3 rows of
   test_flow_defaults + flow_config.tres values; `--filter=tests/data/` and `--filter=tests/architecture/`.
2. Continue with "Next action" below from item 1 (FlowChange/RaceEvents, RaceCourse.opportunity_set,
   RacerState.skills, RaceSimulation wiring: save s0, lateral0, lane_from0, lane_to0, moves0 =
   lane_change_ticks_done, protected0 = is_protected() before step_on_course; call
   `_validator.after_movement` only when `racing` and (action bits or `skills.resolved.has(0)`); restore
   refuses skill entries of unknown opportunities; validator grants before `_decide_queued`).

## State (session 2, at the supervisor checkpoint, 66 % context)
- Session 1 wrote `scripts/flow/skill_opportunity.gd` (SkillOpportunity) and `skill_opportunity_set.gd`
  (SkillOpportunitySet); nothing references them yet. No other game file changed.
- **`run_msec` before = 55389** (93 suites, 752 tests, 0 failed): `tools/dev/import` exit 0, then
  `tools/dev/run_tests` exit 0. Kept in `evidence/02-perfect-dodge-slide/run_before.txt`. Budget left under
  60 s is about 4.6 s: new default suites must be lean (full sweeps behind `LONG_TESTS` + a tool).
- COMMANDS.md has session 1 only; add section 2 (session 2: import + full run before, from run_before.txt).

## Design (final; implement exactly)
Facts: lanes centre (lane-2)*2.2; racer 0.6 x 0.6, standing 1.8, sliding 0.7; L = lane_change_ticks 10/19,
S = slide_ticks 42/84, W = seconds_to_ticks(0.20) = 12/24 (60/120). Blocker +-0.5 s, +-1.0 lat, 0..3 h;
overhead +-0.2 s, 1..3 h; scheduled blocker (row 424, id 202) moves delta_s -24 over 2 s, returns, start 0.5 s.
Integrator: direct lane press starts in step C, first lateral move in the same tick; a queued shift starts
at the completion (bits STARTED|COMPLETED and still changing after) and makes its first move next tick.
Slide: low for ticks k..k+S-1, ended in step A of k+S. Sweeps use the racing tick (tick - start_tick).

1. Opportunities (tool `tests/flow/write_opportunities.gd` -> `resources/maps/greybox_opportunities.tres`):
   blocks/scheduled blocker -> DODGE when an adjacent lane of its row is free (target_lanes = those); overhead
   -> SLIDE; id = group = proxy id; approach_s = reach_start - 12 m; clearance_s = reach_end. Not
   opportunities (list in FLOW_SYSTEM.md with reasons): every low barricade, the gap 142, blockers 110, 124,
   290, 294 (no free adjacent lane). `RaceCourse.opportunity_set` (null = none), checked at the END of
   `RaceCourse.problems()` (proxy ids, lanes, course_id). `race_kit.load_open_course` sets it null;
   `tests/race/test_race_determinism.gd` short_race_hash (rows emptied) must set it null; test_course_data
   LAYOUT_PROPERTIES gains "opportunity_set" and the .tres writes `opportunity_set = ExtResource(...)`.
2. FlowConfig pack values (01 "Perfect actions"): perfect_dodge_flow 15, perfect_slide_flow 15,
   perfect_window_seconds 0.20 (+ problems, + flow_config.tres, + test_flow_defaults rows 18 -> 21, pack 17 -> 20).
3. Judging (TD-048), once per matched action: relative tick 0 = the tick of the first move (direct dodge and
   slide: this tick, s0/lateral0 saved before the movement; queued dodge: next tick, from the state after this
   tick). s(i+1) = s(i) + v*tick_seconds with v = forward speed after the tick (accumulated like the
   integrator). Lateral: dodge waiting m ticks = lane-change profile from m (j/L, exact centre at L); slide =
   lateral0 then the after-state change continuing. Height 0; body low on an interval (slide start m: [m,m+S);
   dodge while sliding: remaining slide). Sweep with `HazardField.sweep_entry` against the opportunity's
   proxies at race tick tick0+i, skip spent_proxy_id; N = first boundary with rear >= clearance_s, capped at
   horizon H = W + L + S + 1 (tool: larger). m_top = first contact tick of the waiting racer (none -> EARLY,
   last_safe -1). Scan m = m_top down to 0, first safe = m*, T_ls = k + m*. m* < W -> IN_WINDOW; m* >= W ->
   EARLY; none -> LATE (last_safe -1). Speed changes after the start do not re-judge; the real sweep decides.
4. Matching: action in a tick WITHOUT harm bits, racer not protected (recovery or protection), on ground
   (mode GROUNDED/SLIDING), live = approach_s <= s0 and s0 - half_length < clearance_s, route ok; dodge: from
   lane in `lanes`, to lane in `target_lanes`; slide: nearest_lane(lateral0) in `lanes`. Candidates in
   clearance order; first without an entry gets the attempt; else log `duplicate` (no entry). Unmatched: no record.
5. Resolution each tick, per racer, after new attempts: harm -> `hit`; rear >= clearance_s -> IN_WINDOW:
   grant SkillEvent.skill(key, group, HAZARD, 15) via FlowEconomy.grant (validator grants before
   `_decide_queued`), reason `granted` (accepted, paid > 0 or partial), `meter_full_combo_only` (accepted, 0
   paid), `duplicate` (key already in ledger); EARLY/LATE -> `outside_window`; else slide not low ->
   `not_cleared`; dodge with `lanes.has(motion.lane_to)` -> `not_cleared`. Log outcomes `perfect_dodge` /
   `perfect_slide` with opportunity id, start tick, last safe tick (new SkillLogEntry fields).
   Key = SkillActionId(race, slot, opp id, action code 1 dodge / 2 slide).
6. State: `SkillState` (scripts/flow) in `RacerState.skills` after `flow`: count s32, per entry opp id s64,
   start tick s64, last safe s64, verdict u8, resolved u8 (26 bytes); bound 4096; read_from refuses bad
   verdicts/duplicates. Empty = 4 bytes -> racer 274, snapshot 335 (1 racer) / 1181 (4). SNAPSHOT_VERSION 3:
   re-pin race pins (test_race_determinism, test_recorded_scripts, tests/app/test_scripted_race_runs
   HEADLESS_FINAL_HASH, test_flow_state sizes/version) with old/new values in COMMANDS.md.
7. Event: FlowChange.Kind.PERFECT_ACTION appended; RaceEvents.PERFECT_ACTION (&"perfect_action") appended to
   ORDER and FLOW_TYPES; magnitude = opp id, tag perfect_dodge/perfect_slide; the validator keeps its own
   changes list per racer tick; race `_add_flow_events` reads both. Update test_race_events catalogue +
   ARCH 4.16 block.

## Next action (in order)
1. Code: FlowConfig + .tres; SkillLogEntry fields; SkillState; SkillActionValidator; FlowChange/RaceEvents;
   RaceCourse.opportunity_set; RacerState.skills; RaceSimulation wiring (validator built at setup with the
   hazard field and params, run after harm/crash and before `_decide_queued`, SNAPSHOT_VERSION 3).
2. Tool write_opportunities.gd -> .tres; reference from greybox_course.tres; import.
3. Suites tests/flow: test_perfect_windows.gd (hand formula: dodge m* = floor(t_s - (J-1) - f_lat), t_s =
   (B0 - hl - s0)/(v dt), J = first j with 2.2 j/L >= 1.3; slide T_ls = floor(t_s); scheduled blocker via
   solving front = B0(t) per tick), test_perfect_rules.gd (reasons, events, E1/E2/E3, payment after clearance),
   data test for opportunities; windows tool `tests/flow/windows_tool.gd` -> WINDOWS.md; full window sweep in
   LONG_TESTS. Re-pins, docs (FLOW_SYSTEM, ARCH 4/5, TD-048, status row), run_msec after.
