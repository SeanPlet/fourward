# Commands and tool calls of task 00-visual-reference-map

_Sections 1 to 8 were written in session 3 on 2026-12-18 at repository HEAD `ca58dcb`. Section 9 was added by the
closing session 5 on 2026-12-19 at the same HEAD. The task ran in three sessions on 2026-12-18 and one on
2026-12-19; no record of a session 4 exists on disk. Every command was run from the repository root, one command
per call. Output in code blocks is the real output of session 3 (sections 1 to 8) or of session 5 (section 9),
complete unless a note says "excerpt". Where a line contained a path outside the repository, the line was left out
or the part before the repository folder was replaced, and the note says so. Calls of sessions 1 and 2 are
described from the records those sessions left on disk (`images_inspected.md` and the handover file) and are
marked as such._

"No non-zero exit status" means that the tool result showed no exit-code message; the tool reports a non-zero exit
status when there is one.

## 1. State at the start of session 3

```
$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RECOVERY_MANIFEST.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
?? development/autonomy/evidence/00-visual-reference-map/
?? development/autonomy/handovers/00-visual-reference-map.md
?? development/autonomy/reports/FINAL_REPORT.md
?? docs/VISUAL_REFERENCE_MAP.md
```

The four modified files and `reports/FINAL_REPORT.md` belong to the supervisor; this task did not touch them.

```
$ git rev-parse HEAD
ca58dcbc2e3d933a633294744d740c0a7754a6ae
```

No non-zero exit status in either call.

## 2. The reference files

```
$ ls Fourward_Development_Pack_V5_3/references
01_player_perspective.png
02_approved_visual_style_legacy.png
03_daylight_railway.png
04_neon_environment_legacy.png
05_athlete_style_comparison.png
06_athlete_style_comparison_alt.png
07_athlete_style_comparison_alt.png
approved_pitch
```

```
$ ls Fourward_Development_Pack_V5_3/references/approved_pitch
13_streetwear_game_flow.png
14_paddock.png
15_athlete_selection.png
16_start_grid.png
17_live_race.png
Fourward_Visual_Sales_Pitch.pdf
page-01.png
page-02.png
page-03.png
page-04.png
page-05.png
page-06.png
page-07.png
page-08.png
page-09.png
page-10.png
page-11.png
page-12.png
```

No non-zero exit status. That is 7 PNGs in `references/`, and 17 PNGs and the PDF in `approved_pitch/`: 24 PNGs.

## 3. Reading the references (Read and Grep tools)

These are tool calls, not shell commands. The Read tool shows an image to the model; its result for a PNG is the
picture itself.

### 3.1 The 24 PNGs

| Session | Read calls | Record |
|---|---|---|
| 1 | All 24 PNGs in nine calls, two or three files per call | `images_inspected.md` section 1 (order of the calls) and sections 2 and 3 (what was seen in each image) |
| 2 | `17_live_race.png`, `16_start_grid.png`, `page-07.png`, `page-08.png`, `page-06.png`, `page-05.png` | The handover file of session 2; `images_inspected.md` section 7 |
| 3 | `17_live_race.png`, `16_start_grid.png`, `page-06.png` in one block; then `page-07.png`, `page-08.png`, `page-05.png`, `page-02.png` in one block | `images_inspected.md` section 7 |

### 3.2 The PDF (session 3; the same calls were made in session 1 with the same results)

Read tool on `Fourward_Development_Pack_V5_3/references/approved_pitch/Fourward_Visual_Sales_Pitch.pdf` with
`pages: "1-4"`. Result (an error, complete):

```
pdftoppm is not installed. Install poppler-utils (e.g. `brew install poppler` or `apt-get install poppler-utils`) to enable PDF page rendering.
```

Nothing was installed. Read tool on the same file without `pages`. First line of the result (the absolute prefix
before the repository folder is replaced by `<repository>`):

```
PDF file read: <repository>\Fourward_Development_Pack_V5_3\references\approved_pitch\Fourward_Visual_Sales_Pitch.pdf (7.7MB)
```

The result then held twelve page blocks, numbered 1 to 12, each with the extracted text of the page and a page
image. First text lines of each block (excerpt):

| Page | Label at the top right | Title | Footer number |
|---:|---|---|---|
| 1 | (cover) `VISUAL PITCH / ONE-MAP VERTICAL SLICE` | `FOURWARD` / `THE POWER-BOOT RACING LEAGUE` | none |
| 2 | `THE HOOK` | `A sport built for speed, style and rivalries.` | `02 / 12` |
| 3 | `01 / ENTER THE LEAGUE` | `Welcome to the paddock.` | `03 / 12` |
| 4 | `02 / MEET THE ATHLETES` | `Four colours. Four personalities.` | `04 / 12` |
| 5 | `03 / GRAND PRIX` | `Four athletes. One starting line.` | `05 / 12` |
| 6 | `04 / PLAYER PERSPECTIVE` | `The race is always in your hands.` | `06 / 12` |
| 7 | `05 / FLOW` | `The runner’s equivalent of drifting.` | `07 / 12` |
| 8 | `06 / ROUTE` | `One city. More than one racing line.` | `08 / 12` |
| 9 | `07 / BUILD` | `Lose the race. Upgrade the boots.` | `09 / 12` |
| 10 | `08 / CHAMPIONSHIP` | `Every round changes the story.` | `10 / 12` |
| 11 | `09 / BROADCAST` | `The commentators make every race a story.` | `11 / 12` |
| 12 | `10 / VICTORY + SCOPE` | `A complete playable championship.` | `12 / 12` |

Each page image shows the same layout, texts and pictures as the PNG with the same number (compared by eye).

Grep tool on the PDF, pattern `/Type /Page\b`, output mode `count`:

```
Fourward_Development_Pack_V5_3\references\approved_pitch\Fourward_Visual_Sales_Pitch.pdf:12

Found 12 total occurrences across 1 file.
```

