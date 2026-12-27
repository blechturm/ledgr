# Can we afford a second round trip to avoid validation SQL on empty sections?
# For a fixed, immutable fixture only. No proposal to trust the first scan.
library(ledgr)
library(DBI)
ns <- asNamespace("ledgr")
a <- commandArgs(TRUE)
input <- read.csv(a[1])
counts <- ns$ledgr_r5_counts
b <- body(counts)
stopifnot(identical(b[[2]], quote(ordinary <- names(ledgr_r5_layout))),
          identical(b[[8]][[2]], quote(result)))
# First pass includes all original instrument and quarantine checks, plus
# the same empty digests. No number, timestamp or key claims made here.
body(counts)[[3]] <- quote(selections <- vapply(ordinary, function(table)
  paste0("SELECT '",table,"' AS section, FALSE AS bad_time, FALSE AS bad_number, ",
    "system.main.count(*) AS n, TRUE AS key_valid FROM ",source$relation[[table]],
    " WHERE ", ledgr_r5_snapshot_filter), ""))
counts <- compiler::cmpfun(counts)
validate <- ns$ledgr_r5_counts
body(validate) <- as.call(c(as.name("{"), list(
  quote(ordinary <- names(key_proven)), b[[3]],
  quote(result <- ledgr_r5_query(con, paste(selections, collapse = " UNION ALL "),
    rep(list(id),length(ordinary))))), as.list(b)[9:11], list(quote(stats::setNames(result$n, result$section)))))
validate <- compiler::cmpfun(validate)
two <- function(con, src, id, key) {
  sizes <- counts(con, src, id, key)
  used <- names(ns$ledgr_r5_layout)
  used <- used[sizes$n[used] > 0]
  if (length(used)) {
    checked <- validate(con, src, id, key[used])
    stopifnot(identical(checked[used],sizes$n[used]))
  }
  sizes
}
observe <- function(fixture) {
  x <- input[input$fixture == fixture & input$schema == 135, ]
  con <- dbConnect(duckdb::duckdb(shared_home=FALSE), x$path, read_only=TRUE)
  on.exit(dbDisconnect(con,shutdown=TRUE))
  src <- ns$ledgr_r5_store(con,NULL)
  key <- ns$ledgr_r5_catalogue(con,src)
  ref <- ns$ledgr_r5_counts(con,src,x$id,key)
  arms <- list(current=ns$ledgr_r5_counts, two=two)
  do.call(rbind,lapply(1:6,function(i) do.call(rbind,lapply(if(i%%2) names(arms) else rev(names(arms)),function(mode) {
    t <- Sys.time()
    got <- arms[[mode]](con,src,x$id,key)
    ms <- as.numeric(difftime(Sys.time(),t,units="secs"))*1000
    stopifnot(identical(got,ref))
    data.frame(fixture,i,mode,ms)
  }))))
}
z <- do.call(rbind,lapply(c("tiny_bars","tiny_facts","sharadar"),observe))
write.csv(z,file.path(a[2],"counts.csv"),row.names=FALSE)
print(aggregate(ms~fixture+mode,z,median))
