# Fold stage-ownership check

`check-fold-phase-contract.R` parses `R/` and checks that each fold stage of
`ledgr_fold_envelope_plain` writes only the state it owns (pulse-plumbing and
fold-phase-ownership syntheses; plain-test-suite synthesis, maintainer
decision 3 of 2026-12-03). It runs on demand, at close reviews; no test or CI
step calls it. Stage isolation is also covered by behaviour tests.

    Rscript dev/fold_phase_check/check-fold-phase-contract.R <repository root>

It prints `LEDGR_FOLD_PHASE_CONTRACT_OK` or stops with its findings.
