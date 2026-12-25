# Native reuse · Review reconciliation

2026-12-22 · The maintainer accepted the [review](review.md) framing and
chose [fixed construction at admission](../../../inst/design/rfc/rfc_native_representation_v0_2_3_maintainer_decisions.md).
Keep the bounded pass, the original 40 exchange rows (36 scored), 90 pair
comparisons and negative control unchanged. The following observations
extend the record separately. PARAM-1 stays open.

Run `Rscript --vanilla` with the absolute path to [probe_review.R](probe_review.R)
and the [same library setup](../parameter_identity/prior_art.md#what-ran).
On Windows R 4.6.0 and 4.6.1 both processes exited 0 with the same observations.
Each used its own closed, copied research database on the same patch.
The script prints comparisons. Check the reported results, not just exit status.

1. **Delivery.** The [strategy](probe_review.R#L8-L15) signals its received
   parameters on every call, following the [package test](../../../tests/testthat/test-strategy-reproducibility.R#L389-L400).
   All five calls in each of four runs matched the original `x` with
   `identical(num.eq = FALSE, single.NA = FALSE)`. This covers the nested
   Date, UTC time, unused factor level, text, typed missing values, partial
   names, NULL and empty lists and vectors, including names present or absent.
   The original exchange trace still establishes admission only.
2. **Features and seeds.** Holding strategy inputs fixed, SMA `n = 2L` vs
   `3L` separated prototype fingerprints. The first ready calls were 2 and
   3. At execution seed 12 the windows shared pulse seeds and differed in
   fills and equity. Within each window the copied values, fingerprint,
   pulse seeds, averages, full fills and equity matched the reference.
   The rule reads the pulse seed directly. Stochastic draw replay, workers,
   precompute and integrated saved promotion remain open.
3. **Empty records.** [Public admission](../../../R/backtest.R#L100-L131)
   takes precedence over the [internal convention](../../../R/strategy-provenance.R#L36).
   Omission and two empty lists gave `run_ac07403c2ee7fd5d` with empty
   records. Explicit NULL on either or both gave `ledgr_invalid_args`.
   The prototype distinguishes the two shapes and lacks this public check.
   Correct v1. Preserve nested NULL. Retain tests for depth, refusals,
   missing dates and times, non-ASCII names and levels and other routes.
4. **Evidence labels.** The first isolated run, changed digest after
   reordering UTC attributes and integer Date returning double are narrated
   development observations. Sender promotion equality is a stop check.
   Only the [recorded outputs](README.md#what-ran) support the exchange counts.
5. **Freeze and limits.** The research freeze at `90fd1b91` during review
   resolves the directory status. One host and locale, shared binaries,
   build warnings and no independent source attestation remain limitations.

The [prototype](projection.R#L4-L48) passes some plain leaves through.
D8 requires standard construction for those too. Neither this probe nor
the reviewed exchange implements that general rule. Qualify the proposed
private hash input separately. Keep the explicit writer as a design fallback.

## Stage 7 follow-up

2026-12-22 · [Decision probe](probe_decisions.R), Windows R 4.6.1, checked
WS95 ledgr build, debug on, UTC. Run `Rscript --vanilla` with the absolute
script path and the checked library on `R_LIBS`. Reordering indicator argument
keys gave 50 and 10 with equal current fingerprints. Capturing a data
frame versus its column list gave 1 and 0 with equal fingerprints. These
are direct callback observations, without a backtest.

The unchanged projection through an in-memory DuckDB preserved values
and prototype fingerprints in all five cases. They cover repeated labels
in a vector and a list, a missing factor code, an NA level and both in one
factor. In the last case `is.na()` remained `TRUE, FALSE`. No copy, product
store, promotion or platform claim. See [D9–D15](../../../inst/design/rfc/rfc_native_representation_v0_2_3_maintainer_decisions.md#stage-7-resolutions).
