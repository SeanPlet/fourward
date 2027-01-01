# Task 03-traversal-audio-cues: the traversal cues

Every cue is made by project code at run time (`scripts/audio/audio_cue_synth.gd`, TD-056, extended by TD-065) from
the numbers of `resources/audio/feedback_cues.tres`; no audio file exists, and nothing was recorded or downloaded.
The table is the output of `tools/dev/godot --headless -s res://tests/audio/cue_report.gd` (reference PC,
2027-01-01, HEAD `504df15` with the uncommitted changes of this task), which makes the whole bank twice inside its
process (`AudioCueBank.build`) and compares the two builds stream by stream. The tool was run in **two separate
processes** (COMMANDS.md sections 3.1 and 3.2): both printed the same table, the same hash of every stream and the
same two digests, so four generations (two per process) gave the same samples.

| Generations | Process | `CUE_SET` line | `CUE_SET_FIRST` line |
|---|---|---|---|
| 1 and 2 | first run (session 2, COMMANDS 3.1) | `streams=23 digest=f3c78cfaf4e61cd628b251872b7ec3a71340d338a0c7e5148f2708f72c05329d build_usec_1=113947 build_usec_2=158772` | `streams=18 digest=f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a` |
| 3 and 4 | second run (session 3, COMMANDS 3.2) | `streams=23 digest=f3c78cfaf4e61cd628b251872b7ec3a71340d338a0c7e5148f2708f72c05329d build_usec_1=143828 build_usec_2=143830` | `streams=18 digest=f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a` |

Both runs ended with `CUE_RESULT problems=0` and exit code 0.

**The 18 streams of Phase 02 are unchanged to the byte.** `CUE_SET_FIRST` is the digest (SHA-256 over the hex
SHA-256 of each stream, in bank order) of the first 18 streams, computed the way the `CUE_SET` digest of task
`02-flow-audio-cues` was. It equals the digest that task recorded in two processes
(`development/autonomy/evidence/02-flow-audio-cues/CUES.md` and its `COMMANDS.md` sections 3.4 and 4.4:
`f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a`); every one of the 18 hashes below is also the
hash printed in that file. `tests/audio/test_traversal_cues.gd` checks the same digest in every test run.

Every stream is 16-bit signed mono PCM at 44 100 Hz (`AudioStreamWAV.FORMAT_16_BITS`); `seconds` is samples / sample
rate. "peak" is the largest sample magnitude as a share of full scale (32767); every peak is at most 0.70 (-3.10
dBFS), below full scale and below the limit 0.9 of `AudioCue.PEAK_MAX`. "played dBFS" adds the volume of the player
(`AudioCue.volume_db`, never above 0 dB). Every player plays on the default bus `Master`; nothing is ducked.

## The table (second run, verbatim; the first run printed the same rows)

