# Cut 58 closeout referrals

[referrals.md](referrals.md) is the paste-ready record of the three
closeout referrals the maintainer asked for on 2026-12-27; the Cut 58 entry
in `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` (`referrals:`) routes
them:

1. **M1, pre-freeze correctness:** partial-run Sharpe and volatility on
   INCOMPLETE sweep and training candidates, with the minimal reproduction
   [repro_partial_sharpe.R](repro_partial_sharpe.R) and its outputs on the
   base ([repro_partial_sharpe_base.txt](repro_partial_sharpe_base.txt)) and
   the track 1 library ([repro_partial_sharpe_t1.txt](repro_partial_sharpe_t1.txt)).
   Incomplete candidates stay excluded from ranking, extraction and
   walk-forward selection. The WS119 qualification reran the reproduction on
   the final candidate with identical values
   (`dev/audit/cut58/ws119/final/m1-partial-*.txt`) and recorded the two
   further M1 findings (status-column bypass, unqualified wide returns) in
   `dev/audit/cut58/ws119/README.md` ("M1 follow-up obligations").
2. **v0.3.1 indicator catalogue and certification consolidation:**
   provider-attestation duplication.
3. **M1 and WS12:** README.Rmd and README.md divergence.

Usage: `Rscript repro_partial_sharpe.R <library> <output file>`. The script
writes scratch under the Cut 58 host's `E:/ledgr-tmp/c58/closeout/tmp`; adjust
that path on another machine.
