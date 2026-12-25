# Handover PLAN-02 (end of session 1; plan phase 02 Skill and FLOW; model claude-opus-5-5 max)

Goal: docs/plans/PHASE_02.md (decomposition, ordering, risks, gate evidence) and 3-12 proposed_tasks covering
GATE-02 (G1 empty weaving / spam award zero FLOW; G2 skilled run beats safe run; G3 collision recovery works).

## Done (session 1, HEAD a0948a0; stopped by SUPERVISOR at 76 % context)
- **docs/plans/PHASE_02.md is written and complete**: sections 1 gate (G1-G7, EXT1), 2 hand-offs, 3 conventions,
  4 definitions fixed before measuring (4.1 E1-E5 zero-FLOW scenarios, 4.2 safe/skilled comparison and pass rule,
  4.3 crash = every hit and fall, 4.4 starting tunables of 01), 5 decomposition table of 11 tasks with class,
  major, visual, prereqs, 6 ordering graph, 7 gate evidence map, 8 risks P1-P11, 9 external, 10 out of scope.
- evidence/PLAN-02/COMMANDS.md sections 1-2: `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0,
  suites=86 tests=703 failed=0, run_msec=59205 (KI-059: 0.8 s under the 60 s limit). Both ran BEFORE the plan was
  written; the plan is under docs/ (which has a .gdignore), so neither check reads it.

## Remaining (session 2) - do not re-read the pack; PHASE_02.md holds every decision
1. Write development/autonomy/evidence/PLAN-02/proposed_tasks.json with the 11 tasks of PHASE_02.md section 5,
   in that order, format of development/autonomy/evidence/PLAN-01/proposed_tasks.json (fields id_suffix, title,
   description, class, major, visual, prereqs, scope, spec_refs, acceptance, evidence). Suffixes:
   test-time-budget, flow-meter-boost, perfect-dodge-slide, powerstep-chain, trick-landing, skill-gate-suites,
   skilled-vs-safe, flow-hud-feedback, flow-audio-cues, phase02-performance, status-docs.
   Prereqs: 1 none; 2:[1]; 3:[2]; 4:[3]; 5:[3]; 6:[4,5]; 7:[6]; 8:[4,5]; 9:[4,5]; 10:[7,8,9]; 11:[10].
   Each description self-contained: "Read first" (PHASE_02.md sections 3 and 4 bind it), Build list, Not in
   this task, conventions line. Acceptance: objective tests at 60 and 120 ticks/s, 12 and 18 m/s; import and
   tests exit 0; run_msec under 60 s recorded before/after; docs updated (ARCH 4/5, TD entry, FLOW_SYSTEM.md,
   task log row). Evidence: development/autonomy/evidence/02-<suffix>/COMMANDS.md (+ tool logs: task 6
   skill_guards.jsonl, task 7 skill_comparison.jsonl, task 8 CAPTURES.md captures/* comparisons/*, task 10
   bench*/INDEX.md tables.md).
   Scope rules: any scope matching project.godot or **/core/** etc. needs an F class, so tasks 1, 9, 11 must NOT
   list scripts/core/** or tests/core/**. Never development/autonomy, tools/, the pack, CLAUDE.md.
   Scope sketch: 1 tests/race,movement,benchmark,camera,environment,app,capture,harness/**, tests/run_all.gd,
   docs/TESTING_GUIDE.md, KNOWN_ISSUES, DEVELOPMENT_STATUS. 2-5 scripts/flow,race,movement,core/**,
   resources/movement,maps,obstacles/**, tests/flow,race,movement,core,data,architecture,app,benchmark/**,
   docs/FLOW_SYSTEM.md, ARCHITECTURE, TECHNICAL_PLAN, DEVELOPMENT_STATUS, KNOWN_ISSUES, TESTING_GUIDE (task 5
   also scripts/environment, scripts/camera, tests/environment, tests/camera). 6 like 2 plus tests/flow tools.
   7 like 2 plus docs/BALANCE_NOTES.md. 8 scripts/ui,racers,camera,app,capture,debug/**, scenes/ui,race,
   characters,capture,debug/**, resources/ui,camera/**, assets/effects/**, tests/ui,racers,camera,app,capture,
   debug,data,architecture/**, docs/VISUAL_REFERENCE_MAP.md, ASSET_LICENSES. 9 scripts/audio/**, assets/audio/**,
   scripts/app/**, scenes/race/**, tests/audio,app,architecture/**, docs/ASSET_LICENSES.md. 10 docs/
   PERFORMANCE_REPORT.md, PERFORMANCE_BUDGETS.md, BENCHMARKING.md, scripts/benchmark/**, resources/benchmark/**,
   tests/benchmark/**, resources/maps/**, builds/**, export_presets.cfg. 11 docs/DEVELOPMENT_STATUS.md,
   KNOWN_ISSUES, README.md, GAME_DESIGN, DEVELOPMENT_ROADMAP, TESTING_GUIDE.
2. Copy evidence/PLAN-01/check_proposed_tasks.gd to evidence/PLAN-02/ with TASKS_FILE and PHASE "02"; run
   `tools/dev/godot --headless -s res://development/autonomy/evidence/PLAN-02/check_proposed_tasks.gd`; record
   output in COMMANDS.md section 3 (spec_refs must exist: docs/plans/PHASE_02.md exists now).
3. Run `tools/dev/import`, then `tools/dev/run_tests`; record in COMMANDS.md.
4. Return the structured output (task_id PLAN-02, status complete) with the same 11 tasks as proposed_tasks;
   changed_files: docs/plans/PHASE_02.md, the handover, evidence files.
