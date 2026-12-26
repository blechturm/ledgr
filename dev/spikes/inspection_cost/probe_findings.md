# Cut 55 prerequisite observations

On df69f65b, Windows R 4.6.1 and DuckDB 2.0.1, run probe.R with
LEDGR_INTERNAL_DEBUG=0, TZ=UTC and the checked installation on R_LIBS.
All stores use synthetic prices. No provider data.

The one-instrument example yielded 12 decisions, 12 reconciliations, a fill
and a sizing row. The public trace has 22 columns. Reconciliation carries
six numbers and a basis inside detail_json. Other rows here carry {}.
The explanation has decision time but no execution time. Four candidates
across two folds produced 72 training and 18 test score rows. Selection
sources were train and previous. Scores carry completion_json and seven
projections. There is no session grid table.

build.R with 200 instruments and 1,000 pulses gave 201,168 logical rows,
only 1,003 physical residuals and 166 implicit pairs. All trace feature
identities were absent. This is a useful sparse case. It does not price
dense exception detail. With 1,000 candidates and two folds the score
table held 18,018 rows, 2,002 evaluation keys and just six distinct
completion strings. Byte reuse matters. Do not equate repeated strings
with nine times the physical storage. The resolved admission map matched
the stored grid hash using the package's own helper.

The seam exists. One can price a read projection from real diagnostic and
session evidence on copies, with current checks still operating, without
changing the fold or inventing a second execution path.
