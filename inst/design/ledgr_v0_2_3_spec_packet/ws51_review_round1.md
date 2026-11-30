Verdict: CHANGES_REQUIRED

Mode: Type 1 review of LDG-3296, Cut 29, workstream 51, round 1.
Commit reviewed: `2d53e44b00a30b1d6e8078695b5f137168769762`.

1. **The reference cache can substitute an earlier execution for a changed scenario.**

   Place: `tests/testthat/helper-shared-fixtures.R:163-167`, especially
   `if (is.null(state$frames[[name]]))` and `state$frames[[name]]`.
   The name is the entire cache key. Neither the scenario definition nor
   the fixture inputs, fault context or debug mode participate. On the
   installed build, I cached `costed_run`, changed its declared seed from
   11 to 12, and requested it again: the helper returned the identical
   cached frames without executing. Changing the experiment or bars has
   the same unchecked cache path. The master cache at lines 84-85 also
   ignores a changed fixture definition.

   This misses decision 6's explicit requirement in
   `tickets.yml:5406-5408`: "changed inputs, strategy/configuration, fault
   or debug mode execute afresh." It can conceal a changed implementation
   under an already cached clean result.

   Correction: permit reuse only for the unchanged named scenario and its
   unchanged execution context. Invalidate or bypass cached frames at
   input/configuration, fault and debug transitions, and rebuild the
   master when its input definition changes. Demonstrate that those
   transitions actually execute on new copies. Correct the helper's
   "only that identical scenario" claim at lines 161-162 accordingly.

2. **The lookahead checker omits the earlier decisions required by decision 5.**

   Place: `tests/testthat/helper-shared-fixtures.R:137-140` materializes
   only fills, ledger and equity; lines 248-251 compare only
   `c("fills", "ledger", "equity")`. `tests/claims.yml:5068-5071` and
   `tests/testthat/test-fold-accounting.R:117-119` carry this narrower claim.

   Decision 5 (`tickets.yml:5375-5378`) requires "perturbing later bars
   changes no earlier decision." The existing O7 implementation explicitly
   includes decisions (`dev/lean_core/parity/o7_lookahead.R`,
   `decided_by()` and `scenario_run()`), excluding their later execution
   fields. I supplied a scenario whose strategy chooses an A target of
   1,000 or 2,000 according to whether its own snapshot's minimum close is
   below 8. Halving the later bars changes that target before the cutoff;
   a 25% risk cap makes the resulting fills identical. The current checker
   returned `character()`, although the decision used future information.

   Correction: materialize the decision evidence as plain frames before
   closing the handles, compare decisions made through the cutoff with
   the appropriate execution-field exclusions, and extend the one-off
   validation to detect this masked-decision case. Update LCL-0556, its
   block and the generated index to express the accepted decision scope.

3. **The position invariant checks only the final aggregate.**

   Place: `tests/testthat/helper-shared-fixtures.R:226-229` uses
   `tapply(ev$position_delta, ev$instrument_id, sum)` and compares it with
   the final sum of signed legs. It never compares the running ledger
   position with the running lot position after each event.

   On the installed build's clean reference frames, I added 1 to the
   first A ledger position delta and subtracted 1 from the next A delta.
   The checker returned `character()`: the intermediate position was
   wrong, but the errors cancelled. This does not establish "positions
   equal their lots" (decision 5; LCL-0555). O7's stated invariant and
   `check_run()` in `dev/lean_core/parity/o7_invariants.R:64-85` compare
   the positions after each event.

   Correction: compare the cumulative ledger position with the
   lot-derived position at every event boundary per instrument, retaining
   close-before-open handling for split fills. Add a one-off validation
   that isolated or cancelling intermediate position errors are refused.

4. **The required execution evidence is absent from the reviewed commit.**

   Place: `dev/test_cut/evidence/ldg3296/README.md:126-127` says
   "The real profile runner, the isolated CRAN mode and the full suite
   with debug off and on: `verify/` (see \"Verification\" below)."
   There is no committed `verify/` directory and no Verification section.
   The committed directory contains only the README, three demonstration
   logs and `faults_preview.csv`. That preview uses the fault harness;
   the synthetic control-plane demonstration runs its probe blocks.
   Neither proves execution of the first accounting file through the real
   profile runner or isolated CRAN mode.

   Correction: supply the actual records for the first converted file
   through the real profile runner and existing isolated CRAN mode, plus
   the full suite with debug off and on, as required by LDG-3296's
   acceptance list (`tickets.yml:10664-10669`). Record the tested revision,
   installed build, selection and outcomes; fix the README links and
   completion statements. This review's targeted accounting-file runs
   cannot establish those broader acceptance criteria.

5. **The conservation controls can pass with their named checks removed.**

   Place: `dev/test_cut/checker_validation.R:15-18` accepts any nonempty
   violation list: `length(broken) > 0L`. Lines 27-29 use that same predicate
   for all three corruptions. The committed log shows that `cash_delta +
   0.01` trips both fee reconciliation and cash conservation, and the lot
   quantity corruption trips both fee reconciliation and positions.
   Removing the cash-conservation check still leaves the former control
   green; removing the position checks still leaves the latter green.

   Consequently the "shared checkers, validated once" statement in
   `dev/test_cut/evidence/ldg3296/README.md:116-120` overstates the proof
   of the individual conservation checks.

   Correction: require each control's expected rule identifiers, rather
   than just some violation, and demonstrate that removing each named
   check makes its validation fail. Keep this in the one-off checker
   validation, as the accepted direction requires.

6. **A failed permission change still publishes a writable master.**

   Place: `tests/testthat/helper-shared-fixtures.R:94-95` executes
   `Sys.chmod(master, "0444")` and then unconditionally caches the master.
   Its return value is ignored. In an isolated helper environment, making
   that permission operation return `FALSE` published a master for which
   `file.access(master, 2L) == 0L` was `TRUE`.

   This only appears to meet decision 6(a) and its following paragraph:
   the master must be write-protected, not merely subjected to an
   attempted permission change.

   Correction: check the protection operation before publishing the cache
   entry, refuse on failure, and clean up the unpublished master with
   permissions restored as needed. Demonstrate that protection failure
   cannot hand out a master or a fixture copy.

7. **Extraction writes outputs before completing the promised digest checks.**

   Place: `tools/extract-pin-reference.R:54` writes
   `cost-resolution.csv` before reading/verifying the gate record at line
   58; line 71 writes gate projections before the FIFO digest check at
   lines 79-80. This contradicts the script's opening "a mismatch writes
   nothing" and
   `tests/testthat/fixtures/fold-accounting/PROVENANCE.md:12-13`:
   "Before writing anything, it checks every source file and every
   selected record against its committed digest."

   A missing or mismatched later source therefore leaves earlier fixture
   files written or replaced, despite the advertised refusal.

   Correction: read and validate all selected sources and records, and
   prepare all six projections, before writing any destination file.
   Demonstrate that a later-source verification failure leaves the output
   directory unchanged; keep PROVENANCE.md consistent with that behavior.
