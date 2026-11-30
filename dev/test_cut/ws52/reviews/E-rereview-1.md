VERDICT: CHANGES_REQUIRED
E1 resolved
E2 resolved
E3 resolved
E4 resolved
E5 resolved
E6 resolved
E7 resolved
E8 resolved
E9 resolved
E10 resolved
E11 resolved
E12 resolved
E13 not resolved: C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/reviews/E-response-1.md:60 incorrectly concludes that a new product seam is needed. The existing ledgr_facts_run_state() max_events argument supplies the capture budget (C:/Users/maxth/ledgr-wt/cut29-review/R/fold-facts.R:62). Re-ran C:/Users/maxth/ledgr-wt/ws52-out/e/fix1/probe_capacity.R in memory, replacing only `s <- frs(...)` with `s <- do.call(frs, c(list(...)[1:4], list(k)))`. In debug 0 and 1, clean k=2 gives the pin's ledgr_event_buffer_capacity_exceeded; faulted k=2 gives ledgr_strategy_error; k=3 gives ledgr_strategy_error in both. The current preview still lets the lifetime-capture fault pass. Add this budget override to a small pin-recorded witness and its k=3 control, then rerun the preview, or obtain the explicit maintainer disposition requested in E13.
E14 resolved
E15 resolved

No new findings. Both complete topic files pass against the installed build with debug 0 and 1 (finalisation: 217 assertions each; corporate-actions: 163 each). All 15 new refusal rows match the pin records exactly.