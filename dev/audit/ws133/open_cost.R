# Serial preparation only: Balanced power plan, shared machine, NOT a timing gate.
# Args: checkout/library, duckdb version, optional 'count' for integration build.
setwd(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))), "..", "..", ".."))
source("dev/audit/ws133/runtime.R")
started <- now()
setTimeLimit(elapsed = 170, transient = FALSE)
cat("Balanced power plan; shared machine; serial preparation; NOT a timing gate.\n")
pin_exists <- exists("ledgr_store_settings_pin", ns, inherits = FALSE)
pin <- if (pin_exists) get("ledgr_store_settings_pin", ns) else NULL
off <- function(con) invisible(TRUE)
close_open <- function(o) ledgr:::ledgr_close_duckdb(o$con, o$drv)
count_calls <- function(expr) {
  counter <- new.env(parent = emptyenv()); counter$n <- 0L
  # Entry to rapi_prepare is the driver boundary for SQL reaching DuckDB.
  env <- asNamespace("duckdb")
  original <- get("rapi_prepare", env)
  set_binding("rapi_prepare", function(...) {
    counter$n <- counter$n + 1L
    original(...)
  }, env)
  on.exit(set_binding("rapi_prepare", original, env), add = TRUE)
  force(expr)
  counter$n
}
path <- scratch()
con <- ledgr::ledgr_db_init(path)
gate_n <- count_calls(ledgr:::ledgr_store_assert_current(con))
DBI::dbDisconnect(con, shutdown = TRUE)
open_n <- count_calls({o <- ledgr:::ledgr_store_open(path); close_open(o)})
if (pin_exists) set_binding("ledgr_store_settings_pin", off)
off_n <- count_calls({o <- ledgr:::ledgr_store_open(path); close_open(o)})
if (pin_exists) set_binding("ledgr_store_settings_pin", pin)
label <- if (pin_exists) "checkout" else "integration_b5f06b03"
counts <- data.frame(build = label, duckdb = as.character(utils::packageVersion("duckdb")),
  gate_statements = gate_n, open_pin = open_n, open_without_pin = off_n, added = open_n - off_n)
utils::write.csv(counts, paste0("dev/audit/ws133/open_statements_", label, ".csv"), row.names = FALSE)
print(counts)
stopifnot(gate_n == 1L)
# The counts are calls into the driver. The pin is one call that carries
# three statements.
if (pin_exists) stopifnot(open_n - off_n == 1L)
if (length(args) >= 3L && args[[3L]] == "count") quit(status = 0L)
stopifnot(pin_exists)
times <- list()
one <- function(path) {
  t <- now()
  o <- ledgr:::ledgr_store_open(path)
  close_open(o)
  now() - t
}
measure <- function(joined) {
  peer <- NULL
  if (joined) {
    # Force the instance-setting conflict/fallback join, rather than merely
    # sharing a default driver. The caller retains its connection throughout.
    peer <- DBI::dbConnect(duckdb::duckdb(config = list(extension_directory = scratch(""),
      secret_directory = scratch(""))), path)
    on.exit(DBI::dbDisconnect(peer, shutdown = TRUE), add = TRUE)
    o <- ledgr:::ledgr_store_open(path)
    stopifnot(is.null(o$drv)); close_open(o)
  }
  warm <- replicate(4L, one(path))
  forecast <- median(warm) * 600 + (now() - started)
  if (forecast > 125) stop("300 opens per arm forecast exceeds remaining preparation budget")
  for (i in seq_len(300L)) {
    for (on in if (i %% 2L) c(TRUE, FALSE) else c(FALSE, TRUE)) {
      set_binding("ledgr_store_settings_pin", if (on) pin else off)
      elapsed <- one(path)
      times[[length(times) + 1L]] <<- data.frame(mode = if (joined) "joined" else "normal", pair = i,
        pin = on, elapsed_s = elapsed)
    }
  }
  set_binding("ledgr_store_settings_pin", pin)
}
tryCatch({measure(FALSE); measure(TRUE)}, finally = set_binding("ledgr_store_settings_pin", pin))
raw <- do.call(rbind, times)
utils::write.csv(raw, "dev/audit/ws133/open_cost_samples.csv", row.names = FALSE)
summary <- do.call(rbind, lapply(split(raw, raw$mode), function(x) {
  on <- median(x$elapsed_s[x$pin]); off <- median(x$elapsed_s[!x$pin])
  # Pairs alternate their starting arm; the paired difference removes drift.
  paired <- x$elapsed_s[x$pin][order(x$pair[x$pin])] - x$elapsed_s[!x$pin][order(x$pair[!x$pin])]
  data.frame(mode = x$mode[[1L]], opens_per_arm = 300L, median_pin_s = on,
    median_off_s = off, difference_s = on - off, median_paired_difference_s = stats::median(paired))
}))
print(summary)
utils::write.csv(summary, "dev/audit/ws133/open_cost_summary.csv", row.names = FALSE)
# Many three-pulse books on one snapshot in one process. Include each run's
# opens, execution, publication, eager equity read and close. No held-store
# optimization in the harness. Alternate arms, unique IDs, literal economics.
s <- ledgr::ledgr_snapshot_from_df(bars3(), db_path = scratch(), snapshot_id = "short")
exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(A = 1),
  opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
end <- list()
for (i in seq_len(40L)) for (on in if (i %% 2L) c(TRUE, FALSE) else c(FALSE, TRUE)) {
  if (now() - started > 145) stop("short-book remainder requires booking")
  set_binding("ledgr_store_settings_pin", if (on) pin else off)
  t <- now()
  bt <- ledgr::ledgr_run(exp, run_id = paste0("short-", i, "-", on))
  value <- ledgr::ledgr_results(bt, "equity")$equity
  close(bt)
  elapsed <- now() - t
  stopifnot(identical(value, c(100, 100, 101)))
  end[[length(end) + 1L]] <- data.frame(pair = i, pin = on, elapsed_s = elapsed)
}
set_binding("ledgr_store_settings_pin", pin)
ledgr::ledgr_snapshot_close(s)
end <- do.call(rbind, end)
utils::write.csv(end, "dev/audit/ws133/open_cost_short_books.csv", row.names = FALSE)
cat("40 short books per arm: median per book, pin", stats::median(end$elapsed_s[end$pin]), "off", stats::median(end$elapsed_s[!end$pin]),
  "| median of the paired differences", stats::median(end$elapsed_s[end$pin] - end$elapsed_s[!end$pin]),
  "| totals, pin", sum(end$elapsed_s[end$pin]), "off", sum(end$elapsed_s[!end$pin]), "seconds\n")
cat("Total script measurement time", now() - started, "seconds\n")
