# FLOW system

_Written by task `02-flow-meter-boost` on 2026-12-25 (Phase 02). This is the living document `FLOW_SYSTEM.md` that
MASTER 16 requires ("Required living project docs"). It describes the FLOW economy as it is built: the meter, the
combo, reward groups and caps, the ledger, boost and Overdrive, the speed sources, the crash and finish rules, the
bytes and the snapshot, the events, the skill log and the test entry point. Each rule names its clause of
`Fourward_Development_Pack_V5_3/01_FLOW_AND_MOVEMENT.md` (**01** below, quoted word for word), its tunable and its
test. Decisions: `docs/TECHNICAL_PLAN.md` TD-044 to TD-047. Plan: `docs/plans/PHASE_02.md` sections 3, 4.3 and
4.4. Classes and their declarations: `docs/ARCHITECTURE.md` section 4.22. The outputs of the task are in
`development/autonomy/evidence/02-flow-meter-boost/COMMANDS.md`. Each later task of Phase 02 extends this document
(plan section 3 item 6): the sources of tasks `02-perfect-dodge-slide`, `02-powerstep-chain` and
`02-trick-landing`, and the read-out of task `02-flow-hud-feedback`._

_Extended by task `02-powerstep-chain` on 2026-12-25: section 15 (Powerstep: the skid, the qualified transition,
the chain, the cashout, the lockout and both cashout variants; TD-049) and the Powerstep lines of sections 0, 1,
3, 6 to 10, 12 and 13. Its outputs are in `development/autonomy/evidence/02-powerstep-chain/COMMANDS.md`._

_Extended by task `02-trick-landing` on 2026-12-25: section 16 (the marked launch: the ramp, the trick and landing
windows, the airborne priority of `JUMP_CONTEXT`, the landing penalty; TD-050) and the launch lines of sections 0,
1, 8, 9, 12 and 13. Its outputs are in `development/autonomy/evidence/02-trick-landing/COMMANDS.md`._

_Extended by task `02-skill-gate-suites` on 2026-12-25: section 17 (the skill guards E1 to E5 of gate criterion G1
and the recovery with FLOW of G3: each guard as applied and where it is proven). No rule of sections 1 to 16
changed. Its outputs are in `development/autonomy/evidence/02-skill-gate-suites/` (**SG** below): `COMMANDS.md` and
the guard tool log `skill_guards.jsonl`._

_Extended by task `02-skilled-vs-safe` on 2026-12-26: section 18 (gate criterion G2: the safe and the skilled script,
their pilot, the comparison tool and its result) and the cashout lines of sections 0, 12, 13 and 15.6, now confirmed
by TD-051. No rule of sections 1 to 17 changed. Its outputs are in
`development/autonomy/evidence/02-skilled-vs-safe/COMMANDS.md`; the balance numbers in `docs/BALANCE_NOTES.md`._

_Extended by task `02-flow-hud-feedback` on 2026-12-26: section 19 (the feedback: the FLOW panel, the callouts, the
Powerstep, boost and Overdrive effects, the camera feedback, the reduced flags and the developer read-out; TD-052 to
TD-055) and the row of section 13. No rule of sections 1 to 18 changed. Its outputs are in
`development/autonomy/evidence/02-flow-hud-feedback/`._

_The sounds of the FLOW events exist since task `02-flow-audio-cues` of 2026-12-26 (TD-056; `scripts/audio`,
`resources/audio/feedback_cues.tres`, `tests/audio/test_audio_cues.gd`); that task did not extend this document,
which KI-072 recorded and task `03-rail-grinding` closes here. Its cues, each played only for a confirmed event or
state of the local racer (`AudioCueRouter`): `perfect_dodge`, `perfect_slide`, `trick` and `clean_landing` (a
`perfect_action` with the tag `perfect_dodge`, `perfect_slide`, `trick` or `perfect_landing`); `powerstep`,
`hyperstep` and `gold_step` (`powerstep_qualified` by tier); `cashout` (`powerstep_cashout`); `combo_tier`, one
recipe raised in pitch per tier (a `combo_changed` with the tag `step` that raises the tier); `boost` and
`overdrive` (`boost_started`, `overdrive_started`); `ready` and `overdrive_ready` (the readiness of the meter
becomes READY or OVERDRIVE READY); and `hit` (`hit`). They are 13 cues and the combo cue once per tier, 18 streams,
synthesised at run time. A refused grant plays nothing. What a person hears is unverified (KI-007). The cues as
part of the design: `docs/GAME_DESIGN.md` section 15._

_Extended by task `03-rail-grinding` on 2026-12-30 (Phase 03): section 20 (rails: the entry volume and the snap, the
ride, the grind hop, rail transfers, technical connectors, the rail grind of 10 and the perfect route transition of
20; TD-058) and the rail lines of sections 0, 1, 8, 9, 10, 12, 13 and 16.4; the paragraph above and the row of
section 13 close KI-072. No rule of sections 2 to 7, 11, 14, 15 and 17 to 19 changed. Its outputs are in
`development/autonomy/evidence/03-rail-grinding/` (`COMMANDS.md`, `RAIL_WINDOWS.md`)._

_Repaired by task `03-rail-grinding-fix1-1` on 2026-12-31 (review finding REV-03-rail-grinding-1): a lane press
that misses the window of a rail transfer is a record of that transfer in every tick, also in the tick in which the
racer leaves its rail at the designated end or by a hit (sections 20.1, 20.5, 20.11 and 20.12). No rule and no byte
of the state changed. Its outputs are in `development/autonomy/evidence/03-rail-grinding-fix1-1/` (`COMMANDS.md`,
`repro_before.md`, `repro_after.md`)._

_Extended by task `03-slipstream` on 2026-12-31 (Phase 03): section 21 (the slipstream: who drafts, the delay, the
accrual, the cap of an encounter and its renewal, the passive path, the events and reasons, the state in the bytes
of a race with rivals, the guards D1 to D6; TD-059) and the slipstream lines of sections 0, 1, 2, 8, 9, 10, 12 and
13. No rule of sections 3 to 7, 11 and 14 to 20 changed, and no byte and no hash of a race of one racer. Its
outputs are in `development/autonomy/evidence/03-slipstream/COMMANDS.md`._

_Extended by task `03-traversal-feedback` on 2027-01-01 (Phase 03): section 22 (the traversal feedback: the GRIND,
RAIL TRANSFER and ROUTE TRANSITION callouts, the rail lean and the grind sparks, the draft indicator, the mapped
progress of the HUD, the grind and draft lines of the read-out, and the FLOW effects of a racer in three
multimeshes; TD-064), the rail rows of section 19.3 and the feedback lines of sections 13, 20.7, 20.12 and 21.9.
Presentation only: no rule, no byte and no hash changed. Its outputs are in
`development/autonomy/evidence/03-traversal-feedback/` (`COMMANDS.md`, `CAPTURES.md`)._

_Extended by task `03-traversal-audio-cues` on 2027-01-01 (Phase 03): section 23 (the traversal cues: grind start,
the bounded grind loop, rail transfer, route transition and a quiet draft start; TD-065) and the cue lines of sections
13, 20.7, 20.12, 21.9 and 22.8. Presentation only: no rule, no byte and no hash changed. Its outputs are in
`development/autonomy/evidence/03-traversal-audio-cues/` (`COMMANDS.md`, `CUES.md`)._

**State.** Built in Phase 02 and extended in Phase 03; this file states no gate result. **Five sources of FLOW
exist on the greybox course: the perfect dodge and the perfect
slide** of task `02-perfect-dodge-slide` (section 14; TD-048), **the Powerstep** of task `02-powerstep-chain`
(section 15; TD-049) **and the aerial trick and the perfect landing** of the one marked launch of task
`02-trick-landing` (section 16; TD-050), decided inside `RaceSimulation.step` on the 41 skill opportunities and the
one launch of the greybox course. **Two more sources exist in the simulation since task `03-rail-grinding`: the rail
grind and the perfect route transition** (section 20; TD-058). No rail and no technical connector is authored on
the greybox course, so the playable race does not pay them yet: they are proven on the fixture course of
`tests/race/rail_kit.gd` until the templates of task `03-segment-templates` carry rails. **The first passive
source exists since task `03-slipstream`: the slipstream** (section 21; TD-059), which pays a racer that drafts a
rival in every race with more than one racer: today the races of the capture fixtures and of the stress corridor,
whose rivals run recorded scripts. The playable race of the application has one racer (`RaceScreen`), so it has no
rival, pays no draft and is unchanged, to the bit, until rivals join it (AI in Phase 04, players in Phase 05). The
guards of gate
criteria G1 (zero FLOW from weaving and spam, E1 to E5) and G3
(recovery with FLOW) hold on the tree of task `02-skill-gate-suites` (section 17).
The economy itself was proven by grants fed through the test entry point of section 11 (task
`02-flow-meter-boost`). The playable race of the application runs the economy with the defaults of `FlowConfig`;
a player who dodges or slides on the last 0.20 s before a hazard now earns FLOW there, and a dodge with E held in
the last 0.40 s before it charges a Powerstep chain that a release of E cashes out. **The default cashout variant
(the mini-turbo of 01) is confirmed by TD-051**, from the A/B of 06 experiment 2 that task `02-skilled-vs-safe` ran
(section 15.6). Gate criterion G2 (a skilled run beats a safe run) is measured by the tools of section 18.

## 0. Where the code is

| Part | Where | Notes |
|---|---|---|
| The rules | `scripts/flow/flow_economy.gd` (`FlowEconomy`) | Built once per race at set-up, with the durations converted once for the tick rate of the race |
| The FLOW state of one racer | `scripts/flow/flow_component.gd` (`FlowComponent`), `reward_group.gd` (`RewardGroup`), `boost_state.gd` (`BoostState`), `powerstep_state.gd` (`PowerstepState`, section 15) | `RacerState.flow`; part of the canonical bytes and of the state hash (section 8) |
| The skill sources | `scripts/flow/skill_action_validator.gd` (`SkillActionValidator`), `skill_opportunity.gd`, `skill_opportunity_set.gd`, `skill_state.gd`; `launch_opportunity.gd`, `launch_state.gd`, `launch_judge.gd` (`LaunchJudge`) | The perfect actions (section 14), the qualified transitions of the Powerstep (section 15), the trick and the perfect landing of the marked launch (section 16; the ramp itself is ground of `scripts/movement`) |
| The rails | `scripts/flow/grind_judge.gd` (`GrindJudge`, owned by `SkillActionValidator`); the data and the ride in `scripts/movement`: `grind_rail.gd` (`GrindRail`), `rail_transfer.gd` (`RailTransfer`), `rail_field.gd` (`RailField`), `grind_state.gd` (`GrindState`), `route_connector.gd` (the technical connector), `movement_integrator.gd` | The rail grind and the perfect route transition (section 20; TD-058). `RacerState.grind`; `RaceCourse.rails`, `rail_transfers` |
| The slipstream | `scripts/flow/slipstream_judge.gd` (`SlipstreamJudge`, owned by `RaceSimulation`), `draft_state.gd` (`DraftState`) | The draft of a rival as passive FLOW (section 21; TD-059). `RacerState.draft`; in the canonical bytes of a race with more than one racer |
| One grant | `scripts/flow/skill_event.gd` (`SkillEvent`) | Plain data that a source hands to the economy |
| One change for an event | `scripts/flow/flow_change.gd` (`FlowChange`) | The race turns each into a `RaceEvent` (section 9) |
| The skill log | `scripts/flow/skill_log.gd` (`SkillLog`), `skill_log_entry.gd` (`SkillLogEntry`) | Part of no state and of no hash (section 10) |
| The tunables | `scripts/flow/flow_config.gd` (`FlowConfig`); data `resources/flow/flow_config.tres` | Section 12; `RaceSetup.flow` (null means the defaults of the script) |
| The race | `scripts/race/race_simulation.gd`, `race_setup.gd`, `racer_state.gd`, `race_events.gd` | The FLOW part of a tick (section 1), `submit_skill_event` (section 11) |

`scripts/flow` is a folder of the simulation layer S. It sits between `movement` and `race` (rule R12;
`docs/ARCHITECTURE.md` sections 1.2 and 3). It has no node, no scene, no clock, no device and no random source,
and every reward is decided inside `RaceSimulation.step` (plan section 3 item 2). `tests/architecture` scans the
folder for R1, R2, R5 and R12; each check has a negative fixture (`tests/architecture/fixtures/flow_layer`).

## 1. The FLOW part of a tick (TD-044 item 2)

Each racer, in slot order, inside the racer loop of `RaceSimulation.step` (TD-033 item 3):

| Step | What happens | Code |
|---|---|---|
| a | The grace of the combo runs down by one tick. When it reaches 0 the combo expires (section 2) | `FlowEconomy.before_movement` |
| b | The common cooldown and the Powerstep lockout run down by one tick; a Powerstep chain whose gap ran out expires (section 15.4) | `before_movement` |
| c | A BOOST press is judged (section 5), then a release of E (section 15.5) | `before_movement` |
| d | A `JUMP_CONTEXT` press of a racer whose launch is open goes to the windows of the launch first; a press that one takes is removed from the input of the movement (section 16.4). The press of a racer that is on a rail is not offered to them: it is the grind hop of the movement (section 20.4). The movement runs over the ramps and the rails of the course with the speed scale of the racer times its strongest active multiplier, times the speed commitment of a skid while it applies (sections 6 and 15.2), on a rail at most at the cap of the rail (section 20.3) | `SkillActionValidator.take_air_press`, `MovementIntegrator.step_on_course` |
| e | If this movement reports a hit or a fall, the crash rules apply (section 7) | `FlowEconomy.crash` |
| f | The validator judges the skill actions of the tick and resolves the open attempts: a skid starts, a perfect action or a qualified transition is granted (sections 14 and 15); then an open launch is resolved (a hit or a fall closes it, a landing pays the trick and judges the landing) and a take-off opens one (section 16). Then, on a course with a rail or a technical connector, the rail events of the tick are judged: an undecided exit and an open transition are closed or paid, a completed transfer and an end on the ground are paid, a crossing of a technical connector is judged (section 20). Then the queued grants of the test entry point for this racer are decided, in the order of submission (sections 2 to 4) | `SkillActionValidator.after_movement`, `after_launch`, `after_grind`, `FlowEconomy.grant` |
| g | The skid counts down. A running mini-turbo counts down; in its last tick it ends and the lockout starts. A running boost or Overdrive counts down; in its last tick it ends, and the cooldown starts | `FlowEconomy.after_movement` |
| h | If the racer crossed the finish gate in this tick, its transient FLOW state is reset (sections 7 and 15.4), an open launch closes unpaid (section 16.5), and so do an undecided exit from a rail, an open route transition and the grind of a racer that is still on a rail (section 20.6) | `FlowEconomy.finish`, `SkillActionValidator.finish_launch`, `finish_grind` |

A grant is decided after the movement because a source of Phase 02 rewards a clearance that the movement of the
tick decides. 01 "Perfect actions": "Rewards are granted only after successful clearance/landing, not at button
press." A racer that has finished has no FLOW turn: it takes no input, so no press is judged, and a grant for it
is refused with `finished`. Nothing of FLOW runs in the countdown or after the race has ended. The countdown drops
every press (TD-033), and a grant queued in either phase is refused with `not_racing`. Test: the order of steps a
to h shows in the events of one tick (`tests/flow/test_flow_state.gd`,
`test_the_events_of_a_tick_follow_the_catalogue_with_increasing_ids`) and in the tests of sections 2, 5 and 7.

**After the loop of the racers** (task `03-slipstream`; section 21.1), in a racing tick of a race with more than
one racer: the slipstream of every racer is decided from the motions of all racers as they are after the tick, and
a draft that has lasted its delay is paid through the passive path of `FlowEconomy.grant`
(`RaceSimulation._judge_drafts`, `SlipstreamJudge`). It is the one FLOW decision outside steps a to h: a draft needs
the place of the rival after its movement, whatever the slots of the two are. The ranking follows it.

## 2. The combo (01 "FLOW economy")

01: "A qualifying skill action increments consecutive combo, and multiplies its eligible gain using the tier
**before** the increment. Initial tier proposal x1 for 0–2 prior events, x2 at 3–5, x3 at 6–8, x4 at 9–11, x5 at
12+; cap at x5. Test x2 or x3 cap as safer fallback. Example: at combo 3, a perfect slide adds 30 FLOW before
opportunity cap. Combo grace initially 5 s of race simulation time, pauses only offline; tune to track spacing,
expires without new qualifying event." And: "Passive pickup/draft does not increase combo."

- **Qualifying event.** The first accepted skill grant of a reward group (section 3). It steps
  `FlowComponent.combo_count` by one and restarts the grace. Later grants of the same group step nothing.
- **Tier.** `FlowEconomy.tier_multiplier(prior)` counts the entries of `combo_tier_starts` (0, 3, 6, 9, 12) that
  are at or below the number of prior qualifying events. The result is at least 1 and at most
  `combo_multiplier_cap`. A group takes the tier of the combo **before** its own step and keeps it for every grant
  of the group (`RewardGroup.multiplier`).

  | Prior qualifying events | 0–2 | 3–5 | 6–8 | 9–11 | 12+ |
  |---|---|---|---|---|---|
  | Tier (cap x5) | x1 | x2 | x3 | x4 | x5 |
  | A base-10 grant pays | 10 | 20 | 30 | 40 | 40 (group cap) |
  | A base-15 grant pays | 15 | 30 | 40 (group cap) | 40 | 40 |

  The example of 01 is the base-15 grant at combo 3: 15 × x2 = 30.
- **Cap as data.** `combo_multiplier_cap` is 5. A value of 3 or 2, the fallbacks of 01 and 06, stops the tier
  there. Any value from 1 to the number of tiers is valid data (`FlowConfig.problems()`).
- **Grace.** G = `seconds_to_ticks(combo_grace_seconds)`: 300 ticks at 60 ticks per second and 600 at 120. A
  qualifying event in tick T sets `grace_ticks_left` to G. Step a of each tick lowers it by one, so the combo
  expires in step a of tick T + G, before that tick's grants are decided. A grant in tick T + G − 1 renews the
  combo. A grant in tick T + G finds it expired and starts a new combo at x1. The expiry publishes
  `combo_expired` with the combo that expired, and the log records `combo_expired` / `grace_ended`. The grace is
  counted in stepped race ticks, so it runs only while the race is stepped. It does not run in the countdown,
  and it is cleared at the finish. `grace_ticks_left` is above 0 exactly while the combo is.
- **Passive gain.** A grant of kind `PASSIVE` (a token, from Phase 04) is never multiplied, never steps the combo
  and never touches the grace. Since task `03-slipstream` a draft point is such a grant (section 21.4):
  `tests/flow/test_slipstream_rules.gd` compares the combo and the grace of a drafting racer with those of a twin
  without a rival in every tick (guard D4).
- **Resets.** A crash (section 7), an Overdrive (section 5) and the finish (section 7) set the combo and its grace
  to 0 and publish `combo_changed` with 0. A normal boost keeps both. 01: "Combo remains on normal boost; full
  Overdrive consumes combo in V2 baseline."

Tests: `tests/flow/test_flow_combo.gd` at 60 and at 120 ticks per second. It covers every tier for 0 to 14 prior
events with base 10 and base 15 (the payment is `min(base × tier, 40)`, the multiplier is logged), the example of
01, the cap set to x3 and to x2 by data, the expiry exactly G ticks after the event and not one tick earlier
(with a grant in the last tick of the grace and one in the tick of the expiry), and passive gain.

## 3. Reward groups, caps and the meter (01 "FLOW economy", "Prevent double-dipping")

01: "Within same hazard clear, Powerstep and perfect dodge/slide share a reward group: grant highest eligible base
FLOW, increment combo once, while Powerstep may gain one chain charge. A ramp trick and landing may both qualify
only if distinct authored action windows and IDs; cap shared launch/landing group base gain at 25. Per-hazard total
FLOW after multiplier capped at 40, configurable. No reward when meter full except combo progress within actual
opportunities." And: "One race-local meter, 0–100."

- **The group of a grant.** A skill `SkillEvent` names its reward group (`group_id` from 0: the opportunity family
  of the course) and the kind of the group: `HAZARD` (one hazard clear) or `LAUNCH` (a ramp trick and its
  landing). The first grant of a group creates its `RewardGroup` with the tier of section 2.
- **What a group pays in all.** A `HAZARD` group pays its highest base times its multiplier. A `LAUNCH` group pays
  the sum of its bases, at most `launch_group_base_cap_flow` (25), times its multiplier. Either kind pays at most
  `group_cap_flow` (40) after the multiplier.
- **What one grant pays.** The amount by which the group's total exceeds what the group has already credited
  (`RewardGroup.credited_flow`), clipped at the top of the meter. In order: the amount due is
  `max(0, base × multiplier − credit)`. For a `LAUNCH` group whose summed base exceeds 25, the amount due is at
  most `max(0, 25 × multiplier − credit)`. Every group then caps it at `max(0, 40 − credit)`. The credit rises by
  the amount due, and the meter by `min(due, meter_max_flow − meter)`.
- **A full meter.** The meter never exceeds `meter_max_flow` (100). At 100 a grant pays 0 but is still accepted:
  its key enters the ledger (section 4), and as the first grant of its group it still steps the combo and
  restarts the grace ("No reward when meter full except combo progress"). The credit of the group counts what the
  full meter cut off, so a later grant of the group cannot recover it (TD-044 item 4).
- **Reasons.** Each accepted grant has one reason: the tag of its `flow_granted` event and the reason of its log
  record. The reason names the last rule that made the payment smaller than base × multiplier:

  | Reason | Meaning |
  |---|---|
  | `paid` | All of base × multiplier was paid |
  | `shared` | Less, because the group had already paid part of it (a later grant of a hazard group) |
  | `capped` | Less, because of the launch base cap of 25 or the group cap of 40 |
  | `meter_full` | Less or nothing, because the meter reached 100 |

- **Worked cases** (each is a check of `tests/flow/test_flow_caps_ledger.gd`). A hazard group at x1 with a
  Powerstep of 10 and then a perfect dodge of 15 pays 10 and then 5 (`shared`): 15 in all, with one combo step. In
  the other order it pays 15 and then 0. A launch group at x1 with a trick of 10, a landing of 15 and a third grant
  of 10 pays 10, 15 and 0 (`capped`): 25 in all. A single launch base of 30 pays 25. At x2 the trick and the landing
  pay 20 and 20: the group cap of 40 comes before the launch cap of 50. At x5 a single base-15 grant pays 40
  (`capped`), and the next grant of its group pays 0. At 95 FLOW a base-10 grant pays 5 (`meter_full`).
- **The Powerstep in the race** (section 15.3). The validator decides the perfect dodge of an attempt before its
  Powerstep, in the same tick and group: when both qualify the group pays 15 and then 0 (`shared`), with one combo
  step; when only the Powerstep qualifies it pays 10.

Tests: `tests/flow/test_flow_caps_ledger.gd` at both rates. `test_a_hazard_group_pays_its_highest_base_once_and_steps_the_combo_once`
covers the highest base and the one combo step. `test_a_group_never_pays_more_than_40_after_the_multiplier` covers
groups of 15, 10, 15 and of 10, 15, 10 for 0 to 14 prior events. `test_a_launch_group_never_pays_more_than_25_base`
and `test_the_meter_stops_at_100_and_a_full_meter_still_steps_the_combo` cover the rest.

## 4. The ledger of paid keys (01 "Prevent double-dipping")

01: "skill reward events have stable `(race, player, opportunity, action)` IDs, plus per-opportunity family." And
in "Acceptance tests": "Same hazard can't award multiple duplicate events, even after respawn/replay or
retransmitted packets."

- **Key.** `SkillEvent.key` is `SkillActionId.key()` of the reward: race, racer slot, opportunity and action
  (`scripts/core`, TD-029).
- **The key is consumed when the grant is decided.** An accepted grant puts its key into
  `FlowComponent.ledger_keys`, with its group in `ledger_groups` (`NO_GROUP`, −1, for a passive grant). This holds
  also when the grant paid nothing because the meter was full. So a replay, a respawn or a resent grant can never
  pay the key later, not even after a boost has emptied the meter (TD-044 item 4).
- **Duplicate.** A grant whose key is in the ledger pays nothing, changes nothing but the log, and is logged as
  `refused` / `duplicate` with its key and tick. This holds whatever group, kind or base the grant carries.
- **Other refusals.** Checked before anything is paid, in this order:

  | Reason | When | Decided by |
  |---|---|---|
  | `invalid` | No grant; a key that is no `SkillActionId` key; a negative base; a kind that does not exist; a skill grant without a group or with a kind of group that does not exist, or that names a group already seen with the other kind | `FlowEconomy` |
  | `wrong_racer` | A key of another race or of another racer | `FlowEconomy` |
  | `duplicate` | The key is in the ledger | `FlowEconomy` |
  | `ledger_full` | The ledger already holds `FlowComponent.MAX_LEDGER_ENTRIES` (4,096) keys | `FlowEconomy` |
  | `not_racing` | The race is in its countdown or has ended | `RaceSimulation` |
  | `finished` | The racer has crossed the finish gate | `RaceSimulation` |
  | `no_such_racer` | The race has no racer in that slot | `RaceSimulation` |

- **The bound.** 4,096 keys is far above the opportunities of one race. `FlowComponent.read_from` refuses bytes
  that hold more (section 8).

Tests: `tests/flow/test_flow_caps_ledger.gd` (`test_a_key_in_the_ledger_pays_nothing_and_is_logged_as_duplicate`,
`test_every_malformed_or_foreign_grant_is_refused_with_its_reason`,
`test_the_race_refuses_grants_outside_racing_with_their_reasons`) and `tests/flow/test_flow_state.gd`. The state
suite covers a restore and a replay of 30 ticks that pay no key twice, with the grants of the first half sent
again and refused as `duplicate`.

