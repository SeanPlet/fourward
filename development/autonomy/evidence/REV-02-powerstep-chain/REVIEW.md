# REV-02-powerstep-chain: review record

Reviewer: claude-opus-5-5, effort max. Read-only review; writes only in this folder.

## Session 2 (re-review after repair task 02-powerstep-chain-fix1-1): verdict PASS

Reviewed snapshot 568a1f8256963675f94cdd3f3bb98fc10819a1ce (a commit object; working tree over HEAD f08ff9a on
dev/fourward-autonomy). `git diff --stat 568a1f8` shows that the tracked code and docs equal the snapshot (only the
supervisor's ledgers RUN_LOG.jsonl and tasks.json differ). Untracked files show as deletions because they are
untracked; the line counts of the snapshot blobs (powerstep_kit.gd 255, test_powerstep_rules.gd 441) match the
files read from disk. (`git hash-object` was denied by the permission system and was not retried.)

### What the repair changed (`git diff e63e362 568a1f8`)
- `scripts/flow/flow_economy.gd`: `_released` set at the top of `_release` (every judged release, cashed out or
  refused), cleared by `begin`; `released()` getter.
- `scripts/flow/skill_action_validator.gd`: `REASON_RELEASED`; `after_movement` first calls `_release_attempts`
  when `_economy.released()`, before the attempts of the tick are added. It clears the Powerstep flag of every
  unresolved attempt and writes a `released` record (flow 0, tier = charge after the release, 0). The dodge then
  resolves as without E.
- `scripts/flow/skill_state.gd`: comments only. `tests/flow/powerstep_kit.gd`: `play(..., held_from)`.
- `tests/flow/test_powerstep_rules.gd`: new test
  `test_a_transition_qualifies_only_while_e_stays_down_up_to_its_qualification`. It runs 12 cases at 60 and 120:
  perfect, queued and outside-window dodges; a tap; a release during the lane change, a tick before the
  qualification and in the qualifying tick; a release+press inside one tick, both during the lane change and in its
  press tick. It also restores after a release and replays.
- Docs: TD-049 items 2, 3 and 9; FLOW_SYSTEM 15.2, 15.3, 15.5 and 15.8; ARCHITECTURE section 4 blocks plus the
  fix table, and the section 5 FLOW row; the DEVELOPMENT_STATUS task-log row (line 334); KNOWN_ISSUES KI-066 and
  the section H row.
- Evidence: `02-powerstep-chain/COMMANDS.md` gains section 4.7 (the 28 recorded-script pins, old and new), and the
  last row of 4.6 points to it. The comment in `tests/race/test_recorded_scripts.gd` names section 4.7.

### Checks of the reviewer
- Order in `RaceSimulation.step` (lines 196-255): for each racer, `begin`, then `before_movement`, the movement,
  the crash, the validator and `after_movement`, so `_released` never leaks from one racer to another. The validator
  runs whenever an attempt is open (`racer.skills.resolved.has(0)`).
- ISSUE-1 `powerstep-qualifies-without-modifier-held-at-completion`: RESOLVED. The session-1 probe was re-run
  unchanged (`probe_release_timing_session2.log`). Case A is unchanged. B, C and D now give `released`, chain 0,
  charge 0 and no stranded charge, at 60 and 120.
- ISSUE-2 `repin-evidence-omits-28-script-pin-values`: RESOLVED. All 28 old values in COMMANDS.md 4.7 equal
  `PINNED` of `git show HEAD:tests/race/test_recorded_scripts.gd`, and all 28 new values equal the current
  `PINNED`. `FINISHES` is unchanged. The 6 pins of 4.6 equal the `git diff HEAD` of test_race_determinism.gd and
  tests/app/test_scripted_race_runs.gd. No other race suite changed a pin (test_race_events.gd and
  test_race_simulation.gd hold no hashes in their diffs).
- Pack text re-read: 01 lines 37-46 (Powerstep) and 58 ("Complete qualified transition while modifier held"); 06
  line 9 ("no empty zigzag advantage").

### Commands run in session 2 (repository root)
| Command | Outcome |
|---|---|
| `git status`; `git log --oneline -5` | HEAD f08ff9a; the task's modified and untracked files |
| `git cat-file -t` of both snapshot SHAs | both `commit` |
| `git diff --stat e63e362 568a1f8`; `git diff e63e362 568a1f8 -- <code, tests, docs>` | the repair as above |
| `git diff --stat 568a1f8` | tracked files equal the snapshot except the supervisor ledgers |
| `git ls-tree 568a1f8 -- <untracked files>` | blob ids; line counts consistent with disk |
| `git show HEAD:tests/race/test_recorded_scripts.gd` | the 28 old pins, matching 4.7 |
| `git diff HEAD -- <re-pinned race suites>` | the 6 pins of 4.6 match; no other pins |
| `tools/dev/import` | Exit 0; first_scan_filesystem and loading_editor_layout [ DONE ]; no SCRIPT ERROR / Parse Error |
| `tools/dev/run_tests` | Exit 0; TESTS_SUMMARY suites=98 tests=781 failed=0; TESTS_DURATION run_msec=59028; engine_warnings=0; only the 3 deliberate ERROR probe blocks |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-powerstep-chain/probe_release_timing.gd` | Exit 0; `probe_release_timing_session2.log` |
| `tools/dev/run_tests -- --long --filter=tests/flow/` | Exit 0; suites=11 tests=64 failed=0; TESTS_LONG included=2; run_msec=36069 |
| `tools/dev/run_tests -- --long --filter=tests/race/` | Exit 0; suites=8 tests=72 failed=0; TESTS_LONG included=3; run_msec=30752 |
| `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=3` | Exit 0; wrong_replays=0; solo 60 Hz median 28.01 us (min 24.20); four racers 98.66 us (headless editor numbers, not frame times) |

### Observations (non-blocking, no acceptance criterion affected)
- With the repair, a chain whose E is up (`chain_count > 0` and `modifier_held` false) can no longer be reached,
  yet `PowerstepState.read_from` and `RaceSimulation._powerstep_belongs` still accept it. Two places rely on it:
  TD-049 item 10, which says restore refuses unreachable states, and `tests/flow/test_flow_crash.gd`
  `_restore_with_flow`, which injects exactly that state. The crash path under test does not read
  `modifier_held`, so the proof stands. A restored chain of that kind only waits for the next press or release of
  E, which gives no advantage a player could not get.
- TD-049 item 10 and FLOW_SYSTEM lines 384 and 893 still point to "COMMANDS.md section 4.6" for the old and new
  values. The last row of 4.6 points on to 4.7, so the values can still be traced.
- KI-066 stays OPEN: the default run measured 59028 ms here, about 1 s below 60 s.

## Session 1: verdict NEEDS_FIX (snapshot e63e3625a3b8268b24b35f9a038c503b8c1feea7)

| Command | Outcome |
|---|---|
| `git status`, `git rev-parse HEAD`, `git diff HEAD` (code, tests, docs) | HEAD f08ff9a; the 40 changed files of the task |
| `tools/dev/import` | Exit 0; first_scan_filesystem and loading_editor_layout [ DONE ]; no SCRIPT ERROR / Parse Error |
| `tools/dev/run_tests` | Exit 0; TESTS_SUMMARY suites=98 tests=780 failed=0; TESTS_DURATION run_msec=58698; engine_warnings=0; only the 3 deliberate ERROR probe blocks |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-powerstep-chain/probe_release_timing.gd` | Exit 0; output in `probe_release_timing.log` |

Issues (both resolved in session 2):
1. `powerstep-qualifies-without-modifier-held-at-completion` (major): 01 "Perfect actions", Powerstep row:
   "Complete qualified transition while modifier held." A lane change with E down only in its press tick (E up 9
   / 18 ticks before the lane change completes) still qualified: record `granted`, +10 FLOW, chain 1, charge 1
   (probe case B at 60 and 120). Case D (a release in the qualifying tick) stranded a charge created with E up.
2. `repin-evidence-omits-28-script-pin-values` (minor): COMMANDS.md 4.6 listed old and new values for only 6 race
   pins; the 28 recorded-script pins had no values.
