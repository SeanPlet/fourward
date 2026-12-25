# Handover: 01-renderer-repeat

## Goal
Repeat the renderer comparison by TD-017 unchanged on the Phase 01 stress corridor (presets
`stress_representative`, `stress_heavy`), on an EXPORTED RELEASE build: 4 configurations x 3 conditions
(A rep, B heavy, C heavy + `--render-scale=2.0`) x (1 cold `--clear-shader-cache` + 3 warm) = 48 runs,
`--quality=high --seed=20261222 --warmup=5 --duration=20`, 1920x1080, VSync off, uncapped. Then the
capability answers of docs/RENDERER_DECISION.md section 12, a dated addendum (new sections 15+) to that
document, a TD-043 entry confirming/superseding TD-026, fix the section 13 sentence named by KI-037, KI-037
resolved, status row, BENCHMARKING.md if the procedure changed.

## State (session 1, 2026-12-25, HEAD dc6b354)
- Done: required reading; baseline `tools/dev/import` exit 0; baseline `tools/dev/run_tests` exit 0
  (84 suites, 695 tests, 0 failed, run_msec=57098 -> only ~2.9 s left under the 60 s limit, KI-059: add
  almost no default-run test time). Logged in evidence `COMMANDS.md` sections 1.1, 1.2.
- DONE plan steps 1-2: capture label line added (`configuration_label()` in bench_stress_corridor.gd + test
  case, suite 12/12 pass); build exported to builds/renderer_repeat/renderer_repeat.exe (exit 0); preflight of
  all four configs on it valid (files in builds/renderer_repeat/results/preflight/). Logged COMMANDS.md 1.3-1.5.
- DO NOT change harness code (scripts/benchmark, scenes) any more: the build must equal the committed code.
- Runs of the protocol: see COMMANDS.md "part 2" for which are done (each `$` line = one done run).
  END OF SESSION 1 (context rotate at 75 %): condition A done for forward_plus_d3d12, mobile_d3d12 and
  forward_plus_vulkan (12 runs, all valid=true, hash 9ce9234277b4), logged in COMMANDS.md 2.1 to 2.3. Files:
  builds/renderer_repeat/results/<name>.json (12) + preflight/ (4) + captures forward_plus_d3d12.png,
  mobile_d3d12.png, forward_plus_vulkan.png (not yet opened, not yet copied to evidence).
- Calls issued together in one tool block ran one after the other (scene-ready times 27 s apart, focus held);
  check_runs.gd must still verify the whole timeline (no overlap) as in Phase 00.
- Limit to state in the addendum: session boundary = a pause between A/vulkan and A/compatibility.

## Session 2 progress (2026-12-25)
- Conditions A (all 4 configs) and B (all 4 configs) DONE: 32 runs, all valid=true, logged COMMANDS.md 2.4-2.8
  (A hash 9ce9234277b4, B hash bd729efc1507).
- Condition C DONE for all 4 (COMMANDS.md 2.9-2.12). ALL 48 RUNS DONE, all printed valid=true.
- Step 4 DONE (not yet logged in COMMANDS.md section 3!): evidence `copy_exported_results.gd` (56 files
  identical: bench/ 48, captures/ 4, preflight/ 4; supplementary/ skipped as missing); index
  `BENCH_INDEX_OK files=48 valid=48 invalid=0 unreadable=0 warm_configurations=12`; `check_runs.gd` ->
  decision_tables.md, `CHECK_RUNS_OK`, RUN_INTEGRITY problems=0 not_counted=0 log 48/48 48/48, min gap 0.907 s,
  largest gap 80.9 s (A vulkan warm3 -> A compat cold1 = session boundary), state hash 48/48, particles 48/48,
  window 01:21:05..01:50:01 UTC. Re-run copy script after supplementary runs (idempotent).
- RESULT (exported release): item 5 material: Mobile C -1.728 ms (2.241 vs 3.969) and Compatibility C -0.944
  ms (3.025 vs 3.969), both for the candidate; nothing else material; Vulkan none (A -0.694, B -0.622, C
  +0.077). Item 6 four measured conditions hold for Mobile AND Compatibility; capability condition blocks both
  (lightmap bake unverified on all). Item 7 hypothetical: B medians Mobile 2.214 vs Compat 2.833 -> Mobile.
  Item 10 leads: Mobile A,B,C; Vulkan A,B; Compat C.
- Observation to explain in the addendum (equal-work question): at render scale 2.0 Mobile GPU 1.21 ms vs
  Forward+ D3D12 2.75 ms (Mobile may not do the same work; check RENDERER_DECISION.md equal-work notes).

