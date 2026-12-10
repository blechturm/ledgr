# LDG-3332: the feature-path harness on Cut 36's candidate

Host: Windows 11 Pro x64, R 4.6.1, the maintainer's default library
(duckdb 2.0.1). Run 2026-12-09 and 10 on the harness as Cut 37 left it
(`4a4655cc`); nothing under `dev/feature_parity` changes in this cut but
this folder. Nothing here is a timing record; the cut's record is
[dev/bench/v0_2_3_cut36_feature_inputs/evidence](../../../bench/v0_2_3_cut36_feature_inputs/evidence/README.md).

Arms, all installed libraries (`<rscript>` is
`C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe --vanilla`, `<S>` is the
scratch folder `C:/Users/maxth/ledgr-wt/cut36-shared`):

- pin record: `C:/Users/maxth/ledgr-wt/cut37-shared/oracle/pin` (Cut 37's
  record of the pin `d5b3a151` under the repaired harness)
- baseline: `<S>/lib-base-4a4655cc`
- candidate: `<S>/lib-cand-f147b19b`
- scratch builds: `<S>/lib-fault-state`, `<S>/lib-fault-carry-source`,
  `<S>/lib-fault-carry`, `<S>/lib-fault-carry-neutral`, each the candidate
  with one changed line, installed by `fault_install36.R` and never
  committed

## Pin check and scratch faults (acceptance 1)

    <rscript> dev/feature_parity/runner.R --arm=<name> --lib=<library> --out=<S>/oracle/<name> --debug=0
    <rscript> dev/feature_parity/check.R --pin=<pin record> --candidate=<S>/oracle/<name>
    <rscript> fault_install36.R <repo> f147b19b <S>/lib-fault-<name> <state|carry_source|carry|carry_neutral>

| arm | runner | check against the pin | transcript |
| --- | --- | --- | --- |
| baseline `4a4655cc` | 694 cases, 12,051 observations | CHECK PASS (99 cases refusing on the pin, 52 declared) | `check_base-4a4655cc.txt` |
| candidate `f147b19b` | 694 cases, 12,051 observations, `observations.csv` byte-identical to the baseline's (`cmp`) | CHECK PASS | `check_cand-f147b19b.txt` |
| fault `state`: the fact reader keeps the first-known segment where a later-known one should overwrite it | 12,046 observations | CHECK FAIL, 26 signals | `check_fault-state.txt` |
| fault `carry_source`: the source index is built from every expected cell | 12,071 observations | CHECK FAIL, 25 signals | `check_fault-carry-source.txt` |
| scratch `carry`: the last-barrier index ignores the terminal barrier | 12,051 observations | CHECK PASS | `check_fault-carry.txt` |
| scratch `carry_neutral`: the source index is built from every observed cell | 12,051 observations | CHECK PASS | `check_fault-carry-neutral.txt` |

`state` and `carry_source` are the two faults the ticket asks for. The
other two are recorded because they were tried: `carry_neutral` provably
changes no value, and `carry` changes the carry calculation on synthetic
masks only (10,807 direct cases of the cut's equivalence check, none of its
cases that go through a real caller). The cut's evidence record says what
that leaves open.

## Identity record and census (acceptance 2)

    <rscript> dev/feature_parity/identity.R --lib=<baseline> --out=<S>/verify/identity_base --save-store=1
    <rscript> dev/feature_parity/identity.R --lib=<candidate> --out=<S>/verify/identity_cand --old=<S>/verify/identity_base
    <rscript> dev/feature_parity/identity_check.R --base=<S>/verify/identity_base --candidate=<S>/verify/identity_cand --mode=changed-engine
    <rscript> dev/feature_parity/census.R --lib=<candidate> --out=<S>/verify/census --census=dev/feature_parity/census.csv
    <rscript> dev/feature_parity/identity.R --lib=<candidate> --out=<S>/verify/identity_cand_saved --save-store=1
    <rscript> dev/feature_parity/identity.R --lib=<candidate> --out=<S>/verify/identity_cand_reread --old=<S>/verify/identity_cand_saved

| step | result | transcript |
| --- | --- | --- |
| identity check, changed-engine mode | IDENTITY CHECK PASS: 155 identities equal; engine version `9eb0d600` to `09e335e5`; the baseline's precompute refused with `ledgr_precomputed_engine_mismatch` after 0 strategy calls; the baseline's store readable (30 equity rows, one saved sweep keeping `9eb0d600`) | `identity_check.txt` |
| census proof, `census.csv` unchanged | CENSUS CHECK PASS: 323 reachable, 162 bound by the engine version | `census.txt` |
| the candidate's own saved sweep, read back by the candidate | stored marker `09e335e5`; the candidate's precompute accepted, reused table equal to a fresh one | |