Grep tool on the PDF, pattern
`/Count \d+|/MediaBox \[[^\]]*\]|%PDF-\d\.\d|/Producer \([^)]*\)|/BaseFont /[A-Za-z+\-]+`, only the matching
parts, without line numbers (complete):

```
%PDF-1.4
/BaseFont /Helvetica
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/MediaBox [ 0 0 960 540 ]
/BaseFont /AAAAAA+Lato-HeavyItalic
/BaseFont /AAAAAA+Lato-Heavy
/BaseFont /AAAAAA+Lato-Bold
/BaseFont /AAAAAA+Lato-Regular
/Producer (ReportLab PDF Library - \(opensource\)
/Count 12
```

Result: the PDF has **12 pages** of 960 by 540 points (16:9), and they correspond to `page-01.png` to
`page-12.png`.

## 4. Reference probe

`reference_probe.gd` measures sizes, colours and the relation of the scene files to sheet 13. It reads only files
inside the repository and writes `reference_probe.json`.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/reference_probe.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

PNG approved_pitch/page-01.png 1200x675 aspect=1.7778 bands=#AB82AE,#99657E,#423646 top=#141B2B:22.9,#F7F1F8:4.8,#F84A83:3.1,#D0D0F8:2.2,#120A0F:2.1,#B1CEFC:1.9
PNG approved_pitch/page-02.png 1200x675 aspect=1.7778 bands=#363446,#604C60,#343044 top=#101320:42.5,#1A2031:16.2,#6F546F:4.2,#906E8B:2.2,#554C6A:1.8,#4A394F:1.8
PNG approved_pitch/page-03.png 1200x675 aspect=1.7778 bands=#302E3E,#594A67,#3A3242 top=#101320:48.8,#342E4B:6.9,#1A2031:6.7,#2D2737:3.2,#483853:3.2,#F7F5F9:2.6
PNG approved_pitch/page-04.png 1200x675 aspect=1.7778 bands=#25263D,#453B59,#383449 top=#101320:43.2,#1A2031:12.5,#2E2B50:7.4,#35346B:3.6,#493971:3.1,#2B2638:2.2
PNG approved_pitch/page-05.png 1200x675 aspect=1.7778 bands=#353950,#66506E,#483B4E top=#101320:54.6,#F7F5F9:2.9,#51486F:2.0,#72B0FC:1.7,#4B3650:1.4,#6E5272:1.3
PNG approved_pitch/page-06.png 1200x675 aspect=1.7778 bands=#343345,#655064,#3E374A top=#101320:52.4,#6F546F:4.5,#2D3249:3.0,#916E8B:2.7,#4A3950:1.9,#F6F5F9:1.7
PNG approved_pitch/page-07.png 1200x675 aspect=1.7778 bands=#2C2A38,#484257,#222736 top=#101320:41.2,#1A2031:24.7,#252B3E:13.1,#F5F4F7:1.9,#2D314B:0.6,#B5B8CF:0.6
PNG approved_pitch/page-08.png 1200x675 aspect=1.7778 bands=#2F3347,#51465F,#191A28 top=#101320:55.1,#1A2031:18.8,#312E4F:1.7,#F5F5FA:1.6,#524A6E:0.9,#8AB5FB:0.9
PNG approved_pitch/page-09.png 1200x675 aspect=1.7778 bands=#222232,#4E465C,#242945 top=#131424:59.9,#252B3D:18.2,#F6F5F9:2.2,#A855F7:1.9,#38BCF7:1.5,#52397C:0.8
PNG approved_pitch/page-10.png 1200x675 aspect=1.7778 bands=#22232F,#212637,#171B29 top=#101320:52.4,#1A2032:39.9,#343B4E:1.7,#F6F6FB:1.2,#B5BACE:0.9,#FACC15:0.5
PNG approved_pitch/page-11.png 1200x675 aspect=1.7778 bands=#2A2A3D,#3E3A4D,#1B1F2E top=#101320:42.0,#1A2031:38.6,#F6F5F9:3.0,#2F2E4F:1.4,#31326C:1.0,#B5B9CA:0.7
PNG approved_pitch/page-12.png 1200x675 aspect=1.7778 bands=#2A2C3B,#483F51,#1A1D29 top=#101320:47.3,#1A2031:32.5,#F8F6F8:2.1,#534C72:0.9,#726D8C:0.7,#564E8A:0.6
PNG approved_pitch/13_streetwear_game_flow.png 1672x941 aspect=1.7768 bands=#6A577E,#7A6689,#906F8B top=#312D4E:9.9,#493750:4.7,#6E5370:4.3,#2F2737:4.2,#524871:3.2,#8F6D8D:3.0
PNG approved_pitch/14_paddock.png 836x470 aspect=1.7787 bands=#7E6D8F,#7A5D80,#70586C top=#342E4B:15.3,#2D2637:7.1,#483852:7.1,#F8F5F9:4.3,#52486D:2.9,#6D5371:2.6
PNG approved_pitch/15_athlete_selection.png 835x470 aspect=1.7766 bands=#534577,#5D4E70,#695A7B top=#2E2B50:19.6,#35356C:8.1,#4A3971:7.1,#2D2639:4.9,#52498C:4.1,#47364F:3.5
PNG approved_pitch/16_start_grid.png 836x470 aspect=1.7787 bands=#8674A7,#9C789B,#997290 top=#51486F:4.1,#72AFFC:3.9,#916D91:3.6,#F9F3F9:3.5,#4C374F:3.3,#564A8A:2.6
PNG approved_pitch/17_live_race.png 835x470 aspect=1.7766 bands=#897192,#8E697D,#7C627F top=#6F546F:10.9,#916F8C:6.1,#4B3951:4.1,#55496C:3.7,#2F2636:3.3,#8D6677:3.3
PNG 01_player_perspective.png 1672x941 aspect=1.7768 bands=#9B6F95,#9B688E,#6B6584 top=#4F3152:7.6,#FBF8F9:3.8,#71486F:3.8,#6B3453:3.0,#553867:2.4,#8D5071:2.3
PNG 02_approved_visual_style_legacy.png 1672x941 aspect=1.7768 bands=#AB7B96,#B18294,#966F89 top=#FCF7F6:6.7,#4F314D:2.9,#FAD0F4:2.2,#724D6F:2.2,#332F4E:1.9,#FDF4D0:1.9
PNG 03_daylight_railway.png 941x1672 aspect=0.5628 bands=#86858F,#9C6F65,#8F6B6C top=#916E71:6.4,#6E5158:4.7,#725967:4.4,#B1898C:2.9,#AA7973:2.8,#4DAEFD:2.3
PNG 04_neon_environment_legacy.png 1672x941 aspect=1.7768 bands=#6E516B,#7A4F6A,#784F79 top=#4F2D50:5.7,#2F1730:4.7,#52336C:4.5,#6C366D:3.2,#4F2832:2.7,#33284E:2.6
PNG 05_athlete_style_comparison.png 1672x941 aspect=1.7768 bands=#896C7D,#7B6378,#856772 top=#2E2833:7.2,#6E566E:6.8,#8D6975:4.6,#534C6D:4.5,#92718B:4.4,#6D4E53:4.2
PNG 06_athlete_style_comparison_alt.png 1672x941 aspect=1.7768 bands=#90646F,#976D76,#8D6576 top=#6E4951:6.0,#6F536C:4.5,#322633:3.8,#4D384C:3.8,#916873:3.7,#CE9192:3.1
PNG 07_athlete_style_comparison_alt.png 1672x941 aspect=1.7768 bands=#916D7D,#967786,#916D7F top=#312733:5.5,#6F4C51:5.2,#FBF8FA:5.0,#916772:4.5,#70546E:4.3,#4D384D:3.8
CROP approved_pitch/14_paddock.png origin=[0, 0] identical=true differing_percent=0.0 max_delta=0 mean_delta=0.0
CROP approved_pitch/15_athlete_selection.png origin=[837, 0] identical=true differing_percent=0.0 max_delta=0 mean_delta=0.0
CROP approved_pitch/16_start_grid.png origin=[0, 471] identical=true differing_percent=0.0 max_delta=0 mean_delta=0.0
CROP approved_pitch/17_live_race.png origin=[837, 471] identical=true differing_percent=0.0 max_delta=0 mean_delta=0.0
SAMPLE approved_pitch/page-01.png | top accent line | mean=#F84982 flat=true nearest=pink selection #F43B85 delta=14
SAMPLE approved_pitch/page-01.png | bottom band background | mean=#141B2B flat=true nearest=dark ink #111423 delta=8
SAMPLE approved_pitch/page-01.png | underline rule below the wordmark | mean=#F84982 flat=true nearest=pink selection #F43B85 delta=14
SAMPLE approved_pitch/page-01.png | accent dash 1 (red) | mean=#EF4444 flat=true nearest=red #EF4444 delta=0
SAMPLE approved_pitch/page-01.png | accent dash 2 (purple) | mean=#A855F7 flat=true nearest=purple #A855F7 delta=0
SAMPLE approved_pitch/page-01.png | accent dash 3 (yellow) | mean=#FACC15 flat=true nearest=yellow #FACC15 delta=0
SAMPLE approved_pitch/page-01.png | accent dash 4 (cyan) | mean=#38BDF8 flat=true nearest=cyan #38BDF8 delta=0
SAMPLE approved_pitch/page-02.png | page background | mean=#101320 flat=true nearest=dark ink #111423 delta=3
SAMPLE approved_pitch/page-02.png | top accent line | mean=#F84982 flat=true nearest=pink selection #F43B85 delta=14
SAMPLE approved_pitch/page-02.png | FLOW panel body | mean=#1A2031 flat=true nearest=panel #1D2336 delta=5
SAMPLE approved_pitch/page-02.png | FLOW panel accent bar (red) | mean=#EF4444 flat=true nearest=red #EF4444 delta=0
SAMPLE approved_pitch/page-02.png | BUILD panel accent bar (purple) | mean=#A855F7 flat=true nearest=purple #A855F7 delta=0
SAMPLE approved_pitch/page-02.png | ROUTE panel accent bar (cyan) | mean=#38BDF8 flat=true nearest=cyan #38BDF8 delta=0
SAMPLE approved_pitch/page-06.png | control key chip | mean=#283248 flat=true nearest=panel #1D2336 delta=18
SAMPLE approved_pitch/page-09.png | draft panel background | mean=#1C1830 flat=true nearest=panel #1D2336 delta=11
SAMPLE approved_pitch/page-09.png | card body | mean=#252B3D flat=true nearest=panel #1D2336 delta=8
SAMPLE approved_pitch/page-09.png | SELECT button of a COMMON card (cyan) | mean=#38BDF8 flat=true nearest=cyan #38BDF8 delta=0
SAMPLE approved_pitch/page-09.png | SELECT button of an EPIC card (purple) | mean=#A855F7 flat=true nearest=purple #A855F7 delta=0
SAMPLE approved_pitch/page-10.png | standings row panel | mean=#1A2031 flat=true nearest=panel #1D2336 delta=5
SAMPLE approved_pitch/page-10.png | BLAZE score segment (red) | mean=#EF4444 flat=true nearest=red #EF4444 delta=0
SAMPLE approved_pitch/page-10.png | VEX score segment (purple) | mean=#A855F7 flat=true nearest=purple #A855F7 delta=0
SAMPLE approved_pitch/page-10.png | BOLT score segment (yellow) | mean=#FACC15 flat=true nearest=yellow #FACC15 delta=0
SAMPLE approved_pitch/page-10.png | ECHO score segment (cyan) | mean=#38BDF8 flat=true nearest=cyan #38BDF8 delta=0
SAMPLE approved_pitch/page-10.png | unlit score segment | mean=#343C50 flat=true nearest=panel #1D2336 delta=26
SAMPLE approved_pitch/page-10.png | THE COMEBACK panel body | mean=#1B2034 flat=true nearest=panel #1D2336 delta=3
SAMPLE approved_pitch/14_paddock.png | PLAY bar (painted, not flat) | mean=#DA4983 flat=false nearest=pink selection #F43B85 delta=26
SAMPLE approved_pitch/17_live_race.png | highlighted ECHO leaderboard row (painted, not flat) | mean=#509ED4 flat=false nearest=cyan #38BDF8 delta=36
FONT {"available":true,"class":"FontFile","font_name":"Open Sans SemiBold","font_style_name":"SemiBold"}
REFERENCE_PROBE_OK file=res://development/autonomy/evidence/00-visual-reference-map/reference_probe.json pngs_loaded=24/24 crops_identical=4/4 samples=27
```

No non-zero exit status. The script was written and first run in session 1.

## 5. Tool checks for the asset plan

### 5.1 ffmpeg

```
$ tools/dev/ffmpeg -hide_banner -h filter=flite
Filter flite
  Synthesize voice from text using libflite.
    Inputs:
        none (source filter)
    Outputs:
       #0: default (audio)
