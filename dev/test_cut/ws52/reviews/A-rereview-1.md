VERDICT: CHANGES_REQUIRED

A1 resolved (installed-build non-default RNG-kind probe passes).
A2 resolved (specific missing observations retained; claims narrowed).
A3 resolved (restarted seed vectors and draws explicitly retained).
A4 resolved (both memory-handler gaps explicitly retained).
A5 resolved (stored config_json now observed).
A6 resolved (seeded promotion ordering and provenance observations retained).
A7 resolved (stored-run reader observations explicitly retained).
A8 resolved (missing caller states, sweep restoration and FAILED status retained).
A9 not resolved: C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-fold-pulse-seeds.R:236 checks two fresh runs, not failed-attempt reruns (probe observed restart calls with failure flags TRUE, FALSE, FALSE, FALSE). C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat/test-fold-sweeps-and-walk-forward.R:279 adds accounting only; carried test runs still have no lookahead check. Restart-only or carried-window leakage remains unchecked. The helper's limitation does not override FIX_BRIEF_1.md decision 2. Extend the shared checker to replay these executions, or obtain an explicit maintainer exception.
A10 resolved (exact recorded class/message assertions; newer retired-control messages retained).
A11 resolved (all 50 key/entry/value-or-NULL combinations exercised).
A12 resolved (lot book and next_event_seq observations retained).
A13 resolved (original anchors, structural overclaims and fold-entry observation corrected).
A14 resolved (execution obligations and later owners named; rows retained).
A15 not resolved: C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/reports/A.md:41 still leaves roughly 14 seconds of fast blocks awaiting disposition, exceeding the whole-layer target. Naming proposed moves in the response is not acceptance of the cost. Reduce it or record the maintainer's disposition.

AR1 (minor). C:/Users/maxth/ledgr-wt/cut29-review/tests/claims.yml:5098 newly says the ambient stream is "seeded per pulse". The unchanged installed engine seeds once per fold (C:/Users/maxth/ledgr-wt/cut29-review/R/fold-loop.R:63), and LTB-0600 passes, so its claim describes different behavior from its witness. Change the phrase to "seeded once per fold".

AR2 (minor). C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/pin_refusals/fold-pulse-seeds.R:23 records a holding strategy without the tested surface strategy's SMA features/state; C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/pin_refusals/fold-execution-timing.R:27 likewise replaces the tested session strategy with hold; C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/pin_refusals/fold-sweeps-and-walk-forward.R:21 uses a simple k target and omits the tested sweep's retention. LTB-0604/0619/0622 compare the same refusal fields exactly, but their pin records capture different configurations/candidates from the asserted inputs. Build the actual tested workloads and recapture these records, updating digests/provenance.
