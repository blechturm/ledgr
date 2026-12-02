# N6 response to review R3, round 1

Findings addressed to N6 (R3-1 and R3-3's LCL-0474 clause are N4's):

- R3-2: fixed. `test-strategy-reproducibility.R`: the TTR case is its own fast
  block LTB-1937 (LCL-1937) behind `skip_if_not_installed("TTR")`; LTB-1929
  (LCL-1929, qualified calls) has no skip. LCL-1937's execution obligation in
  isolated-CRAN mode needs a disposition (below).
- R3-3 (LCL-0065): fixed. The signal side is detected by LTB-1917
  (`ledgr_signal_return()` returns c(0.02, NA) named in universe order);
  LCL-1917's scope names the aligned order; the ledger end is
  `LCL-0065:absorbed>LCL-0520+LCL-1917` with both assertions named.
- R3-4: fixed. LTB-1919 (wrapper mapping) is fast again (LCL-1919 fast); the
  merged durable run is its own review block LTB-1939 (LCL-1939), per
  integrator decision 4.
- R3-5 (N6 files): fixed. Every refusal of the negative blocks LTB-1901, 1905,
  1909, 1915, 1918, 1920, 1921, 1927 and 1933 is now
  `ledgr_test_expect_refusal()` against the pin's record: case files
  `dev/test_cut/pin_refusals/availability-facts.R` and `strategy-surface.R`,
  digests, selections `tools/pin-reference/availability-facts.R` and
  `strategy-surface.R`, fixtures `tests/testthat/fixtures/availability-facts/`
  and `strategy-surface/` with PROVENANCE. 28 cases; all equal the current
  product; none newer than the pin. LTB-1922 and LTB-1923 already asserted
  their literal messages and keep them.
- R3-6 (N6 headers): fixed. Pointers now name test-snapshot-identity.R
  (LTB-0249), test-snapshot-point-in-time-facts.R (LTB-0354, LTB-0234),
  test-persistence-current-format.R (LTB-0262) and
  test-execution-event-staging.R (LTB-1827); every referenced file exists.
- R3-7: stopped, needs the maintainer. `ledgr_strategy_preflight()` loads the
  `tools` namespace on its first call in a process
  (`utils::installed.packages(fields = "Priority")`), so LTB-1928's
  namespace-unchanged assertion fails when test-strategy-reproducibility.R
  runs alone in a fresh process (the base block test-demo-strategies.R:1 does
  the same). The oracle is kept unchanged; a product correction or a scoped
  claim decision is the maintainer's.

Brief decisions applied to N6 files:

- Decision 4: LTB-0233's run-free assertions left the heavy LTB-1913 for the
  fast LTB-1935 (LCL-1935); LTB-0029's activation check left it for the fast
  LTB-1936 (LCL-1936); the force-override formals check left the heavy
  LTB-1933 for the fast LTB-1938 (LCL-1938). LTB-1913 keeps only the run
  assertions.
- Decision 5: LCL-0096 and LCL-0426 are recorded as narrowed (table below);
  absorbed ends now name the integrated claims (LCL-0092 > LCL-1172,
  LCL-0521 > LCL-1183, LCL-0148 > LCL-0247, LCL-0023 > LCL-1936,
  LCL-0231 > LCL-1913 + LCL-1935).
- Decision 6: test-strategy-provenance.R:218's step ("one small snapshot per
  refusal") stopped: it was for merges that did not reach the block.
- Decision 8: every review or heavy marker has its own reason.

Verification: every changed file passes with debug off and on
(`l98-out/N6/r1_d0.txt`, `r1_d1.txt`; the fact-inspection file from a mirror
without DESCRIPTION, as before). Fault preview rerun for the activation,
supported-surface and provenance files; all 20 faults detected
(`preview/N6.csv`). Claims index regenerates clean. Fast blocks 5.53 s (d0)
and 5.20 s (d1) against the 3.5 s budget, on a host still loaded by other
bundles; decision 4 added about 1.2 s.

## For the integrator

- test-availability-context.R calls `env$ws5_run_semantic_ports()` from
  `dev/bench/v0_2_3_ws5/semantic_ports.R`. Decision 8 bans workstream and
  version words in identifiers; the name and path belong to that dev record,
  which N6 does not own. Renaming the record (or accepting it as a record
  path) is yours.
- LCL-1937 (unqualified package call attached on workers) has one detector
  that skips without TTR, so isolated-CRAN claim acceptance fails for it as
  R3-2 says. A disposition is needed: a skip-tolerant obligation for a
  Suggests package, or moving LCL-1937 to review.
- R3-7's product finding (above) needs the maintainer.
- test-availability-facts.R still declares only N1's anchor
  (contract-snapshot-point-in-time-facts); placing it is yours.

## Narrowing table

| Claim | Clause lost | Old block > surviving block |
| --- | --- | --- |
| LCL-0096 | an explicit warning or allowance policy for short selections (not asserted at base either) | LTB-0096 > LTB-0529 |
| LCL-0426 | the shown strategy does not catch optimizer errors and explicitly stops on invalid weights (source-text checks dropped by the disposition) | LTB-0436 > LTB-0435 |
