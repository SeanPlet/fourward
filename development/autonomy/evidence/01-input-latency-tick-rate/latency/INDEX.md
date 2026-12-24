# Latency results of task 01-input-latency-tick-rate

Gate criterion G2 by the definitions L1 to L3 of `docs/plans/PHASE_01.md` section 4.2; the instrument is
`docs/BENCHMARKING.md` section 15; the decision is TD-041 of `docs/TECHNICAL_PLAN.md`. Every command and its
printed line is in `../COMMANDS.md`. All runs: reference PC (i7-8700K, RTX 3080 Ti, Windows 10 19045),
window 1920x1080 on a 2560x1440 screen, VSync disabled by the instrument, presses injected from a second
thread at seeded times (no allowance: `../COMMANDS.md` section 2), default seed 20261224, 300 complete
presses requested per run.

File names: `<build>_<rate>tps_<cap>[_r2].json`, build `editor` (the pinned editor binary, a debug build)
or `export` (the exported release build `builds/fourward_latency/fourward_latency.exe`, copied byte for byte
by `../copy_exported_results.gd`); cap `cap120`, `cap60` or `uncapped`. `_r2` is a second run of the same
condition with the same seed. The columns below are read from the files by
`../latency_summary.gd -- --markdown` (its output is in `../COMMANDS.md`); p50 to max are of
`total_with_allowance`, the injection to the end of drawing of the first frame that shows the response.

**Only the exported release build at frame cap 120 is judged against L3** (p99 at most 33.3 ms); every
other condition is recorded without a target (plan section 4.2).

## The L3 verdict on the binding condition (exported release build, frame cap 120)

The rule fixed before the first exported run (`../COMMANDS.md` section 6): two runs per rate, L3 met only
if every run meets it; the pooled values are `latency_summary.gd -- --pool=...` (`../COMMANDS.md` section
8.3). Milliseconds of `total_with_allowance` (allowance 0).

| Ticks per second | Run | File | Presses | p50 | p95 | p99 | Max | L3 (p99 at most 33.3 ms) |
|---|---|---|---|---|---|---|---|---|
| 60 | 1 | `export_60tps_cap120.json` | 300 | 11.672 | 23.639 | 25.573 | 25.726 | met |
| 60 | 2 | `export_60tps_cap120_r2.json` | 300 | 9.784 | 17.335 | 17.821 | 17.853 | met |
| 60 | both | the two files pooled | 600 | 10.966 | 21.07 | 25.342 | 25.726 | met |
| 120 | 1 | `export_120tps_cap120.json` | 300 | 7.516 | 16.766 | 17.659 | 19.049 | met |
| 120 | 2 | `export_120tps_cap120_r2.json` | 300 | 6.032 | 11.264 | 15.887 | 17.213 | met |
| 120 | both | the two files pooled | 600 | 6.702 | 16.184 | 17.533 | 19.049 | met |

**L3 is met at 60 and at 120 ticks per second; by the rule of plan section 4.2, 60 ticks per second is
confirmed (TD-041).** The target was not changed.

## Every result file

### The sixteen latency results (twelve conditions; the binding one and the editor cap-120 and cap-60 conditions at 60 ticks per second run twice)

Rows as printed by `../latency_summary.gd -- --markdown` (`../COMMANDS.md` section 11.2); the two cost rows
of that output stand in the next table. "Lost / doubled" is L1; "L2 exceptions" counts the presses that the
instrument replaced (next sections); "L3" says "binding" only for the exported release build at frame cap
120.