| key | event | priority | seconds | loop | samples | sample rate | peak | peak dBFS | played dBFS | SHA-256 of build 1 | equal to build 2 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| perfect_dodge | perfect_action, tag perfect_dodge | SKILL | 0.110 | no | 4852 | 44100 | 0.5000 | -6.02 | -10.02 | `e1c2c0a790aed03d3a473c5f48c6117d98b6873ba8f538c45563e5fcc57bfe9e` | yes |
| perfect_slide | perfect_action, tag perfect_slide | SKILL | 0.140 | no | 6174 | 44100 | 0.5000 | -6.02 | -10.02 | `95a55666c3ce3ac81ab9ee40f44205219beee59e339fde93ed4291267b8f66c6` | yes |
| trick | perfect_action, tag trick | SKILL | 0.150 | no | 6615 | 44100 | 0.5000 | -6.02 | -10.02 | `b75f267c3ce8bc7c1b4443c7cd8ad432eca620e0df21615111a4237c6703ffb1` | yes |
| clean_landing | perfect_action, tag perfect_landing | SKILL | 0.140 | no | 6174 | 44100 | 0.5500 | -5.19 | -9.19 | `041e9ce5a138fc7f1a5c55fef0e0e01d21a3f8396c7b5ce7732be30e1a4e47de` | yes |
| powerstep | powerstep_qualified, tag powerstep (tier 1) | SKILL | 0.070 | no | 3087 | 44100 | 0.4500 | -6.94 | -12.94 | `c3a3f2e871f9d1dad4656e769272d4b300cf36b12311c2c057cece077ca5c356` | yes |
| hyperstep | powerstep_qualified, tag hyperstep (tier 2) | SKILL | 0.120 | no | 5292 | 44100 | 0.5000 | -6.02 | -11.02 | `54ff7013771d146dd1a7405beaebc5c8a09a11c1f8809f720a28ee06313c9ca3` | yes |
| gold_step | powerstep_qualified, tag gold_step (tier 3) | SKILL | 0.240 | no | 10584 | 44100 | 0.6000 | -4.44 | -7.44 | `8de3fa32292f124696a5dbd63465ff7e61811ae886e085ff4b86bc9767759341` | yes |
| cashout | powerstep_cashout | SKILL | 0.220 | no | 9702 | 44100 | 0.5500 | -5.19 | -9.19 | `c0b3256cc9c1571804e53252ad39f52eac00ae0d7b6c6e5078652ffa93ca8988` | yes |
| combo_tier_1 | combo_changed, tag step, that raises the combo tier | SKILL | 0.100 | no | 4410 | 44100 | 0.4500 | -6.94 | -12.94 | `c9a72d56172cfa818741767b6a2a199229068910690d4e42ac95ba787ff571a1` | yes |
| combo_tier_2 | combo_changed, tag step, that raises the combo tier | SKILL | 0.100 | no | 4410 | 44100 | 0.4500 | -6.94 | -12.94 | `83ee5fdb7f3c3f864fdc9a0452c57600711e6a22e845d8c58af2e0cb905f0511` | yes |
| combo_tier_3 | combo_changed, tag step, that raises the combo tier | SKILL | 0.100 | no | 4410 | 44100 | 0.4500 | -6.94 | -12.94 | `8913eda8016dd01f60074e287e8dd3d9f0614e2e6022c05ded0bd891b79a0e2e` | yes |
| combo_tier_4 | combo_changed, tag step, that raises the combo tier | SKILL | 0.100 | no | 4410 | 44100 | 0.4500 | -6.94 | -12.94 | `66b48c68e49b3abdeb9d67bad838d33f8630d784a623ac0e045c379ffdfa4cd9` | yes |
| combo_tier_5 | combo_changed, tag step, that raises the combo tier | SKILL | 0.100 | no | 4410 | 44100 | 0.4500 | -6.94 | -12.94 | `17aece500ef9f28c06a228b282ec7f6efdc76d3ef26d34ff1fc065d12233ee43` | yes |
| boost | boost_started | SKILL | 0.350 | no | 15435 | 44100 | 0.6000 | -4.44 | -7.44 | `9d927c43229ea35813948eac4d2d121581375aac3ba99fd9ade9168fa80bf9e3` | yes |
| overdrive | overdrive_started | SKILL | 0.360 | no | 15876 | 44100 | 0.6500 | -3.74 | -5.74 | `3eb90268241f79c06cf160eba34ffc54861cf1650e1bc8c82322bf4b2c9b19b5` | yes |
| ready | state copy: readiness READY (FLOW from 40) | ALERT | 0.180 | no | 7938 | 44100 | 0.4500 | -6.94 | -12.94 | `757837b474bd47b465e9d5719493f13fb74b143e225590c3ad6b24295138016d` | yes |
| overdrive_ready | state copy: readiness OVERDRIVE READY (FLOW 100) | ALERT | 0.270 | no | 11907 | 44100 | 0.5000 | -6.02 | -11.02 | `9deda6a5a8bf0523718aee56b235a84918b7210fe565f0d7af04acee98b6b00d` | yes |
| hit | hit (minor or major) | HAZARD | 0.250 | no | 11025 | 44100 | 0.7000 | -3.10 | -3.10 | `6a095c0cc9057caa583d80a5a06601f24abe9f3dcfea90c822425d3eb337c937` | yes |
| grind_start | grind_started, tag jump or route | SKILL | 0.100 | no | 4410 | 44100 | 0.5500 | -5.19 | -9.19 | `0794b8744c3b17743a88fd14ca87e598344544d1ff933f75de9f139ded4bb443` | yes |
| grind_loop | loop from grind_started to the end of the grind (grind_ended completed, hop, minor or major; fell; hit; finished; race_ended; a state copy off the rail) | SKILL | 0.240 | hold 0.50 s, tremolo 25.0 Hz x 0.35 | 10584 | 44100 | 0.3500 | -9.12 | -21.12 | `e7419ef3de6a41960f1bdeee58694789f1e2775299ffa88d47d249a8913c05a6` | yes |
| rail_transfer | perfect_action, tag route_transition, id of a rail transfer started (transfer_started) | SKILL | 0.120 | no | 5292 | 44100 | 0.5000 | -6.02 | -10.02 | `28ac88d07ecf45060151b24c5b2fe06fc59f9a69e57bfc1270676a24eb98ce37` | yes |
| route_transition | perfect_action, tag route_transition, id of a technical connector | SKILL | 0.195 | no | 8601 | 44100 | 0.5500 | -5.19 | -8.19 | `d33324086bf6bbe5d626359bcb159c204e6663e939216deb5c1752f84817803a` | yes |
| draft_start | draft_started (quiet) | SKILL | 0.300 | no | 13230 | 44100 | 0.3000 | -10.46 | -22.46 | `4fffaaabc83f8df74a3c86bd7320142404e23d4e9093bd94c54b133b0b4d100d` | yes |

