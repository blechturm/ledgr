# Cut 58 WS119 (LDG-3439) acceptances 2 and 3: the read boundary.
#
#   Rscript read_boundary.R <base lib> <candidate lib> <out dir> <work dir> [--cost]
#
# Each library is measured in its own process (mode `measure`). Counters are
# the Round 3 hooks (dev/audit/ws11a/round3/probes/common.R: connection opens,
# backtest reads, binds, proofs, rehashes, decoder entries and rows, full
# validations, strategy calls) plus the query boundary itself: every
# DBI::dbConnect and every DBI call that sends SQL or touches a table, with
# its statement (helpers.R). After every read the store file is renamed away
# and back; the rename succeeds only when the read released its handle.
# Fixtures are the LDG-3427 ones (dev/audit/cut58/ws114/fixtures.R), live (the
# handle ledgr_run() returned) and reopened (a fresh handle per call, cold
# then warm, as ws114/controls.R counts them), plus a store without its
# run_completion row, a damaged zero-refusal copy and a walk-forward session.
# Mode `control` plants forbidden reads on the candidate and shows each gate
# catches its plant. Mode `gate` compares the candidate with the base run and
# with the committed LDG-3427 counts (ws114/base/reads.csv) and writes the
# gates; costs are written, not gated. --cost adds the Cut 55 1,000-candidate
# walk-forward (dev/bench/timing/protocols/cut56-assembly/workloads.R) for the
# eager comparison's build time and size.
helpers <- file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE),
                                                                       value = TRUE)[[1L]]), winslash = "/")), "helpers.R")
source(helpers)
args <- commandArgs(TRUE)

ws119_rb_setup <- function(lib) {
  ws119_use_lib(lib)
  source(file.path(ws119_repo(), "dev", "audit", "ws11a", "round3", "probes", "common.R"), local = globalenv())
  source(file.path(ws119_repo(), "dev", "audit", "cut58", "ws114", "fixtures.R"), local = globalenv())
  install_counters()
  ws119_install_dbi_trace()
}

# One measured call: Round 3 counters, DBI boundary, time, memory, size and
# whether the store could be renamed afterwards.
ws119_measure <- function(fixture, path, call, pass, expr, db, env = parent.frame(), rows_used = NULL) {
  code <- substitute(expr)
  reset_counts()
  ws119_dbi_reset()
  g0 <- gc(reset = TRUE)
  t0 <- proc.time()[["elapsed"]]
  printed <- utils::capture.output(res <- tryCatch(withVisible(eval(code, env)),
                                                   error = function(e) list(value = e, visible = NA)))
  elapsed <- proc.time()[["elapsed"]] - t0
  g1 <- gc()
  counters <- snapshot_counts()
  dbi <- ws119_dbi_counts()
  tables <- ws119_sql_tables(ws119_dbi$log$sql)
  value <- res$value
  err <- inherits(value, "error")
  used <- if (err) NA_real_ else if (is.function(rows_used)) rows_used(value) else if (is.data.frame(value)) nrow(value) else NA_real_
  data.frame(fixture = fixture, path = path, call = call, pass = pass, t(counters), t(dbi),
             tables = paste(tables, collapse = " "), released = if (is.null(db)) NA else ws119_released(db),
             elapsed_s = round(elapsed, 4), peak_mb = round(sum(g1[, 6]) - sum(g0[, 2]), 2),
             bytes = if (err) NA_real_ else as.numeric(utils::object.size(value)),
             rows_used = used, printed_lines = length(printed),
             outcome = if (err) paste("ERROR", class(value)[1]) else class(value)[1],
             error_classes = if (err) paste(class(value), collapse = "/") else "",
             stringsAsFactors = FALSE, check.names = FALSE)
}

