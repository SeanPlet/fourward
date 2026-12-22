# Handover: REV-00-technical-plan (independent review of 00-technical-plan)

_Reviewer session 3, 2026-12-22. Read-only review. Reviewed snapshot
`dfe532c5b060f8a87076c2a1fd2662dc429c42d9` (HEAD `f5c0906`). At 76 % context the supervisor asked for a rotation.
**Session 3 returned its structured output with status partial, as instructed. Its review work is complete: no
check is open. The `verdict` field of that output (NEEDS_FIX) is the conclusion of session 3; it becomes final
when a session returns it without the partial status.**_

## 0. Read this first (continuing session)

Sessions 2 and 3 each did the complete review independently and reached the same result. Each time the full
reading used up the context before the verdict could be returned as final. **Do not read the pack or the three
documents in full again.** The mechanical probes below give current evidence for the criteria in a few seconds
and little context. Return the final verdict before 65 % context.

1. Run `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_snapshot_probe.gd`.
   `mismatches=0` means the 15 builder files are byte-identical to what sessions 2 and 3 reviewed. If the
   supervisor names another snapshot than `dfe532c`, first compare the blob ids of
   `git ls-tree -r -l <sha> -- docs development/autonomy/evidence/00-technical-plan development/autonomy/handovers`
   with the constants in that probe.
2. Run, one per call: `.../rev_interface_probe.gd`, `.../rev_docs_probe.gd -- a`, `-- b`, `-- cd`,
   `.../rev_plan_facts_probe.gd`, `tools/dev/import`, `tools/dev/run_tests`,
   `git status --short --untracked-files=all`. Expected outputs are in `REVIEW.md` section 1 of the reviewer's
   evidence folder.
3. Confirm the two issues by reading only these lines: `docs/ARCHITECTURE.md` 88 to 116 (section 1.3), 143 to
   188 (sections 2.2, 2.3) and 622 to 653 (section 5); `docs/TECHNICAL_PLAN.md` 626 and 627;
   `docs/VISUAL_REFERENCE_MAP.md` 405 to 410.
4. Return the final structured verdict of section 2.

Do not run the builder's `interface_probe.gd`, `api_names_probe.gd` or `plan_probe.gd`: each rewrites a file in
the builder's evidence folder.

## 1. State

The complete record is `development/autonomy/evidence/REV-00-technical-plan/REVIEW.md`: commands with outcomes,
the result of each criterion with its evidence, both issues, observations.

- AC1, AC2, AC3, AC5, AC6, AC7, AC8: pass with current evidence of session 3 (reviewer probes, import, tests,
  working tree, status row; pack, plan, audit, D-022, D-025 and the task definitions read and compared).
- AC4: fails in one element (issue 1). Everything else of AC4 passes.

## 2. Verdict to return

- `task_id` `REV-00-technical-plan`, `reviewed_task_id` `00-technical-plan`, `reviewed_sha` as given by the
  supervisor (session 3: `dfe532c5b060f8a87076c2a1fd2662dc429c42d9`), verdict `NEEDS_FIX`.
- Criteria: AC1, AC2, AC3, AC5, AC6, AC7, AC8 `PASS`; AC4 `FAIL`.
- Issue 1, **`arch-module-phase-tables-disagree`** (minor), `docs/ARCHITECTURE.md`. Section 2.2 defines "Phase"
  as "the phase that builds the module; several numbers mean that the module grows over several phases (section
  5 has the detail)"; section 0 ties "implemented" to "all of its phases". The tables give different phases for:
  Camera (`01` in 2.3 against `01, 03, 09` in 5); Interface (`01, 09` against `01, 02, 06, 09, 10`); LobbyManager
  (`05, 07, 09` against Networking and session `05`); RaceManager (`01, 04, 05`) and RaceEventBus (`01, 05`)
  against Race `01, 03, 04`; PlayerController / MovementComponent (`01` against Input `01, 10` and Movement and
  collision `01, 03`); Momentum / FlowComponent (`01, 02` against Movement `01, 03` and FLOW and skills
  `02, 03`); Debug tools, Capture fixtures, Benchmark harness (`01`, `01`, `00` against "01 onward", "01 onward",
  "00, then every phase"). Of the same kind in section 1.3: `scenes/menus`, `scenes/lobby`, `scenes/results`
  have first phase 05 while Interface lists no 05; `scenes/pickups` has first phase 01 while section 5 puts
  pickups into Phase 04. Fix: make the phase cells of sections 1.3, 2.2, 2.3 and 5 agree.
- Issue 2, **`plan-phase09-evidence-includes-c19`** (minor), `docs/TECHNICAL_PLAN.md` section 3, row 09:
  "Captures C01 to C19", while `docs/VISUAL_REFERENCE_MAP.md` section 3.3 gives C19 (tutorial prompt) to Phase
  10. It fails no criterion by itself and is fixed in the same repair.
- Next action for the supervisor: one repair task for the builder limited to those cells and rows; the builder
  re-runs its `interface_probe.gd` and `api_names_probe.gd` and updates `COMMANDS.md`,
  `api_names_probe_output.txt` and, if a name changed, `api_checks.md`; then a re-review that reads only the
  changed sections and checks that nothing else of the three documents changed.

## 3. Files written by this review

- This handover (sessions 1, 2 and 3, each time at the supervisor's request).
- In `development/autonomy/evidence/REV-00-technical-plan/`: `REVIEW.md`, `rev_snapshot_probe.gd`,
  `rev_interface_probe.gd`, `rev_docs_probe.gd`, `rev_plan_facts_probe.gd` and its output file
  `rev_settings_order.godot`.
- No file of the builder and no project file was modified.
