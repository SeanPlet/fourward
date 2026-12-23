# Handover: 00-renderer-selection

## Goal
Measure the four renderer candidates on the benchmark corridor (three conditions, one cold and at least three
warm runs each), apply TD-017 of `docs/TECHNICAL_PLAN.md` unchanged, write `docs/RENDERER_DECISION.md`, append
the decision entry to `docs/TECHNICAL_PLAN.md`, add the row to `docs/DEVELOPMENT_STATUS.md`.
Evidence folder (EV): `development/autonomy/evidence/00-renderer-selection/` (`COMMANDS.md`, `bench/`,
`captures/`).

## Conventions (fixed in session 1)
- Candidates (file prefix): `forward_plus_d3d12`, `mobile_d3d12`, `forward_plus_vulkan`, `compatibility_opengl`.
- Conditions (file part): `a_representative`, `b_heavy`, `c_heavy_scale2`.
- Run files: `bench/<candidate>_<condition>_<cold1|warm1|warm2|warm3>.json`; the label equals the base name.
- Every run: `--quality=high --seed=20261222 --warmup=5 --duration=20`; a cold run has the engine flag
  `--clear-shader-cache` before the `--` and `--run-kind=cold`.
- Command forms: exactly those of `COMMANDS.md` section 3.1 (D3D12 candidates through `tools/dev/capture`,
  Mobile with `--rendering-method mobile`; Vulkan and OpenGL through `tools/dev/godot --rendering-driver ...`).
- Several Bash calls issued in one tool block run one after the other (preflight, `COMMANDS.md` section 2).
- Never copy the usage line of `tools/dev/godot --help` or any other absolute path into a file: it holds a
  user-profile path. The remote is public.

## State at the end of session 3 (2026-12-23; returned as partial at the supervisor's 75 % context notice)

**Read this first.** The probe ran once, on Forward+ on D3D12, with exit 0: 40 results, 39 `works`, 1
`no_effect` (`ssao_informational/ssao_on`, a limit set too high: the tile shows the darkening), no engine
message, calibration passed. Its complete output and what its contact sheet shows are in `COMMANDS.md`
section 9.1 (the log now ends with `LOG-CONTINUES-HERE` after section 9.1). **After that run the script was
edited in two places and has NOT been run since** (a typing error would show at the first run):
`_levels_on_row` became `_distinct_values_on_row` (distinct 8-bit values without merging; limits: standard
sphere at least 30, banded sphere 2 to 8) and `_test_ssao` now uses the new helper `_darkest` (darkest pixel
of the floor strip in front of the box; `works` if more than 0.01 darker than the control). Both changes are
described in section 9.1. The files `probe/forward_plus_d3d12.json` and `.png` on disk are still those of the
first run and are replaced by the next run. The other three candidates have not been probed.
Seen in the first run on Forward+ on D3D12 (all `works`): MSAA 2x/4x/8x with 1/3/7 grey levels, FXAA, SMAA,
TAA; shadow off/orthogonal/two/four splits; glow halo 0.468 at default, 0.810 at intensity 1.0, 0.265 at
threshold 3.0, 0 at threshold 6.0, never beside the emitter of energy 0.5; MultiMesh 100 of 100 colours in 1
draw call; visibility ranges `1001`, fade (0.95 to 0.31 between 7 and 11 m), visibility parent; mesh LOD 2048
against 2 primitives; occlusion culling 61 against 1 objects; hand-made lightmap red and green; banded
shader; emissive sign with a black neighbour; GPU and CPU particles; scaling bilinear 0.5 and 2.0, FSR 1,
FSR 2, nearest; depth fog. `CAP_BAKE`: `LightmapGI` has no method `bake`, `LightmapperRD` exists and has none
either. `Camera3D.unproject_position` answers in stretched canvas units (1920x1080), not in picture pixels.

## State in session 3 before the first probe run (kept for the list of tests)

**Done and on disk before session 3 (unchanged, all verified again by reading):** the 48 valid measurement
runs in `bench/`; `bench/INDEX.md`, `bench/RUN_NOTES.md`; the four captures; `check_runs.gd` (passes, exit 0)
and its output `decision_tables.md`; the `--gpu-profile` diagnostic; the supplementary condition D
(`supplementary/`, 8 runs with `INDEX.md`). `COMMANDS.md` holds sections 1 to 8.1 and ends with the line
`LOG-CONTINUES-HERE`.