# ---- Measure (one library) ---------------------------------------------------
ws119_rb_measure <- function(lib, role, out_csv, work, cost = FALSE) {
  ws119_rb_setup(lib)
  ns <- asNamespace("ledgr")
  summary_value <- "what" %in% names(formals(getS3method("summary", "ledgr_backtest")))
  retired <- c(completion = "ledgr_run_completion", valuation = "ledgr_valuation_summary",
               actions = "ledgr_corporate_action_summary")
  focused <- function(bt, what) {
    if (summary_value) return(summary(bt, what = what))
    if (identical(what, "sizing")) return(ns$ledgr_run_sizing_summary(bt))
    get(retired[[what]], envir = ns)(bt)
  }
  completion_rows <- function(v) if (inherits(v, "ledgr_backtest_summary")) v$completion$insufficient_cash_count else
    if (!is.null(v$insufficient_cash_count)) v$insufficient_cash_count else NA_real_
  calls <- c(list(
    "print(bt)" = quote(print(bt)),
    "summary(bt)" = quote(summary(bt)),
    "ledgr_compute_metrics(bt)" = quote(ledgr_compute_metrics(bt)),
    "focused completion" = quote(focused(bt, "completion")),
    "focused valuation" = quote(focused(bt, "valuation")),
    "focused actions" = quote(focused(bt, "actions")),
    "focused sizing" = quote(focused(bt, "sizing"))),
    stats::setNames(lapply(c("equity", "returns", "fills", "trades", "ledger", "diagnostics", "availability",
                             "reconciliation"), function(k) bquote(ledgr_results(bt, .(k)))),
                    sprintf('ledgr_results(bt, "%s")', c("equity", "returns", "fills", "trades", "ledger",
                                                       "diagnostics", "availability", "reconciliation"))))
  rows_for <- function(label) if (label %in% c("focused completion", "summary(bt)")) completion_rows else NULL
  rows <- list()
  add <- function(r) rows[[length(rows) + 1L]] <<- r
  unlink(work, recursive = TRUE)
  dir.create(work, recursive = TRUE)

  # Live: each call twice on the handle ledgr_run() returned, same order on
  # both builds.
  fixtures <- ws114_build_fixtures(file.path(work, "stores"), live = function(name, bt) {
    db <- bt$db_path
    for (label in names(calls)) for (pass in c("first", "again")) {
      add(ws119_measure(name, "live", label, pass, eval(calls[[label]]), db, rows_used = rows_for(label)))
    }
  })
  # Reopened: a fresh handle per call, cold then warm. The process-level
  # verified-snapshot cache is reset first, as ws114/controls.R had it reset
  # before its counts, so the first print(bt) per store rehashes on both.
  ns$ledgr_snapshot_verified_reset()
  for (fx in fixtures) for (label in names(calls)) {
    s <- ledgr_snapshot_open(fx$db_path, fx$snapshot_id)
    bt <- ledgr_run_open(s, fx$run_id)
    for (pass in c("cold", "warm")) add(ws119_measure(fx$name, "reopened", label, pass, eval(calls[[label]]),
                                                      fx$db_path, rows_used = rows_for(label)))
    close(bt)
    ledgr_snapshot_close(s)
  }
  # Offline reprint of a saved overview value (candidate): the store renamed away.
  for (fx in fixtures) {
    s <- ledgr_snapshot_open(fx$db_path, fx$snapshot_id)
    bt <- ledgr_run_open(s, fx$run_id)
    utils::capture.output(saved <- summary(bt))
    close(bt)
    ledgr_snapshot_close(s)
    if (!summary_value) next
    moved <- paste0(fx$db_path, ".offline")
    stopifnot(file.rename(fx$db_path, moved))
    add(ws119_measure(fx$name, "offline", "print(saved summary(bt))", "cold", print(saved), NULL))
    stopifnot(file.rename(moved, fx$db_path))
  }
  # No stored run_completion row: live and reopened.
  ordinary <- fixtures$ordinary
  copy <- file.path(work, "unevidenced.duckdb")
  stopifnot(file.copy(ordinary$db_path, copy))
  s <- ledgr_snapshot_open(copy, ordinary$snapshot_id)
  ex <- ledgr_experiment(s, function(ctx, params) ctx$hold(), opening = ledgr_opening(1000),
                         cost_model = ledgr_cost_zero())
  bt <- ledgr_run(ex, run_id = "unevidenced")
  deleted <- tryCatch({
    con <- DBI::dbConnect(duckdb::duckdb(), dbdir = copy)
    n <- DBI::dbExecute(con, "DELETE FROM run_completion WHERE run_id = 'unevidenced'")
    DBI::dbDisconnect(con, shutdown = TRUE)
    n
  }, error = function(e) conditionMessage(e))
  if (identical(deleted, 1L) || identical(deleted, 1)) {
    for (pass in c("first", "again"))
      add(ws119_measure("no_completion_row", "live", "focused completion", pass, focused(bt, "completion"), copy,
                        rows_used = completion_rows))
  } else {
    add(data.frame(fixture = "no_completion_row", path = "live", call = "focused completion", pass = "first",
                   outcome = paste("SETUP", deleted), stringsAsFactors = FALSE))
  }
  close(bt)
  ledgr_snapshot_close(s)
  for (label in c("focused completion", "summary(bt)", "print(bt)")) {
    s <- ledgr_snapshot_open(copy, ordinary$snapshot_id)
    bt <- ledgr_run_open(s, "unevidenced")
    for (pass in c("cold", "warm")) add(ws119_measure("no_completion_row", "reopened", label, pass,
                                                      eval(calls[[label]]), copy, rows_used = rows_for(label)))
    close(bt)
    ledgr_snapshot_close(s)
  }
  # A stored zero-refusal row whose diagnostics are damaged keeps its
  # corruption refusal (LDG-3427 valuation copy of the ordinary run).
  dcopy <- file.path(work, "zero-refusal-damaged.duckdb")
  stopifnot(file.copy(ordinary$db_path, dcopy))
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = dcopy)
  stopifnot(DBI::dbExecute(con, ws114_damage_cases$valuation$sql) >= 1L)
  DBI::dbDisconnect(con, shutdown = TRUE)
  ns$ledgr_snapshot_verified_reset()
  s <- ledgr_snapshot_open(dcopy, ordinary$snapshot_id, verify = FALSE)
  bt <- ledgr_run_open(s, ordinary$run_id)
  add(ws119_measure("zero_refusal_damaged", "reopened", "focused completion", "cold", focused(bt, "completion"), dcopy))
  close(bt)
  ledgr_snapshot_close(s)

  # Walk-forward session: open (the comparison is built in the constructor),
  # the session list (candidate), live and reopened.
  comparison_log <- new.env()
  comparison_log$calls <- list()
  if (exists("ledgr_walk_forward_candidate_comparison", envir = ns, inherits = FALSE)) {
    original <- get("ledgr_walk_forward_candidate_comparison", envir = ns)
    wrapped <- function(...) {
      before <- nrow(ws119_dbi$log)
      t0 <- proc.time()[["elapsed"]]
      value <- original(...)
      comparison_log$calls[[length(comparison_log$calls) + 1L]] <- c(
        queries = nrow(ws119_dbi$log) - before, seconds = proc.time()[["elapsed"]] - t0,
        rows = nrow(value), bytes = as.numeric(utils::object.size(value)))
      value
    }
    utils::assignInNamespace("ledgr_walk_forward_candidate_comparison", wrapped, ns = "ledgr")
  }
  comparison_row <- function(fixture, path) {
    x <- comparison_log$calls
    if (!length(x)) return(NULL)
    v <- x[[length(x)]]
    data.frame(fixture = fixture, path = path, call = "comparison construction", pass = "inside constructor",
               db_query = v[["queries"]], elapsed_s = round(v[["seconds"]], 4), bytes = v[["bytes"]],
               rows_used = v[["rows"]], outcome = "ledgr_candidate_comparison", stringsAsFactors = FALSE)
  }
  wdb <- file.path(work, "walk.duckdb")
  day <- as.Date("2025-01-06") + c(0:4, 7:11)
  s <- ledgr_snapshot_from_df(bars_df(day, c(100, 100, 102, 104, 106, 106, 106, 104, 102, 100)), db_path = wdb,
                              snapshot_id = "weeks", price_basis = "split_adjusted")
  ex <- ledgr_experiment(s, function(ctx, params) {
    target <- ctx$flat()
    target[] <- params$qty
    target
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)))
  folds <- ledgr_folds_rolling(day[1], day[10] + 1L, train_window = "7 days", test_window = "5 days")
  wf <- ledgr_walk_forward(ex, grid = grid, folds = folds, selection_rule = ledgr_rule_argmax("annualized_return"),
                           seed = 1L)
  invisible(lapply(wf$test_runs, close))
  add(comparison_row("walk", "live"))
  session <- wf$session_id
  if (exists("ledgr_walk_forward_list", envir = ns))
    for (pass in c("first", "again")) add(ws119_measure("walk", "live", "ledgr_walk_forward_list(s)", pass,
                                                        ledgr_walk_forward_list(s), wdb))
  for (pass in c("first", "again")) add(ws119_measure("walk", "live", "ledgr_walk_forward_open(s, id)", pass,
                                                      ledgr_walk_forward_open(s, session), wdb))
  add(comparison_row("walk", "live open"))
  ledgr_snapshot_close(s)
  s <- ledgr_snapshot_open(wdb, "weeks")
  for (pass in c("cold", "warm")) {
    add(ws119_measure("walk", "reopened", "ledgr_walk_forward_open(s, id)", pass, ledgr_walk_forward_open(s, session), wdb))
    add(comparison_row("walk", "reopened"))
  }
  if (exists("ledgr_walk_forward_list", envir = ns))
    for (pass in c("cold", "warm")) add(ws119_measure("walk", "reopened", "ledgr_walk_forward_list(s)", pass,
                                                      ledgr_walk_forward_list(s), wdb))
  ledgr_snapshot_close(s)

  # Cost: the Cut 55 1,000-candidate walk-forward (recorded, not gated).
  if (cost) {
    source(file.path(ws119_repo(), "dev", "bench", "timing", "protocols", "cut56-assembly", "workloads.R"),
           local = globalenv())
    tdb <- file.path(work, "thousand.duckdb")
    s <- assembly_snapshot("walk", tdb)
    t0 <- proc.time()[["elapsed"]]
    big <- assembly_run(s, "walk")
    build_s <- proc.time()[["elapsed"]] - t0
    assembly_check(big, "walk")
    add(data.frame(fixture = "thousand", path = "live", call = "ledgr_walk_forward() 1,000 candidates x 2 folds",
                   pass = "first", elapsed_s = round(build_s, 3), bytes = as.numeric(utils::object.size(big)),
                   outcome = "ledgr_walk_forward_results", stringsAsFactors = FALSE))
    add(comparison_row("thousand", "live"))
    for (pass in c("cold", "warm", "warm2")) {
      add(ws119_measure("thousand", "reopened", "ledgr_walk_forward_open(s, id)", pass,
                        ledgr_walk_forward_open(s, big$session_id), NULL))
      add(comparison_row("thousand", "reopened"))
    }
    if (exists("ledgr_walk_forward_list", envir = ns))
      add(ws119_measure("thousand", "reopened", "ledgr_walk_forward_list(s)", "cold", ledgr_walk_forward_list(s), NULL))
    ledgr_snapshot_close(s)
  }

  out <- do.call(rbind, lapply(rows, function(r) {
    template <- c("fixture", "path", "call", "pass", names(counter_names), "rows", "db_connect", "db_disconnect",
                  "db_query", "db_table", "tables", "released", "elapsed_s", "peak_mb", "bytes", "rows_used",
                  "printed_lines", "outcome", "error_classes")
    for (k in setdiff(template, names(r))) r[[k]] <- NA
    r[template]
  }))
  out$role <- role
  ws119_write_csv(out, out_csv)
  writeLines(ws119_dbi_sql_lines <- unique(ws119_dbi$log$sql), sub("\\.csv$", "-last-sql.txt", out_csv))
  cat(role, "measured:", nrow(out), "rows ->", out_csv, "\n")
}

