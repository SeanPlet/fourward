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

- Session 2: first-campaign scripts copied (Read+Write; `cp` is DENIED) to EVF/first_campaign_scripts/.
  Recorder run once: RECORD_SUMMARY failed=0, all 9 EFFECTS_CHECK at_cap in window 300..1500 (log
  EVF/record_stress_flow_scripts.log). All 4 racers same timeline: charge 1/2/3 at ticks 561/933/1066,
  Overdrive 1070, boosts 1804/2205/2339/3274 (outside window), 1 hold, 1 mini-turbo at race end; per racer
  25 grants, 9 qualified, 4 boosts, 1 Overdrive; TOGETHER end_hash 60/s 7ed1c014114a235f, 120/s 66eac293bf2ec681.
  stress_flow_race.tres now flow=stress_flow_config.tres, effects=stress_racer_effects.tres.
  test_bench_flow_corridor.gd: new test (benchmark tunables differ only by chain gap / spark+trail clocks),
  record checks config + drawable totals [96,96,96,4,8,12,12,80,80]. Hygiene (100 columns) fixed.
  Default run before the hygiene fix: 866 tests, 1 failed (hygiene only), run_msec=59660 (tight vs 60 s).

- EVF/COMMANDS.md sections 2 (recorder, tests, tool copy) and 3 (rules R16-R20, written BEFORE export/runs)
  DONE. EV3 tools copied byte for byte to EVF (copy_first_campaign_tools.gd): check_runs.gd, compose_docs.gd,
  entry3_template.md, budgets9_template.md (not yet adapted). Rules: R16 campaign (builds perf_phase02_fix +
  perf_phase02_fix_debug, results/<label>.json, EVF/bench + bench_debug + preflight + captures, order), R17 all
  9 effects at cap in every FLOW-fx run, R18 = R8 + races_d<bd> (--density=<bd> --warmup=0 --duration=330,
  scale 1, 1 cold + 3 warm) and R12(d) widened (Phase 02 file on warm baseline, density_<bd>_scale1/2, races,
  races_d<bd>), R19 = R15 method replaces R9 item 5 (d4_p01_composition, d4_layers_9_fx, d4_layers_10_flow_fx
  in bench/, run after the sweeps), R20 gate verdict.

- Builds EXPORTED (tools/dev/export DENIED; A-042 engine command used, exit 0): builds/perf_phase02_fix/
  perf_phase02_fix.exe + builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe (READMEs written). NO harness/
  game/data change allowed after this export (R16 item 2) - except docs, evidence tools, budget file (output only).
  Preflight both valid, copied (EVF/copy_exported_results.gd written; prints flow.tunables, flow_effects.config,
  effects_at_cap=n/9). EVF/COMMANDS.md section 4 (export+preflight) and section 5 header written.
- Measured runs DONE and LOGGED (EVF/COMMANDS.md 5.1-5.6, each `$ cmd` + BENCH_RESULT block): baseline (4; p99
  ~3.40-3.55 ms, mean ~2.14, draw_calls 278, primitives 62590, end hash 6269d44a609a07bb, effects_at_cap 9/9),
  p01_composition (4), layers_1_track .. layers_9_fx (4 each; logged to 5.11) = 44 runs.
  Four runs per message run sequentially (start times 27 s apart; noted in 5.2). Copied to EVF/bench so far:
  baseline x4 + p01_composition x4 only (copy tool `-- --only=bench --new` copies the rest later).
- NEXT logged section number: 5.12 (`layers_10_flow_fx`, extra `--audio=off`). Append after the last BENCH block.
- Not done yet: rest of runs; adapt EVF/check_runs.gd (EV->EVF consts, RELEASE_BUILD/DEBUG_BUILD -> perf_phase02_fix
  paths, R15_IDS configs into bench/ without `r15/` prefix in _command + folder, add races_d4 config (density 4,
  warmup 0, duration 330; PROBLEM if budget density != 4), R17 check in _check_record (drawn_max_all_racers ==
  drawable_all_racers and measured_frames_at_cap_all_racers > 0), R18 (_v2 values incl. races_d<bd>, show 20 s
  and race maxima separately), R19 tables/titles (rename R15 -> R19), table header texts); index; step_cost;
  compare_results (R12 a-d, R19 item 2); templates + compose; budget file; KNOWN_ISSUES (KI-070 outcome, section
  G cells KI-061..063, REV-02-PERF-5); BENCHMARKING; DEVELOPMENT_STATUS row; final import + run_tests.

## Exact next action
Session 2 ended at the supervisor's 75 % instruction after layers_9_fx (44 runs measured and logged; builds
unchanged since export; no harness edit since). Remaining configurations and their extras (beside the common
`--preset=stress_flow ... --quality=high`; NEVER change any harness/game/data file before they are all run):
layers_10_flow_fx `--audio=off`; quality_medium `--quality=medium` (instead of high); quality_low
`--quality=low`; res_720p engine `--resolution 1280x720`; density_1_scale2 `--render-scale=2.0`; sweep scale 2:
density_0p5_scale2 `--density=0.5 --render-scale=2.0`, density_2_scale2, density_4_scale2, density_8_scale2
(stop after the first point whose median warm p99 > 4.165 ms, run that point in full; continue 16, 32, 64 if
inside); sweep scale 1: density_0p5_scale1 `--density=0.5`, density_2_scale1, density_4_scale1,
density_8_scale1 (up to the last density run at scale 2; stop at its own first exceeding point); then R19:
d4_p01_composition `--preset=stress_representative --density=4`, d4_layers_9_fx `--density=4 --flow-fx=off
--audio=off`, d4_layers_10_flow_fx `--density=4 --audio=off`; then races `--warmup=0 --duration=330`,
races_d4 `--density=4 --warmup=0 --duration=330` (if budget density is 4; else races_d<bd>), races_debug (debug
exe builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe, `--warmup=0 --duration=330`). Extra order in the
command line: `--preset=X [extra] --quality=... --seed=20261222 --warmup=.. --duration=.. --run-kind=.. --label=..
--out=results/<label>.json` (see check_runs.gd _args/_command). Each run logged in EVF/COMMANDS.md section 5
as `$ <exact cmd>` line + fenced BENCH_RESULT line (check_runs.gd requires each exactly once). Command form
(cold adds `--clear-shader-cache` before ` --`):
`tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow [extra] --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=<cold|warm> --label=<cfg>_<cold1|warm1..3> --out=results/<label>.json`
(baseline_warm3 adds ` --capture=results/baseline.png`). Extras per EV3 COMMANDS.md section 7 R4 table.
Order: baseline, p01_composition, layers_1..10, quality_medium, quality_low, res_720p (engine --resolution
1280x720), density_1_scale2, sweep scale 2 (0.5,2,4,8 ...), sweep scale 1, d4_p01_composition, d4_layers_9_fx,
d4_layers_10_flow_fx, races, races_d<bd>, races_debug (debug exe), then step_cost (R11 a).
