# COMMANDS: 02-phase02-performance-fix1-1 (repair of REV-02-PERF-1 to -5)

Every command of the repair with its real output (excerpts quoted exactly). Commands run from the repository
root. EV3 = `development/autonomy/evidence/02-phase02-performance` (the first campaign; its files stay as they
are); EVF = this folder. Review: `development/autonomy/reviews/REV-02-phase02-performance-1.json`.

## 1. Session 1 (2026-12-26): cause of REV-02-PERF-3, and the first code (no measured run)

Repository HEAD `0f4f098661e7` on `dev/fourward-autonomy`, with the uncommitted files of task
`02-phase02-performance`.

### 1.1 Why the FLOW effects never reached their caps (read from the code; no run)

- Sparks: `assets/effects/racer_effects.tres` has `spark_cap` 24, `spark_rate_hz` 60, `spark_seconds` 0.3 and
  `spark_idle_rate_hz` 12. A pool holds the sparks born in the last 0.3 s, at most 60 x 0.3 = 18 while a skid
  runs (`scripts/racers/racer_effects_model.gd` `_emit_sparks`, `_count`): the 18 of 24 per racer of every
  result file of EV3 is this bound, not a gap of the scripts. While a chain holds its charge without a skid,
  sparks come at 12 per second (3.6 alive).
- Accent: `trail_interval_seconds` 0.033 and `trail_seconds` 0.4 give at most 13 bands alive of `accent_cap` 20
  (the 13 per racer of EV3).
- Tiers: the tier of the sparks and of the lit pips is `powerstep.charge` (`racer_effects_model.gd` lines
  136-142; at least 1 in a skid). The charge counts the qualified transitions of a chain (`FlowEconomy.
  add_qualified_transition`, at most 3); a chain expires `powerstep_chain_gap_seconds` (1.8 s shipped) after its
  last qualified transition. The combo tier plays no part (correction for REV-02-PERF-4).
- Pips: `RacerEffects._draw_pips` lights as many pips as the charge, in the MultiMesh of that tier: `PipsTier1`
  can show 1 of its 3 instances per racer, `PipsTier2` 2, `PipsTier3` 3; `PipsUnlit` shows 3 at charge 0 in a skid.
- The course: the dodge opportunities of `resources/maps/stress_corridor_opportunities.tres` clear at 109.5,
  220.5, 260.5, 440.5, 560.5, 640.5, 780.5, 920.5 and 1000.5 m. The pilot (`tests/flow/skill_run_pilot.gd`
  `route`) chains a dodge only into the next planned step if that is a dodge whose clearance lies at most
  1.8 s x 18 m/s - 1 m = 31.4 m further: no pair qualifies, and a planned slide between two dodges ends a chain.
  So no chain of the recorded scripts reaches charge 2.
- The measured interval (5 s warm-up, 20 s measured) is race ticks 300 to 1500 at 60 per second, racing time 2 to
  22 s after the 3 s countdown: the dodges at 109.5, 220.5 and 260.5 m lie in it.
- `drawn_max_all_racers` (`scripts/benchmark/bench_stress_actors.gd` `_show_flow_effects`) is the largest sum over
  the four racers in one frame: an effect reaches its cap only when all four racers show it at once.

### 1.2 First code (additions; inactive until the FLOW race refers to it)

- New benchmark tunables: `resources/benchmark/stress_flow_config.tres` (the values of
  `resources/flow/flow_config.tres` with `powerstep_chain_gap_seconds` 11.0, so that the dodges of the course can
  chain) and `resources/benchmark/stress_racer_effects.tres` (the values of `assets/effects/racer_effects.tres`
  with `spark_rate_hz` 100, `spark_idle_rate_hz` 100 and `trail_interval_seconds` 0.016, so that every pool can
  fill to its cap; the caps 24, 6, 20 and 20 are the shipped ones). Values may still change before the export.
- `scripts/benchmark/bench_stress_race.gd`: `effects` (null: the shipped effects), `effects_config()`, its
  problems. `scripts/benchmark/bench_stress_actors.gd`: the FLOW effects take `effects_config()`; the record
  gains `flow_effects.config` and per effect `drawable_per_racer`, `drawable_all_racers`, `at_cap` and
  `measured_frames_at_cap_all_racers`.

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[...]
[ DONE ] first_scan_filesystem
[...] update_scripts_classes | BenchStressActors
[...] update_scripts_classes | BenchStressRace
[ DONE ] update_scripts_classes
[...]
[ DONE ] loading_editor_layout
```

Exit status 0; no line with `SCRIPT ERROR:` or `Parse Error:`.

### 1.3 The pilot mode and the recorder (code only; not run yet)

- `tests/flow/skill_run_pilot.gd` (additions; the defaults `CHAIN` and an empty `boost_plan` keep every G2 run
  as it was): `PowerstepUse.CHAIN_THROUGH` appended (a dodge chains into the next planned dodge within the chain
  gap; the planned slides between are marked `inside`, E stays down through them and lane changes stay allowed;
  `route`, `_next_dodge`, `_track_e`, `_transit`); `boost_plan` (the FLOW of each spend in order, the last
  repeating; `_boost`, `_spends`).
- `tests/benchmark/record_stress_flow_scripts.gd`: the benchmark FLOW tunables, `CHAIN_THROUGH` and the boost plan
  `[100, 0]` (an Overdrive first, then boosts) for all four racers; `check_effects` draws the FLOW effects of the
  race of four as the benchmark does (8 frames per tick, `RacerEffectsModel` with the benchmark effects) and
  prints per multimesh the largest sum of the four racers inside the measured interval (ticks 300 to 1500) and
  over the race, against what the racers can show at once; the tool fails if one misses it.

```
$ tools/dev/godot --headless --check-only -s res://tests/benchmark/record_stress_flow_scripts.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
```

Exit status 0; no `SCRIPT ERROR:` or `Parse Error:` line (the recorder and the pilot it preloads parse).
The recorder has not been run: the scripts `resources/maps/stress_scripts/stress_flow_0..3.tres` and
`resources/benchmark/stress_flow_race.tres` are still those of the first campaign.
