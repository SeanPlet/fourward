# Handover 02-status-docs-fix2-1 (session 1) - PARTIAL (checkpoint at 66 % context)

Goal: repair REV-02-status-docs-2 findings SD2-1 (line-level coverage of consistency_check), SD2-2, SD2-3, SD2-4.
FX = development/autonomy/evidence/02-status-docs-fix2-1/. SD2 = evidence/02-status-docs/.

## Done (all verified)
- SD2-2: STATUS G5 cell now names four runs (three under, one over). SD2-3: GAME_DESIGN quote verbatim
  ("Reduced flashes, effects, speed lines, camera shake"); all quoted fragments of GD sections 10-15 grepped in the pack: found.
  SD2-4: GD header lists preamble paragraph, sections 0,2,3,5,6,7,8,9 and 16 (renumbered). DOCS ARE FINAL: do not edit
  README/STATUS/KI/GD/ROADMAP again (line numbers in the sources depend on them; FX/docs_diff_u0.txt is the population).
- Runs on the tree, logged in FX/COMMANDS.md sections 1-7 (finish_runs 10 clean, guards 304 pass msec 80082, comparison
  pass, smoke BOOT_OK, import exit 0, run_tests exit 0 118/868/0 run_msec=59160, HEAD 10729bc1cef6). FX/*.jsonl written.
  FX/COMMANDS.md line anchors: finish summary :26, guards :38, comparison :51, boot :64, tests :237-240.
- Tool FX/claim_coverage.gd (skeleton/verify/control; keys RM|GD|ST|KI|RD:a-b; section "## 11. Coverage index" with
  markers <!-- ROWS-BEGIN --> / <!-- ROWS-END --> in SD2/consistency_check.md; section 11 NOT yet appended).
  431 units in FX/docs_diff_u0.txt (skeleton_0.md).
- Source files written: FX/sources_RM_RD.txt (README + ROADMAP, done), FX/sources_ST1.txt (STATUS lines 3-121, done),
  support files FX/listings.txt, listings2.txt, listings3.txt (real Grep/ls output).

## Open
1. STATUS sources for lines 123-171 and 190,203,224,242,244,258,260,275,295,322,514,519-522,524-525,527-528
   (new file FX/sources_ST2.txt). Facts: KI counts FX/listings3.txt; D-014 DECISIONS.md:21, D-016 :23, D-029 :36, D-030 :37;
   Phase 01 record: EV/01-status-docs/COMMANDS.md:3 (2026-12-25), :170 (86 suites 703 tests); accept commits a0948a0, a731e76.
2. GD sources (FX/sources_GD.txt): new lines = diff line - 179 for sections 10-16 (249-439), hunks +4-11, 19-20, 28-35, 58, 67,
   78, 100-102, 163, 172, 183, 206-207, 214, 221-223, 226, 240-245, 442-446. Facts in FX/listings2.txt section 7; flow_config.tres
   lines 7-43; APPROACH_M tests/flow/opportunity_author.gd:18; SNAPSHOT_VERSION race_simulation.gd:27.
3. KI sources (FX/sources_KI.txt): new lines 12-21, 312-313, 336, 366, 462-505 (= diff line - 192 for 654-697).
   KI-043 five frames: EV/02-phase02-performance-fix1-2/tables3.md:638-646 (five runs, one frame each, race 1, inside first 1.0 s);
   KI-066 56.4 s: EV/02-skilled-vs-safe/COMMANDS.md (run_msec=56377); line 1267 of FLOW_SYSTEM: grep docs/FLOW_SYSTEM.md;
   KI-023/KI-027 sources: EV/02-phase02-performance-fix1-2/COMMANDS.md; 4.221: EV/02-phase02-performance-fix1-1/COMMANDS.md:2491.
4. Append "## 11. Coverage index" + markers to SD2/consistency_check.md (also fix row 82 to tables3.md lines 638-646 and row 86
   quotation; add rows 92+ for the statements the reviewer listed, covered by the index), then run:
   `tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix2-1/claim_coverage.gd -- --mode=skeleton
   --diff=res://development/autonomy/evidence/02-status-docs-fix2-1/docs_diff_u0.txt --sources=res://.../sources_RM_RD.txt,res://.../sources_ST1.txt,...
   --out=res://development/autonomy/evidence/02-status-docs/consistency_check.md`, then --mode=verify (must print COVERAGE_OK,
   exit 0; fix BAD_REF = guessed file names, TOKEN_GAP, INDIRECT), then --mode=control (--check=... --out=res://FX/check_minus_row.md)
   and verify on it (must exit 1). Save outputs to FX/verify_*.txt and add sections 8-10 to FX/COMMANDS.md (coverage runs,
   `git status --short`, `git diff --stat`). Then rerun `tools/dev/import` and `tools/dev/run_tests` once more at the very end.
5. Unverified guesses in the sources to check by the tool/BAD_REF: review record names REV-02-*-N.json, preset/budget file
   names, tests/harness/runner.gd, scripts/racers/racer_effects.gd; content claim "12 and 18 m/s, 5 s" in ST:114
   (check tests/flow/skill_guards.gd or the fuzz suite); fix any wrong source text.

## Next action
Write FX/sources_ST2.txt, then sources_GD.txt, sources_KI.txt; append section 11 to consistency_check.md; run skeleton and verify.
