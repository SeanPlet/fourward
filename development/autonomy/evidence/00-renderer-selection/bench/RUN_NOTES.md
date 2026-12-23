# Notes on the runs of this folder

`INDEX.md` is written by the index tool and is not edited by hand. This file carries the labels that the
tool does not write.

- **Failed runs:** none. All 48 commands ended with exit status 0.
- **Invalid runs:** none. All 48 results are valid rendering measurements and pass the rule of TD-017 item 3
  (`../COMMANDS.md` section 4.2).
- **Repeated runs:** none. No file was overwritten or replaced.
- **Runs slower than their neighbours (kept, and inside the aggregates):**

  | File | What stands out | Its neighbours |
  |---|---|---|
  | `forward_plus_d3d12_b_heavy_warm2.json` | p99 2.315 ms, render CPU 0.5803 ms, 1 % low 386.35 FPS | `warm1`: p99 1.914 ms, CPU 0.5375 ms; `warm3`: p99 1.99 ms, CPU 0.5419 ms |
  | `mobile_d3d12_b_heavy_warm1.json` | p99 2.611 ms, render CPU 0.6943 ms, 1 % low 344.09 FPS | `warm2`: p99 2.179 ms, CPU 0.616 ms; `warm3`: p99 2.149 ms, CPU 0.6119 ms |

  Nothing was printed that explains either run, the window had the focus, and no frame was longer than 33 ms.
  No run is dropped as an outlier (`docs/BENCHMARKING.md` section 5.5): both are valid and count. They widen
  the min–max range of condition B for the two D3D12 candidates, which is why those two ranges overlap there.
- **Cold runs** (`*_cold1.json`) are listed in the index and never aggregated.
- **Runs that are not in this folder:** the two preflight runs (`../preflight/`, 1 s + 3 s, no measurement),
  the two `--gpu-profile` runs (no result file, `../COMMANDS.md` section 7) and the eight runs of the
  supplementary condition D (`../supplementary/`, outside TD-017, with their own `INDEX.md`).
