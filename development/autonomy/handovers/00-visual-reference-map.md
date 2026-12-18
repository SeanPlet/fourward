# Handover: 00-visual-reference-map

_Session 1, 2026-12-18. Repository HEAD `6aa656f` on `dev/fourward-autonomy`. State: **in progress**
(checkpoint written at the supervisor's 67 % context message)._

## Goal

Documents only: `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`, one row in the "Phase 00 task log" of
`docs/DEVELOPMENT_STATUS.md`, evidence in `development/autonomy/evidence/00-visual-reference-map/`
(`COMMANDS.md`, `images_inspected.md`).

## Exact state of the files

| File | State |
|---|---|
| `development/autonomy/handovers/00-visual-reference-map.md` | This file |
| `evidence/00-visual-reference-map/reference_probe.gd` | DONE and RUN (exit 0, `REFERENCE_PROBE_OK ... pngs_loaded=24/24 crops_identical=4/4 samples=27`). Typed GDScript, evidence only. Every engine API it uses was checked in `.godot/engine_docs/doc/classes/` (FileAccess, Image, PackedByteArray, PackedInt32Array, Color, JSON, SceneTree, MainLoop, ThemeDB, Font, @GlobalScope) |
| `evidence/00-visual-reference-map/reference_probe.json` | DONE (output of the script). Key results: pages 1200x675; sheet 13 and six historical images 1672x941; `03` 941x1672; `14`/`16` 836x470, `15`/`17` 835x470, all four pixel-identical regions of 13 at (0,0), (837,0), (0,471), (837,471); page accents exactly `#EF4444 #A855F7 #FACC15 #38BDF8`, background `#101320`, panel `#1A2031`, pink line `#F84982`; engine fallback font `Open Sans SemiBold` |
| `evidence/00-visual-reference-map/images_inspected.md` | DONE (24 PNGs with observations, PDF check, measured facts) |
| `evidence/00-visual-reference-map/COMMANDS.md` | Not written yet |
| `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md` | Not written yet |
| `docs/DEVELOPMENT_STATUS.md` | Unchanged; needs one row in "Phase 00 task log" |

## What was done in session 1

- Read the specification (`MASTER_PROMPT.md`, 01, 02, 03, 05, 07, 08, 09, 10, 11, 13, `REFERENCES.md`), the plan
  `docs/plans/PHASE_00.md`, `docs/ASSET_LICENSES.md`, `docs/KNOWN_ISSUES.md` and the task definitions of this task
  and of `00-benchmark-harness` (it reads the "Stress-scene composition estimate" for its `representative` preset;
  its layers are `track, facades, crowd, skyline, train, racers, fx`).
- Opened all 24 reference PNGs with the Read tool: 12 pitch pages, 5 scene images, 7 historical images.
- PDF check, done:
  - Read tool with `pages: "1-4"`: error `pdftoppm is not installed. Install poppler-utils ...` (not installed,
    installing is forbidden).
  - Read tool without `pages`: the whole PDF opened (reported as 7.7 MB): 12 pages, each with its text and a page
    image. Each page matches `page-NN.png` (same titles, layout and pictures; footers `02 / 12` to `12 / 12`).
  - Grep in the PDF: `%PDF-1.4`; exactly 12 `/Type /Page`; `/Count 12`; every `/MediaBox [ 0 0 960 540 ]`;
    fonts `Lato-HeavyItalic`, `Lato-Heavy`, `Lato-Bold`, `Lato-Regular` (subset prefix) and `Helvetica`;
    `/Producer (ReportLab PDF Library - ...)`.

## Findings that the documents must contain (so they survive a lost session)

- Every pitch page except the cover carries the footer `VERTICAL SLICE • VISUAL CONCEPT / NOT IN-ENGINE FOOTAGE`.
  Page 5 says "lap labels in art are illustrative"; page 9 says "Illustrative draft UI / actual rarity and card
  pool are playtest tunables"; page 10 says "Example standings after race 3".
- `13_streetwear_game_flow.png` is a 2x2 sheet: paddock, character select, start grid, live race. `14` to `17`
  are its quadrants. Pages 3, 4, 5 show them scaled down; pages 2 and 6 both show the live-race scene.
- Live HUD in pages 2 and 6 and `17`: top-left `3RD /4` plus rows `1 BLAZE, 2 VEX, 3 ECHO (cyan row), 4 BOLT`;
  top-right `LAP 1/3`, `00:24.317`, closed-loop minimap; bottom-left `FLOW ×2` bar (about four cyan, one or two
  purple, one unlit segment); bottom-right `087 KM/H`. 087 km/h is 24.2 m/s, above the 18 m/s cap of 01 (64.8 km/h).
- Page 7: FLOW panel `FLOW ×3`, `100 / 100`, 12 squares (8 cyan, 4 yellow), `OVERDRIVE READY`; four skill crops
  with baked callouts (`+15`, `+10 FLOW`). Page 9 reuses those crops as card art; Double Jump is labelled COMMON
  there (catalog 02: rare). Page 10: 10-segment score bars 7/6/3/2 of 10 with module names. Page 11: Jax and Nova
  with speech bubbles. Page 12: three athletes on blocks 2-1-3, neon crown, confetti, spotlights, crowd silhouettes;
  no trophy and no city visible; text line "Vision: more Grand Prix venues ..." is backlog, not planned work.
- Paddock (page 3, `14`): only PLAY (magenta diagonal bar), SETTINGS, QUIT are drawn; MASTER section 5 lists Play,
  How to Play, Settings, Credits, Quit. Start grid (page 5, `16`): four lanes drawn, spec says five lanes; five red
  lights under the `FOURWARD / METRO MADNESS CIRCUIT` gantry.
- Athletes differ between pages: page 1 (bust shots) versus pages 3 and 4 (Bolt, Echo and Vex hair and headwear).
  MASTER section 5 names pages 1 and 4 and gives the fixed attributes; Phase 07 resolves details inside style C.
- Emblems on the page 4 name plates: Blaze star, Vex crown, Bolt lightning bolt, Echo X.
- Historical images: `01` old HUD (`RACE 1 / 3`, `238 km/h`, BOOST bar) but useful city and branching track;
  `02` fusion giant (ignore), world only; `03` portrait format, daylight lighting only, chibi runners;
  `04` rhythm UI (ignore), tunnel only; `05` to `07` three-style comparison sheets, use panel C only.
- Stress-scene reads (estimates): live race (pages 2, 6, `17`): 4 racers, 1 train (about 3 cars), 1 overhead
  bridge with banner plus 1 distant banner, 1 ramp, 1 barrier, 1 token, about 15 to 25 spectators on the right,
  about 6 to 10 facade fronts per side, about 10 to 12 skyline towers in two depth layers, 4 boot trails.
  Start grid (page 5, `16`): 4 racers, 2 gantries (one distant), 5 start lamps, 2 floodlight towers, 1 train
  (2 cars), about 45 to 70 spectators in 3 groups, about 6 to 8 banners and boards. Page 7 dodge panel: 2 trains.
  Page 8 (elevated, not rear camera): 3 trains, about 80 to 120 spectators.

## Privacy rules

- `ls -la` prints the account name in the owner column: never copy that output (it was run once in this session;
  only describe it). Use plain `ls`.
- The Read tool prints the absolute path of the PDF: replace the prefix before the repository folder when quoting.
- No remote address, install path, profile path, e-mail address, run id or environment variable in any file.

## Exact next action

1. Write `evidence/00-visual-reference-map/images_inspected.md` (24 PNGs, one factual observation each or more,
   plus the PDF check above).
2. Run `tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/reference_probe.gd`
   (expect one `REFERENCE_PROBE_OK` line and `reference_probe.json`); fix the script if it reports an error.
3. Write `docs/VISUAL_REFERENCE_MAP.md` (24 entries; 13-row screen table; 5-area matrix; capture conventions;
   illustrative elements) and `docs/ART_ASSET_PLAN.md` (asset categories; blocked or external items; final section
   "Stress-scene composition estimate").
4. Add the row to `docs/DEVELOPMENT_STATUS.md`; write `COMMANDS.md` from real outputs (re-run the short commands:
   plain `ls` of the two reference folders, the probe, `tools/dev/import`, `tools/dev/run_tests`,
   `git status --short -- Fourward_Development_Pack_V5_3`, `git status --short`).
5. Return the structured result.
