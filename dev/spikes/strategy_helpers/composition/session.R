# Child process. The recipient starts in scratch with only the closed copy and this driver.
library(ledgr)
args <- commandArgs(TRUE)
author <- args[1] == "author"
out <- args[2]
write_rows <- function(name, rows) {
  write.csv(do.call(rbind, rows), file.path(out, paste0(name, ".csv")), row.names = FALSE)
}
join <- function(x) paste(x, collapse = "/")
grid <- data.frame(goal = c(6, 3))
seed <- 42L
if (author) {
  source("inputs.R")
  source("compose.R")
  forms <- make_forms("research.R", "--gut" %in% args)
  px <- as.numeric(10:18)
  bars <- data.frame(instrument_id = "AAA", ts_utc = ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8,
                     open = px, high = px, low = px, close = px, volume = 10000)
  s <- ledgr_snapshot_from_df(bars, price_basis = "split_adjusted", snapshot_id = "study",
                              db_path = "study.duckdb")
  ids <- names(forms)
} else {
  stopifnot(!file.exists("research.R"), !exists("move_book"), !exists("limit_step"),
            !exists("compose"), !exists("forms"))
  s <- ledgr_snapshot_open("recipient.duckdb", "study", verify = TRUE)
  ids <- sort(ledgr_run_list(s)$run_id, method = "radix")
}

make <- function(fn) ledgr_experiment(s, fn, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
fields <- c("equity", "returns", "fills", "trades", "ledger", "diagnostics", "availability")
observe <- function(bt) {
  force(bt)
  on.exit(close(bt))
  info <- ledgr_run_info(s, bt$run_id)
  tables <- lapply(setNames(fields, fields), function(k) {
    t <- ledgr_results(bt, k)
    if ("run_id" %in% names(t)) {
      stopifnot(all(t$run_id == bt$run_id))
      t$run_id <- NULL
    }
    if ("event_id" %in% names(t)) {
      stopifnot(all(startsWith(t$event_id, paste0(bt$run_id, "_"))))
      t$event_id <- substring(t$event_id, nchar(bt$run_id) + 1L)
    }
    lapply(t, identity)
  })
  list(data = tables, record = data.frame(run = bt$run_id, status = info$status,
    tier = info$reproducibility_level, snapshot = info$snapshot_hash,
    source = info$strategy_source_hash, config = info$config_hash, seed,
    qty = join(tables$fills$qty), prices = join(tables$fills$price),
    cash = tail(tables$equity$cash, 1), equity = tail(tables$equity$equity, 1),
    diagnostics = length(tables$diagnostics$diagnostic_seq), error = info$error_msg))
}

sweep_once <- function(f, n) {
  z <- ledgr_sweep(make(f), grid, seed = seed, workers = n, stop_on_error = TRUE,
                   retain = ledgr_sweep_retention(returns = "completed", trades = "closed"))
  keep <- setdiff(names(z), c("provenance", "t_engine", "t_results", "t_fills_extract"))
  columns <- function(x) lapply(x[setdiff(names(x), "sweep_id")], identity)
  list(rows = lapply(setNames(keep, keep), function(k) z[[k]]),
       returns = columns(ledgr_sweep_returns(z)), trades = columns(ledgr_sweep_trades(z)),
       provenance = z$provenance)
}

stage <- args[1]
env <- data.frame(stage, R = R.version.string, locale = Sys.getlocale(), attached = join(.packages()),
                  rng = join(RNGkind()), debug = Sys.getenv("LEDGR_INTERNAL_DEBUG"))
for (pkg in c("ledgr", "duckdb", "mirai", "codetools", "rlang")) env[[pkg]] <- as.character(packageVersion(pkg))
saveRDS(env, paste0(stage, "-env.rds"))
runs <- sweeps <- texts <- list()
for (id in ids) {
  warnings <- character()
  message(stage, " ", id)
  withCallingHandlers({
    if (author) {
      f <- forms[[id]]
      p <- as.list(grid[1, , drop = FALSE])
      key <- id
    } else {
      old <- ledgr_run_strategy(s, id)
      stopifnot(old$hash_verified, !old$trust, is.null(old$strategy_function))
      recovered <- ledgr_run_strategy(s, id, trust = TRUE)
      stopifnot(recovered$hash_verified, recovered$trust,
                identical(old$strategy_source_text, recovered$strategy_source_text))
      f <- recovered$strategy_function
      p <- recovered$strategy_params
      key <- paste0("fresh-", id)
    }
    runs[[id]] <- observe(ledgr_run(make(f), params = p, run_id = key, seed = seed))
    inspected <- ledgr_run_strategy(s, key)
    stopifnot(inspected$hash_verified, is.null(inspected$strategy_function))
    texts[[id]] <- data.frame(id, verified = inspected$hash_verified,
                             warnings = join(inspected$warnings), text = inspected$strategy_source_text)
    if (author) {
      sweeps[[id]] <- list(serial = sweep_once(f, 1L), workers = sweep_once(f, 2L))
    }
  }, warning = function(w) {
    warnings <<- c(warnings, paste(class(w)[1], conditionMessage(w)))
    invokeRestart("muffleWarning")
  }, error = function(e) message(id, " ", class(e)[1], " ", conditionMessage(e)))
  runs[[id]]$record$warnings <- join(warnings)
}
ledgr_snapshot_close(s)
write_rows(stage, lapply(runs, function(x) x$record))
saveRDS(list(runs = runs, texts = texts, sweeps = sweeps), paste0(stage, ".rds"))
