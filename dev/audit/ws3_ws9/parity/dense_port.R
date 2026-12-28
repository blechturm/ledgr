# Parity port, dense lane: run the recorded recipes on an installed build
# through public readers and list every difference from the recorded oracle.
#
# Usage: Rscript --vanilla dev/audit/ws3_ws9/parity/dense_port.R <ledgr library> <repository root> <out dir> [recorded]
#
# The recorded lane (dev/bench/peer_benchmark/dense/check.R) loads the package
# from source and reads tables that no longer exist; it is left as recorded.
# This port sources its recipes.R unchanged, runs the nine cases on the
# installed build, and compares with oracles/20261030-pre-ws4/<case>/native.rds.
# It lists; it does not gate and accepts nothing. Attribution of each
# difference to a decision is a separate step. Serial, disposable stores in
# tempdir(), under a minute. Writes, with <b> the build:
#   dense_port_<b>_runs.csv         one row per case: did it run, fills, equity
#   dense_port_<b>.csv              one row per comparison, table and column
#   dense_port_<b>_kinds.csv        the same, one row per kind of difference
#   dense_port_<b>_stages.csv       diagnostic rows by stage, both sides
#   dense_port_<b>_conditions.csv   warnings signalled, both sides

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 3L)
lib <- normalizePath(a[[1L]], winslash = "/"); root <- normalizePath(a[[2L]], winslash = "/"); out_dir <- a[[3L]]
stopifnot(dir.exists(out_dir))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
dense <- file.path(root, "dev/bench/peer_benchmark/dense")
source(file.path(dense, "recipes.R"), local = globalenv())
# The one recipe repair. The recorded historical strategy is a factory whose
# body reads ctx[[fast_id]] and ctx[[slow_id]] from the factory's frame;
# strategy admission refuses that as captured user data (ledgr_strategy_tier3).
# Same body with the two feature names written out; the recipes always pass
# "fast" and "slow". Pass `recorded` as a fourth argument to run it unrepaired.
recipe_repair <- if ("recorded" %in% a) "" else "historical strategy: feature names written out"
if (nzchar(recipe_repair)) dense_historical_strategy <- function(fast_id, slow_id) {
  stopifnot(identical(fast_id, "fast"), identical(slow_id, "slow"))
  function(ctx, params) {
    targets <- ctx$hold()
    instruments <- ctx$universe
    fast <- ctx$fast
    slow <- ctx$slow
    current_above <- is.finite(fast) & is.finite(slow) & fast > slow
    cross_up <- current_above & !ctx$state$above
    cross_down <- !current_above & ctx$state$above
    if (any(cross_up)) targets[instruments[cross_up]] <- 1
    if (any(cross_down)) targets[instruments[cross_down]] <- 0
    ledgr_strategy_result(targets, above = current_above)
  }
}
attempt <- function(expr) tryCatch(expr, error = function(e) structure(paste0(class(e)[[1L]], ": ", conditionMessage(e)), class = "refused"))
refused <- function(x) inherits(x, "refused")