| File | Build | Ticks/s | Cap | Valid | Presses | p50 ms | p95 ms | p99 ms | Max ms | L2 exceptions | Lost / doubled | L3 (p99 <= 33.3 ms) | Mean FPS |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `editor_120tps_cap120.json` | editor | 120 | 120 | yes | 300 | 5.903 | 9.387 | 9.797 | 10.002 | 1 | 0 / 0 | meets (recorded) | 120.0 |
| `editor_120tps_cap60.json` | editor | 120 | 60 | yes | 300 | 9.235 | 17.287 | 18.042 | 18.292 | 3 | 0 / 0 | meets (recorded) | 60.01 |
| `editor_120tps_uncapped.json` | editor | 120 | uncapped | yes | 300 | 4.982 | 9.249 | 9.932 | 11.719 | 0 | 0 / 0 | meets (recorded) | 1195.81 |
| `editor_60tps_cap120.json` | editor | 60 | 120 | yes | 300 | 9.722 | 17.442 | 18.021 | 18.511 | 0 | 0 / 0 | meets (recorded) | 120.0 |
| `editor_60tps_cap120_r2.json` | editor | 60 | 120 | yes | 300 | 11.721 | 22.789 | 24.929 | 26.024 | 0 | 0 / 0 | meets (recorded) | 120.0 |
| `editor_60tps_cap60.json` | editor | 60 | 60 | yes | 300 | 9.22 | 17.017 | 18.223 | 18.499 | 2 | 0 / 0 | meets (recorded) | 60.0 |
| `editor_60tps_cap60_r2.json` | editor | 60 | 60 | yes | 300 | 12.984 | 29.979 | 34.181 | 34.345 | 3 | 0 / 0 | does not meet (recorded) | 60.01 |
| `editor_60tps_uncapped.json` | editor | 60 | uncapped | yes | 300 | 8.341 | 17.249 | 17.729 | 17.896 | 0 | 0 / 0 | meets (recorded) | 1241.82 |
| `export_120tps_cap120.json` | export_release | 120 | 120 | yes | 300 | 7.516 | 16.766 | 17.659 | 19.049 | 1 | 0 / 0 | meets (binding) | 120.0 |
| `export_120tps_cap120_r2.json` | export_release | 120 | 120 | yes | 300 | 6.032 | 11.264 | 15.887 | 17.213 | 1 | 0 / 0 | meets (binding) | 120.0 |
| `export_120tps_cap60.json` | export_release | 120 | 60 | yes | 300 | 9.219 | 17.271 | 17.983 | 18.668 | 3 | 0 / 0 | meets (recorded) | 60.01 |
| `export_120tps_uncapped.json` | export_release | 120 | uncapped | yes | 300 | 4.894 | 8.897 | 9.646 | 11.859 | 1 | 0 / 0 | meets (recorded) | 1222.72 |
| `export_60tps_cap120.json` | export_release | 60 | 120 | yes | 300 | 11.672 | 23.639 | 25.573 | 25.726 | 0 | 0 / 0 | meets (binding) | 119.13 |
| `export_60tps_cap120_r2.json` | export_release | 60 | 120 | yes | 300 | 9.784 | 17.335 | 17.821 | 17.853 | 0 | 0 / 0 | meets (binding) | 120.0 |
| `export_60tps_cap60.json` | export_release | 60 | 60 | yes | 300 | 8.988 | 17.146 | 18.101 | 18.505 | 2 | 0 / 0 | meets (recorded) | 60.0 |
| `export_60tps_uncapped.json` | export_release | 60 | uncapped | yes | 300 | 8.482 | 17.288 | 17.92 | 18.436 | 0 | 0 / 0 | meets (recorded) | 1260.59 |

All twelve conditions have a valid result with 300 presses (each condition at least one file; the four
repeated ones two). **The only file over 33.3 ms is `editor_60tps_cap60_r2.json` (p99 34.181 ms): the editor
binary at frame cap 60, a condition without a target.** In it 91 of the 143 lane changes were drawn one
frame after the frame of their start tick, and at cap 60 a frame lasts 16.7 ms (KI-056; its first run,
`editor_60tps_cap60.json`, had p99 18.223 ms). Every press of every run was spread over the frame phase
and the tick phase: each tenth of both holds at least 8 presses in every run (PHASE lines, `../COMMANDS.md`
section 11.1).

### The two cost results (exported release build, frame cap 120; `docs/TECHNICAL_PLAN.md` TD-041 item 3, A-051)

