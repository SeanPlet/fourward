# REV-03-slipstream: reviewer notes (session 1, 2026-12-31)

Independent review of task `03-slipstream`. Reviewed snapshot `34f7a47b58161708f5e5ad3bd05d1aeb71b29ddc`
(HEAD `fc17aa11aed7` plus the uncommitted changes of the task). Read-only: the only files written are in this
folder and the reviewer handover `development/autonomy/handovers/REV-03-slipstream.md` (asked for by the supervisor).

## Commands and outcomes

| # | Command | Outcome |
|---|---|---|
| 1 | `git status --short`, `git rev-parse HEAD`, `git diff HEAD --stat` | 27 tracked files modified, the new files of the task untracked; HEAD `fc17aa11aed7ccd3b70d82eb1943769ab51c464d` |
| 2 | `git cat-file -t 34f7a47...`, `git log -3 ... 34f7a47...` | a commit: "chore(wip): checkpoint mission snapshot for REV-03-slipstream" |
| 3 | `git diff 34f7a47... --stat` | tracked files differ from the snapshot only in the supervisor's `RUN_LOG.jsonl` and `tasks.json`; the untracked files of the task are listed as deletions with the line counts of their snapshot blobs (287, 96, 164, 384, 302, 310 for the two scripts, the kit and the three suites), which are the line counts of the files I read |
| 4 | `git ls-tree 34f7a47... <six new files>` | six blobs listed |
| 5 | `git hash-object <six new files>` | **denied by the permission layer; not run.** Byte identity of the untracked files with the snapshot is therefore shown by the equal line counts of row 3 only |
| 6 | `git diff HEAD -- scripts/... tests/... resources/flow/...` | read whole (the review of the code is below) |
| 7 | `tools/dev/import` | exit 0; both blocks end `[ DONE ]`; no error line |
| 8 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=135 tests=983 failed=0`; `TESTS_HELD files=73 changed=0`; `TESTS_LONG held_back=19 included=0`; `engine_warnings=0`; **`TESTS_DURATION run_msec=59220`**; `test_slipstream_guards.gd` 6 tests 270 ms, `test_slipstream_rules.gd` 7 tests 324 ms, `test_slipstream_snapshots.gd` 5 tests 218 ms |
| 9 | `tools/dev/run_tests -- --long --filter=tests/flow/test_slipstream` | exit 0; `suites=3 tests=20 failed=0`; `TESTS_LONG held_back=0 included=2`; guards 8 tests 818 ms (the two loops of 60 s at 60 and 120 ticks/s) |
| 10 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-slipstream/observer_probe.gd -- --out=res://development/autonomy/evidence/REV-03-slipstream/observer_probe.txt --seeds=2` | exit 0; `OBSERVER_SUMMARY differences=0 errors=0` (`observer_probe.txt`) |
| 11 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-slipstream/observer_routes.gd -- --out=res://development/autonomy/evidence/REV-03-slipstream/observer_routes.txt --seeds=12` | exit 0; `OBSERVER_SUMMARY differences=0 errors=0` (`observer_routes.txt`) |
| 12 | Grep counts in `docs/` | `### TD-059` 1 (TECHNICAL_PLAN), `### 4.28` 1 (ARCHITECTURE), row `03-slipstream` 1 (DEVELOPMENT_STATUS), rows KI-076 2 (KNOWN_ISSUES), section 21 of FLOW_SYSTEM read whole |

Only one whole default run was made by the reviewer (the supervisor asked to stop at 76 % of the context window;
a whole run prints about 15k tokens). The builder recorded 59279, 59247, 59940 and 59950 ms on the same tree.

## The observer probes (rows 10 and 11)

`observer_probe.gd` is my own model of 01 "Slipstream / overtaking", written from the text of 01 and the plan and
not from the code: per racer the ticks of the continuous draft, `floor(3 * (ticks - 0.5 s) / rate)` points due, a
cap of 12 per encounter, an encounter that closes after 2 s in a row outside the range; the range is a rival that
still races 2 to 8 m ahead, at most 0.8 m beside, on the same route, at most 1.8 m higher or lower, with no solid
proxy on the straight line between the two (own segment test on `HazardField.box_at(index, racing_tick + 1)`).
Four racers race with seeded random inputs (no restore during a race) on the open course, the greybox course and
the route fixture, at 60 and 120 ticks/s, under three assignments of the four roles to the slots. Compared after
every tick: the draft points of every racer, `RacerState.draft` (ticks, encounter, ticks outside, total), the meter
against the sum of its FLOW events, combo and grace on courses without skill opportunities, the motion against a
race of that racer alone with the same inputs, and the trace of every role across the assignments.

| Seen in the two runs together | Count |
|---|---:|
| Differences between model and race | 0 |
| Draft points published (`flow_granted` with `draft`) | 2,910 |
| of them 0 FLOW, each at a meter of 100 | 426 |
| Encounters that reached 12 FLOW and paid nothing more | 138 |
| Encounters closed after 2 s outside the range | 441 |
| `draft_started` / `draft_ended` (`capped` 138, `out_of_range` 741, `wall` 63) | 948 / 942 |
| Racer-ticks in the eligible range | 227,823 |
| Pair-ticks inside gap and lateral on two routes / on two levels / with a solid proxy between | 11,450 / 537 / 8,198 |
| Racer-ticks whose motion equals the race of that racer alone, to the byte | 874,388 |
| Role traces equal under another assignment of the slots (of 768) | 768 |
| Boosts started from FLOW (natural overtakes in the pack) | 69 |

## What the code reading found

- The rule is the plan's (section 4.4): bounds inclusive, one encounter per drafter (stricter than a pair), the
  delay again after every break, the part of a point lost at a break, points at a full meter counted in the
  encounter and paid 0.
- Decided once per tick after every racer has moved (`RaceSimulation._judge_drafts`), from motions only; paid
  through `FlowEconomy.grant(SkillEvent.passive(key, 1))`, which never touches combo or grace; key
  `(race, slot, n, 9)`, action code 9 unused before.
- `DraftState` (41 bytes) is written after the ranking for races of more than one racer, version 8; a race of one
  racer writes version 7 and its old 512 bytes. This is how "version raised" and "solo races keep their hashes"
  both hold; each kind refuses the version of the other. Accepted as a faithful reading of the task text.
- Tests of earlier tasks: two suites compare snapshot bytes instead of state hashes (equal or stronger), one event
  loop skips the two draft types, versions and sizes follow the new layout; the four re-pinned hashes in
  `tests/race/test_race_determinism.gd` are the four of the table in `docs/TESTING_GUIDE.md` section 9.3, old and
  new. No pin of a race of one racer is in the diff (`test_recorded_scripts.gd`, `test_skilled_vs_safe.gd`,
  `test_recovery_with_flow.gd`, `test_scripted_race_runs.gd` and `tests/movement/` are unmodified and pass).

## Remarks that are no defect of this task

- The default run has no headroom: 59.2 to 60.0 s in five recorded runs (KI-066 stays OPEN). The next task that
  adds a suite needs the proposed test-time task first.
- The loop of 60 s of D2 runs only in the long run (rule 5 of `docs/TESTING_GUIDE.md` section 5); the default run
  keeps one round of 14 s at 60 ticks/s and the renewal to the tick at both rates.
- A racer standing in a recovery 2 to 8 m behind a rival drafts, and the wall test ignores the height of a proxy
  (both documented in `docs/FLOW_SYSTEM.md` 21.2 and 21.9 and KI-076, both inside the plan text; feel is KI-007).
