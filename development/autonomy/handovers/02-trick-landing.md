# Handover: 02-trick-landing (end of session 5; supervisor wrap-up at 77 % context)

## Session 5 end state (read first; evidence COMMANDS.md section 6)
- Re-pin DONE (TESTING_GUIDE 9.3): test_race_determinism PINNED, test_recorded_scripts PINNED (28),
  tests/app HEADLESS_FINAL_HASH; FINISHES unchanged. test_flow_state sizes/version 5 DONE (exit 0).
- docs/ARCHITECTURE.md blocks + section 4.10 rows + NEW section 4.25 DONE; IMPLEMENTED + 3 classes; architecture
  filter exit 0. The 4.25 change table already names `CourseVisuals` (ramp + landing drawn): STILL TO BUILD.
- tests/flow/launch_kit.gd rewritten; NEW tests/flow/test_trick_landing.gd: 17 tests, filtered run exit 0,
  suite 1418 ms. Covers: greybox structure + flight lands on the surface at 12/18 and both rates; trick first/last
  tick pays 10 at landing only; outside pays 0 + skill_missed; no trick after a hit (air blocker, barricade at the
  landing); landing first/last pays 15, speed kept; earlier/no press -> penalty 0.85, 0 paid; flat jumps (JUMP ==
  JUMP_CONTEXT motion, no penalty, no record); caps min(25*m, 40) at the five tiers; spam across the launch = one
  trick + one landing; flat spam 10 s pays 0; JUMP never tricks/lands; priority overlap (landing first, one press
  one action, taken press buffers no jump); lane change in the trick window completes and avoids a blocker;
  arc on one parabola, two runs equal, both rates within 1/60 s; restore mid-flight pays once, refuses broken
  launches; finish in flight closes `finished`; LaunchState bytes round trip and refusals.
- NOT RUN in session 5: the full default run. RISK: +1.4 s suite time; default run was 56.5 s (COMMANDS 5.3), so
  about 58 s expected; the camera and visuals tests still to add must stay small. If over 60 s, trim the suite
  (e.g. share flights, run the 10 s spam at one speed per rate) rather than weakening any criterion.

## Next actions (in order)
1. `tools/dev/run_tests -- --filter=tests/hygiene/` (100 columns of the new suite and kit); fix wraps.
2. tests/race/test_course_safe_options.gd: pass a GroundProfile with the course ramps (GroundProfile.new() +
   set_ramps(ramps of course.opportunity_set.launches)) as the last argument of step_on_course; add one run over
   the ramp in lane 0 (from 642 - speed*1 s to 683 m, pilot) at 12/18 and both rates; keep the run count check.
3. Camera: tests/camera/camera_kit.gd launch recording (greybox, Launch-style placement by restore in lane 0 at
   632 m, no input, until 1 s after landing; marks take-off/landing) + new suite tests/camera/test_launch_view.gd:
   air margin >= 0.1 (V2 at the apex) and no racer-outside frame, camera rise <= 0.5 * apex, landing overshoot
   <= 0.05, rest <= 0.02 from 0.5 s after the landing (V3), 12/18 m/s, the four sequences. Do NOT add the window
   to Kit.WINDOWS. If a limit fails, adjust resources/camera inside MASTER 6 ranges and rerun tests/camera.
4. scripts/environment/course_visuals.gd: ramp wedge (lanes, start..lip, lip height) + landing-zone marking from
   the data; extend tests/environment/test_course_visuals.gd (bounds of the ramp mesh against the ramp data, the
   landing marking inside the surface).
5. Docs: FLOW_SYSTEM.md section 16 (rules, windows, priority 16.4, penalty, events, tests); TD-050 finish
   (penalty 0.85 plan value, priority rule, placement lane 0 642 m with the evidence of COMMANDS 2.3, snapshot 5,
   re-pinned pins and reason); ARCH section 5 FLOW row (trick and landing built) and section 4 state paragraph;
   TESTING_GUIDE (re-pin note); DEVELOPMENT_STATUS row; KNOWN_ISSUES (engine quirk of typed const dictionary of
   packed arrays, if worth a note); scripts/core/input_frame.gd JUMP_CONTEXT comment (Phase 02 priority).
6. Final `tools/dev/import` + `tools/dev/run_tests` into COMMANDS.md section 7 (run_msec after; must be < 60 s).

## Goal
One marked launch (ramp of the ground profile) + eligible landing surface on the greybox course; trick (10, 0.30 s
window, offset after take-off as data), perfect landing (15, last seconds_to_ticks(0.15) ticks before contact),
LAUNCH group base cap 25 / group cap 40; landing penalty (TD plan value 0.85); JUMP_CONTEXT airborne priority
(landing > trick; one action per press; ground = Phase 01 jump; JUMP never tricks); camera V2/V3 at apex; docs.

## Facts for the remaining work
- Movement: g = 33.33 m/s^2, jump speed 10 m/s. Launch: apex 2.3 m at 0.3 s, contact ~0.6715 s after the lip;
  lands ~8.1 m (12 m/s) / ~12.1 m (18 m/s) past the lip.
- Greybox data (resources/maps/greybox_opportunities.tres): ramp 1001 lane 0 642..648 lip 0.8 m 10 m/s; landing
  1002 lanes 0..4 648..672; offset 0.05 s; group 1000. Row 620 lane 0 blocker, row 680 lane 0 overhead sign.
- Camera model lift target = height * jump_follow_share (also on the ramp); camera_kit replays windows of a
  Recording (states[i] = motion after i steps) with `_replay`; `_measure_view` gives air_margin/racer_outside.
- run_msec before: 58618 (session 1, HEAD tree), 56105 (session 4, movement layer included).
