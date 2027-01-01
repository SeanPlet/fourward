# Handover: REV-03-route-visuals-camera (independent review of 03-route-visuals-camera), end of session 1

Reviewer claude-opus-5-5, effort max. Snapshot 62ab5303a268613d829ad441459b218ec9a8dd8d. Returned at the
supervisor's request (76 % context) with verdict NEEDS_FIX and status partial.

All commands, outcomes and findings: development/autonomy/evidence/REV-03-route-visuals-camera/REVIEW_NOTES.md
(probes u05_probe.gd and hazard_probe.gd beside it).

Confirmed: import exit 0; default run exit 0, 1061 tests, failed=0, run_msec=58914; long route view suite 9 tests
pass; shell starts with `--course=phase03`; rendered hashes are the pinned ones; AC1 suite read and passing.

Verdict basis (cannot become PASS without repair): finding 1 (V7 hazard check vacuous in
tests/camera/route_view_kit.gd `_prepare_course`, `_hazard_s` never filled) and finding 2 (U05 S-curve, main
60-150 m, in no camera window; `s_curve` window and TD-063 name the F01 swing). Minor: CAPTURES.md p01 direction,
p08 is not U05, no capture of the preview arrows, superseded non-uw 2560 captures.

Next action for a fresh reviewer session (only if the supervisor wants the review completed rather than a repair
scheduled): open the 1280x720 and uw_ 2560x1080 captures and the remaining comparison/contact sheets, read the
KI-048/KI-050/KI-067 rows (docs/KNOWN_ISSUES.md lines 434-437, 508, 544-546, 667), and re-check the findings above.
Otherwise schedule the repair of findings 1 and 2 (tests/camera scope) with fresh captures of U05.