# ---- Positive controls (candidate) ------------------------------------------
ws119_rb_control <- function(lib, out_csv, work) {
  ws119_rb_setup(lib)
  ns <- asNamespace("ledgr")
  unlink(work, recursive = TRUE)
  dir.create(work, recursive = TRUE)
  rows <- list()
  fx <- ws114_build_fixtures(file.path(work, "stores"))$inapplicable
  s <- ledgr_snapshot_open(fx$db_path, fx$snapshot_id)
  bt <- ledgr_run_open(s, fx$run_id)
  clean <- ws119_measure("inapplicable", "reopened", "summary(bt, what = 'valuation') clean", "cold",
                         summary(bt, what = "valuation"), fx$db_path)
  # Plant 1: the valuation producer opens a read connection and queries runs
  # before answering.
  original <- get("ledgr_backtest_valuation", envir = ns)
  utils::assignInNamespace("ledgr_backtest_valuation", function(bt, con = NULL, ...) {
    opened <- ns$ledgr_backtest_read_connection(bt)
    DBI::dbGetQuery(opened$con, "SELECT COUNT(*) AS n FROM runs")
    opened$close()
    original(bt, con, ...)
  }, ns = "ledgr")
  planted <- ws119_measure("inapplicable", "reopened", "summary(bt, what = 'valuation') planted", "cold",
                           summary(bt, what = "valuation"), fx$db_path)
  utils::assignInNamespace("ledgr_backtest_valuation", original, ns = "ledgr")
  rows$valuation <- data.frame(control = "inapplicable valuation opens no connection",
    clean_open = clean$open, clean_db_connect = clean$db_connect, clean_db_query = clean$db_query,
    planted_open = planted$open, planted_db_connect = planted$db_connect, planted_db_query = planted$db_query,
    planted_tables = planted$tables,
    caught = (clean$open + clean$db_connect + clean$db_query == 0) && (planted$open + planted$db_query > 0),
    stringsAsFactors = FALSE)
  close(bt)
  ledgr_snapshot_close(s)
  # Plant 2: the session list reads walk_forward_scores.
  wdb <- file.path(work, "walk.duckdb")
  day <- as.Date("2025-01-06") + c(0:4, 7:11)
  s <- ledgr_snapshot_from_df(bars_df(day, c(100, 100, 102, 104, 106, 106, 106, 104, 102, 100)), db_path = wdb,
                              snapshot_id = "weeks", price_basis = "split_adjusted")
  ex <- ledgr_experiment(s, function(ctx, params) {
    target <- ctx$flat()
    target[] <- params$qty
    target
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)))
  folds <- ledgr_folds_rolling(day[1], day[10] + 1L, train_window = "7 days", test_window = "5 days")
  wf <- ledgr_walk_forward(ex, grid = grid, folds = folds, selection_rule = ledgr_rule_argmax("annualized_return"),
                           seed = 1L)
  invisible(lapply(wf$test_runs, close))
  forbidden <- c("walk_forward_scores", "walk_forward_evaluations", "walk_forward_grid", "runs", "run_promotion_members")
  clean <- ws119_measure("walk", "live", "list clean", "first", ns$ledgr_walk_forward_list(s), wdb)
  original <- get("ledgr_walk_forward_list", envir = ns)
  utils::assignInNamespace("ledgr_walk_forward_list", function(snapshot) {
    opened <- ns$ledgr_run_store_open(ns$ledgr_run_store_snapshot_path(snapshot))
    DBI::dbGetQuery(opened$con, "SELECT COUNT(*) AS n FROM walk_forward_scores")
    ns$ledgr_run_store_close(opened)
    original(snapshot)
  }, ns = "ledgr")
  planted <- ws119_measure("walk", "live", "list planted", "first", ns$ledgr_walk_forward_list(s), wdb)
  utils::assignInNamespace("ledgr_walk_forward_list", original, ns = "ledgr")
  hit <- function(t) any(strsplit(t, " ", fixed = TRUE)[[1]] %in% forbidden)
  rows$list <- data.frame(control = "session list reads no score, grid, run or linked-run table",
    clean_open = clean$open, clean_db_connect = clean$db_connect, clean_db_query = clean$db_query,
    planted_open = planted$open, planted_db_connect = planted$db_connect, planted_db_query = planted$db_query,
    planted_tables = planted$tables, caught = !hit(clean$tables) && hit(planted$tables), stringsAsFactors = FALSE)
  # Plant 3: the comparison builder issues a query.
  original <- get("ledgr_walk_forward_candidate_comparison", envir = ns)
  counted <- function(fun) {
    before <- nrow(ws119_dbi$log)
    function(...) {
      value <- fun(...)
      attr(value, "ws119_queries") <- nrow(ws119_dbi$log) - before
      value
    }
  }
  utils::assignInNamespace("ledgr_walk_forward_candidate_comparison", function(...) {
    con <- DBI::dbConnect(duckdb::duckdb())
    DBI::dbGetQuery(con, "SELECT 1 AS planted")
    DBI::dbDisconnect(con, shutdown = TRUE)
    original(...)
  }, ns = "ledgr")
  ws119_dbi_reset()
  planted_open <- ledgr_walk_forward_open(s, wf$session_id)
  planted_q <- ws119_dbi$log
  utils::assignInNamespace("ledgr_walk_forward_candidate_comparison", original, ns = "ledgr")
  ws119_dbi_reset()
  clean_open <- ledgr_walk_forward_open(s, wf$session_id)
  clean_q <- ws119_dbi$log
  rows$comparison <- data.frame(control = "comparison construction issues no extra query",
    clean_open = NA, clean_db_connect = sum(clean_q$fn == "dbConnect"), clean_db_query = sum(!is.na(clean_q$sql)),
    planted_open = NA, planted_db_connect = sum(planted_q$fn == "dbConnect"), planted_db_query = sum(!is.na(planted_q$sql)),
    planted_tables = paste(setdiff(planted_q$sql, clean_q$sql), collapse = " | "),
    caught = sum(!is.na(planted_q$sql)) > sum(!is.na(clean_q$sql)), stringsAsFactors = FALSE)
  ledgr_snapshot_close(s)
  out <- do.call(rbind, rows)
  ws119_write_csv(out, out_csv)
  cat("controls:", sum(out$caught), "of", nrow(out), "plants caught ->", out_csv, "\n")
}