The cells as printed by the same command; a share is of the 8.33 ms frame of 120 FPS, the step counted 0.5
times per frame at 60 ticks per second and once at 120, the restore with its replay of 30 ticks once.

| File | Build | Ticks/s | Cap | Valid | Frames timed | Step of four racers | Step share | Restore + replay of 30 ticks | Its share | Wrong replays | Mean FPS |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `export_60tps_cost.json` | export_release | 60 | 120 | yes | cost: 3000 frames | step median 74.0 us, p99 142.0 us, max 219.0 us | share median 0.0044, p99 0.0085 | restore+replay median 1558.0 us, p99 2522.0 us, max 4375.0 us | share median 0.187, p99 0.3026 | wrong replays 0 | 119.72 |
| `export_120tps_cost.json` | export_release | 120 | 120 | yes | cost: 3000 frames | step median 72.0 us, p99 131.0 us, max 261.0 us | share median 0.0086, p99 0.0157 | restore+replay median 1529.0 us, p99 2059.0 us, max 3738.0 us | share median 0.1835, p99 0.2471 | wrong replays 0 | 119.43 |

Shares of the maxima (SUMMARY lines, section 11.1): step 0.0131 and 0.0313, restore + replay 0.525 and
0.4486. 2 971 replays per rate, none with a wrong hash.

## L2 exceptions of the exported runs

The same kind as in every editor run (next section): `the action did not start`, the edge in the first
tick after the arrival (`edge_tick == next_tick`), the racer in a minor recovery when the edge tick began.
The two binding runs at 60 ticks per second have none.

| File | Samples (action, edge tick) | `mode_at_edge` / `recovery_at_edge` |
|---|---|---|
| `export_120tps_cap120.json` | 77 (lane_right, 5940) | GROUNDED / MINOR |
| `export_120tps_cap120_r2.json` | 117 (slide, 1613) | GROUNDED / MINOR |
| `export_120tps_cap60.json` | 253 (jump, 5095), 255 (slide, 5311), 257 (jump, 5525) | GROUNDED / MINOR in each |
| `export_120tps_uncapped.json` | 113 (jump, 1000) | GROUNDED / MINOR |
| `export_60tps_cap60.json` | 215 (slide, 1426), 250 (lane_right, 2568) | GROUNDED / MINOR in each |

In all, 17 exceptions in 4 817 attempted presses of the 16 files: 9 of 2 409 on the editor binary, 8 of
2 408 on the exported build (`../COMMANDS.md` section 11.1).

## L2 exceptions of the editor runs

An exception is a press that broke L2 (`LatencyStats.l2_problem`); the instrument replaced it with a new
press, so every run still holds 300 complete presses. The lines are the `EXC` lines of
`../latency_summary.gd` (`../COMMANDS.md` section 11).

| File | Samples | What the file records | Explanation |
|---|---|---|---|
| `editor_60tps_cap60.json` | 215 (slide), 250 (lane_right) | `the action did not start`; notes `the drawn racer changed before the action started`, `given up after 1500 ms` | First version of the instrument, which did not yet record the racer's mode and recovery at the edge tick. The edge was in the first tick after the arrival (`edge_tick == next_tick`). The cause is inferred, not recorded in this file: the drawn racer changed without the action, which is what a hit or a fall during the seeded delay does; the later version recorded a minor recovery at the edge tick in every exception of this kind, and the exported run of the same condition and seed (`export_60tps_cap60.json`) had its two exceptions at the same samples and ticks (215, tick 1426; 250, tick 2568), recorded there as minor recoveries |
| `editor_60tps_cap60_r2.json` | 110, 151, 223 | `the action did not start`; note `the racer was not calm when the edge tick began (GROUNDED, recovery MINOR)` | A minor hit landed during the seeded delay between the calm check and the injection; 01 starts no action during a recovery. Edge in the first tick after the arrival in each |
| `editor_120tps_cap120.json` | 117 | the same reason and note, and `the drawn racer changed before the action started` | As above |
| `editor_120tps_cap60.json` | 253, 255, 257 | the same reason and notes | As above |

