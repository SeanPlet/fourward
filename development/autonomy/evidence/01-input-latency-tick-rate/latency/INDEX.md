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

TABLES_FOLLOW

## L2 exceptions of the editor runs

An exception is a press that broke L2 (`LatencyStats.l2_problem`); the instrument replaced it with a new
press, so every run still holds 300 complete presses. The lines are the `EXC` lines of
`../latency_summary.gd` (`../COMMANDS.md` section 11).

| File | Samples | What the file records | Explanation |
|---|---|---|---|
| `editor_60tps_cap60.json` | 215 (slide), 250 (lane_right) | `the action did not start`; notes `the drawn racer changed before the action started`, `given up after 1500 ms` | First version of the instrument, which did not yet record the racer's mode and recovery at the edge tick. The edge was in the first tick after the arrival (`edge_tick == next_tick`). The cause is inferred, not recorded in this file: the drawn racer changed without the action, which is what a hit or a fall during the seeded delay does; the later version recorded a minor recovery at the edge tick in every exception of this kind |
| `editor_60tps_cap60_r2.json` | 110, 151, 223 | `the action did not start`; note `the racer was not calm when the edge tick began (GROUNDED, recovery MINOR)` | A minor hit landed during the seeded delay between the calm check and the injection; 01 starts no action during a recovery. Edge in the first tick after the arrival in each |
| `editor_120tps_cap120.json` | 117 | the same reason and note, and `the drawn racer changed before the action started` | As above |
| `editor_120tps_cap60.json` | 253, 255, 257 | the same reason and notes | As above |

No editor run had an exception of another kind: in every press of every run the edge was in the
`InputFrame` of the first tick stepped after the frame that received the press, and wherever the action
could start under the rules of 01 it started in that tick.

## Lane changes drawn one frame later (KI-056)

Lag is the drawn frame minus the frame of the start tick (`LAGS` and `FRACTION` lines of
`../latency_summary.gd`). Jumps and slides were drawn in the frame of the start tick in every press of every
run. Lane changes were drawn one frame later exactly when the frame of the start tick was drawn at
interpolation fraction exactly 0 (`editor_60tps_cap120_r2.json`: all 83 such presses one frame later, all 53
others in the start frame; `../COMMANDS.md` section 5.2): `RacerStandIn.show_motion` then draws the lateral
position of the tick before the start tick. This is the visual delay of up to one tick that TD-002 item 4
accepts, not a defect of the input path, and it is part of every measured total. It is why the same
condition gave p99 18.021 and 24.929 ms in two editor runs.

## Files that are not conditions, and the first instrument version

- `trials/trial_01.json` (20 presses) and `trials/trial_02_cap60_fraction.json` (60 presses): trials with
  fewer than 300 presses, `valid_measurement` false by design; kept as the record of the checks of
  `../COMMANDS.md` sections 3 and 5.1.
- `editor_60tps_cap120.json` and `editor_60tps_cap60.json` come from the first version of the instrument,
  before `mode_at_edge`, `recovery_at_edge`, `scheduled_tick`, the interpolation fractions and
  `frames.process_delta` were recorded. Their times and ticks are measured in the same way; they are valid
  results of their conditions and are kept and listed beside the `_r2` runs of the later version.
