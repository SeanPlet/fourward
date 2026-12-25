# Phase 02 plan: Skill and FLOW

_Planning task `PLAN-02`. Written 2026-12-25 by a `claude-opus-5-5` (effort max) planning session (the Fable
fallback of D-028) at repository HEAD `a0948a0` on `dev/fourward-autonomy`, after `GATE-01` passed. Nothing
described here is built yet._

Short names as in `docs/plans/PHASE_01.md`: **MASTER** is `MASTER_PROMPT.md`; 01 to 13 are the documents of
`Fourward_Development_Pack_V5_3/`; **TD-nnn**, **A-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **KI-nnn** of
`docs/KNOWN_ISSUES.md`; **D-nnn** of `development/autonomy/DECISIONS.md`; **ARCH** is `docs/ARCHITECTURE.md`.
The exact fields of every task are those returned to the supervisor as `proposed_tasks`; the table of section 5
summarises them. Commands and outputs of this session: `development/autonomy/evidence/PLAN-02/COMMANDS.md`.

## 1. Deliverable and gate

**Deliverable** (05): "Powerstep, perfect dodge/slide, one trick/landing opportunity, single Flow resource,
normal boost/Overdrive, feedback, exploit guards."

**Gate `GATE-02`.** The three criteria of 05 and the standing criteria that every phase gate of this mission
has carried (`docs/plans/PHASE_01.md` section 1):

| ID | Criterion |
|---|---|
| G1 | Empty weaving and repeated action spam award zero FLOW (automated tests), by the definition of section 4.1 |
| G2 | A skilled baseline run beats a safe run (automated comparison), by the definition of section 4.2 |
| G3 | Collision recovery works (automated test), by the definition of section 4.3 |
| G4 | All phase tasks PASSED with independent review; no open critical or major issue for this phase |
| G5 | Godot import and automated tests pass on the gate snapshot; the default test run stays under 60 s |
| G6 | Performance measured for this phase on an exported release build and recorded in `docs/PERFORMANCE_REPORT.md` against `docs/PERFORMANCE_BUDGETS.md`; no unresolved regression and no relaxed budget (05: "a performance regression gate from 09" in every phase) |
| G7 | `docs/DEVELOPMENT_STATUS.md` accurate; no unverified claims; no future-backlog scope, extra maps or modes |
| EXT1 | External: lower-spec hardware measurement (KI-003), human feel of the skill loop (KI-007) |