## 5. Boost and Overdrive (01 "Boost and Overdrive")

01: "Shift activates a boost only when enough FLOW and no boost/cooldown is active. Normal boost: 40–99 FLOW, spend
40, +20% speed for 1.5 s. Full 100: activate Overdrive, spend all 100, +25% for 1.8 s, reset combo [...] Initial
common post-boost cooldown 0.5 s. No passive invulnerability or automatic obstacle clearing." And: "avoid stacking
durations by repeated triggers."

- **Input.** The `BOOST` bit of `InputFrame`, which the input map gives to Shift (TD-035). A press, not a hold:
  `InputFrame.has_pressed(BOOST)`.
- **Judged in step c**, before the movement of the tick, in this order of checks:

  | Check | Outcome | Log record |
  |---|---|---|
  | A boost runs | Refused | `refused` / `boost_active` |
  | An Overdrive runs | Refused | `refused` / `overdrive_active` |
  | The tick began in the cooldown | Refused | `refused` / `cooldown` |
  | The racer is in a recovery | Refused (a plan rule, TD-045 item 5: the pack names none) | `refused` / `recovering` |
  | Meter ≥ `overdrive_threshold_flow` (100) | Overdrive: spend `overdrive_spend_flow` (100); the combo and its grace become 0 | `activated` / `overdrive` |
  | Meter ≥ `boost_threshold_flow` (40) | Boost: spend `boost_spend_flow` (40); the combo and its grace are kept | `activated` / `boost` |
  | Otherwise (below 40) | Refused | `refused` / `not_enough_flow` |

  A refused press changes neither speed nor FLOW, only the log.
- **Timeline** (TD-045 item 5). D = `seconds_to_ticks(boost_seconds)` (90 ticks at 60, 180 at 120) for a boost,
  or `seconds_to_ticks(overdrive_seconds)` (108 at 60, 216 at 120) for an Overdrive. C =
  `seconds_to_ticks(boost_cooldown_seconds)` (30 at 60, 60 at 120). For a press accepted in tick P:

  | Ticks | State | A press there |
  |---|---|---|
  | P to P + D − 1 | The multiplier drives the movement. In step g of P + D − 1 the boost ends (`boost_ended` or `overdrive_ended`, tag `expired`) and `cooldown_ticks_left` becomes C | Refused: `boost_active` or `overdrive_active` |
  | P + D to P + D + C − 1 | Cooldown; step b counts it down | Refused: `cooldown` |
  | P + D + C on | Free | Judged again |

  Repeated presses therefore never extend a duration. A boost that a crash or the finish ends starts the same
  cooldown (section 7).
- **No protection, no clearing.** The movement does not know that a boost runs. A boost protects from no hit and
  clears no obstacle, and a hit during it ends it (section 7). Nothing starts a boost but a press.
- **Events.** `boost_started` or `overdrive_started` with the FLOW spent (tag `boost` or `overdrive`). An
  Overdrive at a combo above 0 also publishes `combo_changed` with 0 and the tag `overdrive`.

Tests: `tests/flow/test_flow_boost.gd` at both rates, on a course without hazards:
`test_boost_at_39_flow_changes_nothing`; `test_boost_at_40_and_at_99_spends_40_for_its_duration_and_keeps_the_combo`;
`test_boost_at_100_starts_overdrive_which_spends_100_and_resets_the_combo`. Two more tests,
`test_presses_during_a_boost_and_its_cooldown_change_nothing_and_never_extend_it` and
`test_presses_during_overdrive_change_nothing_and_never_extend_it`, press in every tick and compare the result with
a race that presses only where a press is accepted. The speed, FLOW and the state hash are equal. Every refusal is
logged with its reason. The `recovering` refusal is shown by `tests/flow/test_flow_crash.gd`.

## 6. Speed sources (01 "Boost and Overdrive"; TD-045)

01: "Speed bonuses from Powerstep, boost, pads and card effects resolve using strongest active speed multiplier,
not unrestricted multiplication; cap effective forward speed at supported maximum. [...] When one effect ends, any
remaining legal effect applies".

- **Strongest multiplier.** `FlowEconomy.active_multipliers(flow)` lists the multipliers of the FLOW sources that
  are active in the tick: `boost_multiplier` (x1.20) of a boost, or `overdrive_multiplier` (x1.25) of an Overdrive,
  and the mini-turbo of a Powerstep cashout (x1.08, x1.15 or x1.25 by its tier; section 15.5).
  `FlowEconomy.strongest_multiplier` takes the largest value, or 1.0 if none is above 1.0; a value that is not a
  finite number counts as none. Sources never multiply with each other. `FlowEconomy.speed_multiplier(flow)` gives
  the same value without building the list, times the speed commitment of a skid while it applies (x0.97,
  `FlowEconomy.commitment_factor`; section 15.2). The list is built from the state in every tick, so when the
  strongest source ends, the strongest remaining one applies from the next tick on.
- **The cap.** The race hands `scale × strongest` to `MovementIntegrator.step_on_course`. `scale` is the racer's
  value of `RaceSetup.speed_scales`: a test value, no FLOW source, empty meaning 1.0. The integrator is unchanged
  from Phase 01. Its target speed is `min(base_speed × multiplier, speed_cap)` with `speed_cap_mps` 18 m/s of
  `MovementConfig`, and it clamps the result to the cap. The effective forward speed therefore never exceeds 18 m/s.
  At the base speed of 12 m/s a boost targets 14.4 m/s and an Overdrive 15.0 m/s. At a scale of 1.4 (16.8 m/s)
  both meet the cap.
- **Eased acceleration.** A change of the multiplier changes only the **target** speed. The eased approach of
  TD-028 item 8 runs unchanged towards it: up when a boost starts, down when it ends. The speed of a tick is never
  set directly.
- **`speed_scales` replaces `speed_multipliers`** of Phase 01 (TD-045 item 4). The users of the old field in
  `tests/race` set the new one with the same values and the same meaning. A finished racer still gets the
  multiplier 0 (TD-033 item 3).

Tests: `tests/flow/test_flow_speed.gd` at both rates.
`test_the_strongest_active_multiplier_applies_and_the_next_one_when_it_ends` covers the rule on lists of sources,
with a weaker third source standing in for the mini-turbo. `test_the_race_speed_eases_to_base_times_scale_times_the_multiplier_under_the_cap`
compares every tick of a boost and of an Overdrive, and of the 1.5 s after it, with the eased approach, at the
scales 1.0 and 1.4. `test_random_sequences_at_60_ticks_per_second_never_exceed_the_cap` and its counterpart at 120
run 200 seeded random sequences of grants and BOOST presses per rate, from random starts, each of 0.5 s on one of
eight speed scales; the speed stays at or below 18 m/s and the meter inside 0 to 100.
`test_long_random_sequences_never_exceed_the_cap` (behind `--long`) runs 1,000 sequences of 2 s per rate. The
former users of `speed_multipliers` pass: `tests/race/test_race_simulation.gd`, `test_race_progress.gd` and
`test_recorded_scripts.gd`. Since task `02-powerstep-chain` the first test also checks written-out values of a
mini-turbo of each tier beside each boost kind and of the commitment, and the fast path against
`strongest_multiplier(active_multipliers) × commitment_factor` for all 48 combinations of boost kind, tier 0 to 3
and skid ticks 0, 1, C and C + 1; the random starts also draw a mini-turbo of tier 0 to 3 part of the way
through, a lockout without one and a skid, and the sequences must see a `mini_turbo_ended`;
`test_a_mini_turbo_beside_a_boost_eases_to_the_strongest_and_then_to_the_one_left` follows every tick of a Gold
Step mini-turbo with half its ticks beside a fresh boost (x1.25, then x1.2, then x1) and of a tier-1 mini-turbo
beside an Overdrive with 20 ticks left (x1.25, then x1.08, then x1), at the scales 1.0 and 1.4, with each end
event in the last tick of its source.

## 7. Crash, finish, race restart and rematch (TD-046)

