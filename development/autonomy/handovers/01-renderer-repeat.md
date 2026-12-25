# Handover: 01-renderer-repeat

## Goal
Repeat the renderer comparison by TD-017 unchanged on the Phase 01 stress corridor (presets
`stress_representative`, `stress_heavy`), on an EXPORTED RELEASE build: 4 configurations x 3 conditions
(A rep, B heavy, C heavy + `--render-scale=2.0`) x (1 cold `--clear-shader-cache` + 3 warm) = 48 runs,
`--quality=high --seed=20261222 --warmup=5 --duration=20`, 1920x1080, VSync off, uncapped. Then the
capability answers of docs/RENDERER_DECISION.md section 12, a dated addendum (new sections 15+) to that
document, a TD-043 entry confirming/superseding TD-026, fix the section 13 sentence named by KI-037, KI-037
resolved, status row, BENCHMARKING.md if the procedure changed.

## SESSION 3 PROGRESS (2026-12-25)
- Step 1 DONE: check_runs.gd re-run in session 3 (exit 0, DOCUMENT_CHECK table_rows=53 found_unchanged=53,
  CHECK_RUNS_OK), logged as COMMANDS.md section 5 / 5.1 (real session-3 output). Section 19.2 rows checked
  against supplementary_tables.md (match).
- Step 2 DONE: TD-043 appended in docs/TECHNICAL_PLAN.md before "## 3. Technical approach"; TD-026 gained a
  note line after its italic header.
- Step 3 DONE: KNOWN_ISSUES header note (60 entries: 6/9/31/14), KI-022 sentence, KI-060 row (end of C),
  section D intro (KI-035 and KI-036; KI-037 in E), KI-037 row removed from D and added at end of E. Review
  record re-verified (PASS, 2026-12-23T01:28:12Z, 197a8df...).
- Diff facts (for COMMANDS.md 5.x): `git diff HEAD --numstat -- docs/RENDERER_DECISION.md project.godot
  export_presets.cfg tests/project` -> only `436 1 docs/RENDERER_DECISION.md`; `git diff HEAD -U0 --
  docs/RENDERER_DECISION.md` hunks `@@ -620 +620,3 @@` (sentence) and `@@ -641,0 +644,433 @@` (addendum);
  output 36.1 KB persisted, its saved file could not be read (permission denied; not retried).
- Step 5 DONE: BENCHMARKING.md 16.1 bullet (exported renderer flags), 16.8 "(12 cases)" + label sentence,
  16.9 dated paragraph (4th label line).
- Step 6 DONE: `tools/dev/import` exit 0 (no error line); `tools/dev/run_tests` exit 0, `TESTS_SUMMARY
  suites=84 tests=696 failed=0`, run_msec=57239, engine_warnings=0, only the 3 deliberate probe ERRORs.
- Step 4 DONE: DEVELOPMENT_STATUS.md paragraph "Since the tenth row below" + task-log row `01-renderer-repeat`.
- Step 7 DONE: `git diff HEAD -- project.godot export_presets.cfg` empty; numstat `436 1` RENDERER_DECISION.md
  only; `git diff HEAD --stat` 10 files (3 supervisor files + 7 of this task). COMMANDS.md 5.1-5.6 written
  (5.6 = final check_runs.gd: DOCUMENT_CHECK 53/53, log_commands=48/48, CHECK_RUNS_OK).
- TASK COMPLETE (session 3). Only the structured return remains. If a new session starts: verify `git status`,
  re-run nothing; return status complete with the evidence of COMMANDS.md section 5.

