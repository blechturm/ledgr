# Codex task 4: amend the Cut 57 seal test for Cut 70's refusal

Role: task brief for one Codex run in this checkout
(`fix/ws133-shared-settings`). One test block changes. Nothing under `R/`,
`src/`, `man/`, `inst/` or `NEWS.md` changes.

## The maintainer's disposition (2026-12-29), verbatim

"Retain the public seal refusal under unsupported DuckDB settings. Amend the
existing Cut 57 test to expect the typed refusal and verify that the
snapshot remains unchanged. Preserve the independent hash-level
demonstration of immunity to caller settings, including the existing
macro-shadowing, canonical ordering, thread-setting and attached-source
verification coverage."

This disposition is what permits changing the test. Change nothing it does
not name.

## The test

`tests/testthat/test-snapshot-identity-and-verification.R`, the case
"borrowed and attached verification keep canonical order and the actual
thread setting". Its first block sets `default_order = 'DESC'`,
`default_null_order = 'NULLS_FIRST'` and `default_collation = 'NOCASE'` on a
caller's connection, shadows `sha256` with a macro and the operators with
`shadow_r5_operators()`, and expects `ledgr::ledgr_snapshot_seal(con, id)`
to return the baseline root. Since Cut 70 that call refuses with
`ledgr_duckdb_setting_unsupported`, so the test errors there and its second
block (the attached source) never runs.

## The change, in the first block only

Keep the setup lines as they are (threads, the second connection, the three
settings, the `sha256` macro, the operator shadows). Then, in this order:

1. **The refusal.** The public seal under the three settings refuses with
   class `ledgr_duckdb_setting_unsupported`.
2. **The snapshot is unchanged.** Read the snapshot's row before the call
   and after it and expect them identical: still unsealed, no stored root,
   the hash-rule marker untouched. Read every column of the row, so a
   `FAILED` mark or a written root would show.
3. **The hash does not follow the settings (Cut 57).** With the three
   settings, the macro and the operator shadows still in force, the hash
   entry itself returns the baseline root:
   `ledgr:::ledgr_snapshot_hash(con, candidate$snapshot_id)` equals
   `baseline$root`, and the existing `r5_reference_root(con, ...)`
   expectation stays.
4. **The public seal still gives the canonical root beside the macros and
   the thread setting.** Set the three for this connection with
   `SET SESSION` (the remedy the refusal names), leave the macro, the
   operator shadows and the instance-wide values as they are, and expect
   `ledgr::ledgr_snapshot_seal(con, candidate$snapshot_id)` to return
   `baseline$root`.
5. The two thread expectations stay, after the seal, on both connections.

The second block (from `run_path <- tempfile(...)`) is not edited. It must
run again and pass.

Beside the changed lines put a short comment naming Cut 70 LDG-3459 and the
maintainer's disposition of 2026-12-29, as `tests/README.md` asks for a
changed expectation. Keep the test's name.

## Show that the new assertions can fail

One-off, not part of the suite; put the script in
`dev/audit/ws133/seal_test_controls.R` and its output in your report:

- With Cut 70's refusal removed in the loaded namespace
  (`ledgr_store_settings_refuse` replaced by a function that returns
  invisibly), assertion 1 fails, and assertion 2 fails because the seal then
  writes.
- For assertion 3, show the hostile setup is in force: on that connection
  an unqualified `SELECT sha256('x')` returns the macro's value and an
  unordered-by-direction sort follows `DESC`. That is what the hash entry is
  immune to.
- Assertion 4: without the `SET SESSION` step the seal still refuses.

## Run

One command per call, no pipes, no environment prefixes:

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/topic.R . 2.0.1 snapshot-identity-and-verification
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/topic.R . 2.0.1 persistence-connections
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/topic.R . 2.0.0 snapshot-identity-and-verification --duckdb-lib=<the DuckDB 2.0.0 library>
```

The DuckDB 2.0.0 library is `lib-duckdb-2.0.0` inside the folder
`ws3-ws9-env`, a sibling of this checkout; pass it on the command line and
never write that path, or any path that names a user, into a file. Both
whole files must pass with no error and no failure.

## Rules

- Only the one test block, the controls script and your report
  `dev/audit/ws133/codex_report_4.md` are written.
- If `load_all` rewrites `R/cpp11.R`, `src/cpp11.cpp` or `DESCRIPTION`,
  restore them with `git checkout -- <file>`.
- If an assertion above cannot be written as described (for example the
  hash entry needs another argument), stop and report what you found; do not
  weaken it.
- Serial, one R process at a time. Do not commit, push or change git
  configuration.
- Report: the diff of the test in words, the three run results with counts,
  and the control outputs.
