# Handover: 00-visual-reference-map

_Session 3, 2026-12-18. Repository HEAD `ca58dcb` on `dev/fourward-autonomy`. State: **partial by the supervisor's
wrap-up message at 75 % context. Every deliverable is written and was checked in session 3; what is left is one
short verification pass in a fresh session.** No tool call was denied in any session._

## Goal

Documents only: `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`, one row in the "Phase 00 task log" of
`docs/DEVELOPMENT_STATUS.md`, evidence in `development/autonomy/evidence/00-visual-reference-map/`
(`COMMANDS.md`, `images_inspected.md`).

## State of the files (all DONE)

| File | State |
|---|---|
| `docs/VISUAL_REFERENCE_MAP.md` | DONE. Session 1 wrote it; session 3 made the corrections (texts seen on the pages, the owning phase of `03_daylight_railway.png`, the header, the pointers to plan section 8.2) |
| `docs/ART_ASSET_PLAN.md` | DONE (session 3). 13 sections: rules; nine asset categories (sections 2 to 10) each with 09 tier or budget class, production approach, owning phase, provenance; 11 blocked and external items (15 rows); 12 assets by phase; 13 "Stress-scene composition estimate" (last section; every number cites its page) |
| `docs/DEVELOPMENT_STATUS.md` | DONE (session 3): the row `00-visual-reference-map` in "Phase 00 task log", the "Last updated" line, one sentence in the summary row of Phase 00, one line in "Where to look" |
| `evidence/.../COMMANDS.md` | DONE (session 3): sections 1 to 8 with the real output of session 3 |
| `evidence/.../images_inspected.md` | DONE: all 24 PNGs (session 1), the PDF check (sections 4 and 7), section 7 for sessions 2 and 3 |
| `evidence/.../reference_probe.gd` and `.json`, `blender_probe.py` and `.json`, `glb_probe.gd` and `.json`, `font_probe.gd` and `.json` | DONE; all four probes were run in session 3 and passed |

## Checks run in session 3 (real results; details in `COMMANDS.md`)

- `tools/dev/import`: no `Parse Error:`, no `SCRIPT ERROR:`, no non-zero exit status.
- `tools/dev/run_tests`: `tests/run_all.gd not present`, no non-zero exit status.
- `git status --short -- Fourward_Development_Pack_V5_3`: printed nothing.
- `git status --short --untracked-files=all`: the supervisor's four ledger files and `docs/DEVELOPMENT_STATUS.md`
  modified; untracked: this task's evidence files, this handover, `docs/ART_ASSET_PLAN.md`,
  `docs/VISUAL_REFERENCE_MAP.md` and the supervisor's `development/autonomy/reports/FINAL_REPORT.md`. No `*.import`
  or `*.uid` file under `development/` or `docs/`.
- Reference probe `REFERENCE_PROBE_OK` (`pngs_loaded=24/24 crops_identical=4/4 samples=27`); font probe
  `FONT_PROBE_OK` (Open Sans SemiBold); Blender probe `BLENDER_PROBE_OK essential=True realtime_render=True`;
  glTF probe `GLB_PROBE_OK` (`temporary_glb_removed=true`).
- PDF: Read tool with `pages` fails (`pdftoppm is not installed`); without `pages` it opens: 12 pages that match
  the page PNGs.
- Privacy search (Grep tool, pattern described in `COMMANDS.md` section 7): `No matches found` in the three
  documents under `docs/`, in every file of the evidence folder **including `COMMANDS.md` after it was written**,
  and in this handover as it stood before this last rewrite.

## Not done in session 3 because of the wrap-up

- The import and the tests were run before `COMMANDS.md`, the last two edits of `docs/DEVELOPMENT_STATUS.md` and
  this handover were written. None of these files is imported by the engine (`development/.gdignore`,
  `docs/.gdignore`), so the result should not change, but it was not run again.
- No read-through of the three finished documents against the acceptance criteria after the last edits.

## Privacy rules

- `ls -la` prints the account name: never copy that output. Use plain `ls`.
- Tool output with absolute paths (Read tool on the PDF, Blender console) is quoted without those parts.
- Never write the privacy search pattern into a file: it contains the names it searches for.

## Exact next action (a short session)

1. Run `tools/dev/import`, then `tools/dev/run_tests`, then `git status --short -- Fourward_Development_Pack_V5_3`
   (must print nothing) and `git status --short --untracked-files=all`.
2. Run the privacy search on this handover file.
3. Check the acceptance criteria against the files (do not re-open the images; `images_inspected.md` is the
   record): 24 entries in the map section 2; 13 rows in map section 3.1 and 5 rows in 3.2; the minimum screenshot
   lists in map section 3.3; conventions in map section 4; illustrative elements in map section 5; the plan's
   overview table and its last section; the row in `docs/DEVELOPMENT_STATUS.md`.
4. If a check fails, fix only that. If all pass, change nothing else and return the structured result with status
   `complete`. Suggested commit header: `docs(art): map approved references and add art asset plan`.
