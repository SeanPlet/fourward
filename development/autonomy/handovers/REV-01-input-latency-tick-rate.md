# Handover: REV-01-input-latency-tick-rate (independent review of 01-input-latency-tick-rate)

Reviewed snapshot: 2cf2a79b0ba867c6096d47884c40ba17b4cf1e16 (working tree on HEAD 3226a28). Session 1.
Reviewer evidence folder: development/autonomy/evidence/REV-01-input-latency-tick-rate/
(verify_latency.gd and its output verify_output.txt).

## State: review COMPLETE in session 1; verdict PASS returned

At 75 % context the supervisor asked for a partial return. Every check had already been done, so the
returned output carries the final verdict (the output schema has no partial status). A fresh session has
nothing to continue: it only needs this file.

Verified by my own commands:
- `tools/dev/import`: exit 0, no SCRIPT ERROR / Parse Error.
- `tools/dev/run_tests`: exit 0, suites=82 tests=679 failed=0, run_msec=55507 (under 60 s); only the three
  intended probe ERROR blocks.
- `git diff HEAD -- project.godot export_presets.cfg`: no output.
- `builds/fourward_latency/` holds README.txt, .exe, .pck, results/ and no override.cfg (the only override.cfg
  is the old `builds/override.cfg`, which the engine does not read for an executable in a sub-folder).
- `tools/dev/run_build builds/fourward_latency/fourward_latency.exe --headless -- --run=bogus`: exit 1,
  `BOOT_FAILED unknown target: bogus (--run=<target> knows: benchmark, latency, race)`.
- Reproduction of the binding condition on the exported build (no --out, nothing written):
  `tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency
  --tick-rate=60 --fps-cap=120 --max-seconds=560 --label=rev_repro_60tps_cap120` gave
  `LATENCY_RESULT valid=true build=export_release ... presses=300 p50_ms=9.466 p95_ms=17.076 p99_ms=17.715
  max_ms=17.78 l2_exceptions=0 l3=pass`.
- verify_latency.gd: the raw samples of all 16 latency files give the stored and indexed statistics; L1 0/0;
  L2 strict for every complete press; 17 exceptions in 4817 attempts, all "did not start" in a MINOR
  recovery (MovementIntegrator step C); allowance 0; pools 25.342 / 17.533 ms; cost shares as TD-041 item 3;
  no overlapping runs by started_utc + seconds.
- Docs read: TD-041, TD-042, A-051, A-052, KI-007, KI-026 (section E), KI-030, KI-056, BENCHMARKING section 12,
  DEVELOPMENT_STATUS paragraph and task-log row, ARCHITECTURE 2.3 / 4.21 / 5.

Observations (not defects): the state read-out lists the ten movement durations, not the InputSettings
repeat preferences; the cost files keep summaries without raw step samples; COMMANDS 8.1 says the first
exported run finished after session 3 returned, but its file time (21:25:13Z) is before the session-3
checkpoint (21:26:45Z).

## Next action

None for a reviewer. Supervisor: accept and commit the reviewed snapshot.
