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

Images opened so far (Read tool): p12 1920x1080 (first run, same tick as the final), p11 1920x1080 and p01 1920x1080
(final run). Not yet opened: the contact sheets, the new comparison sheets, p08 and the 1280/2560 files.
