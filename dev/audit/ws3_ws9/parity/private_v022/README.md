# Private v0.2.2 comparison on the candidate: aggregate record

The frozen v0.2.2 real-data reference (tag `7539be452ad15f5ee39e408d14c25f83aa58389b`)
against the candidate `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`, six recorded
workloads, under the maintainer's six choices of 2026-12-29. The comparison
tool, its column list and the private detail stay in the private adapter
repository and on the private drive. This folder holds aggregates only:
labels, column names, counts and sizes of differences. No value of either
arm, no instrument, date or identity hash.

## Result

Run of 2027-01-02 with the reviewed tool (third change, candidate keys per
fold; review verdict `SOUND`; maintainer's seventieth message, release
update 141). Exit status 1, `GATE_DIFFERS`, 15 of 15 tables compared.
Summaries and fills are identical in all four single runs; the walk-forward
folds are identical, including every fold's selected candidate.

| Difference | Count | Largest size | Owner | State |
| --- | --- | --- | --- | --- |
| Ledger rows, four runs | 3,261 / 3,241 / 173 / 38 rows | none: different postings stand in the same place; after re-sequencing the reference by the candidate's key 0 rows differ | `e8287b3bd`, posting order inside a pulse | proven (tests 1, 2) |
| Cash, four runs | 6,638 / 6,201 / 3,470 / 1,869 cells | relative 6.7e-15, absolute 1.7e-08 | `b9fa01adf`, one addition per credit against one sum per block | proven (test 3) |
| Equity, running maximum, drawdown, four runs | at most 5,140 / 5,365 / 2,290 cells | relative 4.8e-16 / 4.4e-16 / 6.3e-12 | follow from cash | proven (test 4) |
| Sweep execution seed | 4 of 4 | not a quantity | `b41c7aeea`, seed derivation | proven as a change of the seed; no strategy draws random numbers |
| Sweep metric values, rows 3 and 4 | volatility and Sharpe ratio | relative 1.7e-15 | final equity equals the single run's exactly on each side; the single run's series is covered above | identified with a proven run (test 5) |
| Sweep metric values, rows 1 and 2 | 5 columns | relative 1.7e-15 | consistent with `b9fa01adf` | **not proven** |
| Walk-forward execution seed | 702 of 702 | not a quantity | `b41c7aeea` | as the sweep seed |
| Walk-forward metric values | 37 of 702 (27 train, 10 test; 17 of 26 folds) | relative 3.65e-15, absolute 2.3e-10 | consistent with `b9fa01adf` | **not proven** |

The two unproven groups are last digits of the size of the proven ones and
changed no selection. The frozen tables hold no cash or equity series of
those candidates, so a proof would need new v0.2.2 runs; that decision is
the maintainer's.

## Files

- `gate_run_3_console.txt`: console of the run that counts. SHA-256 of the
  original, before any line-ending conversion by git:
  `5e3813c7504a6cceaef4b9b7c419b2406e49d4a33f02bb7e9451c27e86453814`.
- `gate_run_2_console.txt`: console of the first run with the reviewed tool
  before the third change (13 of 15 tables; both walk-forward tables
  refused, `candidate_key_not_stable`). Original SHA-256
  `b45e24c1bd15f982a1c6e649e65d576b9d95e13e3087ce60ba774f8219995e19`. Its
  lines for the 13 tables equal those of run 3.
- `detail_sizes.R`, `detail_sizes_gate_run_3.txt`: largest relative and
  absolute difference per differing column, from the private detail of run
  3. Ledger and seed cells get a count only.
- `attribution_tests.R`, `attribution_tests.out.txt`: tests 1 to 4 (posting
  order, what moved, the cash rule, the derived columns). One census count
  of the private snapshot is withheld in the output.
- `test5_seed.R`, `test5_seed.out.txt`: sweep rows against the single run,
  sizes of the sweep and walk-forward differences, seeds, and the scan of
  the four strategies for random-number calls.

The scripts take every private location as an argument and print counts,
booleans, names and sizes only.