flite AVOptions:
   list_voices       <boolean>    ..F.A...... list voices and exit (default false)
   nb_samples        <int>        ..F.A...... set number of samples per frame (from 0 to INT_MAX) (default 512)
   n                 <int>        ..F.A...... set number of samples per frame (from 0 to INT_MAX) (default 512)
   text              <string>     ..F.A...... set text to speak
   textfile          <string>     ..F.A...... set filename of the text to speak
   v                 <string>     ..F.A...... set voice (default "kal")
   voice             <string>     ..F.A...... set voice (default "kal")


Exiting with exit code 0
```

```
$ tools/dev/ffmpeg -hide_banner -f lavfi -i flite=list_voices=true -f null -
[Parsed_flite_0 @ 000001f4cc9ccb80] awb
[Parsed_flite_0 @ 000001f4cc9ccb80] kal
[Parsed_flite_0 @ 000001f4cc9ccb80] kal16
[Parsed_flite_0 @ 000001f4cc9ccb80] rms
[Parsed_flite_0 @ 000001f4cc9ccb80] slt
[AVFilterGraph @ 000001f4cc9bef00] Error processing filtergraph: Immediate exit requested
Error opening input file flite=list_voices=true.
```

The filter lists its voices and then stops, which ffmpeg reports as an error on the input. The tool result showed
no non-zero exit status. No file was written (`-f null -`). No speech was synthesised.

```
$ tools/dev/ffmpeg -hide_banner -h encoder=libvorbis
Encoder libvorbis [libvorbis]:
    General capabilities: dr1 delay small 
    Threading capabilities: none
    Supported sample formats: fltp