Further Phase 02 duties from the pack, all owned below: 01 "Acceptance tests" bullets 1, 2, 3, 4 (except
double jump, a card of Phase 06), 7 and 9; 01 "HUD and audiovisual feedback"; 08 section 7 ("Phase 01–02 ...
real rank/speed/FLOW binding"); 06 experiments 1 to 3 (movement without cards, Powerstep A/B, FLOW snowball);
MASTER 16 living documents `FLOW_SYSTEM.md` and `BALANCE_NOTES.md`; the Phase 02 rows of ARCH section 5
(FLOW and skills, Audio "first feedback cues", Interface "FLOW panel", Camera "boost field of view, camera
shake and offscreen indicators").

## 2. Starting state and what Phase 01 hands over

Verified in this session: the deterministic 60 tick/s simulation (`scripts/core`, `movement`, `race`), the
greybox course with five hazard kinds, three recoveries, recorded input scripts with pinned hashes, the
playable race screen, follow camera, placeholder rig, HUD shell with an empty FLOW panel (`FlowViewModel`,
`HudFlowPanel`), the benchmark harness and stress corridor. `scripts/flow` and `scripts/audio` do not exist.
`tools/dev/run_tests`: 86 suites, 703 tests, 0 failed, **59.2 s** (COMMANDS section 2).

| Hand-off | Source | Owner task |
|---|---|---|
| Default test run at 59.2 s of its 60 s (KI-059); every Phase 02 suite needs room | KI-059; TESTING_GUIDE 9.6 | 1 |
| `RaceSetup.speed_multipliers` "Phase 02 replaces it by the FLOW state" | ARCH 4.6 | 2 |
| FLOW fields of `RacerState`; snapshot layout | ARCH 4.10 | 2 (meter, boost), 3 to 5 (their states) |
| `SkillActionId` "first used by the validator of Phase 02" | ARCH 4.8 | 2 (ledger), 3 |
| Contextual priority of `JUMP_CONTEXT` | ARCH 4.10; TD-028 item 3 | 5 |
| Event catalogue: Phase 02 appends its types | ARCH 4.10; 07 | 2 to 5 |
| FLOW panel binding | 08 section 7; ARCH 5 Interface | 8 |
| Boost field of view, camera shake, offscreen indicators | MASTER 6; ARCH 5 Camera | 8 |
| A lane change drawn one frame later (feel decision) | KI-056 | 8 |
| First audio feedback cues | MASTER 10, 13; ARCH 5 Audio | 9 |
| Harness follow-ups KI-061, KI-062; report table KI-063 | GATE-01 handover | 10 |

## 3. Conventions that bind every Phase 02 task

1. **Phase 01 conventions carry over** (`docs/plans/PHASE_01.md` section 3): layers and rules R1 to R12 (FLOW
   is layer S in `scripts/flow`, between `movement` and `race`, R12); the tick rate is data and simulation
   suites run at 60 and 120 ticks/s; tunables are typed Resources whose defaults a data suite checks against
   a table that cites 01 or the TD entry; registers are appended; engine APIs are checked in
   `.godot/engine_docs`; rendered runs need an unlocked desktop (KI-022).
2. **Server-shaped from the first line.** Every reward is decided inside `RaceSimulation.step` from ticks,
   inputs and swept geometry, never from a client claim (01 "Implementation contracts"; 04). FLOW, combo,
   Powerstep, boost and the ledger of paid `SkillActionId` keys are part of `RacerState` and of the canonical
   bytes, so snapshot, restore and replay can never pay twice. The snapshot version rises with the layout.
3. **Every grant and every rejection carries a reason** in a bounded per-race skill log of the simulation
   (plain data, part of no hash), read by tests and by the debug read-out of task 8.
4. **Pins.** The free-run and hazard-run pins of `MotionState` (TESTING_GUIDE 9.3) stay unchanged unless the
   task changes movement on purpose; race pins change only by the re-pin procedure with old and new values in
   the evidence. **Regression anchor:** the 14 Phase 01 scripts press neither E nor Shift, so their finish
   ticks and fractions must stay as they are (3794 at 60 ticks/s for the ten clean ones).
5. **Test time.** After task 1 every task records `run_msec` before and after; the default run stays under
   60 s. Long sweeps go behind a user argument or into a tool whose output is kept as evidence.
6. **Documents.** `docs/FLOW_SYSTEM.md` (created by task 2) holds the rules as built with their tunables and
   clauses; each task extends it, ARCH sections 4 and 5, its TD entries, and one row of a "Phase 02 task log"
   in `docs/DEVELOPMENT_STATUS.md` (task 1 creates the table).

## 4. Definitions fixed before anything is measured

A builder cannot change these; a reviewer applies them as written.

### 4.1 Zero FLOW from weaving and spam (G1)

On the greybox course and on an open fixture course, at 12 and at 18 m/s, at both tick rates, each scenario
below gives **FLOW 0, combo 0, Powerstep charge 0 and no skill grant**, except the one legitimate reward per
opportunity identity where the scenario passes a real opportunity (then exactly that reward, once):

- **E1 empty weave:** lane changes on clear track (no opportunity whose window is reachable), with and without
  E held, every lane pair, back-to-back and with the queued shift, for at least 10 s of race time.
- **E2 action spam:** JUMP, JUMP_CONTEXT, SLIDE, BOOST and E press/release repeated every tick and at seeded
  intervals on flat track; jump spam over a marked ramp gives at most one trick and one landing.
- **E3 repeated opportunity:** the same hazard approached again after a recovery or respawn, and the same
  ticks replayed after a snapshot restore, give no second reward (stable ids, 01 "Prevent double-dipping").
- **E4 seeded fuzz:** at least 2,000 seeded random input sequences of 5 s on clear track give zero FLOW; on the
  whole course every run's total stays at or below the bound computed from its distinct opportunities.
- **E5 empty boosts:** Shift below 40 FLOW, a cashout of an empty chain and a second cashout inside 1.5 s
  change neither speed nor FLOW.

### 4.2 Skilled run beats safe run (G2)

- **Safe run:** a recorded script on the greybox course that avoids every hazard with a safe action outside
  every perfect window, never holds E, never presses Shift, and finishes clean (Phase 01 definition 4.1).
- **Skilled run:** a recorded script on the same course, seed and baseline tunables, with no cards, that uses
  perfect dodges and slides, Powerstep chains, the trick and landing, and normal boost or Overdrive, and also
  finishes clean.
- **Pass:** at 60 and at 120 ticks/s the skilled finish time (tick plus fraction) is strictly lower than the safe
  one, the effective forward speed never exceeds the cap of 18 m/s, both runs are deterministic (equal hashes
  on a repeat), and the comparison tool exits 0. The time improvement in percent is recorded beside the 06
  target band (5 to 12 %) in `docs/BALANCE_NOTES.md`; a value outside the band is a balance finding with a
  tuning proposal, not a pass of the band. Scripts are pressed by a pilot test tool, never by an AI.

### 4.3 Collision recovery with FLOW (G3)

**Crash** means every hit and every fall (minor, major, fall): each resets the combo, removes 50 % of the
current FLOW once per recovery (a fall's respawn does not deduct again), discards the Powerstep chain and its
charge, and ends a running boost or mini-turbo; there is no invulnerability from boosting. Pass when: the
Phase 01 recovery suites pass unchanged; for each recovery kind with FLOW, combo, chain and boost active the
deductions are exactly as stated; protection still prevents a repeated hit; a respawn never re-opens a paid
opportunity or skips a checkpoint; and the three Phase 01 recovery scripts plus one recovery script with
skill actions reach a validated finish with deterministic hashes.

### 4.4 Rules taken from 01 as starting data (all tunable, TD-007)

Perfect dodge and slide: a 0.20 s window before the last safe initiation, computed from the current speed,
lane-change duration, slide or jump envelope and obstacle motion; reward only after full clearance; 15 base
FLOW. Trick: one press in a 0.30 s window of a marked launch, credited after a controlled landing, 10. Perfect
landing: Space in the last 0.15 s before eligible contact, 15; shared launch group cap 25. Powerstep: +10 per
unique qualified transition, chain gap 1.8 s, tiers +8 %/0.8 s, +15 %/1.2 s, +25 %/1.8 s (Gold Step), cashout
at most once per 1.5 s after the previous mini-turbo. Meter 0 to 100; combo multiplier by the tier before the
increment (x1 at 0-2, x2 at 3-5, x3 at 6-8, x4 at 9-11, x5 at 12+), grace 5 s; per-hazard total 40 after the
multiplier; no reward when full except combo progress. Boost 40 to 99: spend 40, +20 % for 1.5 s; Overdrive at
100: spend 100, +25 % for 1.8 s, combo reset; cooldown 0.5 s; the strongest active multiplier applies, capped
at 18 m/s; durations never stack by repeated triggers. Powerstep and a perfect dodge of the same hazard share
one reward group (highest base, one combo step, one chain charge).

## 5. Decomposition

Eleven tasks. FLOW, timing, movement and visual integration are Fable work by 11 section C and D-027 (F
classes; the supervisor routes them to the D-028 fallback while the Fable scope is capped). Task 1 and task 9
are bounded work under existing interfaces (O); task 11 is documentation (S). Every task is reviewed (D-008).

| # | Task id | Class | Major | Visual | Prerequisites | Deliverable |
|---|---|---|---|---|---|---|
| 1 | `02-test-time-budget` | O | no | no | `PLAN-02` | Default run at most 50 s with every proof kept (KI-059); per-suite durations in the output; long checks behind arguments |
| 2 | `02-flow-meter-boost` | F1 | yes | no | 1 | `scripts/flow`: FLOW meter, combo, reward groups and caps, ledger of paid ids, boost and Overdrive, strongest-multiplier speed, crash rules, events, snapshot v2, `docs/FLOW_SYSTEM.md` |
| 3 | `02-perfect-dodge-slide` | F1 | yes | no | 2 | `SkillOpportunity` data on the greybox course; `SkillActionValidator` for perfect dodge and slide with reasons |
| 4 | `02-powerstep-chain` | F0 | yes | no | 3 | `PowerstepState`: qualified transitions, chain, tiers, cashout, shared group, both cashout variants as data |
| 5 | `02-trick-landing` | F0 | yes | no | 3 | One marked ramp launch, trick and landing windows, landing penalty, `JUMP_CONTEXT` priority |
| 6 | `02-skill-gate-suites` | F1 | yes | no | 4, 5 | Consolidated G1 and G3 suites and their logged tool run |
| 7 | `02-skilled-vs-safe` | F1 | yes | no | 6 | Safe and skilled scripts, comparison tool (G2), 06 experiments 1 to 3, `docs/BALANCE_NOTES.md` |
| 8 | `02-flow-hud-feedback` | F2 | yes | yes | 4, 5 | FLOW panel, callouts, pips, trails and sparks, boost FOV, shake, offscreen indicators, debug skill log, KI-056; captures C05 to C07 (`docs/VISUAL_REFERENCE_MAP.md` section 3.3) beside `17_live_race.png` and pitch pages 2, 6 and 7 |
| 9 | `02-flow-audio-cues` | O | yes | no | 4, 5 | `scripts/audio`: AudioManager with generated original cues for perfect actions, combo tiers, boost, Overdrive |
| 10 | `02-phase02-performance` | F2 | yes | no | 7, 8, 9 | Entry 3 of `docs/PERFORMANCE_REPORT.md` on an exported release build; FLOW effects in the stress corridor; KI-061, KI-062 |
| 11 | `02-status-docs` | S | no | no | 10 | Gate-ready status with a matrix for G1 to G7 and EXT1, consolidated known issues, `docs/GAME_DESIGN.md`, roadmap |

Why these cuts:

- **1 first**, because no suite can be added at 59.2 s. It changes tests only, never what they prove.
- **2 is the economy without sources**: every rule of the meter, combo, caps and spends is provable by feeding
  skill events directly, and the boost already changes the race. 3 to 5 then add one source each, so each
  review reads one timing rule against 01.
- **3 before 4 and 5**: the opportunity data and the last-safe-initiation computation are shared; Powerstep
  reuses the dodge clearance, the trick reuses the reward groups.
- **6 and 7 own the gate claims** G1/G3 and G2 with one tool each, after all sources exist, so the reviewer reads
  each claim in one place; defects they find are fixed inside them.
- **8 is the one visual task** (HUD normal, Powerstep and Overdrive against pages 2, 6 and 7: captures C05 to
  C07, whose first evidence `docs/VISUAL_REFERENCE_MAP.md` section 3.3 gives to Phase 02; 13 section 3); **9**
  keeps audio separate so a visual review is not mixed with sound; **10** measures last, on final tunables and
  effects.
- **Cashout variant.** 01 asks to compare a FLOW-only cashout and not to enable both benefits without balance
  testing. Task 4 builds both variants as data with the tables of 01 as a provisional default; task 7 runs the
  A/B (06 experiment 2) and confirms or changes the default by a TD entry with the numbers, before the gate.

## 6. Ordering

```
PLAN-02 ─ 1 test-time-budget ─ 2 flow-meter-boost ─ 3 perfect-dodge-slide ─┬─ 4 powerstep-chain ─┐
                                                                           └─ 5 trick-landing ───┤
            ┌──────────────────────────────────────────────────────────────────────────────────┘
            ├─ 6 skill-gate-suites ─ 7 skilled-vs-safe ─┐
            ├─ 8 flow-hud-feedback ─────────────────────┼─ 10 phase02-performance ─ 11 status-docs ─ GATE-02
            └─ 9 flow-audio-cues ───────────────────────┘
```

Read the graph as prerequisites: 6, 8 and 9 each need both 4 and 5 (the HUD pips, the GOLD STEP callout and
its sound need Powerstep; the trick and landing callouts need task 5); 7 needs 6; 10 needs 7, 8 and 9.
Simulation before presentation; gate evidence after every source; measurement after the final tunables of 7
and the effects of 8 and 9.

## 7. How each gate criterion will be evidenced

| Gate | Produced by | Evidence the gate reviewer can check and repeat |
|---|---|---|
| G1 | 3, 4, 5 (own guards), 6 | `tests/flow` suites E1 to E5 in the default run; the guard tool log `skill_guards.jsonl` of task 6 (scenario, rate, speed, FLOW, grants) with its one-line command |
| G2 | 7 | `skill_comparison.jsonl` (safe and skilled finish tick, fraction, hash, improvement %) from one command that exits 0 only if 4.2 holds; its test in the default run; `docs/BALANCE_NOTES.md` |
| G3 | 2 (rules), 6 | Recovery-with-FLOW suites in the default run; Phase 01 recovery suites unchanged; the recovery scripts' finishes |
| G4 | supervisor; 11 | A review record for every build task; `PLAN-02` examined at the gate (KI-041) |
| G5 | every task; 11 | Import and test output on the final tree, `run_msec` under 60 s |
| G6 | 10 | Entry 3 against entry 2 with the comparison tool and the Phase 01 budget file; no budget changed except by the derivation of `docs/PERFORMANCE_BUDGETS.md` section 6 |
| G7 | every task (log row); 11 | The rewritten head of `docs/DEVELOPMENT_STATUS.md` with its matrix |
| EXT1 | 7, 10, 11 | Reported unverified: lower-spec hardware, human feel of Powerstep and timing windows |

## 8. Risks and mitigations

| # | Risk | Mitigation |
|---|---|---|
| P1 | The default test run crosses 60 s (59.2 s now) | Task 1 first, target 50 s; convention 5 for every later task |
| P2 | Rewards paid twice through restore, replay or respawn | Ledger of paid keys in the canonical state (convention 2); E3 tests restore and replay |
| P3 | Perfect windows impossible or trivially wide at 18 m/s | Windows computed from the last safe initiation by formula; tests at 12 and 18 m/s and both rates against hand-computed ticks (01 bullet 1) |
| P4 | FLOW snowball: permanent boost uptime | Strongest-multiplier rule and cap; task 7 measures boost uptime and compares x5, x3, x2 caps and both Powerstep variants (06); tunables changed only by a TD entry with the numbers |
| P5 | The skilled run fails to beat the safe run | Then the economy is tuned by data in task 7 with recorded evidence; the gate is never redefined (06: "iterate movement and track before expanding content") |
| P6 | Changing `RacerState` breaks the Phase 01 pins and scripts | Convention 4: movement pins kept, race pins re-pinned with reasons, the 14 scripts' finish ticks as the regression anchor |
| P7 | A ramp launch changes the camera view (V2) or the Phase 01 movement | Task 5 has the camera tests in scope; free-run pins must stay |
| P8 | The HUD review judges temporary art as final | Criteria name what is judged (binding, layout, readability); font, portraits and final art are listed as differences with their phases |
| P9 | Audio needs assets that cannot be licensed | Cues are synthesised by project code (original, no download); recorded in `docs/ASSET_LICENSES.md` |
| P10 | Usage and the mission end (2027-01-03) | Each task leaves a testable state; no criterion is weakened to finish sooner (D-016) |
| P11 | Scope creep into rails, slipstream, tokens, cards | Section 10; the meter has a passive-gain path tested by unit tests only |

## 9. External, blocked and unverified

Human feel of Powerstep, timing windows and feedback (KI-007); physical controllers (KI-044); lower-spec and
midrange hardware (KI-003, KI-004); licensed fonts (KI-008); voice and music (Phase 09/10). Reported as such,
never counted as done.

## 10. Out of scope for Phase 02

Rail grinding, transfers, slipstream and perfect route transitions (Phase 03); tokens and pickups on the
course (Phase 04; the meter only has the passive-gain rule); networking, prediction and reconciliation of
skill feedback (Phase 05); cards, Double Jump and the card-based jump of the `JUMP_CONTEXT` list (Phase 06);
athlete animations for Powerstep and trick (Phase 07); final HUD art and commentary (Phase 09); rebinding
screens and settings (Phase 10). Nothing of `10_FUTURE_BACKLOG.md`, including Perfect Launch. No change to the
supervisor, `tools/dev`, the design pack, `CLAUDE.md`, `.gitignore` or `.gitattributes`.

## 11. Effort estimate

Eleven builds at one to four sessions each, eleven reviews and the gate review: about 28 to 38 sessions plus
repair cycles. A planning figure, not a measurement.