# One case on the installed build. Mirrors the recorded dense_run() where the
# public surface still allows it; every reader is attempted separately.
run_case <- function(label, case) {
  fixture <- attempt(dense_fixture(case))
  if (refused(fixture)) return(list(stage = "fixture", error = fixture))
  path <- tempfile(fileext = ".duckdb")
  snapshot <- attempt(ledgr_snapshot_from_df(fixture$bars, db_path = path, snapshot_id = paste0("native_", label),
    facts = fixture$facts, price_basis = "split_adjusted"))
  if (refused(snapshot)) return(list(stage = "snapshot", error = snapshot))
  on.exit(try(ledgr_snapshot_close(snapshot), silent = TRUE), add = TRUE)
  experiment <- attempt(ledgr_experiment(snapshot, fixture$strategy, features = fixture$features,
    opening = fixture$opening, cost_model = fixture$cost, risk_chain = ledgr_risk_none(),
    asset_state = fixture$asset_state, universe = if (case$facts) ledgr_universe_members("u") else NULL))
  if (refused(experiment)) return(list(stage = "experiment", error = experiment))
  warnings <- list()
  bt <- attempt(withCallingHandlers(ledgr_run(experiment, run_id = paste0("native_", label), seed = 20260530L),
    warning = function(w) {
      warnings[[length(warnings) + 1L]] <<- data.frame(classes = paste(class(w), collapse = ";"), message = conditionMessage(w))
      invokeRestart("muffleWarning")
    }))
  if (refused(bt)) return(list(stage = "run", error = bt))
  on.exit(try(close(bt), silent = TRUE), add = TRUE)
  read <- function(what) attempt(as.data.frame(ledgr_results(bt, what)))
  tables <- list(fills = read("fills"), trades = read("trades"), equity_curve = read("equity"),
    ledger_events = read("ledger"), run_diagnostics = read("diagnostics"))
  tables$conditions <- if (length(warnings)) do.call(rbind, warnings) else data.frame(classes = character(), message = character())
  rebuilt <- attempt({
    con <- ledgr_db_init(bt$db_path)
    on.exit(try(DBI::dbDisconnect(con), silent = TRUE), add = TRUE)
    ledgr_state_reconstruct(bt$run_id, con)
  })
  if (refused(rebuilt)) tables$rebuilt <- rebuilt else for (n in names(rebuilt)) tables[[paste0("rebuilt_", n)]] <- as.data.frame(rebuilt[[n]])
  list(stage = "done", tables = tables)
}

# Values compared exactly. Times are compared as seconds, everything else by
# its own type when the types agree and as text when they do not.
comparable <- function(x) {
  if (inherits(x, "POSIXct")) return(as.numeric(x))
  if (is.list(x)) return(vapply(x, function(v) paste(format(v, digits = 17L), collapse = ";"), ""))
  if (is.factor(x)) return(as.character(x))
  x
}
time_like <- function(x) inherits(x, "POSIXct") || (is.character(x) && all(grepl("^\\d{4}-\\d{2}-\\d{2}", x[!is.na(x)])) && any(!is.na(x)))
as_seconds <- function(x) if (inherits(x, "POSIXct")) as.numeric(x) else
  as.numeric(as.POSIXct(sub("Z$", "", sub("T", " ", x)), tz = "UTC", tryFormats = c("%Y-%m-%d %H:%M:%OS", "%Y-%m-%d")))
