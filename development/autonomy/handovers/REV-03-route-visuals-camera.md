# Handover: REV-03-route-visuals-camera (independent review of 03-route-visuals-camera), session 2

Reviewer claude-opus-5-5, effort max. Snapshot 3be541fc1f82eee0e63436e4daff90fd2a51c02c (equal in code to the session-1
snapshot 62ab530: no builder repair in between; disk files verified by blob size and mtime). Session 2 is COMPLETE:
the structured verdict NEEDS_FIX (issues ISS-1 to ISS-7) was submitted and accepted ("Structured output provided
successfully"). Nothing is left for this review session; do not re-submit.

All commands, outcomes, images opened and findings: development/autonomy/evidence/REV-03-route-visuals-camera/REVIEW_NOTES.md
(probes hazard_probe.gd, u05_probe.gd, hazard_fixed_probe.gd; rendered runs rendered_phase03_runs_rev.jsonl and
rendered_greybox_runs_rev.jsonl beside it).

Confirmed in session 2: import exit 0; default run exit 0, 1061 tests, failed=0, run_msec=59177; long route-view suite
9 tests pass; shell starts with `--course=phase03`; rendered Phase 03 runs and two greybox runs reproduce the pins;
KI-067 probe reproduces; AC1 suite read and passing; all ten 1920 captures, the 1280/2560 contact sheets, p01 1280,
uw_p01 and three comparison sheets opened.

Criteria: AC1 PASS, AC2 FAIL (ISS-1, ISS-2), AC3 PASS, AC4 FAIL (ISS-3, ISS-4; ISS-5/6/7 minor), AC5 PASS.

Issues: ISS-1 major route-view-v7-hazard-check-vacuous; ISS-2 major u05-s-curve-not-in-camera-windows; ISS-3 minor
captures-md-p01-route-direction-reversed; ISS-4 minor s-curve-capture-is-f01-swing-not-u05; ISS-5 minor
branch-preview-arrows-not-captured; ISS-6 minor superseded-non-uw-2560-captures-kept; ISS-7 minor
docs-stale-td063-ki050-statements.

Next action (for the supervisor): schedule the repair of ISS-1 and ISS-2 in tests/camera (fix the `_hazard_s` fill in
`_prepare_course`, require hazard_frames > 0, add a U05 window and rename the F01 window; hazard_fixed_probe.gd shows
V7 then holds with no camera change), correct CAPTURES.md/TD-063/KI-050, add U05 and preview-arrow captures at the three
sizes, delete the superseded non-uw 2560 captures, re-run the long suite and the default run under 60 s, then a fresh
independent re-review.
