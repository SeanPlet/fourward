# Handover: 00-visual-reference-map

_Session 5, 2026-12-19. Repository HEAD `ca58dcb` on `dev/fourward-autonomy`. State: **complete as far as a worker
can check.** Every deliverable is written, the closing read-through is done and the checks were run after the last
edit. No tool call was denied in any session. Nothing on disk records a session 4: this file still described
session 3 when session 5 started._

## Goal

Documents only: `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`, one row in the "Phase 00 task log" of
`docs/DEVELOPMENT_STATUS.md`, evidence in `development/autonomy/evidence/00-visual-reference-map/`
(`COMMANDS.md`, `images_inspected.md`).

## State of the files (all DONE)

| File | State |
|---|---|
| `docs/VISUAL_REFERENCE_MAP.md` | DONE. Section 2: 24 entries (12 pages, 5 scene files, 7 historical images), each with status, what it shows, the 08 section 4 screens, owning phase and captures. Section 3.1: the 13 screens. 3.2: the 5 areas of 13 section 3. 3.3: capture catalogue with the minimum screenshot lists. 3.4: state variants. Section 4: capture-setup conventions. Section 5: 21 illustrative elements with the overriding clauses. Sections 6 and 7: measured data and open points |
| `docs/ART_ASSET_PLAN.md` | DONE (session 3, unchanged in session 5). Nine asset categories (sections 2 to 10) with 09 tier or budget class, production approach, owning phase and provenance; section 11 blocked and external items (15 rows) with fallback; section 12 assets by phase; section 13 "Stress-scene composition estimate" is the last section and every number cites its page |
| `docs/DEVELOPMENT_STATUS.md` | DONE: the row `00-visual-reference-map` in "Phase 00 task log"; "Last updated" is 2026-12-19 |
| `evidence/.../COMMANDS.md` | DONE: sections 1 to 8 (session 3) and section 9 (session 5) |
| `evidence/.../images_inspected.md` | DONE: all 24 PNGs (session 1), the PDF check (section 4), sessions 2 and 3 (section 7), session 5 (section 8: all 24 PNGs opened again) |
| `evidence/.../reference_probe.gd` and `.json`, `blender_probe.py` and `.json`, `glb_probe.gd` and `.json`, `font_probe.gd` and `.json` | DONE (session 3); not run and not changed in session 5 |

## What session 5 did

1. Ran the checks at the start, and again after the last edit of the documents (results below).
2. Read the map, the plan, `COMMANDS.md`, `images_inspected.md` and the status row in full and checked them against
   the acceptance criteria.
3. Compared the quotations of both documents with the design pack (MASTER, 03, 05, 07, 08, 09, 13 and
   `REFERENCES.md` read in full; 01, 02 and 10 searched or read in part). Every quotation checked has the same
   words in the pack. One attribution was inexact and was corrected (entry `page-02.png`).
4. Opened all 24 PNGs again (Read tool, eight calls of three) and compared them with map section 2: no
   contradiction. One observation was added (half-cut lettering on the Powerstep picture of page 7: entry
   `page-07.png` and section 5 row 7).
5. PDF: the Read tool with `pages: "1-3"` failed again (`pdftoppm is not installed`); the Grep tool counted 12
   matches of `/Type /Page`. The PDF was not opened again without `pages` (sessions 1 and 3 did: 12 pages that
   match the page PNGs).
6. Edited: the map (header sentence, entries `page-02.png` and `page-07.png`, section 5 row 7);
   `images_inspected.md` (section 8, first sentence of section 7); `docs/DEVELOPMENT_STATUS.md` (dates and one
   clause of the row); `COMMANDS.md` (first paragraph, section 9). `docs/ART_ASSET_PLAN.md` was not changed.

## Checks run in session 5 (real results; details in `COMMANDS.md` section 9)

- `tools/dev/import` (twice; the second run after the last edit of the documents): both stages `[ DONE ]`, no
  `Parse Error:`, no `SCRIPT ERROR:`, no non-zero exit status.
- `tools/dev/run_tests` (twice): `tests/run_all.gd not present`, no non-zero exit status.
- `git status --short -- Fourward_Development_Pack_V5_3` (twice): printed nothing.
- `git status --short --untracked-files=all` (twice): the supervisor's four ledger files and
  `docs/DEVELOPMENT_STATUS.md` modified; untracked: this task's ten evidence files, this handover,
  `docs/ART_ASSET_PLAN.md`, `docs/VISUAL_REFERENCE_MAP.md` and the supervisor's two files under
  `development/autonomy/reports/`. No `*.import` or `*.uid` file under `development/` or `docs/`.
- `ls development/autonomy/evidence/00-visual-reference-map`: ten files, among them `COMMANDS.md` and
  `images_inspected.md`; no temporary `.glb`.
- Privacy search (Grep tool; the pattern is never written down): `No matches found` on the three documents under
  `docs/` (before and after the edits), on the evidence folder and on this file at the start of the session.
  Repeated at the end of the session on the evidence folder (with `COMMANDS.md` section 9 and `images_inspected.md`
  section 8) and on this file as it stood before this sentence was added: `No matches found` both times.
- Counted with the Grep tool at the end of the session: 24 entry headings in map section 2; "13. Stress-scene
  composition estimate" is the last second-level heading of the plan.

## Not run or not verified

- The four probes were not run again in session 5 (results of session 3: `REFERENCE_PROBE_OK`, `FONT_PROBE_OK`,
  `BLENDER_PROBE_OK`, `GLB_PROBE_OK`).
- `COMMANDS.md` section 9 and this file were written after the last run of the import and the tests. Neither file
  is imported by the engine (`development/.gdignore`).
- Unverified items of the documents themselves are listed in the status row and in `COMMANDS.md` section 8
  (counts by eye, editor import of `.glb`, the look of the built-in font, licence of the `flite` voices, trademark
  clearance, the ultrawide window, how audio sounds).

## Privacy rules

- `ls -la` prints the account name: never copy that output. Use plain `ls`.
- Tool output with absolute paths (Read tool on the PDF, Blender console) is quoted without those parts.
- Never write the privacy search pattern into a file: it contains the names it searches for.

## Exact next action

None for a worker. The supervisor runs its own checks (`godot_import`, `godot_tests`). If a reviewer finds a
defect, fix only that defect in the file named and add a short section to `COMMANDS.md`. Suggested commit header:
`docs(art): map approved references and add art asset plan`.