## SESSION 3: START HERE (end of session 2, context rotation at 79 %)
DONE and verified: 48 protocol runs (all count), 16 supplementary D runs, copies/indexes, decision_tables.md,
supplementary_tables.md, captures judged, RENDERER_DECISION.md addendum sections 15-22 + section 13 sentence
fixed. Last check (session 2, after the addendum): `check_runs.gd` -> `DOCUMENT_CHECK table_rows=53
found_unchanged=53`, `RUN_INTEGRITY files=48 problems=0 not_counted=0 ...`, `CHECK_RUNS_OK` (exit 0).
NOT yet logged in COMMANDS.md: this re-run of check_runs.gd (add as section 5.1 "closing checks"; output = the
3.3 output with `DOCUMENT_CHECK table_rows=53 found_unchanged=53` instead of the skipped line).
Do NOT re-run any benchmark; do NOT change harness code. REMAINING (in order):
1. COMMANDS.md section 5 "Closing checks (session 3)": 5.1 check_runs re-run (above), then each command below.
2. docs/TECHNICAL_PLAN.md: append `### TD-043 Renderer repeat of Phase 01: Forward+ on D3D12 stays (confirms
   TD-026)` after TD-042 (before `## 3. Technical approach per phase`, ~line 2327); italic header "Appended by
   task 01-renderer-repeat on 2026-12-25. It confirms TD-026 and applies TD-017 unchanged; no setting of
   project.godot changes." Context/Decision items (Vulkan none; Mobile C -1.728 and Compat C -0.944 material,
   four measured conditions hold, blocked by lightmap bake unverified (+ fade in motion, Compat colours));
   item 7 hypothetical Mobile; D: Mobile -0.726; Consequences (01-performance-baseline on F+ D3D12; capture
   wrapper matches; KI-060). Also add a note line to TD-026 ("_Note added by task 01-renderer-repeat on
   2026-12-25 (section 0). The text of this entry is unchanged. Confirmed for Phase 01 by TD-043 ..._").
3. docs/KNOWN_ISSUES.md: KI-037 row -> move to section E (resolved; evidence: RENDERER_DECISION.md section 13
   corrected sentence; REV-00-renderer-selection-1.json PASS 2026-12-23 snapshot 197a8df); add KI-060 (OPEN,
   section C end): "Capability evidence that a renderer replacement needs is missing" = lightmap bake
   unverified + no recorded decision on baked light; fade of visibility ranges in motion not judged (sampled
   sequence not made); Compatibility colours differ (captures). Unblocks: owner bake or recorded decision;
   a task with a rendered sequence; owner phase 08. Add dated header note (like the 01-stress-corridor one)
   + count: 6 BLOCKED, 9 UNVERIFIED, 31 OPEN (KI-037 out, KI-060 in), 14 resolved: 60 entries. CHECK the
   section-E table format first (grep "## E." and read ~5 lines).
4. docs/DEVELOPMENT_STATUS.md: task log row for 01-renderer-repeat (grep "01-stress-corridor" for format).
5. docs/BENCHMARKING.md: section 16.8 "(11 cases)" -> 12 cases (+ capture label configuration test);
   section 16.9 or 16.1: dated note: capture label 4th line (renderer/driver, build type, engine) and the
   exported renderer command forms (link RENDERER_DECISION.md section 16).
6. tools/dev/import, then tools/dev/run_tests (each its own call; log outputs in COMMANDS.md 5.x; expect
   84 suites / 696 tests, watch run_msec < 60000, KI-059).
7. `git diff HEAD -- project.godot export_presets.cfg` (must be empty) and `git diff HEAD --stat`; show
   `git diff HEAD -- docs/RENDERER_DECISION.md` is only the section 13 sentence + appended sections 15-22
   (log a summary in COMMANDS.md 5.x).
8. Proposed follow-up task for the return: visibility-range fade judged in motion (sampled sequence, all 4
   configs) + Compatibility colour matching evidence; owner: lightmap bake or recorded decision.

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
- Step 4 logged in COMMANDS.md section 3 (3.1 copy, 3.2 index, 3.3 check).
- Step 5 IN PROGRESS: supplementary D (`--preset=stress_heavy --render-scale=2.0 --quality=medium`, names
  `<prefix>_d_heavy_scale2_medium_<kind>`, out `results/supplementary/<name>.json`), COMMANDS.md section 4:
  ALL 16 D RUNS DONE and logged (4.1-4.4), all valid=true. DONE (not yet logged as COMMANDS.md 4.5):
  `copy_exported_results.gd -- --only=supplementary` -> `COPY_EXPORTED_RESULTS files=16 failed=0` (all
  identical); index -> `BENCH_INDEX_OK files=16 valid=16 invalid=0 unreadable=0 warm_configurations=4`.
  `supplementary_tables.gd` written; first run failed only on viewport text "[1920.0, 1080.0]" (16 PROBLEM
  lines, exit 1) -> fixed to numeric check; RE-RUN it, log both runs in COMMANDS.md 4.5.
  D warm p99 (from BENCH lines): F+D3D12 2.885/2.863/2.902; Mobile 2.159/2.205/2.136; Vulkan 2.772/2.777/2.804;
  Compat 2.913/2.825/3.094 -> Mobile lead ~0.70 ms (< 0.83) with medium (SSAO off for all).
- DONE: 4.5 logged; supplementary_tables.md: D p99 medians F+D3D12 2.885, Mobile 2.159 (-0.726, no overlap),
  Vulkan 2.777 (-0.108), Compat 2.913 (+0.028, overlap); settings identical on all 4. Captures opened: same
  moment (tick 360, 00:03.000, 065 km/h), 4th label line correct on all 4; Mobile/Vulkan same to the eye;
  Compat lighter/less saturated (right sidewalk/stand nearly white, particles white, red racer salmon).
  DECIDED: fade-in-motion sequence NOT made (context) -> UNVERIFIED + proposed follow-up task; no colour script.
- DONE step 7 part 1: RENDERER_DECISION.md addendum sections 15-22 appended (tables copied from
  decision_tables.md) + section 13 sentence corrected. NOT YET: re-run check_runs.gd for DOCUMENT_CHECK.
  The addendum names KI-060 (new KI to add: capability evidence gaps: bake, fade in motion, Compat colours)
  and TD-043, and cites COMMANDS.md section 5 (closing checks) -> must exist.
- CONTEXT at 65 % (session 2). Remaining, in order (6a/6b settled as above):
  6a. Colour comparison of the four captures: open captures/*.png (Read tool, one at a time) and describe;
      optional evidence script for mean colours. Captures exist: captures/<prefix>.png (A warm3, 6.0 s).
  6b. Visibility-range fade judged in motion: NO sampled sequence made yet. Either a small evidence script
      (rendered, editor binary) or mark UNVERIFIED (acceptable by acceptance criteria). Fade is disabled in the
      corridor on ALL configs (scenery_kit.gd:292), so all four show the same hard switch.
  7.  Docs: RENDERER_DECISION.md addendum = new sections 15+ (dated 2026-12-25), tables copied line by line from
      decision_tables.md (check_runs.gd verifies rows below "## 15."); fix section 13 sentence "The decision has
      not been reviewed independently yet." -> reviewed: REV-00-renderer-selection-1.json PASS 2026-12-23
      snapshot 197a8df; TD-043 in TECHNICAL_PLAN.md (confirms TD-026; TD-026 gets a note?); KI-037 resolved
      (move to section E + header note + count); DEVELOPMENT_STATUS.md task log row; BENCHMARKING.md section 16
      note (capture label 4th line; exported renderer command forms).
  8.  Re-run check_runs.gd (DOCUMENT_CHECK must find all rows), tools/dev/import, tools/dev/run_tests, git diff
      project.godot / export_presets.cfg empty, git diff docs/RENDERER_DECISION.md shows only addendum + sentence.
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
