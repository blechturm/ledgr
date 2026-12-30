# Codex task: witnesses, isolated removal controls and re-measurement for review round 1

Role: task brief for one Codex run in this checkout
(`fix/ws132-member-digest`). You write tests, one-off controls and a
measurement record. **You do not change anything under `R/`, `src/`, `man/`
or `inst/`.** The product fixes are already committed
(`aed76acd`, `9c7558b5`, `37665a94`, `4d50236c`).

Read first, whole: [implementation_review.md](implementation_review.md)
(the review this round answers), [handoff.md](handoff.md), and the existing
case in `tests/testthat/test-persistence-fold-evidence.R` named "each
decision header stores the digest of the handed member list and every
reconstruction is compared with it". `tests/README.md` binds how tests are
written: rule-named, extend a suitable topic case, a comment naming the
defect and ticket beside a regression test, never weaken an expectation.

## Part 1: suite witnesses, each shown failing before and passing after

Extend the existing case (or add one rule-named case beside it in the same
file if the first grows unreadable). For each witness below, show in your
report that it fails on the code before its fix and passes now. "Before"
is the commit named with each; use a scratch copy of that commit's `R/`
files loaded with `pkgload::load_all()` in a separate process, or
`testthat::with_mocked_bindings()` on the one function the fix changed,
whichever is simpler. Do not edit the worktree's `R/` files to do it.

| # | Finding | Witness | Before |
| --- | --- | --- | --- |
| a | 4 | Under supported settings, a caller macro `sha256(x)` on the connection (as in `test-snapshot-identity-and-verification.R`, with `shadow_r5_operators()`-style operator macros too) does not change the result: validation passes and a read returns the reference record | `1c3181a4` |
| b | 4 | The decoder under `default_collation = 'noaccent'` with an instrument whose ID is the single character U+0301: the record equals the reference; that instrument's decisions are instrument decisions, not residuals | `1c3181a4` |
| c | 3 | A fixed-universe run whose decoder dictionary order is reversed for two instruments (fault the dictionary's ordinal in the statement text through a mocked `ledgr_diagnostic_axis_cte`) refuses with the decision-axis error; before, it returned two holds in the wrong order | `1c3181a4` |
| d | 3 | A held nonmember's sealed bar deleted after a full validation: every read that would generate its hold refuses at that pulse; a held nonmember with a stored decision and no bar still reads | `aed76acd` |
| e | 5 | A point read of a cell whose decision is stored returns the stored row and generates no hold relation for it. Witness it on the result and, in the controls of part 2, on the statement (the guard relation `point` closes the hold branch) | `aed76acd` |
| f | 1 | The declared-session view with a faulted projection while `view$members` is intact: two axis entries reversed; a member flag cleared; a held nonmember dropped from the axis. Each refuses. Fault through a mocked provider `decision_view`, with the SQL side held correct | `9c7558b5` |
| g | 2 | Between the decode and the header lookup of an explanation and of the availability result: a header deleted refuses; a digest changed refuses; the sealed membership facts changed refuse; a pulse that truly has no header (a scheduled skip) still passes. Reach the gap deterministically: mock `ledgr_availability_headers` or `ledgr_backtest_diagnostics_filtered` so the change is made on a second connection after the decode returns | `9c7558b5` |
| h | 7 | A run through a sink without headers digests nothing (exists already); add: a deciding pulse with no context cell stores no header and computes no digest | `37665a94` |

Values in expectations come from the fixture by hand or from the pinned
vectors, not from the function under test.

## Part 2: removal controls that isolate each read

`removal_check.R` stays as it is. Add `removal_check_public.R` beside it,
one-off, with its record per DuckDB version
(`removal_check_public_<version>.csv`):

- Every arm uses **public** calls (`ledgr_results()`, `ledgr_run_explain()`,
  `ledgr_state_reconstruct()`), on a run handle, with the whole-trace
  validation **already satisfied**: validate once, then apply the fault in a
  way the cached proof does not see, or remove the validator's comparison
  for the arm, and say which.
- Pairs, each "check present: refuses" and "only that check removed: the
  wrong result is returned":
  - a point read of a **stored** decision;
  - a history read whose filters select **no row**;
  - an R-only fault with the SQL side held correct, on a declared-session
    run and on a bar-native run (both clocks);
  - recovery of a retained **INCOMPLETE** run with a corrupt digest: refused
    before replay, with every persistent table compared before and after;
    and with the check removed, what happens.
- Then a short table in your report: for each approved witness class (live,
  reopened, copied store, interval membership, lifecycle: stopped prefix,
  rollback, attempt replacement, interrupted publication), the test or
  control that establishes it, by file and line, or "not established".
  Do not claim one that is not there; add the missing ones to part 1 if
  they are small, else list them.

## Part 3: re-measure the point parts

The hold-generation guard changed the point read's statement. Re-measure
with the existing probe and correct the record.

1. Build this checkout's committed state into a library. From the checkout
   root, in a fresh folder under `E:/ledgr-tmp/ws132/`:
   `R CMD build --no-build-vignettes --no-manual <checkout>` then
   `R CMD INSTALL --library=<new library folder> <tarball>`, and write the
   commit hash into `<library>/SOURCE_COMMIT.txt`. Use
   `"C:/Program Files/R/R-4.6.1/bin/x64/R.exe"`. The library goes next to
   the others in the folder `ws3-ws9-env`, a sibling of this checkout, named
   `lib-<first eight characters of the commit>`.
2. Run, once each:
   `Rscript dev/audit/ws132/read_probe.R <library> <registry csv> E:/ledgr-tmp/ws132/cost-look --protocol=dev/bench/timing/protocols/cut43-diagnostic-records-1 --point-parts`
   The registry row is private and is given to you on the command line by
   the person who starts you; if you were not given it, skip step 2 and say
   so. Never write that path into a file.
3. Record the parts table (medians, as printed) in
   `point_parts_round1.csv` and in your report. No timing claim beyond
   "preparation, shared machine".

## Rules

- Serial: one R process at a time. Disposable stores in the R temporary
  directory; set `TMPDIR`, `TMP`, `TEMP` to a folder under
  `E:/ledgr-tmp/ws132/` inside scripts.
- One command per call, no pipes, no environment prefixes.
- Debug on for tests (`LEDGR_INTERNAL_DEBUG=1` set inside the script before
  loading); run the whole `test-persistence-fold-evidence.R` file at the end
  with debug on and with debug off, on DuckDB 2.0.1, and with debug on under
  DuckDB 2.0.0 (the library `lib-duckdb-2.0.0` in the sibling folder
  `ws3-ws9-env`, passed on the command line).
- If `load_all` rewrites `R/cpp11.R`, `src/cpp11.cpp` or `DESCRIPTION`,
  restore them with `git checkout -- <file>`.
- If a witness cannot be made to fail before its fix, the fix or the
  witness is wrong: stop and report it. Do not weaken the witness.
- If a product defect shows up, report it with a reproduction. Do not patch
  `R/`.
- No path that names a user in any file you write; search for `Users/`
  before you finish. Do not commit, push or change git configuration.
- Report to `dev/audit/ws132/codex_report_round1.md`: per witness, the
  failing output before and the passing run after; the control tables; the
  parts table; anything you could not do.