## EXACT NEXT ACTION (session 1 plan, steps 1-2 now done except C)
1. Run A/compatibility_opengl: engine flags `--rendering-driver opengl3 --rendering-method gl_compatibility`,
   cold1 (with `--clear-shader-cache`), warm1, warm2, warm3 (+ `--capture=results/compatibility_opengl.png`);
   same user args as the A runs in COMMANDS.md 2.1 (`--preset=stress_representative --quality=high
   --seed=20261222 --warmup=5 --duration=20 --run-kind=... --label=<name> --out=results/<name>.json`).
   Log as section 2.4 in COMMANDS.md (same format: `$ <command>` line, then block with device line and the
   BENCH_RESULT line). Append each block after the last logged block.
2. Condition B (`--preset=stress_heavy`), the four configs in the same order, sections 2.5-2.8; then C
   (`--preset=stress_heavy --render-scale=2.0`), sections 2.9-2.12. No captures in B and C.
3. Then plan steps 4-8 above.

## Facts already established (do not re-read)
- Review record for KI-037: `development/autonomy/reviews/REV-00-renderer-selection-1.json`, verdict PASS,
  recorded_at 2026-12-23T01:28:12Z, reviewed_sha 197a8dfe63edca771e91528c26ea109988e27d42. Section 13 sentence
  to correct: "The decision has not been reviewed independently yet."
- Lightmap bake: no recorded decision exists that the look bakes light into art/textures (TD-026 says it is
  not for a renderer task to decide); no script method bakes. => unverified on all four => TD-017 item 6
  blocks every candidate => incumbent Forward+ on D3D12 stays; project.godot must stay unchanged.
- Stress corridor visibility ranges, fade DISABLED on all configs (scripts/environment/scenery_kit.gd:292):
  margins begin 0.1*begin, end 0.05*end (hysteresis). Near crowd end 130 m, far crowd cards 130..620 m,
  facades 620, trees 380, stands/railings 340, hazard details 420. scripts/environment is OUT of scope.
- Capture label (scripts/benchmark/bench_stress_corridor.gd `capture_label_text`, line 190) has NO
  renderer/driver/build type. Plan: add a 4th line `renderer <method>/<driver> | build <editor|export> <debug|
  release> | <engine version>`; no test references capture_label_text (grep: only that file).
- Exported builds: start `tools/dev/run_build builds/<n>/<n>.exe [--rendering-method mobile |
  --rendering-driver vulkan | --rendering-driver opengl3 --rendering-method gl_compatibility]
  --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- --run=benchmark <args>
  --out=results/<name>.json` (relative out -> builds/<n>/results/). Export with the verified engine command
  `tools/dev/godot --headless --export-release "Windows Desktop" builds/renderer_repeat/renderer_repeat.exe`
  (write builds/renderer_repeat/README.txt first, no mkdir). The wrapper tools/dev/export was denied to 3
  earlier tasks (KI-030); this task uses the verified engine command directly (do not try-then-work-around).
- export_presets.cfg: application/export_d3d12=0 (Auto), export_angle=0; must stay unchanged.
- Copy pattern: development/autonomy/evidence/01-stress-corridor/copy_exported_results.gd. Check/table pattern:
  development/autonomy/evidence/00-renderer-selection/check_runs.gd (adapt: build type release, presets
  stress_*, labels, commands in COMMANDS.md quoted as `$ <command>` lines exactly once).
- Index: `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=<folder>`.

## Plan / next actions (in order)
1. Edit capture label (bench_stress_corridor.gd) -> import -> run_tests filter stress_corridor.
2. Export release build to builds/renderer_repeat/. Preflight: one short run per configuration
   (`--warmup=1 --duration=3`, out results/preflight_<cfg>.json) to see each starts; keep in `preflight/`.
3. 48 runs, order: condition A for the 4 configs (cold1, warm1, warm2, warm3 each), then B, then C. Names
   `<prefix>_<a_representative|b_heavy|c_heavy_scale2>_<cold1|warm1..3>`, label = name, prefixes
   forward_plus_d3d12, mobile_d3d12, forward_plus_vulkan, compatibility_opengl. warm3 of A adds
   `--capture=results/<prefix>.png`. Log each command + BENCH_RESULT line in COMMANDS.md.
   A failing config: repeat once (TD-017 item 4), keep output, then editor-binary table of its own.
4. Copy to evidence `bench/` + captures, index, check_runs.gd -> decision_tables.md.
5. Supplementary D (equal work): `--preset=stress_heavy --render-scale=2.0 --quality=medium`, 1 cold + 3 warm
   per config, in `supplementary/` with own INDEX.md.
6. Visibility-range sampled sequence (editor binary evidence script, per config) + colour comparison of the
   captures (evidence script reading PNGs).
7. Docs: addendum, TD-043, KI-037 resolved, status row, BENCHMARKING (label + exported renderer commands).
8. Final import + run_tests, git diff checks (project.godot, export_presets.cfg empty).
