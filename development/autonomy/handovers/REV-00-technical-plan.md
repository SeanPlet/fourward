# Handover: REV-00-technical-plan (independent review of 00-technical-plan)

_Reviewer session 1, 2026-12-22. Read-only review. Reviewed snapshot `23cce3b802aab2e2aa29bb8b9dd59ace593100cf`
(parents `df472c0`, `374022a`, `d56a82c`, `85439cd`, then HEAD `f5c0906`). The supervisor asked for a rotation at
77 % context. **This session returned `status: partial`. No final verdict exists.** The `verdict` field of its
structured output is provisional, because the schema demands a value._

## 1. Done in session 1

1. **Snapshot identity.** Blob sizes of `git ls-tree -r 23cce3b` (from `git cat-file --batch-check`) equal the byte
   sizes of the working files (`ls -l`) for all 15 files under review. The blob of `docs/DEVELOPMENT_STATUS.md`
   (`1ae7e90`) equals the working-tree side of `git diff HEAD`. `project.godot`, `new_script.gd` and `icon.svg`
   are not in `git status --short`. `git hash-object` was denied by the permission layer, so the untracked files
   rest on size equality.
2. **Read in full:** the three documents under review, the diff of `docs/DEVELOPMENT_STATUS.md`, the builder's
   `api_checks.md`, `COMMANDS.md`, `interface_probe.gd`, `api_names_probe.gd`, `api_names_probe_output.txt`; the
   task definition (`evidence/PLAN-00/TASK_DEFINITIONS.md` section 3); `docs/plans/PHASE_00.md`; pack documents
   MASTER, 01 to 09 and 11 to 13; `docs/REPOSITORY_AUDIT.md`; `docs/KNOWN_ISSUES.md`; `DECISIONS.md` D-013 to
   D-026; `docs/ART_ASSET_PLAN.md` sections 1.1 to 1.6, 8, 11, 12; `docs/VISUAL_REFERENCE_MAP.md` sections 3, 4,
   6.1, 7. Not read: `plan_probe.gd`, `own_scripts_probe.gd`, `interface_probe_generated.txt`, the builder's
   handover.
3. **Verified by reading (evidence: file and lines):**
   - AC1: `docs/TECHNICAL_PLAN.md` lines 28-72 (A-001 to A-034, each verified with evidence or unverified), 74-607
     (TD-001 to TD-020, six fields each), 609-627 (phases 00 to 10 beside the quoted 05 gates), 629-656 (test
     strategy), 658-679 (TR-01 to TR-16), 681-696 (external prerequisites).
   - AC2: TD-001 to TD-017 cover every decision of the task description; TD-010 and TD-012 give exact keys,
     values and file positions; TD-012 keeps `unused_parameter` at 1 because of `new_script.gd`.
   - AC3: TD-017 (lines 482-539): incumbent, 0.83 ms against 8.33 ms with non-overlapping ranges, conditions A, B,
     C, the cannot-start rule (item 4), "applies it unchanged". It agrees with plan section 7.5.
   - AC5: the 11 deliverables and 11 gates of the roadmap read identical to 05; 16 living documents, each with an
     owning phase; nine external prerequisites with what continues; backlog only as "deferred, needs separate
     owner authorisation".
   - AC7: every quote of MASTER, 01, 03, 04, 08, 09 that was checked is verbatim; TD-002 item 5 is right for
     every duration of 01 (only 0.16 s and 0.08 s are not whole ticks at 60 per second); 4,500 and 6,600 ticks
     are right; TD-015 matches D-025; all KI, O and D references match; A-009 to A-011 match the stored PLAN-00
     result files; paths match plan section 7.1.
4. **Checked by tool in the last unit:**
   - Glob `**/*.gd`: twelve scripts exist: `new_script.gd`, six earlier evidence scripts, and five in the
     builder's folder (four probes and `untyped_fixture.gd`). None under `tools/`. So A-015 and A-016 cover every
     script that TD-012 can affect.
   - Glob `tools/dev/*`: `export` and `run_build` exist (premise of A-012 and TD-020).
   - Personal-data search (user name, account, profile paths, mail, machine-name forms) over the four documents,
     the builder's evidence folder and the builder's handover: no match.
   - `development/autonomy/tasks.json`: `00-repo-audit` and `00-visual-reference-map` have `last_result.status`
     `complete`. The task-level status that the roadmap calls "Passed" was **not** read yet.

