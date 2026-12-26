# Task 02-flow-audio-cues: the feedback cues

Every cue is made by project code at run time (`scripts/audio/audio_cue_synth.gd`, TD-056) from the numbers of
`resources/audio/feedback_cues.tres`; no audio file exists, and nothing was recorded or downloaded. The table is the
output of `tools/dev/godot --headless -s res://tests/audio/cue_report.gd` (reference PC, 2026-12-26, HEAD `a23db22`
with the changes of this task), which makes the bank twice inside its process (`AudioCueBank.build`). The tool was
run in **two separate processes** (COMMANDS.md sections 3.4 and 4.3): both printed this table with the same hashes
and the same digest over the hashes of all 18 streams, so four generations (two per process) gave the same samples.

| Generation | Process | `CUE_SET` line |
|---|---|---|
| 1 and 2 | first run (session 2, COMMANDS 3.4) | `streams=18 digest=f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a build_usec_1=110216 build_usec_2=119875` |
| 3 and 4 | second run (session 2, after the rendered run, COMMANDS 4.3) | `streams=18 digest=f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a build_usec_1=119144 build_usec_2=116263` |

Both runs ended with `CUE_RESULT problems=0` and exit code 0. Every stream is 16-bit signed mono PCM without a loop
(`AudioStreamWAV.FORMAT_16_BITS`); `seconds` is samples / sample rate (every pitch scale is 1). "peak" is the
largest sample magnitude as a share of full scale (32767); every peak is at most 0.70 (-3.10 dBFS), below full
scale and below the limit 0.9 of `AudioCue.PEAK_MAX`. "played dBFS" adds the volume of the player
(`AudioCue.volume_db`, never above 0 dB). Every player plays on the default bus `Master`.

