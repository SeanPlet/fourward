# 03-route-visuals-camera-fix1-1: commands and outcomes

Repair of REV-03-route-visuals-camera (cycle 1). HEAD 88965f9 + uncommitted task files. claude-opus-5-5, effort max.

## Session 1 (2027-01-01)

| # | Command | Outcome |
|---|---|---|
| 1 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera-fix1-1/window_probe.gd` (first form, per replay) | exit 0; output too long for the display (62 KB), not kept; the probe was then cut to one line per window |
| 2 | same (final form) | exit 0; tables 38/7/3 = standing proxies; every window of every line has hazard states (6 to 452) and hazard frames in all 12 replays (least 7); hazard frames 91539, outside 0, smallest margin 0.0889; U05 window V2 x 0.368..0.591, y 0.564..0.747, no cut, no step (`logs/window_probe.txt`) |
| 3 | `tools/dev/run_tests -- --filter=tests/camera/test_route_view --long` | exit 0; tests=9 failed=0; suite 21418 ms (`logs/camera_view_long.txt`) |
| 4 | same with the original defect put back for one run (mutation check) | exit 1; tests=9 failed=4: the table check of test_v1, the per-line checks and the per-window `states with a hazard ahead` checks catch it |
| 5 | same, fix restored | exit 0; tests=9 failed=0; suite 21501 ms |
| 6 | `tools/dev/import` | exit 0 |
| 7 | `tools/dev/run_tests -- --filter=test_route_capture --long` | exit 0; tests=2 failed=0; suite 2498 ms (before the arrow depth limit) |
| 8 | `tools/dev/capture res://scenes/capture/route_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/03-route-visuals-camera/captures --cmp-dir=res://development/autonomy/evidence/03-route-visuals-camera-fix1-1/comparisons --commit=88965f9+uncommitted` | exit 0; saved=14 of=14 failed_checks=0; p12 arrows=5,5 (far F01 arrows counted by projection alone) -> `ARROW_VIEW_M` 40 m added; files overwritten by row 10 |
| 9 | `tools/dev/run_tests -- --filter=test_route_capture --long` | exit 0; tests=2 failed=0; suite 2557 ms |
| 10 | row 8 again (final fixture) | exit 0; saved=14 of=14 failed_checks=0; ticks of p01-p10 unchanged (1050, 1286, 1401, 1907, 2508, 2850, 1286, 3018, 244, 316); p11 tick 645 (90.093 m), p12 tick 898 (148.134 m, arrows=5,0) (`logs/route_capture_1920x1080.txt`) |
| 11 | row 10 with `--resolution 1280x720` | exit 0; 14/14, same ticks and measures (`logs/route_capture_1280x720.txt`) |
| 12 | row 10 with `--resolution 2560x1080` | exit 0; 14/14, same ticks, files `uw_...` (`logs/route_capture_2560x1080.txt`) |
| 13 | `tools/dev/ffmpeg -y -i <the twelve 1280x720 captures in id order> -filter_complex "xstack=inputs=12:layout=0_0\|w0_0\|w0+w0_0\|0_h0\|w0_h0\|w0+w0_h0\|0_h0+h0\|w0_h0+h0\|w0+w0_h0+h0\|0_h0+h0+h0\|w0_h0+h0+h0\|w0+w0_h0+h0+h0,scale=1920:1440" -frames:v 1 -update 1 development/autonomy/evidence/03-route-visuals-camera-fix1-1/contact/contact_shots_1280x720.png` | exit 0; 1920x1440 |
| 14 | the same with `-loglevel error` for the twelve `uw_` 2560x1080 captures (`scale=2400:1350`) and the twelve 1920x1080 captures (`scale=1920:1440`); the four 1280x720 and 2560x1080 comparison sheets (`xstack=inputs=4:layout=0_0\|w0_0\|0_h0\|w0_h0,scale=1600:-2`) | exit 0 each (no output); not yet opened |

Images opened in session 1 (Read tool): p12 1920x1080 (first run, same tick as the final), p11 1920x1080 and p01
1920x1080 (final run).

## Session 2 (2027-01-01)

| # | Command | Outcome |
|---|---|---|
| 15 | Read `contact/contact_shots_1920x1080.png` and `captures/p05_phase03_drop_1920x1080.png` (row 10 files) | p05's line says `arrows=0,5` (the F01 preview, marker 512 m) but no arrow is seen beyond the green ramp |
| 16 | `tools/dev/ffmpeg -y -loglevel error -i development/autonomy/evidence/03-route-visuals-camera/captures/p05_phase03_drop_1920x1080.png -vf "crop=480:220:780:280,scale=1920:880:flags=neighbor" -frames:v 1 -update 1 development/autonomy/evidence/03-route-visuals-camera-fix1-1/crops/crop_p05_beyond-lip_1920x1080.png` | exit 0; opened: no arrow beyond the lip. The far edge of the ramp lies at about y 495 px, where the lip of a level deck 12.9 m from the camera would lie at about 599 px: the drawn lip is too high. Cause: `CourseVisuals._add_launches` stands the wedge (a `PrismMesh`) on the level frame of the middle of the ramp; R04's ramp lies on a surface that falls 3.2 m (478 to 494 m) while `LaunchRamp.surface_height` is above the route surface, so the movement's deck is level at 3.2 m and the drawn top rose from 1.6 to 4.8 m. Fixed: the launches of a course of pieces are `RoutePieces.BATCH_RAMPS` / `BATCH_LANDINGS` |
| 17 | `tools/dev/run_tests -- --filter=tests/environment` | exit 0; suites=3 tests=17 failed=0 (test_route_visuals 697 ms) |
| 18 | same filter `tests/environment/test_route_visuals` with the old geometry put into the new pieces for one run (top + surface at the middle - surface at the end; mutation check) | exit 1; tests=3 failed=1: per ramp lane "a level deck in the world, top 1.6000 m at the start and 4.8000 m at the lip", "the drop at the lip is the lip height, 4.8000 m" and the piece check |
| 19 | row 17 again, fix restored | exit 0; suites=3 tests=17 failed=0 |
| 20 | row 10 again (1920x1080), after the ramp fix | exit 0; saved=14 of=14 failed_checks=0; every tick, place and measure as in row 10 (`logs/route_capture_1920x1080.txt`, overwritten) |
| 21 | row 20 with `--resolution 1280x720` | exit 0; 14/14, failed_checks=0, same ticks (`logs/route_capture_1280x720.txt`) |
| 22 | row 20 with `--resolution 2560x1080` | exit 0; 14/14, failed_checks=0, same ticks, files `uw_...` (`logs/route_capture_2560x1080.txt`) |
| 23 | row 13 (1280x720 contact sheet), then the same for the twelve 1920x1080 files (`scale=1920:1440`) and the twelve `uw_` files (`scale=2400:1350`), all with `-loglevel error` | exit 0 each, no output; `contact/contact_shots_<size>.png` |
| 24 | `tools/dev/ffmpeg -y -loglevel error -i <cmp page-08 1280x720> -i <cmp 01-player-perspective 1280x720> -i <cmp page-08 2560x1080> -i <cmp 01-player-perspective 2560x1080> -filter_complex "xstack=inputs=4:layout=0_0\|w0_0\|0_h0\|w0_h0,scale=1600:-2" -frames:v 1 -update 1 development/autonomy/evidence/03-route-visuals-camera-fix1-1/contact/contact_sheets_1280x720_2560x1080.png` | exit 0, no output |
