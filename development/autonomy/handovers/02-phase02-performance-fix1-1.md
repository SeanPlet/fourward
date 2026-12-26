# Handover: 02-phase02-performance-fix1-1 (repair of REV-02-PERF-1..5)

EV3 = development/autonomy/evidence/02-phase02-performance (first campaign; keep its files; only COMMANDS.md,
check_runs.gd, entry3_template.md of EV3 are writable). EVF = development/autonomy/evidence/02-phase02-performance-fix1-1
(this repair: new COMMANDS.md, runs, tables, scripts). Review: development/autonomy/reviews/REV-02-phase02-performance-1.json.

**SESSION 9 STARTS AT "## SESSION 8 END STATE" (search for it; it lists the exact remaining edits of check_runs.gd
and the order of the rest). Campaign 2 is fully measured and logged; only tools, budget file, documents remain.**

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

- Session 3: runs measured + LOGGED in EVF/COMMANDS.md 5.12-5.17: layers_10_flow_fx, quality_medium, quality_low,
  res_720p, density_1_scale2, density_0p5_scale2, density_2_scale2, density_4_scale2 (all valid, exit 0).
  FINDING: density_4_scale2 warm p99 4.384/4.202/4.173 -> median 4.202 > 4.165 = R9 item 3 BREACH (first
  campaign 4.131). Scale-2 sweep ends at density 4 (R7); budget density = 2 if scale-1 0.5/2 stay inside.
  FLOW effects at caps cost (density 1): p99 layers_10 3.32 - layers_9 2.675 = +0.645 ms (first campaign +0.307),
  mean +0.443 ms while render cpu_ms +0.046 and gpu_ms ~0 -> cost is main-thread script work (effects update).
  Decision pending: fix inside scope (update rules of scripts/racers/racer_effects*.gd; then re-export + repeat
  EVERY run, R16 item 2) or record gate blocked. Investigate cost first (read racer_effects.gd).

- DECIDED (session 3): finish the pre-registered campaign unchanged (no harness/game change, no re-export), then
  record the gate BLOCKED by R9 item 3 (R20) and report partial; propose a follow-up fix task. Reason: diagnostic
  (EVF/COMMANDS.md 5.18, 3 warm runs d4 scale2 --flow-fx=off, files in EVF/diag/, label diag_*, logged as
  `DIAG_RESULT (printed as BENCH_RESULT)` so check_runs skips them): p99 4.019 vs 4.202 with FLOW fx, GPU +0.11 ms
  -> at scale 2 the frame is GPU-bound, a CPU-side effects optimisation would not fix it. copy tool gained source
  results/diag -> diag/.
- Scale-1 sweep DONE (5.19): 0.5 (3.361), 2 (3.336), 4 (4.041, noisy warm runs 3.733-4.305) all inside.
  Budget density = 2 -> R18 races_d2 (`--density=2 --warmup=0 --duration=330`), Phase 02 budgets from
  density_2_scale1/2 + races_d2 warm runs.

- R19 runs DONE + logged (5.20). races (cold1, warm1..3) DONE + logged (5.21; race = 3802 ticks, noted).

- races_d2 (cold1, warm1..3) DONE + logged (5.22).

- races_debug (cold1, warm1..3) DONE + logged (5.23). ALL rendered runs of the plan DONE (no invalid run).

- step_cost DONE + logged (EVF/COMMANDS.md section 6; EVF/step_cost.log; four_flow 60/s 156.65 us/step).

- Copy (118 files identical) + index (bench 108 valid, 27 warm configs; bench_debug 4) DONE, logged section 7.

## check_runs.gd adaptation plan (read lines 1-838 in session 3; NOTHING edited yet; file = byte copy of EV3's)
- Header comment: repair campaign (108 bench + 4 bench_debug; R16-R20 of EVF/COMMANDS.md section 3; diag/ ignored).
- const EV -> "res://development/autonomy/evidence/02-phase02-performance-fix1-1" (STEP_LOG follows EV);
  RELEASE_BUILD -> "tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe", DEBUG_BUILD ->
  ".../perf_phase02_fix_debug/perf_phase02_fix_debug.exe".
- SWEEP -> [0.5, 1.0, 2.0, 4.0] (scale-2 first exceeding = 4; scale 1 ends at 4); _decide calls
  `_sweep_end(2.0, SWEEP, 64.0)` (ok: exceeding at last point) and `_sweep_end(1.0, SWEEP, SWEEP[-1])` (ok).
- ENTRY2_PAIRS: drop the two density_8 pairs (no density 8 in this campaign).
- R15_IDS/R15_FOLDER: R19 files are in bench/ -> _read_run folder "bench" (drop R15_FOLDER use); _command: drop
  the `"r15/" if config["r15"]` prefix (R19 commands write results/<name>.json). Rename R15 texts -> R19
  (DECISION R15 -> DECISION R19, comments, table titles in _r15_tables ~line 1313).
- _build_configs: add after races: `_add_config("races_d2", FLOW_PRESET, "--density=2", ALL_LAYERS, on, "high",
  "1920x1080", 2.0, 1.0, DENSITY_HASHES["2"], 0.0, 330.0)`; order irrelevant (timeline sorts). In _decide: PROBLEM if
  _budget_density != 2.0 ("R18: races_d<bd> ran at 2"). DENSITY_HASHES 8 entry may stay.
- _decide R18: _v2 = max over warm runs of density_<bd>_scale1 + density_<bd>_scale2 + races_d2 (now only 20 s
  runs); also keep _v2_20s (6 runs) and _v2_races (3 races_d2 runs) dicts for section 9 columns; print BUDGET_V2.
- _check_record (line ~451, flow_fx block): add R17: for each EFFECTS name, `drawn_max_all_racers` ==
  `drawable_all_racers` and `measured_frames_at_cap_all_racers` > 0, else PROBLEM "R17: effect X not at its cap".
  Also record flow_effects.config == res://resources/benchmark/stress_racer_effects.tres and flow.tunables ==
  res://resources/benchmark/stress_flow_config.tres for FLOW-preset runs with simulation.
- Add R20 verdict print: `DECISION R20 gate=<passed|blocked> r17=<ok> r9_items_1_4=<...> r19=<...>`; R9 item 3
  breach = any sweep point <= 4 at either scale exceeding (density_4_scale2 here) -> gate blocked.
