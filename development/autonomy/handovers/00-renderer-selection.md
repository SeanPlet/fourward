# Handover: 00-renderer-selection

## Goal
Measure the four renderer candidates on the benchmark corridor (three conditions, one cold and at least three
warm runs each), apply TD-017 of `docs/TECHNICAL_PLAN.md` unchanged, write `docs/RENDERER_DECISION.md`, append
the decision entry to `docs/TECHNICAL_PLAN.md`, add the row to `docs/DEVELOPMENT_STATUS.md`.
Evidence folder (EV): `development/autonomy/evidence/00-renderer-selection/`.

## State at the end of session 6 (2026-12-23; returned as complete)

**Every deliverable is written, and every closing check passed after the last edit of every file. No work item
is open.**

Decision (unchanged since session 4): the incumbent Forward+ on D3D12 stays; `project.godot` and
`tests/project/` are untouched. Mobile on D3D12 meets the four measured conditions of TD-017 item 6 (C: 2.587
against 3.833 ms p99) and fails the capability condition (lightmap bake unverified on every configuration;
fade of visibility ranges shown absent on Mobile). Vulkan: never material. Compatibility: the incumbent has
material advantages in A and B. Phase 01 repeats for all four (section 12 of the document).

On disk:
- EV: `COMMANDS.md` (sections 1 to 12, ends with "End of the log."), `bench/` (48 valid result files,
  `INDEX.md`, `RUN_NOTES.md`), `captures/` (four PNGs, opened in sessions 2, 4, 5 and 6), `capture_crops/`
  (new in session 6: `README.md` and the lower right quarter of each capture, unscaled), `check_runs.gd` +
  `decision_tables.md`, `capability_probe.gd` + `probe/`, `supplementary/` (condition D, outside TD-017),
  `preflight/`.
- `docs/RENDERER_DECISION.md` (14 sections), `### TD-026` in `docs/TECHNICAL_PLAN.md` (46 lines added, 0
  removed against HEAD), the row `00-renderer-selection` in `docs/DEVELOPMENT_STATUS.md` (5 added, 2 removed).
- `docs/BENCHMARKING.md`, `scripts/`, `scenes/`, `resources/`, `tests/`, `project.godot`: not changed.

What session 6 did (details: `EV/COMMANDS.md` section 12): no benchmark run, no probe run, no change of a
number, a marking or the decision.
- Confirmed the state of session 5 (`git status`, the check script, import, tests).
- A second look by other means than the check script: the twelve rows of sections 4.1 to 4.3 and the cold
  values of section 5 against `bench/INDEX.md` (written by the index tool); the nine differences and overlaps
  of item 5 by hand; the tables of sections 6.2 and 6.3 against sections 7 and 8 of the log; rows 5, 8, 12
  and 19 of the capability table against the `CAP` lines; `tools/dev/capture` read. No difference found.
- Opened the four captures again. The short pale strokes on the track lie elsewhere in the Compatibility
  picture; they are the particles of the emitter `streaks` (layer `fx`), not lane markings, and the capture
  code holds the scenario at 6.0 s, so all four captures show the same moment. Cut four unscaled crops with
  `tools/dev/ffmpeg` (`capture_crops/`) and opened them: lane lines, barrier and shadows at the same places in
  all four; the streaks a few pixels apart among the three pictures on D3D12 and Vulkan and visibly further
  from the camera on Compatibility (cause not examined).
- Edits: section 7 of the decision document (that clarification; "sessions 2, 4, 5 and 6"), its section 14
  (section 12 of the log and `capture_crops/` named), the evidence cell of this task's row in
  `docs/DEVELOPMENT_STATUS.md` (`capture_crops/` added), section 12 of the log, this handover.

