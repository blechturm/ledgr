# C3 probe, part 1: what crosses the R/DuckDB boundary during the public
# lifecycle of one small research session, and what it costs.
#
# Usage:
#   Rscript dev/spikes/persisted_data_placement/probe.R <ledgr library> <out dir> \
#     <instruments> <days> <plain|ledger> [<internal function>,...]
#
# `plain` times each public step with nothing installed in the way.
# `ledger` wraps the DBI generics before ledgr loads, so every database call
# ledgr makes is recorded with its step, caller, elapsed time and rows. The
# wrappers cost time; read `ledger` for counts and shares and `plain` for
# wall time. Named ledgr internals are counted with trace() in `ledger` mode.
#
# Writes <label>_steps.csv, and in ledger mode <label>_calls.csv and
# <label>_internals.csv, where label = <mode>_<build>_<instruments>x<days> and
# build is the first eight characters of the library's SOURCE_COMMIT.txt.
# One session, one process, a disposable store in tempdir(). Seconds, not
# minutes; a few hundred MB at most.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 5L)
lib <- normalizePath(a[[1L]], winslash = "/")
out_dir <- a[[2L]]
n_inst <- as.integer(a[[3L]]); n_days <- as.integer(a[[4L]]); mode <- a[[5L]]
internals <- if (length(a) >= 6L) strsplit(a[[6L]], ",", fixed = TRUE)[[1L]] else character()
stopifnot(dir.exists(out_dir), mode %in% c("plain", "ledger"))
build <- trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]])
label <- sprintf("%s_%s_%dx%d", mode, substr(build, 1L, 8L), n_inst, n_days)

state <- new.env()
state$step <- "load"; state$depth <- 0L; state$calls <- vector("list", 4096L); state$n <- 0L

db_generics <- c("dbConnect", "dbDisconnect", "dbGetQuery", "dbExecute", "dbAppendTable", "dbWriteTable",
  "dbSendQuery", "dbSendStatement", "dbFetch", "dbClearResult", "dbBegin", "dbCommit", "dbRollback",
  "dbExistsTable", "dbListTables", "dbListFields", "dbReadTable", "dbRemoveTable", "dbCreateTable", "dbBind",
  "dbWithTransaction")
if (mode == "ledger") {
  loadNamespace("duckdb")
  dbi <- asNamespace("DBI")
  for (name in db_generics) local({
    fn <- name
    original <- get(fn, envir = dbi)
    wrapper <- function(...) {
      depth <- state$depth
      state$depth <- depth + 1L
      started <- as.double(Sys.time())
      value <- NULL
      on.exit({
        elapsed <- as.double(Sys.time()) - started
        state$depth <- depth
        args <- list(...)
        text <- Filter(function(x) is.character(x) && length(x) == 1L, lapply(args, function(x) {
          if (methods::is(x, "Id")) paste(x@name, collapse = ".") else x
        }))
        frame <- Filter(is.data.frame, args)
        calls <- vapply(sys.calls(), function(call) as.character(call[[1L]])[[1L]], "")
        owner <- calls[grepl("^ledgr_", calls)]
        state$n <- state$n + 1L
        state$calls[[state$n]] <- list(step = state$step, fn = fn, depth = depth, seconds = elapsed,
          rows_out = if (is.data.frame(value)) nrow(value) else NA_integer_,
          cols_out = if (is.data.frame(value)) ncol(value) else NA_integer_,
          rows_in = if (length(frame)) nrow(frame[[1L]]) else NA_integer_,
          statement = if (length(text)) substr(gsub("\\s+", " ", text[[1L]]), 1L, 110L) else "",
          caller = if (length(owner)) owner[[length(owner)]] else "",
          entry = if (length(owner)) owner[[1L]] else "")
      }, add = TRUE)
      value <- original(...)
      value
    }
    unlockBinding(fn, dbi)
    assign(fn, wrapper, envir = dbi)
    lockBinding(fn, dbi)
  })
}
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
stopifnot(identical(tolower(dirname(normalizePath(getNamespaceInfo(asNamespace("ledgr"), "path"), winslash = "/"))), tolower(lib)))

counts <- new.env()
for (fn in internals) local({
  name <- fn
  if (!exists(name, envir = asNamespace("ledgr"), inherits = FALSE)) return(message("no such internal: ", name))
  suppressMessages(trace(name, where = asNamespace("ledgr"), print = FALSE, tracer = bquote({
    key <- paste(.(name), get("step", envir = .(state)), sep = "|")
    assign(key, 1L + get0(key, envir = .(counts), ifnotfound = 0L), envir = .(counts))
  })))
})

steps <- list()
step <- function(name, expr) {
  state$step <- name
  n0 <- state$n
  gc(FALSE)
  started <- as.double(Sys.time())
  value <- force(expr)
  wall <- as.double(Sys.time()) - started
  top <- Filter(function(call) call$depth == 0L, state$calls[seq_len(state$n)][-seq_len(n0)])
  number <- function(field) sum(vapply(top, function(call) as.double(call[[field]]), 0), na.rm = TRUE)
  steps[[length(steps) + 1L]] <<- data.frame(step = name, wall_seconds = wall, db_calls = length(top),
    db_seconds = number("seconds"), rows_to_r = number("rows_out"), rows_to_db = number("rows_in"),
    connects = sum(vapply(top, function(call) call$fn == "dbConnect", NA)), stringsAsFactors = FALSE)
  invisible(value)
}