show <- function(x) if (is.numeric(x)) format(x, digits = 17L) else as.character(x)
compare_table <- function(case, table, oracle, now) {
  row <- function(column, status, ...) data.frame(case = case, table = table, column = column, status = status,
    rows_oracle = if (is.data.frame(oracle)) nrow(oracle) else NA_integer_, rows_now = if (is.data.frame(now)) nrow(now) else NA_integer_,
    ..., stringsAsFactors = FALSE)
  blank <- list(differing = NA_integer_, max_abs = NA_real_, first_row = NA_integer_, oracle_value = NA_character_, now_value = NA_character_)
  if (is.null(now)) return(do.call(row, c(list("", "no counterpart read on this build"), blank)))
  if (refused(now)) return(do.call(row, c(list("", "reader refuses"), replace(blank, "now_value", substr(unclass(now), 1L, 200L)))))
  if (is.null(oracle)) return(do.call(row, c(list("", "not in the oracle"), blank)))
  out <- list()
  for (column in setdiff(names(oracle), names(now))) out[[length(out) + 1L]] <- do.call(row, c(list(column, "column only in the oracle"), blank))
  for (column in setdiff(names(now), names(oracle))) out[[length(out) + 1L]] <- do.call(row, c(list(column, "column only on this build"), blank))
  n <- min(nrow(oracle), nrow(now))
  if (nrow(oracle) != nrow(now)) out[[length(out) + 1L]] <- do.call(row, c(list("", "row count differs"), blank))
  for (column in intersect(names(oracle), names(now))) {
    x <- oracle[[column]][seq_len(n)]; y <- now[[column]][seq_len(n)]
    if (time_like(x) && time_like(y)) { x <- as_seconds(x); y <- as_seconds(y) } else { x <- comparable(x); y <- comparable(y) }
    numeric <- is.numeric(x) && is.numeric(y)
    if (!identical(class(x), class(y)) && !numeric) { x <- as.character(x); y <- as.character(y) }
    equal <- function(u, v) (is.na(u) & is.na(v)) | (!is.na(u) & !is.na(v) & u == v)
    same <- equal(x, y)
    if (all(same)) { out[[length(out) + 1L]] <- do.call(row, c(list(column, "same"), replace(blank, "differing", 0L))); next }
    i <- which(!same)[[1L]]
    # The oracle's prices were stored at eight decimals; say so when that is
    # the whole difference in a column.
    status <- if (numeric && all(equal(x, round(y, 8L)))) "values differ; equal once this build's are rounded to 8 decimals" else "values differ"
    out[[length(out) + 1L]] <- row(column, status, differing = sum(!same),
      max_abs = if (numeric) suppressWarnings(max(abs(x - y)[!same], na.rm = TRUE)) else NA_real_,
      first_row = i, oracle_value = show(x[[i]]), now_value = show(y[[i]]))
  }
  do.call(rbind, out)
}
# Instrument decisions, keyed by decision time and instrument. Row order and
# sequence numbers changed with the diagnostic codec; the key did not.
decisions <- function(d) {
  if (!is.data.frame(d) || nrow(d) == 0L) return(NULL)
  d <- d[d$stage == "decision" & !is.na(d$instrument_id) & nzchar(as.character(d$instrument_id)), , drop = FALSE]
  d$key <- paste(as_seconds(d$decision_ts_utc), d$instrument_id)
  d[order(d$key, method = "radix"), , drop = FALSE]
}
stage_counts <- function(case, side, d) {
  if (!is.data.frame(d) || nrow(d) == 0L) return(data.frame(case = case, side = side, stage = "(no rows)", outcome = "", reason_code = "", rows = 0L))
  n <- as.data.frame(table(stage = d$stage, outcome = d$outcome, reason_code = d$reason_code), stringsAsFactors = FALSE)
  n <- n[n$Freq > 0L, ]
  data.frame(case = case, side = side, stage = n$stage, outcome = n$outcome, reason_code = n$reason_code, rows = n$Freq)
}
compare_case <- function(tag, oracle, now) {
  out <- list()
  for (table in setdiff(union(names(oracle), names(now)), "run_diagnostics")) {
    out[[length(out) + 1L]] <- if (table %in% c("runs", "run_provenance", "run_completion", "strategy_state")) {
      compare_table(tag, table, oracle[[table]], NULL)
    } else if (table == "rebuilt") compare_table(tag, "rebuilt_*", oracle$rebuilt_positions, now$rebuilt)
    else compare_table(tag, table, oracle[[table]], now[[table]])
  }
  o <- decisions(oracle$run_diagnostics); n <- decisions(now$run_diagnostics)
  label <- "run_diagnostics, instrument decisions by time and instrument"
  if (is.null(o) || is.null(n)) {
    out[[length(out) + 1L]] <- data.frame(case = tag, table = label, column = "",
      status = if (is.null(o)) "no decision rows in the oracle" else "no decision rows on this build",
      rows_oracle = if (is.null(o)) 0L else nrow(o), rows_now = if (is.null(n)) 0L else nrow(n),
      differing = NA_integer_, max_abs = NA_real_, first_row = NA_integer_, oracle_value = NA_character_, now_value = NA_character_)
  } else {
    both <- intersect(o$key, n$key)
    if (length(both) < nrow(o) || length(both) < nrow(n)) out[[length(out) + 1L]] <- data.frame(case = tag, table = label, column = "",
      status = sprintf("keys differ: %d only in the oracle, %d only on this build", nrow(o) - length(both), nrow(n) - length(both)),
      rows_oracle = nrow(o), rows_now = nrow(n), differing = NA_integer_, max_abs = NA_real_, first_row = NA_integer_,
      oracle_value = NA_character_, now_value = NA_character_)
    drop <- c("key", "diagnostic_seq", "run_id")
    out[[length(out) + 1L]] <- compare_table(tag, label, o[match(both, o$key), setdiff(names(o), drop), drop = FALSE],
      n[match(both, n$key), setdiff(names(n), drop), drop = FALSE])
  }
  do.call(rbind, out)
}

