Verdict: **CHANGES_REQUIRED**.

Type 1 re-review 1 of WS54 / LDG-3302, reviewing `1b55ef3a..f5ea3acd` at HEAD `f5ea3acd5e4db96d7174542373368ddcfdb7c9cb`. The accepted direction and frozen references remain suitable inputs. No design issue requires NEEDS_TYPE_2. The fixes substantially repair the original experiments, but two wrong answers still pass, and the corrected pilot lacks the required hosted platform evidence.

The checkout and supplied installed package were unchanged. Only this report was written persistently. Probes used process-local bindings and temporary scripts/databases; no packages were installed, archived tests executed, or remote state changed.

Fresh installed-package runs on Windows / R 4.6.1 passed all 27 tests / 202 expectations in each debug mode, with no test failures, errors, warnings or skips. Elapsed time was 14.86 s in each mode. The unmodified debug-comparison script exited 0: 3 workloads / 14 outputs identical. R emitted inherited `C.UTF-8` startup-locale warnings before testing; these were not test warnings. Reproduction from the checkout, in separate R processes for `mode = "0"` and `"1"`:

```r
Sys.setenv(LEDGR_INTERNAL_DEBUG = mode) # before loading ledgr
.libPaths(c("C:/Users/maxth/AppData/Local/Temp/claude/a337d437c6e22de3/78383ced-ac83-4579-b480-65f39660106d/scratchpad/lib54", .libPaths()))
library(ledgr)
system.time(testthat::test_dir("tests/testthat", package = "ledgr",
  load_package = "installed", reporter = "summary"))
```

1. **The locale test accepts two failed hashing processes as equal hashes.**

   `tests/testthat/test-json-durable-bytes.R:61-67,88`. Binding: `contract-json-durable-bytes`; plain-suite synthesis Sections 2 and 6. This is a new hole in the fix for round-1 finding 1.

   The helper ignores the child's exit status and requires only its JSON field. If hashing fails after JSON was printed, it returns `hash = NA_character_`. Two failed children therefore satisfy `expect_identical(other$hash, c_locale$hash)`.

   Counterexample on the supplied installed build: a process-local wrapper around `base::system2()` inserted this code after the generated child's `library(ledgr, ...)` line, leaving the generated workload and assertions unchanged:

   ```r
   ns <- asNamespace("ledgr")
   unlockBinding("config_hash", ns)
   assign("config_hash", function(...) stop("child hash failed"), ns)
   lockBinding("config_hash", ns)
   ```

   Both children exited 1. The exact locale block nevertheless reported **“Test passed with 5 successes”**, with two `system2()` warnings. This is not a failed hash assertion. `test_check()` delegates to `test_dir()` whose default is `stop_on_warning = FALSE`; the suite entry does not override it.

   Fix: fail on a nonzero process status, and require exactly one valid ORDER, JSON and nonmissing SHA-256 HASH field whenever the locale was available. An unavailable locale may still return NULL after its successful early exit. Do not equate missing hashes. Re-run the failing-child counterexample and the genuine locale-order fault, requiring test failure for each.

   The successful-path fix itself works: fresh C and en_US children produced the contracted named-list/named-vector literal and the same hash, `c432e5126e96be48c297c9eb9eea1e3876f48f25bd9aa6d632847463da4caddd`. Their ordinary key orders differed (`B_key,_key,a_key` versus `_key,a_key,B_key`). Replacing the encoder's radix ordering with locale ordering in those temporary children changed en_US JSON and the hash, so the former cache loophole is closed.

2. **The restart rewrite removes useful economic assertions while restoring P&L.**

   `tests/testthat/test-fold-accounting.R:353-369`; compare deleted assertions at `1b55ef3a:316-319`. Binding: `contract-execution-fold-carrier`, `contract-persistence-fold-evidence`; synthesis Section 5's keep-useful rule. This is a regression introduced by the fixes for round-1 findings 2 and 3.

   The former restart test checked final cash 16000 and positions value 0. Those checks disappeared. The new stored-P&L and reconstruction assertions do not establish the public equity values.

   Counterexample at the DBI boundary: after the test observed its FAILED attempt, a process-local `dbAppendTable()` wrapper added 100 to `cash` and `equity` in subsequent `equity_curve` writes, leaving quantities and P&L unchanged. All **15 accounting tests / 119 expectations passed**; eight written rows were altered, including reconstruction writes. A focused execution of the unchanged restart block printed final stored/public-projection cash **16100**, positions value **0**, equity **16100**, and passed all ten assertions. The independent economic answer is 10000 + 100 x 60 = **16000**.

   Fix: restore the two public-equity assertions, with exact comparisons, before reconstruction:

   ```r
   last <- nrow(run$equity)
   expect_equal(run$equity$cash[[last]], 16000, tolerance = 0)
   expect_equal(run$equity$positions_value[[last]], 0, tolerance = 0)
   ```

   Also restore the archived LTB-0023 reconstruction check for final `unrealized_pnl == 0`, which is still missing at line 369. Round-1 finding 3 requested the useful reconstruction checks, not just realized P&L and quantity. These observations need no new helper or observer.

   The FILL-only mock is sound: it permits the opening append, fails at the first fill-bearing append, restores DBI before rerunning, and asserts both reach and FAILED status. My probe found exactly one retained opening posting before the rerun. Add that explicit pre-rerun count assertion at line 346 as requested in round 1, so the replacement-of-existing-opening premise is checked by the test itself. The current final count correctly checks one replacement opening.

