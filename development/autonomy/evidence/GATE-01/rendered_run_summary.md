# GATE-01: results of the reviewer's rendered and benchmark runs (snapshot ecc5563)

## Rendered ten-finish run (AC1, rendered half)

Command: `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/GATE-01/rendered_finish_runs_gate.jsonl`

- Exit code 0. Banner: `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`;
  `SHELL_READY screen=race mode=scripted debug_tools=loaded tick_rate=60 course=greybox_01`.
- `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=190 nodes_most=190 node_growth=0 max_ticks_in_frame=2 dropped_ticks=0 time_scale=1.0 display=Windows`
- Each of the ten `RACE_RUN` lines (`clean_01` to `clean_10`, one process, race-to-race reset): `clean` true,
  hits/falls/recoveries/stalled/overlap/engine errors 0, `hashes_equal` true, finish tick 3794, 1920x1080, d3d12,
  190 nodes at start and end, 0 dropped ticks, about 63.25 s wall time each; `final_hash` and `samples_hash` of
  every race equal the headless run `finish_runs_gate.jsonl` of this folder.
- This is a run of the loop, not a latency, frame-time or feel measurement.

## Stress corridor benchmark smoke (AC7 reproduction; editor binary, debug build: not a gate number)

Command: `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=stress_representative --run-kind=warm --label=gate01_stress_smoke --out=res://development/autonomy/evidence/GATE-01/gate01_stress_smoke.json`

`BENCH_RESULT valid=true ... layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 ... renderer=forward_plus/d3d12 viewport=1920x1080 frames=10745 mean_ms=1.8615 median_ms=1.779 p95_ms=2.606 p99_ms=3.041 max_ms=6.917 low1_fps=299.6 hitch33=0 hitch50=0 cpu_ms=0.5306 gpu_ms=0.88 draw_calls=264.0 primitives=60583.0 hash=9ce9234277b4`

Command: `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/GATE-01/gate01_stress_smoke.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json`

`BENCH_BUDGET_OK limits=17 breaches=0` (p99 3.041 against 4.165 ms; draw calls 264/277 against 267/285;
primitives 60583/68500; objects 343; materials 55; surfaces 268; texture and video memory equal to the limits;
1 light, 1 shadow light, 10 emitters, 376 particles; nodes 472 against 482; 12 shapes, 4 bodies). The composition
hash equals the recorded release baseline (`9ce9234277b4`); the gate numbers remain those of the exported release
build in `docs/PERFORMANCE_REPORT.md` entry 2.
