# 03-route-runs: commands and outputs

All commands run from the repository root through the `tools/dev` wrappers (worker contract rule 9).

## 1. Baseline before this task's code (session 2, HEAD 9b78c36)

`tools/dev/import` exit 0: the project imported with no error (first scan, editor layout ready).

`tools/dev/run_tests` exit 0, the last two lines:

```
TESTS_DURATION run_msec=57830 since_engine_start_msec=58058
TESTS_SUMMARY suites=145 tests=1045 failed=0
```

Room in the default run before this task: 60000 - 57830 = 2170 ms.