3. **Round-1 finding 5 remains open for the corrected pilot.**

   `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:11048,11080-11082`. Binding: LDG-3302's platform/debug evidence acceptance; synthesis Sections 4 and 6.

   [Full-tier run 47126846343](https://github.com/blechturm/ledgr/actions/runs/47126846343) is genuinely green at **1b55ef3a**: Linux release, Windows release, Linux R 4.6.0 and minimal dependencies. The three ordinary check jobs logged `DEBUG_COMPARISON_IDENTICAL` with 3 workloads / 14 outputs. Linux and Windows logged C order `A B _z a b` and en_US order `_z a A b B`. This verifies the newly supplied historical claim, but that run predates every reviewed fix, including the child-process locale test and direct store reads.

   At **2026-12-03 15:22:32 UTC**, `gh run list --repo blechturm/ledgr --commit f5ea3acd5e4db96d7174542373368ddcfdb7c9cb` returned only [push run 47136240904](https://github.com/blechturm/ledgr/actions/runs/47136240904), still in progress. Its matrix was the **quick tier**, with Linux release and minimal dependencies; it had no Windows or R-floor job. No full-tier run for this commit was visible. A future dispatch cannot yet count as evidence.

   Fix: obtain and record a completed full-tier run containing the corrected files, with the exact source SHA, Linux/Windows check outcomes, differing-locale observation and debug-comparison results, before the maintainer's continue decision. Recheck after the remaining test fixes. The existing CI mechanism needs no redesign.

Original-finding disposition: **1** has its cache/list/vector/hash coverage repaired but the child-failure hole above remains; **2** reaches the correct failure boundary, with the retained-opening assertion still absent; **3** restores stored 995/0 and 1000/0 and most reconstruction observations, with the omissions above; **4** is resolved; **5** remains open; **6–8** are resolved. The mining-order note honestly discloses that the lists were committed after the first tests; it does not independently prove their earlier preparation.

The other requested regression checks found no new failure. The inclusive cutoff compares full rows before the boundary and all boundary columns except `price` and `detail_json`, with a nonempty-boundary check. It now includes targets, risk results, holdings, reasons and associations at the cutoff. The two config connections and the new query/reconstruction connections acquire immediate exit cleanup. An open snapshot object does not necessarily hold a live database connection: the production public-call holders close connections they acquired. The actual tests' direct reads and reconstruction worked on Windows without a lock/configuration error. The installed/source discriminator and R path quoting are reasonable on inspection; the source `load_all` arm was not independently executed because its child invokes default compilation, which can write into this read-only checkout. Corrected Linux/Windows R CMD check execution is still required by finding 3; no platform success is inferred from inspection.

I independently repeated the zero-stored-realized-P&L probe. It now fails precisely the fee and restart assertions at lines 300 and 360, with actual 0 versus 995 and 1000. The evidence about that correction is true. The revised exact arithmetic assertions genuinely catch the `fill_price_ulp` mutation in the next-open case; this explains the updated fault tally. All 29 fault CSV/metadata pairs agree with the summary: 28 product runs detected, 26 with an assertion and two with the stated registered signals, plus the labelled control. Each has 27 blocks, installed/reached mutations, and no file-level setup reach; all three clean records pass. I audited these records rather than replaying the full campaign. The current 787 test/helper lines and 109 debug-script lines are accurate. There is no new framework, reference engine, general observer, or product-code change in the reviewed diff.

Checked:

- All eight original findings against the diff, contracts, synthesis Section 2, ticket evidence and relevant archived assertions.
- Both installed-package debug suites, debug parity, locale bytes/hash and failing-child probes, retained opening, zeroed P&L and wrong restart cash.
- Resource cleanup, cutoff columns, child-loader paths, refreshed fault records/counts and exact-commit hosted CI evidence.