# ---- Gates ------------------------------------------------------------------
ws119_rb_gate <- function(base_csv, cand_csv, control_csv, ldg3427_csv, out_dir) {
  b <- utils::read.csv(base_csv, stringsAsFactors = FALSE)
  c <- utils::read.csv(cand_csv, stringsAsFactors = FALSE)
  ctl <- utils::read.csv(control_csv, stringsAsFactors = FALSE)
  pinned <- utils::read.csv(ldg3427_csv, stringsAsFactors = FALSE)
  counters <- c("open", "read", "bind", "proof", "rehash", "decode", "validate", "strategy")
  gates <- list()
  gate <- function(name, ok, detail = "") gates[[length(gates) + 1L]] <<- data.frame(
    gate = name, status = if (isTRUE(ok)) "PASS" else "FAIL", detail = detail, stringsAsFactors = FALSE)
  key <- function(x) paste(x$fixture, x$path, x$call, x$pass, sep = " | ")
  b$key <- key(b)
  c$key <- key(c)
  m <- merge(b, c, by = c("key", "fixture", "path", "call", "pass"), suffixes = c(".base", ".cand"))
  diff_rows <- function(sel, cols) {
    x <- m[sel, , drop = FALSE]
    bad <- vapply(seq_len(nrow(x)), function(i) any(unlist(x[i, paste0(cols, ".base")]) != unlist(x[i, paste0(cols, ".cand")]),
                                                    na.rm = TRUE), logical(1))
    x$key[bad]
  }
  # Positive controls.
  for (i in seq_len(nrow(ctl))) gate(paste("positive control:", ctl$control[i]), ctl$caught[i],
                                     paste("planted:", ctl$planted_tables[i]))
  # The committed LDG-3427 counts reproduce on the base run (reopened path).
  map <- c("ledgr_run_completion(bt)" = "focused completion", "ledgr_valuation_summary(bt)" = "focused valuation",
           "ledgr_corporate_action_summary(bt)" = "focused actions", "ledgr:::ledgr_run_sizing_summary(bt)" = "focused sizing")
  pinned$call <- ifelse(pinned$call %in% names(map), map[pinned$call], pinned$call)
  pinned$key <- paste(pinned$fixture, "reopened", pinned$call, pinned$pass, sep = " | ")
  pm <- merge(pinned, b, by = "key", suffixes = c(".pin", ".base"))
  bad <- pm$key[vapply(seq_len(nrow(pm)), function(i) any(unlist(pm[i, paste0(counters, ".pin")]) !=
                                                            unlist(pm[i, paste0(counters, ".base")])), logical(1))]
  gate("base run reproduces the committed LDG-3427 counts", nrow(pm) > 0 && !length(bad),
       paste(nrow(pm), "rows matched;", length(bad), "differ", paste(utils::head(bad, 5), collapse = "; ")))
  # Offline reprint.
  off <- c[c$path == "offline", ]
  gate("offline reprint makes no store entry", nrow(off) == 8 &&
         all(rowSums(off[c(counters, "db_connect", "db_query", "db_table")]) == 0),
       paste(nrow(off), "fixtures; entries:", sum(off[c(counters, "db_connect", "db_query", "db_table")])))
  # Focused reads, results tables, metrics and print(bt) within the base boundary.
  shared <- !grepl("^(summary|ledgr_walk|comparison)", m$call) & m$path %in% c("live", "reopened") &
    !m$fixture %in% c("walk", "thousand")
  d <- diff_rows(shared, c(counters, "db_connect", "db_query", "db_table"))
  gate("each focused read, results table, metric read and print(bt) equals the base counts (counters and DBI), live and reopened",
       sum(shared) >= 400L && !length(d),paste(sum(shared), "rows;", length(d), "differ:", paste(utils::head(d, 6), collapse = "; ")))
  # The overview value: counters equal the base summary(bt) value-and-print.
  ov <- m$call == "summary(bt)"
  d <- diff_rows(ov, counters)
  gate("summary(bt) overview counters equal the base summary(bt), live and reopened",
       sum(ov) >= 32L && !length(d),paste(sum(ov), "rows;", length(d), "differ:", paste(utils::head(d, 6), collapse = "; ")))
  # Strategy calls zero on every read.
  gate("strategy calls zero on every read (both builds)", all(c$strategy == 0, na.rm = TRUE) && all(b$strategy == 0, na.rm = TRUE),
       paste(sum(c$strategy, na.rm = TRUE), "candidate,", sum(b$strategy, na.rm = TRUE), "base"))
  # Handle release.
  rel <- c[!is.na(c$released), ]
  gate("every read releases its handle (store renamed afterwards), live and reopened", all(rel$released),
       paste(sum(!rel$released), "of", nrow(rel), "reads held the file:",
             paste(utils::head(key(rel[!rel$released, ]), 4), collapse = "; ")))
  # No run_completion row: no proof, no decode, for completion.
  nc <- c[c$fixture == "no_completion_row" & c$call == "focused completion", ]
  gate("no stored run_completion row: completion makes no proof and decodes nothing, live and reopened",
       nrow(nc) >= 3 && all(nc$proof == 0 & nc$decode == 0) && all(c("live", "reopened") %in% nc$path),
       paste(paste(nc$path, nc$pass, "proof", nc$proof, "decode", nc$decode, collapse = "; ")))
  # Zero-refusal stored row: proven, decoded, 0L; damaged copy keeps its refusal.
  zr <- c[c$fixture == "ordinary" & c$call == "focused completion", ]
  gate("stored row with zero cash refusals is proven, decoded and reports 0, live and reopened",
       nrow(zr) == 4 && all(zr$rows_used == 0) && all(zr$decode >= 1) &&
         all(zr$proof[zr$pass %in% c("first", "cold")] >= 1),
       paste(paste(zr$path, zr$pass, "proof", zr$proof, "decode", zr$decode, "count", zr$rows_used, collapse = "; ")))
  zd <- c[c$fixture == "zero_refusal_damaged", ]
  gate("damaged zero-refusal copy keeps its corruption refusal", nrow(zd) == 1 &&
         grepl("ledgr_diagnostic_corrupt", zd$error_classes), zd$outcome)
  # Inapplicable valuation opens no connection.
  iv <- c[c$fixture == "inapplicable" & c$call == "focused valuation" & c$path %in% c("live", "reopened"), ]
  gate("inapplicable valuation opens no connection, live and reopened",
       nrow(iv) == 4 && all(iv$open == 0 & iv$db_connect == 0 & iv$db_query == 0),
       paste(paste(iv$path, iv$pass, "open", iv$open, "connect", iv$db_connect, collapse = "; ")))
  # Comparison construction and the session list.
  cmp <- c[c$call == "comparison construction" & c$fixture == "walk", ]
  gate("comparison construction issues no query (inside the constructor)", nrow(cmp) >= 3 && all(cmp$db_query == 0),
       paste(paste(cmp$path, cmp$db_query, collapse = "; ")))
  wo <- m$call == "ledgr_walk_forward_open(s, id)" & m$fixture == "walk"
  d <- diff_rows(wo, c("open", "db_connect", "db_query", "db_table"))
  gate("walk-forward open with the comparison issues no extra query against the base", any(wo) && !length(d),
       paste(sum(wo), "rows;", length(d), "differ:", paste(d, collapse = "; ")))
  wl <- c[c$call == "ledgr_walk_forward_list(s)" & c$fixture == "walk", ]
  forbidden <- c("walk_forward_scores", "walk_forward_evaluations", "walk_forward_grid", "runs", "run_promotion_members",
                 "ledger_events", "run_diagnostics", "equity_curve")
  touched <- unique(unlist(strsplit(wl$tables, " ", fixed = TRUE)))
  gate("session list reads no score, grid, run or linked-run table, live and reopened",
       nrow(wl) == 4 && !any(touched %in% forbidden), paste("tables:", paste(touched, collapse = ", ")))
  out <- do.call(rbind, gates)
  ws119_write_csv(out, file.path(out_dir, "read-boundary-gates.csv"))
  # Recorded costs (not gated): candidate against base per read.
  cost_cols <- c("key", "elapsed_s.base", "elapsed_s.cand", "peak_mb.base", "peak_mb.cand", "bytes.base", "bytes.cand",
                 "proof.base", "proof.cand", "decode.base", "decode.cand", "rows.base", "rows.cand",
                 "rows_used.base", "rows_used.cand", "db_query.base", "db_query.cand")
  ws119_write_csv(m[cost_cols], file.path(out_dir, "read-boundary-costs.csv"))
  extra <- c[c$fixture == "thousand" | c$call == "comparison construction", ]
  if (nrow(extra)) ws119_write_csv(extra, file.path(out_dir, "read-boundary-comparison-cost.csv"))
  cat(sprintf("gates: %d, FAIL %d\n", nrow(out), sum(out$status == "FAIL")))
  print(out[c("status", "gate")], right = FALSE)
  invisible(out)
}

