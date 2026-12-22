# R_LIBS=<installed arm> LEDGR_INTERNAL_DEBUG=1 Rscript --vanilla economics.R base|candidate
# The two arms have deliberately different format and strategy identities.
# Compare the entire normalized economic record, including every diagnostic.
args <- commandArgs(TRUE)
stopifnot(length(args)==1L, args %in% c("base","candidate"))
base <- args == "base"
folder <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value=TRUE)[1L])))
library(ledgr)
px <- as.numeric(10:18)
dates <- ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8
bars <- data.frame(instrument_id="AAA", ts_utc=dates, open=px, high=px, low=px, close=px, volume=10000)
s <- ledgr_snapshot_from_df(bars, price_basis="split_adjusted", snapshot_id="fixture", db_path=tempfile(fileext=".duckdb"))
plain <- function(ctx,params) c(AAA=params$goal)
long <- function(ctx) "LONG"
make <- function(fn) ledgr_experiment(s, fn, opening=ledgr_opening(1000), cost_model=ledgr_cost_zero())
ex <- make(plain)
grid <- data.frame(goal=1:2)
run <- function(id, exp=ex) ledgr_run(exp, params=list(goal=2L), seed=42, run_id=id)
hash <- function(x) digest::digest(serialize(x, NULL, version=2L), algo="sha256", serialize=FALSE)
project <- function(bt) {
  on.exit(close(bt))
  record <- lapply(c("equity","fills","ledger","diagnostics","trades","returns","availability"), function(what) {
    x <- as.list(ledgr_results(bt,what))
    if (what == "ledger") {
      stopifnot(identical(x$event_id, if (length(x$event_seq)) sprintf("%s_%08d",bt$run_id,x$event_seq) else character()))
      x$event_id <- NULL
    }
    if (!is.null(x$run_id)) stopifnot(all(x$run_id==bt$run_id))
    x$run_id <- NULL
    x
  })
  names(record) <- c("equity","fills","ledger","diagnostics","trades","returns","availability")
  record$completion <- ledgr_run_completion(bt)
  record
}
check <- function(x, q) {
  n <- as.integer(q!=0)
  qty <- c(0,rep(q,8))
  d <- x$diagnostics
  decisions <- d$stage=="decision"
  stopifnot(
    identical(as.numeric(x$equity$ts_utc), 1577894400 + 0:8*86400),
    identical(x$equity$cash, 1000-11*qty),
    identical(x$equity$positions_value, (10:18)*qty),
    identical(x$equity$equity, 1000+(10:18-11)*qty),
    identical(x$completion$completion_status, "DONE"), x$completion$complete_performance,
    as.numeric(x$completion$achieved_end_utc)==1578585600,
    length(x$fills$qty)==n, length(x$ledger$event_seq)==n,
    sum(decisions)==9, all(d$target[decisions]==q),
    identical(d$position_after[decisions], qty), sum(d$stage=="execution")==n)
  if (n) stopifnot(
    x$fills$instrument_id=="AAA", x$fills$qty==abs(q), x$fills$price==11,
    as.numeric(x$fills$ts_utc)==1577980800, x$fills$fee==0, x$fills$realized_pnl==0,
    x$ledger$event_type=="FILL", x$ledger$event_seq==1L,
    x$ledger$cash_delta== -11*q, x$ledger$position_delta==q,
    as.numeric(d$decision_ts_utc[d$stage=="execution"])==1577894400,
    as.numeric(d$execution_ts_utc[d$stage=="execution"])==1577980800)
  hash(x)
}
marker <- function(x) stopifnot(x$schema_version==if (base) 130 else 131,
                                 x$pulse_count==9, x$decision_pulse_count==9)
selection <- function(x) stopifnot(x$candidate_row==2, x$params$goal==2L, x$execution_seed==268182537,
  x$provenance$provenance_version==if (base) "ledgr_provenance_v2" else "ledgr_provenance_v3")
negative <- function(label, expr) {
  err <- tryCatch({force(expr);NULL},error=identity)
  if (is.null(err)) stop(label," was not detected")
  cat("detected",label,":",conditionMessage(err),"\n")
}
orig <- project(run("plain"))
expected <- check(orig,2)
stopifnot(identical(orig, project(run("plain"))), identical(orig, project(run("fresh"))))
info <- ledgr_run_info(s,"plain")
marker(info)
bad <- orig
bad$fills$qty <- 1
negative("wrong trade", check(bad,2))
bad <- info
bad$schema_version <- bad$schema_version-1
negative("stale marker",marker(bad))
bad <- orig
bad$diagnostics$stage[2] <- "omitted"
negative("missing decision",check(bad,2))
reads <- 0L
trap <- function() reads <<- reads+1L
inert <- function(fn) {fn(); stopifnot(reads==0L)}
inert(function() ledgr_run_strategy(s,"plain"))
negative("unwanted evaluation",inert(trap))
out <- c(plain=expected)
for (q in c(1,2,0)) {
  id <- paste0("signal",q)
  x <- if (q) ledgr_signal_strategy(long,long_qty=q) else ledgr_signal_strategy(function(ctx) "FLAT")
  out[id] <- check(project(run(id,make(x))),q)
}
for (workers in 1:2) {
  sw <- ledgr_sweep(ex,grid, seed=42,workers=workers,stop_on_error=TRUE)
  stopifnot(identical(sw$final_equity,c(1007,1014)), all(sw$status=="DONE"),
            identical(as.numeric(sw$execution_seed),c(418239842,268182537)))
  out[paste0("sweep",workers)] <- hash(as.list(as.data.frame(sw)[c("status","execution_seed","final_equity","n_trades","annualized_return","total_return")]))
}
invisible(ledgr_sweep_save(sw,s,sweep_id="saved"))
saved <- ledgr_sweep_open(s,"saved")
chosen <- ledgr_candidate(saved,2L)
selection(chosen)
negative("different selection",selection(ledgr_candidate(saved,1L)))
out["promotion"] <- check(project(ledgr_promote(ex, chosen, run_id="promoted")),2)
cat("separate identity and clock record\n")
print(info[c("snapshot_hash","config_hash","strategy_source_hash","schema_version","elapsed_sec")])
ledgr_snapshot_close(s)
lines <- paste(names(out),out)
file <- file.path(folder,"economics.txt")
if (base && !file.exists(file)) writeLines(lines,file)
stopifnot(identical(lines,readLines(file)))
cat("ECONOMICS PASS\n")
