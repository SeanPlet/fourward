# Handover: REV-01-race-simulation (independent review of 01-race-simulation)

_Reviewer session 1, claude-fable-5-2 / max, 2026-12-24. Second and last update, written at the
supervisor's request at 75 % of the context window. Read-only review: the reviewer wrote this file and
`development/autonomy/evidence/REV-01-race-simulation/finish_runs_review.jsonl`, nothing else._

- Reviewed task id: `01-race-simulation`
- Reviewed snapshot (`reviewed_sha`): `a1f3249366f9339eed58c74122cec9d67ec2da82`
- Repository HEAD: `d44dec722a959c79ef6aa4cbd10467c97d38fc8d` on `dev/fourward-autonomy`; the work under
  review is uncommitted in the working tree.

## 1. State: the review is finished

Every step of the list in the first version of this file is done. When the supervisor's message of 75 %
arrived, all evidence was gathered and only the verdict was left to write. The verdict schema of a review
has no `status` field (only `verdict`: PASS, NEEDS_FIX, BLOCKED), so a "partial" result cannot be expressed
without stating something false. The session therefore stopped all further reading and returned the
verdict that the evidence supports: **PASS, all twelve criteria PASS, no issue.** No fresh session needs to
continue. If the supervisor starts one anyway, it can repeat the commands of section 2 (about three
minutes) and compare with the results below.

## 2. Commands run by the reviewer (each one call, from the repository root) and their outcomes

| Command | Outcome |
|---|---|
| `git status --short` (start) | 10 modified, 8 untracked paths; matches the changed files of the task |
| `git rev-parse HEAD` | `d44dec722a959c79ef6aa4cbd10467c97d38fc8d` |
| `git diff HEAD --stat` | 10 files, 1429 insertions, 102 deletions |
| `git diff HEAD -- tests/architecture/test_interface_document.gd tests/architecture/test_layer_rules.gd` | the eleven race classes and scripts added to the lists; floor of scanned scripts 19 to 30 |
| `tools/dev/import` | exit 0; progress lines only; no `SCRIPT ERROR:`, no `Parse Error:` |
| `tools/dev/run_tests` | exit 0; 55 suites, each `failed=0 skipped=0`; `TESTS_DURATION run_msec=47868`; `TESTS_INFO passed=496 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=55 tests=496 failed=0` |
| `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/REV-01-race-simulation/finish_runs_review.jsonl` | exit 0; ten `FINISH_RUN` lines, all `clean:true`; `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60` |
| `cmp` of the builder's `finish_runs.jsonl` and `finish_runs_review.jsonl` | no output, exit 0: the two files are equal byte for byte |
| `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=1` | exit 0; label "headless editor-binary numbers, not frame times"; one racer 22.72 / 20.32 usec per step (60 / 120 per second), four racers 60.22 to 71.25 usec; restore plus replay of 30 ticks median 694 / 703 usec (1 racer), 2336 / 2291 usec (4 racers); `wrong_replays=0`; the two `NO_INPUT_RACE` lines equal the builder's (end ticks 4114 and 8226, `all_finished`) |
| `git diff HEAD -- docs/KNOWN_ISSUES.md` | KI-013 updated, KI-042 resolved and moved to section E, head note added |
| `git status --short` (end) | new against the start: only `development/autonomy/evidence/REV-01-race-simulation/` and this file |

Read in full: `docs/plans/PHASE_01.md`; the task entry of `development/autonomy/tasks.json`; pack 01, 03,
04 and 13; the eleven scripts of `scripts/race`; `scripts/movement/movement_integrator.gd` and
`hazard_field.gd`; `resources/maps/greybox_course.tres` and `greybox_scripts/clean_01.tres`; all of
`tests/race/`; `tests/data/test_course_data.gd`; the builder's `COMMANDS.md`, `finish_runs.jsonl` and
`step_cost.log`. Checked by targeted search and partial reads only: `docs/TECHNICAL_PLAN.md` (TD-033 head,
item 11 to the links; TD-034 items 1 to 3; rows A-022, A-024, A-048, A-049), `docs/ARCHITECTURE.md`
(eleven marks "Implemented by task `01-race-simulation`", sections 4.6, 4.10, 4.16, 4.17, the row "Race" of
section 5), `docs/DEVELOPMENT_STATUS.md` (row of the task), pack 05 (row of Phase 01).

## 3. Result per criterion

AC1 to AC12: PASS. The one judgement that a later reader should know:

- **AC10.** On the unchanged greybox course at base speed a race of four without input *finishes* after
  65.6 s (reproduced: `NO_INPUT_RACE ... end=[&"all_finished"]`), because a hit of a static hazard is a minor
  hit that does not stop a racer and the gap is spent after one fall (rules of the accepted task
  `01-collision-recovery`, TD-031). The criterion is met by two races without input in which nobody can
  reach the gate: the unchanged course with the 110 s limit of the data file and racers at 0.5 to 0.2 of
  the base speed, and a course copy with an 8 s limit. Both end in the last tick of the limit with the tag
  `time_limit`, every racer ranked by progress (compared with a ranking computed without the ranking code)
  and marked `did_not_finish`, at 60 and 120 ticks per second; limit and countdown are fields of the course
  resource. The builder states the fact in TD-033 item 11, COMMANDS.md 4.4 and 5.5 and the status row. A
  base-speed race without input cannot reach 110 s on a course with a 45 to 75 s clean run under the pack
  recovery values, so the reading "a race without input in which nobody finishes" is the only one that
  the other binding requirements allow.

Observations that block nothing (for later tasks):

1. `CleanFinishChecker.problems()` reports a run that saw no countdown tick at all; it does not report
   one that starts in the middle of the countdown. The suite compares `countdown_ticks` with the start
   tick itself. Task `01-playable-race-loop`, which reuses the checker, should do the same.
2. The default run takes 47.9 s of its 60 s here (builder: 48.3 s). Nine Phase 01 tasks follow
   (`docs/TESTING_GUIDE.md` section 9.6 says where to trim).
3. COMMANDS.md describes the import output of the final run instead of quoting it (a verbatim import
   output is in 2.1), and its section 6 was written from notes; both are stated there by the builder.
4. The ledger entry of the build task in `tasks.json` showed another snapshot id (`9f4c8a26...`) when it
   was read; the verdict uses the id that the review task gave. Not examined further.

## 4. Not verified by this review

Nothing is rendered in this task. Hashes and costs are editor-binary values on this one machine. The
builder's thirteen bite runs (COMMANDS.md 7.2) were read and the reverted lines were seen in the code, but
the runs were not repeated, because a reviewer may not change project files.