Closing checks of session 6 (all exit 0; logged in `EV/COMMANDS.md` sections 12.2 to 12.4 and 12.9):
- `tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd`:
  `DOCUMENT_CHECK table_rows=48 found_unchanged=48`, `RUN_INTEGRITY files=48 problems=0 log_result_lines=48/48
  log_commands=48/48 ...`, `CHECK_RUNS_OK`. Run three times: before any edit, after the edits, and once more
  **after the last edit of the log and of the documents** (that third run is reported here only, as section
  12.9 of the log says): the same lines each time, exit 0.
- `tools/dev/import`: exit 0, no error line (twice: before and after the edits).
- `tools/dev/run_tests`: `TESTS_SUMMARY suites=13 tests=138 failed=0` (twice: before and after the edits).
- `git diff HEAD -- project.godot`: empty. `git diff HEAD --numstat` for the paths of the scope:
  `5 2 docs/DEVELOPMENT_STATUS.md`, `46 0 docs/TECHNICAL_PLAN.md`; nothing under `tests`, `scripts`, `scenes`,
  `resources`, nothing for `docs/BENCHMARKING.md`.
- `git status --short --untracked-files=all`: the three supervisor ledgers and the two documents modified;
  untracked: this handover, `docs/RENDERER_DECISION.md` and the files of EV. No `*.import` or `*.uid` file.
- Grep search for a user name, profile path, drive path, e-mail address, environment variable or machine name
  in all files of EV, this handover and the decision document: no match, also after the edits (a control
  search showed that the search reaches the result files).

## Next action
None: the task was returned as complete. If it is reopened (for example by a review finding), read the
finding first, then `docs/RENDERER_DECISION.md` and `EV/COMMANDS.md` sections 10 to 12; after any edit of the
decision document or of the log run the `check_runs.gd` command above (expect `DOCUMENT_CHECK table_rows=48
found_unchanged=48` and `CHECK_RUNS_OK`), then `tools/dev/import` and `tools/dev/run_tests`.
Commit header: `docs(renderer): record the Phase 00 renderer decision and keep Forward+ on D3D12`.

## Notes for whoever continues
- Do not read the result files one by one, and do not repeat benchmark or probe runs.
- When `EV/COMMANDS.md` is edited: never write a line that begins with `BENCH_RESULT ` (the check script
  counts those), keep "End of the log." as the last line, and run `check_runs.gd` afterwards.
- Never copy the usage line of `tools/dev/godot --help` or any absolute path into a file (public remote).
  `tools/dev/ffmpeg` prints lines that begin with a bracketed memory address; they were left out of the log.
- The decision rests on TD-017 item 6 as written: "a capability marked unverified blocks replacement". The
  document says plainly that the measured numbers alone would have selected Mobile on D3D12, how far the bake
  of lightmaps was examined (no script method: `LightmapGI.xml` lists none; no option in
  `tools/dev/godot --help`; a worker cannot operate the editor window by hand; a tool-script bake inside an
  editor session not tried, because the evidence folder is skipped by the importer and the project's own
  scenes are in scope only for defect fixes), and which evidence would lift the block in Phase 01 (section
  12). Point 2 (the fade of visibility ranges) blocks Mobile independently of point 1. Do not weaken or
  strengthen these statements.
- Diagnostics reported beside the protocol and labelled as outside it: the `--gpu-profile` runs (section 6.2)
  and the supplementary condition D at `--quality=medium` (Mobile ahead by 0.550 ms, below 0.83; section 6.3).
- In the captures the short pale strokes on the track are particles (ground streaks), not lane markings: a
  different position of them between two captures does not mean a different scenario moment.
- Open observations, reported and not examined further: on Compatibility the call
  `set_uses_spherical_harmonics(false)` on a `LightmapGIData` without textures prints two engine errors
  (probe line 824), and the lightmap is displayed correctly; the particles of the Compatibility capture lie
  further from those of the other three than these lie from each other; the Compatibility capture is stored
  with an alpha channel (`rgba`, the others `rgb24`) and its crop is the smaller file.
