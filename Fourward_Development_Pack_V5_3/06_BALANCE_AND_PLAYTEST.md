# 06 — Balance and playtest plan

All numbers in this pack are hypotheses, not validated balance. Collect local CSV/JSON test telemetry with opt-in for any external sharing; do not collect Steam personal identifiers unnecessarily. Compare baseline, skilled, upgraded and deliberately losing strategies on fixed seeds before changing multiple knobs.

## Experiments
| Question | Method | Initial target / decision |
|---|---|---|
| Is movement enjoyable without cards? | Safe vs skilled runs on identical seeds, measure time and subjective feel. | Skilled clean run meaningfully faster (try 5–12% time improvement), safe beginner can finish. |
| Is Powerstep a satisfying drift analogue? | A/B safe dodge vs timed Powerstep; compare empty-weave, genuine slalom and release. | Reward only qualified hazard/route transitions; no empty zigzag advantage. Compare mini-turbo+Flow vs Flow-only. |
| Does Flow snowball excessively? | Compare x5, x3 and x2 cap, expiry, boost thresholds and reward budgets. | Avoid permanent boost uptime; leader skill advantage stays earned without shutting others out. |
| Do upgrades enable comeback? | Repeated matches with fixed skill/seed, varied draft outcomes; compare 0-card expert vs upgraded intermediate. | Both can win; no guaranteed catch-up or permanent invulnerability. |
| Does sandbagging win? | Compare always trying, deliberate early fourths and adaptive play over many simulated championships. | Deliberate loss not reliably optimal; tune score/card effects before adding punishment. |
| Are routes meaningful? | Measure safe, roof/rail, risk, power route times and failure distributions across builds. | Every route has a use; no upgrade required for mandatory finish; no dominant universal route. |
| Is sabotage fair? | Test repeated projectiles, trap placement, dodge and immunity with 4 players. | Warnings, escape lane, cooldown and control-loss cap; no infinite stun. |
| Does commentary enhance play? | Listen during quiet and chaotic race, compare dense vs sparse calls, mute/captions. | Relevant, accurate and occasional, no repeated chatter or masked hazard cues. |

Track race length, placements, score, draft options/chosen cards, route ID and progress, skill opportunities/offered/completed, timing offsets, combo maxima, Flow gain/spend by source, boost uptime, speeds, collision/recovery time, attacks/blocks, AI errors, disconnects, input latency and correction counts. For broadcast track semantic event IDs, selected/dropped clips, stale calls, repeated lines and interruptions. Use anonymised participant IDs and local test builds.

## Playtest schedule
First validate one short fixed greybox race with four unupgraded competitors. Then a full local championship with a small draft pool. Add route/seed variety, then expanded cards; avoid simultaneous balance changes across all systems. Test with beginners, experienced players and groups of friends. Ask whether losing felt exciting, winning felt earned, hazards readable, UI useful, boots felt responsive and announcers funny rather than intrusive. Log issue reproduction and priority.

Rarity probabilities are per offered card, not per draft; compute actual odds from eligible pool after filtering and unique choices. Test card synergies at maximum legal stack, effects across race resets, conflicting active slots and resource caps. All cards have counterplay or bounded advantage. If no meaningful skill gap exists, iterate movement and track before expanding content. Maintain benchmark seeds and regression runs.
