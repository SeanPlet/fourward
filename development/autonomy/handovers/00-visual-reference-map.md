# Handover: 00-visual-reference-map

_Session 1, 2026-12-18. Repository HEAD `6aa656f` on `dev/fourward-autonomy`. State: **partial**. Session 1 stopped
at the supervisor's wrap-up message (context 82 %). No tool call was denied._

## Goal

Documents only: `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`, one row in the "Phase 00 task log" of
`docs/DEVELOPMENT_STATUS.md`, evidence in `development/autonomy/evidence/00-visual-reference-map/`
(`COMMANDS.md`, `images_inspected.md`).

## State of the files

| File | State |
|---|---|
| `evidence/00-visual-reference-map/images_inspected.md` | **DONE.** 24 PNGs with size and observations, the PDF check, measured facts, limits |
| `evidence/00-visual-reference-map/reference_probe.gd` | **DONE and run** (exit 0). Typed GDScript, evidence only, reads only `res://` files, writes no image. Every engine API was checked in `.godot/engine_docs/doc/classes/` (FileAccess, Image, PackedByteArray, PackedInt32Array, Color, JSON, SceneTree, MainLoop, ThemeDB, Font, @GlobalScope) |
| `evidence/00-visual-reference-map/reference_probe.json` | **DONE** (output of the script; a repeated run writes the same file) |
| `docs/VISUAL_REFERENCE_MAP.md` | **DONE, not yet re-read.** Sections: 1 facts and phase ownership; 2 the 24 entries; 3.1 the 13 screens; 3.2 the 5 matrix areas; 3.3 capture catalogue (C01 to C19, A01 to A06, E01 to E05, V01, V02) with the three minimum lists quoted; 3.4 state variants; 4 capture conventions; 5 illustrative elements (21 rows); 6 measured data; 7 points for later plans. It cites "`docs/ART_ASSET_PLAN.md` section 8" for the font plan |
| `docs/ART_ASSET_PLAN.md` | **NOT WRITTEN. Next file to write** |
| `docs/DEVELOPMENT_STATUS.md` | **Unchanged.** Needs one row in "Phase 00 task log" and the "Last updated" line |
| `evidence/00-visual-reference-map/COMMANDS.md` | **NOT WRITTEN** (required evidence path) |

Last checks of session 1 (both exit 0):

- `git status --short --untracked-files=all`: the three supervisor ledger files as modified (`HANDOVER.md`,
  `RUN_LOG.jsonl`, `tasks.json`, already modified at session start) and five untracked files, all in scope:
  the three evidence files above, this handover and `docs/VISUAL_REFERENCE_MAP.md`. No `*.import` or `*.uid`.
- `git status --short -- Fourward_Development_Pack_V5_3`: no output (pack unmodified).
- `tools/dev/import` and `tools/dev/run_tests` were **not run** in session 1.

## Commands and tool calls of session 1 (for `COMMANDS.md`; re-run the short ones to quote real output)

1. `ls -la` of the pack, the two reference folders, `docs`, `docs/plans` and the autonomy folders: run twice for
   orientation. **Do not copy that output** (owner column shows the account name). Re-run as plain `ls`.
2. `ls development/autonomy/evidence/00-repo-audit development/autonomy/evidence/PLAN-00` (plain listing).
3. Read tool on each of the 24 PNGs in nine calls (order in `images_inspected.md` section 1).
4. Read tool on the PDF with `pages: "1-4"`: error `pdftoppm is not installed ...` (full text in
   `images_inspected.md` section 4).
5. Read tool on the PDF without `pages`: file read (7.7 MB), 12 pages with text and page images. The tool prints
   the absolute path: replace the prefix before the repository folder when quoting.
6. Grep tool on the PDF, pattern `/(BaseFont|FontName)\s*/[A-Za-z0-9+_-]+`, only-matching: 9 lines
   (`/BaseFont /Helvetica`; `/FontName` and `/BaseFont` for `AAAAAA+Lato-HeavyItalic`, `AAAAAA+Lato-Heavy`,
   `AAAAAA+Lato-Bold`, `AAAAAA+Lato-Regular`).
7. Grep tool on the PDF, pattern
   `/Type\s*/Page\b|/Count\s+\d+|/MediaBox\s*\[[^\]]*\]|^%PDF-\d\.\d|/Producer\s*\([^)]*\)|/Creator\s*\([^)]*\)`,
   only-matching: `%PDF-1.4`; 12 lines `/MediaBox [ 0 0 960 540 ]`; 12 lines `/Type /Page`; `/Creator (anonymous)`;
   `/Producer (ReportLab PDF Library - \(opensource\)`; `/Count 12`.
8. Grep tool on the engine API reference for each API of the script (item list in the table above), and for
   `FontVariation` (`base_font`, `variation_embolden`, `variation_transform`, `variation_opentype`), `SystemFont`
   (`font_names`, `font_italic`, `font_weight`, `allow_system_fallback`) and `ThemeDB.fallback_font`: all exist.