libvorbis AVOptions:
  -iblock            <double>     E...A...... Sets the impulse block bias (from -15 to 0) (default 0)


Exiting with exit code 0
```

```
$ tools/dev/ffmpeg -hide_banner -h filter=aevalsrc
Filter aevalsrc
  Generate an audio signal generated by an expression.
    Inputs:
        none (source filter)
    Outputs:
       #0: default (audio)
aevalsrc AVOptions:
   exprs             <string>     ..F.A...... set the '|'-separated list of channels expressions
   nb_samples        <int>        ..F.A...... set the number of samples per requested frame (from 0 to INT_MAX) (default 1024)
   n                 <int>        ..F.A...... set the number of samples per requested frame (from 0 to INT_MAX) (default 1024)
   sample_rate       <string>     ..F.A...... set the sample rate (default "44100")
   s                 <string>     ..F.A...... set the sample rate (default "44100")
   duration          <duration>   ..F.A...... set audio duration (default -0.000001)
   d                 <duration>   ..F.A...... set audio duration (default -0.000001)
   channel_layout    <string>     ..F.A...... set channel layout
   c                 <string>     ..F.A...... set channel layout


Exiting with exit code 0
```

Session 2 ran the same four commands without `-hide_banner` and recorded the same facts in its handover.

### 5.2 Blender

`blender_probe.py` checks, in background mode: versions and Python modules; the registered import and export
operators; the render engines; the export of a small skinned and animated mesh to `.glb`; a Cycles ambient-occlusion
bake; still renders with Cycles and EEVEE. It writes `blender_probe.json` and the temporary file
`blender_probe_mesh.glb` for section 5.3, and removes its temporary render.

```
$ tools/dev/blender --python development/autonomy/evidence/00-visual-reference-map/blender_probe.py
```

Excerpt: all `BLENDER_PROBE` lines and the version line, in the order printed. Eight other console lines were left
out: two name the tool's install folder, two name the repository's absolute folder, and four are progress lines of
the glTF exporter and the baker.

```
BLENDER_PROBE versions {"background": true, "blender": "5.3.0", "factory_startup": true, "ok": true, "python": "3.13.13"}
BLENDER_PROBE python_modules {"numpy": "2.3.4", "ok": true, "wave": true}
BLENDER_PROBE operators {"export_scene": ["fbx", "gltf"], "fbx_export_operator_registered": true, "gltf_export_operator_registered": true, "import_scene": ["fbx", "gltf"], "ok": true, "wm_import_export": ["alembic_export", "alembic_import", "fbx_import", "obj_export", "obj_import", "otio_export", "otio_import", "ply_export", "ply_import", "spz_import", "stl_export", "stl_import", "usd_export", "usd_import"]}
BLENDER_PROBE render_engines {"default": "BLENDER_EEVEE", "ok": true, "selectable": ["CYCLES", "BLENDER_EEVEE", "BLENDER_WORKBENCH"]}
Blender 5.3.0 (hash 02f0899d78e3 built 2026-11-10 01:33:43)
BLENDER_PROBE skinned_animated_glb_export {"file": "blender_probe_mesh.glb", "file_written": true, "glb": {"animations": ["probe_bend"], "bytes": 4916, "container_version": 2, "first_chunk": "JSON", "generator": "Khronos glTF Blender I/O v5.3.43", "gltf_version": "2.0", "joints": 2, "magic": "glTF", "materials": 0, "meshes": 1, "nodes": 4, "skins": 1}, "ok": true, "operator_result": ["FINISHED"], "source_bones": 2, "source_quads": 10, "source_vertices": 12}
BLENDER_PROBE cycles_ambient_occlusion_bake {"image_size": [32, 32], "ok": true, "operator_result": ["FINISHED"], "red_channel_after": {"max": 1.0, "mean": 0.9027, "min": 0.6941}, "red_channel_before": {"max": 0.0, "mean": 0.0, "min": 0.0}}
BLENDER_PROBE cycles_still_render {"bytes": 6072, "engine": "CYCLES", "file_written": true, "ok": true, "operator_result": ["FINISHED"], "red_channel": {"max": 0.8784, "mean": 0.3678, "min": 0.2}, "size": [64, 64], "temporary_file_removed": true}
BLENDER_PROBE realtime_still_render {"bytes": 4075, "engine": "BLENDER_EEVEE", "file_written": true, "ok": true, "operator_result": ["FINISHED"], "red_channel": {"max": 0.8549, "mean": 0.3651, "min": 0.2275}, "size": [64, 64], "temporary_file_removed": true}
BLENDER_PROBE_OK essential=True realtime_render=True json=blender_probe.json glb=blender_probe_mesh.glb
```

No non-zero exit status.

History, from the handover of session 2: the script was written in session 2. Its first run there **exited 1**:
the bake step failed with `AttributeError: 'NoneType' object has no attribute 'select_set'`. That was an error of
the script (it walked the view layer after removing objects). The script was corrected, and the second run of
session 2 passed with the values shown above.

### 5.3 Loading the exported file in the engine

`glb_probe.gd` loads `blender_probe_mesh.glb` with `GLTFDocument.append_from_buffer` and `generate_scene`, records
what the engine built, deletes the temporary `.glb` and writes `glb_probe.json`.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/glb_probe.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

GLB_PROBE counts={"animations":1,"materials":0,"meshes":1,"nodes":4,"skeletons":1,"skins":1}
GLB_PROBE scene={"animation_players":[{"animations":[{"length_seconds":0.542,"name":"probe_bend","tracks":1}],"name":"AnimationPlayer"}],"classes":{"AnimationPlayer":1,"MeshInstance3D":1,"Node3D":2,"Skeleton3D":1},"mesh_instances":[{"class":"MeshInstance3D","has_skin":true,"name":"ProbeBody","surfaces":1,"triangles":20}],"skeletons":[{"bones":["lower","upper"],"name":"Skeleton3D"}]}
GLB_PROBE temporary_glb_removed=true
GLB_PROBE_OK file=res://development/autonomy/evidence/00-visual-reference-map/glb_probe.json
```

