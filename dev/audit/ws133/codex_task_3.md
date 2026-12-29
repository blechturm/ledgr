# Codex task 3: replace the insertion-order witness (close review finding 1)

Role: task brief for one Codex run in this checkout
(`fix/ws133-shared-settings`). Evidence only. Do not edit anything under
`R/`, `src/`, `tests/`, `man/`, `inst/` or `NEWS.md`.

## Why

The independent close review ([close_review.md](close_review.md), finding 1)
found that `dev/audit/ws133/insertion_order.R` cannot fail for the reads it
is about: instrument A's three bars are inserted first and sit in one row
group, and the consumers run with `universe = "A"`, so a parallel scan
cannot reorder what they read. The record also holds DuckDB 2.0.1 rows
only. Read the finding before you start; its patch text is the
specification.

## What to change

1. In `insertion_order.R`, spread A's bars over row groups: insert one A
   bar, half the filler, one A bar, the other half, the last A bar. Keep the
   filler total and every setting (`memory_limit`, `threads = 2`,
   `preserve_insertion_order = false`) as they are.
2. Make the sensitivity control the consumer-shaped scan: A's rows only
   (`snapshot_id = 'large' AND instrument_id IN ('A')`), with no `ORDER BY`,
   repeated 50 times; record how many of the 50 came back out of insertion
   order and the number of row groups. The witness is only valid if that
   count is above zero; the script must stop with a clear message when it
   is zero.
3. Keep every consumer comparison the script already makes (cold run,
   recovered state, axis, root, the staged-worker substrate) under `true`
   and `false`, and keep the hand values in the output: cash 100, 89, 89 and
   equity 100, 100, 101.
4. Record both DuckDB versions. Write one CSV per version beside the script,
   `insertion_order_2.0.1.csv` and `insertion_order_2.0.0.csv`, with the
   same columns, and delete the old `insertion_order.csv` (use
   `git rm`-free deletion: just remove the file; I commit).
5. Update the insertion-order paragraph of `handoff.md` and the row in
   `inventory.md` that cites this witness, so they describe the new fixture,
   the control count and both versions. Plain sentences, no new section.

## How to run

One command per call, no pipes, no environment prefixes:

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/insertion_order.R . 2.0.1
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/insertion_order.R . 2.0.0 --duckdb-lib=<the DuckDB 2.0.0 library>
```

The DuckDB 2.0.0 library is the directory `lib-duckdb-2.0.0` inside the
folder `ws3-ws9-env`, a sibling of this checkout. Pass it on the command
line. **Never write that path, or any path that names a user, into a
committed file**; `runtime.R` takes it as an argument for that reason.

## Rules

- Serial only. One R process at a time. Temporary files go where
  `runtime.R` already puts them (`E:/ledgr-tmp/ws133`).
- Nothing under `R/`, `src/`, `tests/`, `man/`, `inst/`, `NEWS.md` changes.
  If `load_all` rewrites `R/cpp11.R`, `src/cpp11.cpp` or `DESCRIPTION`,
  restore them with `git checkout -- <file>`.
- Do not commit. Do not push. Do not touch the power plan.
- If the corrected witness shows a difference between `true` and `false` in
  any consumer result, stop and report it; do not adjust the fixture until
  it agrees.
- Write a short report to `dev/audit/ws133/codex_report_3.md`: what
  changed, the two commands as run, and the observed values per version
  (row groups, out-of-order count of 50, each consumer comparison).
