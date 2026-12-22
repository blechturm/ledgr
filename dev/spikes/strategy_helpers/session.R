# Fresh author or recipient session. Never source the author's script in a recipient.
library(ledgr)
args <- commandArgs(TRUE)
stage <- args[1]
work <- args[2]
out <- args[3]
author <- stage == "author"
script <- file.path(work, "research.R")
db <- file.path(work, "study.duckdb")
days <- as.Date("2018-01-01") + 0:24
dates <- ledgr_schedule_dates(days[c(14, 19, 24)])
grid <- data.frame(goal = c(5, 6), gamma = c(0.25, 0.75), lookback = c(10, 12), weights = c(1, 2))
params <- as.list(grid[1, ])
if (author) {
  source(script)
  # Four demo price series on a synthetic, consecutive 25-session calendar.
  x <- subset(ledgr_demo_bars, instrument_id %in% sprintf("DEMO_%02d", 1:4))
  bars <- do.call(rbind, lapply(split(x, x$instrument_id), head, 25L))
  bars$ts_utc <- rep(days, 4)
  sessions <- ledgr_facts_sessions(data.frame(session_date = days, status = "open",
    session_open = "09:30:00", session_close = "16:00:00", knowledge_time = ledgr_utc("2017-12-01")),
    "study", timezone = "UTC")
  s <- ledgr_snapshot_from_df(bars, price_basis = "split_adjusted", db_path = db,
                              snapshot_id = "study", facts = ledgr_facts(sessions))
} else {
  copy <- file.path(work, paste0(stage, ".duckdb"))
  if (stage == "retry") db <- file.path(work, "absent.duckdb")
  stopifnot(!file.exists(script), file.copy(db, copy), !exists("move_book"))
  s <- ledgr_snapshot_open(copy, "study", verify = TRUE)
}
version <- if (requireNamespace("booktoolsprobe", quietly = TRUE)) {
  as.character(packageVersion("booktoolsprobe"))
} else "absent"
stopifnot((stage == "absent") == (version == "absent"))
make <- function(fn, schedule = dates) {
  ledgr_experiment(s, fn, features = list(ledgr_ind_returns(1L)), schedule = schedule,
                   opening = ledgr_opening(10000), cost_model = ledgr_cost_zero())
}
observe <- function(bt) {
  force(bt)
  on.exit(close(bt))
  fills <- ledgr_results(bt, "fills")
  info <- ledgr_run_info(s, bt$run_id)
  list(qty = paste(fills$qty, collapse = "/"), end = tail(ledgr_results(bt, "equity")$equity, 1),
       hash = info$config_hash, source = info$strategy_source_hash,
       evidence = lapply(c("equity", "fills", "diagnostics"), function(k) {
         v <- ledgr_results(bt, k)
         lapply(v[setdiff(names(v), "run_id")], identity)
       }))
}
attempt <- function(fn, id, schedule = dates, p = params) {
  tryCatch(observe(ledgr_run(make(fn, schedule), params = p, run_id = id, seed = 42)),
           error = function(e) {
             message(id, " ", class(e)[1], " ", conditionMessage(e))
             list(qty = class(e)[1], end = NA_real_)
           })
}
sweep_result <- function(fn, n) {
  tryCatch({
    z <- ledgr_sweep(make(fn), grid, seed = 42, workers = n, stop_on_error = TRUE)
    stopifnot(length(z$final_equity) == 2L, all(is.finite(z$final_equity)))
    z$final_equity
  }, error = function(e) {
    message("sweep ", n, " ", class(e)[1], " ", conditionMessage(e))
    class(e)[1]
  })
}
save_rows <- function(x, name) {
  write.csv(do.call(rbind, x), file.path(out, paste0(name, ".csv")), row.names = FALSE)
}

