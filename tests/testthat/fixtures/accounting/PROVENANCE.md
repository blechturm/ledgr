# Accounting boundary reference values

Frozen FIFO outcomes from the old engine at `7f65733f`, selected by
`dev/pin_reference/pin-reference/accounting.R` through `pin_fifo()` only. The source is
`fifo_pin_live.rds`, SHA-256
`0ed2253bd3d9209fbcc8a180ab475d257597b991bb8e21fff9f87a5c0bcccf4b`,
verified against the digest recorded in `ldg3292/README_o34.md`.

```sh
Rscript --vanilla dev/pin_reference/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --topic=accounting --out=<temporary directory>
```

`simple-boundaries.csv` selects `$simple` cases close_exact_long,
close_exact_short, close_through, close_one_ulp_over and two_live_lots from
`fifo_simple_cases.R`, as `fifo_pin_capture.R` recorded them. Each row has
the complete initial book, six fill arguments and complete resulting book
and applied columns. Initial books are frozen input data, not synthesized
with the kernel being tested. No fixture or durable run is introduced.

Lossless base-R text uses `deparse` with `digits17`, `keepInteger`, `keepNA`
and `showAttributes`; reading it restores exact typed objects, and the test
uses `identical()`. No tolerance or selected-output transformation applies:
`ldg3292/o3/fifo_simple_cases_debug0.csv` and `fifo_simple_cases_debug1.csv` record the
cases identical to the pin. The test also serializes each input before the
call to detect alias mutation independently.
