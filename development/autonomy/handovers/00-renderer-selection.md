# Handover: 00-renderer-selection

## Goal
Measure the four renderer candidates on the benchmark corridor (three conditions, one cold and at least three
warm runs each), apply TD-017 of `docs/TECHNICAL_PLAN.md` unchanged, write `docs/RENDERER_DECISION.md`, append
the decision entry to `docs/TECHNICAL_PLAN.md`, add the row to `docs/DEVELOPMENT_STATUS.md`.
Evidence folder (EV): `development/autonomy/evidence/00-renderer-selection/`.

## State at the end of session 5 (2026-12-23; returned as partial at the supervisor's 75 % context notice)

**Every deliverable is written, the read-through is done, and every closing check passed after the last edit
of every file. No work item is open.** The next session only confirms the state and returns complete.

Decision (unchanged): the incumbent Forward+ on D3D12 stays; `project.godot` and `tests/project/` are
untouched. Mobile on D3D12 meets the four measured conditions of TD-017 item 6 (C: 2.587 against 3.833 ms p99)
and fails the capability condition (lightmap bake unverified on every configuration; fade of visibility ranges
shown absent on Mobile). Vulkan: never material. Compatibility: the incumbent has material advantages in A and
B. Phase 01 repeats for all four (section 12 of the document).

On disk:
- EV: `COMMANDS.md` (sections 1 to 11, ends with "End of the log."), `bench/` (48 valid result files,
  `INDEX.md`, `RUN_NOTES.md`), `captures/` (four PNGs, opened in sessions 2, 4 and 5), `check_runs.gd` +
  `decision_tables.md`, `capability_probe.gd` + `probe/`, `supplementary/` (condition D, outside TD-017),
  `preflight/`.
- `docs/RENDERER_DECISION.md` (14 sections), `### TD-026` in `docs/TECHNICAL_PLAN.md` (46 lines added, 0
  removed against HEAD), the row `00-renderer-selection` in `docs/DEVELOPMENT_STATUS.md` (5 added, 2 removed).
- `docs/BENCHMARKING.md`, `scripts/`, `scenes/`, `resources/`, `tests/`, `project.godot`: not changed.

What session 5 did (details: `EV/COMMANDS.md` section 11.1): read the whole decision document against the
generated tables, both indexes, the log, 08, 09, `docs/BENCHMARKING.md`, TD-017 and the capture wrapper;
opened the four captures again; corrected prose that said more than the evidence shows. The two real errors:
section 4.4 said that the GPU time is the smaller part of the frame on every configuration at render scale
1.0 (on the two Forward+ configurations it is more than half), and the reading of section 8 said that 09
treats "several screen-space effects" as optional (09 names only screen-space reflections among them). The
lightmap bake is now worded as "exercised on no configuration; a bake started by a tool script inside an
editor session was not tried", not as "cannot". A limit was added (fixed order of the configurations). No
table row of sections 4, 5, 6.1 and 10 was touched; marking and decision are unchanged.

Closing checks of session 5 (all exit 0, logged in `EV/COMMANDS.md` sections 11.3 to 11.7):
- `tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd`:
  `DOCUMENT_CHECK table_rows=48 found_unchanged=48`, `RUN_INTEGRITY files=48 problems=0 log_result_lines=48/48
  log_commands=48/48 ...`, `CHECK_RUNS_OK`. Run four times, the last time after the last edit of the log and
  of the three documents.
- `git diff HEAD -- project.godot`: empty. `git diff HEAD --numstat`: `46 0 docs/TECHNICAL_PLAN.md`,
  `5 2 docs/DEVELOPMENT_STATUS.md`; nothing under `tests`, `scripts`, `scenes`, `resources`.
- `tools/dev/import`: exit 0, no error line (twice). `tools/dev/run_tests`: `TESTS_SUMMARY suites=13 tests=138
  failed=0` (twice, the second time after the last edit of the documents).
- Grep search for a user name, profile path, drive path, e-mail address, environment variable or machine name
  in the EV text files, this handover and the decision document: no match. (`docs/DEVELOPMENT_STATUS.md` line
  65 holds a `git show --format` placeholder in the row of an earlier task, unchanged against HEAD.)
- `git status --short`: the three supervisor ledgers, the two modified documents, and the three untracked
  items (EV, this handover, `docs/RENDERER_DECISION.md`).

## Next action (a very short session)
1. `git status --short` (expect the eight entries above) and, if wanted, the `check_runs.gd` command above
   once (expect `DOCUMENT_CHECK table_rows=48 found_unchanged=48` and `CHECK_RUNS_OK`). Edit nothing unless
   one of them shows a problem. If this handover file is rewritten, nothing else has to be re-run.
2. Return status complete. Commit header: `docs(renderer): record the Phase 00 renderer decision and keep
   Forward+ on D3D12`.

## Notes for whoever continues
- Do not read the result files one by one, and do not repeat benchmark or probe runs.
- When `EV/COMMANDS.md` is edited: never write a line that begins with `BENCH_RESULT ` (the check script
  counts those), keep "End of the log." as the last line, and run `check_runs.gd` afterwards.
- Never copy the usage line of `tools/dev/godot --help` or any absolute path into a file (public remote).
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
- Open observation, reported and not examined further: on Compatibility the call
  `set_uses_spherical_harmonics(false)` on a `LightmapGIData` without textures prints two engine errors
  (probe line 824); the lightmap is displayed correctly.
