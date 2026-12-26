# REV-02-flow-audio-cues: independent review of task 02-flow-audio-cues

Reviewer: claude-opus-5-5, effort max, review session 2, 2026-12-26. Reviewed snapshot
`b16461a6587b794f0c7269ce9b6b82e6f82dead8` (working tree on HEAD `a23db224b7b5`, branch `dev/fourward-autonomy`).
Read-only review; the reviewer wrote only in this folder and, on SUPERVISOR order, its handover.

Session 1 reviewed snapshot `9b02e426` with the same result. Its verdict was rejected only because one evidence
string (`tests/audio/test_audio_cues.gd::<test name>`) was read as a missing path. `git diff --stat 9b02e426 b16461a6`
lists only reviewer files and ledgers, so the builder's work is the same in both snapshots. This session repeated the
checks on the current tree, including an independent rendered ten-race run.

**Verdict: PASS.** AC1 to AC7 pass on current evidence, which the reviewer reproduced. The task is not visual
(`visual: false`), so no capture was judged.

## Snapshot identity
- The tracked diff of the working tree against `b16461a` lists only `development/autonomy/RUN_LOG.jsonl` and
  `tasks.json` (ledgers of the supervisor).
- Untracked builder files: all modification times are at or before 05:21:28 SAST, and the snapshot was taken at
  05:34:39 SAST (RUN_LOG `wip_commit`). Their blob hashes are listed by `git ls-tree -r b16461a`. `git hash-object`
  was denied (needs approval).

## Reproduced commands (outputs in this folder)
| Command | Result |
|---|---|
| `tools/dev/import` | exit 0; no `SCRIPT ERROR:` / `Parse Error:` |
| `tools/dev/run_tests` (run 1, background, reviewer reading files in parallel) | exit 0; `suites=116 tests=857 failed=0`; `run_msec=62736`. The excess is in `tests/hygiene/test_scripts.gd` only (5335 ms vs about 2.9 s); that suite loads every script while the reviewer was reading the same folders, so the run is confounded (`test_runs_reviewer_s2.txt`) |
| `tools/dev/run_tests` (run 2, foreground, alone) | exit 0; `suites=116 tests=857 failed=0`; `run_msec=59158`, 0.84 s below 60 s; only the 3 deliberate probe `ERROR:` blocks (`test_runs_reviewer_s2.txt`) |
| `tools/dev/godot --headless -s res://tests/audio/cue_report.gd` | exit 0; digest `f979c7d9...2513912a`; all 18 rows equal CUES.md (fourth process; `cue_report_reviewer_run_s2.txt`) |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/02-flow-audio-cues/compare_finish_logs.gd` | exit 0; `COMPARE_RESULT lines=10 equal_lines=10 problems=0 node_counts=[253] most_ticks_in_one_frame=3 audio_drivers=["WASAPI"]` |
| `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/REV-02-flow-audio-cues/finish_runs_reviewer_s2.jsonl` | exit 0; 10/10 clean; every `final_hash` / `samples_hash` equal to the builder's rendered log (`finish_logs_reviewer_s2.txt`) |
| `tools/dev/godot --headless --audio-driver WASAPI -s res://development/autonomy/evidence/REV-02-flow-audio-cues/real_driver_probe.gd` | exit 0; `PROBE_RESULT problems=0 driver=WASAPI`; the cues play on the real driver, with the Master bus muted (`real_driver_probe_output_s2.txt`) |
| `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/REV-02-flow-audio-cues/rendered_finish_runs_reviewer.jsonl` | exit 0; `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 ... nodes_first=253 nodes_most=253 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0`; every hash pair equal to the builder's logs; WASAPI, `audio_cues` 0 (`rendered_run_console_reviewer_s2.txt`) |
| `git diff HEAD -- project.godot` | empty |

## Per criterion
- **AC1 PASS.** Typed classes `AudioManager`, `AudioCueRouter`, `AudioVoicePool`, `AudioCueBank`, `AudioCueSynth`,
  `AudioCue` and `AudioCueSet` are in `scripts/audio`; the data is `resources/audio/feedback_cues.tres`. In
  `test_layer_rules.gd`, `LAYERS["audio"] = "P"` and `R6_FOLDERS = ["racers", "audio"]`, and
  `test_no_script_of_the_audio_writes_simulation_state` finds 0. In `test_architecture_scan.gd`, the negative fixture
  `fixtures/r6_state_writes/scripts/audio/plays_cues.gd` gives exactly the findings at lines 9-12 and none at 13-17.
  The code was read in full: it reads state copies and event fields only.
- **AC2 PASS.** `AudioCueSynth` uses additive harmonics plus a seeded 31-bit LCG noise into 16-bit mono
  `AudioStreamWAV` data at run time, with no file, clock or global RNG. CUES.md lists 18 streams with event, seconds,
  samples, 44100 Hz, peak 0.45-0.70 of full scale and SHA-256. Four processes give the same digest.
  `docs/ASSET_LICENSES.md` section 2.9 states the run-time synthesis.