## The five cues of this task

- **grind_start** (one-shot, 0.10 s): a short bright two-note clack at the confirmed `grind_started` of the local
  racer with the tag `jump` or `route`; the `grind_started` of a transfer (tag `transfer`) plays none, so a transfer
  is heard once, as `rail_transfer`.
- **grind_loop** (the one looping stream, 10 584 samples repeated whole, `LOOP_FORWARD` from 0 to the last sample):
  a metallic bed with a 25 Hz rattle at depth 0.35, begun with `grind_start`. A voice holds it for 0.5 s; every state
  copy that shows the local racer still grinding renews the hold, a state copy off the rail stops it, and so do the
  events `grind_ended` (`completed`, `hop`, `minor`, `major`, but not `transfer`), `fell`, `hit`, `finished` and
  `race_ended`. If no renewal comes (a long frame or a lost state copy) it stops when its hold runs out. The seam of
  the loop (last sample to first) is no larger than the largest step between neighbouring samples inside it
  (`tests/audio/test_traversal_cues.gd`). Played peak -21.12 dBFS.
- **rail_transfer** (0.12 s, a two-note glide): the confirmed `perfect_action` with the tag `route_transition` whose
  id is a rail transfer that the local racer started (`transfer_started`) in this race.
- **route_transition** (0.195 s, a three-note figure): the same grant for any other id (a technical connector).
- **draft_start** (0.30 s, a quiet dull swell): the confirmed `draft_started` of the local racer; a draft point and
  `draft_ended` play nothing. Played peak -22.46 dBFS.

**Levels (TD-065 item 7):** the quietest played peak of the other one-shot cues is -12.94 dBFS (`powerstep`,
`combo_tier_1` to `_5`, `ready`); the grind loop plays 8.18 dB and the draft start 9.52 dB below it (the rule asks for at
least 6 dB; `tests/data/test_traversal_cue_defaults.gd`). All five are SKILL cues, so a hit (HAZARD, -3.10 dBFS)
always takes a voice before them and they never take the voice of a hit (`tests/audio/test_traversal_cues.gd`).

**Cost:** one build of all 23 streams took 113 947 to 158 772 microseconds on the reference PC (four builds in the
two processes; the 18 streams of Phase 02 took 110 to 120 ms in the evidence of task `02-flow-audio-cues`). The bank
is built once per process (`AudioCueBank.for_set`), when the first race screen is ready, never during a race.

## Unverified (KI-007)

What a person hears: the numbers above are measured on the samples in memory, and the tests run on the headless dummy
audio driver. Nobody has listened to the cues on a device: whether the loop's seam clicks, whether its stop is heard
as a cut, whether the draft start is loud enough to notice, and the balance against music (Phase 10) are not
verified. The gaps that the tests do not cover are listed in `docs/KNOWN_ISSUES.md` KI-081.