No non-zero exit status. This is the run-time loader. The editor import of a `.glb` file (import settings, LOD
generation, materials) was **not** exercised: the evidence folder is excluded from import.

```
$ ls development/autonomy/evidence/00-visual-reference-map
blender_probe.json
blender_probe.py
font_probe.gd
font_probe.json
glb_probe.gd
glb_probe.json
images_inspected.md
reference_probe.gd
reference_probe.json
```

No temporary `.glb` or render is left. (This file did not exist yet when the listing was made.)

### 5.4 The engine's built-in font

`font_probe.gd` (written in session 3) reads `ThemeDB.fallback_font` and the default theme, tests eleven sample
strings for missing characters and measures one string with two `FontVariation` settings. It reads no file and
writes `font_probe.json`. Nothing is rendered.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/font_probe.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

FONT_PROBE fallback={"class":"FontFile","face_count":1,"font_name":"Open Sans SemiBold","present":true,"stretch":100,"style_flags":0,"style_name":"SemiBold","supported_char_count":1009,"variation_axis_count":0,"weight":600}
FONT_PROBE default_theme={"default_font":{"class":"FontFile","face_count":1,"font_name":"Open Sans SemiBold","present":true,"stretch":100,"style_flags":0,"style_name":"SemiBold","supported_char_count":1009,"variation_axis_count":0,"weight":600},"default_font_is_fallback_font":true,"default_font_size":16,"present":true}
FONT_PROBE missing={"missing_codes":[],"texts_with_missing_characters":0}
FONT_PROBE faux_styles={"embolden_0_8_width":306.0,"embolden_accepted":true,"font_size":64,"plain_height":88.0,"plain_width":300.0,"slant_0_2_width":300.0,"slant_accepted":true,"text":"087 KM/H"}
FONT_PROBE_OK file=res://development/autonomy/evidence/00-visual-reference-map/font_probe.json
```

No non-zero exit status. The run used the editor binary without a window; it says nothing about how the font
looks, and nothing about an exported build.

### 5.5 Engine API names (Grep and Glob tools on `.godot/engine_docs`, session 3)

The folder existed (`ls .godot/engine_docs` printed `doc`, `modules`, `platform`), so `tools/dev/godot_docs` was not
run. Each name below was found as a `member`, `method` or importer option in the file named; the tool output is
regrouped by file.

| File under `.godot/engine_docs/` | Names found |
|---|---|
| `doc/classes/GeometryInstance3D.xml` | `custom_aabb`, `lod_bias`, `visibility_range_begin`, `visibility_range_end`, `visibility_range_fade_mode` |
| `doc/classes/MultiMesh.xml` | `custom_aabb`, `use_colors`, `use_custom_data`, `visible_instance_count` |
| `doc/classes/StyleBoxFlat.xml` | `skew` |
| `doc/classes/GPUParticles3D.xml` | `amount_ratio`, `trail_enabled` |
| `doc/classes/FontVariation.xml` | `base_font`, `variation_embolden`, `variation_transform` |
| `doc/classes/ThemeDB.xml` | `fallback_font`, `fallback_font_size`, `fallback_base_scale`, `get_default_theme`, `get_project_theme` |
| `doc/classes/Theme.xml` | `default_font`, `default_font_size`, `default_base_scale` |
| `doc/classes/Font.xml` | `get_face_count`, `get_font_name`, `get_font_stretch`, `get_font_style`, `get_font_style_name`, `get_font_weight`, `get_height`, `get_string_size`, `get_supported_chars`, `get_supported_feature_list`, `get_supported_variation_list`, `has_char` |
| `doc/classes/FontFile.xml` | `set_glyph_advance`, `set_glyph_uv_rect`, `set_texture_image` |
| `doc/classes/ResourceImporterImageFont.xml` | `character_ranges`, `columns`, `rows` |
| `doc/classes/ResourceImporterScene.xml` | `animation/import`, `meshes/create_shadow_meshes`, `meshes/generate_lods`, `meshes/light_baking` |
| `doc/classes/ResourceImporterTexture.xml` | `svg/scale` |
| `doc/classes/Environment.xml` | `fog_enabled`, `glow_enabled` |
| `doc/classes/Sky.xml` | `sky_material` |
| `doc/classes/SubViewport.xml` | `render_target_update_mode` |
| `doc/classes/Viewport.xml` | `get_texture` |
| `doc/classes/Image.xml` | `save_png` |
| `doc/classes/CanvasItem.xml` | `draw_colored_polygon`, `draw_polygon`, `draw_polyline` |
| `doc/classes/AudioStreamWAV.xml` | `save_to_wav` |
| `doc/classes/AudioStreamRandomizer.xml` | `random_pitch`, `random_volume_offset_db` |
| `doc/classes/AudioStreamPlayer.xml` | `max_polyphony` |
| `doc/classes/AudioServer.xml` | `add_bus`, `set_bus_mute`, `set_bus_volume_db` |
| `doc/classes/AudioEffectCompressor.xml` | `sidechain` |
| `doc/classes/DirAccess.xml`, `FileAccess.xml` | `remove_absolute`; `get_file_as_bytes` |
| `doc/classes/ProjectSettings.xml` | `filesystem/import/blender/enabled` (default `true`), `filesystem/import/fbx2gltf/enabled` (default `true`), `display/window/size/viewport_width` (default `1152`) |
| `modules/gltf/doc_classes/GLTFDocument.xml` | `append_from_buffer`, `generate_scene` |

Class files found by name (Glob tool): in `doc/classes/`: `AnimationLibrary`, `AnimationPlayer`, `AnimationTree`,
`ArrayMesh`, `AudioBusLayout`, `AudioEffectCompressor`, `AudioStreamGenerator`, `AudioStreamPolyphonic`,
`BoneAttachment3D`, `CPUParticles3D`, `Decal`, `DirectionalLight3D`, `EditorScenePostImport`, `FogVolume`,
`GradientTexture1D`, `GradientTexture2D`, `ImageTexture`, `LightmapGI`, `MeshLibrary`, `MultiMeshInstance3D`,
`OccluderInstance3D`, `ORMMaterial3D`, `PanoramaSkyMaterial`, `ParticleProcessMaterial`, `Path3D`,
`ProceduralSkyMaterial`, `ReflectionProbe`, `ResourceImporterImageFont`, `ResourceImporterScene`,
`ResourceImporterTexture`, `ResourceImporterWAV`, `RibbonTrailMesh`, `ShaderMaterial`, `Skeleton3D`,
`SkeletonIK3D`, `StandardMaterial3D`, `StyleBoxFlat`, `SurfaceTool`, `Theme`, `TubeTrailMesh`,
`VisibleOnScreenNotifier3D`, `WorldEnvironment`; in `modules/interactive_music/doc_classes/`:
`AudioStreamInteractive`, `AudioStreamPlaylist`, `AudioStreamSynchronized`; in `modules/vorbis/doc_classes/`:
`AudioStreamOggVorbis`, `ResourceImporterOggVorbis`; in `modules/noise/doc_classes/`: `FastNoiseLite`,
`NoiseTexture2D`; in `modules/gltf/doc_classes/`: `GLTFDocument`.

The offline reference holds signatures and defaults only (`docs/KNOWN_ISSUES.md` KI-025), so these checks prove that
a name exists, not how it behaves.

### 5.6 Files read for the plan (Read and Grep tools)

The design-pack documents `MASTER_PROMPT.md`, `01`, `02`, `03`, `05`, `07`, `08`, `09`, `10`, `13` and
`REFERENCES.md`; `docs/plans/PHASE_00.md`; `docs/ASSET_LICENSES.md`; `docs/KNOWN_ISSUES.md`;
`docs/DEVELOPMENT_STATUS.md`; `development/autonomy/DECISIONS.md` (entries D-015 to D-025); `.gitattributes`.
All were read, none was changed.

## 6. Project checks

Run after the last change to the documents and probes.

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

The terminal colour codes of the output were left out; the text is complete. No non-zero exit status; no
`Parse Error:` and no `SCRIPT ERROR:`.

```
$ tools/dev/run_tests
tests/run_all.gd not present
```

No non-zero exit status. The test entry point does not exist yet (`docs/KNOWN_ISSUES.md` KI-016); this task adds
documents and evidence only, so it adds no test.

## 7. Design pack unmodified, final state, privacy search

```
$ git status --short -- Fourward_Development_Pack_V5_3
```

The command printed nothing: no file of the design pack is modified, added or deleted.

```
$ git status --short --untracked-files=all
 M development/autonomy/HANDOVER.md
 M development/autonomy/RECOVERY_MANIFEST.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
