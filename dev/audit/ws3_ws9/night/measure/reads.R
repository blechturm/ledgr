# Single-process commands: usage in codex_report_prep_28.md.
# Timed manifest requires kind = trading/stopped/noaction/heldout, identity metadata and an answers sidecar.
source("dev/audit/ws3_ws9/night/measure/common.R")
source("dev/audit/ws3_ws9/protocol_draft/ws3-integrated-1/workloads.R")
source("dev/audit/cut58/ws114/fixtures.R")
p28_start <- function(lib, scratch) {
  .libPaths(c(lib, file.path(dirname(lib), "lib-duckdb-2.0.0"), .libPaths()))
  measure_build(lib, "5bec69a3e7e5846789bbb221d46d12dae865450d", "2.0.0")
  stopifnot(identical(as.character(utils::packageVersion("TTR")), "0.24.4"))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = "0"); options(ledgr.debug = FALSE)
  suppressPackageStartupMessages(library(ledgr))
  stopifnot(requireNamespace("ps", quietly = TRUE), requireNamespace("digest", quietly = TRUE))
  measure_scratch(scratch) }
p28_peak <- function() { x <- ps::ps_memory_info()[c("peak_wset", "peak_pagefile")]; p28_peak_check(x); x }
p28_peak_check <- function(x) {
  stopifnot(identical(names(x), c("peak_wset", "peak_pagefile")), length(x) == 2L,
    all(vapply(x, function(v) is.numeric(v) && length(v) == 1L && is.finite(v) && v > 0, TRUE)))
}
p28_manifest_check <- function(m) {
  bad <- function(x) is.function(x) || is.environment(x) ||
    (is.list(x) && any(vapply(x, bad, TRUE))) || (!is.null(attributes(x)) && any(vapply(attributes(x), bad, TRUE)))
  if (bad(m)) stop("Callbacks/environments are forbidden anywhere in timed manifests")
  p28_kind(m$kind)
  if (!is.null(m$experiment)) stop("Count callbacks are forbidden in timed manifests")
}
p28_kind <- function(x) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !x %in% c("trading", "stopped", "noaction", "heldout"))
    stop("A single declared kind is required: trading, stopped, noaction or heldout") }
p28_csv <- function(x, path) {
  write.csv(x, path, row.names = FALSE); y <- measure_read(path, read.csv(path, check.names = FALSE))
  stopifnot(file_test("-f", path), identical(dim(x), dim(y)), identical(names(x), names(y)))
}
p28_history_axis <- function(d, instrument) d$ts_utc[d$stage == "decision" & d$instrument_id == instrument]
p28_equal <- function(x, y, label) { if (!identical(x, y)) stop("Part28 mismatch: ", label); invisible(TRUE) }
p28_clock <- function(f) { t <- as.numeric(Sys.time()); value <- f(); list(value = value, seconds = as.numeric(Sys.time()) - t) }
p28_copy <- function(m, scratch, timed = TRUE) {
  path <- file.path(scratch, "reader.duckdb")
  if (file.exists(path) || !file.copy(m$db_path, path)) stop("A new store copy is required")
  s <- ledgr_snapshot_open(path, m$snapshot_id, verify = TRUE)
  p28_equal(ledgr_snapshot_info(s)$snapshot_hash[[1L]], m$root, "input sealed root")
  opening <- if (timed) p28_clock(function() ledgr_run_open(s, m$run_id)) else list(value = ledgr_run_open(s, m$run_id), seconds = NULL)
  list(snapshot = s, bt = opening$value, path = path, terminal_validation_opening = opening$seconds)
}
p28_surfaces <- c("overview", "completion", "valuation", "actions", "sizing",
                  "diagnostics", "point", "history", "successive", "fills", "equity", "ledger")