if (author) {
  inline <- function(ctx, params) {
    limit_step <- function(gap) min(2, max(-2, gap))
    move_book <- function(ctx, goal) {
      q <- ctx$hold()
      q[1] <- q[1] + limit_step(goal - q[1])
      q
    }
    move_book(ctx, params$goal)
  }
  slower <- inline
  body(slower)[[2]] <- quote(limit_step <- function(gap) min(1, max(-2, gap)))
  sourced <- function(ctx, params) move_book(ctx, params$goal)
  captured <- local({
    move_it <- move_book
    function(ctx, params) move_it(ctx, params$goal)
  })
  tools_list <- list(move = move_book)
  list_call <- function(ctx, params) tools_list$move(ctx, params$goal)
  package_call <- function(ctx, params) booktoolsprobe::move_book(ctx, params$goal)
  schur <- function(ctx, params) {
    x <- ledgr_history_matrix(ctx, feature = "return_1", lookback = params$lookback,
                              min_instruments = 4L)
    if (!ledgr_passed_warmup(x)) return(ctx$hold())
    w <- ledgr_align_weights(fit_blocks(x, params$gamma), x)
    ledgr_target_rebalance(ctx, weights = w, invest_fraction = 0.8)
  }
  package_fit <- function(ctx, params) {
    x <- ledgr_history_matrix(ctx, feature = "return_1", lookback = params$lookback,
                              min_instruments = 4L)
    if (!ledgr_passed_warmup(x)) return(ctx$hold())
    w <- ledgr_align_weights(booktoolsprobe::fit_blocks(x, params$gamma), x)
    ledgr_target_rebalance(ctx, weights = w, invest_fraction = 0.8)
  }
  mutable <- function(ctx, params) {
    bump <- function() { counter <<- counter + 1 }
    bump()
    ctx$hold()
  }
  # A natural user name collides with stats::weights. Both return valid quantities.
  weights <- function(x) 2 * x$weights
  masked <- function(ctx, params) {
    q <- ctx$flat()
    q[1] <- weights(params)
    q
  }
  strategies <- list(inline = inline, slower = slower, sourced = sourced, captured = captured,
                     list_call = list_call, package_call = package_call, schur = schur,
                     package_fit = package_fit, mutable = mutable, masked = masked)
  save_rows(lapply(names(strategies), function(id) {
    f <- strategies[[id]]
    pf <- ledgr_strategy_preflight(f)
    a <- attempt(f, id)
    registered <- id %in% ledgr_run_list(s)$run_id
    stored <- if (registered) ledgr_run_strategy(s, id)
    data.frame(id, tier = pf$tier, symbol = paste(pf$unresolved_symbols, collapse = "/"),
               worker = paste(pf$worker_dependencies$require_namespace, collapse = "/"),
               registered, qty = a$qty, equity = a$end,
               package_recorded = if (registered) "booktoolsprobe" %in% names(stored$dependency_versions) else NA,
               helper_body = if (registered) grepl("limit_step <-|conditional <-", stored$strategy_source_text) else NA)
  }), "author")
  save_rows(lapply(c("inline", "sourced", "list_call", "package_call", "package_fit", "masked"), function(id) {
    serial <- sweep_result(strategies[[id]], 1L)
    workers <- sweep_result(strategies[[id]], 2L)
    data.frame(id, serial = paste(serial, collapse = "/"), workers = paste(workers, collapse = "/"),
               same_values = is.numeric(serial) && identical(serial, workers))
  }), "sweeps")
  compare <- function(a, b) {
    x <- observe(ledgr_run_open(s, a))
    y <- observe(ledgr_run_open(s, b))
    data.frame(a, b, same_source = identical(x$source, y$source), same_config = identical(x$hash, y$hash),
               same_results = identical(x$evidence, y$evidence))
  }
  save_rows(list(compare("inline", "slower"), compare("inline", "package_call")), "controls")
} else if (stage == "retry") {
  # Retry the actual FAILED research run created without the personal package.
  id <- "package_call-new"
  before <- ledgr_run_info(s, id)
  recovered <- ledgr_run_strategy(s, "package_call", trust = TRUE)
  a <- attempt(recovered$strategy_function, id, recovered$strategy_schedule, recovered$strategy_params)
  after <- ledgr_run_info(s, id)
  original <- observe(ledgr_run_open(s, "package_call"))
  save_rows(list(data.frame(id, version, before = before$status, after = after$status,
                            same_config = identical(before$config_hash, after$config_hash),
                            original = original$qty, retry = a$qty,
                            same_original_config = identical(original$hash, a$hash))), stage)
} else {
  save_rows(lapply(c("inline", "list_call", "package_call", "package_fit", "masked"), function(id) {
    old <- observe(ledgr_run_open(s, id))
    text <- ledgr_run_strategy(s, id)
    recovered <- ledgr_run_strategy(s, id, trust = TRUE)
    fn <- recovered$strategy_function
    repeat_run <- attempt(fn, id, recovered$strategy_schedule, recovered$strategy_params)
    fresh <- attempt(fn, paste0(id, "-new"), recovered$strategy_schedule, recovered$strategy_params)
    info <- ledgr_run_list(s)
    data.frame(id, version, inspected = text$hash_verified && is.null(text$strategy_function),
               tier_warning = length(text$warnings) > 0L, old = old$qty, reused = repeat_run$qty, fresh = fresh$qty,
               status = paste(info$status[info$run_id == paste0(id, "-new")], collapse = ""),
               same_source = if (!is.null(fresh$hash)) identical(old$source, fresh$source) else NA,
               same_config = if (!is.null(fresh$hash)) identical(old$hash, fresh$hash) else NA,
               same_results = if (!is.null(fresh$hash)) identical(old$evidence, fresh$evidence) else NA)
  }), stage)
}
ledgr_snapshot_close(s)