?? development/autonomy/evidence/00-visual-reference-map/blender_probe.json
?? development/autonomy/evidence/00-visual-reference-map/blender_probe.py
?? development/autonomy/evidence/00-visual-reference-map/font_probe.gd
?? development/autonomy/evidence/00-visual-reference-map/font_probe.json
?? development/autonomy/evidence/00-visual-reference-map/glb_probe.gd
?? development/autonomy/evidence/00-visual-reference-map/glb_probe.json
?? development/autonomy/evidence/00-visual-reference-map/images_inspected.md
?? development/autonomy/evidence/00-visual-reference-map/reference_probe.gd
?? development/autonomy/evidence/00-visual-reference-map/reference_probe.json
?? development/autonomy/handovers/00-visual-reference-map.md
?? development/autonomy/reports/FINAL_REPORT.md
?? docs/ART_ASSET_PLAN.md
?? docs/VISUAL_REFERENCE_MAP.md
```

No non-zero exit status. This file was written after the listing and is therefore missing from it. Of these paths,
this task wrote `docs/DEVELOPMENT_STATUS.md` (one row, the "Last updated" line, one sentence of the summary and one
line of "Where to look"), the two new documents, its handover and its evidence folder. The four modified ledger
files and `reports/FINAL_REPORT.md` are the supervisor's. No `*.import` or `*.uid` file appeared under
`development/` or `docs/`.

**Privacy search.** The Grep tool searched, without regard to case, for: the account name and the owner's family
name; user-profile and drive paths; e-mail addresses; the names of the profile-folder environment variables; the
install folder name of the tools; the remote host name; the usual prefix of machine names; and UUID-like ids. The
pattern is not reproduced here because it contains the names it searches for. It was run on
`docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md` and `docs/DEVELOPMENT_STATUS.md`; on every file of this
evidence folder; and on the handover file. Result of each of the three searches:

```
No matches found
```

The same search was run on this file after it was written; its result is in the handover file.

## 8. What was not run or not verified

- No rendered run (`tools/dev/capture`), no export and no exported build: this task produces documents.
- The editor import of a `.glb` file; any real model, texture, sound or font file.
- The licence of the `flite` voices; any speech synthesis.
- An ultrawide window on the reference display (`docs/VISUAL_REFERENCE_MAP.md` section 4.1).
- Counts read from the pictures are estimates by eye (`images_inspected.md` section 6).

## 9. Session 5 (2026-12-19): closing checks

Session 3 ended on the supervisor's wrap-up message before its last read-through. Session 5 did that read-through,
ran the checks again and made the small edits listed in section 9.6. The handover file still described session 3
when session 5 started; nothing on disk records a session 4.

### 9.1 State at the start of session 5

```
$ git status --short
 M development/autonomy/HANDOVER.md
 M development/autonomy/RECOVERY_MANIFEST.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
