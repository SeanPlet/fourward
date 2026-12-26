# Development roadmap

_Written by task `00-technical-plan` on 2026-12-22 at repository HEAD `f5c0906` (`dev/fourward-autonomy`). It
describes planned work. On that date the repository holds no game code. A deliverable is done only where the
column "State" says so, with evidence in `docs/DEVELOPMENT_STATUS.md`._

Related documents: `docs/TECHNICAL_PLAN.md` (decisions `TD-nnn`, assumptions `A-nnn`, the technical approach of
each phase in its section 3, risks), `docs/ARCHITECTURE.md` (modules and the phase that builds each one),
`docs/DEVELOPMENT_STATUS.md` (what has actually been done and verified), `docs/plans/PHASE_00.md` (called "the
plan" below).

Short names: **MASTER** is `MASTER_PROMPT.md`; 01 to 13 are the other documents of
`Fourward_Development_Pack_V5_3/`; **KI-nnn** is an entry of `docs/KNOWN_ISSUES.md`; **D-nnn** is an entry of
`development/autonomy/DECISIONS.md`.

## 0. How the roadmap is used

- The phases, their deliverables and their gates are those of `05_IMPLEMENTATION_PHASES.md`. This roadmap changes
  none of them. The texts in section 1 are quoted from 05.
- Phases run in dependency order, 00 to 10. Each phase has one plan task (`PLAN-nn`), its build tasks and one
  gate task (`GATE-nn`) in the task ledger `development/autonomy/tasks.json`. The supervisor starts the next
  eligible task by itself; there is no owner sign-off between tasks or phases (MASTER 2A; 13 section 1).
- A major deliverable and every phase gate are reviewed by a fresh, independent session against real evidence
  (13 sections 2 and 4). A failed criterion creates a repair task; it is never waived.
- Every phase has a runnable entry point and repeats the performance regression gate of 09 (05). No budget is
  relaxed to pass a gate.
- The mission ends on 2027-01-03 at 23:59 SAST whether or not all phases are done (D-014, D-016). Scope and
  quality are not cut to finish sooner; what is not reached is reported as not done.
- Words used for the state of a phase or task: **not started**, **in progress**, **passed** (the supervisor's
  checks and, where one is scheduled, the independent review have accepted it), **blocked**.

## 1. Phases 00 to 10: deliverables and gates

"Deliverable" and "Acceptance gate" are quoted from the table of 05. "Cannot be verified in the mission" names
the part of the gate that needs something of section 4; it is reported as unverified or blocked and is never
counted as passed. The technical approach of each phase is in `docs/TECHNICAL_PLAN.md` section 3.

| Phase | Deliverable (05) | Acceptance gate (05) | Cannot be verified in the mission | State on 2026-12-26 |
|---|---|---|---|---|
| 00 Repository audit | "Inspect installed engine, dependencies, existing work, input map, version control and licensing; create technical plan and docs, select reference hardware/renderer, record baseline and performance budgets." | "Existing project preserved; executable baseline or new clean project; assumptions recorded; repeatable benchmark plan and profiling setup." | The lower-spec measurement (KI-003) | Passed: the gate `GATE-00` was accepted on 2026-12-23 (commit `a731e76`; section 2) |
| 01 Runner fundamentals | "Greybox, one placeholder racer, lane movement, jump/slide, camera, individual speed, collision and finish. Define tick-based interfaces; establish a lightweight pitch-style HUD shell early; build representative corridor stress scene with fake skyline and crowd tiers." | "10 consecutive clean finishes; responsive input; stable view and recoveries; baseline frame-time and stress-scene report." | How the input feels to a person (KI-007): the delay from input to response is measured instead. The lower-spec measurement (KI-003) | Passed: the gate `GATE-01` was accepted (commit `a0948a0`, "accept phase 01 gate") |
| 02 Skill and FLOW | "Powerstep, perfect dodge/slide, one trick/landing opportunity, single Flow resource, normal boost/Overdrive, feedback, exploit guards." | "Empty weaving and repeated action spam award zero; skilled baseline run beats safe run; collision recovery works." | Whether the skill loop feels good to a player (KI-007): scripted safe and skilled runs are compared instead | Built, gate pending on 2026-12-26: `PLAN-02` and the build tasks 1 to 9 are passed, each with a PASS review record; task 10 (`02-phase02-performance`) reads `PASSED` in the ledger and has its reviews `REV-02-phase02-performance-1` (NEEDS_FIX) and `-2` (PASS); its last repair `02-phase02-performance-fix1-2` passed the checks at 20:39:29Z, and `-2` is its lineage re-review: PASS on 2026-12-26 at 20:51:28Z on the snapshot `ebbf65c`, which holds the fix1-2 work, with G6 marked DEFERRED under D-030 (`development/autonomy/tasks.json`, `development/autonomy/reviews/REV-02-phase02-performance-2.json`; corrected by repair task `GATE-02-fix1-1`); task 11 (`02-status-docs`) wrote the gate-ready documents; `GATE-02` is pending. **Its performance criterion G6 is not passed** (KI-071, deferred by D-030). See the matrix of `docs/DEVELOPMENT_STATUS.md` |
| 03 Advanced traversal | "Grinding, transfers, drafting, routes and technical shortcuts; start with 5–8 authored segments." | "Safe baseline and technical route finish; no checkpoint skip or impossible input." | Player judgement of the routes (KI-007) | Not started |
| 04 Procedural circuit | "Shared seeded manifest, hazard schedule, route stage progress, pickup and recovery rules, validation/fallback." | "Reproduce identical layouts and verify many seeds at base/max speed; failing seeds tracked." | Nothing external | Not started |
| 05 Multiplayer racing | "Local authoritative host/clients, prediction/reconciliation, roster, start/countdown, race end, disconnections; then Steam adapter." | "2–4 local instances finish same race consistently; network tests; actual Steam verification separate." | The Steam adapter and every real Steam test (KI-005). How several instances are started inside the wrapper rules is still to be planned (KI-024) | Not started |
| 06 Grand Rush + modules | "Score, draft, timer, active slot, persistence/reset, first 12–15 cards and synergy caps; expand to 25+ verified." | "Entire first-to-10 championship, deterministic scoring and offers, no winner upgrade, no final draft, rematch reset." | Human balance judgement (06; KI-007) | Not started |
| 07 Athletes and AI | "Four original athletes, rigs/boot animation, character selection, AI difficulty, module draft and takeover." | "Solo and 1–4 human combinations finish championships fairly. Use the approved C streetwear direction; compare front/rear/action views to pitch pages 1 and 4." | Human racers: their slots are driven by scripted input and labelled so (KI-007) | Not started |
| 08 Metro Madness production | "Optimized scenery tiers, facade kits, baked detail, instanced crowds, layered skyline; city districts, 25–30 reusable segments, safe and elevated branches, racing sponsor assets, crowd stands, signage, marshal barriers, pit/podium." | "Original cohesive circuit faithful to pitch pages 5–8, readable hazards, validated layouts, captured actual in-engine race; both visual and performance gates pass or blockers reported." | The lower-spec measurement (KI-003) | Not started |
| 09 Broadcast presentation | "Paddock menu, lobby, introductions, starting lights, race HUD, results, module pit draft, podium, event-based announcer with captions/volume." | "Entire launch-to-rematch flow; screenshot comparison against pitch pages 3–12 and actual data-bound UI; commentary reacts correctly without repeats, false calls or audio masking; mute works." | Recorded voices and how any audio sounds (KI-007, KI-008): captions and the missing-audio fallback are tested | Not started |
| 10 Polish and delivery | "Audio, music, final performance regression (not first optimization pass), accessibility, tutorial, settings persistence, exported builds, balance tests and asset attribution." | "Full regression, playable packaged local build, Steam status stated accurately; test reports and known issues delivered." | Steam (KI-005), lower-spec hardware (KI-003), human playtests (KI-007) | Not started |

Requirements that hold for every phase (05, "Delegated quality gate" and "Final acceptance checklist"; 09; 13):

- Actual build and test commands, results, captures, blockers and next steps are recorded in
  `docs/DEVELOPMENT_STATUS.md`. A design mock-up never stands in for an implementation.
- The benchmark is repeated on the content of the phase, on the editor runtime and on an exported build
  (TD-020), with four racers in the stress scene. A reproducible regression that breaches a budget is fixed
  before the next content batch, or the performance gate is recorded as blocked.
- The visual matrix of 13 section 3 applies in full to phases 07, 08 and 09 and to the final cross-screen
  regression of Phase 10. Placeholders of earlier phases are valid for mechanics gates only.
- The final acceptance checklist of 05 and the final acceptance paragraph of MASTER 16 are checked at the gate of
  Phase 10. If Steam testing is still blocked then, the slice is labelled local-playtest-ready, not
  Steam-verified.

Order that the pack prescribes across phases (MASTER 13 and 16; 05):

- The tick-based action ids and the input and state interfaces are defined in Phase 01, long before the network
  phase (`docs/ARCHITECTURE.md` section 4).
- A light HUD shell in the approved style and the representative stress corridor are built in Phase 01.
- Event hooks are built with the racing and network phases; the commentary scheduler and its presentation
  follow in Phase 09.
- The card pool stays small (12 to 15) until the base skill loop is proven; 25 or more cards come afterwards.
- Phase 10 is the final performance regression, not the first optimisation pass.

## 2. Phase 00 in detail

Gate criteria G1 to G8 and the external criterion EXT1 are listed in plan section 1. The tasks and their order
are those of plan sections 4 and 5. State is taken from the task ledger on 2026-12-25 (updated by task `01-status-docs`, KI-035; on 2026-12-22 the
column said "In progress" for task 3 and "Not started" for tasks 4 to 8 and the gate).

| # | Task | Deliverable | State |
|---|---|---|---|
| – | `PLAN-00` | `docs/plans/PHASE_00.md` | Passed (commit `324716b`) |
| 1 | `00-repo-audit` | `docs/REPOSITORY_AUDIT.md`, `docs/ASSET_LICENSES.md`, `docs/KNOWN_ISSUES.md`, import exclusions | Passed |
| 2 | `00-visual-reference-map` | `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md` | Passed |
| 3 | `00-technical-plan` | `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, this document | Passed (commit `4738bc3`; independent review PASS after one repair task) |
| 4 | `00-executable-baseline` | Test harness with `tests/run_all.gd`, minimal main scene, additive `project.godot` changes, `docs/TESTING_GUIDE.md` | Passed (commit `7438bb0`; review PASS) |
| 5 | `00-benchmark-harness` | Layered greybox stress corridor, metrics recorder and runner, comparison and index tools, `docs/BENCHMARKING.md` | Passed (commit `dc2d171`; review PASS) |
| 6 | `00-renderer-selection` | Measured renderer comparison, `docs/RENDERER_DECISION.md` | Passed (commit `6642d28`; review PASS) |
| 7 | `00-performance-baseline` | `docs/PERFORMANCE_BUDGETS.md`, first entry of `docs/PERFORMANCE_REPORT.md`, first export | Passed (commit `de0d621`; review PASS) |
| 8 | `00-status-docs` | Gate-ready `docs/DEVELOPMENT_STATUS.md`, consolidated `docs/KNOWN_ISSUES.md`, extended `README.md` | Passed (commit `40c2917`) |
| – | `GATE-00` | Independent gate review | Passed: phase accepted on 2026-12-23 (gate snapshot `a731e76`) |

Decisions of the technical plan that the remaining Phase 00 tasks apply:

| Task | Applies |
|---|---|
| `00-executable-baseline` | TD-010 (base resolution 1920x1080: two added keys), TD-012 (typed GDScript: one added key), TD-013 (test architecture), TD-008 (no autoload), TD-014 (boot arguments). It checks A-018, A-026 and A-031 |
| `00-benchmark-harness` | TD-011 (performance architecture), TD-014 (benchmark arguments), TD-003 (seeded composition) |
| `00-renderer-selection` | TD-017, unchanged; its result supersedes or confirms TD-016 through a new entry |
| `00-performance-baseline` | TD-020 (exported builds), TD-015 (reference hardware and its limits); it appends the assumption about the reserved share of the frame budget (plan section 7.6) |
| `00-status-docs` | No decision: it may not edit decisions, budgets or measured values |

## 3. The living documents of MASTER section 16

MASTER 16 requires 16 living documents and an update of them at each gate. "Owning phase" is the phase that
creates the document, or took it over, and is responsible for its first complete version. Every later phase that
changes the subject updates the document in the same task.

| # | Document | Path | Owning phase | Later updates | State on 2026-12-26 |
|---:|---|---|---|---|---|
| 1 | README | `README.md` | 00 (written by the setup session; extended by task `00-status-docs`) | Final pass in 10 | Exists |
| 2 | GAME_DESIGN | `docs/GAME_DESIGN.md` | 01 | Every phase adds its systems as built, with deliberate deviations from the pack and their rationale | Exists (first version by task `01-status-docs`: the systems of Phase 01 as built; extended by task `02-status-docs` with the systems of Phase 02) |
| 3 | ARCHITECTURE | `docs/ARCHITECTURE.md` | 00 (task `00-technical-plan`) | Every task that builds or changes a module | Exists (design; the state column of its section 5 is kept by the tasks that build a module) |
| 4 | DEVELOPMENT_ROADMAP | `docs/DEVELOPMENT_ROADMAP.md` | 00 (task `00-technical-plan`) | Each gate updates the state columns | Exists |
| 5 | DEVELOPMENT_STATUS | `docs/DEVELOPMENT_STATUS.md` | 00 (corrected by task `00-repo-audit`; gate-ready by task `00-status-docs`) | Every task adds its row; every gate | Exists |
| 6 | MULTIPLAYER_SETUP | `docs/MULTIPLAYER_SETUP.md` | 05 | 10 (packaged build; Steam status) | Does not exist |
| 7 | UPGRADE_CATALOG | `docs/UPGRADE_CATALOG.md` | 06 | 07 (AI draft evaluation), 10 (balance) | Does not exist |
| 8 | TRACK_SEGMENT_GUIDE | `docs/TRACK_SEGMENT_GUIDE.md` | 03 | 04 (generation and validation), 08 (the final segment set) | Does not exist |
| 9 | FLOW_SYSTEM | `docs/FLOW_SYSTEM.md` | 02 | 03 (rails, slipstream), 06 (card modifiers) | Exists (created by task `02-flow-meter-boost`, extended by every task of Phase 02) |
| 10 | BROADCAST_AND_COMMENTARY | `docs/BROADCAST_AND_COMMENTARY.md` | 09 | 10 | Does not exist |
| 11 | BALANCE_NOTES | `docs/BALANCE_NOTES.md` | 02 (the first measured comparison of a safe and a skilled run) | 03, 04, 06, 07, 10 | Exists (created by task `02-skilled-vs-safe`) |
| 12 | ASSET_LICENSES | `docs/ASSET_LICENSES.md` | 00 (task `00-repo-audit`) | Every task that adds an asset, before first use (TD-019) | Exists |
| 13 | TESTING_GUIDE | `docs/TESTING_GUIDE.md` | 00 (task `00-executable-baseline`) | Every phase that adds a suite family | Exists |
| 14 | KNOWN_ISSUES | `docs/KNOWN_ISSUES.md` | 00 (task `00-repo-audit`; consolidated by task `00-status-docs`) | Every task that finds or closes an issue | Exists |
| 15 | PERFORMANCE_REPORT | `docs/PERFORMANCE_REPORT.md` | 00 (task `00-performance-baseline`) | Every phase adds its entry | Exists (entries 1 to 3; entry 3 is the Phase 02 measurement with FLOW, whose gate is not passed, KI-071) |
| 16 | PERFORMANCE_BUDGETS | `docs/PERFORMANCE_BUDGETS.md` | 00 (task `00-performance-baseline`) | 01 confirms or refines the provisional budgets from new measurements; never relaxed to pass a gate | Exists (Phase 01 values in its section 8; Phase 02 additions in its section 9) |

Further project documents that are not in the list of MASTER 16: `docs/REPOSITORY_AUDIT.md`,
`docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`, `docs/TECHNICAL_PLAN.md` and `docs/plans/PHASE_00.md`
(all exist); `docs/BENCHMARKING.md` (task `00-benchmark-harness`) and `docs/RENDERER_DECISION.md` (task
`00-renderer-selection`), which exist, and one `docs/plans/PHASE_nn.md` for each later phase (`PHASE_01.md` exists
since 2026-12-23 and `PHASE_02.md` since 2026-12-25; the others do not exist yet).

## 4. External prerequisites and what continues without them

No worker can resolve these: workers install nothing, download nothing, spend nothing and contact no external
service. Each item is reported as it is and is never counted as done. The same items are listed with their
references in `docs/TECHNICAL_PLAN.md` section 6.

| Prerequisite | State on 2026-12-25 | What it blocks | What continues without it | How results are labelled |
|---|---|---|---|---|
| **Steam binding** that matches the pinned engine, the application set-up and **test accounts** | BLOCKED. No binding is installed and none can be downloaded (KI-005; `docs/REPOSITORY_AUDIT.md` section 3.5) | The Steam adapter, the friends and invitation lobby, every real Steam test | The whole game on the loopback and ENet transports; offline Solo Rush; the transport interface and the project's own platform boundary, which reports "not available" (TD-006); the lobby with local names | "local-playtest-ready", never "Steam-verified" (MASTER 16) |
| **Export templates** and a way to start an exported build | D-022 records that the templates are installed and that `tools/dev/export` and `tools/dev/run_build` work. Workers have used the engine export command and `tools/dev/run_build` since task `00-performance-baseline` (A-042; KI-001 and KI-002 resolved); the wrapper `tools/dev/export` was denied to three tasks and has not been run (KI-030); an exported build starts the race, the latency instrument and the benchmark scene through the boot hand-over (TD-042; KI-026 resolved) | Exported-build benchmarks of every gate (09; 13); the packaged build of Phase 10 | All work on the editor runtime: tests, captures and benchmarks, each labelled with its build type. If an export fails, the output is logged and the exported-build evidence is reported as blocked | Every number carries its build type (TD-020) |
| **Lower-spec hardware**, a representative midrange PC, and the owner's agreement of both targets | BLOCKED. This PC is the only machine. D-025 names both hardware classes as a delegated assumption; the owner's own agreement is open (TD-015) | The 60 FPS lower-spec measurement, which is an external criterion of gates 00, 01, 08 and 10 (KI-003); any claim beyond the reference PC (KI-004) | Every measurement on the reference PC; density sweeps; the Low preset and render scale 2.0 as labelled proxies; a documented benchmark procedure that a person can run on other hardware later | "Reference-PC result"; lower-spec and midrange "unverified" |
| **Licensed fonts** | BLOCKED. The repository has no font file (KI-008; `docs/ART_ASSET_PLAN.md` section 8.2) | The display typeface of the pitch pages as a file | The interface with the engine's built-in font and display glyphs drawn by the project; a supplied font is taken up in one place, the theme (TD-009) | Typography is judged by the reviewer on captures (13 section 3); the font has its row in the licence register |
| **Recorded voices** (commentary, character reactions) and **licensed music** | BLOCKED (KI-008; `docs/ART_ASSET_PLAN.md` sections 10 and 11) | The final voice library; licensed tracks | Captions with speaker labels and the missing-audio fallback (07); the event, rule and scheduler logic with its tests; original sound and music made by script (MASTER 13 allows original work) | The audio assets that actually exist are reported; recorded voice is never claimed |
| **Human playtests**, a listener, physical controllers | BLOCKED (KI-007) | Judgement of feel, fun, readability at speed and sound; handling on a controller; the playtest schedule of 06 | Scripted safe and skilled runs; bot championships; the measurable experiments of 06; input tests with injected events | "Not human-playtested"; unverified |
| Platform GPU and CPU profilers, the interactive profiler | BLOCKED (KI-006) | Per-pass and per-thread profiles beyond the harness | The benchmark harness and the engine's own GPU profile output | The limit is stated in each report |
| An unlocked desktop session | Works while the desktop is unlocked (A-011; KI-022) | Every capture and every benchmark | Headless tests and all work without a window. A task whose rendered run fails reports a hardware blocker; a headless run is never a substitute | – |
| Owner decisions: large-file strategy, a licence file, the origin of the reference images, studio identity, the trademark check of invented names | OPEN (KI-009, KI-020, KI-021; `docs/REPOSITORY_AUDIT.md` section 7.7) | Parts of phases 07 to 10: file sizes, the studio splash, a public release | Assets below 25 MB; the Fourward splash without a studio mark; clearly invented names | Listed as open in `docs/KNOWN_ISSUES.md` |

## 5. Future backlog

`10_FUTURE_BACKLOG.md` is not a requirement source of this roadmap. Everything in it is **deferred, needs
separate owner authorisation**. No phase, task, decision or document plans, designs or prepares any of it, and the
acceptance of the foundation by an independent review does not authorise it (05, "Final acceptance checklist";
11 section F; 13 section 6). The limits of MASTER section 17 hold for the whole roadmap: one map, no additional
modes.

## 6. Change control

- A gate changes the state columns of sections 1 to 3 and nothing else. The task that passes the gate records the
  evidence path in `docs/DEVELOPMENT_STATUS.md`.
- A deliverable or a gate of section 1 never changes here: it is the text of 05.
- A change of the owning phase of a document, or a new external prerequisite, is made by the task that finds the
  reason, with the reason stated in its row of `docs/DEVELOPMENT_STATUS.md`.
