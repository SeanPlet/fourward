# Handover: 02-phase02-performance-fix1-1 (repair of REV-02-PERF-1..5)

EV3 = development/autonomy/evidence/02-phase02-performance (first campaign; keep its files; only COMMANDS.md,
check_runs.gd, entry3_template.md of EV3 are writable). EVF = development/autonomy/evidence/02-phase02-performance-fix1-1
(this repair: new COMMANDS.md, runs, tables, scripts). Review: development/autonomy/reviews/REV-02-phase02-performance-1.json.

## Root cause (verified by reading code, session 1)
- Sparks cap 24/racer is unreachable with the shipped assets/effects/racer_effects.tres: spark_rate_hz 60 x
  spark_seconds 0.3 = 18 alive at most (that is the 18/24 of the review); idle rate 12 Hz while a chain holds
  charge without a skid. Accent cap 20 unreachable: trail_interval_seconds 0.033, trail_seconds 0.4 -> 13 alive.
  PipsTierN MultiMesh shows N lit pips by design (scripts/racers/racer_effects.gd _draw_pips: lit = charge, drawn
  in the MultiMesh of that tier) -> PipsTier1 max 1/racer, PipsTier2 max 2/racer, PipsTier3 3, PipsUnlit 3
  (charge 0 while skidding). Trail 20/racer already reached (80).
- Spark/pip tier = powerstep.charge (racer_effects_model.gd:136-142); charge = qualified transitions of the chain
  (flow_economy.gd add_qualified_transition, max 3); chain expires when tick > last_qualified_tick + gap ticks.
- Stress course (resources/maps/stress_corridor_course.tres, 5 lanes, finish 1080 m, start lanes 2,0,3,1,
  countdown 3 s). Dodge opportunity rows (clearance s): 109.5 (lane0->1), 220.5 (0->1; 3->2/4), 260.5 (2->1/3),
  440.5 (0->1; 2->1/3), 560.5 (1->0/2; 3->2/4), 640.5 (2->1/3), 780.5 (0->1; 3->2/4), 920.5 (1->0/2; 3->2/4),
  1000.5 (2->1/3). Slide rows: 70.2 (lanes 1,3), 147.2 (2), 340.2 (1,3), 480.2 (3), 600.2 (0,3), 740.2 (1,3),
  960.2 (0,4). Shipped chain gap 1.8 s; pilot (tests/flow/skill_run_pilot.gd route()) chains a dodge only if the
  NEXT step is a dodge within gap*base_speed(18)-1 m -> nothing chains; a slide step between dodges breaks it.
- Measured window: scenario 5..25 s = race ticks 300..1500 at 60/s = racing time 2..22 s (s ~36..420 m): only
  the dodges at 109, 220, 260 lie in it. 109->220 = 111 m (needs gap >= 6.3 s), 260->440 = 180 m (>= 10.1 s).
- drawn_max_all_racers (bench_stress_actors.gd _show_flow_effects) = max over frames of the SUM over 4 racers:
  caps need all four racers in the same effect state at once.
- BenchStressRace (scripts/benchmark/bench_stress_race.gd) fields: course, movement, simulation, scripts,
  local_slot 3, match_id, race_id, race_seed 20261225, flow (FlowConfig). resources/benchmark/stress_flow_race.tres
  sets flow = resources/flow/flow_config.tres and scripts stress_flow_0..3. bench_stress_actors.gd configures
  effects with RacerEffectsConfig.load_default() in _begin_feedback (line ~396) and _build_flow_effects (~873).

## Plan (decided)
1. Benchmark-only data (new): resources/benchmark/stress_flow_config.tres = copy of resources/flow/flow_config.tres
   with powerstep_chain_gap_seconds long enough (try 11.0: one chain 109->...->1000; charge 3 from 260 on, so
   tier-3 sparks/pips + Overdrive accent overlap in the window); resources/benchmark/stress_racer_effects.tres =
   copy of assets/effects/racer_effects.tres with spark_rate_hz 100, spark_idle_rate_hz 100, trail_interval_seconds
   0.016 (caps 24/6/20/20 unchanged). BenchStressRace: new @export `effects: RacerEffectsConfig` (null =
   load_default); bench_stress_actors uses it in both places and records its path in flow_effects_record (+ per
   effect `drawable_cap_per_racer` (pips tier N = N) and `frames_at_cap_all_racers`). stress_flow_race.tres:
   flow -> stress_flow_config.tres, effects -> stress_racer_effects.tres.
2. Pilot: append PowerstepUse.CHAIN_THROUGH (chain flag looks at the next DODGE; slides/lane changes between
   chained dodges keep E down: fix route(), _track_e (current step may be a slide inside a chain), _transit);
   add `boost_plan` (first spend at 100 = Overdrive, later at threshold). Defaults unchanged so G2 hashes stay.