?? development/autonomy/evidence/00-visual-reference-map/
?? development/autonomy/handovers/00-visual-reference-map.md
?? development/autonomy/reports/DAILY-2026-12-19.md
?? development/autonomy/reports/FINAL_REPORT.md
?? docs/ART_ASSET_PLAN.md
?? docs/VISUAL_REFERENCE_MAP.md
```

```
$ git rev-parse HEAD
ca58dcbc2e3d933a633294744d740c0a7754a6ae
```

No non-zero exit status in either call. `reports/DAILY-2026-12-19.md` is new since session 3 and is the
supervisor's.

### 9.2 Project checks

Each of the two commands was run twice in session 5: once at the start, and once after the last edit of the
documents under `docs/` and of `images_inspected.md` (section 9.6). Both runs of each command printed the same
text.

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

The terminal colour codes of the output were left out; the text is complete. No non-zero exit status; no
`Parse Error:` and no `SCRIPT ERROR:`.

```
$ tools/dev/run_tests
tests/run_all.gd not present
```

No non-zero exit status.

### 9.3 Design pack unmodified, and the final state

```
$ git status --short -- Fourward_Development_Pack_V5_3
```

The command printed nothing, in both runs (start of the session, and after the last edit of the documents).

```
$ git status --short --untracked-files=all
 M development/autonomy/HANDOVER.md
 M development/autonomy/RECOVERY_MANIFEST.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
?? development/autonomy/evidence/00-visual-reference-map/COMMANDS.md
?? development/autonomy/evidence/00-visual-reference-map/blender_probe.json
?? development/autonomy/evidence/00-visual-reference-map/blender_probe.py
?? development/autonomy/evidence/00-visual-reference-map/font_probe.gd
?? development/autonomy/evidence/00-visual-reference-map/font_probe.json
?? development/autonomy/evidence/00-visual-reference-map/glb_probe.gd
?? development/autonomy/evidence/00-visual-reference-map/glb_probe.json
?? development/autonomy/evidence/00-visual-reference-map/images_inspected.md
?? development/autonomy/evidence/00-visual-reference-map/reference_probe.gd
?? development/autonomy/evidence/00-visual-reference-map/reference_probe.json
?? development/autonomy/handovers/00-visual-reference-map.md
?? development/autonomy/reports/DAILY-2026-12-19.md
?? development/autonomy/reports/FINAL_REPORT.md
?? docs/ART_ASSET_PLAN.md
?? docs/VISUAL_REFERENCE_MAP.md
```

Both runs printed this list. No non-zero exit status. The four modified ledger files and the two files under
`reports/` are the supervisor's. No `*.import` or `*.uid` file appeared under `development/` or `docs/`.

```
$ ls development/autonomy/evidence/00-visual-reference-map
COMMANDS.md
blender_probe.json
blender_probe.py
font_probe.gd
font_probe.json
glb_probe.gd
glb_probe.json
images_inspected.md
reference_probe.gd
reference_probe.json
```

No non-zero exit status. Both expected evidence files exist; no temporary `.glb` or render is in the folder.

### 9.4 Reading the references again (Read and Grep tools)

All 24 PNGs were opened again with the Read tool in eight calls of three files. The order of the calls, one fact
seen in each file and the result of the comparison with the map are in `images_inspected.md` section 8.

Read tool on `Fourward_Development_Pack_V5_3/references/approved_pitch/Fourward_Visual_Sales_Pitch.pdf` with
`pages: "1-3"`. Result (an error, complete):

```
pdftoppm is not installed. Install poppler-utils (e.g. `brew install poppler` or `apt-get install poppler-utils`) to enable PDF page rendering.
```

Grep tool on the PDF, pattern `/Type /Page\b`, output mode `count`:

```
Fourward_Development_Pack_V5_3\references\approved_pitch\Fourward_Visual_Sales_Pitch.pdf:12

