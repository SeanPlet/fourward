# 05 — Implementation phases and gates

Implement incrementally. Record actual build/test commands, results, screenshots, blockers and next steps in DEVELOPMENT_STATUS.md. Each phase has a runnable entry point and a performance regression gate from `09_PERFORMANCE_AND_ENVIRONMENT.md`. Establish provisional 1080p 120 FPS reference / 60 FPS lower-spec targets in Phase 00; measure rather than assume. Never substitute a design mockup for implementation. If Steam/asset/voice production is blocked, keep local play working and document limitations; no false verification.

| Phase | Deliverable | Acceptance gate |
|---|---|---|
| 00 Repository audit | Inspect installed engine, dependencies, existing work, input map, version control and licensing; create technical plan and docs, select reference hardware/renderer, record baseline and performance budgets. | Existing project preserved; executable baseline or new clean project; assumptions recorded; repeatable benchmark plan and profiling setup. |
| 01 Runner fundamentals | Greybox, one placeholder racer, lane movement, jump/slide, camera, individual speed, collision and finish. Define tick-based interfaces; establish a lightweight pitch-style HUD shell early; build representative corridor stress scene with fake skyline and crowd tiers. | 10 consecutive clean finishes; responsive input; stable view and recoveries; baseline frame-time and stress-scene report. |
| 02 Skill and FLOW | Powerstep, perfect dodge/slide, one trick/landing opportunity, single Flow resource, normal boost/Overdrive, feedback, exploit guards. | Empty weaving and repeated action spam award zero; skilled baseline run beats safe run; collision recovery works. |
| 03 Advanced traversal | Grinding, transfers, drafting, routes and technical shortcuts; start with 5–8 authored segments. | Safe baseline and technical route finish; no checkpoint skip or impossible input. |
| 04 Procedural circuit | Shared seeded manifest, hazard schedule, route stage progress, pickup and recovery rules, validation/fallback. | Reproduce identical layouts and verify many seeds at base/max speed; failing seeds tracked. |
| 05 Multiplayer racing | Local authoritative host/clients, prediction/reconciliation, roster, start/countdown, race end, disconnections; then Steam adapter. | 2–4 local instances finish same race consistently; network tests; actual Steam verification separate. |
| 06 Grand Rush + modules | Score, draft, timer, active slot, persistence/reset, first 12–15 cards and synergy caps; expand to 25+ verified. | Entire first-to-10 championship, deterministic scoring and offers, no winner upgrade, no final draft, rematch reset. |
| 07 Athletes and AI | Four original athletes, rigs/boot animation, character selection, AI difficulty, module draft and takeover. | Solo and 1–4 human combinations finish championships fairly. Use the approved C streetwear direction; compare front/rear/action views to pitch pages 1 and 4. |
| 08 Metro Madness production | Optimized scenery tiers, facade kits, baked detail, instanced crowds, layered skyline; city districts, 25–30 reusable segments, safe and elevated branches, racing sponsor assets, crowd stands, signage, marshal barriers, pit/podium. | Original cohesive circuit faithful to pitch pages 5–8, readable hazards, validated layouts, captured actual in-engine race; both visual and performance gates pass or blockers reported. |
| 09 Broadcast presentation | Paddock menu, lobby, introductions, starting lights, race HUD, results, module pit draft, podium, event-based announcer with captions/volume. | Entire launch-to-rematch flow; screenshot comparison against pitch pages 3–12 and actual data-bound UI; commentary reacts correctly without repeats, false calls or audio masking; mute works. |
| 10 Polish and delivery | Audio, music, final performance regression (not first optimization pass), accessibility, tutorial, settings persistence, exported builds, balance tests and asset attribution. | Full regression, playable packaged local build, Steam status stated accurately; test reports and known issues delivered. |

## Autonomous execution gate (V5.3)

Before unattended work, complete Phase 00-A in `11_AUTONOMOUS_DEVELOPMENT.md`: validate local supervisor, account/model/max effort, permission and no-extra-spend controls, task ledger, context rotation, reset recovery, bounded stop/expiry and mock plus real smoke tests. This setup is part of Phase 00, not a replacement for the existing repository audit. Complete `12_GIT_BACKUP_AND_COMMITS.md` preflight, verified real push/restore and fault tests before arming. Require conventional commits and verified private remote checkpoints throughout every phase, with green and partial work clearly separated. Owner arms once; independent Fable max review at each phase gate. Preserve original gate requirements. Do not automatically advance into future backlog.

## Delegated quality gate (all phases)

After the one-time arm, the owner does not approve phase completion or production visuals. Follow `13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md`: fresh Fable max independent review, evidence-based verdict, automatic repair and regression/re-review, verified backup, then next eligible phase. Apply the full visual matrix to athlete, Metro and broadcast phases, plus final cross-screen regression. Preserve objective acceptance requirements and explicitly block unavailable external evidence; do not replace visual fidelity or performance with a weaker standard.

## Final acceptance checklist
- Approved streetwear world and all UI/HUD screens pass the screenshot comparison gate in `08_APPROVED_ART_AND_UI.md`; generated concepts are not proof of completion.
- Complete launch, offline/Steam menu, lobby and athlete selection, one-map Grand Rush, rematch, no manual editor scene changes.
- 4 original colour-coded athletes (equal baseline), independent cameras, AI fallback, 25+ tested cards, 25–30 reusable track templates, fair routes and validated seed manifest.
- Powerstep, precision techniques, tricks, landings, grinding, drafting, Flow and Overdrive work with no farming exploits or impossible mandatory hazards.
- Broadcast identity throughout; event-driven commentary supports mute, captions, priority/cooldown and missing audio fallback.
- Online tests include latency, results/draft consistency and disconnect. Steam not labelled verified without actual account/build tests.
- Keyboard/controller and rebind, accessibility, local settings, documentation, actual screenshots and performance measurements.
- No critical known issue preventing championship. No mandatory merging/rhythm, multiple maps, persistent economy or live external generation.

- Performance budgets and reports maintained from Phase 00; actual exported benchmarks at each phase, 4-racer stress tests, no unresolved performance gate disguised as complete.
- Future backlog remains deferred until the owner separately authorizes expansion after the foundation; independent foundation acceptance does not authorize backlog work.
