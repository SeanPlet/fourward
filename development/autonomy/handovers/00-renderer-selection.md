# Handover: 00-renderer-selection

## Goal
Measure the four renderer candidates on the benchmark corridor (three conditions, one cold and at least three
warm runs each), apply TD-017 of `docs/TECHNICAL_PLAN.md` unchanged, write `docs/RENDERER_DECISION.md`, append
the decision entry to `docs/TECHNICAL_PLAN.md`, add the row to `docs/DEVELOPMENT_STATUS.md`.
Evidence folder (EV): `development/autonomy/evidence/00-renderer-selection/` (`COMMANDS.md`, `bench/`,
`captures/`, `probe/`, `supplementary/`).

## Conventions (fixed in session 1)
- Candidates (file prefix): `forward_plus_d3d12`, `mobile_d3d12`, `forward_plus_vulkan`, `compatibility_opengl`.
- Conditions (file part): `a_representative`, `b_heavy`, `c_heavy_scale2`.
- Run files: `bench/<candidate>_<condition>_<cold1|warm1|warm2|warm3>.json`; the label equals the base name.
- Every run: `--quality=high --seed=20261222 --warmup=5 --duration=20`; a cold run has the engine flag
  `--clear-shader-cache` before the `--` and `--run-kind=cold`.
- Several Bash calls issued in one tool block run one after the other (preflight, `COMMANDS.md` section 2).
- Never copy the usage line of `tools/dev/godot --help` or any other absolute path into a file: it holds a
  user-profile path. The remote is public.

## State (session 4, 2026-12-23)

**Done and on disk:**
- The 48 valid measurement runs in `bench/`, `bench/INDEX.md`, `bench/RUN_NOTES.md`, the four captures,
  `check_runs.gd` and its output `decision_tables.md`, the `--gpu-profile` diagnostic, the supplementary
  condition D (`supplementary/`, 8 runs with `INDEX.md`). Unchanged since session 2/3.
- **Capability probe run on all four candidates in session 4** (each exit 0): `probe/<candidate>.json` and
  `.png`. Complete outputs in `COMMANDS.md` sections 9.2 to 9.5; the contact sheets were opened; the table
  "capability x candidate" and the lightmap-bake finding are section 9.6. `COMMANDS.md` ends with the line
  `LOG-CONTINUES-HERE` after section 9.6 (section 10, closing checks, is still to be written in its place).
- Probe results: Forward+ on D3D12 and on Vulkan 40 of 40 `works`. Mobile on D3D12 35 `works`; `no_effect`:
  TAA, FSR 1, FSR 2, SSAO (each with an engine warning) and the fade of visibility ranges (no message).
  Compatibility on OpenGL 33 `works`; `no_effect`: FXAA, SMAA, TAA, FSR 1, FSR 2, the fade, SSAO (0.008
  darker, below the probe's limit of 0.01, no engine message); its lightmap display works with two engine
  errors from one call. Lightmap bake: exercised on no candidate (no script method, no command-line option,
  editor window not operable): `tools/dev/godot --help` was read again in session 4.

**Decision that follows (TD-017 applied to `decision_tables.md` and the probe):** the incumbent Forward+ on
D3D12 stays. Mobile on D3D12 meets the four measured conditions of item 6 (material advantage in C: 2.587
against 3.833 ms) but not the capability condition: the bake of lightmaps is unverified (on every candidate),
and the fade of visibility ranges is shown not to work on it. Vulkan: never material. Compatibility: the
incumbent has material advantages over it in A and B. `project.godot` stays untouched; `tests/project/` is
not changed. Phase 01 repeat (item 10): the incumbent plus all three candidates (each led in at least one
condition).

## Next action (in this order; tick off here as done)
1. `docs/RENDERER_DECISION.md` (see the content list in the task prompt; paste the tables of
   `decision_tables.md` verbatim: every line that begins with `| ` must stand in the document unchanged,
   `check_runs.gd` checks it).
2. Append `### TD-026` to `docs/TECHNICAL_PLAN.md` directly after TD-025 and before `## 3.` (additions only):
   confirms TD-016, links `docs/RENDERER_DECISION.md`.
3. Row in the `Phase 00 task log` of `docs/DEVELOPMENT_STATUS.md`.
4. Closing: run `check_runs.gd` again (the exact command is in `COMMANDS.md` section 4.2; expect a
   `DOCUMENT_CHECK table_rows=<n> found_unchanged=<n>` line), `git diff HEAD -- project.godot` (expected
   empty), `git diff HEAD --stat -- docs/TECHNICAL_PLAN.md` (additions only), `tools/dev/import`,
   `tools/dev/run_tests`, write `COMMANDS.md` section 10 in place of the end marker, search the written files
   for a user name, a profile path, a machine name, an e-mail address or an environment variable,
   `git status --short`.

## Notes for whoever continues
- Read only what is needed: this handover, the task prompt, TD-017 and TD-025 in `docs/TECHNICAL_PLAN.md`
  (search for `### TD-017`), `EV/decision_tables.md`, `COMMANDS.md` section 9.6. Do not read the result
  files one by one.
- Reference PC and build (from a result file): i7-8700K, 12 logical cores, 34,289,475,584 bytes RAM, Windows
  10.0.19045, RTX 3080 Ti, driver 32.0.16.2147, Godot 4.8-stable (steam), debug editor build, display
  2560x1440 at 165.08 Hz.
- Observations to report: in every candidate the corridor is CPU-bound at render scale 1.0 (render GPU ms is
  0.36 to 0.86 beside frame times of 1.1 to 2.3 ms); draw calls differ by method for the same composition
  (Forward+ 308/361, Mobile 593/957, Compatibility 683/1084 in A/B); warm runs still count pipeline
  compilations during the warm-up (37 on Forward+, 29 on Mobile, 0 reported on Compatibility); no run had a
  hitch over 33 ms, an unfocused window or a compilation inside the measurement; `context.render_3d_size` is
  3840x2160 in condition C; the two slower warm runs `forward_plus_d3d12_b_heavy_warm2` and
  `mobile_d3d12_b_heavy_warm1` are kept and inside the aggregates.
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
  real-time GI and SSR optional; tier text: "Avoid obvious flat cards, repeating patterns, popping").