9. `tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/reference_probe.gd`:
   exit 0; 24 lines `PNG ...`, 4 lines `CROP ... identical=true`, 27 lines `SAMPLE ...`, one line
   `FONT {"available":true,"class":"FontFile","font_name":"Open Sans SemiBold","font_style_name":"SemiBold"}` and
   `REFERENCE_PROBE_OK file=... pngs_loaded=24/24 crops_identical=4/4 samples=27`. No `ERROR` or `WARNING` line.
10. The two `git status` commands above.

## Facts for `docs/ART_ASSET_PLAN.md` (already established; no image needs to be re-opened)

- Fonts: the pitch pages are set in Lato (four weights, subset in the PDF). Lato cannot be downloaded
  (`docs/KNOWN_ISSUES.md` KI-008) and must not be taken out of the PDF (`docs/ASSET_LICENSES.md` section 5,
  rule 5). The engine's built-in fallback font is Open Sans SemiBold; the engine's licence data lists "Open Sans
  font" under OFL-1.1 (`docs/ASSET_LICENSES.md` section 3.2, entry 39). A slanted, emboldened variant can be made
  with `FontVariation`; an engine font used in the shipped UI needs a row in the licence register (section 3.4
  there). The wordmark, numerals and icons can be original vector work.
- Stress-scene reads, each an **estimate from concept art, not a measurement**:
  - Live race, rear camera (pages 2 and 6, `17_live_race.png`): 4 racers; 1 train of about 3 visible cars; 1
    overhead bridge with a banner and a second panel, plus 1 smaller banner farther on; 1 flag; 1 ramp; 1 barrier;
    1 token; about 15 to 25 spectators (right side); about 6 to 10 building fronts per side; about 10 to 12
    skyline towers in 2 depth layers; 4 boot trails, ground speed streaks.
  - Start grid (page 5, `16_start_grid.png`): 4 racers; 2 gantries (one distant); 5 start lamps; 2 floodlight
    towers; 1 train of 2 visible cars; about 45 to 70 spectators in 3 groups (left terrace, left raised platform,
    right terrace); about 6 to 8 banners and boards; 4 ground glow strips; skyline of about 10 to 14 towers in 2
    layers; about 4 or 5 blossom trees.
  - Page 7, PERFECT DODGE panel: 2 trains at once, one on each side. Page 7, POWERSTEP panel: sparks and streaks
    from one boot.
  - Page 8 is an elevated view, not the rear camera: 3 trains, about 80 to 120 spectators on balconies; use it
    only as the upper context for a heavy crowd vista.
  - Conversion help for the harness: 09 gives a visual residency of roughly 4 to 6 seconds ahead at the speed cap,
    which is 72 to 108 m at 18 m/s (01).
- The consumer is task `00-benchmark-harness`: its `representative` preset takes densities from this estimate and
  `heavy` is twice the scenery density; layers `track, facades, crowd, skyline, train, racers, fx`.
- Blocked or external items to mark: licensed fonts, licensed music, recorded voices (KI-008); the Blender to
  Godot pipeline is unproven (KI-014); large-file limits (KI-020). Fallbacks the specification allows: captions
  and "local placeholder clips" or subtitle-only commentary (07), "playable placeholders" reported separately and
  gates not labelled passed (08 §7), original audio made with the installed tools.

## Privacy rules

- `ls -la` prints the account name in the owner column: never copy that output. Use plain `ls`.
- The Read tool prints the absolute path of the PDF: replace the prefix before the repository folder when quoting.
- No remote address, install path, profile path, e-mail address, run id or environment variable in any file.

## Exact next action

1. Write `docs/ART_ASSET_PLAN.md`: one section per asset category (1 rules and scope; 2 athletes and power boots;
   3 rig and animation set; 4 environment tiers A/B/C for each of the seven districts; 5 hazards and trains;
   6 props, crowd and sponsor assets; 7 VFX; **8 UI theme, fonts and icons**; 9 module card art; 10 audio, music
   and commentary voices; 11 blocked or external items with the permitted fallback), each with 09 tier or budget
   class, production approach with Godot 4.8, Blender through `tools/dev/blender` and ffmpeg only, owning phase,
   and the provenance rule (original or licensed only; row in `docs/ASSET_LICENSES.md` before use). The **last
   section** is "Stress-scene composition estimate": a table in which every number names its page, labelled as an
   estimate from concept art. Propose no change of art direction, scope or criteria; plan nothing from
   `10_FUTURE_BACKLOG.md`. If the font section gets another number, correct the two citations of "section 8" in
   `docs/VISUAL_REFERENCE_MAP.md` (sections 6.1 and 7).
2. Re-read `docs/VISUAL_REFERENCE_MAP.md` once against the acceptance criteria.
3. Add the row to the "Phase 00 task log" of `docs/DEVELOPMENT_STATUS.md` and update its "Last updated" line.
4. Write `evidence/00-visual-reference-map/COMMANDS.md` from real outputs: re-run plain `ls` of
   `Fourward_Development_Pack_V5_3/references` and `.../references/approved_pitch`, the probe (item 9), and then
   `tools/dev/import`, `tools/dev/run_tests`, `git status --short -- Fourward_Development_Pack_V5_3` and
   `git status --short --untracked-files=all`. Describe the Read and Grep tool calls (items 3 to 8).
5. Run a privacy search over the files this task wrote, update this handover, return the structured result.