No editor run had an exception of another kind: in every press of every run the edge was in the
`InputFrame` of the first tick stepped after the frame that received the press, and wherever the action
could start under the rules of 01 it started in that tick.

## Lane changes drawn one frame later (KI-056)

Lag is the drawn frame minus the frame of the start tick (`LAGS` and `FRACTION` lines of
`../latency_summary.gd`). Jumps and slides were drawn in the frame of the start tick in every press of every
run. Lane changes were drawn one frame later when the frame of the start tick stepped one tick and was drawn
at interpolation fraction exactly 0 (`editor_60tps_cap120_r2.json`: all 83 such presses one frame later, all
53 others in the start frame; `../COMMANDS.md` section 5.2): `RacerStandIn.show_motion` then draws the
lateral position of the tick before the start tick. This is the visual delay of up to one tick that TD-002
item 4 accepts, not a defect of the input path, and it is part of every measured total. It is why the same
condition gave p99 18.021 and 24.929 ms in two editor runs, and 25.573 and 17.821 ms in the two exported
binding runs at 60 ticks per second.

FRACTION lines (lane changes by lag 0 / 1 / 2+, start frame at fraction 0 and above 0; frames of the race at
fraction 0):

| File | Start fraction 0 | Start fraction above 0 | Race frames at fraction 0 |
|---|---|---|---|
| `export_60tps_cap120.json` | [1, 93, 0] | [42, 0, 0] | 7 494 of 23 000 |
| `export_60tps_cap120_r2.json` | [0, 0, 0] | [136, 0, 0] | 12 of 23 007 |
| `export_120tps_cap120.json` | [0, 101, 0] | [41, 0, 0] | 14 163 of 21 959 |
| `export_120tps_cap120_r2.json` | [0, 16, 0] | [126, 0, 0] | 3 448 of 21 973 |
| `editor_60tps_cap120_r2.json` | [0, 83, 0] | [53, 0, 0] | 8 615 of 23 005 |
| `editor_120tps_cap60.json` | [93, 0, 0] | [40, 0, 0] | 8 294 of 12 704 |

Every other file with fractions has fewer than 10 frames at fraction 0 and no lane change drawn late. A
check of every lane change against the rule (`../lane_lag_check.gd`, `../COMMANDS.md` section 11.3) found
two kinds of exception, both explained:

- `editor_120tps_cap60.json`, 93 lane changes drawn at once at fraction 0: at 120 ticks per second and
  frame cap 60 a frame steps two ticks, and the start tick is the first of them; at fraction 0 the frame
  draws that first tick, so the lane change is seen at once.
- `export_60tps_cap120.json`, sample 263: a hit in its start tick changed the clip (stumble), which is part
  of the drawn signature, in the start frame.

Why a run has thousands of frames at fraction exactly 0: the engine passes most frames exactly the interval
of the frame cap as their time (DELTA lines: 1/120 s in 21 939 of 21 960 frames of
`export_120tps_cap120.json`), so the accumulator keeps the phase it had at the start of the race.

## Files that are not conditions, and the first instrument version

- `trials/trial_01.json` (20 presses) and `trials/trial_02_cap60_fraction.json` (60 presses): trials with
  fewer than 300 presses, `valid_measurement` false by design; kept as the record of the checks of
  `../COMMANDS.md` sections 3 and 5.1.
- `trials/trial_03_cost_editor.json`: a trial of the cost mode on the editor binary (600 frames; valid as a
  cost run, no wrong replay), run once before the exported cost runs because no earlier session had run the
  cost mode (`../COMMANDS.md` section 8.5). Not a result: the cost is recorded for the exported build only.
- `editor_60tps_cap120.json` and `editor_60tps_cap60.json` come from the first version of the instrument,
  before `mode_at_edge`, `recovery_at_edge`, `scheduled_tick`, the interpolation fractions and
  `frames.process_delta` were recorded. Their times and ticks are measured in the same way; they are valid
  results of their conditions and are kept and listed beside the `_r2` runs of the later version.
