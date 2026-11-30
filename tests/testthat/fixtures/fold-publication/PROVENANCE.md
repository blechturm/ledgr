# Fold-publication reference values

Frozen recorded outcomes of the pin, the old engine at `7f65733f`, for
`test-fold-publication.R`. They are never regenerated from the code under
test. To regenerate them:

```sh
Rscript --vanilla tools/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --topic=fold-publication
```

The extractor (this topic's selection is `tools/pin-reference/fold-publication.R`)
loads no ledgr and checks every source file and selected record against its
committed digest (`dev/lean_core/parity/evidence/ldg3282/oracle_records.csv`,
`oracle_tables.csv`) before writing anything.

Canonical form as in `fixtures/fold-accounting/PROVENANCE.md`: every cell
text, doubles `%.17g`, times ISO 8601 UTC, missing cells `NA`; gate tables
as the pin's A0 record holds them (`run_diagnostics` is the logical trace).
No tolerance.

| File | Source record (sha256 of the file) | Selection and projection |
| --- | --- | --- |
| `many-gaps-mark-rows.csv` | `gate/s3_many_gaps.rds` (`6e7c894c...4011`), path `run` | Gate workload `s3_many_gaps` (`loop_workloads_slice3.R`), run `s3-s3_many_gaps`, seed 19: the logical diagnostics whose stage is `valuation` or `risk` (the rows of the run-long mark record), nine columns. |
| `many-gaps-equity-curve.csv` | same | The equity curve's four shared columns, all 28 rows. |
| `capacity-sweeps.csv` | `gate/s4_capacity_block.rds` (`d9291613...7027`), `gate/s4_capacity_fill.rds` (`f56a1d31...ed61`), path `sweep` | Gate workloads `s4_capacity_block` and `s4_capacity_fill` (`loop_workloads_slice4.R`): the sweep row's candidate, status, error class and message. |
| `capacity-fill-prefix-reads.csv` | `gate/s4_capacity_fill.rds` | Its prefix reads: the strategy calls the candidate reached. |

The blocks repeat the recorded inputs, built in each block from the named
workload definitions; exact agreement on every selected cell is the check
that they match.

**Accepted differences.** `dev/lean_core/parity/evidence/ldg3292/o1_final/check_d0.csv`
and `check_d1.csv` record `run_diagnostics`, `equity_curve`, `sweep` and
`prefix_reads` of these workloads as IDENTICAL; their ACCEPTED rows
(`o1_final/accepted.csv`) touch only `runs`, `run_telemetry` and
`sweep_attrs`, none of which is selected. No transformation is applied.

**Recorded refusals.** `refusals.csv` holds, per case, the class chain and
message the installed pin engine (7f65733f, `pin-lib-7f65733f`) raised for
the cases of `dev/test_cut/pin_refusals/fold-publication.R`: eight chunk
sizes that are not one positive integer given to the production diagnostic
writer (`chunk_*`), and a store holding event `unique-seq_first` (event_seq
1) given the same event again (`repeated_event`) and a new event repeating
event_seq 1 (`repeated_event_seq`). The last two are duckdb constraint
conditions whose cli bullets rlang renders when the message is read; the
case file renders them as a test does, without Unicode (`cli.unicode`
FALSE, testthat's reproducible output). `dev/test_cut/pin_refusals/capture.R`
recorded them to `pin-outcomes-7f65733f-refusals/fold-publication.rds`; the
extractor checks the record and the case file against
`dev/test_cut/pin_refusals/fold-publication.digest.csv` and copies them
unchanged. LTB-0714 and LTB-0716 make the same calls on the current
product and compare exactly. No accepted difference applies.
