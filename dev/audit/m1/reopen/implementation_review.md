# Verified reopening and retry · accepted implementation proposal

The maintainer accepted the independent review and proposal at fd917df5
with the clarifications below on 2026-12-27. This supplement takes precedence
over draft status in [implementation.md](implementation.md). Both
workstreams remain unnumbered. Recheck and register only after coordinated
Cut 58 integration. No production changes here.

## Independent review

Agent-drafted brief accepted with response. Type 1, does the proposal cover
the accepted direction with the right inputs? Type 2, are scope, sequence
and review points sound?

Independent retry_cut_review on fd917df5. Type 1 PASS for Sections 1, 2
and 4 with Section 3 separate. Type 2 PASS for protecting admission first
at R/walk-forward.R:745-770,306-311 and then sharing R/derived-state.R:50-68
at R/run-store.R:1189-1217. On installed d22beb29, Windows R 4.6.1,
debug off, disposable retry.R --inject and probe.R reproduced alternate-ID
loss of all nine test scores on DONE and PARTIAL and injected DONE loss.
Both P1 copies on bars failed. Declared copies, reconstruction and recovery
worked. No new design question.

## Staged witnesses for registration

Run from the root with an installed candidate and new temporary stores.
Keep the original reader witness at 6512a01c. Recheck the admitted
selection, test ID, grid, completion and scores on **both** successful
terminal states. Inspect all five stored publication tables on refusal.

1. For admission use `Rscript --vanilla dev/audit/m1/reopen/retry.R --inject --require-admission`.
   A same-source bar PARTIAL may still raise the known terminal error
   at this point, but it must preserve the entire publication. A successful
   retry must preserve the research evidence. Require alternate-ID and
   injected refusals to escape intact. Check a valid declared PARTIAL
   separately. Do not require the temporary calendar defect in a lasting test.
2. Run `Rscript --vanilla dev/audit/m1/reopen/later.R --require-preservation`.
   On d22beb29 an interrupted first fold resumed to 36 scores with the
   original first test ID. Last-append failure preserved all five tables.
   Refusal to open the second test instead produced FAILED with 9 of 18
   test scores. Only the grid remained identical. The red assertion detects
   replacement. At implementation also prove release of prior test handles
   and propagate lookup errors. Keep the existing fresh-failure controls.
3. At calendar close run retry.R --inject --require-preservation, later.R
   --require-preservation and probe.R --require-reopen. Require same-source
   PARTIAL success here. Compare against prepared calendars and the copied,
   split and continuation controls specified by the RFC. Verify both
   workstreams on the integrated inspection build.
