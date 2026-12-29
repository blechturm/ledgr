# Cut 64 · timing registry check
Role: record
Status: draft
Authority: Bounded coordination evidence for the release lead. No
protocol change, fixture assignment, version choice or timing claim.
[Update 40](https://github.com/blechturm/ledgr/blob/a5806c27d/dev/release/v0.3.0/messages.md)
supplied [WS132's catalogue delta](https://github.com/blechturm/ledgr/blob/497f4c89/dev/audit/ws3_ws9/ws132_delta.md).
The proposed order in Section 5 delays the marker until after timing.
The [registered loader](../../bench/timing/protocols/cut43-diagnostic-records-1/workloads.R#L15-L30)
looks up one row per schema and fixture. Under a shared registry,
two incompatible stores both marked 136 cannot supply that pair.
## Reproduction on disposable stores
R 4.6.1, DuckDB 2.0.1, installed fix/m1-ws123 at 3e47ed893,
LEDGR_INTERNAL_DEBUG=0, one process, E scratch. The only change to a
copy is a deliberately different codec marker. No implementation or
simulation of WS132, no real benchmark data, no shared registry edit.
```r
library(ledgr)
source("tests/testthat/helper-data.R")
source("dev/bench/timing/protocols/cut43-diagnostic-records-1/workloads.R")
a <- tempfile(fileext = ".duckdb")
b <- tempfile(fileext = ".duckdb")
s <- ledgr_snapshot_from_df(constant_bars(list(A=10:12)), snapshot_id="example", db_path=a)
ledgr_snapshot_close(s)
stopifnot(file.copy(a,b))
db <- DBI::dbConnect(duckdb::duckdb(), dbdir=b)
print(DBI::dbExecute(db,"UPDATE ledgr_schema_metadata SET value=4 WHERE key='ledgr_diagnostic_codec_rule_version'"))
DBI::dbDisconnect(db,shutdown=TRUE)
registry <- tempfile(fileext=".csv")
Sys.setenv(CUT43_INPUTS=registry)
rows <- data.frame(schema=136L,fixture="example",path=c(a,b),source="test",id="example")
for(i in list(1:2,1L,2L)){
 write.csv(rows[i,],registry,row.names=FALSE)
 x <- tryCatch({
   input <- cut43_input("example")
   ss <- ledgr_snapshot_open(input$path, input$id, verify=TRUE)
   ledgr_snapshot_close(ss)
   "ok"
 },
 error=function(e)paste(class(e)[1],conditionMessage(e)))
 print(x)
}
```
With two rows the registered loader refused with "Cut 43 input not
registered". With just the unchanged store, verified open succeeded.
With just the edited marker, ledgr_store_rebuild_required. This last
case proves the existing codec check. It makes no claim to have tested
a future reader.
No replacement loader or separate arm-specific registration proposed.
The [protocol](../../bench/timing/protocols/cut43-diagnostic-records-1/protocol.md)
also returns the applicability of the window after an R or src edit
to the maintainer. Use distinct version keys in the measured product
and defer freeze until after the checker verdict. Preserve measured
R and src unchanged through the format close.