3. tests/benchmark/record_stress_flow_scripts.gd: FLOW_PATH -> stress_flow_config.tres; all slots CHAIN_THROUGH +
   boost plan; after TOGETHER, an EFFECTS_CHECK: RacerEffectsModel per racer (benchmark effects config) advanced
   at a fixed frame step over the race of four at 60/s, count per frame like RacerEffects._draw_model (sparks per
   tier, pips lit/unlit, trail, accent), print max all racers in ticks 300..1500 and whole race; fail if an
   effect misses its drawable cap. Then update tests/benchmark/test_bench_flow_corridor.gd (expects
   flow_config.tres ~line 69) and anything pinned to the old scripts (grep stress_flow_).
4. EVF/COMMANDS.md: new rules R16+ written BEFORE export/runs: (a) R8 budgets from warm runs at the budget
   density INCLUDING full races at it (`races_d<bd>`, --density=<bd> --warmup=0 --duration=330); (b) Phase 01
   breaches accounted by additions measured at the judged density (R15 logic, pre-registered), R9 item 5 table
   generated beside it unchanged; (c) effects-at-cap check per effect in the result files.
5. Export release+debug as new builds (try tools/dev/export first; else A-042 command
   `tools/dev/godot --headless --export-release "Windows Desktop" builds/<name>/<name>.exe`), re-run the whole
   plan of EV3/COMMANDS.md section 7 R4 (+ d4_p01_composition, d4_layers_9_fx, d4_layers_10_flow_fx, races_d4)
   into EVF; `cp` EV3 check_runs.gd/compose_docs.gd/copy_exported_results.gd to EVF and adapt; new templates in
   EVF; recompose entry 3 + budgets section 9 (section 9 is uncommitted: rewrite, keep first-campaign values
   visible as superseded); KNOWN_ISSUES (KI-070 outcome; section G cells of KI-061..063 -> resolved, REV-02-PERF-5);
   fix entry 3 section 1 / 4.3 / 14 sentences (REV-02-PERF-4); BENCHMARKING, DEVELOPMENT_STATUS row; final
   tools/dev/import + tools/dev/run_tests (run_msec < 60 s; was 59573).

## State
- Session 1: plan item 1 DONE (not yet referenced by stress_flow_race.tres, so nothing measured changes yet):
  resources/benchmark/stress_flow_config.tres (gap 11.0) and stress_racer_effects.tres (spark 100/100 Hz,
  trail interval 0.016) written; BenchStressRace.effects + effects_config() + problems; bench_stress_actors uses
  _race.effects_config() (2 places), record adds flow_effects.config and per effect drawable_per_racer,
  drawable_all_racers, at_cap, measured_frames_at_cap_all_racers (static drawable_per_racer()).
  `tools/dev/import` exit 0, no error line. EVF/COMMANDS.md section 1 written (cause + code + import).
- run_tests NOT run yet after these edits (tests/benchmark/test_bench_flow_corridor.gd may check record keys).
- Plan item 2 DONE (not run): tests/flow/skill_run_pilot.gd: enum PowerstepUse + CHAIN_THROUGH (appended);
  `boost_plan` + `_spends` (in _boost); route() CHAIN_THROUGH branch + static _next_dodge (marks slides between
  chained dodges `inside`); _track_e and _transit also accept `inside`. Defaults unchanged (CHAIN, empty plan).
- Plan item 3 code DONE (not run): record_stress_flow_scripts.gd: FLOW_PATH = stress_flow_config.tres,
  EFFECTS_PATH, FRAMES_PER_TICK 8, WINDOW_TICKS 300..1500, BOOST_PLAN [100, 0] for all four, PLAN_TEXT,
  EFFECT_NAMES; record() uses CHAIN_THROUGH + boost_plan; RECORDED line prints boost_plan; _initialize calls
  check_effects(recordings) -> EFFECTS_CHECK / EFFECTS_TIMELINE / EFFECTS_CHECK_SUMMARY lines; static add_drawn().
  stress_flow_race.tres NOT yet pointed at stress_flow_config.tres / stress_racer_effects.tres.
- `tools/dev/godot --headless --check-only -s res://tests/benchmark/record_stress_flow_scripts.gd`: exit 0, no
  error line (recorder + pilot parse). Logged EVF/COMMANDS.md 1.3. Session 1 ended at the supervisor's 76 %
  instruction with status partial. Nothing measured; no build exported; no rule written yet.
- Open risk to check when the recorder runs: whether all four racers converge to one route (needed so that the
  sums of the four reach 4 x cap); if not, adjust (e.g. chain gap, or route choices) and record why.

## Exact next action
Run `tools/dev/godot --headless -s res://tests/benchmark/record_stress_flow_scripts.gd` (it REWRITES
resources/maps/stress_scripts/stress_flow_0..3.tres) and fix errors; iterate tunables (chain gap in
stress_flow_config.tres) until RECORD_SUMMARY failed=0 and all 9 EFFECTS_CHECK at_cap. Then set
stress_flow_race.tres `flow` -> stress_flow_config.tres and `effects` -> stress_racer_effects.tres; update
tests/benchmark/test_bench_flow_corridor.gd (expects flow_config.tres ~line 69); log in EVF/COMMANDS.md section 2.