bars <- ledgr_sim_bars(n_instruments = n_inst, n_days = n_days, seed = 20260530L)
path <- file.path(tempdir(), sprintf("placement_%d.duckdb", Sys.getpid()))
# The two builds read a declared feature differently: v0.2.2 through
# ctx$vec$feature(<engine id>), the release build as a flat column named by
# its alias. Same rule either way: hold `quantity` of every instrument whose
# 5-bar average is above its 10-bar average.
# Strategy preflight wants self-contained functions, so each is written out.
pre_flat_context <- utils::packageVersion("ledgr") < "0.3.0"
strategy <- if (pre_flat_context) function(ctx, params) {
  targets <- ctx$flat()
  targets[which(ctx$vec$feature("sma_5") > ctx$vec$feature("sma_10"))] <- 1
  targets
} else function(ctx, params) {
  targets <- ctx$flat()
  targets[which(ctx$fast > ctx$slow)] <- 1
  targets
}
sweep_strategy <- if (pre_flat_context) function(ctx, params) {
  targets <- ctx$flat()
  targets[which(ctx$vec$feature("sma_5") > ctx$vec$feature("sma_10"))] <- params$quantity
  targets
} else function(ctx, params) {
  targets <- ctx$flat()
  targets[which(ctx$fast > ctx$slow)] <- params$quantity
  targets
}
snapshot <- step("snapshot create and seal", ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "placement"))
step("snapshot close", ledgr_snapshot_close(snapshot))
snapshot <- step("snapshot open, verified", ledgr_snapshot_open(path, verify = TRUE))
experiment <- step("experiment", ledgr_experiment(snapshot, strategy,
  features = ledgr_feature_map(fast = ledgr_ind_sma(5L), slow = ledgr_ind_sma(10L)),
  opening = ledgr_opening(cash = 1e7), cost_model = ledgr_cost_zero()))
book <- function(id) {
  bt <- step(paste(id, "run"), ledgr_run(experiment, run_id = id))
  fills <- step(paste(id, "read fills"), ledgr_results(bt, "fills"))
  equity <- step(paste(id, "read equity"), ledgr_results(bt, "equity"))
  step(paste(id, "read ledger"), ledgr_results(bt, "ledger"))
  step(paste(id, "summary"), utils::capture.output(print(summary(bt))))
  step(paste(id, "close"), close(bt))
  c(fills = nrow(fills), equity = nrow(equity))
}
shape <- book("book 1")
stopifnot(shape[["fills"]] > 0L)          # a book that never trades is not this probe's workload
for (i in 2:5) book(paste("book", i))
reopened <- step("reopen book 1", ledgr_run_open(snapshot, "book 1"))
step("reopened read fills", ledgr_results(reopened, "fills"))
step("reopened close", close(reopened))
sweep_experiment <- ledgr_experiment(snapshot, sweep_strategy,
  features = ledgr_feature_map(fast = ledgr_ind_sma(5L), slow = ledgr_ind_sma(10L)),
  opening = ledgr_opening(cash = 1e7), cost_model = ledgr_cost_zero())
step("sweep, 10 candidates", ledgr_sweep(sweep_experiment, ledgr_strategy_grid(quantity = 1:10), seed = 1L))
step("run list", ledgr_run_list(snapshot))
step("snapshot close, final", ledgr_snapshot_close(snapshot))

write <- function(x, name) utils::write.csv(x, file.path(out_dir, paste0(label, "_", name, ".csv")), row.names = FALSE,
  fileEncoding = "UTF-8")
out <- do.call(rbind, steps)
out$bars <- nrow(bars); out$fills <- shape[["fills"]]; out$equity_rows <- shape[["equity"]]
out$store_bytes <- file.size(path)
out$peak_working_set_bytes <- if (requireNamespace("ps", quietly = TRUE)) unname(ps::ps_memory_info()[["peak_wset"]]) else NA
out$ledgr <- as.character(utils::packageVersion("ledgr")); out$duckdb <- as.character(utils::packageVersion("duckdb"))
out$source_commit <- build
write(out, "steps")
if (mode == "ledger") {
  write(do.call(rbind, lapply(state$calls[seq_len(state$n)], as.data.frame, stringsAsFactors = FALSE)), "calls")
  keys <- ls(counts)
  write(data.frame(internal = sub("\\|.*", "", keys), step = sub(".*\\|", "", keys),
    calls = vapply(keys, function(key) get(key, envir = counts), 0L), row.names = NULL), "internals")
}
print(out[c("step", "wall_seconds", "db_calls", "db_seconds", "rows_to_r", "rows_to_db", "connects")], digits = 3, right = FALSE)