Found 12 total occurrences across 1 file.
```

The PDF was not opened again without `pages`; section 3.2 holds that result.

### 9.5 Quotations checked against the design pack

The two documents under `docs/` quote the design pack. Session 5 compared the quotations with the pack.

Read in full with the Read tool: `MASTER_PROMPT.md`, `03_METRO_MADNESS.md`, `05_IMPLEMENTATION_PHASES.md`,
`07_SPORTS_WORLD_AND_BROADCAST.md`, `08_APPROVED_ART_AND_UI.md`, `09_PERFORMANCE_AND_ENVIRONMENT.md`,
`13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md`, `REFERENCES.md`. Read in part: `01_FLOW_AND_MOVEMENT.md` (lines 36 to
47 and 68 to 77), `02_UPGRADE_CATALOG.md` (lines 1 to 40), `docs/plans/PHASE_00.md` (lines 200 to 239).

Grep tool on `MASTER_PROMPT.md`, only the matching parts, pattern:

```
illustrative LAP labels|No fixed race count|actual validated speed|host-confirmed race state|illustrative speed and glow|full-screen neon bloom|No duplicate parallel boost currency|How to Play, Settings, Credits|Five lanes as default|original illustrated cards|not vehicles or skating|Temporary rigs are allowed|discarded co-op merging|One active ability slot|7[–-]9 ?m|No compulsory cooperation
```

Output (complete):

```
5:discarded co-op merging
19:No compulsory cooperation
23:not vehicles or skating
25:Temporary rigs are allowed
31:full-screen neon bloom
33:illustrative LAP labels
33:actual validated speed
33:No fixed race count
84:How to Play, Settings, Credits
101:Five lanes as default
103:One active ability slot
105:7–9m
122:original illustrated cards
126:illustrative speed and glow
138:No duplicate parallel boost currency
142:host-confirmed race state
```

Grep tool on `10_FUTURE_BACKLOG.md`, pattern
`beyond the existing basic league set dressing|beyond core readable ability cues|adaptive sound layers|beyond existing audio specification`
(complete):

```
5:- Iconic boot customization and visually changing equipment modules beyond core readable ability cues.
10:- Fictional team identities, sponsors and rivalries beyond the existing basic league set dressing.
13:- More elaborate adaptive sound layers and athlete personality polish beyond existing audio specification.
```

What was compared, and the result:

| Compared | Result |
|---|---|
| The 13 rows of the table in 08 section 4 (screen names and page numbers) with map section 3.1 | The same 13 screens with the same pages |
| The 5 rows of the matrix in 13 section 3 (area names and pages) with map section 3.2 | The same 5 areas with the same pages |
| The minimum screenshot lists of 08 section 7 and 13 section 3, the list of the visual approval gate in MASTER 1B and the state list of 08 section 7, with map sections 3.3 and 3.4 | Word for word the same |
| The statuses and roles of `REFERENCES.md` with the status fields of map section 2 | The same |
| The overriding clauses of map section 5 (rows 1 to 21) with MASTER, 01, 02, 03, 07, 08, 13 and `REFERENCES.md` | Every quoted clause is in the document named, with the same wording. Values: 01 gives 12 m/s base speed and an 18 m/s cap, a normal boost from 40 FLOW and Overdrive at 100; 02 lists Double Jump as `R/P` (rare, passive) and the cards Bubble Shield, Slipstream Plus and Daredevil (id `near_miss`) |
| The tier table and the quoted rules of 09 with plan sections 1.5, 4, 5, 6 and 7 | The same words. Where a quotation starts inside a sentence of the pack, or stands inside a sentence of the plan, its first letter differs in case from the pack (for example "Modular facade kits ...", "Grouped illustrated cards ...", "Oncoming trains ...", "emissive signage ...") |
| The segment ids of 03 (S01 to F02) and the districts of MASTER section 8 with plan section 4.2 | The same seven districts and 28 segment ids |
| The phase deliverables of 05 with plan section 12 and with the owning phases of the map | Consistent |
| The preset and layer names of `docs/plans/PHASE_00.md` section 7.4 (`representative`; `track,facades,crowd,skyline,train,racers,fx`) with plan section 13.4 | The same names |

One inexact attribution was found and corrected (section 9.6, the entry of `page-02.png`).

### 9.6 Edits made in session 5

| File | Edit |
|---|---|
| `docs/VISUAL_REFERENCE_MAP.md` | One sentence in the header about the second look at the images. Entry `page-02.png`: the sentence "The live HUD must match pitch pages 2 and 6" is now attributed to MASTER 1B alone, and the heading of 08 section 5 is quoted beside it. Entry `page-07.png` and section 5 row 7: the half-cut lettering on the Powerstep picture is named |
| `docs/ART_ASSET_PLAN.md` | None |
| `docs/DEVELOPMENT_STATUS.md` | The "Last updated" date; in this task's row the date cell and one clause of the result cell |
| `images_inspected.md` | New section 8 (session 5); the first sentence of section 7 |
| This file | The first paragraph; this section |

### 9.7 Privacy search

The search of section 7 was repeated with the Grep tool, without regard to case. The pattern is again not
reproduced. At the start of session 5 it was run on the three documents under `docs/`, on every file of this
evidence folder and on the handover file; after the edits of section 9.6 it was run again on the three documents.
Result of each of the four searches:

```
No matches found
```

The search on this evidence folder and on the handover file was repeated after this section was written; its
result is in the handover file.

### 9.8 What was not run in session 5

- The four probes of sections 4 and 5 (reference images, Blender, glTF load, font). Their results are those of
  session 3; their scripts and result files were not changed in session 5.
- The Read tool on the PDF without `pages` (section 3.2 holds the result of session 3).
- No rendered run, no export and no exported build, as before: this task produces documents.
