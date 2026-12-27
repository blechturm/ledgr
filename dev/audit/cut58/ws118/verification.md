# Walk-forward selection and scoring help

The walk-forward topic witness calls the public runner with both the
unclassified `time_in_market` score and the classified but ineligible
`n_trades` score. It checks the refusal class and exact eligible-name list.

`run_suite.R C:/Users/maxth/ledgr-wt/c58-t2 t2 walk-forward-fold-lifecycle`

`SUITE files=1 tests=292 failed=0 errors=0 skipped=0 warnings=0`

The opening and walk-forward help and article now describe warm-up from
eligible history beginning at the data start and the scoring bounds in
[Scoring And Feature Start](../../../../inst/design/contracts.md#contract-execution-window-start).
The experiment help specifies the complete declared session calendar required
by explicit valuation.