# ---- Driver -----------------------------------------------------------------
mode <- args[[1L]]
if (identical(mode, "measure")) {
  ws119_rb_measure(args[[2L]], args[[3L]], args[[4L]], args[[5L]], "--cost" %in% args)
} else if (identical(mode, "control")) {
  ws119_rb_control(args[[2L]], args[[3L]], args[[4L]])
} else if (identical(mode, "gate")) {
  ws119_rb_gate(args[[2L]], args[[3L]], args[[4L]], args[[5L]], args[[6L]])
} else {
  if (length(args) < 4L) stop("usage: read_boundary.R <base lib> <candidate lib> <out dir> <work dir> [--cost]")
  base_lib <- normalizePath(args[[1L]], winslash = "/", mustWork = TRUE)
  cand_lib <- normalizePath(args[[2L]], winslash = "/", mustWork = TRUE)
  out <- args[[3L]]
  work <- args[[4L]]
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  dir.create(work, recursive = TRUE, showWarnings = FALSE)
  csv <- c(base = file.path(work, "reads-base.csv"), candidate = file.path(work, "reads-candidate.csv"),
           control = file.path(work, "controls.csv"))
  unlink(csv)
  cost <- if ("--cost" %in% args) "--cost"
  st <- ws119_child(c("measure", base_lib, "base", csv[["base"]], file.path(work, "base"), cost), file.path(work, "tmp-base"))
  if (st != 0L) stop("base measure failed")
  st <- ws119_child(c("measure", cand_lib, "candidate", csv[["candidate"]], file.path(work, "candidate"), cost),
                    file.path(work, "tmp-candidate"))
  if (st != 0L) stop("candidate measure failed")
  st <- ws119_child(c("control", cand_lib, csv[["control"]], file.path(work, "control")), file.path(work, "tmp-control"))
  if (st != 0L) stop("control failed")
  file.copy(csv, out, overwrite = TRUE)
  st <- ws119_child(c("gate", csv[["base"]], csv[["candidate"]], csv[["control"]],
                      file.path(ws119_repo(), "dev", "audit", "cut58", "ws114", "base", "reads.csv"), out),
                    file.path(work, "tmp-gate"))
  quit(status = st)
}
