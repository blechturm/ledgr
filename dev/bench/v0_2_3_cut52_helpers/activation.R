# WS86. R_LIBS=<installed arm>, LEDGR_INTERNAL_DEBUG=1.
# Run with --vanilla, from the checkout root. Disposable public data only.
args <- commandArgs(TRUE)
library(ledgr)
refused <- function(expr, class) {
  err <- tryCatch({force(expr); NULL}, error = identity)
  if (!inherits(err, class)) stop("Expected ", class, ", got ", paste(class(err), collapse = "/"),
    if (!is.null(err)) conditionMessage(err))
  err
}
make <- function(fn) ledgr_experiment(s, fn, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
check <- function(ex, id, n, workers = TRUE) {
  bt <- ledgr_run(ex, run_id = id)
  on.exit(close(bt))
  fills <- ledgr_results(bt, "fills")
  stopifnot(identical(fills$qty, n), fills$price == 11, as.numeric(fills$ts_utc) == 1577980800,
            identical(ledgr_results(bt, "equity")$equity, 1000 + c(0, 0:7) * n))
  if (workers) for (w in 1:2) {
    z <- ledgr_sweep(ex, data.frame(index = 1:2), workers = w, stop_on_error = TRUE)
    stopifnot(identical(z$final_equity, rep(1000 + 7 * n, 2)), all(z$status == "DONE"))
  }
}
cases <- c(provider = 2, qualified = 1, exact = 2, signal = 2)
if (length(args)) {
  # No author bindings on the recipient. Reverse the author's mask.
  stopifnot(!file.exists(file.path(args[1], "author.R")), !"package:dplyr" %in% search())
  lag <- function(...) stop("recipient binding reached")
  s <- ledgr_snapshot_open(file.path(args[1], "fixture.duckdb"), "fixture")
  for (id in names(cases)) {
    stored <- ledgr_run_strategy(s, id)
    if (id == "qualified") stopifnot(!"dplyr" %in% loadedNamespaces())
    recovered <- ledgr_run_strategy(s, id, trust = TRUE)
    check(make(recovered$strategy_function), paste0("recipient-", id), cases[[id]], FALSE)
    stopifnot(identical(ledgr_run_strategy(s, paste0("recipient-", id))$strategy_identity, stored$strategy_identity))
  }
  ledgr_snapshot_close(s)
  cat("RECIPIENT PASS\n")
  quit()
}
path <- tempfile()
dir.create(path)
script <- file.path(path, "author.R")
px <- as.numeric(10:18)
bars <- data.frame(instrument_id = "AAA", ts_utc = ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8,
                   open = px, high = px, low = px, close = px, volume = 10000)
s <- ledgr_snapshot_from_df(bars, price_basis = "split_adjusted", snapshot_id = "fixture",
                            db_path = file.path(path, "fixture.duckdb"))
writeLines(c(
  'provider <- function(ctx, params) c(AAA = as.numeric(lag(c(1, 2))[2]))',
  'qualified <- function(ctx, params) c(AAA = dplyr::lag(c(1, 2))[2])',
  'exact <- function(ctx, params) c(AAA = 1 + as.numeric(1 + .Machine$double.eps > 1))',
  'lossy <- function(ctx, params) c(AAA = 1 + as.numeric(1.0000000000000002 > 1))',
  'signal <- ledgr_signal_strategy(function(ctx, default = "LONG") default, long_qty = 2)'
), script)
source(script)
unlink(script)
ex <- list(provider = make(provider))
suppressPackageStartupMessages(library(dplyr))
for (bad in list(provider, lossy)) {
  stopifnot(!ledgr_strategy_preflight(bad)$allowed)
  refused(make(bad), "ledgr_strategy_tier3")
}
ex$qualified <- make(qualified)
ex$exact <- make(exact)
ex$signal <- make(signal)
lag <- function(...) stop("late mask reached")
signal <- provider <- NULL
for (id in names(cases)) check(ex[[id]], id, cases[[id]])
ledgr_snapshot_close(s)
runner <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])
stopifnot(system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(runner), shQuote(path))) == 0L)
cat("AUTHOR PASS\n")
