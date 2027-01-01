# Superseded files in this folder: NOT evidence

Written by the repair task 03-route-visuals-camera-fix1-2 (review REV-03-route-visuals-camera, finding ISS-6),
2027-01-01. The thirteen files below are **superseded and are not evidence of any criterion**. Only the files
named in the rows of `../CAPTURES.md` count: `p01` to `p12` at `_1920x1080` and `_1280x720`, and the ultrawide
layout check `uw_p01` to `uw_p12` at `_2560x1080` (names of `docs/VISUAL_REFERENCE_MAP.md` section 4.3).

They were written by the original task 03-route-visuals-camera before its review (local times 05:40 to 05:45),
so they predate every picture of the repair 03-route-visuals-camera-fix1-1 (07:30 to 07:31), which took all
twelve shots again after its fix of the drop ramp (`../CAPTURES.md` finding 6). Sizes and times are those of
`ls -l development/autonomy/evidence/03-route-visuals-camera/captures` in this task (row 3 of
`../../03-route-visuals-camera-fix1-2/COMMANDS.md`).

| Superseded file | Bytes | Written | Why | The file that counts | Bytes |
|---|---:|---|---|---|---:|
| `p01_phase03_route-split_2560x1080.png` | 201013 | 05:41 | 2560x1080 without the `uw_` prefix | `uw_p01_phase03_route-split_2560x1080.png` | 201019 |
| `p02_phase03_elevated-branch_2560x1080.png` | 199268 | 05:41 | the same | `uw_p02_phase03_elevated-branch_2560x1080.png` | 199317 |
| `p03_phase03_rail-grind_2560x1080.png` | 222467 | 05:41 | the same | `uw_p03_phase03_rail-grind_2560x1080.png` | 222493 |
| `p04_phase03_rail-transfer_2560x1080.png` | 258546 | 05:41 | the same | `uw_p04_phase03_rail-transfer_2560x1080.png` | 258669 |
| `p05_phase03_drop_2560x1080.png` | 143461 | 05:41 | the same, and before the ramp fix | `uw_p05_phase03_drop_2560x1080.png` | 152486 |
| `p06_phase03_risky-shortcut_2560x1080.png` | 210107 | 05:41 | the same | `uw_p06_phase03_risky-shortcut_2560x1080.png` | 210107 |
| `p07_phase03_route-display_2560x1080.png` | 216479 | 05:41 | the same | `uw_p07_phase03_route-display_2560x1080.png` | 216461 |
| `p08_phase03_s-curve_2560x1080.png` | 223087 | 05:41 | the same, and the old state name | `uw_p08_phase03_f01-swing_2560x1080.png` | 223558 |
| `p09_phase03_major-hit_2560x1080.png` | 167952 | 05:41 | the same | `uw_p09_phase03_major-hit_2560x1080.png` | 168876 |
| `p10_phase03_placement_2560x1080.png` | 167630 | 05:41 | the same | `uw_p10_phase03_placement_2560x1080.png` | 169131 |
| `p08_phase03_s-curve_1920x1080.png` | 193464 | 05:40 | old state name: the shot is the F01 swing, not the U05 S-curve (ISS-4) | `p08_phase03_f01-swing_1920x1080.png` | 193959 |
| `p08_phase03_s-curve_1280x720.png` | 128441 | 05:41 | the same | `p08_phase03_f01-swing_1280x720.png` | 129123 |
| `uw_p08_phase03_s-curve_2560x1080.png` | 223087 | 05:45 | the same | `uw_p08_phase03_f01-swing_2560x1080.png` | 223558 |

The U05 S-curve is `p11_phase03_s-curve_*` (and `uw_p11_...`), a different shot.

**Why they are still here.** A worker has no delete command (`rm` and `mv` are denied to workers), and the
supervisor's `delete_files` removes only files that git tracks and whose path matches the task scope; no file
of this folder is tracked (`git ls-files -- development/autonomy/evidence/03-route-visuals-camera/captures`
prints nothing), and the scope entry `development/autonomy/evidence/03-route-visuals-camera/captures/` names the
folder, not the files in it. Both repairs listed the thirteen files for deletion. Whoever deletes them deletes
exactly these thirteen and this note; no other file of the folder is superseded.