- _check_logged_headline only counts lines starting "BENCH_RESULT " -> the DIAG lines are skipped (good).
- Still to read: lines 838-1720 (_tables, _flow_tables, _decision_table, _budget_tables, _r15_tables, race
  tables, _simulation_tables (STEP_LOG vs STEP_LOG_01 and EV3's step log as "first campaign"?), _entry2_tables,
  _check_phase02_file, _check_document). Keep edits minimal; tables for entry 3 come from this.
- Results to expect: p99 medians baseline 3.475, layers_5 1.692, layers_9 2.675, layers_10 3.32, d1s2 4.002,
  d2s2 4.096, d4s2 4.202 (exceeds), d4s1 4.041; budget density 2.

## Session 3 end state (supervisor 75 %)
- check_runs.gd ADAPTED (all items of the plan above done; parse check exit 0) and run once (EVF/COMMANDS.md
  section 8): R6 1.783 confirmed; R7 budget density 2; BUDGET_V2 voices_max 5 (20 s 4, races 5); R9_5 61/10;
  R19 breach_stands (density_4_scale1_warm2 p99 4.305 > 4.165, p99 not additive); R20 gate=BLOCKED (R9.3
  density_4_scale2 4.202 + R19). No R17 problem. EVF/tables.md exists (from that run; rerun after the edits).
- Expected PROBLEMs until regenerated: Phase 02 budget file voices_max 4 (must become 5 by R18) and document rows.

## Session 4 progress
- check_runs.gd rerun (exit 1: only the document rows of the first campaign + voices 4 vs 5). Then: budget file
  rewritten (density 2, voices_max 5, R18 text, EVF files); test_bench_budget_phase02.gd "density 4" -> "density 2".
- check_runs.gd edits (display only, no verdict): `_shown`/`_added` (p99 rows printed 4.305 as "4");
  "Runs against the budget files" Phase 01 rows = p01_composition, d4_p01_composition, baseline,
  density_4_scale1, density_4_scale2 (R12 b + R19 item 2). NOT rerun since these edits.
- EVF/compare_batch.gd written + run: 35 runs (R12 a 2, b/R19.2 15, c 3, d/R18 15) -> EVF/compare_results.log;
  exit0=20 exit1=15 (all Phase 01 file) exit2=0; Phase 02 file OK on all 15 (voices 5). Direct tool runs:
  races_d2_warm1 vs Phase 02 OK (exit 0); density_4_scale1_warm2 vs Phase 01 BREACH 11 (p99 4.305) exit 1.
  NOT yet logged in EVF/COMMANDS.md (next: section 9 "session 4").
- Probe of the default Phase 00 composition: `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn --
  --warmup=0.5 --duration=1 --label=probe_default --out=res://<EVF>/probe/probe_default.json` -> hash
  d95c160cd165c54f... (json line 326), simulation/hud/flow_fx/audio not_built. NOT yet logged in COMMANDS.md.
- Direct tool run R12 (a) baseline_warm2 vs EV2 baseline_warm2: identical to compare_results.log run 1 (exit 0).
- EVF/entry3_template.md WRITTEN (session 4; full new prose, gate BLOCKED, sections 1-15 + 1.1 first campaign).
  It still holds 5 inline placeholders to fill from the next check_runs output: {{RUN_INTEGRITY}} (section 1
  Runs), {{SAME_MACHINE}} (section 2), {{RUN_WINDOW}} and {{MIN_GAP}} (section 3), {{PHASE02_CHECK}} (10.3).
  Also fix in 10.1 "Two of them were run again" -> "Three of them (runs 1, 13 and 33 of the log)".
- EVF/budgets9_template.md NOT yet rewritten (still the first campaign's: R15, density 4, voices 4, 1.310 ms):
  rewrite for: R16-R20, build perf_phase02_fix, 112 runs, R6 1.783 (bound 1.934, 2.382 reserve), budget density 2
  (d2s2 inside by 0.069, d4s2 exceeds by 0.037 = R9.3 breach, gate BLOCKED), table title "The quantities that
  Phase 02 adds (R18): largest value of the warm runs at the budget density 2", voices 5 (20 s 4, races 5),
  files EVF/bench density_2_scale1/2 + races_d2 warm1..3, 9.8 first campaign superseded (prose only: tables must be
  rows of EVF/tables.md). Keep {{TABLE}} lines with exact titles of EVF/tables.md.
- compose_docs.gd of EVF: still EV = EV3 path! Change const EV to EVF path (and header comment) before running.

## Session 4 end state (supervisor 76 %; status partial)
- DONE after the 72 % note: budgets9_template.md rewritten (R16-R20, density 2, voices 5, gate blocked, 9.8
  first campaign); compose_docs.gd EV -> EVF; compose (1st); check_runs rerun: R6 1.783, R7 bd 2, BUDGET_V2
  voices 5, R9_5 61/10, R19 18/0 + 31/1 breach_stands, R20 gate=blocked, PHASE02_FILE_CHECK 23/23 equal,
  DOCUMENT_CHECK rows_not_in_tables=10 (all stale rows of the old tables.md, fixed by recomposing),
  RUN_WINDOW 2026-12-26T08:50:41..10:56:33, RUN_INTEGRITY files=112 problems=10 not_counted=0 log 112/112
  commands 112/112 same_machine 112/112 min_gap_between_runs_s=-0.198 (check tolerates -1.0 s; pre-existing
  rule; NOT examined: which pair, why; entry 3 now says so, sections 3 and 15). Placeholders filled; compose (2nd)
  exit 0 (PERFORMANCE_REPORT kept_equal true, 1417 lines; BUDGETS kept_equal true, 203 lines).
- DONE at the checkpoint after the structured output (status partial returned): check_runs after the 2nd compose
  -> exit 0, `DOCUMENT_CHECK tables_rows=557 found_in_entry_3=557 document_rows=623 budgets_section_lines=204
  rows_not_in_tables=0`, `RUN_INTEGRITY files=112 problems=0 not_counted=0 ... min_gap_between_runs_s=-0.198`,
  `CHECK_RUNS_OK`, R20 gate=blocked, PHASE02_FILE_CHECK 23/23.
- NOT done: EVF/COMMANDS.md section 9 log of session 4 (all commands above with outputs: check_runs x2, compare_batch,
  3 direct compare runs, probe, compose x2); KNOWN_ISSUES; BENCHMARKING; DEVELOPMENT_STATUS; import; run_tests.

## Session 5 progress
- `tools/dev/import` exit 0, no error line. check_runs rerun (exit 0, CHECK_RUNS_OK, R20 gate=blocked).
- check_runs.gd: display-only `RUN_GAP_SMALLEST` line (pair d4_p01_composition_cold1 -> _warm1, gap -0.198 s =
  whole-second resolution of run.started_utc); rerun exit 0. entry3_template.md: sections 3 and 15 sentences on the
  gap (explained, no longer "not examined"); KI-071 cited in section 14 item 1 and section 15; TESTING_GUIDE added to
  the list of updated docs in section 1. compose_docs.gd run once (exit 0; before the TESTING_GUIDE edit) -> MUST
  compose again + check_runs again at the end.
- DONE (session 5, supervisor 65 % checkpoint): EVF/COMMANDS.md section 9 written (9.1 session-4 edits, 9.2
  check_runs output incl. RUN_GAP_SMALLEST, 9.3 compare_batch 35 runs exit0=20 exit1=15, 9.4 three direct
  compare runs (EV2 baseline vs baseline_warm2 exit 0; races_d2_warm1 vs Phase 02 file OK exit 0;
  density_4_scale1_warm2 vs Phase 01 file BREACH 11 exit 1), 9.5 probe hash d95c160cd165..., exit 0).
  entry3_template.md also lists docs/TESTING_GUIDE.md in section 1 (compose NOT yet rerun after that edit).
- KNOWN_ISSUES DONE so far: header note of the repair (count 6/9/34 OPEN/22 resolved = 71; names KI-071 new,
  KI-070 resolved, G labelled snapshot, KI-022/023/027/029/043/064/066/069 one sentence each); KI-022, KI-023,
  KI-027, KI-029 sentences appended.
- KNOWN_ISSUES STILL TO DO: KI-043 (repair race runs: >33 ms 33.285/39.155/45.104 release races_cold1/warm1/warm3,
  33.724 races_debug_warm1, 34.962 races_d2_warm3; none >50; no restart/20 s run >33); KI-064 (FLOW race now
  flow=resources/benchmark/stress_flow_config.tres (only powerstep_chain_gap_seconds 11.0 differs), effects=
  stress_racer_effects.tres; test test_the_benchmark_tunables_change_only_the_chain_gap_and_the_effect_clocks; stays
  OPEN for stress_race.tres + latency_cost.gd); KI-066 (repair: no default run before its first change; tree before =
  first campaign 59573; 59660 on the way (866 tests, 1 hygiene fail, fixed); final = next run_tests); KI-069 (R19
  replaces R15: d4_p01 18/0, density_4_scale1 31/1 p99 4.305 -> breach stands, gate blocked KI-071; first-campaign
  "no breach" superseded); MOVE KI-070 row from section C to E (resolved: R18 incl. races_d2, voices 5, 15 runs OK
  vs Phase 02 file, EVF COMMANDS 3 + 9.3; remains: voices beyond 5 unverified); NEW KI-071 row in section C (gate
  blocked: R9.3 d4s2 4.202 (4.173-4.384) > 4.165; diag without FLOW fx 4.019 (~0.18 ms p99, ~0.11 GPU); R19 p99
  density_4_scale1_warm2 4.305; unblock: task lowering cost of FLOW fx at caps under proxy, keep hashes, re-export,
  repeat every run by R16-R20, or gate review; owning Phase 02); KI-061 (E: repair 15,776 bytes, steps 13,724 then
  684/708/660, race 6 -241,312), KI-062 (E: repair 96 files with train, 12 one tick after (8 release, 4 debug)
  0.000000-0.000007 m), KI-063 (E: entry 3 section 12 of the repair names the build); section G: dated-snapshot
  note under the heading + header "Status on 2026-12-25" (do NOT rewrite rows; section H says rows not rewritten);
  section H row for the repair (opened KI-071; closed KI-070; changed the list above).
- UPDATE (later in session 5): KNOWN_ISSUES COMPLETE (all items above done: KI-043/064/066/069 sentences, KI-070
  moved to E, KI-071 in C, KI-061..063 E sentences, section G snapshot note + header "Status on 2026-12-25",
  section H row). `tools/dev/run_tests` run once: exit 0, `TESTS_SUMMARY suites=118 tests=866 failed=0`,
  `run_msec=59773`, TESTS_LONG held_back=16 (log it in COMMANDS.md section 10).
- BENCHMARKING DONE (session 5): one dated bullet "Repair `02-phase02-performance-fix1-1`" appended at the end of
  section 16.13 (benchmark tunables, `effects` field, CHAIN_THROUGH + boost plan, 3802 ticks, R17 record keys,
  voices 5). Session 5 ended at the supervisor's 75 % instruction (status partial).
- EXACT NEXT ACTION (session 6), in this order: (1) TESTING_GUIDE: append a paragraph after the one of task
  `02-phase02-performance` (line ~240-252): repair run times (tree before = 59573; 59660 on the way, hygiene fail
  fixed; final 59773, 118 suites, 866 tests, failed=0, held_back=16; one new test in test_bench_flow_corridor.gd,
  suite 331 ms; no saving; KI-066). (2) DEVELOPMENT_STATUS: append a NEW row `02-phase02-performance-fix1-1` after
  the `02-phase02-performance` row (line ~340; do not rewrite that row): what exists (repair of REV-02-PERF-1..5:
  benchmark tunables, effects at caps R17, rules R16-R20, new builds perf_phase02_fix(+_debug), 112 runs, entry 3
  rewritten, budgets section 9, budget file voices 5 density 2, KNOWN_ISSUES KI-070 resolved/KI-071 new, section G
  snapshot note, BENCHMARKING bullet); commands; results (gate BLOCKED: R9.3 d4s2 4.202>4.165, R19 p99 4.305;
  R6 1.783; budget density 2; baseline p99 3.475; Phase 02 file 15/15 OK; probe d95c160cd165; run_msec 59773);
  evidence EVF; unverified (lower-spec/midrange unverified KI-003/004, cost split of FLOW fx under proxy, voices >5,
  cues heard KI-007, RAM release KI-027, not reviewed). (3) `tools/dev/godot --headless -s
  res://development/autonomy/evidence/02-phase02-performance-fix1-1/compose_docs.gd` (template changed: TESTING_GUIDE
  in section 1 list) then check_runs.gd (expect CHECK_RUNS_OK, DOCUMENT_CHECK rows_not_in_tables=0). (4)
  `tools/dev/import`, `tools/dev/run_tests`, `git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md
  docs/PERFORMANCE_REPORT.md project.godot export_presets.cfg` (expect 204 0 / 1442+ 1 / nothing). (5) EVF
  COMMANDS.md section 10: session 5 import (exit 0, no error line), run_tests output summary (above), KNOWN_ISSUES/
  BENCHMARKING edits, compose/check_runs/import/run_tests/git diff of session 6. (6) Return status partial (gate
  BLOCKED by R9.3 + R19, KI-071) with the follow-up task proposal (lower cost of FLOW fx at caps under the proxy;
  re-export; repeat every run by R16-R20).
## Session 6 progress (decision kept: gate BLOCKED, report partial + follow-up proposal)
- `tools/dev/import` exit 0, no error line. `tools/dev/run_tests`: exit 0, suites=118 tests=866 failed=0,
  held_back=16, run_msec=59846 (0.154 s below 60 s). test_times.gd (02-test-time-budget tool) ->
  EVF/test_times_session6.txt: run_msec=59708, sum 55016; the repair's new test costs 3 ms (margin = KI-066).
  `tools/dev/run_tests -- --long`: exit 0, suites=118 tests=882 failed=0, held_back=0 included=16, run_msec=106496.
  No test reads TESTING_GUIDE/DEVELOPMENT_STATUS/KNOWN_ISSUES/BENCHMARKING/REPORT/BUDGETS (grep: comments only).
- DONE (session 6): TESTING_GUIDE paragraph (after the 02-phase02-performance one); KI-066 row sentence + section H
  row (59773 and 59846); DEVELOPMENT_STATUS new row 341 (first-campaign row 340 untouched); compose_docs.gd (exit 0,
  REPORT kept_chars=142748 kept_equal=true composed_lines=1422; BUDGETS 203 lines) then check_runs.gd (exit 0,
  CHECK_RUNS_OK, DOCUMENT_CHECK 557/557 rows_not_in_tables=0, R20 gate=blocked); git diff numstat BUDGETS 204 0,
  REPORT 1442 1, project.godot/export_presets.cfg not listed; `git diff HEAD -U0 -- docs/PERFORMANCE_REPORT.md`
  output persisted outside the repo (reading it denied): first hunks `@@ -9 +9,2 @@` and `@@ -1458,0 +1460,1440 @@`
  -> 2+1440 = 1442, so only two hunks; entry 2 body unchanged. Viewed captures/baseline.png (tick 360 frame).
- DONE (session 6): EVF COMMANDS.md section 10 written (10.1 session 5; 10.2 import, run_tests 59846,
  test_times 59708, --long 106496; 10.3 docs, compose, check_runs, git diff numstat + -U0 hunks).
- FINAL CHECK DONE after the last document edit (session 6): `tools/dev/import` exit 0, no error line;
  `tools/dev/run_tests` exit 0, suites=118 tests=866 failed=0, held_back=16, run_msec=59525
  (since_engine_start 59715), slowest test_recorded_scripts 5394; only the 3 deliberate probe ERROR blocks.
- Read-only finding for the follow-up (no file changed): scripts/racers/racer_effects.gd _draw_model (lines
  120-184) makes 2 RenderingServer calls (set_instance_transform + set_instance_color) and several model getter
  calls per live particle per racer per frame; materials already unshaded, alpha, cull off; cast_shadow already
  OFF (line 225). Candidate: one PackedFloat32Array per MultiMesh per frame via `MultiMesh.buffer` (exists in 4.8:
  .godot/engine_docs/doc/classes/MultiMesh.xml line 87). GPU part under the proxy not separated (KI-006).
- DONE (session 6, at the 65 % checkpoint): EVF COMMANDS.md 10.4 (final check: import exit 0; run_tests exit 0,
  866 tests failed=0, run_msec=59525) and 10.5 (read of racer_effects.gd for the KI-071 follow-up; at most 67 live
  instances per racer of 124 made; ~536 instance calls per frame at the caps; MultiMesh.buffer candidate).
- DONE: 59525 added to DEVELOPMENT_STATUS row 341, TESTING_GUIDE repair paragraph, KI-066 sentence and the
  section H row. ALL WORK OF SESSION 6 DONE; only the structured output (status partial) remains.
- (done) EXACT NEXT ACTION: (1) add 59525 to DEVELOPMENT_STATUS row 341 ("twice" -> "three times on the final tree",
  "`59773` and `59846`" -> "`59773`, `59846` and `59525`"), to the TESTING_GUIDE repair paragraph and to the
  KI-066 sentence + section H row of KNOWN_ISSUES (documents only; no suite reads them, no rerun needed);
  (2) return structured output: status partial, gate BLOCKED (R9 item 3 + R19, KI-071), proposed follow-up task.
- (superseded) NEXT (remaining, small): log the final check as EVF COMMANDS.md 10.4; add 59525 to DEVELOPMENT_STATUS row 341
  ("three times on the final tree"), TESTING_GUIDE repair paragraph and KI-066 sentence; then return status
  partial (gate BLOCKED by R9 item 3 + R19, KI-071) with proposed follow-up task (lower FLOW-effects cost at caps:
  batched MultiMesh buffers + separate the GPU part; re-export both builds; repeat every run by R16-R20).
- If the supervisor starts session 7 of THIS task: nothing of the measurement or documents remains; the only way
  to "complete" is the KI-071 fix inside scope (scripts/racers/racer_effects*.gd, assets/effects/**), keeping
  every pinned hash and tests/racers/test_racer_effects.gd results, then NEW rules (R21+) written before a NEW
  export (new build names) and every run of R16-R20 repeated into a new folder section; entry 3 recomposed.

- (old) THEN: BENCHMARKING (section 16.13: benchmark tunables of the FLOW race + R17 record fields drawable_per_racer,
  drawable_all_racers, at_cap, measured_frames_at_cap_all_racers, flow_effects.config); TESTING_GUIDE paragraph
  (repair run times); DEVELOPMENT_STATUS new row `02-phase02-performance-fix1-1` (gate BLOCKED; do not rewrite the
  first-campaign row); compose_docs.gd + check_runs.gd (expect CHECK_RUNS_OK, DOCUMENT_CHECK rows_not_in_tables=0);
  tools/dev/import; tools/dev/run_tests (<60 s); `git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md
  docs/PERFORMANCE_REPORT.md project.godot export_presets.cfg` (was 204 0 / 1442 1 / nothing); log all in EVF
  COMMANDS.md section 10; return status partial (gate blocked), propose follow-up task.

## Exact next action (from session 4, at 72 % context; items 1-3 DONE except the final check_runs)
1. Rewrite EVF/budgets9_template.md (see above). 2. compose_docs.gd: const EV -> EVF. 3. Run compose_docs.gd
(tables.md of the last check_runs run, before the p99 display fix), then check_runs.gd (regenerates tables.md;
read RUN_INTEGRITY/RUN_WINDOW/min gap/same_machine/PHASE02_FILE_CHECK), fill the 5 placeholders, compose again,
check_runs again -> DOCUMENT_CHECK rows_not_in_tables=0, CHECK_RUNS_OK expected (exit 0) unless a gate PROBLEM.
4. Log EVF/COMMANDS.md section 9 (session 4: check_runs reruns, budget file, display fix, compare_batch 35 runs +
3 direct runs, probe, compose, DOCUMENT_CHECK). 5. KNOWN_ISSUES: KI-070 resolved (voices 5 by R18,
REV-02-PERF-1); new KI: Phase 02 performance gate BLOCKED (R9.3 d4s2 4.202 > 4.165; R19 p99 row; diag 5.18);
section G cells of KI-061..063 -> resolved (REV-02-PERF-5); BENCHMARKING (benchmark tunables of the FLOW race,
R17 record fields); DEVELOPMENT_STATUS row (gate blocked). 6. tools/dev/import, tools/dev/run_tests (run_msec <
60 s), `git diff HEAD --stat -- project.godot export_presets.cfg` empty. 7. Report status partial (gate blocked),
propose follow-up task (lower GPU cost of FLOW effects at caps under the proxy; re-export; repeat every run).
(Old, session 4 start) 1. Rerun check_runs.gd (tables.md). 2. Rewrite resources/benchmark/budget_phase02_flow_additions.json
from the BUDGET_V2 values (R18; voices_max 5; keep its format, look at the file first; tests/benchmark/
test_bench_budget_phase02.gd may pin values -> update). 3. Comparisons (EV3 COMMANDS.md section 14 forms):
R12 a (EV2 baseline_warm2 vs bench baseline_warm2 and p01_composition_warm2), b (Phase 01 file on warm runs of
p01_composition, baseline, density_4_scale1, density_4_scale2, d4_p01_composition), c (09 targets on baseline),
d (Phase 02 file on baseline, density_2_scale1/2, races, races_d2). 4. EVF templates (entry3_template.md,
budgets9_template.md) adapted, compose_docs.gd (EV->EVF), compose, DOCUMENT_CHECK. Gate = BLOCKED in entry 3 and
DEVELOPMENT_STATUS; KNOWN_ISSUES: KI-070 outcome (voices budget 5 from races_d2, REV-02-PERF-1), new KI for the
blocked gate (FLOW effects at caps: d4s2 4.202; diag 5.18), section G cells KI-061..063 (REV-02-PERF-5);
REV-02-PERF-4 sentences. 5. tools/dev/import + tools/dev/run_tests (run_msec < 60 s). Report partial/blocked.
(Old) Edit EVF/check_runs.gd per the plan above, run `tools/dev/godot --headless -s
res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd` -> EVF/tables.md, log as section 8
of EVF/COMMANDS.md. Then comparisons (R12 a-d + R19 item 2) with scripts/benchmark/tools/compare_results.gd (see EV3
COMMANDS.md section 14 for the exact command forms), then budget file + templates + compose + docs.
Earlier: R19 configs (log 5.20): d4_p01_composition `--preset=stress_representative --density=4`,
d4_layers_9_fx `--preset=stress_flow --density=4 --flow-fx=off --audio=off`, d4_layers_10_flow_fx
`--preset=stress_flow --density=4 --audio=off`; then races (5.21), races_d2 (5.22), races_debug (5.23, debug exe);
then step_cost (R11 a); then tools (copy --only=bench --new, index, check_runs adaptation), docs.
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

## SESSION 10 PROGRESS (last session; final status = blocked: gate BLOCKED by R9.3 d1s2, KI-071)
- KNOWN_ISSUES c2 sentences DONE: KI-022 (probe 2 + diag 6 + 96 runs 12:27:05-14:20:06 + 2 preflight), KI-023 (races
  c2), KI-027 (92 bench2 files 0/null), KI-029 (d0.5s2 4.094 inside 0.071; d1s2 4.221 exceeds 0.056; bd 0.5),
  KI-043 (7 frames >33 in 6 runs; mid-race 46.200 race 3 races_d0p5_warm2; impact sentence), KI-061 (E), KI-062 (E),
  KI-070 (E, bd 0.5, races_d0p5, 15/15). STILL TO DO: KI-066 sentence (needs final run_msec), header note line ~203
  (list all changed entries), section H second row, DEVELOPMENT_STATUS row 341, BENCHMARKING bullet, TESTING_GUIDE,
  import, run_tests, git diff numstat, COMMANDS.md 14.7, structured output (blocked + proposed tasks).
- import exit 0 (no error line); run_tests #1 exit 1: 866 tests failed=1 run_msec=59835 = hygiene 100 columns
  tests/benchmark/test_bench_budget_phase02.gd:31 (102 cols, session-9 edit) -> fixed (local `source` var, same
  checks); `run_tests -- --filter=tests/hygiene` showed it (7 tests failed=1, run_msec=8059). import again exit 0;
  run_tests #2 exit 0: suites=118 tests=866 failed=0 run_msec=59508 (since_engine_start 59698), held_back=16.
  NOT yet written to EVF (run_tests_session10.log) nor COMMANDS.md 14.7.
- DONE after that: EVF/run_tests_session10.log written; KI-066 sentence (59656, 59835 hygiene, 59508); KNOWN_ISSUES
  header note (c2 list) + section H second row; DEVELOPMENT_STATUS: c1 row 341 labelled (italic note at start of
  cell 3, not rewritten) + NEW c2 row 342; git diff numstat BUDGETS 208/0, REPORT 1397/1 (hunks @@ -9 +9,2 @@ and
  @@ -1458,0 +1460,1395 @@), project.godot/export_presets.cfg empty; HEAD 0f4f098. NEXT: BENCHMARKING 16.13 bullet c2
  sentence, TESTING_GUIDE repair paragraph c2 sentence, COMMANDS.md 14.7, return blocked.
- SUPERVISOR 65 % checkpoint. DONE since: BENCHMARKING 16.13 repair bullet c2 sentence + "Limits" bullet tier sentence
  corrected (Powerstep charge, not combo; REV-02-PERF-4; was uncommitted lineage text); DEVELOPMENT_STATUS row 340
  parenthetical cause corrected the same way (dated); TESTING_GUIDE c2 sentences (59656, 59835 hygiene, 59508, long
  106566); `tools/dev/run_tests -- --long` exit 0 suites=118 tests=882 failed=0 held_back=0 included=16
  run_msec=106566 (logged in EVF/run_tests_session10.log; added to KI-066 + DEVELOPMENT_STATUS row 342).
- SESSION 10 FINAL: EVF/COMMANDS.md 14.7 WRITTEN (registers, import x2, run_tests fail/hygiene/fix/pass 59508, long
  106566, git diff numstat + hunks, HEAD, outcome). ALL WORK DONE. Returned status=blocked (gate G6 BLOCKED by R9
  item 3, density_1_scale2 4.221 > 4.165, KI-071) with one proposed follow-up task; nothing left for this task.
- (done) EXACT NEXT ACTION: (1) append EVF/COMMANDS.md section 14.7 (session 10: KNOWN_ISSUES edits list, BENCHMARKING +
  DEVELOPMENT_STATUS + TESTING_GUIDE edits, import x2, run_tests 59835 fail -> hygiene filter -> fix -> 59508 pass,
  long 106566, git diff numstat 208/0 + 1397/1 two hunks, project files empty, HEAD 0f4f098; point to
  run_tests_session10.log). (2) return structured output status=blocked (kind other: gate G6 BLOCKED by R9.3
  density_1_scale2 4.221 > 4.165, KI-071; last session), proposed follow-up task + gate review.

## SESSION 9 END STATE (supervisor 76 %; status partial) - READ FIRST IN SESSION 10 (the last session)
- DONE + LOGGED (EVF/COMMANDS.md 14.1-14.6): check_runs adapted + run; budget file c2 text; compare_batch (29 runs,
  compare_results2.log); 3 direct tool runs; probe_default2 (d95c160cd165); entry3_template2.md +
  budgets9_template2.md; compose x2; final check_runs CHECK_RUNS_OK (DOCUMENT_CHECK rows_not_in_tables=0,
  RUN_INTEGRITY files=96 problems=0). docs/PERFORMANCE_REPORT.md entry 3 + BUDGETS section 9 are NOW campaign 2.
- KNOWN_ISSUES DONE (session 9, NOT logged yet): KI-071 description sentence "Second repair campaign ..." + Next
  step sentence; KI-069 sentence "Second repair campaign ..."; new dated header paragraph after the repair note
  (count unchanged 71).
- REMAINING (session 10, in order): (a) KNOWN_ISSUES KI-043 row (line 270): append sentence: c2 races: hitch50
  races_warm1 55.268 + races_debug_warm3 55.512 (race 1 start); mid-race 46.200 ms races_d0p5_warm2 race 3 (not
  first second; cause not measured); races_cold1 max 31.389; KI-061 row (E): c2 15,608-15,776 bytes; KI-062 row
  (E): c2 80 runs within 0.001 m incl. 13 stepping 1-2 ticks; section H: add row for the second campaign.
  (b) DEVELOPMENT_STATUS row 341 (own row): rewrite to c2 (builds perf_phase02_fix2, 96 runs, gate BLOCKED R9.3
  d1s2 4.221, budget density 0.5, baseline p99 3.193, R6 1.579, FLOW fx +0.381, Phase 02 file 15/15 OK, probe
  d95c160cd165, run_msec of final run). (c) BENCHMARKING section 16.13 repair bullet: add c2 sentence (fix2 builds,
  bench2/, budget density 0.5, compose from tables2.md). (d) TESTING_GUIDE repair paragraph: final run_msec.
  (e) tools/dev/import; tools/dev/run_tests (<60 s; test_bench_budget_phase02.gd changed: "budget density 0.5" +
  "builds/perf_phase02_fix2" in source - check it passes); `git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md
  docs/PERFORMANCE_REPORT.md project.godot export_presets.cfg`. (f) log EVF COMMANDS.md 14.7 (KNOWN_ISSUES and
  docs edits, import, run_tests, git diff). (g) return status partial: gate BLOCKED (R9.3 density_1_scale2,
  KI-071); propose follow-up (GPU part of FLOW items under proxy + rule on warm-run count for narrow margins;
  re-export; repeat runs) or gate review.

## SESSION 9 PROGRESS (read first in session 10)
- check_runs.gd items (a)(b) DONE (R19 item 3 title "not run", density-4 cells "not run", shown row dropped,
  ENTRY2_PAIRS + ["d4_p01_composition","density_4_scale1"], document problem text uses TABLES). Parse exit 0.
- check_runs.gd RUN 1 (campaign 2): exit 1 only by DOCUMENT_CHECK (353 stale rows of entry 3 c1); no other
  PROBLEM; tables2.md written (473 rows). DECISION R6 cost 1.579 bound 1.691 confirmed; R7 budget_density 0.5
  (scale2 last inside 0.5, first exceeding 1); BUDGET_V2 same values as c1 (voices_max 5: 20 s 4, races 5;
  instances 496; nodes 77); R9_5 30/0; R19 d4_p01 18/0, d4s1 0/0 outcome=no_phase01_quantity_grew;
  R20 gate=blocked (R9.3 density_1_scale2); PHASE02_FILE_CHECK 23/23 provisional=true.
- Budget file source/notes -> c2 (fix2, density 0.5, bench2 files; limits unchanged); test_bench_budget_phase02.gd
  checks "budget density 0.5" + "builds/perf_phase02_fix2". compare_batch.gd -> bench2, compare_results2.log:
  29 runs exit0=20 exit1=9 (Phase 01 file only) exit2=0; Phase 02 file OK 15/15. Direct runs: EV2 vs bench2
  baseline_warm2 exit 0 (p99 2.562 -> 3.1); baseline_warm2 vs Phase 01 BREACH 8 exit 1; races_d0p5_warm1 vs
  Phase 02 OK exit 0. ALL LOGGED in EVF/COMMANDS.md section 14 (14.1-14.4).
- check_runs.gd display fix: R19 outcome text when density_4_scale1 absent ("item 2: no Phase 01 quantity ...;
  item 3: no run to judge"). compose_docs.gd now reads tables2.md + NEW templates entry3_template2.md and
  budgets9_template2.md (c1 templates kept). Facts for prose: races_d0p5_warm2 has 2 frames >33 ms: race 1 start
  43.386 and race 3 MID-RACE 46.2 ms (not in first 1 s) -> KI-043 finding (no hitch budget exists: BUDGETS line
  85 is a definition only). races_cold1 max 31.389 (no hitch). KI-062 c2 table: debug 1 tick 4 runs, release sim
  on 1 tick 8 runs, 2 ticks 1 run, all within 0.001 m (80 runs with train). Proxy GPU differs between campaigns
  (c2 d1s2 GPU 2.8333/p99 4.221 vs c1 2.7763/4.002; diag_ki071 d4s2 4.064) -> machine-state variation, not
  examined (KI-029). captures2/baseline.png viewed (same scene as c1: Echo 4th, 065 km/h, tick 360).
- Probe rerun on current tree: `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5
  --duration=1 --label=probe_default2 --out=res://<EVF>/probe/probe_default2.json` exit 0, hash=d95c160cd165
  (json line 326 full d95c160cd165c54f...285ad), simulation/hud/flow_fx/audio not_built (lines 505-508). NOT logged.
- EVF/entry3_template2.md WRITTEN (full c2 prose, sections 1-15; R19 item 3 table NOT shown (no rows), prose says
  so). It has 4 inline placeholders to fill from check_runs output after the 1st compose: {{RUN_INTEGRITY}}
  (section 1 Runs), {{SAME_MACHINE}} (section 2), {{RUN_WINDOW}} (section 3 Order: write "All 96 scenes became
  ready between ... UTC on 2026-12-26 (`RUN_WINDOW`, the log section 14)."), {{MIN_GAP}} (section 3 checks: the
  RUN_GAP_SMALLEST pair + value; explain whole-second started_utc if negative). Verified: batch run 1 lines ==
  direct run (compare_results2.log lines 10-47).
- DONE (session 9): budgets9_template2.md written; placeholders filled; compose x2 (2nd: REPORT composed_lines=1377
  kept_equal true, BUDGETS 207 kept_equal true, failed=0); check_runs final: CHECK_RUNS_OK, DOCUMENT_CHECK
  tables_rows=473 found_in_entry_3=472 document_rows=534 budgets_section_lines=208 rows_not_in_tables=0;
  RUN_WINDOW 12:27:05..14:20:06 UTC; RUN_GAP_SMALLEST -0.222 (density_0p5_scale2_warm2 -> _warm3); RUN_INTEGRITY
  files=96 problems=0 not_counted=0 96/96 96/96 same_machine 96/96; R20 blocked (R9.3 density_1_scale2).
  (1st check_runs after 1st compose: 2 PROBLEM rows = R19 row text changed by the display fix; fixed by recompose.)
  NOT yet logged: 14.5 (probe_default2, templates, compose x2, check_runs x2). Steps (1)-(3) below DONE.
- SESSION 9 EXACT NEXT ACTIONS (in order): (1) write EVF/budgets9_template2.md = copy of budgets9_template.md
  adapted to c2 (fix2 builds, 96 runs (92+4), R21, R6 1.579 bound 1.691 reserve 2.586, budget density 0.5 (d0.5s2
  inside by 0.071, d1s2 exceeds by 0.056 = R9.3 breach, gate blocked), table title "...budget density 0.5",
  voices 5 (20 s 4, races 5 at density 1 and 0.5), files EV/bench2 density_0p5_scale1/2 + races_d0p5 warm1..3,
  R19: d4_p01 all accounted, density_4_scale1 not run; 9.8 first campaign + first repair campaign superseded;
  first line must start "## 9."; TABLE titles exactly as tables2.md). (2) `tools/dev/godot --headless -s
  res://<EVF>/compose_docs.gd` (expect COMPOSE_DOCS failed=0). (3) check_runs.gd -> read RUN_INTEGRITY,
  RUN_WINDOW, RUN_GAP_SMALLEST, same_machine; fill placeholders; compose again; check_runs again (expect
  CHECK_RUNS_OK, DOCUMENT_CHECK rows_not_in_tables=0, R20 blocked). (4) log EVF/COMMANDS.md 14.5 (template,
  compose x2, check_runs x2, probe_default2). (5) KNOWN_ISSUES (KI-071 row: c2 outcome, gate still blocked by R9.3
  at d1s2 4.221; KI-043: hitch50 races_warm1 55.268 + races_debug_warm3 55.512, mid-race 46.2 ms races_d0p5_warm2
  race 3; KI-061 15,608-15,776; KI-062 80 runs; header note count; section H row), DEVELOPMENT_STATUS row 341
  (rewrite own row to c2), BENCHMARKING bullet (c2: fix2, bench2, budget density 0.5), TESTING_GUIDE paragraph
  (final run_msec). (6) `tools/dev/import`, `tools/dev/run_tests` (<60 s), git diff numstat docs. (7) return
  partial (gate blocked) + follow-up proposal.
- (old) NEXT: write entry3_template2.md + budgets9_template2.md (placeholders {{RUN_WINDOW}} etc. -> fill after
  check_runs), compose_docs.gd -> tables2.md,
  compose, check_runs (DOCUMENT_CHECK 0), KNOWN_ISSUES, DEVELOPMENT_STATUS, BENCHMARKING, TESTING_GUIDE, import,
  run_tests, log section 14.5+, return partial.

## SESSION 8 PROGRESS (read this first; then the session 7 end state below)
- Freeze verified at start (`find ... -newer builds/perf_phase02_fix2/perf_phase02_fix2.pck` no output; logged 13.1.5).
- Campaign-2 runs DONE + LOGGED: 13.1.5 layers_3_crowd .. 13.1.16 density_1_scale2 (64 runs; layers_9 warm p99
  2.653/2.772/2.718; layers_10 3.369/3.099/3.076). Files still only in builds/perf_phase02_fix2/results/.
- FINDING (13.1.16): density_1_scale2 warm p99 4.221/4.184/4.222 -> median 4.221 > 4.165 = NOT inside (campaign 1
  4.002); GPU 2.83 vs 2.78 in c1 (scale 1 GPU equal) -> R9 item 3 breach -> campaign-2 gate BLOCKED (R20) whatever
  the rest. By R7: scale-2 sweep = 0.5 only next (ends at 1; no 2, 4); scale-1 sweep = 0.5 only (1 = baseline);
  budget density = 0.5 if both 0.5 points stay inside (else none -> races_d<bd> cannot run, R18 not established).
  Then R19 three configs (density_4_scale1 NOT run in c2 -> R19 item 2/3 for it "not run (R7)"), races,
  races_d0p5 (`--density=0.5 --warmup=0 --duration=330`), races_debug, step cost -> EVF/step_cost2.log.
- 13.1.17 density_0p5_scale2 DONE + LOGGED (68 runs): warm p99 4.073/4.127/4.094 -> median 4.094 inside.
  Scale-2 sweep ENDED (0.5 and 1 run).
- 13.1.18 density_0p5_scale1 DONE + LOGGED (72 runs): median 3.249 inside. BUDGET DENSITY (R7) = 0.5 -> races_d0p5.
- 13.1.19 (R19) d4_p01_composition, d4_layers_9_fx, d4_layers_10_flow_fx DONE + LOGGED (84 runs).
- 13.1.20 races: cold1, warm1..3 DONE + LOGGED (88 runs; warm1 max 55.268 ms = hitch50 1, KI-043 finding;
  warm3 max 43.033 hitch33 1).
- 13.1.21 races_d0p5 cold1, warm1..3 DONE + LOGGED (92 runs). 13.1.22 races_debug cold1..warm3 DONE + LOGGED.
  ALL 96 RENDERED RUNS OF CAMPAIGN 2 DONE (all valid, exit 0). races_debug_warm3 max 55.512 (hitch50 1).
  FREEZE ENDS NOW (all runs done). Step cost DONE + LOGGED (13.2, EVF/step_cost2.log; four_flow 60/s 158.47 us).
  13.3 copy (223 unchanged) + index (bench2 92 valid, 23 warm configs; bench2_debug 4) DONE + LOGGED.
  NEXT: adapt check_runs.gd for campaign 2 (see "Campaign-2 tool plan" below), then

## SESSION 8 END STATE (supervisor 75 %; status partial) - READ FIRST IN SESSION 9
- ALL campaign-2 measurement DONE + LOGGED (EVF/COMMANDS.md 13.1.1-13.1.22: 96 runs valid; 13.2 step_cost2.log;
  13.3 copy 223 unchanged + index bench2 92/23 configs, bench2_debug 4; 13.4 partial tool edit + parse check +
  `tools/dev/import` exit 0 no error line). run_tests NOT run in session 8 (no game/test file changed since
  session 7's 866/0 failed run).
- Campaign-2 verdict to expect (R20): gate BLOCKED by R9 item 3 (density_1_scale2 median p99 4.221 > 4.165);
  budget density 0.5; races_d0p5 ran. Report partial again (gate blocked), propose gate review.
- check_runs.gd edits DONE (session 8): header; BENCH/BENCH_DEBUG/LOG_SECTION/TABLES consts; STEP_LOG step_cost2;
  builds fix2; RACES_BD 0.5 + `_races_bd()` helper (static, near _sweep_end) used in _build_configs, _decide (_v2_races,
  R18 PROBLEM text), _budget_tables title + Phase 02 checks; budget density check now `<= 0.0`; SWEEP [0.5, 1];
  ENTRY2_PAIRS without d2/d4; ACCOUNTED without density_4_scale1; _account_r15 uses `_warm.get("density_4_scale1",
  [])`; decision-table R9(5)/R19 row texts; R12(b) checks = p01_composition, d4_p01_composition, baseline;
  _read_run folders; section-13-only log parse; tables header text. Parse check exit 0.
- check_runs.gd STILL TO DO before its first run (else runtime errors on missing ids):
  (a) _r15_tables (~1431-1500): R19 item 3 table title -> add "(not run in this campaign)"; `rows` entries
  "The cues" and "All Phase 02 items of the FLOW corridor" use density_4_scale1 for the density-4 column -> give
  them the text "not run" for density 4 (e.g. only compute when `_warm.has(row[3])`, else cell "%s / not run");
  `shown` list: drop `["`density_4_scale1`", "density_4_scale1", 4, false]`; the entry-2 rows read `_entry2[...]`
  (filled by _read_entry2 ~573 from ENTRY2_PAIRS) -> ADD the pair ["d4_p01_composition", "density_4_scale1"] to
  ENTRY2_PAIRS (keeps entry 2 density_4_scale1 loaded for cells_p01 `_med2("density_4_scale1")` and the shown row).
  (b) grep `_warm\["` and `_med\("` for any other id not in campaign 2 (density_2_*, density_4_*, races_d2); grep
  "perf_phase02_fix[^2]" and "tables.md" (_check_document problem text -> TABLES).
  (c) Run `tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd`
  -> expect PROBLEM for the Phase 02 budget file (still campaign-1 values: density 2, voices 5) and DOCUMENT_CHECK rows
  (entry 3 still campaign 1) until regenerated; read DECISION lines + BUDGET_V2; log as 13.5.
- Then (sessions 9-10): compare_batch.gd -> bench2 list (see plan below); Phase 02 budget file by R18/R21.6 from
  BUDGET_V2 (density 0.5; tests/benchmark/test_bench_budget_phase02.gd pins "density 2" -> update); LEAN rewrite of
  entry3_template.md (865 lines; campaign 2 main body, campaign 1 + EV3 superseded prose; REV-02-PERF-4 sentences
  stay correct) + budgets9_template.md; compose_docs.gd -> tables2.md; compose; check_runs DOCUMENT_CHECK;
  KNOWN_ISSUES (KI-071 outcome: CPU cost lower at scale 1 (baseline p99 3.475 -> 3.193) but gate still blocked by
  R9.3 at density 1 scale 2, GPU 2.83 vs 2.78 unexplained; KI-043 hitch50 races_warm1 55.268 + races_debug_warm3
  55.512); DEVELOPMENT_STATUS row; BENCHMARKING; TESTING_GUIDE; import; run_tests; return partial.

## Campaign-2 tool plan (session 8 at 66 %; items 1-8 now DONE, see the end state above)
Key campaign-2 results (from the logged lines): baseline warm p99 3.193/3.100/3.294 (med 3.193); p01 2.686/2.651/
2.752; layers_5 1.631/1.614/1.603 (med 1.614); layers_9 2.718 med; layers_10 3.099 med; quality_medium 2.959;
quality_low 2.728; res_720p 3.163; density_1_scale2 4.221 (NOT inside, R9.3 breach -> gate BLOCKED); d0p5s2 4.094;
d0p5s1 3.249; budget density 0.5; d4_p01 2.660 med; d4_l9 2.844; d4_l10 3.110; races 3.149/3.155/3.131 (warm1 max
55.268 = hitch50); races_d0p5 3.21/3.163/3.158; races_debug warm3 max 55.512 (hitch50). State hash 20 s runs
6269d44a609a07bb; races_debug 1a1bcb1655b9c436.
Edit check_runs.gd IN PLACE (R21 item 8), output to `tables2.md` (keep `tables.md` = first repair campaign):
1. Header comment -> campaign 2 (R21: 92 files bench2/ + 4 bench2_debug/, builds perf_phase02_fix2, log section 13).
2. STEP_LOG -> EV + "/step_cost2.log"; RELEASE_BUILD/DEBUG_BUILD -> builds/perf_phase02_fix2/perf_phase02_fix2.exe,
   builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe.
3. RACES_BD = 0.5; line ~292 config "races_d0p5", extra "--density=0.5", hash DENSITY_HASHES["0p5"] (_density_label(0.5)
   = "0.5" OK). SWEEP = [0.5, 1.0] (loop gives density_0p5_scale2, density_1_scale2, density_0p5_scale1).
4. ENTRY2_PAIRS: drop density_2_scale1, density_4_scale1, density_2_scale2, density_4_scale2.
5. ACCOUNTED: drop ["density_4_scale1", true]; guard every use of density_4_scale1 (_account_r15 ~855, _r15_parts
   ~878, _r15_tables ~1400, _decide/_gate ~680-760: cues = med(density_4_scale1) - med(d4_layers_10)) -> print
   "not run (R7 ended the sweep at density 1)"; R19 item 2 = p01_composition, baseline, d4_p01_composition only.
6. _read_run (~361): folders "bench"->"bench2", "bench_debug"->"bench2_debug"; grep "captures" -> captures2.
7. _initialize (~212): read only COMMANDS.md lines from the heading "## 13. " to the end (labels repeat section 5).
8. _initialize line 229: EV + "/tables2.md". _decide: PROBLEM text "R18: races_d<bd> ran at 0.5".
9. grep check_runs.gd for "races_d2", "density_2", "density_4", "2.0)" in table code (~913-1750) and adapt titles.
Then: compare_batch.gd (80 lines) -> bench2 + c2 run list (R12 a: EV2 baseline_warm2 vs bench2 baseline_warm2 and
p01_composition_warm2; b/R19.2: Phase 01 file on warm p01_composition, baseline, d4_p01_composition; c: 09 targets on
warm baseline; d/R18: Phase 02 file on warm baseline, density_0p5_scale1/2, races, races_d0p5); log as 13.4+.
Then budget file by R18/R21.6 from BUDGET_V2 (density 0.5; keep c1 values visible as superseded in section 9);
tests/benchmark/test_bench_budget_phase02.gd pins "density 2" -> update. Then templates (entry3_template.md 865
lines: rewrite LEANER for c2, campaign 1 + EV3 as superseded prose; budgets9_template.md 137), compose_docs.gd ->
tables2.md, compose, check_runs (DOCUMENT_CHECK), KNOWN_ISSUES (KI-071: change did not unblock; new R9.3 breach at
density 1 scale 2; KI-043 hitch50 in races_warm1/races_debug_warm3), DEVELOPMENT_STATUS row, BENCHMARKING, TESTING_GUIDE,
import, run_tests, return partial (gate BLOCKED).
  (`--density=0.5` after `--preset=stress_flow`), 13.1.22 races_debug (debug exe
  builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe), then step_cost2, copy, index, tools.
- (old) NEXT logged subsection: 13.1.19 R19 (d4_p01_composition `--preset=stress_representative --density=4`,
  d4_layers_9_fx `--preset=stress_flow --density=4 --flow-fx=off --audio=off`, d4_layers_10_flow_fx
  `--preset=stress_flow --density=4 --audio=off`), then 13.1.20 races, 13.1.21 races_d0p5, 13.1.22 races_debug,
  then
  res_720p, density_1_scale2, sweep scale 2, sweep scale 1, R19, races, races_d<bd>, races_debug, step_cost2.
  Same per-config cycle: 4 Bash runs in one message (cold with --clear-shader-cache, warm1..3), then one Edit
  appending `#### 13.1.N <config>` at the END of EVF/COMMANDS.md, then a handover line.

## SESSION 7 END STATE (supervisor 76 %; status partial) - READ FIRST IN SESSION 8
- KI-071 fix DONE in the tree (racer_effects.gd, racer_effects_model.gd; batched MultiMesh.buffer; output
  bit-identical by probe hashes; tests/racers/test_racer_effects.gd new float-for-float check; full run_tests
  866/0 failed, run_msec 59656). New files: tests/racers/probe_effects_cost.gd (+ .uid generated by the engine),
  builds/diag_ki071/, EVF/diag_ki071/ (6 diag files). Diag: d4s2 p99 median 4.064, d4s1 3.247 (both inside).
- R21 written (EVF/COMMANDS.md section 12) BEFORE export. Campaign-2 builds exported 14:25 (perf_phase02_fix2 +
  _debug), preflight logged 13.0 (preflight2/). FREEZE IN FORCE: no edit of scripts/ scenes/ resources/ assets/
  (harness, game, data) until every campaign-2 run is done; else re-export both and repeat every run (R21 item 2).
- Campaign-2 runs DONE + LOGGED (EVF/COMMANDS.md 13.1.1-13.1.4, 16 runs, all valid, exit 0): baseline (warm p99
  3.193/3.100/3.294), p01_composition (2.686/2.651/2.752), layers_1_track, layers_2_facades. Files still only in
  builds/perf_phase02_fix2/results/ (copy later: `copy_exported_results.gd -- --only=bench2 --new`, captures2,
  bench2_debug).
- OPEN RISK: the documents (entry 3, budgets section 9, KNOWN_ISSUES KI-071 OPEN, DEVELOPMENT_STATUS row 341) still
  describe repair campaign 1 (gate BLOCKED) while the tree holds the KI-071 change: campaign 2 must be finished and
  the documents recomposed from it (sessions 8-10), else entry 3 must say its builds predate the change.
- EXACT NEXT ACTION (session 8): continue the runs at 13.1.5 `layers_3_crowd`, appending each config as
  `#### 13.1.N <config>` at the END of EVF/COMMANDS.md (`$ cmd` + fenced BENCH_RESULT line, exactly as printed),
  same command form as 13.1.4 with exe builds/perf_phase02_fix2/perf_phase02_fix2.exe; extras per section 5.N of
  campaign 1 (grep `^\$ .*label=<config>_cold1` in COMMANDS.md to copy the argument order). Order: layers_3_crowd,
  layers_4_skyline, layers_5_train, layers_6_racers, layers_7_simulation, layers_8_hud, layers_9_fx,
  layers_10_flow_fx, quality_medium, quality_low, res_720p, density_1_scale2, sweep scale 2 (0p5, 2, 4, 8 ...; stop
  after the first point whose median warm p99 > 4.165), sweep scale 1 (0p5, 2, 4, up to the last scale-2 density;
  stop at own first exceeding), d4_p01_composition, d4_layers_9_fx, d4_layers_10_flow_fx, races, races_d<bd>
  (bd = budget density by R7 from the two sweeps), races_debug (debug exe), then step_cost -> EVF/step_cost2.log.
  Update the handover after every configuration.

## Session 7 (2026-12-26): attempt the KI-071 fix (the only way to "complete")
- Decision: try to remove the main-thread cost of the FLOW effects at caps (layers_10 - layers_9 at d1 = +0.443 ms
  mean, +0.645 p99; scale-1 R19 breach p99 4.305; scale-2 d4 breach 4.202 vs 4.165, of which ~0.11 ms is GPU).
  First a FEASIBILITY check (diagnostic build + d4s2/d4s1 runs, not campaign runs); only if it brings d4s2 inside
  with margin: write rules R21+ in EVF/COMMANDS.md BEFORE a new export (new build names, e.g. perf_phase02_fix2 +
  _debug), repeat every run of R16-R20 into new folders (bench2/ ...), recompose entry 3. If not: return blocked
  (gate blocked; GPU part not fixable inside scope without a redesign) and keep all documents as they are now.
- Probe written: tests/racers/probe_effects_cost.gd (rendered, NOT a test suite): `tools/dev/capture
  res://tests/racers/probe_effects_cost.gd --disable-vsync -- --label=<x>` -> EFFECTS_CHECKPOINT (drawn counts,
  data_hash, bounds_hash at frames 400/1250/2350/3290) + EFFECTS_COST. BEFORE the change (editor binary):
  mean 569.1 us, median 518, p99 1049, max 1826 per frame for 4 racers; checkpoints:
  400 [96,0,0,4,0,0,8,80,0] data 94f5aae4 bounds 3bc1b35f; 1250 [0,96,0,0,8,0,4,80,0] 9d560719 d5727e2c;
  2350 [0,0,96,0,0,12,0,80,80] 2c4ccef4 bfc7757; 3290 same counts 68ec31c2 907f774b. (NOT yet in COMMANDS.md.)
- Code change DONE (not yet run/tested): racer_effects_model.gd: STRIDE 16, instance data members (_spark_data per
  tier, _trail_data, _accent_data, written counts, held index/birth per instance, _accent_source/_accent_colors),
  configure sizes them, _clear_pools fills held index -1, write_instances(tier_colors, source_colors),
  get_spark_data/get_sparks_written/get_trail_data/... , _write_sparks, _write_flat. racer_effects.gd: header
  comment, _source_colors (configure), _draw_model uses model buffers (`multimesh.buffer =`), _add_instances
  writes instance 0 colour once (keeps the RS CPU data cache -> bounds by visible instances).
- DONE: probe after (label after_ki071): ALL 4 checkpoints data_hash + bounds_hash EQUAL to before; cost mean
  244.0 us, median 273, p99 377, max 703 (was 569.1/518/1049/1826). test_racer_effects.gd: check_drawn_data /
  check_instance_data / instance_row (float-for-float vs getters), every 300 frames in the 60 s race + after each
  tier case + Overdrive; `run_tests -- --filter=test_racer_effects` 3 tests failed=0 (364 ms). Full
  `tools/dev/run_tests`: 118 suites, 866 tests, failed=0, run_msec=59656 (only the 3 deliberate probe ERRORs).
- DONE: diag export `tools/dev/godot --headless --export-release "Windows Desktop" builds/diag_ki071/diag_ki071.exe`
  (README written; output 88.8 KB persisted outside repo). Diag runs (results/diag_ki071/, warm, as campaign cmds):
  d4s2 p99 4.080/4.011/4.064 (median 4.064 < 4.165), mean 3.2483/3.2703/3.2932, gpu 2.7927/2.8119/2.8334,
  cpu 0.516/0.5194/0.5218, draw 282, prim 118750; d4s1 p99 3.216/3.262/3.247 (median 3.247), mean
  2.0203/2.0168/2.0212, gpu 0.9535/0.9542/0.9575, cpu 0.5173/0.5147/0.5152. DECISION: fix feasible -> campaign 2.
- DONE: EVF/COMMANDS.md section 11 written (11.1 change, 11.2 probe before/after outputs, 11.3 tests, 11.4 diag
  export + 6 DIAG_RESULT blocks + copy output + comparison table). copy_exported_results.gd gained sources:
  diag_ki071 (builds/diag_ki071/results/diag_ki071 -> diag_ki071/), and campaign 2: builds/perf_phase02_fix2/results
  -> bench2 (.json) + captures2 (.png), builds/perf_phase02_fix2_debug/results -> bench2_debug, both /preflight ->
  preflight2. `--only=diag_ki071` run: 6 copied identical, effects_at_cap 9/9, state_hash 6269d44a609a07bb.
- DONE (session 7, after 65 %): EVF/COMMANDS.md section 12 = R21 (items 1-9) WRITTEN before export; builds
  EXPORTED (A-042): builds/perf_phase02_fix2/perf_phase02_fix2.exe (104,544,768; pck 2,495,744) +
  builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe (98,569,728); READMEs; `git diff HEAD --stat --
  project.godot export_presets.cfg` empty. Preflight both valid (state_hash 00ccb8d9a693900b), copied to
  preflight2/ (2 identical). Logged as section 13.0 (preflight lines written `PREFLIGHT_RESULT (printed as
  BENCH_RESULT)`). Section 13.1 header written; NO measured run of campaign 2 yet. FREEZE in force: do not edit
  scripts/, scenes/, resources/, assets/ (harness/game/data) until all campaign-2 runs are done.
- RUNS DONE + LOGGED (campaign 2, EVF/COMMANDS.md 13.1.N): 13.1.1 baseline (cold1, warm1..3 with capture;
  warm p99 3.193/3.100/3.294, mean ~2.02, draw 278, prim 62590). NOT yet copied to bench2/ (copy at the end with
  `copy_exported_results.gd -- --only=bench2 --new`, then `--only=captures2`, `--only=bench2_debug`).
  13.1.2 p01_composition (4 runs, warm p99 2.686/2.651/2.752) DONE + LOGGED.
  13.1.3 layers_1_track (4 runs) DONE + LOGGED.
  13.1.4 layers_2_facades (4 runs) DONE + LOGGED (16 campaign-2 runs so far).
  NEXT logged subsection number: 13.1.5 `layers_3_crowd` (`--layers=track,facades,crowd --simulation=off --hud=off
  --flow-fx=off --audio=off` right after `--preset=stress_flow`, as section 5.5; then layers_4..10 as 5.6-5.12).
- NEXT: the runs, appended at the END of COMMANDS.md as `#### 13.1.N <config>` subsections, each run `$ cmd` +
  fenced BENCH_RESULT line exactly as printed (copy the form of section 5.1 for cold/warm/capture), order:
  baseline, p01_composition, layers_1..10, quality_medium, quality_low, res_720p, density_1_scale2, sweep scale 2
  (0.5, 2, 4, 8 ... stop at first median warm p99 > 4.165, run it in full), sweep scale 1 (0.5, 2, 4, up to last
  scale-2 density; stop at own first exceeding), R19 (d4_p01_composition, d4_layers_9_fx, d4_layers_10_flow_fx),
  races, races_d<bd>, races_debug (debug exe), then step_cost -> EVF/step_cost2.log.
- (old plan, done) NEXT (session 7 at 65 %): (1) append EVF/COMMANDS.md section 12 = rule R21 (campaign 2; text planned: why =
  game code changed after R16 export -> R16 item 2; builds perf_phase02_fix2 (+_debug) by A-042 engine command;
  folders bench2/ bench2_debug/ preflight2/ captures2/; labels + `--out=results/<label>.json` unchanged; every run
  logged ONCE in a NEW section 13 (check_runs must read section 13 only for campaign 2, labels repeat section 5);
  R1-R20 unchanged (order R16 item 5; sweeps by R7 -> scale 2 likely 0.5,2,4,8; scale 1 up to 8; budget density
  then races_d<bd>; Phase 02 file re-derived by R18 from campaign 2, campaign-1 values kept visible as superseded);
  step cost again -> EVF/step_cost2.log; verdict R20 on campaign 2 alone; diag runs enter no table). Write it
  BEFORE any export. (2) Then builds/perf_phase02_fix2/README.txt + _debug README, export release + debug
  (`tools/dev/godot --headless --export-release "Windows Desktop" builds/perf_phase02_fix2/perf_phase02_fix2.exe`,
  `--export-debug ... builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe`), preflight both (section 4
  command form with results/preflight/preflight_release.json), copy `--only=preflight2`, log as section 13.0.
  (3) Runs in R16 item 5 order, each logged in section 13 as `$ cmd` + fenced BENCH_RESULT (same command forms as
  section 5; exe path builds/perf_phase02_fix2/perf_phase02_fix2.exe). NO game/harness/data edit after export.
  (4) After runs: copy --only=bench2 etc., index, adapt check_runs.gd (EV folders bench2, builds, section-13-only
  log parse, SWEEP incl. 8, races_d<bd>), compare_batch, step_cost2, templates, compose, docs, import, run_tests.