**New in session 3:** `EV/capability_probe.gd` is **written and not yet run** (about 700 lines, typed, no
`:=`). Every engine API in it was looked up in `.godot/engine_docs/doc/classes/*.xml` in this session. It
takes `--name=<candidate>`, refuses a run whose method or driver is not that candidate (exit 1,
`CAPABILITY_PROBE_FAILED`), and writes `EV/probe/<name>.json` and the contact sheet `EV/probe/<name>.png`
(tiles of 320x180, six per row, in the order of the `tile=` numbers of the `CAP` lines). Output lines:
`CAPABILITY_PROBE_BEGIN ...`, one `CAP <test>/<variant> verdict=<works|no_effect|inconclusive> <numbers>
messages=<n> tile=<n>` per result, `CAP_MESSAGE <test>/<variant> <engine warning or error>`, `CAP_BAKE
verdict=unverified ...`, `CAPABILITY_PROBE_END name=... records=... works=... no_effect=... inconclusive=...`.
Tests: calibration (four markers; every later verdict becomes `inconclusive` if it fails), anti_aliasing
(control, MSAA 2x/4x/8x, FXAA, SMAA, TAA), directional_shadow (control, orthogonal, two and four splits), glow
(control, default, intensity 1.0, HDR threshold 3.0 and 6.0), multimesh, visibility_range (control, begin and
end, fade_self, visibility_parent), mesh_lod, occlusion_culling, lightmap_display (control, hand-made
`LightmapGIData`), custom_shader (banded `light()`), emissive_sign, particles (GPU, CPU), resolution_scaling
(control, bilinear 0.5 and 2.0, FSR 1, FSR 2, nearest), ssao_informational, depth_fog_informational.

Nothing outside EV and this handover has been changed. `project.godot` is untouched. No file under `docs/`
has been written yet. `tools/dev/import` and `tools/dev/run_tests` were not run in sessions 2 and 3 so far
(session 1: both exit 0).

## Reading of TD-017 so far (from `decision_tables.md`, not by hand)
- All four candidates are eligible (1 cold + 3 warm valid runs in A, B and C).
- Mobile on D3D12: material advantage in C (2.587 against 3.833 ms, -1.246 ms, ranges do not overlap), none
  for the incumbent in A (-0.138) or B (+0.189), 1 % low in C 343.36 against 253.32: **the four measured
  conditions of item 6 hold.** It leads in A and C.
- Forward+ on Vulkan: leads in A, B, C by 0.413, 0.385, 0.040 ms: never material.
- Compatibility on OpenGL: the incumbent has a material advantage over it in A (+0.929) and B (+1.539); it
  leads in C by 0.578 ms (not material). It cannot replace the incumbent.
