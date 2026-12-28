# Verified reopening and terminal test reuse · final review, 2026-12-27

Role: record
Status: accepted
Authority: Non-binding review evidence. The accepted synthesis governs pending work.

Agent-drafted briefs, provisional pending joint maintainer acceptance.

* Decision synthesis, calendar_synthesis. What is the smallest coherent
  specification following the accepted incomplete reopening direction?
* Type 1 final review, calendar_review. Does the synthesis reflect the
  accepted direction accurately, completely and verifiably? Challenge inputs.

**Independent PASS** on 30c22624 against both seeds, response, decisions,
contracts and code. No material discrepancy or design escalation.

* Clock, prefix and proof limits match R/backtest-runner.R:451-467,764-810,
  R/derived-state.R:50-110,171-195, R/run-store.R:1189-1217 and
  R/run-finalize.R:8-146.
* Retry and replacement match R/walk-forward.R:207-210,273-309,745-770,1173-1246.
  Alternate-ID refusal follows from R/run-store.R:1133-1138 and
  R/walk-forward-inspection.R:540-571.
* Independent reruns of probe.R and retry.R --inject on the installed
  d22beb29 candidate, Windows R 4.6.1 debug off, reproduced both bar
  refusals, both declared controls, recovery, both deliberately injected
  proof limits and loss of all nine test scores on refused admission.
  Same-ID DONE retained its scores.

The draft was committed provisionally during verification. The reviewer
verified the recorded revision before any acceptance or ticket cut.
Split stores, later-fold cleanup and integrated Cut 58 behavior remain
future implementation checks.