| key | event | priority | seconds | samples | sample rate | peak | peak dBFS | played dBFS | SHA-256 of the samples (both processes) | equal within each process |
|---|---|---|---|---|---|---|---|---|---|---|
| perfect_dodge | perfect_action, tag perfect_dodge | SKILL | 0.110 | 4852 | 44100 | 0.5000 | -6.02 | -10.02 | `e1c2c0a790aed03d3a473c5f48c6117d98b6873ba8f538c45563e5fcc57bfe9e` | yes |
| perfect_slide | perfect_action, tag perfect_slide | SKILL | 0.140 | 6174 | 44100 | 0.5000 | -6.02 | -10.02 | `95a55666c3ce3ac81ab9ee40f44205219beee59e339fde93ed4291267b8f66c6` | yes |
| trick | perfect_action, tag trick | SKILL | 0.150 | 6615 | 44100 | 0.5000 | -6.02 | -10.02 | `b75f267c3ce8bc7c1b4443c7cd8ad432eca620e0df21615111a4237c6703ffb1` | yes |
| clean_landing | perfect_action, tag perfect_landing | SKILL | 0.140 | 6174 | 44100 | 0.5500 | -5.19 | -9.19 | `041e9ce5a138fc7f1a5c55fef0e0e01d21a3f8396c7b5ce7732be30e1a4e47de` | yes |
| powerstep | powerstep_qualified, tag powerstep (tier 1) | SKILL | 0.070 | 3087 | 44100 | 0.4500 | -6.94 | -12.94 | `c3a3f2e871f9d1dad4656e769272d4b300cf36b12311c2c057cece077ca5c356` | yes |
| hyperstep | powerstep_qualified, tag hyperstep (tier 2) | SKILL | 0.120 | 5292 | 44100 | 0.5000 | -6.02 | -11.02 | `54ff7013771d146dd1a7405beaebc5c8a09a11c1f8809f720a28ee06313c9ca3` | yes |
| gold_step | powerstep_qualified, tag gold_step (tier 3) | SKILL | 0.240 | 10584 | 44100 | 0.6000 | -4.44 | -7.44 | `8de3fa32292f124696a5dbd63465ff7e61811ae886e085ff4b86bc9767759341` | yes |
| cashout | powerstep_cashout | SKILL | 0.220 | 9702 | 44100 | 0.5500 | -5.19 | -9.19 | `c0b3256cc9c1571804e53252ad39f52eac00ae0d7b6c6e5078652ffa93ca8988` | yes |
| combo_tier_1 | combo_changed, tag step, that raises the combo tier | SKILL | 0.100 | 4410 | 44100 | 0.4500 | -6.94 | -12.94 | `c9a72d56172cfa818741767b6a2a199229068910690d4e42ac95ba787ff571a1` | yes |
| combo_tier_2 | combo_changed, tag step, that raises the combo tier | SKILL | 0.100 | 4410 | 44100 | 0.4500 | -6.94 | -12.94 | `83ee5fdb7f3c3f864fdc9a0452c57600711e6a22e845d8c58af2e0cb905f0511` | yes |
| combo_tier_3 | combo_changed, tag step, that raises the combo tier | SKILL | 0.100 | 4410 | 44100 | 0.4500 | -6.94 | -12.94 | `8913eda8016dd01f60074e287e8dd3d9f0614e2e6022c05ded0bd891b79a0e2e` | yes |
| combo_tier_4 | combo_changed, tag step, that raises the combo tier | SKILL | 0.100 | 4410 | 44100 | 0.4500 | -6.94 | -12.94 | `66b48c68e49b3abdeb9d67bad838d33f8630d784a623ac0e045c379ffdfa4cd9` | yes |
| combo_tier_5 | combo_changed, tag step, that raises the combo tier | SKILL | 0.100 | 4410 | 44100 | 0.4500 | -6.94 | -12.94 | `17aece500ef9f28c06a228b282ec7f6efdc76d3ef26d34ff1fc065d12233ee43` | yes |
| boost | boost_started | SKILL | 0.350 | 15435 | 44100 | 0.6000 | -4.44 | -7.44 | `9d927c43229ea35813948eac4d2d121581375aac3ba99fd9ade9168fa80bf9e3` | yes |
| overdrive | overdrive_started | SKILL | 0.360 | 15876 | 44100 | 0.6500 | -3.74 | -5.74 | `3eb90268241f79c06cf160eba34ffc54861cf1650e1bc8c82322bf4b2c9b19b5` | yes |
| ready | state copy: readiness READY (FLOW from 40) | ALERT | 0.180 | 7938 | 44100 | 0.4500 | -6.94 | -12.94 | `757837b474bd47b465e9d5719493f13fb74b143e225590c3ad6b24295138016d` | yes |
| overdrive_ready | state copy: readiness OVERDRIVE READY (FLOW 100) | ALERT | 0.270 | 11907 | 44100 | 0.5000 | -6.02 | -11.02 | `9deda6a5a8bf0523718aee56b235a84918b7210fe565f0d7af04acee98b6b00d` | yes |
| hit | hit (minor or major) | HAZARD | 0.250 | 11025 | 44100 | 0.7000 | -3.10 | -3.10 | `6a095c0cc9057caa583d80a5a06601f24abe9f3dcfea90c822425d3eb337c937` | yes |

Notes:

- The combo cue is one recipe (two notes, D5 and A5) raised per tier by `combo_tier_ratios`: 1, 2^(2/12), 2^(4/12),
  2^(5/12), 2^(7/12). Its five streams have the same length and peak and different samples; their zero crossings rise
  strictly from tier 1 to tier 5 (`tests/audio/test_audio_cues.gd`).
- Powerstep, Hyperstep and Gold Step have one, two and four notes and different samples.
- The synthesis of all 18 streams took 110 to 120 ms per build on the reference PC; it runs once per process, when
  the first race screen is ready.
- **Unverified (KI-007):** what a person hears. The numbers above are measured on the samples; nobody has listened
  to the cues on a device, and the levels are not balanced against music (Phase 10). The rendered scripted race of
  this task ran with the real driver (WASAPI) but its clean scripts begin no cue (`audio_cues` 0 in every line).