- So the outcome rests on the last condition of item 6 for Mobile: every capability the approved look needs
  must be shown by evidence to work on it; **a capability marked unverified blocks replacement**. The bake of a
  lightmap cannot be exercised by a worker (`LightmapGI.xml` has no method, `tools/dev/godot --help` lists no
  bake option, the editor window cannot be operated: A-035 treats it the same way), so "baked lightmaps" stays
  unverified in its bake part for all four candidates. As written, that blocks replacement: **the incumbent
  stays**, and Mobile, Vulkan and Compatibility are named for the Phase 01 repeat (item 10: each led in at
  least one condition). Do not bend this either way: say plainly that Mobile met the four measured conditions
  and that the capability condition alone decides (the consequences sentence of TD-017 foresees it: "A
  candidate that depends on a capability marked unverified cannot be selected until evidence exists"); report
  the supplementary condition D and the profile beside it. `project.godot` then stays untouched
  (`git diff HEAD -- project.godot` empty, logged) and `tests/project/` is not changed.
- If the probe shows another capability missing on Mobile (expected candidates: the fade mode of visibility
  ranges, TAA, FSR 2, SSAO), name it too and say whether the approved look needs it. If, against expectation,
  a real and supported way to verify a bake is found, the protocol would select Mobile: then a `TD-nnn` with
  the measurements, the minimal change of `project.godot`, the change of `tests/project/`, import, tests and
  boot runs are due, and the first line of `CLAUDE.md` (it names Forward+ and D3D12, read-only for workers) has
  to be reported as an owner item. Driving the editor's own bake button from a plugin was considered and not
  done: it is no supported procedure, needs a project file change or a nested project opened in the editor, and
  the register treats the editor window as not operable by a worker.

## Next action (in this order)
1. **Run the probe, one command per call, all four candidates, starting again with Forward+ on D3D12** (the
   script was edited after its only run; rendered; a script error is fixed in the script and the run
   repeated, both outputs logged). Log each complete output as `COMMANDS.md` sections 9.2 to 9.5 in place of
   the end marker, then a section 9.6 with a table "capability x candidate" made from the `CAP` lines:
   - `tools/dev/capture res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd --resolution 1280x720 -- --name=forward_plus_d3d12`
   - `tools/dev/capture res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd --rendering-method mobile --resolution 1280x720 -- --name=mobile_d3d12`
   - `tools/dev/godot --rendering-driver vulkan -s res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd --resolution 1280x720 -- --name=forward_plus_vulkan`
   - `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility -s res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd --resolution 1280x720 -- --name=compatibility_opengl`
   Open the four contact sheets `EV/probe/<name>.png`. Judge a `no_effect` or `inconclusive` verdict by
   looking at the tile and the numbers before it is reported as a missing capability (the thresholds of the
   probe are first guesses).
2. `COMMANDS.md`: section 9 is begun (9.1 exists). Still to add in place of the end marker
   `LOG-CONTINUES-HERE`: sections 9.2 to 9.6 (item 1), in 9.6 also the `CAP_BAKE` line and the note that
   `tools/dev/godot --help` lists no option that bakes lightmaps (quote no line of that output that holds a
   path), and later section 10 (closing checks). Expected differences to look for on the other candidates
   (expectations, not findings): Mobile without TAA, FSR 2, SSAO and the fade of visibility ranges;
   Compatibility without FXAA/SMAA, TAA, FSR and the fade; a glow threshold of 3.0 may remove the halo on
   Mobile if its colour buffer stops at 2.0.
3. **`docs/RENDERER_DECISION.md`**: candidates and exact commands; reference PC and engine build (from a
   result file: i7-8700K, 12 logical cores, 34,289,475,584 bytes RAM, Windows 10.0.19045, RTX 3080 Ti, driver
   32.0.16.2147, Godot 4.8-stable (steam), debug editor build, display 2560x1440 at 165.08 Hz); the tables of
   `decision_tables.md` pasted verbatim (every line that begins with `| ` must stand in the document
   unchanged: `check_runs.gd` checks it); cold-run observations; the two slower warm runs
   (`forward_plus_d3d12_b_heavy_warm2`, `mobile_d3d12_b_heavy_warm1`) named as kept; the visible differences of
   the four captures (`COMMANDS.md` section 6); the capability comparison (each claim verified with its
   evidence or unverified); the capture-wrapper constraint (TD-017 item 9); the protocol step by step with the
   numbers (items 1 to 11); decision, justification, consequences; conditions for the Phase 01 repeat; the
   supplementary condition D and the profile as labelled diagnostics; limits (no claim that the game meets a
   target; greybox corridor, reference PC, editor binary).
4. Append `### TD-026` (026 is the next free number: the register ends with TD-025) to
   `docs/TECHNICAL_PLAN.md` directly after TD-025 and before `## 3.`: it confirms TD-016 (or supersedes it) and
   links `docs/RENDERER_DECISION.md`; additions only. Add the row to the `Phase 00 task log` of
   `docs/DEVELOPMENT_STATUS.md`. `docs/BENCHMARKING.md`: nothing in the procedure changed; a remark that
   `BenchResult.headline` of a result read from JSON prints `0.0` for the two hitch counts may be added to
   section 11 as a limit, without touching the code.
5. Closing: `check_runs.gd` again (document check: `DOCUMENT_CHECK table_rows=<n> found_unchanged=<n>`),
   `git diff HEAD -- project.godot` (logged, expected empty), `git diff HEAD --stat -- docs/TECHNICAL_PLAN.md`
   (additions only), `tools/dev/import`, `tools/dev/run_tests`, finish `COMMANDS.md`, check that no written
   file holds a user name, a profile path, a machine name, an e-mail address or an environment variable,
   `git status --short`.

## Notes for whoever continues
- Read only what is needed: this handover, the task prompt, TD-017 and TD-025 in `docs/TECHNICAL_PLAN.md`
  (search for `### TD-017`), `EV/decision_tables.md`. Do not read the result files one by one.
- Observations to report: in every candidate the corridor is CPU-bound at render scale 1.0 (render GPU ms is
  0.36 to 0.86 beside frame times of 1.1 to 2.3 ms); draw calls differ by method for the same composition
  (Forward+ 308/361, Mobile 593/957, Compatibility 683/1084 in A/B); warm runs still count pipeline
  compilations during the warm-up (37 on Forward+, 29 on Mobile, 0 reported on Compatibility); no run had a
  hitch over 33 ms, an unfocused window or a compilation inside the measurement; `context.render_3d_size` is
  3840x2160 in condition C; video memory in C: 1112 MiB Forward+ D3D12, 626 MiB Mobile, 1096 MiB Vulkan,
  351 MiB Compatibility.
- `--gpu-profile`, condition C (`COMMANDS.md` section 7): Forward+ blocks of 2.69 to 2.92 ms, Mobile 1.17 to
  1.21 ms; the gap is SSAO (0.35 to 0.38 ms), the depth pre-pass with its MSAA resolve (0.58 ms), glow (0.40
  against 0.04 ms), colour resolve and tone mapping; the main colour pass costs the same (about 1.0 ms).
- Supplementary condition D (`--quality=medium`, outside TD-017): warm p99 medians 2.746 ms (Forward+ on
  D3D12) against 2.196 ms (Mobile on D3D12): 0.550 ms, below 0.83, not material.
- The engine reference of `.godot/engine_docs` holds signatures only (descriptions are empty): it can show that
  an API exists, never that a renderer supports it.
- The 08 and 09 texts that the capability list rests on: 08 section 2 ("soft cel-style shading", no "constant
  bloom", "Layered depth"); 09 "Godot rendering approach" (MultiMesh chunks, mesh LOD and visibility
  ranges/HLOD, measured occlusion culling, haze, "Bake static lighting into reusable art or lightmaps where
  feasible", limited directional shadow budget, emissive signage need not illuminate the city, volumetrics,
  real-time GI and SSR optional).
