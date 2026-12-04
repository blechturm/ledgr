# ledgr_utc() reference values

`ledgr-utc-oracle.csv` holds the frozen per-element results of `ledgr_utc()`'s
character parser before its vectorised rewrite (Cut 25, committed in
`fc66c0f8`). It moved here unchanged from `tests/testthat/fixtures/` of the
archived suite; no value was regenerated.

It was written on the base commit `ca635540` (release/v0.2.3, R/ equal to
`2dee0f98`), R 4.6.1 on Windows, one element at a time and checked against
one whole-vector call, by:

```sh
Rscript dev/bench/v0_2_3_cut25_chores/utc_probe.R --source=<tree at ca635540> --out=<temporary directory> --write-fixture=<temporary directory>/ledgr-utc-oracle.csv
```

Rows: 532. `set = valid500` holds 500 accepted strings over the four
accepted forms (date, `T` with and without `Z`, space-separated) with their
UTC seconds; `set = edge` holds 11 accepted edge values (years 0000 and 9999,
leap days, the epoch) and 21 refused values, each with the refusal's class
and literal message. Columns: `input` (text), `seconds` (number, `NA` for a
refusal), `class`, `message` (empty for an accepted value), `set`.

No transformation or accepted difference applies. The measurement and its
reading are in `dev/bench/v0_2_3_cut25_chores/README.md`.
