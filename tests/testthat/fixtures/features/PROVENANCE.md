# Feature and indicator refusals

Refusals recorded on the pin at `7f65733f` (the installed old engine) by
`dev/test_cut/pin_refusals/capture.R` from the cases in
`dev/test_cut/pin_refusals/features.R`, and extracted without loading ledgr.
Regenerate:

```sh
Rscript --vanilla dev/test_cut/pin_refusals/capture.R --pin-lib=<pin-lib-7f65733f> --repo=<worktree> --topic=features --out=<pin-outcomes-7f65733f-refusals>
Rscript --vanilla dev/pin_reference/extract-pin-reference.R --refusals=<pin-outcomes-7f65733f-refusals> --topic=features --out=<temporary directory>
```

Selection: `dev/pin_reference/pin-reference/features.R`.

| File | Source record | Selection |
| --- | --- | --- |
| refusals.csv | `features.rds` of the pin's refusal record | Every case: its `id`, the condition's class chain joined by `/` and its message, as `ledgr_test_condition()` makes them. |

Each case makes the call the context and feature-map test files make, on the
same input. Four cases the pin accepted are recorded as class `none`
(`leaking_final_close`, `lookahead_demeaned_direct`, `lookahead_running_max`,
`pair_late_mismatch`): those refusals are newer than the pin, and their
blocks assert the class and the refusal's fields only.
