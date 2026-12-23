# Handover: REV-00-renderer-selection

Independent review of task `00-renderer-selection`. Reviewed snapshot (session 2)
`197a8dfe63edca771e91528c26ea109988e27d42`, working tree on HEAD `dc2d171` (`dev/fourward-autonomy`).
Read-only review: no file of the builder and no project file was changed.

## State at the end of session 2 (2026-12-23): review finished, verdict PASS returned

**All eight criteria AC1 to AC8 hold on current evidence. No defect was found. Nothing is blocked. No work
item is open.**

Files this review wrote (nothing else): this handover; in
`development/autonomy/evidence/REV-00-renderer-selection/`: `verify_runs.gd` and `verify_runs_output.txt`
(session 1, re-run in session 2), `timeline_runs.gd` and `timeline_runs_output.txt` (session 2),
`rev_forward_plus_d3d12_c_heavy_scale2_warm1.json` and `rev_mobile_d3d12_c_heavy_scale2_warm1.json` (session 2,
the reviewer's two reproduction runs). `git status --short` at the end lists the same ten entries as at the
start.

### Snapshot

- Session 1 reviewed snapshot `62e90d4`; session 2 was given `197a8df`.
  `git diff --stat 62e90d4 197a8df` lists six files only: the supervisor's `HANDOVER.md`, `RUN_LOG.jsonl` and
  `tasks.json`, and the reviewer's own `verify_runs.gd`, `verify_runs_output.txt` and this handover. **No file
  of the builder differs between the two snapshots**, so the findings of session 1 apply to the same content.
- `git hash-object` on the untracked files was denied (not an allowed command), so a byte comparison of the
  files on disk with the snapshot was **not** made and was not pursued by another route. Instead: the tracked
  files (`docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_STATUS.md`, `project.godot`) show no difference from the
  snapshot in `git diff --stat 197a8df`, and the substance was re-derived from the files on disk (below).

### Done in session 2 (all on the files as they are on disk)

- `tools/dev/import`: exit 0, no `ERROR`, `Parse Error:` or `SCRIPT ERROR:` line.
- `tools/dev/run_tests`: exit 0, `TESTS_SUMMARY suites=13 tests=138 failed=0`.
- `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-renderer-selection/verify_runs.gd`:
  exit 0, `REVIEW_VERIFY checks=4227 problems=0`, `REVIEW_VERIFY_OK` (48 files pass TD-017 item 3; 48 of 48 log
  commands and result lines; 48 of 48 index rows; 96 of 96 warm cells; 96 of 96 cold cells; 9 of 9 rows of
  item 5; item 6; section 6.3). The script was read in full first: engine JSON parser only, no code of the
  builder.
- `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-renderer-selection/timeline_runs.gd`:
  exit 0, `TIMELINE_SUMMARY bench_files=48 holes_inside_blocks=0 overlaps_beyond_resolution=0`. 58 result
  files in all (2 preflight, 48 protocol, 8 supplementary). Inside every block the runs follow each other at
  26 to 28 s, so no repeated or discarded run hides inside a block. Larger pauses exist only before a block
  (135 s, 81 s, 163 s); what happened in those pauses cannot be seen from the files. The builder's
  `min_gap_between_runs_s=-0.016` is an effect of one-second time stamps.
- **Reproduction of the decisive measurement** (two runs of the reviewer, one after the other, condition C,
  the builder's command forms, `--out=` into the reviewer's folder; both exit 0 and `valid=true`):
  Forward+ on D3D12 p99 3.741 ms, mean 3.0612 ms, GPU 2.6264 ms, 1 % low 260.65 FPS, 361 draw calls;
  Mobile on D3D12 p99 2.638 ms, mean 1.7492 ms, GPU 1.1119 ms, 1 % low 327.81 FPS, 957 draw calls; the same
  composition hash `d3e12cf57f9d`. Gap 1.103 ms (the builder's medians: 3.833 and 2.587 ms, gap 1.246 ms).
  The lead of Mobile above 0.83 ms is seen again. The reviewer's Forward+ value lies 0.08 ms below the
  builder's range of three runs (3.822 to 3.853): a range of three runs made back to back is narrower than
  the spread from day to day, a limit that the decision document names (section 13).
- `git diff HEAD -- docs/TECHNICAL_PLAN.md docs/DEVELOPMENT_STATUS.md project.godot`: `TD-026` appended after
  `TD-025`, 46 added and 0 removed, links `docs/RENDERER_DECISION.md`; the status document has the task's row
  (5 added, 2 removed); nothing for `project.godot`. Numstat over `tests scripts scenes resources tools`, the
  design pack, `CLAUDE.md`, `.gitignore`, `.gitattributes`: no other line.
- Read in full by the reviewer: `docs/RENDERER_DECISION.md` (641 lines), TD-016 and TD-017, the task
  definition (`PLAN-00/TASK_DEFINITIONS.md` section 6), `docs/plans/PHASE_00.md` sections 2.4, 4.6, 7.4, 7.5 and
  7.7, 09, 13, 08 sections 1 to 3, `docs/BENCHMARKING.md` sections 3.1, 5, 6 and 11, the builder's handover,
  `bench/RUN_NOTES.md`, the head of `bench/INDEX.md`, `COMMANDS.md` sections 2, 4, 7, 8, 10 and 11.
  Every quotation of 08, 09 and `docs/BENCHMARKING.md` in the decision document was found as quoted.
- By hand: every prose number of sections 4.4 and 5 of the decision document against its tables; the table
  of section 6.2 against the `--gpu-profile` blocks of `COMMANDS.md` section 7 (all pass times and the three
  SSAO sums); section 6.3 against the eight result lines of section 8.
- Capability table against raw records: `fade_self` in the four `probe/*.json` (Forward+ 0.95, 0.75, 0.57,
  0.31 at 7, 9, 10, 11 m; Mobile and Compatibility 1.00 to 11 m and 0.00 at 13 m); the engine warnings for
  TAA, FSR1, FSR2, SSAO and screen-space AA in `COMMANDS.md` sections 9.3 and 9.5; SSAO 0.796 to 0.776 on
  Forward+ and 0.800 to 0.792 on Compatibility; `CAP_BAKE verdict=unverified` on all four;
  `.godot/engine_docs/doc/classes/LightmapGI.xml` holds no `<method` line; `tools/dev/capture` passes
  `--path . --rendering-driver d3d12`.
- Images opened with the Read tool in session 2 (8): the four files of `captures/` and the four contact sheets
  of `probe/`. Captures: same camera, racers, obstacle, scenery and shadow shapes in all four; Forward+ on
  D3D12, Mobile on D3D12 and Forward+ on Vulkan look the same; Compatibility on OpenGL is clearly lighter and
  less saturated. Section 7 of the document describes this correctly. Contact sheets: tile 21 (fade) is grey
  on both Forward+ sheets and opaque white on Mobile and Compatibility; weaker glow on Mobile; SSAO smudge
  absent on Mobile. The pale streaks are particles (`scripts/benchmark/bench_actors.gd`, emitter `streaks`);
  the capture holds the scenario at 6.0 s (`docs/BENCHMARKING.md` section 3.1). (The four files of
  `capture_crops/` were opened in session 1 only.)
- Logged by the builder: `git diff HEAD -- project.godot` at `COMMANDS.md` lines 1116, 1326 and 1464; import
  at lines 1147, 1349 and 1500; tests with `TESTS_SUMMARY suites=13 tests=138 failed=0` at lines 1193, 1395,
  1546 and 1689.
- Personal data (public remote): Grep over the builder's evidence folder, its handover and the decision
  document for a user name, a drive or user-profile path, an e-mail address, environment variables and
  machine-name prefixes: no match (one hit is the builder's own note about a faulty search pattern).
- No statement claims that the game meets a target (Grep for "meet", "target", "120 FPS", "8.33" in the
  decision document: only denials and the protocol's own conditions).

### Judgement on the decisive point (AC4)

Mobile on D3D12 meets the four measured conditions of TD-017 item 6 (C: 2.587 against 3.833 ms, ranges apart,
1 % low 343.36 against 253.32). The incumbent stays because the fifth condition is not shown to hold: the bake
of lightmaps is marked unverified (the task definition lists "baked lightmaps"; item 6: "a capability marked
unverified blocks replacement") and the fade of visibility ranges is shown absent on Mobile. That is the
protocol as written; AC4 asks that the incumbent be replaced **only if** the conditions are met. The document
says plainly that the measured numbers alone would have selected Mobile. TD-017 itself is unchanged.

### Reading taken for AC5

The tables of sections 4, 5, 6.1 and 10 (the tables the decision uses) are re-derived from the 48 files of
`bench/INDEX.md`. The two tables of sections 6.2 and 6.3 are diagnostics that the document labels as outside
the protocol; they trace to their own kept sources (`COMMANDS.md` section 7; `supplementary/` with its own
`INDEX.md`) and were checked against them. Taken as satisfying AC5.

### Not done

- `COMMANDS.md` section 12 (lines 1429 to 1707, the builder's session 6) was not read through; its closing
  checks were reproduced by the reviewer instead (import, tests, diff), and its command lines were found by
  Grep.
- The builder's `check_runs.gd` was not run (it rewrites a file of the builder).
- `tools/dev/godot --help` was not run by the reviewer (the builder's statement that it lists no option that
  bakes lightmaps rests on the builder's log).

## Next action

None: the structured verdict was returned with `task_id` `REV-00-renderer-selection`, `reviewed_task_id`
`00-renderer-selection`, `reviewed_sha` `197a8dfe63edca771e91528c26ea109988e27d42`, verdict **PASS**, AC1 to
AC8 all PASS, no issue. If the review is reopened: read this file, then re-run the two review scripts above
(both must exit 0).