cases <- dense_cases()
oracle_of <- function(label) readRDS(file.path(dense, "oracles/20261030-pre-ws4", label, "native.rds"))$tables
rows <- list(); runs <- list(); stages <- list(); conditions <- list()
for (label in names(cases)) {
  result <- run_case(label, cases[[label]])
  oracle <- oracle_of(label)
  if (result$stage != "done") {
    runs[[label]] <- data.frame(case = label, outcome = paste("stops at", result$stage), detail = substr(unclass(result$error), 1L, 300L),
      fills_oracle = nrow(oracle$fills), fills_now = NA_integer_, final_equity_oracle = show(utils::tail(oracle$equity_curve$equity, 1L)),
      final_equity_now = NA_character_, stringsAsFactors = FALSE)
    cat(label, ": stops at ", result$stage, "\n", sep = "")
    next
  }
  now <- result$tables
  count <- function(x) if (is.data.frame(x)) nrow(x) else NA_integer_
  equity_now <- if (is.data.frame(now$equity_curve)) show(utils::tail(now$equity_curve$equity, 1L)) else NA_character_
  runs[[label]] <- data.frame(case = label, outcome = "ran", detail = "", fills_oracle = nrow(oracle$fills), fills_now = count(now$fills),
    final_equity_oracle = show(utils::tail(oracle$equity_curve$equity, 1L)), final_equity_now = equity_now, stringsAsFactors = FALSE)
  rows[[length(rows) + 1L]] <- compare_case(label, oracle, now)
  # The dense arms no longer have their own execution mode. Their recipe is
  # also compared with the facts arm's oracle of the same pair.
  if (grepl("^historical_.*_dense$", label)) {
    pair <- sub("_dense$", "_facts", label)
    rows[[length(rows) + 1L]] <- compare_case(paste(label, "against the", pair, "oracle"), oracle_of(pair), now)
  }
  stages[[length(stages) + 1L]] <- rbind(stage_counts(label, "oracle", oracle$run_diagnostics), stage_counts(label, "this build", now$run_diagnostics))
  side <- function(name, x) if (nrow(x)) data.frame(case = label, side = name, classes = x$classes, message = x$message) else NULL
  conditions[[length(conditions) + 1L]] <- rbind(side("oracle", oracle$conditions), side("this build", now$conditions))
  cat(label, ": ran\n", sep = "")
}
write <- function(x, suffix) {
  if (is.null(x) || nrow(x) == 0L) return(invisible(NULL))
  x$build <- build
  utils::write.csv(x, file.path(out_dir, sprintf("dense_port_%s%s.csv", build, suffix)), row.names = FALSE, fileEncoding = "UTF-8")
}
runs <- do.call(rbind, runs); rows <- if (length(rows)) do.call(rbind, rows) else data.frame()
runs$recipe_repair <- ifelse(grepl("^historical", runs$case), recipe_repair, "")
write(runs, "_runs"); write(rows, ""); write(do.call(rbind, stages), "_stages"); write(do.call(rbind, conditions), "_conditions")
# One row per kind of difference: what differs, in how many comparisons.
if (nrow(rows)) {
  open <- rows[rows$status != "same", ]
  key <- paste(open$table, open$column, open$status, sep = "\r")
  write(do.call(rbind, lapply(split(open, factor(key, levels = unique(key))), function(x) data.frame(
    table = x$table[[1L]], column = x$column[[1L]], status = x$status[[1L]], comparisons = nrow(x),
    which = if (nrow(x) == length(unique(rows$case))) "all" else paste(x$case, collapse = "; "),
    max_abs = if (all(is.na(x$max_abs))) NA_real_ else max(x$max_abs, na.rm = TRUE),
    example_oracle = x$oracle_value[[1L]], example_now = x$now_value[[1L]], stringsAsFactors = FALSE))), "_kinds")
}
print(runs[c("case", "outcome", "fills_oracle", "fills_now", "final_equity_oracle", "final_equity_now")], row.names = FALSE, right = FALSE)
if (any(nzchar(runs$detail))) print(runs[nzchar(runs$detail), c("case", "detail")], row.names = FALSE, right = FALSE)
if (nrow(rows)) print(as.data.frame(table(status = sub("keys differ.*", "keys differ", rows$status))), row.names = FALSE)
