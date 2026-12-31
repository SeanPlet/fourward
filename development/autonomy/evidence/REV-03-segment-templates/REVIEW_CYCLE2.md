# REV-03-segment-templates, cycle 2: re-review after repair `03-segment-templates-fix1-1`

Reviewer session 3, 2026-12-31 (claude-fable-5-2, effort max). Reviewed snapshot
`58290f436665573b8e825f0e9b676c98e7da5bbc`, HEAD `dda06cf27fd4` on `dev/fourward-autonomy`.

**READ THIS FIRST IF YOU ARE A LATER SESSION.** The handover
`development/autonomy/handovers/REV-03-segment-templates.md` and `REVIEW.md` describe cycle 1 (snapshot
`de24a3e`, verdict NEEDS_FIX, three issues). They are history. The repair `03-segment-templates-fix1-1` has
been made since; the snapshot under review is a new one and needs a verdict of its own. This file is the
running record of cycle 2. The handover file lies outside the reviewer's writable folder and was not updated.

## Checkpoint log (newest last)

### C1: state verified (no verdict yet)
- `git rev-parse HEAD` -> `dda06cf27fd42197ac5a6c8ca242fcd601067637`.
- `git diff --stat de24a3e 58290f4`: 48 files, +5282 -454: the repair (scripts/race, scripts/track_generation
  with the new `route_clearance.gd`, the data files, the suites with the new `test_route_clearance.gd`, the
  documents, the evidence folder of the repair).
- `git diff --stat 58290f4` (working tree against the snapshot): among tracked files only `RUN_LOG.jsonl` and
  `tasks.json` differ. Untracked files: `wc -c` of 39 files (all scripts, suites, data files, the guide, the
  evidence of the repair) equals the blob sizes of `git ls-tree -r -l 58290f4` for every one of them.
- `tests/race/setup_cost.gd` and its `.uid` are still in the snapshot and on disk (issue 3 of cycle 1).
  `tools/fourward_autonomy/fwa/supervisor.py:941-946` applies `delete_files` only to TRACKED files; both are
  untracked, so the builder's `delete_files` could not remove them.
- Read: this folder, both handovers, pack 01, 03, 05, 09, 13, `docs/plans/PHASE_03.md`.

### Still to do at C1
1. `tools/dev/import`, `tools/dev/run_tests` (expect suites=140 tests=1025 failed=0, run_msec < 60000).
2. Read the repair: `git diff de24a3e 58290f4 -- scripts/`, the data files, the suites, the guide.
3. An independent probe of the new layout through the world mapping (not through `RouteClearance`).
4. Issues 1 to 3 of cycle 1: fixed or not; AC1 to AC5 on the new snapshot; documents.