- **AC3 PASS.** `tests/audio/test_audio_cues.gd` (7/7 in both runs) covers the following:
  - every listed event plays its cue exactly once (13 event cues plus the READY / OVERDRIVE READY chimes), and the
    negative cases play nothing;
  - a real `submit_skill_event` refusal and repeated or older ids play nothing;
  - the combo ratios rise strictly, the zero crossings of tiers 1-5 rise strictly, and a climbing combo plays tiers
    1-5 once each;
  - Powerstep, Hyperstep and Gold Step have distinct hashes (1, 2 and 4 notes).

  The router's tags match the emitters: `FlowChange.cause` becomes `context_tags[0]`; the tags are `OUTCOMES`,
  `OUTCOME_TRICK` / `OUTCOME_PERFECT_LANDING`, `TIER_TAGS` and `CAUSE_STEP`. A refused boost or cashout writes a
  skill-log entry only and publishes no event.
- **AC4 PASS.** Under 100 skill events published with no frame time between them, the pool never exceeds the cap.
  The manager holds exactly `voice_cap` (8) players, each with `max_polyphony` 1, so no more than 8 can sound. A hit
  plays in a pool full of skill cues at its own volume, a skill cue is dropped rather than take a hit's voice, and
  nothing is ducked. The event ticks differ in the test, but neither the router nor the pool reads ticks, so this is
  equivalent to one tick.
- **AC5 PASS.**
  - The skilled G2 script with the manager on its bus gives the pinned finish tick, final hash and sample digest of
    `tests/flow/test_skilled_vs_safe.gd` (the race without audio), with no dropped cue.
  - The builder's `rendered_finish_runs.jsonl` holds 10 clean lines with 253 nodes, no dropped tick, `audio_driver`
    WASAPI and `audio_cues` 0. Its hashes are equal to the builder's and the reviewer's headless logs.
  - The game code was final (04:52 SAST) before the rendered run (about 05:02-05:13).
  - The reviewer's own rendered run reproduces it line for line.
- **AC6 PASS.** The `project.godot` diff is empty and every voice plays on the Master bus. The buses of MASTER 14,
  ducking and music are recorded as Phase 09/10 work (TD-056 item 4; ARCHITECTURE 2.2 and section 5 "Audio").
  KI-007 says that what a person hears is unverified.
- **AC7 PASS.** ARCHITECTURE (1.1-1.3, 2.2, 3.3, 5), TD-056, TESTING_GUIDE (1, 9.5, 10.2, 10.4, 16) and the
  DEVELOPMENT_STATUS task-log row are written. `run_msec` was 58695 before and 58822 / 59222 / 59064 after; the
  reviewer's solo run gave 59158 (< 60 s). Import and test outputs are in COMMANDS.md 1.1, 1.2, 4.5, 4.7 and
  5.1-5.3.
- **SCOPE PASS.** Changed files are inside the task scope (`scripts/audio`, `resources/audio`, `scripts/app`,
  `tests/{audio,app,architecture,data}`, the six docs, evidence and handover). No protected file changed. There is no
  music, commentary, settings or downloaded/recorded sound.
- **VISUAL N/A.** The task has `visual: false` and adds no drawn node (AudioManager plus 8 AudioStreamPlayers:
  244 + 9 = 253 nodes).

## Rendered reproduction (supplementary)
`rendered_finish_runs_reviewer.jsonl` and `rendered_run_console_reviewer_s2.txt` show the following:
- Ten clean races: finish tick 3794 and fraction 0.537312303970785 in every race.
- Every `final_hash` and `samples_hash` is equal to the builder's rendered log and to both headless logs.
- 253 nodes at the start and the end of every race, 10427 to 10437 frames, all drawn.
- At most 3 ticks in one frame (race 1 only, as in the builder's run and in 02-flow-hud-feedback), and no dropped
  tick.
- `audio_driver` WASAPI and `audio_cues` 0 in every line.

The run started as a background command and nothing else ran beside it; the reviewer read the whole output.

## Non-blocking observations (not acceptance defects)
1. `AudioManager._play` counts a cue and emits `cue_played` even when its player is outside the tree (no `play()`).
   This cannot happen for the race screen's manager.
2. `AudioCueBank.for_set` shares banks by a sample fingerprint, so a second set with equal samples but other
   volumes or priorities would use the first set's values. This cannot happen with the one data file.
3. A fall (`fell`) plays no cue; the task lists a hit cue only. Worth a look when Phase 09/10 audio work extends
   hazard sounds.
4. In CUES.md, the second cue-report process is cited as COMMANDS 4.3; it is section 4.4 (4.3 is the compare).
5. The default run is at about 59.2 s of 60 s (KI-066 OPEN). Parallel file activity pushed one run to 62.7 s, so
   the next task that adds tests has almost no room.
6. Synthesis costs about 0.11 s once per process, in `RaceScreen._ready` (before a race). This is for task
   `02-phase02-performance` to measure.
7. No cue has been heard by a person (KI-007, honestly reported).