01 "FLOW economy": "A crash resets combo and removes 50% current FLOW, no punishment for safe actions except combo
timeout. Finish, respawn, race restart and rematch reset transient state as specified; respawn from crash does not
double deduct." Plan section 4.3: "**Crash** means every hit and every fall (minor, major, fall): each resets the
combo, removes 50 % of the current FLOW once per recovery (a fall's respawn does not deduct again), discards the
Powerstep chain and its charge, and ends a running boost or mini-turbo; there is no invulnerability from boosting".

- **When.** In step e of the tick in which the movement of the racer reports `HIT_MINOR`, `HIT_MAJOR` or `FELL`
  (TD-031). The integrator reports a hit or a fall only when a recovery starts. No proxy affects a racer in a
  recovery or in the protection after it. So the deduction happens once per recovery. The respawn of a fall, the
  placement at the anchor in the tick of the fall (TD-031 item 6), belongs to that recovery and deducts nothing
  more; neither does the end of a recovery.
- **What.** The combo and its grace become 0 (`combo_changed` 0). A running boost or Overdrive ends, and the
  cooldown starts as after any end (`boost_ended` or `overdrive_ended`). The meter keeps
  `floor(meter × (100 − crash_deduction_percent) / 100)` in whole numbers (`flow_lost` with the FLOW taken). Each
  event of the crash carries the tag of the recovery (`minor`, `major` or `fall`), and the log records `crash` with
  that reason and the FLOW taken.
- **Rounding.** With 50 %, 81 keeps 40 and loses 41; 1 keeps 0; 0 loses nothing (no `flow_lost`, but the crash is
  still logged). The rounding never keeps more than half, so a crash never costs less than the 50 % of 01, and the
  arithmetic is exact at both rates.
- **The Powerstep** (task `02-powerstep-chain`, TD-049). In the same step e the chain and its charge are
  discarded (`chain_expired` with the charge, and a `chain_expired` record of the log), a running mini-turbo ends
  (`mini_turbo_ended` with its tier) and its lockout starts, and a running skid ends with its commitment; each
  event carries the tag of the recovery. The order of the events is the catalogue's: the hit or the fall,
  `combo_changed`, `boost_ended`, `flow_lost`, `chain_expired`, `mini_turbo_ended`. A respawn belongs to its fall
  and discards nothing more. An open Powerstep attempt ends as `hit` (section 15.3), and a lane change with E held
  in the tick of the hit starts no skid and is recorded as `hit`.
- **A press in the tick of a hit** is judged before the hit (step c before step e): the boost starts, spends its
  FLOW and ends in the same tick. A release of E in that tick is also judged first: its mini-turbo starts and the
  crash ends it in the same tick, and its lockout starts.
- **Finish.** In step h of the tick in which the racer crosses the finish gate: the combo and its grace become 0
  (`combo_changed` 0, tag `finished`), a running boost or Overdrive ends with the tag `finished`, and the cooldown
  is cleared. The chain is discarded and a running mini-turbo ends, both with the tag `finished`; the lockout and
  the skid are cleared and E counts as up. The meter, the ledger and the groups are kept: they are facts of the
  race that results may show.
- **Race restart and rematch.** A new race is a new `RaceSimulation.setup`, as the restart of the race screen and
  every race of a match are. Every racer starts with an empty FLOW state (meter 0, combo 0, empty ledger and
  groups, no boost, no cooldown), and the skill log is empty. Nothing of FLOW carries into the next race, as the
  meter is race-local (01). The keys hold the race id, and `restore` refuses a key of another race.

Tests: `tests/flow/test_flow_crash.gd` at both rates on the three recovery scripts of Phase 01 (`recovery_minor`,
`recovery_major`, `recovery_fall`). Right before the first hit or fall the racer gets 81 FLOW, a combo of 4 and a
running boost. In that tick the events are the hit or fall, `combo_changed`, `boost_ended` and `flow_lost` (41), in
catalogue order, each tagged with the recovery. The meter keeps 40, the combo is 0, the boost has ended and its
cooldown started. Until the recovery and its protection are over there is no further hit and no second deduction,
also at the respawn of a fall. A press in the cooldown is refused, and without a boost a press in the recovery is
refused as `recovering`. `test_the_deduction_keeps_the_floor_of_half_the_meter` checks the meters 0, 1, 2, 3, 39,
40, 81, 99 and 100. Since task `02-powerstep-chain` the racer with the boost also has a chain of two qualified
transitions (the last one in the tick before the hit, on an opportunity of the course) and a mini-turbo of tier 1:
the tick of the hit or fall adds `chain_expired` (2) and `mini_turbo_ended` (1), both tagged with the recovery;
after it the chain, the charge, the mini-turbo and the skid are 0 and the lockout is `seconds_to_ticks(1.5)`;
the chain is logged as `chain_expired` with the recovery; a tap of E in the recovery is recorded as
`powerstep_cashout` / `empty_chain` and starts nothing. The Phase 01 recovery suite
`tests/movement/test_recovery.gd` passes unchanged. The three
recovery scripts of `tests/race/test_recorded_scripts.gd` keep their finish ticks and fractions; only their hash
pins changed (section 8).

## 8. Canonical bytes and the snapshot (TD-047)

- **Layout.** `RacerState.write_to` writes `FlowComponent.write_to` after `did_not_finish`, in this order:
  - the meter, the combo and the grace (s64 each);
  - the number of ledger entries (s32), then for each its key and its group (s64 each);
  - the number of groups (s32), then for each its id (s64), kind (u8), multiplier, base and credit (s64 each);
  - the boost: kind (u8), ticks left and cooldown ticks left (s64 each);
  - since task `02-powerstep-chain` (TD-049 item 10), the `PowerstepState`: `modifier_held` (bool), then the
    chain, the charge, the last qualified tick and opportunity, the tier and the ticks of the mini-turbo, the
    lockout and the skid (s64 each): 65 bytes.

  An empty FLOW state was 49 bytes with task `02-flow-meter-boost` (a racer of 270 bytes, 221 in Phase 01; a
  snapshot of 331 bytes for one racer and 1,165 for four). With the attempts of section 14.6 and the Powerstep it
  is 114 bytes: a racer without attempts is 339 bytes, and a snapshot is 400 bytes for one racer and 1,441 for
  four. Each paid key adds 16 bytes, each group 33 and each attempt 27. With the `LaunchState` of section 16.6 and
  the route fields of task `03-route-graph` (TD-057) a racer without attempts was 395 bytes and a snapshot 456 for
  one racer and 1,665 for four. Since task `03-rail-grinding` the `GrindState` of the racer (56 bytes, section
  20.8) is written after its `LaunchState`: a racer without attempts is 451 bytes, and a snapshot is 512 bytes for
  one racer and 1,889 for four. Since task `03-slipstream` the bytes of a race with more than one racer end with
  the `DraftState` of each racer (41 bytes, section 21.6), written by `RaceState` after the ranking: a snapshot is
  1,053 bytes for two racers and 2,053 for four. A racer is still 451 bytes, and a snapshot of one racer still 512.
- **Every FLOW field is in the state hash.** `RaceSimulation.state_hash()` hashes the bytes of `snapshot()`, so
  the hash covers the meter, the combo, the grace, the ledger, the groups and the boost.
- **Reading.** `FlowComponent.read_from` refuses bytes that end early, and every state that the economy cannot
  reach:
  - a negative meter or combo, a combo without grace or grace without a combo;
  - more than 4,096 entries, a key that is no `SkillActionId` key or stands twice;
  - a group that stands twice or that no key names, or an entry of a missing group;
  - a kind that does not exist, a multiplier below 1 or a negative amount;
  - a running boost without ticks, ticks without a boost, or a cooldown during a boost;
  - a negative Powerstep count, a chain above `PowerstepState.MAX_CHAIN` (4,096), a charge above the chain or a
    chain without charge, a chain without its last tick and opportunity or those without a chain, a mini-turbo
    without ticks or ticks without one, or a lockout while a mini-turbo runs.

  `RaceSimulation.restore` also refuses a meter above `meter_max_flow`, a key of another race or racer, a charge
  other than the chain up to `powerstep_max_transitions`, a mini-turbo of a tier that does not exist, and a last
  qualified transition at or after the restored tick or of an opportunity that the course does not have. A
  refused restore changes nothing.
- **Version.** `RaceSimulation.SNAPSHOT_VERSION` is 8 (2 with task `02-flow-meter-boost`, 3 with task
  `02-perfect-dodge-slide`, 4 with task `02-powerstep-chain`, 5 with task `02-trick-landing`: the `LaunchState`
  of each racer, section 16.6; 6 with task `03-route-graph`: the route and the mapped progress of each racer,
  TD-057; 7 with task `03-rail-grinding`: the `GrindState` of each racer, section 20.8; 8 with task
  `03-slipstream`: the `DraftState` of each racer of a race with more than one racer, section 21.6). **It is the
  version of a race with rivals. A race of one racer writes and takes `SOLO_SNAPSHOT_VERSION`, 7**: its layout did
  not change, so its version, its bytes and its hashes did not (`RaceSimulation.snapshot_version_of`; TD-059 item
  7). Each kind refuses the version of the other. A snapshot of an older
  version is refused with
  `ERR_INVALID_DATA` and changes nothing; no conversion exists. A snapshot lives only inside one running build: a
  client's replay window (TD-006), a restore in the tests. Nothing stores one on disk or hands one to another
  build, and the recorded scripts hold inputs, not snapshots.
- **Pins.** Every race pin changed with each layout and was re-pinned by `docs/TESTING_GUIDE.md` section 9.3. The
  old and new values are in `COMMANDS.md` section 2.3 of the evidence of task `02-flow-meter-boost`, of version
  4 in section 4.6 of the evidence of task `02-powerstep-chain`, and of version 5 in sections 5.3 and 6.3 and
  `repin_first_run.txt` of the evidence of task `02-trick-landing`, and of version 7 in `repin_first_run.txt` of
  the evidence of task `03-rail-grinding` and in `docs/TESTING_GUIDE.md` section 9.3. With version 8 only the pins
  of races with more than one racer changed (the four-racer race of `tests/race/test_race_determinism.gd`, the
  sizes and versions of `tests/flow/test_flow_state.gd` and `tests/race/test_route_snapshots.gd`); section 9.3 of
  the guide and `COMMANDS.md` section 3 of the evidence of task `03-slipstream` list each old and new value. The
  pins of `MotionState`
  (free run, run on a course) are unchanged. The 14 recorded scripts press neither E nor Shift and none of them
  reaches the ramp of the marked launch (section 16.2), and the greybox course has no rail, so their finish ticks
  and fractions are unchanged at both rates (3794 at 60 ticks per second for the ten clean ones).

Tests: `tests/flow/test_flow_state.gd` at both rates:
- `test_every_flow_field_round_trips_through_the_canonical_bytes`: two filled states round-trip through the bytes
  and `copy_from`, and each of the 13 fields changed alone changes the bytes;
- `test_the_flow_bytes_refuse_states_that_the_economy_cannot_reach`;
- `test_an_empty_flow_state_and_a_snapshot_have_their_documented_sizes`;
- `test_a_snapshot_of_version_8_round_trips_with_every_flow_field` (named for version 2 until the later
  versions; its race has two racers): equal bytes and hashes in a new race, and a changed meter changes the hash;
- `test_a_restore_and_a_replay_of_30_ticks_reproduce_every_hash_and_pay_no_key_twice`;
- `test_snapshots_of_versions_1_to_6_are_refused` (named for version 1 until the later versions): the older
  layouts and labels;
- `test_restore_refuses_flow_that_does_not_belong_to_the_race`.

## 9. Events (TD-047 item 5)

Eight types are appended to `RaceEvents.ORDER` after the seven of Phase 01. Each has the racer as actor, a
`magnitude` and one tag:

| Type | `magnitude` | Tag |
|---|---|---|
| `flow_granted` | The FLOW paid (0 at a full meter) | The reason: `paid`, `shared`, `capped` or `meter_full` |
| `combo_changed` | The combo after the change | `step`, a crash (`minor`, `major`, `fall`), `overdrive` or `finished` |
| `combo_expired` | The combo that expired | `expired` |
| `boost_started` | The FLOW spent | `boost` |
| `boost_ended` | 0 | `expired`, a crash (`minor`, `major`, `fall`) or `finished` |
| `overdrive_started` | The FLOW spent | `overdrive` |
| `overdrive_ended` | 0 | `expired`, a crash (`minor`, `major`, `fall`) or `finished` |
| `flow_lost` | The FLOW that a crash took | `minor`, `major` or `fall` |

Six more types follow them: `perfect_action` of task `02-perfect-dodge-slide` (section 14.6) and the five of the
Powerstep (task `02-powerstep-chain`, TD-049 item 9), each with the racer as actor:

| Type | `magnitude` | Tags |
|---|---|---|
| `skid_started` | The lane that the skid changes into | `pressed`, or `queued` (its first move is in the next tick) |
| `powerstep_qualified` | The charge after the transition: the tier of a release now | The tier: `powerstep`, `hyperstep` or `gold_step` |
| `powerstep_cashout` | The tier | `mini_turbo` or `flow_only`, then the tier. The multiplier and the ticks of the mini-turbo stand in its log record; a `flow_only` cashout also has the `flow_granted` of its FLOW |
| `chain_expired` | The charge that was discarded | `gap`, a crash (`minor`, `major`, `fall`), `finished`, or `lockout` / `mini_turbo_active` (a refused release consumed it) |
| `mini_turbo_ended` | The tier | `expired`, a crash or `finished` |

Two more follow them, of task `02-trick-landing` (TD-050; section 16.5), each with the racer as actor; the grants of
a trick and of a perfect landing are `perfect_action` events with the tag `trick` or `perfect_landing`:

| Type | `magnitude` | Tag |
|---|---|---|
| `skill_missed` | The id of the opportunity whose window a `JUMP_CONTEXT` press of an open launch missed | `trick` (the press came up to the end of the trick window) or `perfect_landing` (after it) |
| `landing_penalty` | The id of the eligible landing surface | `no_press`, or `outside_window` (a press came before the landing window) |

Three more follow them, of task `03-rail-grinding` (TD-058 item 10; section 20.7), each with the racer as actor;
the catalogue has 26 types. The grants of a rail grind and of a perfect route transition are `perfect_action`
events with the tag `rail_grind` or `route_transition` and the id of the rail, the transfer or the technical
connector as magnitude:

| Type | `magnitude` | Tag |
|---|---|---|
| `transfer_started` | The id of the rail transfer whose window took the lane press | `left` or `right` |
| `grind_ended` | The id of the rail that the racer left | `completed` (the designated end), `hop`, `transfer`, or `minor` / `major` (a hit knocked it off) |
| `grind_started` | The id of the rail that the racer is on now | `jump` (it came down on the rail), `route` (it ran on to it), or `transfer` |

They stand in this order so that the tick of a completed transfer reads `grind_ended` (the rail left, `transfer`)
and then `grind_started` (the other rail, `transfer`).

Two more follow them, of task `03-slipstream` (TD-059 item 6; section 21.5), each with the drafting racer as actor;
the catalogue has 28 types. A draft point is a `flow_granted` event of 1 FLOW (0 at a full meter) with a second
tag, `draft`, behind its reason:

| Type | `magnitude` | Tag |
|---|---|---|
| `draft_started` | The FLOW of the open encounter (0 for a new one) | `started` |
| `draft_ended` | The FLOW of the open encounter | `capped`, `out_of_range`, `other_route`, `other_level`, `wall` or `finished` |

Both are decided after the loop of the racers (section 21.1) and placed in the lists of their types by the racer
slot, so the rule below holds for them too.

**Order inside a tick.** The events of a tick follow `RaceEvents.ORDER` type by type (`race_started`,
`checkpoint_passed`, `hit`, `fell`, `recovered`, `finished`, `race_ended`, then the eight above in the order of
the table). Inside one type they follow the racer slot, and the events of one racer the order in which they
happened. Ids rise by one (TD-033 item 5). `FlowEconomy` lists the changes of a racer as `FlowChange`s, and the
race makes the events. So the order of the catalogue, not the order of steps a to h, decides the published
order. For example, an Overdrive pressed in the same tick as a grant publishes `flow_granted` before
`overdrive_started`. A refused grant or press publishes no event; it is in the skill log only.

Test: `tests/flow/test_flow_state.gd`, `test_the_events_of_a_tick_follow_the_catalogue_with_increasing_ids`. In
one tick, slot 0 presses Overdrive at 100 FLOW and combo 3 and gets a base-15 grant, while the combo of slot 1
expires and its boost ends. The tick publishes `flow_granted` (0, 15, `paid`), `combo_changed` (0, 0,
`overdrive`), `combo_changed` (0, 1, `step`), `combo_expired` (1, 2), `boost_ended` (1, `expired`) and
`overdrive_started` (0, 100), with increasing ids. The catalogue itself is checked by
`tests/race/test_race_events.gd`.

## 10. The skill log (plan section 3 item 3; TD-044 item 7)

01 "Implementation contracts": "Each event logs reason for qualification/rejection."

- **One plain record** (`SkillLogEntry`) for every grant, every refused grant, every BOOST press, every crash,
  every expiry of a combo, every perfect action and Powerstep outcome, every release of E and every chain that
  ends without a release. It holds the tick, the slot, the key and the group of a grant, the outcome, the reason,
  the base, the multiplier, the FLOW change, and the meter and the combo after the record.

  | Outcome | Reasons |
  |---|---|
  | `granted` | `paid`, `shared`, `capped`, `meter_full` |
  | `refused` | Grants: `invalid`, `wrong_racer`, `duplicate`, `ledger_full`, `not_racing`, `finished`, `no_such_racer`. Presses: `not_enough_flow`, `boost_active`, `overdrive_active`, `cooldown`, `recovering` |
  | `activated` | `boost`, `overdrive` |
  | `crash` | `minor`, `major`, `fall` |
  | `combo_expired` | `grace_ended` |
  | `powerstep` (section 15.3) | `granted`, `shared`, `meter_full_combo_only`, `outside_window`, `hit`, `not_cleared`, `duplicate`, `no_opportunity`, `airborne`, `protected`, `released`, `ledger_full`, `invalid` |
  | `powerstep_cashout` (section 15.5) | `mini_turbo`, `flow_only`, `empty_chain`, `mini_turbo_active`, `lockout` |
  | `chain_expired` (section 15.4) | `gap`, `minor`, `major`, `fall`, `finished` |
  | `rail_grind` (section 20.6) | `granted`, `meter_full_combo_only`, `duplicate`, `ledger_full`, `invalid`, `hit`, `fell`, `finished` |
  | `route_transition` (section 20.6) | `granted`, `meter_full_combo_only`, `duplicate`, `ledger_full`, `invalid`, `outside_window`, `not_airborne`, `not_cleared`, `hit`, `fell`, `finished` |
  | `draft` (section 21.5) | `started`, `capped`, `out_of_range`, `other_route`, `other_level`, `wall`, `finished`. Each draft point is a record `granted` (`paid` or `meter_full`) of its own |

  The outcomes of the marked launch (`trick`, `perfect_landing`, `landing_penalty`) are in section 16.5. A
  Powerstep record also holds the opportunity, the start tick, the last safe initiation and the tier (the charge
  after it); a cashout record holds the tier, the last qualified opportunity and, for `mini_turbo`, the multiplier
  and the ticks of the mini-turbo.

- **Bounded.** `skill_log_capacity` records (512, a plan value of TD-044). When the log is full, the newest record
  replaces the oldest and `RaceSimulation.get_skill_log_dropped()` grows.
- **Outside every hash.** The log is part of no state, no snapshot and no hash. A restore discards its records of
  the restored tick and later, so a replay writes them once again.
- **Readers.** `RaceSimulation.get_skill_log()` returns copies, oldest first. Today the tests read them; the
  debug read-out of task `02-flow-hud-feedback` will be the second reader.

Test: `tests/flow/test_flow_state.gd`, `test_the_skill_log_holds_a_record_for_every_grant_and_refusal_and_is_bounded`.
One press and six grants in one tick give seven records, in order, each with its reason and tick. A log of four
records keeps the newest four and counts two dropped. A race with the log and a race without it have equal hashes
and snapshots. A restore leaves no record of an undone tick.

## 11. The test entry point

`RaceSimulation.submit_skill_event(slot, event)` queues a grant for the racer of `slot`. The next `step` decides
it in step f of that racer, in the order of submission, or refuses it (`not_racing`, `finished`,
`no_such_racer`). Until the sources of tasks `02-perfect-dodge-slide`, `02-powerstep-chain` and
`02-trick-landing` exist, it is the only way in for a grant. Those sources will decide their grants inside the step
and hand their `SkillEvent`s to `FlowEconomy.grant` at step f, without a new rule of the economy. No request of a
client reaches the entry point: the host is the authority (04; 01 "Implementation contracts": "Never trust a client
reporting 'perfect' or a locally calculated reward"). `FlowEconomy.token_event(key)` builds the passive grant of
one token (`token_flow`). No token exists before Phase 04, so the passive path is proven by unit tests only.

The suites of `tests/flow` share `tests/flow/flow_kit.gd`. It builds the economy alone for a given rate, or opens
a race on a course without hazards through its countdown and first racing tick. It sets FLOW through a restore,
steps with BOOST pressed, reads the skill log, and builds hazard, launch and passive grants with their keys. For
the greybox course and the recorded scripts it reaches the race kit of `tests/race`. It is a helper, not a suite.

## 12. Tunables

`FlowConfig` (`scripts/flow/flow_config.gd`), data `resources/flow/flow_config.tres`. FLOW is a whole number of
points, and durations are in seconds of race time. `FlowEconomy` converts the durations once for the tick rate of
the race: nearest tick, at least one. `tests/data/test_flow_defaults.gd` compares each script default and each
value of the data file with a table that cites its source, and checks that each cited fragment stands word for
word in its file. A value that cannot run a race is reported by `FlowConfig.problems()` and refused by
`RaceSetup.problems()`.

| Tunable | Value | 01 clause (or TD entry) | Used in | Test |
|---|---|---|---|---|
| `meter_max_flow` | 100 | "FLOW economy": "One race-local meter, 0–100." | Grants (clip at the top), `RaceSimulation.restore` | `test_flow_caps_ledger.gd` (meter stops at 100), `test_flow_state.gd` (restore refuses 101) |
| `combo_tier_starts` | 0, 3, 6, 9, 12 | "FLOW economy": "x1 for 0–2 prior events, x2 at 3–5, x3 at 6–8, x4 at 9–11, x5 at 12+" | `FlowEconomy.tier_multiplier` | `test_flow_combo.gd` (each tier) |
| `combo_multiplier_cap` | 5 | "FLOW economy": "cap at x5. Test x2 or x3 cap as safer fallback." | `tier_multiplier` | `test_flow_combo.gd` (x3 and x2 by data) |
| `combo_grace_seconds` | 5.0 s (300 / 600 ticks) | "FLOW economy": "Combo grace initially 5 s of race simulation time" | Step a; the first grant of a group | `test_flow_combo.gd` (expiry) |
| `group_cap_flow` | 40 | "Prevent double-dipping": "Per-hazard total FLOW after multiplier capped at 40, configurable." | `FlowEconomy.grant` | `test_flow_caps_ledger.gd` (never more than 40) |
| `launch_group_base_cap_flow` | 25 | "Prevent double-dipping": "cap shared launch/landing group base gain at 25" | `grant` | `test_flow_caps_ledger.gd` (never more than 25 base) |
| `boost_threshold_flow` | 40 | "Boost and Overdrive": "Normal boost: 40–99 FLOW" | Step c | `test_flow_boost.gd` (39, 40, 99) |
| `boost_spend_flow` | 40 | "Boost and Overdrive": "spend 40" | Step c | `test_flow_boost.gd` |
| `boost_multiplier` | 1.2 | "Boost and Overdrive": "+20% speed" | `active_multipliers`, `speed_multiplier` | `test_flow_speed.gd` |
| `boost_seconds` | 1.5 s (90 / 180 ticks) | "Boost and Overdrive": "for 1.5 s" | Step c, step g | `test_flow_boost.gd` |
| `overdrive_threshold_flow` | 100 | "Boost and Overdrive": "Full 100: activate Overdrive" | Step c | `test_flow_boost.gd` (100) |
| `overdrive_spend_flow` | 100 | "Boost and Overdrive": "spend all 100" | Step c | `test_flow_boost.gd` |
| `overdrive_multiplier` | 1.25 | "Boost and Overdrive": "+25%" | `active_multipliers`, `speed_multiplier` | `test_flow_speed.gd` |
| `overdrive_seconds` | 1.8 s (108 / 216 ticks) | "Boost and Overdrive": "for 1.8 s" | Step c, step g | `test_flow_boost.gd` |
| `boost_cooldown_seconds` | 0.5 s (30 / 60 ticks) | "Boost and Overdrive": "Initial common post-boost cooldown 0.5 s." | Step b, the end of a boost | `test_flow_boost.gd`, `test_flow_crash.gd` |
| `crash_deduction_percent` | 50 | "FLOW economy": "A crash resets combo and removes 50% current FLOW" | `FlowEconomy.crash` | `test_flow_crash.gd` |
| `token_flow` | 2 | "FLOW economy": "Tokens grant +2 FLOW each (configurable)" | `FlowEconomy.token_event` | `test_flow_combo.gd` (passive gain) |
| `skill_log_capacity` | 512 | TD-044 item 8 (plan value; the pack gives none) | `SkillLog` | `test_flow_state.gd` (bounded log) |
| `perfect_dodge_flow` | 15 | "Perfect actions": "Perfect dodge \| Start a valid lane change within a 0.20 s window before the last safe initiation; clear the obstacle fully. \| 15" | `SkillActionValidator` (section 14.4) | `test_perfect_windows.gd`, `test_perfect_rules.gd` |
| `perfect_slide_flow` | 15 | "Perfect actions": "Perfect slide \| Initiate slide in a 0.20 s window before latest safe onset; remain low until clear. \| 15" | `SkillActionValidator` | `test_perfect_windows.gd`, `test_perfect_rules.gd` |
| `perfect_window_seconds` | 0.20 s (12 / 24 ticks) | "Perfect actions": "Start a valid lane change within a 0.20 s window before the last safe initiation" | `SkillActionValidator.window_ticks` (section 14.3) | `test_perfect_windows.gd` |
| `powerstep_flow` | 10 | "Powerstep": "Initial charge gain: +10 FLOW per unique qualifying transition" | `SkillActionValidator` (section 15.3) | `test_powerstep_chain.gd` |
| `powerstep_chain_gap_seconds` | 1.8 s (108 / 216 ticks) | "Powerstep": "Chain qualified transitions within 1.8 s of each other" | `FlowEconomy.before_movement` (section 15.4) | `test_powerstep_chain.gd` (1.8 s and one tick more) |
| `powerstep_max_transitions` | 3 | "Powerstep": "Max three qualified transitions, no further mini-turbo increase." | `FlowEconomy.add_qualified_transition` | `test_powerstep_chain.gd` (a fourth transition) |
| `powerstep_tier_multipliers` | 1.08, 1.15, 1.25 | "Powerstep": the tier table ("+8% for 0.8 s", "+15% for 1.2 s", "+25% for 1.8 s") | `FlowEconomy.turbo_multiplier` (sections 6, 15.5) | `test_powerstep_chain.gd`, `test_flow_speed.gd` |
| `powerstep_tier_seconds` | 0.8, 1.2, 1.8 s (48, 72, 108 / 96, 144, 216 ticks) | "Powerstep": the tier table | `FlowEconomy.turbo_ticks` | `test_powerstep_chain.gd` |
| `powerstep_lockout_seconds` | 1.5 s (90 / 180 ticks) | "Powerstep": "Limit cashout to once per 1.5 s after prior mini-turbo ends" | `before_movement`, the end of a mini-turbo (section 15.5) | `test_powerstep_chain.gd` (lockout and its first free tick) |
| `powerstep_challenge_window_seconds` | 0.40 s (24 / 48 ticks) | TD-049 item 1 (plan value; 01 names a "configured challenge window" without a number) | `SkillActionValidator.challenge_ticks` (section 15.3) | `test_powerstep_chain.gd` (window edges) |
| `powerstep_commitment_factor` | 0.97 | TD-049 item 1 (plan value for "slight forward speed commitment") | `FlowEconomy.speed_multiplier`, `commitment_factor` (section 15.2) | `test_powerstep_rules.gd`, `test_flow_speed.gd` |
| `powerstep_commitment_seconds` | 0.3 s (18 / 36 ticks) | TD-049 item 1 (plan value) | `FlowEconomy.start_skid`, `commitment_ticks` | `test_powerstep_rules.gd` |
| `powerstep_cashout_variant` | `MINI_TURBO_AND_FLOW` (0), confirmed by TD-051 | TD-049 item 1 (01: the variant "where cashout grants FLOW only"; 06 experiment 2); TD-051 (the A/B) | `FlowEconomy` release (section 15.6) | `test_powerstep_chain.gd` (both variants) |
| `powerstep_flow_only_cashout_flow` | 8, 24, 60 | TD-049 item 1 (plan values: the speed-time of each tier at the exchange rate of a boost) | The `FLOW_ONLY` cashout (section 15.6) | `test_powerstep_chain.gd` |
| `trick_flow` | 10 | "Perfect actions": "Aerial trick \| One press during a marked ramp/drop trick window (initial 0.30 s); credit after controlled landing. \| 10" | `LaunchJudge` (section 16.5) | `test_trick_landing.gd` |
| `perfect_landing_flow` | 15 | "Perfect actions": "Perfect landing \| Press Space in last 0.15 s before eligible surface contact; land safely. \| 15" | `LaunchJudge` (section 16.5) | `test_trick_landing.gd` |
| `trick_window_seconds` | 0.30 s (18 / 36 ticks) | "Perfect actions": "trick window (initial 0.30 s)" | `LaunchJudge.trick_ticks` (section 16.3) | `test_trick_landing.gd` (first and last tick, outside) |
| `landing_window_seconds` | 0.15 s (9 / 18 ticks) | "Perfect actions": "last 0.15 s before eligible surface contact" | `LaunchJudge.landing_ticks` (section 16.3) | `test_trick_landing.gd` (first and last tick, earlier) |
| `landing_penalty_speed_factor` | 0.85 | TD-050 item 3 (plan value; 01 names "a small landing penalty" without a number) | `LaunchJudge` at a landing on the eligible surface without a perfect landing (section 16.5) | `test_trick_landing.gd` (the penalty and its absence) |
| `rail_grind_flow` | 10 | "Perfect actions": "Rail grind \| Enter tagged rail from valid jump/route and complete designated section or exit cleanly. \| 10" | `GrindJudge` (section 20.6) | `tests/race/test_rail_rewards.gd` (10 once per rail), `tests/data/test_rail_defaults.gd` |
| `route_transition_flow` | 20 | "Perfect actions": "Perfect route transition \| Successfully traverse authored technical connector with timing/clearance condition. \| 20" | `GrindJudge` (section 20.6) | `tests/race/test_rail_rewards.gd` (20 once per id), `tests/data/test_rail_defaults.gd` |
| `draft_min_gap_m` | 2.0 m | "Slipstream / overtaking": "within an initial 2–8 m forward gap and lateral tolerance of roughly 0.8 m earns 3 FLOW/s after 0.5 s continuous draft" | `SlipstreamJudge.verdict_among` (section 21.2) | `tests/flow/test_slipstream_rules.gd` (the bound and the next number; a race on the bound and 2^-30 m below it) |
| `draft_max_gap_m` | 8.0 m | The same sentence | `verdict_among` | `test_slipstream_rules.gd` (the same for 8 m) |
| `draft_lateral_tolerance_m` | 0.8 m | The same sentence | `verdict_among` | `test_slipstream_rules.gd` (0.8 m to each side) |
| `draft_flow_per_second` | 3 | The same sentence | `SlipstreamJudge.advance` (section 21.3) | `test_slipstream_rules.gd` (the tick of each of the twelve points) |
| `draft_delay_seconds` | 0.5 s (30 / 60 ticks) | The same sentence | `SlipstreamJudge.delay_ticks`, `advance` | `test_slipstream_rules.gd` (no point and no event before it) |
| `draft_encounter_cap_flow` | 12 | "Slipstream / overtaking": "Cap draft accrual to 12 FLOW per continuous encounter" | `advance` | `test_slipstream_rules.gd` (exactly 12), `tests/flow/test_slipstream_guards.gd` (the loop of the leaders) |
| `draft_renewal_seconds` | 2.0 s (120 / 240 ticks) | "Slipstream / overtaking": "require meaningful separation before renewal (e.g. 2 s outside eligible range)" | `SlipstreamJudge.renewal_ticks`, `advance` | `test_slipstream_guards.gd` (R ticks outside renew, R − 1 do not) |
| `draft_level_tolerance_m` | 1.8 m | TD-059 item 8 (plan value: 01 names "incompatible branch levels" without a number; the standing height of the racer volume) | `verdict_among` (section 21.2) | `test_slipstream_rules.gd` (the bound and the next number), `test_slipstream_guards.gd` (a rival in the air) |

Tick counts are given as 60 / 120 ticks per second. `tests/data/test_flow_defaults.gd` also checks that the 39 pack
values are the ones of 01 (32 until task `03-slipstream` added the seven of the slipstream), that the cap may fall
back to x3 and x2, that the plan values of the Powerstep cite
TD-049 and fit its rules (a challenge window at least the perfect window, a commitment factor above 0 and below 1),
that invalid values are reported (a negative `rail_grind_flow` or `route_transition_flow` and the eight values of
the slipstream included), and that the durations are converted once for each rate.

The tunables of a rail, of a rail transfer and of a technical connector are no values of `FlowConfig`: they are
data of each `GrindRail`, `RailTransfer` and `RouteConnector` of a course, with plan values as defaults (TD-058
item 12). Section 20.9 lists them; `tests/data/test_rail_defaults.gd` checks them against the table of TD-058.

## 13. What is not built yet

The skill sources and the developer view of FLOW belong to later tasks of Phase 02:

| Task | What it adds |
|---|---|
| `02-flow-hud-feedback` | Done on 2026-12-26: the FLOW panel, the callouts, the effects (the sparks, the pips and the GOLD STEP callout of the Powerstep included), the camera feedback and the debug read-out of the skill log; section 19 |
| `02-flow-audio-cues` | Done on 2026-12-26: the sounds of the FLOW events, the Powerstep ones included (TD-056; the cues are named in the head of this document; `scripts/audio`, `tests/audio/test_audio_cues.gd`). This row said "not built" until task `03-rail-grinding` corrected it on 2026-12-30 (KI-072, closed) |
| `02-skilled-vs-safe` | Done on 2026-12-26: the A/B of the two cashout variants (06 experiment 2) confirmed the default (TD-051); section 18 |

What Phase 03 has added and what it still owes:

| Task | What it adds |
|---|---|
| `03-rail-grinding` | Done on 2026-12-30: rails, the grind hop, rail transfers, technical connectors, the rail grind and the perfect route transition in the simulation; section 20 |
| `03-slipstream` | Done on 2026-12-31: the draft of a rival as passive FLOW with its delay, its cap per encounter, its renewal and the guards D1 to D6 (01 "Slipstream / overtaking"); section 21. The draft indicator came with task `03-traversal-feedback` (section 22); the cue belongs to `03-traversal-audio-cues` (KI-076) |
| `03-segment-templates` | Rails, transfers and technical connectors on a course that is played: until then the greybox course has none and they are paid on the fixture course of the tests only |
| `03-route-visuals-camera`, `03-traversal-feedback`, `03-traversal-audio-cues` | The drawing of a rail (done by `03-route-visuals-camera`, TD-063), the GRIND, RAIL TRANSFER and ROUTE TRANSITION callouts, the lean and the grind sparks (done on 2027-01-01 by `03-traversal-feedback`, TD-064; section 22), and the cues of a grind. Until `03-traversal-audio-cues` a `perfect_action` with the tag `rail_grind` or `route_transition` plays no cue (`AudioCueRouter` takes the tags that it knows and nothing else). The cues are done on 2027-01-01 by `03-traversal-audio-cues` (TD-065; section 23): grind start, the grind loop, rail transfer, route transition and draft start; the `rail_grind` grant itself still plays no cue of its own |

Tokens belong to a later phase. A Powerstep on a tagged technical route transition is not built: a rail transfer is
no lane change of the ground, so it makes no skid and no Powerstep record (section 20.5; KI-075). The athlete
animation of the Powerstep and the trick animation belong to Phase 07, and the card jump of the airborne priority
(section 16.4) to Phase 06. On the greybox course the perfect dodge, the perfect slide (section 14), the Powerstep
(section 15), the trick and the perfect landing (section 16) are the only sources of FLOW in a race until those
tasks land; in a race with rivals the draft of section 21 pays as well.

## 14. Perfect dodge and perfect slide (task `02-perfect-dodge-slide`; TD-048)

01 "Perfect actions": "Track authors mark valid opportunities with unique IDs, expected action, approach trigger,
clearance boundary, direction, route and eligible surfaces", and "Timing is evaluated relative to the last safe
initiation based on current speed, lane transition duration, jump/slide envelope and obstacle motion". Code:
`scripts/flow/skill_opportunity.gd`, `skill_opportunity_set.gd`, `skill_state.gd`, `skill_action_validator.gd`.
Evidence: `development/autonomy/evidence/02-perfect-dodge-slide/` (`COMMANDS.md`, `WINDOWS.md`).

### 14.1 Place in the tick

Per racer, after the movement and the crash rules of section 1 and before the queued grants of section 11,
`RaceSimulation.step` hands `SkillActionValidator.after_movement` the movement events of the tick and the place,
lateral position and protection of the racer at the start of the tick. The validator runs only in a tick that
started a lane change or a slide, or while the racer has an open attempt. It (1) matches each action that started
in the tick to a live opportunity, (2) judges a matched action once against its last safe initiation, and (3)
resolves every open attempt of the racer. An action in the tick of a hit or a fall belongs to that collision and is
no attempt. An action of a protected racer (after a recovery) is no attempt either.

### 14.2 Authoring of the opportunities

`SkillOpportunity` (a typed Resource): `id` (stable, unique in the course, part of the reward key), `action`
(`DODGE`: a lane change; `SLIDE`), `route_id` (one route in Phase 02), `approach_s` (live from here on),
`clearance_s` (fully cleared once the rear of the racer volume, `s - racer_length / 2`, is at or beyond it),
`lanes` (the lanes of the hazard), `target_lanes` (the direction of a dodge), `surfaces` (`ground` alone in
Phase 02), `proxy_ids` and `group_id` (the reward group of the hazard clear, 01 "Prevent double-dipping").
`SkillOpportunitySet` holds the opportunities of one course; `RaceCourse.opportunity_set` refers to it and
`RaceCourse.problems()` refuses a set for another course, an id twice, a missing proxy or lane, a dodge without a
direction or into a lane of the hazard, a clearance before the approach, a negative group, another surface, or an
opportunity off the course.

The file `resources/maps/greybox_opportunities.tres` is written by
`tools/dev/godot --headless -s res://tests/flow/write_opportunities.gd` from the rules of
`tests/flow/opportunity_author.gd`, and `tests/flow/test_skill_opportunities.gd` compares it with the rules on
every run. The rules: the table of 01 names a perfect dodge (a lane change) and a perfect slide, and **no perfect
jump**. So every overhead sign is a slide opportunity; a full blocker, moving or not, is a dodge opportunity where a
lane beside it in its row is free, with those lanes as its direction; the id and the reward group are the id of
its proxy; it is live 12 m before the reach of its proxy (`APPROACH_M`; 0.67 s at the speed cap, more than the
window, a lane change and the way to the last safe initiation at 12 to 18 m/s, `WINDOWS.md` shows each window
after it) and cleared at the end of that reach. The greybox course has **41 opportunities**: 22 slides (every
overhead sign) and 19 dodges (18 full blockers and the scheduled blocker 202). The scheduled blocker leads into
lanes 1 and 3, where the signs 191 and 193 hang at 420 m: a dodge of 202 that clears it still has to slide under
the sign, which is an opportunity of its own.

The 29 hazards that are no opportunity:

| Proxy | Reason |
|---|---|
| 12 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 50 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 51 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 53 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 54 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 72 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 90 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 94 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 110 | full blocker without a free lane beside it in its row: no single lane change clears it |
| 124 | full blocker without a free lane beside it in its row: no single lane change clears it |
| 131 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 133 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 142 | gap: its authored safe option is a jump, and 01 has no perfect jump |
| 170 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 174 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 180 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 184 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 221 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 223 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 250 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 254 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 272 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 290 | full blocker without a free lane beside it in its row: no single lane change clears it |
| 294 | full blocker without a free lane beside it in its row: no single lane change clears it |
| 301 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 302 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 303 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 321 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |
| 323 | low barricade: its authored safe option is a jump, and 01 has no perfect jump |

### 14.3 The last safe initiation and the window

The validator computes the last safe initiation from the actual state of the racer when the action starts: its
place at the start of the first tick of the action, its lateral path, and its forward speed after that tick (a
running boost included), held constant. It sweeps the racer volume of the same action started 0, 1, 2 ... ticks
later against the proxies of the opportunity with `HazardField.sweep_entry`, at the race ticks of their schedules
(the scheduled blocker moves within each tick), the lateral path by the formula of the integrator, a slide low from
its first tick for `slide_ticks`. The last start that meets no proxy before the clearance boundary is the last safe
initiation; none (a late action) gives `NO_TICK`. The perfect window is the
`seconds_to_ticks(perfect_window_seconds)` ticks up to and including it: 12 ticks at 60 and 24 at 120 ticks per
second. A start further ahead than the window plus a lane change plus a slide is early whatever lies beyond, so the
sweep looks at most that far.

In closed form (the formula of `tests/flow/perfect_kit.gd`, which the tests compare with the validator): with `t_s`
the moment, in ticks after the start, at which the front of the racer meets the near face of the proxy (for the
scheduled blocker solved per tick with the face moving in a straight line in each tick), a dodge out of a blocker
of half width `w_b` is safe if it starts at most `floor(t_s - (w_b + racer_width / 2) / lane_width x
lane_change_ticks)` ticks after now (5.91 ticks at 60, 11.23 at 120 for the 1.0 m half width of a blocker), and a
slide at most `floor(t_s)` ticks after now (a slide is low in its first tick). `WINDOWS.md` of the evidence lists the
last safe initiation and the window of every opportunity at 12, 15 and 18 m/s and at both rates.

### 14.4 Matching, resolution and the reasons

An action is matched to the first live opportunity, in the order of the clearance boundaries, of its route and
action: the racer is at or beyond the approach trigger and has not cleared it; a dodge starts in a lane of the
hazard and leads into a target lane (a queued shift counts from the tick of its first move); a slide starts in a
lane of the hazard or while changing into one. An action matched to no opportunity is no attempt and is not
recorded. The first matched action is **the** attempt of the racer on that opportunity for the whole race
(`SkillState`); every later matched action on it is recorded as `duplicate` and pays nothing.

| Reason | When | FLOW |
|---|---|---|
| `granted` | An attempt in the window reaches the clearance boundary unharmed | 15 base, through `FlowEconomy.grant` (combo multiplier, group cap, meter) |
| `meter_full_combo_only` | The same at a full meter | 0; the combo steps (section 2) |
| `outside_window` | A safe attempt that started before the window reaches the clearance boundary | 0 |
| `hit` | A hit or a fall of the racer before the clearance boundary (a late action collides as in Phase 01) | 0 |
| `not_cleared` | Before the clearance boundary a dodge changes back into a lane of the hazard, or a slide stops being low | 0 |
| `duplicate` | A second action on an opportunity of an attempt, or a key already paid | 0 |
| `ledger_full`, `invalid` | The economy refuses the grant (section 4) | 0 |

The grant is decided on the clearance tick and never before it, once per key (race, racer, opportunity, action:
`SkillActionId` with the action codes 1 and 2), so a repeated approach after a recovery or a respawn, and the same
ticks replayed after a restore, pay nothing twice. A near miss pays nothing extra (01: "Near-miss reward is part of
the dodge system, not a duplicate passive payout"). Each record carries the opportunity, the start tick and the last
safe initiation.

### 14.5 A speed change after the start (TD-048)

The verdict is judged once, in the tick the action starts. A later change of the speed (a boost that starts or
ends, a hit of another proxy, a slope) does not move the window and is not judged again; the real sweep of the
movement decides the outcome: an attempt judged in the window that still clears is paid, one that hits pays
nothing (`test_perfect_rules.gd`: 18 m/s after a start on the last tick hits; 6 m/s after a start on the first tick
is paid; an action during a boost is judged at its boosted speed).

### 14.6 Events, state and bytes

Each accepted grant (`granted` or `meter_full_combo_only`) publishes one `perfect_action` event in its tick
(`RaceEvents.PERFECT_ACTION`, section 9): the racer, `magnitude` the opportunity id, the tag `perfect_dodge` or
`perfect_slide`, for the HUD of task `02-flow-hud-feedback`; the `flow_granted` event of the same grant, in the
same tick, carries the FLOW paid. The attempts are `RacerState.skills` (`SkillState`:
per attempt the opportunity, the start tick, the last safe tick, the verdict and whether it is resolved; 4 bytes
empty plus 26 per attempt), part of the canonical bytes and the state hash; `SNAPSHOT_VERSION` is 3 and snapshots
of versions 1 and 2 are refused. A restore refuses an attempt of an opportunity that the course does not have or
that starts after the tick.

### 14.7 Tests and the regression anchor

`tests/flow/test_skill_opportunities.gd` (the data), `test_perfect_windows.gd` (the hand-computed windows of a full
blocker, the scheduled blocker and a sign at 12 and 18 m/s and both rates; every greybox window, each direction
of a dodge, at 12, 15 and 18 m/s; every tick of every window in the long run), `test_perfect_rules.gd` (every
reason, one event per grant, payment on the clearance tick, at most once per approach, after a recovery, a respawn
and a restore, E1 and E2 of plan section 4.1, the speed rule). The 14 Phase 01 scripts press neither E nor Shift:
their finish ticks and fractions are pinned in `FINISHES` of `tests/race/test_recorded_scripts.gd`, and
`tools/dev/godot --headless -s res://tests/flow/script_flow.gd -- --out=<file>` plays each with and without the
opportunities (the same finish in all 28 runs; the scripts start every action before its window and earn 0 FLOW).
`tools/dev/godot --headless -s res://tests/flow/windows_tool.gd -- --out=<file>` writes the tables of `WINDOWS.md`:
for each of the 41 opportunities, each direction of a dodge (52 pairs of lanes: 11 blockers have a free lane on
both sides), at 12, 15 and 18 m/s and at both rates the last safe initiation of the validator and of the formula,
the window, and the movement integrator clearing the hazard on every tick of the window and one tick before it and
hitting it one tick after it (312 rows, every row holds; `docs/TESTING_GUIDE.md` section 9.7).

## 15. Powerstep (task `02-powerstep-chain`; TD-049)

01 "Powerstep — signature drift mechanic": "Hold E and switch lanes near a legitimate challenge to initiate a
stylised lateral skid: lean, shoe sparks, motion trail, slight forward speed commitment. Chain qualified
transitions within 1.8 s of each other, release E for a mini-turbo. Normal evasive movement remains available while
holding E." 01 "Inputs": "E only modifies lane changes; Shift never starts a Powerstep. Release E to cash out a
qualified chain. Normal lane switching never requires E." Code: `scripts/flow/powerstep_state.gd`
(`PowerstepState`, in `FlowComponent.powerstep`), `flow_economy.gd` (the chain, the release, the mini-turbo, the
lockout, the skid and its commitment), `skill_action_validator.gd` (the skid start and the qualified transition),
`flow_config.gd` (the tunables of section 12). Decision: TD-049. Evidence:
`development/autonomy/evidence/02-powerstep-chain/COMMANDS.md`. The sparks, the pips and the GOLD STEP callout are
task `02-flow-hud-feedback`, the sounds task `02-flow-audio-cues`, the athlete animation Phase 07, the tagged
technical route transitions Phase 03 and cards Phase 06.

Tick counts below are for 60 / 120 ticks per second: a lane change takes L = 10 / 19 ticks, the commitment C = 18 /
36, the chain gap G = 108 / 216, the lockout K = 90 / 180, and the mini-turbo of tier 1, 2 and 3 D = 48, 72, 108 /
96, 144, 216 ticks.

### 15.1 Place in the tick

In the steps of section 1: step b runs the lockout down and expires a chain whose gap ran out; step c judges a
release of E after the BOOST press; step d moves the racer with the strongest multiplier of boost, Overdrive and
mini-turbo, times the commitment of a skid; step e discards the chain and ends the mini-turbo at a crash; in step f
the validator starts a skid and judges and resolves the attempts, the perfect dodge of an attempt before its
Powerstep; step g counts the skid and the mini-turbo down; step h resets the Powerstep at the finish. Every reward
is decided inside `RaceSimulation.step`.

### 15.2 The skid and its speed commitment

- **The skid.** A lane change on the ground (or in a slide) that starts while E (`InputFrame.POWERSTEP`) is held
  is a skid, whether or not it is matched to an opportunity: `FlowEconomy.start_skid`, event `skid_started` with
  the target lane and the tag `pressed`, or `queued` for a queued shift, which counts from the tick in which it
  starts after the change before it completed. E counts as held when the economy saw it down before the movement
  of that tick; from then on it must stay down until the transition qualifies (section 15.3). A lane change in the
  air with E held is no skid (record `airborne`); one in the tick of a hit or a
  fall is no skid either (record `hit`). E held without a lane change, Shift alone and a slide with E held start
  nothing: E only modifies lane changes, and normal lane switching never needs it.
- **The lane change is a normal one.** It takes the same ticks, follows the same lateral path at the same forward
  speed and meets the same hazards as without E ("Normal evasive movement remains available while holding E").
- **The commitment.** After the lane change of the skid has completed, the strongest multiplier is multiplied by
  `powerstep_commitment_factor` (0.97) for `powerstep_commitment_seconds` (0.3 s, C ticks): for a lane change
  pressed in tick T, in the ticks T + L to T + L + C − 1. A new skid replaces a running one, so commitments never
  stack. An empty weave with E held is therefore strictly slower than running straight (06: "no empty zigzag
  advantage"). The integrator's cap and eased acceleration are unchanged (section 6).

### 15.3 The qualified transition and the shared reward group

- **Matching.** A skid is matched to a live dodge opportunity by the rules of section 14.4; the attempt carries the
  Powerstep flag (`SkillState.powerstep`). A skid that matches no opportunity is recorded as `no_opportunity`, one
  of a protected racer as `protected`, a second one on an opportunity as `duplicate`.
- **Qualified.** 01: the transition qualifies "only if the player actually clears a unique upcoming authored hazard
  [...] and completes a legitimate lane change in a reachable, configured challenge window". The attempt is
  resolved when the rear of the racer is at or beyond the clearance boundary **and** its lane change has
  completed (with E held the clearance tick may therefore come one tick later than without). It qualifies if it
  started inside the challenge window: the `seconds_to_ticks(powerstep_challenge_window_seconds)` ticks (0.4 s, 24
  / 48) up to and including the last safe initiation, which hold the perfect window. Earlier, it is a safe skid
  without charge (`outside_window`). A hit or a fall before the clearance is `hit`, a change back into a lane of
  the hazard `not_cleared`.
- **E held up to the qualification** (01 "Perfect actions", the Powerstep row: "Complete qualified transition while
  modifier held"; TD-049 item 3, amended by task `02-powerstep-chain-fix1-1`). The transition is complete in the
  tick in which it qualifies (its hazard cleared after its lane change completed), and E must stay down from the
  tick in which the skid was judged up to and including that tick. A release that the economy judges in any later
  tick of the attempt (E up, a release and a press inside one tick, or a tap; `FlowEconomy.released()`) ends the
  Powerstep of every open attempt of the racer in that tick: record `released`, no grant, no charge; pressing E
  again does not bring it back. The attempt's flag is cleared (`SkillState.powerstep` 0), so its dodge is resolved
  and paid as one without E: a perfect dodge still pays 15. A release in the qualifying tick counts (it is judged
  before the movement), so a charge is only ever created while E is down and the next release cashes it out. A
  release in the tick of the lane change press comes before that lane change and does not count. The bytes keep
  their layout and values: `SNAPSHOT_VERSION` stays 4.
- **Paid once.** The grant is +10 base FLOW (`powerstep_flow`) in the reward group of the hazard, keyed (race,
  racer, opportunity, action code 3). Its key enters the ledger and the attempt is the racer's only one on that
  opportunity, so the same hazard after a recovery or a respawn, and a replay after a restore, qualify and pay
  nothing twice.
- **The shared reward group** (01: "Within same hazard clear, Powerstep and perfect dodge/slide share a reward
  group: grant highest eligible base FLOW, increment combo once, while Powerstep may gain one chain charge"). The
  perfect dodge of the same attempt is decided first. A qualified Powerstep that is also a perfect dodge pays 15
  base once (its own record is `shared`), with one combo step and one charge; outside the perfect window it pays 10
  (`granted`), with one combo step and one charge. At a full meter it pays nothing and still charges
  (`meter_full_combo_only`). A qualified transition publishes `powerstep_qualified` with the charge after it.

### 15.4 The chain, its gap and its resets

| Qualified transitions | Tier (tag) | Mini-turbo |
|---|---|---|
| 1 | Powerstep (`powerstep`, blue sparks) | x1.08 for 0.8 s (48 / 96 ticks) |
| 2 | Hyperstep (`hyperstep`, purple sparks) | x1.15 for 1.2 s (72 / 144 ticks) |
| 3 or more | Gold Step (`gold_step`, gold sparks) | x1.25 for 1.8 s (108 / 216 ticks) |

- **The chain.** Each qualified transition adds one to `chain_count` and to the charge, at most
  `powerstep_max_transitions` (3): a fourth raises no tier (01: "Max three qualified transitions, no further
  mini-turbo increase").
- **The gap.** Counted between qualification ticks: a chain whose last transition qualified in tick Q extends with a
  transition that qualifies by tick Q + G and expires in step b of tick Q + G + 1, with `chain_expired` and the
  reason `gap`; a release in that tick finds no chain.
- **Resets** ("discard charge in prototype"). A hit or a fall (its respawn included) discards the chain and its
  charge with the reason of its recovery (section 7), the finish with `finished`. A forced route reset belongs to
  the route transitions of Phase 03. A discarded chain is never cashed out.

### 15.5 The release, the cashout and the lockout

- **A release** is judged in step c: E down in the last tick and up now, or pressed again since (a release and a
  press inside one tick), or a press shorter than one tick. Every release has a `powerstep_cashout` record. It
  cashes out only the transitions that qualified before it: a transition still running ends as `released`
  (section 15.3).
- **Without a chain** it changes nothing (`empty_chain`; 01: "no empty-chain boosts").
- **With a chain** it consumes the chain and the charge in that tick (01: "On releasing E, consume charge
  immediately; never stack duplicate cashouts") and cashes out its tier: with the default variant the mini-turbo
  of the tier, which drives the movement of the release tick R and of the ticks up to R + D − 1, with
  `powerstep_cashout` (tag `mini_turbo` and the tier). It ends in step g of tick R + D − 1 (`mini_turbo_ended`,
  `expired`), and a crash or the finish ends it earlier.
- **The lockout** (01: "Limit cashout to once per 1.5 s after prior mini-turbo ends"). When a mini-turbo ends, the
  lockout of K ticks starts: a release in a tick that began in it is refused (`lockout`), from R + D to
  R + D + K − 1 for a mini-turbo that ran out, and the first free tick is R + D + K. A release while a mini-turbo
  runs is refused (`mini_turbo_active`), so two mini-turbos never run at once.
- **A refused release with a chain consumes it** (`chain_expired` with the refusal as its tag; TD-049 item 7).
  Keeping the charge would let a player hold a charged chain through the lockout and bank the mini-turbo, a stacked
  cashout by another route.
- **Speed.** The mini-turbo is one more source of the strongest-multiplier rule of section 6: never multiplied with
  a boost or an Overdrive, capped at 18 m/s, and when it ends the strongest remaining source applies from the next
  tick. Nothing about it protects from a hit.

### 15.6 The two cashout variants (01; 06 experiment 2)

01: "Compare simplified variant where cashout grants FLOW only if mini-turbo plus FLOW creates runaway effects. Do
not enable both benefits without balance testing." Both are data (`FlowConfig.powerstep_cashout_variant`):

| Variant | A cashout gives | Lockout |
|---|---|---|
| `MINI_TURBO_AND_FLOW` (0, **the default**, confirmed by TD-051) | The mini-turbo of the tier (section 15.4); each qualified transition has paid its +10 (the tables of 01) | K ticks from the end of the mini-turbo |
| `FLOW_ONLY` (1) | A passive grant of `powerstep_flow_only_cashout_flow` (8, 24 or 60 FLOW by tier: the speed-time of the mini-turbo at the exchange rate of a boost, TD-049 item 1), keyed (race, racer, last qualified opportunity, action code 4), clipped at the top of the meter, without a combo step; no mini-turbo; `powerstep_cashout` has the tag `flow_only` and a `flow_granted` follows | K ticks from the cashout: a release at R is followed by refusals in R + 1 to R + K, and R + K + 1 is free |

**The default is confirmed** (TD-051, task `02-skilled-vs-safe`; it was provisional until then). The A/B of 06
experiment 2 with the pilot of section 18, at 60 ticks per second (120 within 0.004 points): with the chain the
default gives 9.732 % against 8.253 % for `FLOW_ONLY` (multiplier share 0.602 against 0.445, largest speed 14.4
against 15.0 m/s; `FLOW_ONLY` fills the meter into two Overdrives, which reset the combo); with a release after each
dodge 9.677 % against 9.579 %. No runaway was measured with both benefits (no speed above 14.4 m/s, no multiplier
interval longer than 2.27 s); no tunable changed. Tables: `docs/BALANCE_NOTES.md` section 2.

### 15.7 Events, state and bytes

The five events of section 9 (`skid_started`, `powerstep_qualified`, `powerstep_cashout`, `chain_expired`,
`mini_turbo_ended`) follow `perfect_action` in `RaceEvents.ORDER`; the records of section 10 give every
rejection its reason. `PowerstepState` holds whether E was down in the last tick, the chain, the charge, the tick
and opportunity of the last qualified transition, the tier and ticks of the mini-turbo, the lockout and the skid:
65 bytes after the boost in `FlowComponent.write_to` (section 8); each attempt gains its Powerstep flag (one
byte). `SNAPSHOT_VERSION` is 4. Presentation reads a copy and never writes.

### 15.8 Tests

All at 60 and at 120 ticks per second, on the fixture course of `tests/flow/perfect_kit.gd` and the chain course
of the helper `tests/flow/powerstep_kit.gd` (four full blockers 16 m apart in alternating lanes, dodged one after
the other by the zigzag 2-3-2-3-2 less than 1.8 s apart at 12 to 18 m/s):

- `tests/flow/test_powerstep_rules.gd`: `test_an_empty_weave_with_e_held_gives_no_charge_no_flow_and_no_distance`
  (E1 of plan section 4.1: 10 s of clear track at 12 and 18 m/s, every lane pair, back to back and with the
  queued shift, a release of E in every round: no charge, no FLOW, no mini-turbo, every skid `no_opportunity`, every
  release `empty_chain`, and less distance than the straight run from the same start);
  `test_a_lane_change_with_e_held_moves_and_meets_hazards_as_a_normal_one` (the same lateral path, lane change ticks
  and hits as without E); `test_e_held_without_a_lane_change_shift_alone_and_a_slide_start_no_powerstep`;
  `test_a_transition_qualifies_only_while_e_stays_down_up_to_its_qualification` (task `02-powerstep-chain-fix1-1`:
  for a perfect dodge, a queued perfect dodge and a dodge outside the perfect window, E held through against a tap
  in the press tick, a release during the lane change, after it a tick before the qualification, in the
  qualifying tick, in the first move of the queued dodge, and a release with a press inside one tick: `released`,
  no charge, no Powerstep FLOW and no cashout from a later tap, the dodge paid in the tick of its reference; a
  release with a press in the tick of the lane change press still qualifies; a restore after a release and a
  replay give the same state and one `released` record).
- `tests/flow/test_powerstep_chain.gd`: `test_one_to_four_qualified_transitions_give_the_tiers_and_mini_turbos_of_01`
  (x1.08, x1.15 and x1.25 for `seconds_to_ticks` of 0.8, 1.2 and 1.8 s; a fourth transition raises nothing);
  `test_a_gold_step_at_the_speed_cap_and_a_release_while_its_mini_turbo_runs`;
  `test_a_chain_lives_1_8_s_and_one_tick_more_discards_it_and_its_charge`;
  `test_a_hit_discards_the_chain_and_its_charge_and_a_later_release_gives_nothing`;
  `test_a_release_inside_the_lockout_gives_no_mini_turbo_and_the_first_free_tick_does`;
  `test_a_perfect_dodge_and_a_powerstep_of_one_hazard_share_one_reward_group` (15 once with one combo step and one
  charge; 10 outside the perfect window; the edges of the challenge window);
  `test_the_same_hazard_after_a_respawn_or_a_recovery_qualifies_no_second_time`;
  `test_a_restore_and_a_replay_qualify_and_pay_nothing_twice`;
  `test_the_flow_only_variant_grants_flow_instead_of_a_mini_turbo` (tiers 1 to 3, its lockout, a replay).
- `tests/flow/test_flow_crash.gd` (a minor hit, a major hit and a fall with its respawn discard a chain and end a
  mini-turbo; section 7), `test_flow_speed.gd` (the mini-turbo and the commitment in the strongest-multiplier rule;
  section 6), `test_flow_state.gd` (the bytes and the refusals of `PowerstepState`, version 4) and
  `tests/data/test_flow_defaults.gd` (section 12).
- The race pins changed with version 4 and were re-pinned (old and new values in `COMMANDS.md` section 4.6 of the
  evidence); the pins of `MotionState` are unchanged; the 14 Phase 01 scripts never hold E and keep their finish
  ticks and fractions at both rates.

## 16. The marked launch: aerial trick and perfect landing (task `02-trick-landing`; TD-050)

01 "Perfect actions": "Aerial trick | One press during a marked ramp/drop trick window (initial 0.30 s); credit
after controlled landing. | 10" and "Perfect landing | Press Space in last 0.15 s before eligible surface contact;
land safely. | 15"; below the table: "Perfect landings preserve momentum where marked drops would otherwise apply a
small landing penalty; no penalty on ordinary small jumps. Trick animation must not lock steering or create an
unavoidable hit. One trick per eligible launch, one landing reward per eligible drop; repeated jumps on flat ground
are not opportunities." Code: `scripts/movement/launch_ramp.gd`, `ground_profile.gd`, `movement_integrator.gd`;
`scripts/flow/launch_opportunity.gd`, `launch_state.gd`, `launch_judge.gd` (`LaunchJudge`, owned by
`SkillActionValidator`). Evidence: `development/autonomy/evidence/02-trick-landing/COMMANDS.md`.

### 16.1 Place in the tick

Per racer that is racing (section 1): if its launch is open and its input has a `JUMP_CONTEXT` press,
`SkillActionValidator.take_air_press` runs before step d; a press that a window takes is removed from the input of
the movement, so it starts no jump and fills no jump buffer. Step d moves the racer over the ramps of the course
(`step_on_course(..., ground)`; the profile comes from `SkillActionValidator.ground()`). After the crash rules and
`after_movement` of step f, `after_launch` resolves an open launch (a hit or a fall closes it, a landing judges it)
and opens the launch of a take-off (`LAUNCHED`). At the finish (step h) `finish_launch` closes an open launch.

### 16.2 The launch of the greybox course

`resources/maps/greybox_opportunities.tres`, `SkillOpportunitySet.launches`, one `LaunchOpportunity`:

| Field | Value |
|---|---|
| Ramp (`LaunchRamp`), id = trick id | 1001; route 0, lane 0, from 642 m to the lip at 648 m, lip 0.8 m above the route surface, take-off 10 m/s upward |
| Eligible landing surface, id | 1002; lanes 0 to 4, from 648 m to 672 m |
| Trick offset after the take-off | 0.05 s (3 / 6 ticks at 60 / 120 ticks per second) |
| Launch/landing reward group | 1000 (kind `LAUNCH`) |

The flight: apex 2.3 m above the route surface (0.8 + 10² / (2 · 33.33)), about 0.67 s from the lip to the
contact; without a press the racer comes down at about 656.2 m (12 m/s) and 660.2 m (18 m/s). **Placement.** Lane 0
between the full blocker of row 620 and the overhead sign of row 680 has no proxy, and no volume of the 14 recorded
Phase 01 scripts reaches lane 0 from 613 m to 691 m at either rate (`tests/flow/launch_place_tool.gd`, `COMMANDS.md`
section 2.3): no script passes over the ramp, so none was re-recorded and their finish ticks and fractions are
unchanged. `RaceCourse.problems` refuses a launch before the start or beyond the finish, a proxy that reaches the ramp
or the landing surface, and a recovery anchor on the ramp. Every hazard keeps its safe option at 12 and at 18 m/s
with the ramp in the ground (`tests/race/test_course_safe_options.gd`, which also runs over the ramp).

### 16.3 Movement and windows

The ramp is ground: on it the racer follows `LaunchRamp.surface_height`; running over the lip on the ground it takes
off (`LAUNCHED`) on the parabola of the jump gravity; a jump on the ramp is an ordinary jump and no launch; leaving
the ramp sideways is a drop without a launch. Lane changes stay possible in the air (no lock of steering). At the
take-off the judge opens the launch: the take-off tick T and the contact tick C, predicted once by the air step of
the integrator (the first tick that ends at or below the route surface while falling).

| Window | Ticks (60 / 120 ticks per second) |
|---|---|
| Trick | `seconds_to_ticks(0.30)` = 18 / 36 ticks from T + `seconds_to_ticks(trick_offset_seconds)` |
| Landing | the last `seconds_to_ticks(0.15)` = 9 / 18 ticks up to and including C |

### 16.4 The airborne priority of `JUMP_CONTEXT` (01 "Inputs"; TD-028 item 3)

01: "Space airborne priority: valid grind hop (if grinding), valid pre-landing technique, valid trick window, then
card-based additional jump; only consume one action per press." While a launch is open, a `JUMP_CONTEXT` press goes
first to the landing window (the pre-landing technique), if it is open and has taken no press, then to the trick
window under the same condition. Since task `03-rail-grinding` the grind hop comes before both: the press of a racer
that is on a rail at the start of the tick is not offered to the windows and is the hop of the movement (section
20.4). The card jump (Phase 06) does not exist yet and takes nothing. One press is used by one action at most: a
press that both windows would accept is the landing's. A
second press in a window that has taken one is `duplicate`; a press outside both is `outside_window` with a
`skill_missed` event; neither is taken, and it reaches the movement as in Phase 01 (a buffered jump request). On the
ground, and in the air without an open launch, `JUMP_CONTEXT` is the jump of Phase 01. `JUMP` (W) never goes to a
window: it never tricks and never lands. `docs/ARCHITECTURE.md` section 4.10 records the rule.

### 16.5 Payment, penalty and reasons

A landing without a hit or a fall is the "controlled landing": the trick is paid if its window took a press (10
base FLOW, one per launch), then the perfect landing is judged. On the eligible landing surface a press taken in the
last `seconds_to_ticks(0.15)` ticks up to the landing pays 15 base FLOW and the forward speed is kept; without one,
the racer keeps `landing_penalty_speed_factor` (0.85, TD-050 plan value) of its forward speed. A landing elsewhere
pays no landing and costs nothing (`not_eligible`); an ordinary jump on flat track opens no launch, costs nothing and
needs no input. A hit or a fall during the launch closes it unpaid (`hit`), and so does the finish (`finished`).
Both grants go through `FlowEconomy.grant` with their own keys (`SkillActionId` action codes 5 and 6 with the ids of
the trick and of the landing surface) in the one reward group of the launch: base cap 25 for the group kind `LAUNCH`
(01 "FLOW economy"), at most 40 after the multiplier (section 3). Every outcome has a record of the skill log
(section 10):

| Outcome | Reasons |
|---|---|
| `trick` | `granted`, `meter_full_combo_only`, `duplicate`, `ledger_full` or `invalid` (refused by the economy), `no_press`, `outside_window`, `hit`, `finished` |
| `perfect_landing` | `granted`, `meter_full_combo_only`, `duplicate`, `ledger_full` or `invalid`, `not_eligible`, `outside_window`, `hit`, `finished` |
| `landing_penalty` | `no_press`, or `outside_window` (a press came before the landing window) |

Events (section 9): `perfect_action` (tag `trick` or `perfect_landing`) per grant, `skill_missed`,
`landing_penalty`.

### 16.6 State and bytes

`LaunchState` in `RacerState.launch`, written after the skill state: the trick id of the open launch, T, C, and the
ticks of the trick press, of the landing press and of the last missed press, six ticks of 8 bytes (48 bytes).
`SNAPSHOT_VERSION` is 5. `RaceSimulation.restore` refuses a launch whose id is no launch of the course or whose
take-off or presses lie at or after the restored tick; a restore inside a flight replays it and pays it once.
Presentation reads a copy and never writes.

### 16.7 Camera and visuals

The follow camera keeps V2 at the apex of the launch and V3 for its landing with unchanged parameters
(`tests/camera/test_launch_view.gd`, 12 and 18 m/s, the four frame sequences; `COMMANDS.md` section 7.3): the
smallest margin of the racer in the air is 0.1895 of the viewport height (limit 0.1), the camera lifts at most
0.7098 m, 0.309 of the apex (limit 0.5), with no overshoot after the landing (limit 0.05 m) and at most 0.0135 m
from its rest height from 0.5 s after it (limit 0.02 m). On the ramp near the lip the top of the head of the racer
projects up to y 0.505, above the ground band of V2 (from 0.55), which holds on the flat surface (KI-067).
`CourseVisuals` draws the ramp as a wedge per lane and the eligible landing surface as a marking per lane from the
data; `tests/environment/test_course_visuals.gd` compares them with the data (proxy against mesh).

### 16.8 Tests

At 60 and at 120 ticks per second and at 12 and 18 m/s, on the greybox course and the fixture course of
`tests/flow/launch_kit.gd` (windows by the formulas of 01, not by the judge):

- `tests/flow/test_trick_landing.gd`: `test_the_greybox_course_holds_one_marked_launch_with_its_landing_surface`,
  `test_a_trick_press_on_the_first_and_the_last_tick_of_its_window_pays_10_at_landing`,
  `test_a_trick_press_outside_its_window_pays_nothing`, `test_no_trick_is_paid_before_the_landing_or_after_a_hit`,
  `test_a_landing_press_in_the_last_ticks_before_contact_pays_15_and_keeps_the_speed`,
  `test_an_earlier_landing_press_or_none_applies_the_landing_penalty_and_pays_nothing`,
  `test_ordinary_jumps_on_flat_track_have_no_penalty_no_reward_and_one_motion`,
  `test_trick_and_landing_pay_at_most_25_base_and_40_after_the_multiplier_at_every_tier`,
  `test_jump_context_spam_across_the_launch_gives_one_trick_and_one_landing`,
  `test_jump_and_jump_context_spam_on_flat_track_for_10_s_pays_nothing`, `test_jump_never_tricks_or_lands`,
  `test_a_press_that_both_windows_accept_is_used_for_the_landing_and_only_once`,
  `test_a_lane_change_started_in_the_trick_window_completes_and_avoids_a_hazard`,
  `test_the_launch_arc_is_one_parabola_in_two_runs_and_at_both_rates`,
  `test_a_restore_inside_the_launch_replays_it_and_pays_it_once`,
  `test_a_finish_during_the_flight_closes_the_launch_unpaid`,
  `test_the_launch_state_round_trips_and_refuses_what_the_judge_cannot_reach`.
- `tests/movement/test_launch_ramp.gd` (the ramp in the movement), `tests/race/test_course_safe_options.gd` (section
  16.2), `tests/camera/test_launch_view.gd` and `tests/environment/test_course_visuals.gd` (section 16.7),
  `tests/flow/test_flow_state.gd` (version 5) and `tests/data/test_flow_defaults.gd` (section 12).
- The race pins changed with version 5 and were re-pinned (section 8); the pins of `MotionState` are unchanged.

## 17. The skill guards and recovery with FLOW (task `02-skill-gate-suites`; gate criteria G1 and G3)

Plan section 4.1: "On the greybox course and on an open fixture course, at 12 and at 18 m/s, at both tick rates,
each scenario below gives **FLOW 0, combo 0, Powerstep charge 0 and no skill grant**, except the one legitimate
reward per opportunity identity where the scenario passes a real opportunity (then exactly that reward, once)".
Plan section 4.3 defines a crash (section 7 quotes it). "A builder cannot change these; a reviewer applies them as
written." The guards are checks, not rules: this task changed no rule of sections 1 to 16 and no file of
`scripts/`. Every check found its failures in the test kits, never in the game (17.5), so no TD entry was needed.

### 17.1 Courses, runs and the definition of zero

- **The open fixture course** `tests/flow/fixtures/guard_course.gd`: open track from the start line to 300 m, then
  in the middle lane a full blocker at 400 m (proxy 12), an overhead sign at 460 m (22) and the scheduled blocker
  of the greybox course at 520 m (32), each with the opportunity that the authoring rules of section 14.2 derive,
  a marked launch (ramp in lane 2 from 600 to 606 m, landing surface to 660 m, group 900) and a gap at 700 m (42)
  whose recovery anchor lies at 590 m, before the ramp; checkpoints at 250 and 500 m, finish at 760 m. A run of
  10 s at the cap of 18 m/s from the start covers 180 m and reaches no window.
- **The clear stretches of the greybox course** (`Guard.clear_stretches`): the places of the centre of a racer
  that meet no proxy (from half a racer before its reach to half a racer after it), stand between no approach
  trigger and the clearance of its opportunity (plus half a racer), and lie on no ramp or landing surface; at
  least 10 m long, with 1 m kept to each end. A run on clear track is put back to the start of the next stretch
  by a restore ("placement", `PerfectKit.place`) before it could leave its stretch; a placement keeps FLOW, the
  paid keys and the attempts, so nothing it leaves behind is lost from the count.
- **A run** steps `RaceSimulation.step`, the only place where a reward is decided, and counts the FLOW events of
  every tick (`flow_granted` with its FLOW, `perfect_action`, `powerstep_qualified`, a `combo_changed` that steps,
  `hit`, `fell`; every grant, combo step and qualified transition publishes one, section 9), then reads the FLOW
  state of the racer through `copy_state_to` (meter, combo, charge, chain, ledger keys, attempts) and the records of
  the skill log with the dropped ones counted (section 10).
- **Zero** (`Guard.judge_zero`): no grant, perfect action, qualified transition or combo step in any tick; meter,
  combo, charge, chain, ledger and attempts 0 after the run; no hit or fall; at least the race time of the scenario.

The runs live in kits that the default run and the guard tool share (`tests/flow/guard_kit.gd`,
`guard_boost_kit.gd`, `guard_repeat_kit.gd`, `guard_fuzz_kit.gd`, `guard_recovery_kit.gd`; `docs/TESTING_GUIDE.md`
section 9.8), so both apply one definition: the default run holds a short or small seeded sample (seed 20261225),
the tool the full set (seed 20261226).

### 17.2 The guards of G1 (plan section 4.1)

Every guard runs on both courses, at 12 and at 18 m/s and at 60 and at 120 ticks per second. The lines of the tool
are those of `skill_guards.jsonl` (**SG** section 16; 304 lines, all `pass`).

| Guard | As applied | Default run | Tool |
|---|---|---|---|
| **E1** empty weave | Rounds of eight lane changes from the middle lane, right, right, left, left, left, left, right, right: every pair of neighbouring lanes of the five, both ways, each pressed in the tick after the one before completed (back to back); every second round presses each change twice in two ticks that follow each other, so the second press is the queued shift; once without E and once with E held (let go for one tick per round). 10 s; at least three lane changes per round; zero | `test_skill_guard_weave.gd`: the clear stretches against the data, then both weaves for 10 s | `e1_weave`, `e1_weave_e_held`: 8 lines each, 60 or 64 lane changes per line on the fixture course, zero |
| **E2** action spam | JUMP, JUMP_CONTEXT, SLIDE, BOOST and E pressed in every tick and at seeded intervals (gaps of 0 to three lane changes; E held for a seeded time from each press); zero, and the record of every press: none for a jump or a slide, `refused` / `not_enough_flow` for each BOOST, `powerstep_cashout` / `empty_chain` for each release of E. Across the marked launch (from 10 m before the ramp until 1.5 s of way beyond the lip) JUMP_CONTEXT in every tick, at seeded intervals, from the tick after the take-off, and JUMP in every tick: at most one trick and one perfect landing, no more than the launch group (25 at combo 0), JUMP never tricks or lands, JUMP_CONTEXT from the take-off pays both once | `test_skill_guard_spam.gd`: 2 s per spam on flat track, the four patterns across the launch | `e2_<action>_every_tick`, `e2_<action>_seeded` (10 s; for example 600 presses and 600 `empty_chain` records of E every tick at 60 ticks/s), `e2_launch_<pattern>` |
| **E3** repeated opportunity | Each source paid once by a first pass (perfect dodge of the blocker with its qualified Powerstep in one group, perfect slide under the sign, trick and perfect landing of the launch), with E held. Replay: each first pass restored to its start, to the tick after its press and to the tick after its grant and replayed with the same inputs: every tick has the hash of the first pass, and the meter, the keys and the paying records are those of one payment. Repeat: a real minor hit, major hit and fall (the racer runs into the proxy or the gap) until the recovery and its protection are over, then each pass again with the same presses: `duplicate` for every outcome, no grant, qualified transition, perfect action or combo step; on the fixture course the respawn before the ramp flies the launch again first, also `duplicate` | `test_skill_guard_repeat.gd` | `e3_replay_after_restore`, `e3_repeat_after_recovery` (for example: first passes 15 + 15 + 25 = 55; crashes 55 → 27, 27 → 13, 13 → 6, each one crash record) |
| **E4** seeded fuzz | Each tick presses nothing (one tick in two), one of LANE_LEFT, LANE_RIGHT, JUMP, JUMP_CONTEXT, SLIDE, BOOST and E, or two of them, and turns the hold of E over one tick in ten, from one seeded stream. On clear track a sequence of 5 s gives zero. Over a whole course the FLOW granted is at most the bound of the distinct opportunities reached: 40 (`group_cap_flow`, after the multiplier; a hazard with its Powerstep and a launch alike) for each reward group whose approach trigger or ramp start the racer reached, plus under `FLOW_ONLY` 60 (the highest FLOW of a cashout, section 15.6) for each dodge opportunity reached, since every link of a chain is a qualified transition on its own dodge opportunity | `test_skill_guard_fuzz.gd`: 4 sequences on clear track per rate; 4 runs of 10 s over the hazards per rate, both variants, each with a bound above 0 | `e4_clear_random`: 2,000 sequences per rate (8 lines of 500), zero in every one; `e4_course_random`, `e4_course_random_flow_only`: 96 runs from the start to the finish, bounds 160 (280 under `FLOW_ONLY`) on the fixture course and 1,680 (2,820) on the greybox course; 7 runs were paid one perfect action (15), the others 0 |
| **E5** empty boosts | Pairs from the same bytes, the run with the presses or releases and a control run without them: BOOST at 0 and at 39 FLOW, a release of E with an empty chain (plain, and after an empty weave with E held) and a second cashout inside 1.5 s (in the mini-turbo of a real first cashout and in its lockout, and in the lockout of `FLOW_ONLY`). Pass: the forward speed equal in every tick, no grant and no spend, the same meter changes, no boost, Overdrive or cashout in either run, each refusal with its reason in order (`not_enough_flow`, `empty_chain`, `mini_turbo_active`, `lockout`), and for BOOST and the empty chain the same state at the end with E up (a refused release with a chain consumes it, section 15.5, so the second-cashout pairs differ there by design) | `test_skill_guard_boost.gd`: 1 s per pair | `e5_*`: 5 s per pair, 48 lines |

01 "Acceptance tests": bullet 2 ("Powerstep empty zigzags produce zero charge") is E1 with E held, bullet 3 ("Same
hazard can't award multiple duplicate events, even after respawn/replay") is E3, bullet 4 ("Trick spam on flat track
gives zero") is E2, and the thresholds, spends and crash of bullet 7 are E5 and G3. The suites of sections 14.7,
15.8 and 16.8 show the paid side of each source (exactly one reward where a real opportunity is passed).

### 17.3 Recovery with FLOW (G3, plan section 4.3)

The rule is section 7 (TD-046). Where it is proven:

- **The deductions** (`tests/flow/test_recovery_with_flow.gd`,
  `test_a_crash_of_each_kind_with_flow_combo_chain_and_a_boost_deducts_once`, both rates): on the fixture course a
  real minor hit (the sign), major hit (the scheduled blocker) and fall (the gap), each with 81 FLOW, a combo of 4,
  a chain of two transitions and either a boost with a mini-turbo of tier 1 or an Overdrive, put in one tick
  before the harm. In the tick of the harm: the harm, `combo_changed`, `boost_ended` or `overdrive_ended`,
  `flow_lost` (41), `chain_expired` and, with the mini-turbo, `mini_turbo_ended`, in catalogue order, each tagged
  with the kind; the meter keeps 40 = floor(81 × 50 / 100); combo and grace 0; the boost or Overdrive ended and its
  cooldown started; chain, charge and mini-turbo gone, and the lockout of an ended mini-turbo started; one `crash`
  record with the kind.
- **Protection**: in the same test, until the recovery and its protection are over there is no hit, no fall and
  no second `flow_lost`, one `recovered`, the meter still 40 and one crash record; a fall respawns at the anchor
  with its checkpoints and deducts nothing more. `tests/flow/test_flow_crash.gd` shows the same on the three
  recovery scripts of Phase 01 and the floor for the meters 0 to 100.
- **A respawn re-opens no paid opportunity and skips no checkpoint**
  (`test_a_respawn_reopens_no_paid_launch_and_skips_no_checkpoint`, both rates): the launch paid in full (25), then
  the fall into the gap beyond it with FLOW, a combo, a chain and a boost; the respawn at 590 m lies before the
  paid ramp with the checkpoints and the stage it had; the paid keys stay; the launch flown again with the same
  presses pays nothing (`trick` and `perfect_landing` each `duplicate`); the racer finishes after every checkpoint
  without another harm. E3 shows the same for the hazards (17.2).
- **The recovery scripts.** `recovery_skill` (`resources/maps/greybox_scripts/recovery_skill.tres`, recorded by
  `tests/flow/record_skill_recovery.gd` with the pilot `tests/flow/skill_pilot.gd`) presses perfect slides 42 and
  103 and perfect dodges 82 and 123 (15 each), BOOST (spends 40 of 60), and runs into the gap 142 with 20 FLOW, a
  combo of 3 and the boost running: the combo becomes 0, the meter keeps 10, the boost ends, one `crash` record
  `fall` with −10, the respawn at the anchor of 290 m keeps checkpoint 1 of 3; the perfect slide under 172 after
  it pays 15; finish after the three checkpoints in order (tick 3932 at 60, 7864 at 120 ticks per second; **SG**
  section 14). `test_the_recovery_script_with_skill_actions_reaches_a_validated_finish` checks it against its
  pinned hash, tick and fraction at both rates. The three Phase 01 recovery scripts keep their finishes and pins
  in `tests/race/test_recorded_scripts.gd`, and `tests/movement/test_recovery.gd` is unchanged. A second run of
  all four gives the same state hashes at both rates: the long test
  `test_a_second_run_of_each_recovery_script_gives_the_same_hashes` and the eight `g3_recovery_script` lines of
  the tool (`hashes_equal` true, `problems` empty).

### 17.4 The guard tool

`tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=<file>` runs every scenario of 17.2 and
the scripts of 17.3 and writes one JSON line per scenario (scenario, rate, speed, seeds, FLOW granted, combo,
charge, grants, bound, verdict and the facts of the run) and a summary line; exit code 0 only if every line passes,
1 on a failure, 2 for wrong arguments. `--inject=paid_weave` adds a weave in which a grant of 15 FLOW is submitted
through the test entry point (section 11), as a source that paid an empty weave would: its line fails and the tool
exits 1 (**SG** section 17). Arguments and output: `docs/TESTING_GUIDE.md` section 9.7.

### 17.5 Findings and limits

- **No defect of the game was found.** The failures on the way were defects of the test kits, each fixed and
  recorded with its failing run (**SG**): a press-count floor too high for seeded gaps (section 5), an inner class
  named like an engine enum (section 8), the end hash of an E5 pair taken with E down and a pair too short for a
  release (section 9), a fall that has no kind tag (section 11), FLOW read through `copy_racer_to`, which by its
  contract copies motion and progress only (section 14), a time limit of a test too short to reach the finish
  (section 14), and whole-course E4 lines that counted no lane changes or records (section 16).
- **Random input meets a window rarely**: 7 of the 96 whole-course runs of the tool were paid, one perfect action
  each, so the bound of E4 is met far below its value; the suites of sections 14 to 16 and E3 show the paid side.
- A placement by restore is a device of the tests; the human feel of the windows is not judged here (plan section 9,
  EXT1).

## 18. Skilled run against safe run (task `02-skilled-vs-safe`; gate criterion G2)

The definition is `docs/plans/PHASE_02.md` section 4.2, applied as written. No rule of sections 1 to 17 changed. The
game code gained only the holds of E in recorded scripts (18.1) and run-time savings that keep every result to the
bit (`development/autonomy/evidence/02-skilled-vs-safe/COMMANDS.md` section 5). The balance numbers and their
findings are in `docs/BALANCE_NOTES.md`; the cashout decision is TD-051.

### 18.1 The scripts and the pilot

- **Two recorded scripts** beside the Phase 01 scripts in `resources/maps/greybox_scripts`: `skill_safe` (20
  presses, no hold) and `skill_skilled` (59 presses, 10 holds of E). They hold seconds, converted to ticks at load,
  and play at every tick rate. Course `greybox_01`, race seed 20261216, slot 0 (start lane 2), 12 m/s, the defaults
  of `FlowConfig`, no cards. `RaceInputScript` holds a key down from `hold_from_seconds` up to, not including, the
  tick of `hold_until_seconds` (`hold_bits`); `InputScriptPlayer` writes it into `InputFrame.held` and presses it in
  the first tick, as `RaceInputSampler` gives a key that goes down. A script without holds plays as before.
- **Written by a pilot, not an AI**: `tools/dev/godot --headless -s res://tests/flow/record_skill_runs.gd` records
  the presses of `tests/flow/skill_run_pilot.gd` in one closed-loop race at 120 ticks per second. Every press
  follows a documented rule from the course data, the opportunity windows and the tunables (the head of the pilot);
  there is no random number and no search beyond the one dynamic programme of the route.
- **Safe**: every full or scheduled blocker is left by a lane change 0.67 s before its reach (its last safe
  initiation about 0.57 s ahead, outside the 0.20 s perfect and the 0.40 s challenge window), every sign slid under
  0.40 s and every barricade or gap jumped 0.30 s before its centre; back towards lane 2 on free track; never E,
  never BOOST, never the lane of the ramp. `tests/flow/test_skilled_vs_safe.gd` checks against the opportunity data,
  by the formula of `tests/flow/perfect_kit.gd`, that it starts no action inside a perfect window, and that it holds
  nothing and never presses E, BOOST, a card or `JUMP_CONTEXT`.
- **Skilled**: one opportunity per row of the course and the launch, with the fewest lane changes; perfect dodges
  and slides pressed in the middle of their windows; E held for a Powerstep on each dodge, the chain 111-123 cashed
  out at tier 2; the trick and the perfect landing in the middle of their windows; BOOST 0.05 s after it becomes
  legal. 11 perfect dodges, 10 perfect slides, the trick and the landing at both rates; 11 qualified transitions,
  10 mini-turbos.
- **Early and late slide** (rules added after the first runs of 06 experiment 3): where the dodge of the scheduled
  blocker 202 comes late, the racer would move under sign 191 of the next planned slide. The pilot then presses the
  slide in the lane of the dodge, in the tick in which E goes down for it (it matches no opportunity there, so no
  rate pays it), if a lane change at that dodge would still meet the sign or pass it by less than 0.05 s; a late
  slide with the dodge is the fallback. Without the rule the candidates of `group_cap_60` and `group_cap_75` were not
  clean: at 120 ticks per second a hit of sign 191; with a late slide only, the slide was needed (and paid) at 120
  ticks per second and not at 60, where the racer stood 0.12 m further on, so the replay at 60 lacked 15 FLOW, lost a
  boost and met five hazards. Both verdicts of the validator were right. The committed scripts are unchanged: the
  long test presses them again to the bit.

### 18.2 The comparison tool

`tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=<file>` plays both scripts at 60 and at
120 ticks per second, each twice, under `CleanFinishChecker` (`tests/flow/skill_comparison_kit.gd`), and writes one
JSON line per run (script, rate, finish tick and fraction, race seconds, hashes, hits, FLOW granted and spent, boosts,
Overdrives, mini-turbos, cashouts, perfect actions, the share of racing ticks with a multiplier above 1, the longest
continuous multiplier interval, the boost share, the largest effective speed), one line per configuration with the
verdict and the improvement in percent beside the band of 06 (5 to 12 %), and a summary. Exit code 0 only if plan
section 4.2 holds (the skilled finish strictly earlier at both rates, no effective speed above 18 m/s, equal hashes on
the repeat, both runs clean), 1 otherwise, 2 for wrong arguments. `--experiment=1|2|3` runs the configurations of 06
experiments 1 to 3; single settings are `--scenario`, `--variant`, `--combo-cap`, `--grace`, `--group-cap`,
`--boost-threshold` and `--boost-at`. Each configuration other than the baseline changes a copy of the tunables (or
what the pilot does with E or BOOST) and lets the pilot press its candidate again with them; the safe script stays
the committed one. `tests/flow/balance_tables.gd` writes the tables of `docs/BALANCE_NOTES.md` from the logs.
Arguments and output: `docs/TESTING_GUIDE.md` section 9.9.

### 18.3 Result (log `skill_comparison.jsonl` of the evidence)

| Rate | Safe finish | Safe s | Skilled finish | Skilled s | Improvement |
|---|---|---|---|---|---|
| 60 | 3794 + 0.537312303970785 | 60.242 | 3442 + 0.780780945548513 | 54.380 | 9.732 % |
| 120 | 7589 + 0.0652886996249287 | 60.242 | 6885 + 0.8440775067232819 | 54.382 | 9.728 % |

Both inside the band of 06 experiment 1. The skilled run: FLOW 775 granted and 760 spent, 19 boosts, no Overdrive, 10
mini-turbos, a multiplier on 60.2 % of the racing ticks, at most 2.27 s in a row, largest effective speed 14.4 m/s.
`tests/flow/test_skilled_vs_safe.gd` asserts the verdict in the default run with the finish tick, fraction, final
hash and hash digest pinned per rate and script; the second run and the pilot pressing the committed scripts again
are its long tests. Re-pinning: the head of that suite.

### 18.4 Limits

- The pilot is not a player: "safe" and "skilled" are its two rule sets on one course and one seed. The human feel
  of 06 experiment 1 and of the Powerstep is unverified (KI-007; plan section 9, EXT1).
- No AI racer exists yet; the uptime measures are of one racer alone (`docs/BALANCE_NOTES.md` section 5).

## 19. Feedback: the FLOW panel, the callouts, the effects, the camera and the read-out (task `02-flow-hud-feedback`)

01 "HUD and audiovisual feedback": "FLOW meter shows value, ready state, Overdrive state and combo tier. Contextual
text: PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING, GRIND, GOLD STEP ... Brief feedback, no giant notifications
over hazards ... Powerstep sparks show charge, small optional three-pip feedback ... Local character colour remains
identity; tier colour plus shape/label communicates state ... Reduced flashes, effects, speed lines, camera shake".
Decisions: TD-052 (camera), TD-053 (effects), TD-054 (panel and callouts), TD-055 (KI-056). Everything of this section
is presentation: it reads copies of the race state (the two state copies of `SimulationDriver`) and confirmed events
(`RaceEventBus.event_confirmed`), writes no simulation state (rule R6) and decides no reward. The sounds were
built by task `02-flow-audio-cues` (TD-056; the head of this document names its cues); final HUD art and final
effects are Phase 09, the licensed display type KI-008, athlete
poses, portraits and emblems Phase 07. All shapes, colours and sizes here are TEMPORARY. The outputs of the task
are in `development/autonomy/evidence/02-flow-hud-feedback/` (`COMMANDS.md`, `CAPTURES.md`).

### 19.1 Where the code is

| Part | Where | Reads |
|---|---|---|
| FLOW panel | `scripts/ui/flow_view_model.gd` (`FlowViewModel`), `scripts/ui/hud_flow_panel.gd` (`HudFlowPanel`) | The `FlowComponent` of the local racer in each state copy; confirmed `flow_granted` |
| Callouts | `scripts/ui/hud_callout_model.gd` (`HudCalloutModel`), `hud_callout_stack.gd`, `hud_callout_row.gd` | Confirmed `perfect_action`, `powerstep_qualified` and `flow_granted` of the local racer; the ledger keys of its `FlowComponent` in the state copy after their ticks (section 19.3) |
| Speed lines and the Overdrive flash | `scripts/ui/hud_boost_overlay.gd` (`HudBoostOverlay`) | The boost kind of the local racer; confirmed `overdrive_started` |
| Offscreen indicators | `scripts/camera/offscreen_indicators.gd` (`OffscreenIndicators`), `scripts/ui/hud_offscreen_markers.gd`, `hud_offscreen_marker.gd` | The drawn camera; each rival between its last two states |
| Effects of the shown racer | `scripts/racers/racer_effects_model.gd` (`RacerEffectsModel`), `racer_effects.gd` (`RacerEffects`), `racer_effects_config.gd`; data `assets/effects/racer_effects.tres` | `PowerstepState` and `BoostState` of the shown racer, its motion |
| Camera | `scripts/camera/follow_camera_model.gd` (the field-of-view spring and the shake), `follow_camera_config.gd`; data `resources/camera/follow_camera_config.tres` | The boost kind of the shown racer; confirmed `hit` |
| Developer read-out | `scripts/debug/skill_readout.gd` (`SkillReadout`, key F5; debug builds only) | The skill log, `SkillState`, `FlowComponent`, `PowerstepState` |
| Wiring | `scripts/ui/race_hud.gd` (`RaceHud.configure(..., flow)`), `scripts/app/race_screen.gd` (`refresh_view`) | The FLOW tunables of the race: `AppContext.flow_config`, loaded from `resources/flow/flow_config.tres` (KI-064) |

### 19.2 The FLOW panel (08 section 5; TD-054 items 1 to 4)

- **Empty state** until the first grant of the race: a confirmed `flow_granted` of the local racer, or a state copy
  that holds FLOW, a combo or a running boost. The panel then shows its title and unlit segments and no number, so it
  never shows a value that the state does not hold.
- **Value** as "64 / 100" (the meter of the state and `meter_max_flow`).
- **Segments.** Ten, so that both thresholds lie on a segment boundary; a marker stands after the fourth. A segment
  lights only for a whole tenth that the value holds (`FlowViewModel.lit_of`: 39 lights three, 40 four, 100 ten).
  Lit segments run from cyan to purple; at a full meter or a running Overdrive the panel takes its gold style.
- **Status line.** READY from `boost_threshold_flow` (40; not at 39), OVERDRIVE READY from
  `overdrive_threshold_flow` (100), BOOST or OVERDRIVE while one runs (a running one comes first).
- **Combo.** "COMBO N" with the combo count of the state, and the tier "×N" beside the title: the multiplier of the
  next qualifying event, by the rule of `FlowEconomy.tier_multiplier` (section 2). Both are empty without a combo.
- **Updates.** The view model emits `meter_changed`, `status_changed` and `combo_changed` only when a value of the
  group changed, after it took every value of the state, and the panel assigns a text, a style or a segment only
  then; its nodes are made once (09).

### 19.3 The callouts (01; MASTER 10; TD-054 item 5)

| Callout | Confirmed event and tag | Shape (theme style) |
|---|---|---|
| PERFECT DODGE | `perfect_action`, `perfect_dodge` (section 14) | slanted bar (`callout_dodge`) |
| PERFECT SLIDE | `perfect_action`, `perfect_slide` (section 14) | flat bar (`callout_slide`) |
| TRICK | `perfect_action`, `trick` (section 16) | disc (`callout_trick`) |
| CLEAN LANDING | `perfect_action`, `perfect_landing` (section 16) | grounded box (`callout_landing`) |
| GOLD STEP | `powerstep_qualified`, `gold_step` (section 15) | outlined bar slanted the other way (`callout_gold`) |
| GRIND | `perfect_action`, `rail_grind` (section 20.6; task `03-traversal-feedback`) | rounded purple bar that climbs (`callout_grind`) |
| RAIL TRANSFER | `perfect_action`, `route_transition`, the id of a rail transfer of the course (section 22.2) | two purple rails side by side (`callout_transfer`) |
| ROUTE TRANSITION | `perfect_action`, `route_transition`, any other id: a technical connector (section 22.2) | cyan corner that turns (`callout_route`) |

A refused grant publishes no event (section 10), so it never shows a callout. The FLOW shown with a callout ("+15
FLOW") is the FLOW of its own grant (task `03-traversal-feedback-fix1-1`; TD-064 item 1 narrows TD-054 item 5, under
which the sum of the tick went to its first callout). Every accepted grant of a racer appends its reward key to the
ledger (section 4) and publishes one `flow_granted`, in the order of payment, so the k-th `flow_granted` of the racer
in a race pays the k-th key of its ledger; the key holds the id and the action code of the grant. The HUD keeps the
`flow_granted` and callout events of the local racer until it takes the state copy after their ticks (the same
frame, before the callouts run down); each callout then takes the FLOW of the grant of its tick whose key has its id
and the action of its kind: dodge 1, slide 2, trick 5, landing 6, rail 7, transition 8 (sections 14, 16 and 20). A
GOLD STEP, whose event carries the charge, takes the Powerstep grant (action 3) that is as many before it in its tick
as its `powerstep_qualified` is among those of the tick. A callout whose own grant paid 0 (a Gold Step that shared the
reward group of a perfect dodge, section 15.3; a full meter) shows its label alone, and a grant of another action (a
draft point, a cashout, a token, a Powerstep below GOLD STEP) is never added to a callout. If the new keys of the
ledger are not exactly the grants taken (a grant never published, a restored state), the callouts of that state show
their labels alone. A callout lasts
`HudConfig.callout_seconds` (1.2 s of frame time, at most 2.0); at most three are shown, the newest at the bottom,
in the reserved region above the FLOW panel, outside the centre corridor x 0.25 to 0.75, y 0.20 to 0.80 at 1920x1080,
1280x720 and ultrawide. Each kind has its own label and shape as well as its colour; the athlete colour is not used
for a state. The three rail callouts came with task `03-traversal-feedback` (section 22).

### 19.4 Powerstep, boost and Overdrive effects (01 "Powerstep", "Boost and Overdrive"; TD-053)

- **Sparks** leave the shoes while a skid runs (`PowerstepState.skid_ticks_left`) and more slowly while the chain
  holds charge. Their tier is the charge (at least 1 in a skid): tier 1 Powerstep a cyan cube, tier 2 Hyperstep a
  purple prism, tier 3 Gold Step a gold diamond.
- **Pips:** three behind the heels while a skid runs or charge is held, as many lit as the charge (in the shape and
  colour of its tier), the others dim rings.
- **Trails:** two flat streaks behind the shoes, by priority Overdrive (gold), boost (cyan), mini-turbo (its tier),
  skid (the tier of its sparks); an Overdrive adds the accent band in the colour of the athlete.
- **Caps:** each effect is a ring pool of fixed size (sparks 24, 6 with reduced effects; trail 20; accent 20; pips 3);
  a new particle replaces the oldest. Births follow clocks of the drawn race time, and each spark direction comes from
  a generator seeded with the racer and its clock tick, so the same race drawn at other frame intervals gives the
  same sparks.
- **Screen:** speed lines in the outer band of the picture while a boost (cyan) or an Overdrive (gold) of the local
  racer runs (`HudConfig.speed_line_count` 16, at most 32), and a gold edge flash of 0.3 s when its Overdrive starts.

### 19.5 Camera (MASTER 6; TD-052)

The field of view widens by `boost_fov_degrees` (1.5) in a boost and `overdrive_fov_degrees` (3.0) in an Overdrive
through a critically damped spring advanced in the two parts of a frame (V4: independent of the frame interval). A
confirmed `hit` of the shown racer starts a shake of `shake_amplitude_m` (0.06 m) over `shake_seconds` (0.35 s), a
function of drawn time alone. Offscreen indicators (an arrow in the athlete colour with the athlete name) stand on
the edge of the picture for rivals outside the view only. Indicators on the same edge are spread along it so that
no two arrows and names lie on each other (rivals behind the camera all point to nearly one place of the bottom
edge; found in the captures of the task, TD-054 changes). The FLOW panel is 512 px wide on the canvas of 1080, the
width its widest state needs (`OVERDRIVE READY` with a combo of three digits).

### 19.6 Reduced motion and reduced effects (MASTER 14; TD-053 item 5)

`AppContext.reduced_effects` or `AppContext.reduced_motion` turns off the shake, the flash, the speed lines, the
trails and the accent band, and caps the sparks at their reduced cap; the pips stay, because they show the charge.
Reduced motion also turns off the widening of the field of view. The callouts and the FLOW panel are information
and stay.

### 19.7 The developer read-out (01 "Developer HUD"; TD-014; rule R9)

`SkillReadout` (F5 in a debug build; the debug module is loaded by path in debug builds only) lists, for the racer on
the race screen: its FLOW, combo and grace, its boost or Overdrive with the ticks left and the cooldown; the Powerstep
chain (charge, chain count, the last qualifying transition and its opportunity, E held, skid, lockout); the active
speed sources and the strongest one as the movement takes it; the approach timing of its skill attempts (per
opportunity id the tick of the first move, the last safe initiation, the margin and the verdict); and the newest
records of the skill log with the outcome and reason of each grant, refusal and activation. It refreshes every ten
frames and writes nothing of a race. The host/prediction mismatch of 01 is Phase 05.

### 19.8 Tests

| Statement | Suite |
|---|---|
| Value, segments, READY at 40 and not at 39, OVERDRIVE READY at 100, combo count and tier, boost and Overdrive follow scripted states at 60 and 120 ticks per second; the empty state before the first grant | `tests/ui/test_flow_view_model.gd` |
| 600 frames with grants, a boost and an Overdrive: node ids unchanged, a text assigned only on a frame whose source changed (`FLOW_HUD_ASSIGNMENTS`); each callout only for its confirmed event, never for a refusal, gone after its duration, outside the centre at three sizes, its own shape and label | `tests/ui/test_flow_hud.gd` |
| Indicators shown if and only if the rival is outside the view; speed lines at their cap and outside the centre; the flash brief and local only; reduced flags | `tests/ui/test_hud_feedback.gd` |
| Spark, pip and trail tiers from `PowerstepState`; each effect at or below its cap over a scripted race of 60 s (`RACER_EFFECTS_CAPS`); the reduced flag | `tests/racers/test_racer_effects.gd` |
| The widening and the shake bounded by data and independent of the frame interval (1/60, 1/165 s and the irregular sequence against 1/120 s); V2, V5 and V7 during boost and Overdrive at 12 and 18 m/s; reduced flags | `tests/camera/test_boost_view.gd` |
| The race screen hands the feedback to the camera and the HUD; the races take the FLOW data file | `tests/app/test_race_screen.gd` |
| KI-056: a lane change is drawn in the frame of its first tick or the next (TD-055) | `tests/app/test_simulation_driver.gd` |
| The read-out lists its values, changes no hash and exists in a debug build only | `tests/debug/test_state_readout.gd` |
| No colour literal in the new HUD files | `tests/ui/test_ui_theme.gd` |

## 20. Rails and route transitions: the rail grind and the perfect route transition (task `03-rail-grinding`; TD-058)

01 "Rail grinding and parkour": "Authored rail splines with entry volumes, target exit, speed cap and required
clearance. Snap only inside valid entry tolerance and with suitable velocity; visual lean and sparks. Maintain
forward travel, jump to next rail or exit via contextual input; lane change only at marked transfer connectors.
[...] Use normal movement, safe recovery and checkpoint progression when exiting. No rail hopping to skip
checkpoints or reset opportunity IDs. Begin with two rails and one transition in greybox before final art." 01
"Perfect actions": "Rail grind | Enter tagged rail from valid jump/route and complete designated section or exit
cleanly. | 10" and "Perfect route transition | Successfully traverse authored technical connector with
timing/clearance condition. | 20". Plan: `docs/plans/PHASE_03.md` sections 4.2 (row C3), 4.3 (I3, I5, I7) and 4.4.
Decision: TD-058. Code: `scripts/movement/grind_rail.gd`, `rail_transfer.gd`, `rail_field.gd`, `grind_state.gd`,
`route_connector.gd`, `movement_integrator.gd`; `scripts/flow/grind_judge.gd` (`GrindJudge`, owned by
`SkillActionValidator`); `scripts/race/race_course.gd`, `race_setup.gd`, `race_simulation.gd`. Classes and their
declarations: `docs/ARCHITECTURE.md` section 4.27. Evidence: `development/autonomy/evidence/03-rail-grinding/`
(`COMMANDS.md`, `RAIL_WINDOWS.md`). The movement decides what a racer does on a rail; the judge reads the events of
the tick and decides the rewards. The pack gives no number for a tolerance, the entry speed, the cap of a rail or a
window: section 20.9 lists the plan values of TD-058.

### 20.1 Place in the tick

Per racer (section 1), on a course that has a rail or a technical connector (`SkillActionValidator.judges_rails()`;
a course without either moves and is judged as before, to the bit):

- Before step d a `JUMP_CONTEXT` press of a racer that is on a rail is not offered to the windows of an open launch
  (section 20.4).
- Step d: `MovementIntegrator.step_on_course(..., ground, grind)` moves the racer with its `GrindState`: it snaps
  on to a rail, rides, hops, transfers and leaves the rail (sections 20.3 to 20.6) and reports each as an event bit
  (`GRIND_STARTED`, `GRIND_ENDED`, `GRIND_HOPPED`, `TRANSFER_STARTED`, `GRIND_TRANSFERRED`, `GRIND_LOST`,
  `TRANSFER_MISSED`) with the rail and the transfer in the `StepReport` (`rail_id`, `transfer_id`; the transfer
  whose window a lane press missed has a field of its own, `missed_transfer_id`: section 20.5).
- Step f, after `after_movement` and `after_launch`: `SkillActionValidator.after_grind` (the `GrindJudge`) for
  every racer, also one that has finished (it keeps the entry tick of its grind in step and gets no record, no
  event and no grant). In this order: a jump or a hop of the tick is noted as the last take-off; what an earlier
  tick left open (an undecided exit, an open transition) is closed by a hit or a fall of this tick or paid by its
  landing or snap; the rail events of the tick are judged; a crossing of a technical connector is judged.
- Step h: `finish_grind` closes what is open at the finish unpaid.

### 20.2 The data: a rail, a transfer, a technical connector

| Data | Fields | Notes |
|---|---|---|
| `GrindRail` (`RaceCourse.rails`) | `id` (the opportunity id of its rail grind) and `group_id` (its reward group); `route_id`; `start_s` to `end_s` (the designated end is the target exit); `lane` (the lateral line is the centre of this lane of its route, so a racer that leaves a rail is in a lane); `height_s` / `height_m` (knots of the height above the route surface: linear between two knots, level beyond the first and the last, 0 m without knots); `entry_s` (the centre of its entry volume); the six plan values of section 20.9 | One id name space with the skill opportunities, the tricks, the landings, the transfers and the transitions of the course |
| `RailTransfer` (`RaceCourse.rail_transfers`) | `id` (the opportunity id of its perfect route transition) and `group_id`; `from_rail_id`, `to_rail_id` (two rails in adjacent lanes of one route); `at_s` (where its window opens on the rail that the racer leaves); `window_seconds` | The marked transfer connector of 01 |
| `RouteConnector` with `technical = true` | `transition_id`, `transition_group_id`, `transition_window_seconds` | A fork, a merge or a drop of the route graph (TD-057) that pays a perfect route transition |
| `RailField` | Built once at set-up by `RaceCourse.build_rail_field()` | What the movement reads, like `HazardField`; null on a course without rails |

`SkillActionId` action codes: 7 for a rail grind (`GrindRail.ACTION_CODE`), 8 for a route transition
(`RailTransfer.ACTION_CODE`).

### 20.3 The snap and the ride

**The snap.** After the move of the tick, the sweep against the hazards and a route change, and before the ground
of the tick is asked: a racer that is on the ground or in the air, that did not ride a rail in this tick, was not
hit in it, is in no recovery and crossed no connector, snaps on to the first rail of its route, in the order of
the course, for which all of these hold. Each boundary value is inside:

| Condition | Rule (`RailField.entry`) |
|---|---|
| Along the route | `abs(s - entry_s) <= entry_s_tolerance_m` |
| Across the route | `abs(lateral - line of the rail) <= entry_lateral_tolerance_m`, and the racer moves to the lane of the rail (`lane_to`): it is in that lane, or in the last part of a lane change into it |
| In height | It is not rising (`vertical_speed <= 0`) and started the tick on or above the route surface; the height H of the rail where it is satisfies `start height >= H - entry_height_tolerance_m` and `end height <= H + entry_height_tolerance_m`. The test is swept over the tick, so a fast fall cannot pass through the volume between two ticks at any rate |
| Speed ("suitable velocity") | `forward_speed >= min_entry_speed_mps` |

A racer in the air that comes down on the rail is the "valid jump" of 01 (`grind_started` with the tag `jump`); a
racer on the ground at a rail whose height is within the tolerance of the surface is the "route" entry (tag
`route`). A racer that slides or recovers does not snap. The snap puts the racer on the line and at the height of
the rail, in its lane, in the mode `GRINDING`, without vertical speed, without a lane change, a queued shift or a
kept jump or slide press, at most at the cap of the rail, and sets `GrindState.rail_id`.

**The ride.** Forward travel continues with the acceleration of the ground, at most at the lesser of the speed cap
of the movement and `speed_cap_mps` of the rail. The racer keeps the line and the height of the rail; the ground
is not asked, so a rail carries a racer over a gap. No jump and no slide starts on a rail: `JUMP` (W) and `SLIDE`
only fill their buffers, as on the ground.

### 20.4 The grind hop and the airborne priority of `JUMP_CONTEXT`

A `JUMP_CONTEXT` press of a racer that is on a rail at the start of the tick is the grind hop: the racer leaves the
rail upwards with the speed of a jump, from the height of the rail, in the air from this tick on
(`GRIND_HOPPED`; event `grind_ended` with the tag `hop`). The press is used once: it buffers no jump. A transfer
that was running goes on as a lane change in the air and pays nothing (`not_cleared`). A hop and a lane press in
one tick: the hop first, then the lane press is the lane change of the air.

The order of 01 "Inputs" ("valid grind hop (if grinding), valid pre-landing technique, valid trick window, then
card-based additional jump; only consume one action per press") is: the grind hop for a racer on a rail (the press
is not offered to the windows of a launch); else, with an open launch, the landing window, then the trick window
(section 16.4); else the jump of the movement. A snap on to a rail while a launch is open closes the launch as a
controlled landing that is not on its eligible surface: the trick is paid if its window took a press,
`perfect_landing` records `not_eligible`, and no landing penalty applies (`LaunchJudge` treats `GRIND_STARTED`
like `LANDED`).

### 20.5 A lane input and the rail transfer

A lane input on a rail changes nothing except at a marked transfer and inside its window. The window of a transfer
is a stretch of the rail that the racer leaves, tested on its position at the start of the tick of the press:

`at_s <= s < at_s + speed_cap_mps x window_seconds`

It holds its first position and not its end. It is stateless and equal at every tick rate; at the cap of the rail
it is `window_seconds` long in time, and longer for a slower racer (5.4 m with the plan values: 18 ticks at 18 m/s
and 27 at 12 m/s at 60 ticks per second, 36 and 54 at 120).

- **A press inside the window** towards the other rail starts the lane change of the movement to its lane
  (`TRANSFER_STARTED`, event `transfer_started`; never `LANE_CHANGE_STARTED`: a transfer is no lane change of the
  ground, so it makes no skid and no Powerstep record). The height runs linearly between the
  two rails. When the lane change completes, after `lane_change_ticks` ticks with the first move in the tick of
  the press, the racer is on the other rail (`GRIND_TRANSFERRED`; events `grind_ended` of the rail left and
  `grind_started` of the other, both with the tag `transfer`).
- **Every other lane press on a rail is dropped**, and none is queued: a press away from a transfer changes no
  byte of the state; a press towards a transfer of the rail outside its window changes no motion and writes one
  record `route_transition` / `outside_window`; a second press during a transfer is dropped.
- **The record of a missed press names its transfer in every tick**: the opportunity id, the key and the reward
  group of the transfer, also in the tick in which the racer reaches the designated end of its rail or is hit on
  it. The movement reports the missed transfer in `StepReport.missed_transfer_id`, which only the lane press
  writes and only this record reads; `StepReport.transfer_id` is the transfer that the racer started, completed
  or was in when a hop or a hit cut it short. (Until repair task `03-rail-grinding-fix1-1` both shared
  `transfer_id`: leaving the rail in the tick of the press overwrote it, and the record had the id, the key and
  the group -1. Review finding REV-03-rail-grinding-1; no state, FLOW or hash was affected.) A hit in the tick of
  a missed press is `hit` for the rail alone: the transfer did not start, so it gets no record `hit`.
- In one tick a racer either completes a transfer or reaches the end of its rail, never both.

### 20.6 Exits, payment and reasons

**Exits.** (1) *The designated end*: with `s >= end_s` after the move, and not in a transfer, the racer leaves the
rail in its lane (`GRIND_ENDED`; `grind_ended` with the tag `completed`): on to the ground where the rail ends on
the route surface, else into the air without vertical speed and with the coyote time of an edge. (2) *The hop*
(section 20.4). (3) *A transfer* (section 20.5). (4) *A hit* on a rail knocks the racer off before the stumble or
the crash of Phase 01 (`GRIND_LOST`; `grind_ended` with the tag `minor` or `major`); the course checks of section
20.9 keep solid proxies out of the clearance of a rail, so a valid course does not make it. (5) *A fall* is the
fall of Phase 01: a racer that left a rail and comes down where the course has no ground is placed at the anchor
(section 20.10).

**The rail grind** (key (race, racer, rail id, action 7); the group of the rail as a hazard group; base
`rail_grind_flow`, 10) is decided when the racer is safe after leaving the rail, never at the snap or at a press
(01: "Rewards are granted only after successful clearance/landing, not at button press"):

| How the racer left the rail | Decision |
|---|---|
| The designated end on to the ground; a completed transfer | Paid in that tick |
| The designated end above the surface; a hop | The exit is undecided (`GrindState.exit_rail_id`, `exit_kind`) until the racer lands without a hit or snaps on to a rail: paid then (a clean exit). A hit or a fall first: `hit` or `fell`, nothing |
| A hit on the rail | `hit`, nothing |
| The finish, on the rail or with an undecided exit | `finished`, nothing |

**The perfect route transition** (key (race, racer, id, action 8); base `route_transition_flow`, 20):

- *A rail transfer* pays when it completes. Its timing condition is the window of section 20.5, its clearance
  condition the arrival on the other rail unharmed. A press outside the window: `outside_window`. A hop during
  the transfer: `not_cleared`. A hit during it: `hit`. The finish during it: `finished`.
- *A technical connector* pays when the racer crossed its point in the air (`StepReport.airborne`), from a jump
  or a grind hop whose take-off tick lies in the last `seconds_to_ticks(transition_window_seconds)` ticks up to
  and including the tick of the crossing (`tick - GrindState.jump_tick < window`), and then lands, or snaps on to
  a rail, without a hit or a fall. The timing condition is the take-off inside the window, the clearance
  condition the unharmed landing beyond the connector; until that landing the transition is open
  (`GrindState.transition_id`). Crossed on the ground: `not_airborne`. From an earlier take-off:
  `outside_window`. A hit or a fall in the tick of the crossing or before the landing: `hit` or `fell`. A second
  technical connector crossed before the landing closes the first with `not_cleared`. The finish before the
  landing: `finished`.
- The connector and the transfer move the racer in every case; only the bonus depends on the condition (plan
  4.4: "a traversal outside the condition still moves the racer if it is physically possible, without the
  bonus").

**The economy is unchanged.** Both rewards go through `FlowEconomy.grant` with the group as a hazard group, so the
rules of sections 2 to 4 hold: the tier of the combo before the grant multiplies the base, a group pays at most
`group_cap_flow` (40) after the multiplier, two keys of one group pay the highest base once and step the combo
once, and at a full meter the grant enters the ledger and steps the combo without FLOW
(`meter_full_combo_only`). **A paid id is `duplicate` for ever**: its key is in the ledger, which a respawn does
not touch and which a snapshot holds, so a second grind of a paid rail, a second use of a paid transfer, a restore
and a replay pay nothing again. A grind that ended in a fall or a hit leaves its id unpaid, and a later clean grind
of that rail is its first payment: 01 pays once per rail id, not once per attempt, and no attempt list is kept
(TD-058 item 8).

**Every outcome has a record of the skill log** (section 10) with the outcome, the id, the base, the multiplier,
the FLOW paid, the meter and the combo after it, and the tick in which the grind, the transfer or the take-off
began:

| Outcome | Reasons |
|---|---|
| `rail_grind` | `granted`, `meter_full_combo_only`, `duplicate`, `ledger_full` or `invalid` (refused by the economy), `hit`, `fell`, `finished` |
| `route_transition` | `granted`, `meter_full_combo_only`, `duplicate`, `ledger_full` or `invalid`, `outside_window`, `not_airborne`, `not_cleared`, `hit`, `fell`, `finished` |

### 20.7 Events

`transfer_started`, `grind_ended` and `grind_started` (section 9), and one `perfect_action` with the tag
`rail_grind` or `route_transition` per accepted grant. A refused or unpaid outcome publishes no event: it is in the
skill log only. Since task `03-traversal-feedback` the callouts GRIND, RAIL TRANSFER and ROUTE TRANSITION answer the
`perfect_action` events (section 22.2); no cue answers them until task `03-traversal-audio-cues` (section 13).
Since that task (section 23) `grind_started` plays the grind start and the grind loop, the ends of a grind stop
the loop, and a `perfect_action` with the tag `route_transition` plays the rail transfer or the route transition
cue; the tag `rail_grind` plays none.

### 20.8 State and bytes

`GrindState` in `RacerState.grind`, written after the `LaunchState`: seven values of 8 bytes, 56 bytes, -1 for
"none".

| Field | Written by | Meaning |
|---|---|---|
| `rail_id` | The movement | The rail that the racer is on; set exactly while the mode is `GRINDING` |
| `transfer_id` | The movement | The transfer in progress |
| `entry_tick` | The judge | The race tick in which the grind began; kept while the exit is undecided |
| `exit_rail_id`, `exit_kind` | The judge | The rail that the racer left in the air, and how (1 the end, 2 a hop), until the exit is decided |
| `jump_tick` | The judge | The race tick of the last jump or hop |
| `transition_id` | The judge | The technical connector crossed in the air inside its window, until the landing |

So an undecided exit and an open transition are part of the canonical bytes and of the state hash, and a restore
or a replay decides each exactly once. `MotionState` gains the mode `GRINDING` (the mode is one byte: its layout
and the pins of the free run and of the run on a course are unchanged). `SNAPSHOT_VERSION` is 7 (section 8).
`GrindState.read_from` refuses a state that no step makes: a field below -1, a transfer without a rail, an exit
kind that does not exist, an exit kind without its rail or the reverse, a rail while the exit from another is
undecided, an entry tick without a rail or the reverse. `RaceSimulation.restore` also refuses a grind that does not
fit the race: a racer in the mode `GRINDING` without a rail or on a rail without the mode, a rail of another route
or that the course does not have, a transfer that does not leave the rail, an exit rail or a transition that the
course does not have, an entry tick or a take-off at or after the restored tick, and any grind at all on a course
without rails and technical connectors. A refused restore changes nothing.

### 20.9 Plan values and course checks

The pack gives no number, so these are plan values of TD-058 item 12, where each has its reason. They are exported
data of each rail, transfer and connector (export group "Plan values (TD-058), not pack values") and one constant;
`tests/data/test_rail_defaults.gd` compares every default with the table of TD-058 and checks each relation that a
reason names against the movement data and `FlowConfig`.

| Value | Plan value | Reason in short |
|---|---:|---|
| `GrindRail.entry_s_tolerance_m` | 2.0 m | A volume of 4 m: the take-offs of a baseline jump that snap fill at least the 0.30 s of the trick window of 01 at 18 m/s |
| `GrindRail.entry_lateral_tolerance_m` | 0.55 m | A quarter of the lane width of 2.2 m |
| `GrindRail.entry_height_tolerance_m` | 0.3 m | More than a tick of the fastest fall of a baseline jump at 60 ticks per second (0.167 m) |
| `GrindRail.min_entry_speed_mps` | 9.0 m/s | Three quarters of the base speed of 12 m/s: normal travel has it, a racer that starts again after a crash has not yet |
| `GrindRail.speed_cap_mps` | 18.0 m/s | The speed cap of 01 "Baseline movement" |
| `GrindRail.required_clearance_m` | 1.8 m | The standing height of the racer volume |
| `RailTransfer.window_seconds` | 0.3 s | The trick window of 01, the widest timed press of the pack |
| `RouteConnector.transition_window_seconds` | 0.3 s (18 / 36 ticks) | The same |
| `RaceCourse.RAIL_CLEARANCE_M` | 1.0 m | The distance along the route that a solid proxy keeps from a rail |

**Checks, each with a named reason.** `GrindRail.problems`, `RailTransfer.problems` and
`RouteConnector.transition_problems` check the data alone. `RaceCourse.problems` refuses: a rail on a route or in a
lane that the course does not have; a rail that does not end before the finish gate; a rail nearer than the
connector clearance of TD-057 to a connector end; two rails of one lane that overlap; a rail that crosses the ramp
of a launch; a transfer that does not join two rails in adjacent lanes of one route or whose window does not lie on
both; an opportunity id that stands twice in the one name space of the course; a reward group that is the group of
a launch; and a solid proxy in the required clearance of a rail (in the lane of the rail, nearer than
`RAIL_CLEARANCE_M` along the route, with a height range that meets the space from the rail up to
`required_clearance_m` above it: "a rail never forces a hit", I5). A gap is no solid proxy: a rail may cross one.
`RaceSetup.problems`, which knows the tick and the lane change, refuses a window of zero ticks (an entry volume or
a transfer window shorter than the movement of one tick at the cap; I3) and a transfer whose lane change, started
at the end of its window, ends beyond one of its rails (I7).

### 20.10 Gates, recovery and row C3

- **Gates.** The tracker counts a gate from the movement of the tick, whatever the mode: a gate crossed on a rail,
  in a hop or during a transfer counts like a gate crossed on foot, in order. A rail moves a racer only forward
  along its own route, so it skips no gate.
- **Recovery.** A racer that left a rail and falls is placed by the fall rule of Phase 01 on the route graph
  (TD-057 item 8): at the anchor of its route at or behind the place where it lost the ground, among the anchors
  of its stage, so never beyond its next gate; its stage and its paid ids are unchanged, and the crash rules of
  section 7 apply once.
- **No re-opened id.** Section 20.6: the ledger. A hop off and on to a rail, a respawn, a restore and a replay pay
  no id twice.

### 20.11 Tests and the fixture course

01: "Begin with two rails and one transition in greybox". The fixture course of `tests/race/rail_kit.gd` (an open
course of five lanes, checkpoints at 60 m and 120 m, finish at 180 m) holds:

| Item | Data |
|---|---|
| Rail A, 701 | Lane 1, 30 m to 80 m, 0.8 m above the surface, entry volume 30 m to 34 m; the gate at 60 m lies on it |
| Rail B, 702 | Lane 2, 40 m to 100 m, 0.8 m; it crosses a gap in its lane at 92 m (89.5 m to 94.5 m), whose anchor is at 86 m in lane 3 |
| Transfer 711 | From A to B; its window opens at 50 m (50 m to 55.4 m) |
| Rail C, 703 | Lane 0, 150 m to 170 m, on the surface (a route entry; it ends on the ground) |
| Technical connector 721 | The fork at 110 m from lanes 3 and 4 on to a branch of 32 m with two lanes, a gate, a gap with its anchor, and a merge at 142 m |
| A marked launch 501 / 502 | For the priority of `JUMP_CONTEXT` only |

Every suite runs at 60 and at 120 ticks per second and at 12 and 18 m/s:

| Statement | Suite and test |
|---|---|
| The entry rule at every exact boundary and 1e-9 outside it (s, lateral, height, speed); the window of a transfer holds its first position and not its end; a rail of a branch lies on a lane of its own route and takes a racer of that route only | `tests/movement/test_rail_field.gd` (5 tests) |
| Through the race: a snap just inside each tolerance and none just outside (s at both ends of the volume, lateral, height from above and from below, the minimum entry speed); a jump from the ground comes down on rail A; a lane change snaps on to rail C in its last quarter; no snap while rising, sliding, stumbling, below the surface or moving away | `tests/race/test_rail_entry.gd` (9 tests) |
| A lane input outside a transfer changes no byte; a transfer starts only inside its window (the first and the last position, and 1e-9 outside each) and ends on the adjacent rail; a second press is dropped | `tests/race/test_rail_grinding.gd`: `test_a_lane_input_on_a_rail_outside_a_transfer_changes_nothing`, `test_a_transfer_starts_only_inside_its_window`, `test_a_transfer_ends_on_the_adjacent_rail_and_a_second_press_is_dropped` |
| A press that misses the window of the transfer is one record with the id, the key and the group of the transfer, also in the tick of the rail end (1.5, 1.0 and 0.5 ticks of travel before it) and in the tick of a hit on the rail (minor and major); a press away from the transfer is no record; the state is that of a racer that pressed nothing (repair task `03-rail-grinding-fix1-1`) | `test_a_missed_transfer_press_in_the_tick_of_the_rail_end_names_the_transfer` (through the race), `test_a_missed_transfer_press_in_the_tick_of_a_hit_on_the_rail_names_the_transfer` (the movement and the judge without a race: no course may have that hit) |
| The hop leaves the rail in the air; one press is one action in the order hop, landing window, trick window | `test_the_grind_hop_leaves_the_rail_in_the_air_and_its_landing_is_a_clean_exit`, `test_one_press_is_one_action_in_the_order_hop_then_landing_then_trick_window` |
| The three exits; the anchor of a fall; gates on a rail and in a hop; the whole line over both rails to the finish; the cap | `test_the_end_on_the_ground_pays_at_once_and_the_end_above_it_at_the_landing`, `test_a_fall_after_a_hop_recovers_at_the_anchor_behind_it_and_pays_nothing`, `test_a_hit_after_the_end_of_a_rail_pays_nothing`, `test_a_gate_crossed_on_a_rail_or_in_a_hop_counts`, `test_the_line_over_both_rails_counts_every_gate_in_order_to_the_finish`, `test_forward_travel_on_a_rail_is_at_most_its_cap` |
| 10 once per rail; nothing after a fall; 20 for a transfer and for a technical connector inside its window and nothing outside it; a hop during a transfer pays the rail at its landing and not the transfer (`not_cleared`), which a later completed transfer then earns; the combo, the cap of a group, a shared group and the full meter; the finish; a paid id after a respawn and a restore | `tests/race/test_rail_rewards.gd` (10 tests) |
| The 56 bytes; the refusals of `read_from` and of `restore`; version 6 refused; a course without rails takes no grind; a replay and a restore inside a grind, a transfer and a hop go on alike and pay once | `tests/race/test_rail_snapshots.gd` (6 tests) |
| Every named problem of a rail, a transfer, a technical connector, the course and the set-up | `tests/race/test_rail_validation.gd` (5 tests) |
| Every plan value against the table of TD-058; the judge pays the pack values 10 and 20 | `tests/data/test_rail_defaults.gd` (6 tests); `tests/data/test_flow_defaults.gd` (the two rows of section 12) |

**The windows in ticks** (`tests/race/rail_windows_tool.gd`, evidence `RAIL_WINDOWS.md`; every number from a race,
each bound tried 1e-9 m to each side, 12 rows, all hold):

| Window | 60 ticks/s, 12 m/s | 60, 18 m/s | 120, 12 m/s | 120, 18 m/s |
|---|---:|---:|---:|---:|
| Take-off ticks of a jump that snaps on to rail A (least favourable phase) | 25 | 18 | 51 | 37 |
| Press ticks that start the transfer 711, each completed and paid | 27 | 18 | 54 | 36 |
| Take-off ticks before the crossing of connector 721 that are paid | 18 | 18 | 36 | 36 |
| The 0.30 s of 01 in ticks | 18 | 18 | 36 | 36 |

A take-off or a press one tick outside each window snaps, transfers or pays nothing.

**The regression anchor** (plan section 3 item 4). The finish ticks and fractions of the 14 Phase 01 scripts and of
the two Phase 02 scripts and the pins of `MotionState` are unchanged. Because every racer state now holds the 56
bytes, every race hash changed and was re-pinned by `docs/TESTING_GUIDE.md` section 9.3, which lists each old and
new value.

### 20.12 Limits

- No rail, transfer or technical connector is authored on a course that is played; they come with the templates
  of task `03-segment-templates`, and task `03-traversal-validation` repeats row C3 there.
- Three paths of the rules are written and not driven through a race (KI-075). A hit on a rail (`GRIND_LOST`, the
  record `hit`) and the finish of a racer that is still on a rail or in a transfer (`finished`): the course checks
  refuse every course that could make either (a solid proxy in the clearance of a rail; a rail that does not end
  before the finish gate). And `not_cleared` for a second technical connector crossed before the landing beyond
  the first: the fixture course has one technical connector. Since repair task `03-rail-grinding-fix1-1` one test
  drives the first of them without a race: it steps the movement and the judge against a blocker across rail A
  (a minor and a major hit; the bits, the report, the record `rail_grind` / `hit`, the change `grind_ended` with
  the tag `minor` or `major`, the racer off its rail). What a race does with that tick (the event, the crash rule
  of section 7, the ticks after it) and a hit during a transfer (`route_transition` / `hit`) stay undriven, and so
  do the other two paths.
- No race rides a rail on a branch: the three rails of the fixture course lie on its main route. A rail on a
  branch is proven for `RailField` alone (KI-075).
- A rail is not drawn, has no callout and no cue (section 13). A Powerstep on a tagged route transition is not
  built (KI-075). _Since tasks `03-route-visuals-camera` and `03-traversal-feedback`:_ a rail is drawn as greybox
  (TD-063) and has its callouts, the lean and the grind sparks (section 22); the cue is still missing. _Since task
  `03-traversal-audio-cues`:_ a grind has its start cue and its loop, a transfer and a transition their cues
  (section 23); what a person hears is unverified (KI-007).
- The plan values are untested by a person: whether an entry, a transfer or a transition feels fair is unverified
  (KI-007).

## 21. Slipstream: the draft as passive FLOW (task `03-slipstream`; TD-059)

01 "Slipstream / overtaking": "Following a rival on the same compatible route within an initial 2–8 m forward gap
and lateral tolerance of roughly 0.8 m earns 3 FLOW/s after 0.5 s continuous draft. No reward through walls, around
incompatible branch levels or behind non-racers. Cap draft accrual to 12 FLOW per continuous encounter, require
meaningful separation before renewal (e.g. 2 s outside eligible range); no stationary looping." And 01 "FLOW
economy": "Passive pickup/draft does not increase combo." 01 "Acceptance tests": "Slipstream does not award through
wall/other branch; accrual/cooldown caps hold." The plan (`docs/plans/PHASE_03.md` section 4.4) fixes these numbers
as starting data, asks for the decision "from the states of all racers after the movement of the tick, independent
of slot order", with no speed change, and names the guards D1 to D6 (section 21.8). The decision is TD-059; the
classes are `docs/ARCHITECTURE.md` section 4.28.

A draft is FLOW and nothing else: it changes no speed, no position and no input of either racer. The rival that is
drafted gets nothing and loses nothing.

### 21.1 Place in the tick

`RaceSimulation.step` runs one pass over the racers **after the loop of the racers** (steps a to h of section 1 for
every racer) **and before the ranking**, in a racing tick of a race with more than one racer
(`RaceSimulation._judge_drafts`). Nothing of it runs in the countdown, after the race has ended, or in a race of one
racer, which builds no `SlipstreamJudge` at all.

| Step | What happens | Code |
|---|---|---|
| In the loop | The motion of every racer that still races after its tick is listed as a source | `RaceSimulation.step` |
| 1 | A racer that has finished, in this tick or earlier, and has something open ends it (section 21.5, `finished`) and is idle from then on | `SlipstreamJudge.finish` |
| 2 | For a racer that still races: the verdict of the tick (section 21.2) from its motion and the sources, all as they are after the movement of the tick, with the boxes of the proxies at the race time of the end of the tick | `SlipstreamJudge.verdict_among` |
| 3 | The verdict moves the draft and its encounter one tick on (section 21.3) and pays the points that are due (section 21.4) | `SlipstreamJudge.advance` |
| 4 | The changes of the racer become events in the lists of their types, each behind the last event of a racer that is not later in the order of the racers | `RaceSimulation._add_draft_events` |

**Why after the loop** (guard D5). Inside the loop a racer with a lower slot would be compared with a rival that
has not moved yet in this tick, and one with a higher slot with a rival that has: the gap, and with it the FLOW,
would depend on the slots. After the loop every racer is compared with every other at the same time, the end of the
tick. The verdict of a racer reads motions only, and `advance` writes only the `DraftState` and the FLOW of that
racer, so the order of the pass changes no result either.

**Cost.** The race asks the judge only for a racer with a source inside the forward gap, by the first comparison of
`verdict_among` on a packed list of positions: for every other racer the verdict is `NONE` without a call. A racer
with that verdict, the last verdict `NONE` and no open encounter is skipped. A race of one racer pays one null check
per tick.

### 21.2 Who drafts: the range, the route, the level and the wall

A racer A that still races drafts in a tick if one rival B that still races passes four tests, in this order
(`SlipstreamJudge.verdict_among`):

| Test | Condition (track-local coordinates of `MotionState` after the tick) | Tunable | If it fails |
|---|---|---|---|
| The range | `B.s − A.s` is from 2 m to 8 m and `abs(B.lateral − A.lateral)` is at most 0.8 m; every bound belongs to the range | `draft_min_gap_m`, `draft_max_gap_m`, `draft_lateral_tolerance_m` | B is nothing to A: verdict `NONE` |
| The route | Both have one `route_id` ("the same compatible route") | – | `OTHER_ROUTE` |
| The level | `abs(B.height − A.height)` is at most 1.8 m ("incompatible branch levels") | `draft_level_tolerance_m` (plan value, section 21.7) | `OTHER_LEVEL` |
| No wall | No solid proxy of that route stands between the two ("No reward through walls") | – | `WALL` |

- **The verdict of a tick** (`DraftState.Verdict`) is `IN_RANGE` if one rival passes all four. Else it is the test
  that the rival which came furthest failed, so a rival behind a wall outranks one on another level, and that one a
  rival on another route. Else `NONE`. The order of the rivals in the list changes nothing.
- **Track-local, so the route test matters.** Two racers on different routes can have the same `s` and `lateral` by
  the numbers and be far apart on the course (a branch has its own origin). The route test is what keeps such a pair
  from drafting (guard D3).
- **The level.** Heights are metres above the surface of the route. 1.8 m is the standing height of the racer
  volume: two racers are on one level while their volumes overlap in height. A baseline jump (apex 1.5 m) keeps a
  draft; a racer that flies from a launch or drops from a branch above that does not.
- **The wall.** A solid proxy is a proxy that is no gap: a blocker, a low barricade or an overhead sign. It stands
  between the two if the straight line from A to B in plan view (along and across the route) meets the open interior
  of its box, where the box is at the end of the tick (a scheduled blocker is looked at where it then is). A line
  along a face of the box, or one that ends on a face, does not meet it. **The height of the box is not looked at**:
  a low barricade and an overhead sign between the two end the draft as a blocker does. The plan says "a solid proxy
  between them" and names no height; KI-076 lists it for tuning.
- **Only a racer is a source** ("behind non-racers"). A hazard, moving or not, is never asked: a racer 2 to 8 m
  behind a blocker with no rival in range has the verdict `NONE` and no record.
- **A finished racer** is neither a source nor a drafter, from the tick in which it finishes.
- **No condition on speed or recovery.** 01 and the plan name none. A racer that stands in a recovery 2 to 8 m
  behind a rival drafts like any other (seen in `tests/race/test_route_connectors.gd`). "No stationary looping" is
  met by the cap and the renewal of section 21.3, which bind whatever the speeds are (KI-076 lists it for the
  playtest).

### 21.3 The delay, the accrual, the cap and the renewal

Times are converted once for the tick rate of the race (nearest tick, at least one): the delay
`D = seconds_to_ticks(draft_delay_seconds)` is 30 ticks at 60 ticks per second and 60 at 120; the renewal time
`R = seconds_to_ticks(draft_renewal_seconds)` is 120 and 240. T is the tick rate. The state is the `DraftState` of
the racer (section 21.6).

**A tick with the verdict `IN_RANGE`:**

1. `outside_ticks` returns to 0 and `draft_ticks`, the ticks in range without a break, grows by one.
2. While `draft_ticks` is below D nothing else happens: "after 0.5 s continuous draft".
3. In the tick in which `draft_ticks` reaches D **the draft starts** (`draft_started`). It earns from the next tick
   on. If the open encounter already holds its cap, the draft does not start: one record `draft` / `capped`, no
   event.
4. In every later tick of an encounter below its cap, `accrual` grows by `draft_flow_per_second` (3). Whenever it
   reaches T, T is taken from it and **one point is due**: `encounter_flow` and `points_total` grow by one and the
   point is granted (section 21.4).
5. When `encounter_flow` reaches `draft_encounter_cap_flow` (12) **the draft ends** (`draft_ended`, `capped`),
   `accrual` returns to 0, and the encounter earns nothing more, however long the racer stays in range.

The accrual is an integer in units of one point divided by the tick rate, so 3 FLOW per second is exact at every
rate and the two rates agree to the tick of real time:

| | 60 ticks/s | 120 ticks/s | Race time in the draft |
|---|---:|---:|---:|
| The draft starts (draft tick D) | 30 | 60 | 0.5 s |
| The first point | 50 | 100 | 0.5 s + 1/3 s |
| A point every | 20 ticks | 40 ticks | 1/3 s |
| The twelfth point, the cap | 270 | 540 | 4.5 s |

**A tick with any other verdict:**

1. A draft that had started and is not capped ends, with the reason of the verdict (`draft_ended`: `out_of_range`,
   `other_route`, `other_level` or `wall`). `draft_ticks` and `accrual` return to 0: the part of a point that was
   earned is lost, and the next draft waits the whole delay again.
2. While the encounter holds a point, `outside_ticks` grows by one. **When it reaches R the encounter closes**
   (`encounter_flow` 0): only then does a later draft open a new encounter with its own 12 FLOW.

**An encounter** is therefore everything that a racer earns from drafting until it has been outside the eligible
range for 2 s without a break. A draft that comes back earlier goes on in the old encounter: it waits the delay
again and earns only what the cap has left, nothing if the encounter is at its cap. An encounter belongs to the
racer, not to a pair: leaving one rival for another inside 2 s opens no new one. "Outside the eligible range" is
every verdict other than `IN_RANGE`: a rival behind a wall or on another route separates like a rival far away.

### 21.4 The passive path: payment and the full meter

A point is one grant of 1 FLOW through `FlowEconomy.grant(flow, SkillEvent.passive(key, 1))`, the passive path that
the economy had (sections 2 and 3). Its key is `(race, slot, n, 9)`: n is the number of the point in the race of the
racer (`DraftState.points_total`, from 1), 9 is `SlipstreamJudge.ACTION_CODE` (1 to 8 are taken, section 20.6).

| Rule | How it holds |
|---|---|
| No combo step, no refresh of the grace (01: "Passive pickup/draft does not increase combo") | A passive grant never touches the combo or its grace (section 2). A combo that runs while its racer drafts expires in the tick in which it would have expired without the draft |
| Nothing at a full meter (01: "No reward when meter full except combo progress within actual opportunities") | The grant is clipped at `meter_max_flow`: a point at a full meter pays 0, with the reason `meter_full`. A draft is no opportunity and steps no combo, so it gives nothing at all |
| A point that a full meter cut off is lost | It counts in the encounter (`encounter_flow`) like a paid one, as the credit of a hazard group does (section 3): spending the meter later brings nothing back |
| No point twice | The key is in the ledger (section 4). A second grant with it is refused with `duplicate`; `points_total` is in the canonical bytes, so a restore and a replay number the points alike (section 21.6) |
| No multiplier, no group | The base is 1, the multiplier 1, the group `NO_GROUP`: the cap of an encounter is the only cap, and it is a cap of the draft, not of a reward group |

The grant is made in the pass after the loop, so a draft point of a tick is decided after every skill grant of that
tick, of every racer.

### 21.5 Events, records and reasons

Events (section 9; the racer that drafts is the actor; `magnitude` is the FLOW of the open encounter):

| Event | When | Tags |
|---|---|---|
| `draft_started` | The tick in which a draft has lasted the delay and its encounter is below the cap | `started` |
| `flow_granted` | Each point: `magnitude` 1, or 0 at a full meter | The reason (`paid` or `meter_full`), then `draft` (`SlipstreamJudge.TAG_DRAFT`) |
| `draft_ended` | A draft that had started ends | `capped`, `out_of_range`, `other_route`, `other_level`, `wall` or `finished` |

A draft that never lasted the delay publishes no event. Every `draft_started` is followed by exactly one
`draft_ended`, unless the race ends first.

Records of the skill log (section 10; outcome `draft`, `SkillLog.OUTCOME_DRAFT`; each holds the tick, the slot, and
the meter and the combo after it):

| Reason | Written when |
|---|---|
| `started` | With `draft_started` |
| `capped` | With `draft_ended` at the cap; and for a draft that comes back to an encounter at its cap, in the tick in which it would have started (no event: nothing started) |
| `out_of_range` | With `draft_ended`, when no rival is inside the gap and the lateral tolerance any more |
| `other_route`, `other_level`, `wall` | With `draft_ended` for that cause; and once whenever the verdict changes to it without a started draft: a rival inside the gap and the lateral tolerance that pays nothing is always explained |
| `finished` | With `draft_ended` at the finish of the racer |

Each point also writes the record of its grant: `granted` with `paid` or `meter_full`, or `refused` with `duplicate`
or `ledger_full`. A racer with no rival inside the gap and the lateral tolerance writes nothing.

**`finished` is not reached in play with the data values.** A rival that is drafted is 2 m or more ahead on the
same route, so it crosses the finish gate first; a finished rival is no source, and the draft of the racer behind
ends `out_of_range` in that tick. A smaller `draft_min_gap_m` or a restored state reaches the reason, and the test
of section 21.8 uses a restored state.

### 21.6 State and bytes

`DraftState` in `RacerState.draft`: five values of 8 bytes and one byte, 41 bytes.

| Field | Meaning |
|---|---|
| `draft_ticks` | Racing ticks in a row in the eligible range, the last one included; above 0 exactly while the verdict is `IN_RANGE` |
| `accrual` | The part of the next point that the draft has earned, in units of one point divided by the tick rate: 0 to T − 1 |
| `encounter_flow` | The points of the open encounter, 0 to the cap; a point that a full meter cut off counts |
| `outside_ticks` | Racing ticks in a row outside the range since the encounter earned its last point; counted only while the encounter holds a point |
| `points_total` | The draft points decided for the racer in this race: the number of the last one |
| `verdict` | What the last racing tick decided (`NONE` 0, `IN_RANGE` 1, `OTHER_ROUTE` 2, `OTHER_LEVEL` 3, `WALL` 4): one byte |

- **Where it is written.** Not by `RacerState.write_to`: `RaceState.write_to` appends the `DraftState` of each
  racer, in the order of the racers, **after the ranking, and only for a race with more than one racer**
  (`RaceState.writes_drafts`). A racer is still 451 bytes. A snapshot of two racers is 1,053 bytes (plus 16 per paid
  key) and of four 2,053.
- **Two versions.** `RaceSimulation.SNAPSHOT_VERSION` is 8, the version of a race with rivals. A race of one racer,
  which has no rival and can hold no encounter, writes and takes `SOLO_SNAPSHOT_VERSION`, 7, and exactly the 512
  bytes that it had (`RaceSimulation.snapshot_version_of`). The task asks for "the encounter state in the canonical
  bytes, with the snapshot version raised" and for "solo races keep their hashes", and the state hash covers the
  version: this is the one layout in which both hold. Each kind refuses the version of the other and the versions 1
  to 6, with `ERR_INVALID_DATA` and no change. The next change of the layout of every race raises one common
  version again (TD-059 item 7).
- **In the hash.** The slipstream of every racer of a race with rivals is part of `state_hash()`: the delay served,
  the part of a point, the encounter and the time outside are a history that positions do not hold.
- **Reading.** `DraftState.read_from` refuses bytes that end early and what no step makes: a negative value, a
  verdict that does not exist, more points in the encounter than in the race, a draft without the verdict
  `IN_RANGE` or that verdict without a draft, ticks outside without an encounter or during a draft, and a part of a
  point without a draft. `RaceSimulation.restore` also refuses what the rule cannot reach in this race
  (`SlipstreamJudge.belongs`): an encounter above the cap, the renewal time or more outside, a whole point of
  accrual, accrual before the delay has passed or at the cap, more ticks of draft or outside than the race has
  raced, and anything open for a racer that has finished. A refused restore changes nothing.
- **Restore and replay** (guard D6). A restore inside an encounter continues it to the bit, in the same race and in
  another race of the same set-up, and a replay from an earlier snapshot meets the same bytes and the same events
  in every tick: no point is paid twice and none is lost. The skill log is outside the state: a restore discards
  its records of the restored tick and later, and the replay writes them again (section 10).

### 21.7 Tunables

Eight values of `FlowConfig` (section 12; `resources/flow/flow_config.tres`; `tests/data/test_flow_defaults.gd`).
Seven are pack values of 01 in the export group "Pack values (01 Slipstream / overtaking)": `draft_min_gap_m` 2.0,
`draft_max_gap_m` 8.0, `draft_lateral_tolerance_m` 0.8, `draft_flow_per_second` 3, `draft_delay_seconds` 0.5,
`draft_encounter_cap_flow` 12, `draft_renewal_seconds` 2.0. One is a plan value of TD-059, which the pack does not
give: `draft_level_tolerance_m` 1.8, the standing height of the racer volume. `FlowConfig.problems()` reports a gap
that is not positive or whose upper bound lies below the lower, a negative tolerance, a negative rate or cap, and a
delay or a renewal time that is not positive; `RaceSetup.problems()` then refuses the race. A rate or a cap of 0
is valid data and pays nothing. 01: "Draft is a baseline mechanic; cards may enhance it within caps": a card of
Phase 06 changes these values, not the rule.

### 21.8 The guards D1 to D6 and their tests

Every test is a scripted race of rivals at 60 and at 120 ticks per second unless the row says otherwise. The racers
are placed by a restored state on the open course of `tests/flow/flow_kit.gd` (`tests/flow/draft_kit.gd`), between
256 m and 512 m, where two racers at one speed keep their gap to the bit: the race tests stand on the bounds
themselves. The expected numbers are those of 01, written out in the kit; no test asks `FlowConfig` or the judge
what it should expect.

| Guard (plan section 4.4) | What is shown | Suite and test |
|---|---|---|
| D1 accrual and cap | A racer 2.0 m behind and 0.8 m beside its rival, both to the bit for the whole run: no event and no FLOW in the first 30 / 60 ticks; `draft_started` in tick 30 / 60; the twelve points in ticks 50, 70, … 270 / 100, 140, … 540; `draft_ended` `capped` 12; no thirteenth point in the third of a second after it; the meter 12; the rival ahead earns nothing; the records; the keys numbered 1 to 12; each point a passive grant of 1 without a group | `tests/flow/test_slipstream_rules.gd`: `test_d1_a_draft_pays_nothing_for_half_a_second_then_three_per_second_and_twelve` |
| D1 both sides of each bound | The judge alone: a gap of 2 and of 8 m, a lateral offset of 0.8 m to each side and a height of 1.8 m up and down are in range, and the next double beyond each is not (2 − 2^-52, 8 + 2^-49, 0.8 + 2^-53, 1.8 + 2^-52); a gap of 0 and a rival behind are nothing. Through a race: gaps of 8 m and of 2 m and offsets of 0.8 m pay their first point on time, and 2^-30 m beyond each bound (a nanometre) no point, no event and no record | `test_each_bound_of_the_range_belongs_to_it_and_the_next_number_does_not`, `test_d1_both_sides_of_each_bound_decide_a_race` (and the test above for 2.0 m and +0.8 m) |
| D2 renewal | From an encounter at its cap: R − 1 ticks outside the range, then a draft: no point, no `draft_started`, the record `draft` / `capped` in the tick in which it would have started. R ticks outside: nothing is open, and the next draft starts a new encounter whose first point is the thirteenth of the race, with the next key | `tests/flow/test_slipstream_guards.gd`: `test_d2_an_encounter_is_renewed_after_two_seconds_outside_the_range_and_no_tick_earlier` |
| D2 the loop of the leaders | Two racers 5 m apart swap the lead in stints of 5 s, 1.5 s, 5 s and 2.5 s: the stints pay the racer behind 12, 3, 0 and 6 FLOW (the third is the first encounter again, 1.5 s was no separation); no encounter ever holds more than 12; the leader of a stint earns nothing. One round of the loop (14 s, every kind of stint once), at 60 ticks per second: 12 and 9 FLOW, 1 and 2 drafts started, 2 ended (1 at the cap, 1 by the swap after 1.5 s; the last draft of the round is still open). The loop of 60 s, at both rates: 58 and 36 FLOW in the minute, 5 and 8 drafts started, 12 ended (4 at the cap, 8 by the swap) | `test_d2_leaders_who_swap_for_one_round_earn_twelve_per_separated_encounter_at_60` in the default run; `test_d2_leaders_who_swap_for_a_minute_earn_twelve_per_separated_encounter_at_60` and `..._at_120` in the long run (3,600 and 7,200 ticks of a pair, a whole race in length; rule 5 of `docs/TESTING_GUIDE.md` section 5) |
| D3 routes | On the route fixture a racer on the main route and a rival on the branch, 5 m apart by `s` and at one lateral offset by the numbers: no point, no event, the verdict `OTHER_ROUTE`, one record `draft` / `other_route`. The same numbers on one route pay | `test_d3_a_rival_on_another_route_at_the_same_track_local_place_gives_nothing` |
| D3 levels | A rival 5 m ahead in the lane of the racer and far above it in the air: no point, `OTHER_LEVEL`, one record. The same two on the ground pay | `test_d3_a_rival_on_another_level_gives_nothing` |
| D3 walls and hazards | Two racers who walk on either side of a full blocker: no point, `WALL`, one record; one lane beside the blocker they pay. A racer 2 to 8 m behind the blocker with its rival 50 m ahead: nothing, no record. The judge alone, 19 cases: a blocker, a low barricade and an overhead sign are walls, a gap is none; a proxy of another route is none; a line along a face, at a face, into the box, across a corner and past it; a scheduled blocker before and after it moves | `test_d3_a_solid_proxy_between_the_two_and_a_hazard_ahead_give_nothing`, `test_a_wall_is_a_solid_proxy_of_the_route_that_the_line_between_the_two_meets` |
| D4 passive | A racer with a combo of 2 and 1.5 s of grace drafts while a twin of it runs with its rival 50 m ahead: combo, grace, position and speed are equal in every tick, the combo expires in the same tick, the draft paid 4 FLOW. A meter of 100: three points decided, 0 FLOW, the reason `meter_full`, no combo; a meter of 98 takes 2 and loses the next 2, which count in the encounter | `test_slipstream_rules.gd`: `test_d4_a_draft_changes_neither_the_combo_nor_its_grace_nor_the_speed`, `test_d4_a_full_meter_gets_nothing` |
| D5 order independence | A leader, a chaser that closes in to 8 m between two ticks, and a third 4 m behind the chaser, in each of the six assignments of the three roles to the slots 0, 1 and 2: every role gets the same events in the same ticks and the same meter | `test_d5_every_assignment_of_the_roles_to_the_slots_gives_each_role_the_same_flow` |
| The order of the events | Two racers who draft one leader start in one tick, in the order of the slots; the tick of their first points, with a queued grant of the leader, publishes the three `flow_granted` in the order of the slots with rising ids | `test_two_drafts_and_a_grant_of_one_tick_are_published_in_the_order_of_the_slots` |
| D6 restore and replay | A snapshot inside an encounter (one point paid, a part of the second earned). The race restored to it, another race that takes it, and a replay from the start give the same events and the same bytes in every tick: three points, three keys, not five. A slipstream rolled back alone with the FLOW kept decides two points again: both refused `duplicate`, nothing paid | `tests/flow/test_slipstream_snapshots.gd`: `test_d6_a_restore_and_a_replay_inside_an_encounter_pay_nothing_twice` |
| D6 a solo race is unchanged; the bytes | 41 bytes, the round trip and 13 refusals of `read_from`; a race of two starts with 8 and is 1,053 bytes, 1,069 with one paid key, and ends with the two `DraftState`s; the labels 1, 6, 7 and 9, the layout of version 7 and bytes that end early are refused; **a race of one racer starts with 7, is 512 bytes and is the version and the state, no more**; it refuses the labels 6 and 8. 16 states at the bounds of `belongs` per rate | `test_a_draft_state_is_41_bytes_round_trips_and_refuses_what_no_step_reaches`, `test_a_race_with_rivals_has_version_8_and_a_race_of_one_racer_keeps_version_7`, `test_restore_refuses_a_slipstream_that_the_rule_cannot_reach_in_the_race` |
| The finish | The rival finishes first: the draft ends `out_of_range` in that tick, no point behind a finished rival, finished racers are idle, and a finished racer with an open encounter is refused; from a restored state, a draft that runs at the finish of its racer ends `finished` with one record | `test_a_draft_ends_when_its_rival_finishes_and_a_finished_racer_holds_no_slipstream` |
| The tunables | The seven pack values against the sentences of 01, the plan value against TD-059, the data file, and every value that cannot run a race | `tests/data/test_flow_defaults.gd` |

**The regression anchor** (plan section 3 item 4) **and the solo races.** No pin of a race of one racer changed: the
28 hashes and the finishes of the 14 Phase 01 scripts (`tests/race/test_recorded_scripts.gd`), the skilled and the
safe script (`tests/flow/test_skilled_vs_safe.gd`), the recovery with FLOW (`tests/flow/test_recovery_with_flow.gd`),
the scripted rendered runs and the pins of `MotionState` pass unchanged. The pins of races with rivals changed with
the version and the 41 bytes per racer and were re-pinned by `docs/TESTING_GUIDE.md` section 9.3, which lists each
old and new value: the four hashes of the four-racer race of `tests/race/test_race_determinism.gd` (its end ticks
did not change), the size and the version in `tests/flow/test_flow_state.gd`, the version in
`tests/race/test_route_snapshots.gd`, and the 28 types of `tests/race/test_race_events.gd`.

### 21.9 Limits

- **Nothing shows a draft yet.** No indicator, no callout and no cue: the indicator belongs to task
  `03-traversal-feedback` and the cue to task `03-traversal-audio-cues`, which read `RacerState.draft` and the two
  events. A `flow_granted` with the tag `draft` moves the FLOW panel like any grant (KI-076). _Since task
  `03-traversal-feedback`:_ the DRAFT plate of the HUD shows while a draft of the local racer accrues, and the F5
  read-out prints the draft (section 22.4); a draft point still has no callout of its own and no cue. _Since task
  `03-traversal-audio-cues`:_ a quiet cue plays at the confirmed `draft_started` of the local racer (section 23);
  a draft point and `draft_ended` play none.
- **The playable race has no rival.** The race of the application has one racer until the AI of Phase 04 and the
  players of Phase 05, so a person cannot draft in it yet. Races with recorded rivals (the capture fixtures, the
  stress corridor) run the rule.
- **Feel is unverified** (KI-007, KI-076): whether 2 to 8 m and 0.8 m read as "behind a rival" at 12 to 18 m/s,
  whether 3 FLOW per second is worth the risk of a blocked view, and whether a racer in a recovery should draft.
- **The wall ignores height.** A low barricade that both racers jump, and an overhead sign that both slide under,
  pause the draft while they are between the two (section 21.2). At 12 m/s a proxy of 1 m is between two racers
  5 m apart for about half a second, which costs the delay again. KI-076 lists it for tuning.
- **The level is a height above the route surface.** Two routes at different elevations are told apart by the
  route test, not by the level; the level tells a racer in the air from one on the ground of the same route.
- **`finished` is reached by no race with the data values** (section 21.5); it is driven from a restored state.
- **The loop of the leaders swaps by a restore.** No scripted input makes two racers trade the lead every few
  seconds on the open course, so the test exchanges their positions through a restored state. The rule sees the
  same motions either way.

## 22. Traversal feedback (task `03-traversal-feedback`; TD-064)

01 "Rail grinding and parkour": "visual lean and sparks"; 01 "HUD and audiovisual feedback": the GRIND callout; 01
"Slipstream / overtaking": "Rival obscuring track increases risk, not hard UI obstruction"; 08 section 5: "Event
callouts near edge or flow panel", "UI state is real: placement, route progress ...". Everything here is presentation,
as section 19: it reads copies of state and confirmed events, writes no simulation state (R6) and decides no reward;
no rule, byte or hash changed. Shapes, colours and sizes are TEMPORARY (final HUD and effects: Phase 09; the rig:
Phase 07). The outputs are in `development/autonomy/evidence/03-traversal-feedback/` (`COMMANDS.md`, `CAPTURES.md`).

### 22.1 Where the code is

| Part | Where | Reads |
|---|---|---|
| Rail callouts | `scripts/ui/hud_callout_model.gd` (`Kind.GRIND`, `RAIL_TRANSFER`, `ROUTE_TRANSITION`; `set_transfer_ids`, `transfer_ids_of`), `hud_callout_row.gd`; theme styles `callout_grind`, `callout_transfer`, `callout_route` | Confirmed `perfect_action` with the tag `rail_grind` or `route_transition`; `RaceCourse.rail_transfers` |
| Rail lean | `scripts/racers/racer_lean.gd` (`RacerLean`), used by `racer_visual.gd` | `MotionState` of the two drawn ticks, `GrindState` |
| Grind sparks | `scripts/racers/racer_effects_model.gd` (pool `grind_sparks`), `racer_effects.gd` (layout `MERGED`), `racer_effects_config.gd` (group "Grind sparks") | The motion mode of the shown racer |
| Draft indicator | `scripts/ui/hud_draft_indicator.gd` (`HudDraftIndicator`), placed by `race_hud.gd`; theme style `draft_mark`, text `HUD_DRAFT` | Confirmed `draft_started` and `draft_ended` of the local racer |
| Progress | `scripts/ui/hud_format.gd` (`mapped_share`), `hud_view_model.gd` | `RacerState.mapped_progress` |
| Read-out | `scripts/debug/skill_readout.gd` (`grind_line`, `draft_line`) | `GrindState`, `DraftState`, the FLOW and simulation tunables |
| Three multimeshes | `scripts/racers/racer_effects.gd` (`Layout.MERGED`), `assets/effects/racer_effect_spark_merged.gdshader`, `racer_effect_pip_merged.gdshader`; `scripts/app/race_screen.gd` sets `MERGED` | The instance data of the model |

### 22.2 Rail callouts

GRIND answers a confirmed `perfect_action` with the tag `rail_grind` (a grind paid by section 20.6). A
`perfect_action` with the tag `route_transition` shows RAIL TRANSFER when its id (the magnitude) is the id of a rail
transfer of the course and ROUTE TRANSITION otherwise: the perfect transition of a technical connector (the two id
spaces lie apart). The HUD takes the transfer ids from the course in `RaceHud.configure`. Every rule of section 19.3
holds: confirmed grants of the local racer only (a refusal publishes no event), the FLOW of its own grant on each
callout, at most three rows above the FLOW panel, outside the centre corridor. At a rail transfer the grind of the
rail left (`rail_grind_flow`, 10) and the transfer (`route_transition_flow`, 20) are paid in one tick as two reward
groups: the HUD shows GRIND +10 FLOW and RAIL TRANSFER +20 FLOW (at combo tier ×1; task
`03-traversal-feedback-fix1-1`, which replaced the rule of the first callout of a tick under which it showed GRIND
+30 FLOW over a bare RAIL TRANSFER). Shapes: GRIND a rounded purple bar that
climbs, RAIL TRANSFER two purple rails side by side, ROUTE TRANSITION a cyan corner that turns; purple is the RAIL
GRIND heading of pitch page 7.

### 22.3 Rail lean and grind sparks

- **Lean.** While the racer grinds the placeholder model rolls about its forward axis at the feet: 10 degrees to
  one side (left on a rail of an even id, right on an odd one) with a sway of 4 degrees per 9 m along the rail, and
  16 degrees into the move while a rail transfer moves it across; off a rail it stands upright. The roll eases to
  its target with a time constant of 0.12 s of drawn race time, never passes it, and is clamped to 16 degrees. It is
  drawn over the clip that `RacerClipSelector` chooses: no new animation asset. A new race or a replay starts it
  upright.
- **Grind sparks.** While the motion mode is `GRINDING`, 40 per second leave the shoes on the rail: a pink star each
  (two crossed thin bars), at most 16 alive, 4 with reduced effects, living and falling as the sparks of the tiers,
  born on a clock of drawn race time with a seeded direction (section 19.4). They are drawn by "Sparks" of the
  layout `MERGED` only.

### 22.4 Draft indicator and read-out

A small plate at the bottom edge, to the right of the FLOW panel: a slanted cyan mark and the label DRAFT. It shows
from a confirmed `draft_started` of the local racer (the delay of section 21.3 is over and the draft earns) to its
`draft_ended` (the encounter at its cap, the rival out of range, another route or level, a wall, the finish), never
with reduced effects, without animation or flash; its visibility is assigned only when it changes. A draft point has
no callout: the plate names the source of the FLOW that moves the meter. The F5 read-out (section 19.7) adds a grind
line (mode, rail and entry tick, transfer, the undecided exit and route transition, the last take-off) and a draft
line (verdict, ticks in range against the delay, whether it accrues now, the part of the next point, the encounter
against its cap, the ticks outside against the renewal time, the points of the race).

### 22.5 Progress

The progress bar of the HUD shows `HudFormat.mapped_share`: `RacerState.mapped_progress` (TD-057) over `finish_s`.
The route graph keeps the mapped progress equal on both sides of every connector, so the bar runs on through a fork
or a merge without a jump (08 section 5: real route progress). On a course of one route it equals the stage
share of the HUD shell. The branch-aware graphic is Phase 09.

### 22.6 The FLOW effects of a racer in three multimeshes (KI-071)

`RacerEffects.layout` `MERGED` (used by the race screen) draws the instances of the nine multimeshes of section 19.4
with three: "Sparks" (the sparks of the three tiers, then the grind sparks), "Pips" (lit and unlit) and "Streaks"
(the trail streaks, then the Overdrive bands over them). One mesh holds every shape of a multimesh and the merged
shaders draw the shape of each instance. Caps and drawn instance counts are unchanged; the pictures of the four Phase
02 effect states are pixel-identical to the nine multimeshes; in an editor-binary smoke run of the stress corridor the
effects drew 12.00 draw calls on average instead of 18.16 (not a gate measurement). `PER_SHAPE`, the default, keeps
the nine multimeshes for the benchmark harness until it moves to `MERGED`.

### 22.7 Tests

| Statement | Suite |
|---|---|
| The three rail callouts only for confirmed grants of the local racer, their own labels and shapes, outside the centre corridor and inside the margin at 1920x1080, 1280x720 and 2560x1080; each callout with the FLOW of its own grant in a tick of several grants (GRIND +10 and RAIL TRANSFER +20; a draft point never on PERFECT DODGE +15; a shared Gold Step alone; a dodge paid before a grind; a cashout; two qualified transitions; a key missing from the ledger), and in the scripted greybox race every callout against the granted record of its key | `tests/ui/test_flow_hud.gd` |
| The draft indicator exactly while a draft of the local racer accrues (through a leg out of range and up to the cap), off with reduced effects, other racers and races ignored, assigned only on a change, its layout at three sizes; the mapped progress equal on both sides of every connector of the Phase 03 course (two forks, two merges, no connector of kind `DROP`); the HUD progress never jumps through its two merges | `tests/ui/test_traversal_hud.gd` |
| The lean eases within its cap and stands up after the rail; grind sparks only on a rail and at or below their caps; with `--long` the technical race of the Phase 03 course (3387 frames): lean and sparks at or below their caps, every rail callout with the FLOW of the granted record of its key (GRIND +10 FLOW and RAIL TRANSFER +20 FLOW in the tick of the rail transfer), no progress jump | `tests/racers/test_traversal_effects.gd` |
| A `PER_SHAPE` twin and a `MERGED` node fed the same 320 frames draw the same count of every part in every frame; the merged buffers equal the part data float for float, in the order of the layout | `tests/racers/test_racer_effects.gd` |
| The grind and draft lines of the read-out | `tests/debug/test_state_readout.gd` |
| The progress bar expected from the mapped share (a capture fixture, not a suite) | `scripts/capture/hud_capture.gd` |

### 22.8 Limits

- The cues of a grind, a transfer, a transition and a draft belong to task `03-traversal-audio-cues`. _Done by
  it (section 23)._
- Rivals are not drawn in the world before Phase 07, so the rival that gives a draft is seen in the standings only.
- The benchmark harness measures `PER_SHAPE` until it moves to `MERGED` (KI-071).
- The lean, the sparks and the plate are unjudged by a person (KI-007).

## 23. Traversal cues (task `03-traversal-audio-cues`; TD-065)

01 "HUD and audiovisual feedback"; MASTER section 10 ("distinct audio for perfect actions") and 13 (event-driven
sounds that never set the timing of an input; hazard sounds first). Presentation, as sections 19 and 22: the cues
read confirmed events and state copies, write no simulation state (R6) and decide no reward; no rule, byte or hash
changed. The sounds are synthesised at run time from numbers (`docs/ASSET_LICENSES.md`); nothing is recorded or
downloaded. The outputs are in `development/autonomy/evidence/03-traversal-audio-cues/` (`COMMANDS.md`, `CUES.md`).

### 23.1 Where the code is

| Part | Where |
|---|---|
| The five recipes | `resources/audio/feedback_cues.tres` (`grind_start`, `grind_loop`, `rail_transfer`, `route_transition`, `draft_start`, after the cues of TD-056) |
| A loop cue and its tremolo | `scripts/audio/audio_cue.gd` (group "Loop and tremolo": `loop`, `hold_seconds`, `tremolo_hz`, `tremolo_depth`), `audio_cue_synth.gd` (`_loop_values_of`) |
| Which cue answers what | `scripts/audio/audio_cue_router.gd` (`Loop`, `loop_for_state`, `transfer_ids`) |
| The loop voice | `scripts/audio/audio_manager.gd` (`cue_stopped`, `is_loop_playing`), `audio_voice_pool.gd` (`renew`, `release`, `serial_of`) |

### 23.2 Which cue answers what

Only confirmed events of the local racer of the race play a cue; a refused grant publishes no event, a repeated id
plays nothing, and the events of a rival, of another race or of a prediction play nothing (TD-056 item 2).

| Cue | Confirmed fact of the local racer |
|---|---|
| `grind_start` and the start of `grind_loop` | `grind_started` with the tag `jump` or `route` (section 20.3) |
| (the loop goes on) | `grind_started` with the tag `transfer`: no one-shot; the loop starts only if none plays |
| `rail_transfer` | `perfect_action` with the tag `route_transition` whose id is a rail transfer that the racer started in this race (`transfer_started`) |
| `route_transition` | `perfect_action` with the tag `route_transition` and any other id: a technical connector (section 20.6) |
| `draft_start` (quiet) | `draft_started` (section 21.5) |

The grant of the rail grind (`perfect_action` with the tag `rail_grind`) plays no cue of its own; the combo cue of
TD-056 may play for the step of the combo that it makes.

### 23.3 The grind loop

One voice at most plays it, repeated without a seam (one segment in which every harmonic and the tremolo of 25 Hz
make whole cycles; periodic noise). It stops at `grind_ended` with the tag `completed`, `hop`, `minor` or `major`
(never `transfer`), at `fell`, `hit` and `finished` of the local racer, at `race_ended`, at a state copy that shows
the racer out of the mode `GRINDING`, and at `begin_race`. Each state copy that shows the racer grinding renews its
hold of 0.5 s; without one, the voice is freed when the hold runs out. A hit takes the voice of the loop in a full
pool (the loop is then over). A stopped loop plays again only from the next `grind_started`.

### 23.4 Levels and priority

The five cues are SKILL cues: a hit is never dropped for one of them and no traversal cue takes the voice of a hit
or a readiness chime. Nothing is ducked. The loop plays at a peak of -21.12 dBFS and the draft start at -22.46 dBFS
(peak of the samples plus the volume of the player), at least 6 dB below the quietest other one-shot cue (-12.94
dBFS), so the bed and the draft stay under the cues of perfect actions.

### 23.5 Tests

| Statement | Suite |
|---|---|
| The five streams: 16-bit mono at the rate of the set, the peak of the data below full scale, the same bytes from a second generation, the loop repeating its whole segment without a seam; the 18 streams of TD-056 unchanged to the byte (their digest); the rules of a loop cue and of the set | `tests/audio/test_traversal_cues.gd` |
| Each cue only for its confirmed event of the local racer; nothing for a rival, another race, a prediction or a repeated id; the transfer of a rival is not noted | `tests/audio/test_traversal_cues.gd` |
| The loop stops at the exit, the hop, both hits on the rail, a fall, a hit, the finish and the end of the race, once each, and not at a transfer or an event of a rival; a state copy on the rail renews it, one off the rail stops it, the end of its hold stops it | `tests/audio/test_traversal_cues.gd` |
| Under 100 traversal events the voices stay within the cap; a hit plays in a pool full of traversal cues and nothing is ducked; in a pool of hits every traversal cue is dropped | `tests/audio/test_traversal_cues.gd` |
| A refused (`not_cleared`) and a duplicate transfer of a real race play no transfer cue; a granted one plays one, its events again nothing | `tests/audio/test_traversal_cues.gd` |
| A scripted race of two racers with a grind, a transfer, a draft and a hop: the state hashes with audio equal those without in every tick, the cues are those of the local racer's events, the loop plays exactly while it grinds | `tests/audio/test_traversal_cues.gd` |
| The plan values of TD-065 item 7 | `tests/data/test_traversal_cue_defaults.gd` |

### 23.6 Limits

- What a person hears is unverified (KI-007): the headless runs use the dummy audio driver, so the tests prove
  which cue starts and stops, the bytes and the voices, not the sound.
- The loop ends when a frame lasts longer than its hold of 0.5 s (a hitch) and plays again only from the next
  `grind_started`; whether its stop clicks is unverified (KI-081).
- The playable race has one racer, so no person drafts yet (section 21.9); the draft start plays in races with
  rivals.
