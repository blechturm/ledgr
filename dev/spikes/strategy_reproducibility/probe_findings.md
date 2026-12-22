# What does rebuilding a strategy actually isolate?

Role: research input for the [reproducibility seed](../../../inst/design/rfc/rfc_strategy_reproducibility_v0_2_3_seed.md).
Status: executed 2026-12-22. No design authority.

Windows x64, R 4.6.1, debug on, ledgr 0.3.0 installed from the package
sources at `28d8053d` (WS85 product code at `8677f34a`). Point `R_LIBS`
at that installation. Run `Rscript --vanilla dev/spikes/strategy_reproducibility/probe.R`
in a fresh process. The [probe](probe.R) uses a one-name stub context and
direct calls. No store, fold, worker, trusted recovery or timing claim.

The first five cases repeat [WS85 F1 and F3](../../../inst/design/ledgr_v0_2_3_spec_packet/ws85_close_review.md#author-verification-and-routing).
Public preflight classified all eight as Tier 1. The next column uses
internal `ledgr_strategy_prepare_definition()`. A dash means no function
was returned. Change the process option and global value from 2 to 7
between calls to the very same prepared function. Keep `params$qty = 2`.

| Case | Internal tier | Original | Prepared | Prepared again |
| --- | --- | ---: | ---: | ---: |
| Recall | 1 | 99 | 1 | 1 |
| S3 dispatch | 1 | 99 | 1 | 1 |
| Formula with data | 3 | 0 | – | – |
| quote | 3 | 0 | – | – |
| bquote | 3 | 0 | – | – |
| getOption | 1 | 2 | 2 | 7 |
| .GlobalEnv | 1 | 2 | 2 | 7 |
| Parameter | 1 | 2 | 2 | 2 |

Two distinct risks remain. A stable reconstructed answer can differ from
the author's direct call. Explicit access to ambient state can also change
the reconstructed answer itself. These examples establish neither a general
equivalence test nor the safety of accepting arbitrary formula expressions.