p28_read <- function(bt, surface, m) {
  if (surface %in% c("overview", "completion", "valuation", "actions", "sizing"))
    return(summary(bt, what = surface))
  if (surface == "point") return(ledgr_run_explain(bt, m$instrument, m$point))
  if (surface == "history") return(ledgr_run_explain(bt, m$instrument))
  if (surface == "successive") return(lapply(m$points, function(t) ledgr_run_explain(bt, m$instrument, t)))
  ledgr_results(bt, surface)
}
p28_expected <- function(m, surface) {
  if (!is.null(m$answers)) m <- c(m[setdiff(names(m), "answers")], measure_read_rds(m$answers)[c("overview", "metrics", "tables", "history", "reference")])
  p28_equal(m$history$ts_utc, p28_history_axis(m$tables$diagnostics, m$instrument), "history decision coverage")
  if (surface == "overview") return(m$overview)
  if (surface %in% c("completion", "valuation", "actions", "sizing")) return(m$overview[[surface]])
  if (surface == "point") return(m$history[m$history$ts_utc == m$point, , drop = FALSE])
  if (surface == "history") return(m$history)
  if (surface == "successive") return(lapply(m$points, function(t) m$history[m$history$ts_utc == t, , drop = FALSE]))
  m$tables[[surface]]
}
p28_oracle <- function(s, bt, bars, kind, input_digest) {
  tables <- lapply(c("fills", "equity", "ledger", "diagnostics", "returns", "trades"),
                   function(k) ledgr_results(bt, k))
  names(tables) <- c("fills", "equity", "ledger", "diagnostics", "returns", "trades")
  overview <- summary(bt)
  metrics <- ledgr_compute_metrics(bt)
  p28_equal(overview$metrics, metrics, "overview metrics with attributes")
  instrument <- sort(unique(bars$instrument_id), method = "radix")[[1L]]
  history <- ledgr_run_explain(bt, instrument)
  stopifnot(nrow(history) > 0L)
  axis <- sort(unique(as.double(bars$ts_utc)))
  m <- list(db_path = bt$db_path, snapshot_id = ledgr_snapshot_info(s)$snapshot_id[[1L]],
    run_id = bt$run_id, axis = axis, universe = sort(unique(bars$instrument_id), method = "radix"), instrument = instrument, point = history$ts_utc[[1L]],
    points = head(history$ts_utc, 3L), overview = overview, metrics = metrics,
    tables = tables, history = history, input_digest = input_digest, kind = kind,
    root = ledgr_snapshot_info(s)$snapshot_hash[[1L]], build = "5bec69a3e7e5846789bbb221d46d12dae865450d",
    reference = list(list = ledgr_run_list(s), info = ledgr_run_info(s, bt$run_id)))
  if (kind == "trading") ws3_work(list(fills = as.data.frame(tables$fills),
    equity = as.data.frame(tables$equity), final_equity = tail(tables$equity$equity, 1L)), axis)
  if (kind == "noaction") stopifnot(nrow(tables$fills) == 0L, all(history$execution_outcome == "no_action"))
  if (kind == "stopped") stopifnot(overview$completion$status == "INCOMPLETE")
  m
}
p28_build <- function(shape, kind, scratch) {
  stopifnot(kind %in% c("trading", "noaction", "stopped"))
  path <- file.path(scratch, "source.duckdb")
  if (file.exists(path)) stop("Build requires a new store")
  bars <- ws3_bars(shape)
  if (kind == "stopped") {
    prices <- list(AAA = c(10, 12, 14, NA, 20, 18, 16, 11, 9, 8))
    s <- ws114_snapshot(prices, path, "input")
    bars <- ws114_constant_bars(prices); bars$ts_utc <- bars$ts_utc + 16 * 3600
    bars <- bars[!is.na(bars$close), ]
    ex <- ledgr_experiment(s, function(ctx, params) ctx$hold(),
      opening = ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  } else {
    s <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "input", price_basis = "split_adjusted")
    features <- ledgr_feature_map(fast = ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
      slow = ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L))
    strategy <- if (kind == "trading") ws3_transition else function(ctx, params) ctx$hold()
    ex <- ledgr_experiment(s, strategy, features = features, opening = ledgr_opening(1e7),
      asset_state = list(above = FALSE, usable = FALSE), cost_model = ledgr_cost_zero(), risk_chain = ledgr_risk_none())
  }
  ledgr_snapshot_close(s)
  s <- ledgr_snapshot_open(path, "input", verify = TRUE)
  on.exit(ledgr_snapshot_close(s), add = TRUE)
  bt <- ledgr_run(ex, run_id = "read_book")
  on.exit(close(bt), add = TRUE)
  p28_oracle(s, bt, bars, kind, ws3_input_digest(bars))
}
p28_check <- function(x) {
  p28_kind(x$kind)
  p28_peak_check(x$cold_peak)
  if (x$surface == "history") p28_equal(x$cold$ts_utc, x$decision_axis, "history decision coverage")
  if (x$kind %in% c("stopped", "noaction")) stopifnot(identical(names(x$control_clocks),
    c("terminal_validation_opening", "first_read_after_terminal_validation")), length(x$control_clocks) == 2L,
    all(is.finite(x$control_clocks)), all(x$control_clocks >= 0))
  if (x$kind %in% c("stopped", "noaction")) p28_equal(unname(x$control_clocks[2L]), unname(x$seconds[1L]), "first-read duration copies")
  stopifnot(x$surface %in% p28_surfaces, is.character(x$input_digest), nzchar(x$input_digest),
    identical(x$build, "5bec69a3e7e5846789bbb221d46d12dae865450d"),
    length(x$seconds) == 2L, all(is.finite(x$seconds)), all(x$seconds >= 0))
  p28_equal(x$cold, x$expected, "cold/full public projection")
  p28_equal(x$repeat_value, x$cold, "repeat/cold")
}
p28_faults <- function(x, checker, fields, out) {
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  rows <- lapply(fields, function(field) {
    bad <- x; if (!is.null(bad[[field]])) bad[[field]] <- structure(bad[[field]], planted_defect = TRUE)
    if (field %in% c("seconds", "cold_peak", "peak")) bad[[field]][[1L]] <- NA_real_
    if (field == "build") bad[[field]] <- "wrong-build"; if (field == "input_digest") bad[[field]] <- ""
    if (field == "statements") bad[[field]] <- data.frame(surface = x$surface,
      operation = "planted-operation", statement = "", returned_rows = 0L)
    if (field == "surface") bad[[field]] <- "unknown-surface"; if (field == "n") bad[[field]] <- -1L
    if (field == "proofs" || field == "decoded_rows") bad[[field]] <- 0L
    if (field == "cash") bad$raw_answer$cash$cash[[1L]] <- bad$raw_answer$cash$cash[[1L]] + 1
    if (field == "pnl") bad$raw_answer$pnl$realized_pnl[[1L]] <- bad$raw_answer$pnl$realized_pnl[[1L]] + 1
    if (field == "positions") bad$raw_answer$positions$qty[[1L]] <- bad$raw_answer$positions$qty[[1L]] + 1
    saveRDS(bad, file.path(out, paste0(field, ".rds")))
    err <- tryCatch({ checker(bad); NULL }, error = identity)
    if (is.null(err)) stop("Planted defect accepted: ", field)
    data.frame(field = field, refused = TRUE, message = conditionMessage(err))
  })
  do.call(rbind, rows)
}
p28_lifecycle_check <- function(x) {
  stopifnot(identical(names(x$seconds), c("preparation", "feature_probe", "durable_results", "reopening")),
    all(is.finite(x$seconds)), all(x$seconds >= 0), nzchar(x$input_digest),
    identical(x$build, "5bec69a3e7e5846789bbb221d46d12dae865450d"))
  p28_equal(x$live, x$reopened, "lifecycle persisted results")
  book <- x$live$tables
  ws3_work(list(fills = as.data.frame(book$fills), equity = as.data.frame(book$equity),
    final_equity = tail(book$equity$equity, 1L)), x$axis)
}
p28_lifecycle <- function(input, scratch) {
  path <- file.path(scratch, "lifecycle.duckdb")
  if (file.exists(path)) stop("A new lifecycle store is required")
  prepared <- p28_clock(function() {
    data <- measure_read_rds(input)
    s <- if (!is.null(data$snapshot)) data$snapshot(path) else
      ledgr_snapshot_from_df(data$bars, db_path = path, snapshot_id = "lifecycle", price_basis = "split_adjusted")
    ledgr_snapshot_close(s)
    list(data = data, s = ledgr_snapshot_open(path, "lifecycle", verify = TRUE))
  })
  data <- prepared$value$data; s <- prepared$value$s
  on.exit(ledgr_snapshot_close(s), add = TRUE)
  features <- p28_clock(function() {
    ex <- data$experiment(s)
    list(ex = ex, payload = ledgr_precompute_features(ex, data$grid))
  })
  read_all <- function(b) list(summary = summary(b), tables = setNames(lapply(
    c("fills", "equity", "ledger", "diagnostics", "trades", "returns"), function(k) ledgr_results(b, k)),
    c("fills", "equity", "ledger", "diagnostics", "trades", "returns")))
  durable <- p28_clock(function() {
    b <- ledgr_run(features$value$ex, params = data$params, run_id = "lifecycle")
    on.exit(close(b)); read_all(b)
  })
  ledgr_snapshot_close(s)
  reopened <- p28_clock(function() {
    s <- ledgr_snapshot_open(path, "lifecycle", verify = TRUE); on.exit(ledgr_snapshot_close(s))
    b <- ledgr_run_open(s, "lifecycle"); on.exit(close(b), add = TRUE); read_all(b)
  })
  list(live = durable$value, reopened = reopened$value, axis = sort(unique(as.double(data$bars$ts_utc))),
    input_digest = ws3_input_digest(data$bars), build = "5bec69a3e7e5846789bbb221d46d12dae865450d",
    seconds = c(preparation = prepared$seconds, feature_probe = features$seconds,
      durable_results = durable$seconds, reopening = reopened$seconds))
}
p28_main <- function(a) {
  stopifnot(length(a) == 6L)
  mode <- a[[1L]]; stopifnot(mode == "check" || !file.exists(a[[6L]])); p28_start(a[[2L]], a[[5L]])
  if (mode == "build") {
    x <- p28_clock(function() p28_build(a[[3L]], a[[4L]], a[[5L]]))
    keys <- c("overview", "metrics", "tables", "history", "reference")
    answers <- paste0(a[[6L]], ".answers.rds"); saveRDS(x$value[keys], answers)
    x$value[keys] <- NULL; x$value$answers <- answers
    measure_publish(x$value, a[[6L]]); cat("BUILD seconds", x$seconds, "\n"); return(invisible(NULL))
  }
  if (mode == "check") {
    x <- measure_read_rds(a[[3L]], verify_digest = TRUE)
    checker <- if (!is.null(x$live)) p28_lifecycle_check else p28_check
    checker(x)
    fields <- if (!is.null(x$live)) c("reopened", "seconds", "build", "input_digest", "axis") else
      c("cold", "repeat_value", "expected", "seconds", "cold_peak", "build", "input_digest", "surface")
    rows <- p28_faults(x, checker, fields,
                       file.path(a[[5L]], "planted"))
    write.csv(rows, a[[6L]], row.names = FALSE); return(invisible(NULL))
  }
  if (mode == "lifecycle") {
    x <- p28_lifecycle(a[[3L]], a[[5L]]); p28_lifecycle_check(x)
    p28_csv(data.frame(clock = names(x$seconds), seconds = unname(x$seconds)), paste0(a[[6L]], ".csv"))
    measure_publish(x, a[[6L]])
    return(invisible(NULL))
  }
  stopifnot(mode == "read", a[[4L]] %in% p28_surfaces, !file.exists(a[[6L]]))
  m <- measure_read_rds(a[[3L]]); p28_manifest_check(m); h <- p28_copy(m, a[[5L]])
  on.exit(ledgr_snapshot_close(h$snapshot), add = TRUE); on.exit(close(h$bt), add = TRUE)
  cold <- p28_clock(function() p28_read(h$bt, a[[4L]], m))
  peak <- p28_peak() # before the repeat, oracle loading or comparison
  again <- p28_clock(function() p28_read(h$bt, a[[4L]], m))
  m <- c(m[setdiff(names(m), "answers")], measure_read_rds(m$answers)[c("overview", "metrics", "tables", "history", "reference")])
  x <- list(surface = a[[4L]], kind = m$kind, input_digest = m$input_digest, build = m$build,
    seconds = c(cold = cold$seconds, repeated = again$seconds), cold_peak = peak,
    cold = cold$value, repeat_value = again$value, expected = p28_expected(m, a[[4L]]))
  x$decision_axis <- p28_history_axis(p28_expected(m, "diagnostics"), m$instrument)
  if (m$kind %in% c("stopped", "noaction")) x$control_clocks <- c(
    terminal_validation_opening = h$terminal_validation_opening, first_read_after_terminal_validation = cold$seconds)
  if (!is.null(x$control_clocks)) names(x$seconds)[1L] <- "first_read_after_terminal_validation"
  p28_check(x)
  if (!is.null(x$control_clocks)) p28_csv(data.frame(clock = names(x$control_clocks), seconds = unname(x$control_clocks)),
    paste0(a[[6L]], ".control-clocks.csv"))
  row <- data.frame(surface = x$surface, cold = x$seconds[[1L]], repeated = x$seconds[[2L]],
    peak_wset = peak[[1L]], peak_pagefile = peak[[2L]], rows = if (is.data.frame(x$cold)) nrow(x$cold) else length(x$cold),
    output_bytes = as.numeric(object.size(x$cold)), store_bytes = file.size(h$path))
  if (!is.null(x$control_clocks)) { names(row)[2L] <- names(x$control_clocks)[2L]; row$terminal_validation_opening <- h$terminal_validation_opening }
  p28_csv(row, paste0(a[[6L]], ".csv")); measure_publish(x, a[[6L]])
}
if (sys.nframe() == 0L) p28_main(commandArgs(TRUE))
