# Commands of task 01-status-docs-diagnose

Every command run by this task, from the repository root, one per call, with its real outcome.
HEAD `71e8c7abd177` on `dev/fourward-autonomy`; session 1, 2026-12-25.

## 1. Diff of the three tracked documents (population of the text this lineage wrote)

1. `git diff HEAD -U0 --output=development/autonomy/evidence/01-status-docs-diagnose/docs_diff_u0.txt -- README.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md`
   -> exit 128: `fatal: could not open '.../docs_diff_u0.txt' for writing: No such file or directory` (the folder did
   not exist yet; this file was written first to create it, then the command was repeated, see 1.2).
2. The same command again -> exit 0, no output; `docs_diff_u0.txt` written (hunks: README 13 hunks / 60 added lines,
   DEVELOPMENT_STATUS 22 hunks, KNOWN_ISSUES 9 hunks, among them `@@ -234,0 +247,55 @@` = section G).

## 2. The reviewed snapshots exist locally

- `git cat-file -t 11ab6f2c6223875a72b9aa278891f44ae9d3a511` (snapshot of review 1) -> `commit`
- `git cat-file -t b7aff17dfcf53a92b4c9e723a8976f08b8d907a9` (snapshot of review 3) -> `commit`

## 3. Were the statements named by reviews 2 and 3 already in the text of review 1?

Each a single `git grep -n -F -e "<text>" 11ab6f2c6223875a72b9aa278891f44ae9d3a511 -- <file>`; every one matched (exit 0):

| Text searched | Named by | Match in snapshot 11ab6f2c |
|---|---|---|
| `warm-up` | S3-I6 | README.md:54 ("5 s warm-up and 20 s measured") |
| `Blender 5.3.0` | S3-I6 | docs/DEVELOPMENT_STATUS.md:61 (and :309, a task-log row) |
| `2027-01-03` | S3-I6 | docs/DEVELOPMENT_STATUS.md:150 |
| `no renderer change` | S3-I6 | docs/DEVELOPMENT_STATUS.md:29 |
| `stress_heavy` | S3-I6 | docs/DEVELOPMENT_STATUS.md:49 (and :263, :312, :313) |
| `33.3 m/s` | S3-I6 | docs/GAME_DESIGN.md:78 (line 83 now) |
| `grace of 12` | S3-I6 | docs/GAME_DESIGN.md:156 (line 163 now) |
| `four colour variants` | S2-I5 | docs/DEVELOPMENT_STATUS.md:43, :233, :309; docs/GAME_DESIGN.md:194 |
| `about 11 minutes` | S2-I5 | README.md:50 |
| `10 ticks` | S2-I5 | docs/GAME_DESIGN.md:93 |
| `one preset` | S2-I5 | docs/DEVELOPMENT_STATUS.md:50 (and :199) |
| `1 % low of at least 50 FPS` | S2-I5 | docs/DEVELOPMENT_STATUS.md:123 |
| `the ledger holds no review task for it` | S3-I1 | docs/DEVELOPMENT_STATUS.md:119 |

## 4. Size of the part of DIAGNOSIS.md that repair prompts receive

- `wc -c development/autonomy/evidence/01-status-docs-diagnose/DIAGNOSIS.md` (plan section only, ASCII) -> `5603`
  (below the 6000 characters of `tools/fourward_autonomy/fwa/supervisor.py` line 1474).

## 5. Not run yet in this task

`tools/dev/import` and `tools/dev/run_tests` (next session, after the evidence section of DIAGNOSIS.md).
