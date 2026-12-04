# Schema catalogue reference

`schema-current-golden-rows.csv` and `schema-current-golden.csv` are the
accepted schema-126 catalogue reference, frozen at `a603b657` (LDG-3291).
The recorded DuckDB version is 2.0.1. They moved unchanged from the archived
suite for LDG-3309. The original files had no provenance note.

The rows file records table, column, constraint and index properties; the
summary file records their counts and historical catalogue digests. Tests
compare catalogue values and counts, not incidental digest serialization.
No run is compared against these files and no current output generated them.

To extract the frozen data into a temporary directory, from a checkout with
that commit available (PowerShell):

```powershell
$destination = Join-Path ([IO.Path]::GetTempPath()) 'ledgr-schema-reference'
New-Item -ItemType Directory -Force -Path $destination
git archive -o "$destination/reference.tar" a603b657 tests/testthat/fixtures/schema-current-golden.csv tests/testthat/fixtures/schema-current-golden-rows.csv
tar -xf "$destination/reference.tar" -C $destination
```

The extraction reads Git objects only. It never executes archived R code or
regenerates reference values from the package under test.
