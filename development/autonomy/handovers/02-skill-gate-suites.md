# Handover: 02-skill-gate-suites (session 5, in progress; supervisor checkpoint at 65 % context)

## Session 5 state (read first; trust files on disk)
- Baseline recorded: COMMANDS.md section 13 (import exit 0; run_tests exit 0, run_msec=58047,
  817 tests, E1..E5 suites all in the default run).
- LONG moves DONE (comments name the guard suite): test_trick_landing
  `test_jump_context_spam_across_the_launch_gives_one_trick_and_one_landing` (E2);
  test_powerstep_chain `test_a_restore_and_a_replay_qualify_and_pay_nothing_twice` (E3);
  test_perfect_rules + `test_a_restore_and_a_replay_pay_nothing_twice` (E3). KEPT on purpose:
  test_powerstep_chain respawn/recovery test (only test of the Powerstep `hit` reason),
  test_trick_landing jump_never (JUMP in both windows) and flat 10 s spam (01 bullet 4: 10 s),
  test_flow_boost at 39 (combo 2). NOT yet run after the moves. Record in COMMANDS.md 14.
- NEW `tests/flow/skill_pilot.gd` (wraps tests/race/recording_pilot.gd; plan of perfect actions
  pressed when PerfectKit.last_safe <= half window; BOOST once past boost_at_s; crash_ids ignored).
- NEW `tests/flow/guard_recovery_kit.gd` (G3): SCRIPTS (3 Phase 01 + recovery_skill), HARM_OF,
  SKILL_PLAN (42 slide l2, 82 dodge 2->3, 103 slide l3, 123 dodge 3->2, 172 slide l2),
  SKILL_BOOST_AT_S 283, SKILL_CRASH_IDS [142]; `play_script(recording, rate)` (facts; FLOW read
  from harm-tick events + one read_state; `meter_tracked`), `script_problems(name, facts)`,
  `repeat_hashes`, `line_of`.
- NEW `tests/flow/record_skill_recovery.gd` (SceneTree tool) -> WROTE
  `resources/maps/greybox_scripts/recovery_skill.tres` (18 entries, seed 20261215). Run 2
  (`tools/dev/godot --headless -s res://tests/flow/record_skill_recovery.gd`) exit 0:
  60: finish_tick 3932 fraction 0.537312303927584 final_hash 277fac59d9caaccb;
  120: finish_tick 7864 fraction 0.0652886996181075 final_hash 663faa43474a5ca7; perfect_ids
  [42,82,103,123,172], fall at 142 meter 20->10, combo reset, boost ended, 1 flow_lost,
  crash record fall/-10, checkpoints 1->1, meter_end 25, SKILL_SCRIPT_SUMMARY failed=0.
  Run 1 exit 1 = kit defect (copy_racer_to has no FLOW) -> fixed. Write both into COMMANDS.md 14.
- CHANGED tests/race/race_kit.gd: `SKILL_RECOVERY_SCRIPT = "recovery_skill"`.

## Next actions (in order)
1. tests/race/test_recorded_scripts.gd: rename folder test to
   `test_the_folder_holds_fifteen_scripts_that_a_race_can_play`; `all_scripts()` appends
   `Kit.SKILL_RECOVERY_SCRIPT`; keep `RECOVERY_SCRIPTS.size()==3` check; do NOT touch
   check_recovery_script / the three-recovery test (Phase 01 suites unchanged).
2. NEW tests/flow/test_recovery_with_flow.gd (G3, both rates):
   a) recovery_skill validated finish: RecoveryKit.play_script + script_problems == [] + pinned
      PINNED/FINISHES above (re-pin note); engine errors none.
   b) LONG: `test_a_second_run_of_each_recovery_script_gives_the_same_hashes` (4 scripts x 2
      rates, play_script hashes == repeat_hashes, script_problems empty).
   c) fixture crashes (guard_course: minor SIGN 22, major SCHEDULED 32, fall GAP 42) with FLOW 81,
      combo 4, chain 2, BOOST or OVERDRIVE (+ mini-turbo variant) injected 1 tick before contact
      (pattern test_flow_crash `_restore_with_flow`): events of the tick, meter 40, combo 0,
      chain/charge 0, boost ended + cooldown, turbo ended + lockout, 1 crash record; no harm and
      no flow_lost until recovery+protection over.
   d) respawn: fall at 700 after a paid launch -> respawn 590 (checkpoints_passed 2 kept),
      re-flown launch = duplicates, no FLOW; finish reached with checkpoints 2 of 2.
3. Tool tests/flow/skill_guards.gd (`-- --out=<file>`; exit 0/1/2): E1 (Guard.clear_inputs
   weave scenarios 10 s), E2 (spam 10 s + launch spam), E3 (RepeatKit.run_course), E4
   (FuzzKit.run_clear_sequence x2000 per rate aggregated + FuzzKit.run_course whole course both
   variants), E5 (BoostKit scenarios), G3 recovery-script lines (4 x 2 rates, repeat hashes);
   JSON line per scenario + summary; then injected failure run (e.g. `--inject=pay_weave`) exit 1.
   Output -> evidence skill_guards.jsonl; COMMANDS.md.
4. Docs: TESTING_GUIDE (9.7 rows: skill_guards, record_skill_recovery, setup_cost_probe in 9.6;
   section 5 long list), FLOW_SYSTEM section 17 (each guard + where proven), DEVELOPMENT_STATUS
   Phase 02 task log row; TD/KI only if a game defect is found (none so far: all failures were kit
   defects).
5. Final: tools/dev/import, tools/dev/run_tests (run_msec < 60 s), `-- --long`; COMMANDS.md.

## Facts (do not re-read)
- See session 4 notes below for kits (guard_kit, guard_boost_kit, guard_repeat_kit,
  guard_fuzz_kit, fixtures/guard_course: rows 400 B(12) 460 O(22) 520 T(32) 700 G(42), anchor
  590 l2, ramp 600..606 l2, landing ..660, checkpoints 250/500, finish 760).
- `copy_racer_to` copies motion + progress only (no FLOW): read FLOW via Kit.read_state.
- Greybox opportunities in lane 2: 42@100 slide, 82@180 dodge(1,3), 102@220 slide, 172@360
  slide, 202@424 scheduled dodge, 212@460, 242@520, 282@600; lane 3: 103@220 slide, 123@260
  dodge->2. Combo grace 5 s (60 m at 12 m/s).

## Session 4 end state (older)
- DONE and PASSING: E1 weave, E2 spam, E5 boost, E3 repeat, E4 sample suites; kit speed-up
  (race_kit `master_of`); probe tool tests/race/setup_cost_probe.gd (mention in TESTING_GUIDE).
- Facts: E4 bound = 40 x distinct reward groups reached (+60 x dodges reached for FLOW_ONLY);
  E3 re-approach after recovery+protection via PerfectKit.place -> `duplicate` records.