## 2. Open issue found (minor, provisional)

**`arch-module-phase-tables-disagree`** in `docs/ARCHITECTURE.md`. Section 2.2 says "section 5 has the detail",
but the phase lists differ:

| Module | Section 2.2 or 2.3 | Section 5 |
|---|---|---|
| RaceManager | 01, 04, 05 | row "Race": 01, 03, 04 (nothing for 05) |
| RaceEventBus | 01, 05 | row "Race": 01, 03, 04 (nothing for 05) |
| LobbyManager | 05, 07, 09 | row "Networking and session": 05 only |
| MovementComponent | 01 | row "Movement and collision": 01, 03 |
| PlayerController (input) | 01 | row "Input": 01, 10 |
| Camera (2.3) | 01 | 01, 03, 09 |
| Interface (2.3) | 01, 09 | 01, 02, 06, 09, 10 |

AC4 asks for "the implementing phase of each module", so the two tables should give the same answer. The
continuing session confirms the rows and decides whether this alone prevents PASS.

Observations that are **not** issues: the Phase 09 evidence cell of the technical plan says "C01 to C19" while the
reference map gives C19 to Phase 10; the audit's section 8 row for Phase 03 expects rail collision on Jolt, which
TD-004 decides otherwise with rationale (audit risk A-9 hands over that decision); R11 is stricter than 09
("unless justified" is dropped).

## 3. Next action for the continuing session (essential checks only)

1. Do not re-read the pack. Read this handover, then `docs/ARCHITECTURE.md` sections 2.2, 2.3 and 5 to confirm
   the issue above.
2. Write two own probes into `development/autonomy/evidence/REV-00-technical-plan/` and run them with
   `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/<name>.gd`:
   (a) compile the twelve `gdscript` blocks of `docs/ARCHITECTURE.md` in memory at project levels and with
   `debug/gdscript/warnings/untyped_declaration` at 2, with an untyped control (AC4);
   (b) collect the backticked tokens of the three documents and check that every engine class, `Class.member`,
   known project setting and flag occurs in the text of `api_checks.md` (AC6).
   **Do not run** the builder's `interface_probe.gd`, `api_names_probe.gd` or `plan_probe.gd`: each rewrites a
   file in the builder's evidence folder, which a reviewer may not modify. `own_scripts_probe.gd` must be read
   before deciding whether it writes anything.
3. Grep `.godot/engine_docs` for a sample of the line numbers of `api_checks.md` (AC6), for example
   `ProjectSettings.xml` lines 375, 379, 615, 617 and `@GDScript.xml` line 120.
4. Run `tools/dev/import` (exit 0, no `Parse Error:` or `SCRIPT ERROR:`), `tools/dev/run_tests`, then
   `git status --short` (AC8). Expected dirty paths beside the builder's: this handover and the reviewer evidence
   folder.
5. Grep `development/autonomy/tasks.json` for the task-level `"status"` of `PLAN-00`, `00-repo-audit` and
   `00-visual-reference-map` (roadmap section 2 says "Passed").
6. Grep `evidence/PLAN-00/TASK_DEFINITIONS.md` section 6 (lines 585 to 657) for `0.83`, `ineligible`,
   `render-scale`, `unchanged`: TD-017 must not contradict the definition of task `00-renderer-selection`.
7. Write `REVIEW.md` with the per-criterion evidence into the reviewer evidence folder and return the final
   verdict with `reviewed_sha` `23cce3b802aab2e2aa29bb8b9dd59ace593100cf` and `reviewed_task_id`
   `00-technical-plan`.

## 4. How the supervisor reads the result

`tools/fourward_autonomy/fwa/telemetry.py` line 242 takes `status` before `verdict`, so a review output with
`status: partial` is handled as partial progress and its `next_action` is passed on.

## 5. Files written by this review

- This handover (written twice, at the supervisor's request at 68 % and 77 % context).
- Nothing else. The reviewer evidence folder `development/autonomy/evidence/REV-00-technical-plan/` is empty.
  No file of the builder and no project file was modified. No engine command was run in session 1.
