# Handover: REV-01-race-simulation (independent review of 01-race-simulation)

_Reviewer session 2, claude-fable-5-2 / max, 2026-12-24. Written at the supervisor's request at 67 % of the
context window. Read-only review: this session wrote this file and
`development/autonomy/evidence/REV-01-race-simulation/finish_runs_review_s2.jsonl`, nothing else.
(`finish_runs_review.jsonl` in the same folder is from session 1.)_

- Reviewed task id: `01-race-simulation`
- Reviewed snapshot (`reviewed_sha`) of session 2: `5d808e12186986a2b29b09ebc30adf1cfeb1a678`
  (session 1 was given `a1f3249366f9339eed58c74122cec9d67ec2da82`; use the id that the task prompt gives).
- Repository HEAD: `d44dec7` on `dev/fourward-autonomy`; the work under review is uncommitted in the tree.

## 1. Why the verdict of session 1 was invalid, and the fix

The verdict of session 1 (PASS, twelve criteria) was rejected with "cites missing evidence" for four
entries. The four tests exist (`tests/race/test_race_progress.gd` lines 143, 240 and 510;
`tests/race/test_race_simulation.gd` line 486). The cause is the form of the evidence text:
`tools/fourward_autonomy/fwa/review.py` (`_looks_like_path`) treats every evidence string **without a
space** that contains `/` or ends in a file extension as a path and checks that it exists. A string
`tests/race/x.gd::test_name` has no space, so it was looked up as a file.

**Rule for the verdict:** every evidence string is either one exact existing repository path and nothing
else, or a sentence with spaces (test names go into such sentences, e.g. "test
test_a_racer_beyond_a_checkpoint_that_it_did_not_cross_cannot_finish in the progress suite").

## 2. State: evidence gathered again in session 2; only the verdict is left

All commands were repeated on the tree of this snapshot, each as one call from the repository root:

| Command | Outcome |
|---|---|
| `git status --short` | 10 modified, 11 untracked paths; the files of the task plus the review files |
| `tools/dev/import` | exit 0; progress lines only; no `SCRIPT ERROR:`, no `Parse Error:` |
| `tools/dev/run_tests` | exit 0; 55 suites, each `failed=0 skipped=0` (race suites 3, 13, 5, 8, 6, 12, 14, 9 tests; architecture 11, 6, 6; `tests/data/test_course_data.gd` 9); `TESTS_DURATION run_msec=48144`; `TESTS_INFO passed=496 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=55 tests=496 failed=0` |
| `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/REV-01-race-simulation/finish_runs_review_s2.jsonl` | exit 0; ten `FINISH_RUN` lines, all `clean:true`, finish tick 3794; `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60` |
| `cmp development/autonomy/evidence/01-race-simulation/finish_runs.jsonl development/autonomy/evidence/REV-01-race-simulation/finish_runs_review_s2.jsonl` | no output, exit 0: equal byte for byte |
| `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=1` | exit 0; label "headless editor-binary numbers, not frame times"; one racer 22.34 / 18.62 usec per step (60 / 120), four racers 65.06 to 68.34 usec; restore plus replay of 30 ticks median 696 / 2315 / 696 / 2331 usec; `wrong_replays=0`; `NO_INPUT_RACE` lines equal the builder's (end ticks 4114 and 8226, `all_finished`) |
| `git diff HEAD --stat` | 10 tracked files, 1480 insertions, 102 deletions (includes the ledger files of the supervisor) |

Read in full in session 2: the task entry of `development/autonomy/tasks.json` (description, twelve
criteria, builder result); `docs/plans/PHASE_01.md`; pack 01, 03 and 04; all eleven scripts of
`scripts/race`; `tests/race/race_kit.gd`, `finish_runs.gd` and the eight suites of `tests/race`;
`tests/data/test_course_data.gd`; `resources/maps/greybox_course.tres`; the builder's `finish_runs.jsonl`
and `step_cost.log`; `COMMANDS.md` sections 5.1 to 5.6, 7.1, 7.3 and 7.4; `docs/TECHNICAL_PLAN.md` TD-033
and TD-034 and the rows A-022, A-024, A-048, A-049.

## 3. Result per criterion

AC1 to AC12: PASS on the evidence above. No defect of the code or the tests was found. Judgements and
observations that the verdict states:

- **AC10.** On the unchanged course at base speed a race of four without input finishes after 65.6 s
  (reproduced). Pack 01 gives recoveries of 0.35, 1.2 and 1.5 s and MASTER 9 makes only train impacts
  major, so an idle racer always runs on; a 45 to 75 s course cannot hold an idle racer for 110 s. The
  criterion is shown by two races without input in which nobody can reach the gate
  (`test_slow_racers_without_input_meet_the_limit_of_the_data_file`: unchanged course, 110 s of the data
  file, multipliers 0.5 to 0.2; `test_a_race_without_input_ends_at_the_hard_limit_ranked_and_not_finished`:
  copy with an 8 s limit): last tick of the limit, tag `time_limit`, everyone `did_not_finish`, ranking
  equal to an order computed without the ranking code, both rates. Limit and countdown are exported
  fields of the course. The builder discloses it (TD-033 item 11, COMMANDS.md 5.5).
- Observation (minor, documentation): TD-033 item 3 (line 1324 of `docs/TECHNICAL_PLAN.md`) puts
  "Racers do not hard-body block one another" in quotation marks as a text of 01. 01 says "Make
  player-body collisions nonblocking unless an explicit attack applies"; the meaning is the same, the
  wording is not in the pack. The same words stand in TD-031 (line 1081) of the accepted task before.
- Observation: `CleanFinishChecker.problems()` reports a run that saw no countdown tick, not one that
  starts in the middle of the countdown; the suite compares `countdown_ticks` with the start tick.
- Observation: the default run takes 48.1 s of its 60 s.

## 4. Next action

Return the structured verdict (task_id `REV-01-race-simulation`, reviewed_task_id `01-race-simulation`,
reviewed_sha as given in the task prompt), with the evidence rule of section 1. Still to confirm by three
short searches before it, if context allows (session 1 confirmed all three): `docs/KNOWN_ISSUES.md` holds
KI-013 and KI-042 updated, `docs/ARCHITECTURE.md` holds the marks "Implemented by task
`01-race-simulation`", `docs/DEVELOPMENT_STATUS.md` holds the row of the task; and that
`max_replay_ticks` is 30 in `resources/movement/simulation_config.tres`.

## 5. Not verified by this review

Nothing is rendered in this task. Hashes and costs are editor-binary values on this one machine. The
builder's thirteen bite runs (COMMANDS.md 7.2) were not repeated, because a reviewer may not change
project files.
