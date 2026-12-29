# Rscript --vanilla dev/bench/v0_2_3_cut51_portability/handoff.R NEW_DIR [BASE_LIB]
# Run from the checkout with the installed candidate on R_LIBS. All data
# synthetic. Every author and recipient gets its own process and cwd.
args <- commandArgs(TRUE)
root <- args[1]
old <- "author-only-51.duckdb"
if (length(args) <= 2L) {
  stopifnot(length(args) > 0L, !file.exists(root), dir.create(root))
  root <- normalizePath(root, winslash = "/")
  if (length(args) == 2L) {
    args[2] <- normalizePath(args[2], winslash = "/", mustWork = TRUE)
    stopifnot(dir.exists(file.path(args[2], "ledgr")))
  }
  repo <- normalizePath(".", winslash = "/")
  script <- file.path(repo, "dev/bench/v0_2_3_cut51_portability/handoff.R")
  worker <- function(role, dir, ...) {
    ans <- processx::run(file.path(R.home("bin"), "Rscript"),
      c("--vanilla", script, root, repo, role, ...), wd = dir,
      error_on_status = FALSE, timeout = 300000)
    cat(ans$stdout)
    if (nzchar(ans$stderr)) message(ans$stderr)
    if (ans$status != 0L) stop(role, " failed")
  }
  for (kind in c("populated", "bare")) {
    author <- file.path(root, kind)
    stopifnot(dir.create(author))
    src <- file.path(author, old)
    if (length(args) == 2L && kind == "populated") {
      worker("baseline", author, kind, args[2])
      stopifnot(file.rename(src, file.path(author, "baseline.duckdb")))
    }
    worker("create", author, kind)
    original <- unname(tools::md5sum(src))
    held <- file.path(author, "held.duckdb")
    for (state in c("intact", "absent", "other", "text")) {
      recipient <- file.path(root, paste(kind, state, sep = "-"))
      incoming <- file.path(recipient, "incoming.duckdb")
      stopifnot(dir.create(recipient), file.copy(if (state == "intact") src else held, incoming),
                file.rename(incoming, file.path(recipient, "study.duckdb")))
      if (state == "other") worker("other", author, kind)
      if (state == "text") writeLines("not a store", src)
      hash <- if (file.exists(src)) unname(tools::md5sum(src))
      worker("inspect", recipient, kind, state)
      stopifnot(identical(hash, if (file.exists(src)) unname(tools::md5sum(src))))
      if (state != "absent") {
        stopifnot(file.rename(src, if (state == "intact") held else file.path(author, state)))
      }
    }
    stopifnot(file.rename(held, src), unname(tools::md5sum(src)) == original)
  }
  cat("HANDOFF_PASS\n")
  quit(save = "no")
}
repo <- args[2]
role <- args[3]
kind <- args[4]
pop <- kind == "populated"
if (role == "baseline") {
  .libPaths(c(args[5], .libPaths()))
  stopifnot(identical(normalizePath(find.package("ledgr")), normalizePath(file.path(args[5], "ledgr"))))
}
library(ledgr)
source(file.path(repo, "tests/testthat/helper-data.R"))
path <- if (role == "inspect") "study.duckdb" else old
record <- function(name) file.path(root, kind, paste0(name, ".rds"))
ids <- c("bars", "sessions", "stopped")
# WS90 repeats this same matrix with script-free recipients. Bare stores
# use the original path. Never recover the strategy on an inspection read.
bundled <- identical(Sys.getenv("LEDGR_HANDOFF_HELPERS"), "1")
if (bundled && role == "create" && pop) {
  script <- file.path(getwd(), "orders.R")
  writeLines("order_size <- function(qty) c(AAA = qty)", script)
  source(script, keep.source = TRUE)
  stopifnot(file.remove(script))
}
experiment <- function(s) {
  if (!bundled) return(ledgr_experiment(s, function(ctx, params) c(AAA = params$qty),
    cost_model = ledgr_cost_fixed_fee(0.25), opening = ledgr_opening(1000)))
  if (role == "inspect") {
    stopifnot(!exists("order_size"), !file.exists(file.path(root, kind, "orders.R")))
    fn <- ledgr_run_strategy(s, "sessions", trust = TRUE)$strategy_function
    helpers <- list()
  } else {
    fn <- function(ctx, params) order_size(params$qty)
    helpers <- list(order_size = order_size)
  }
  ledgr_experiment(s, fn, helpers = helpers, cost_model = ledgr_cost_fixed_fee(0.25),
                   opening = ledgr_opening(1000))
}
create <- function(id) {
  prices <- if (id == "stopped") list(AAA = c(10, NA, NA, NA), C = 1:4) else list(AAA = 10:18)
  bars <- constant_bars(prices)
  if (role == "other") bars <- constant_bars(list(AAA = rep(42, 9)))
  facts <- NULL
  if (id != "bars") {
    bars$ts_utc <- bars$ts_utc + 16 * 3600
    bars <- bars[!is.na(bars$close), ]
    facts <- ledgr_facts(availability_sessions(length(prices$AAA), venue_id = "V",
      knowledge_time = as.POSIXct("2019-12-31", tz = "UTC")))
  }
  s <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = id, facts = facts,
    price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  if (!pop || role == "other") return(NULL)
  if (id == "stopped") {
    exp <- ledgr_experiment(s, function(ctx, params) c(AAA = 2, C = 1),
      opening = ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr_valuation_stale(1, exhausted = "refuse"), cost_model = ledgr_cost_zero())
    close(ledgr_run(exp, run_id = "short"))
  } else {
    exp <- experiment(s)
    close(ledgr_run(exp, list(qty = 1), run_id = id, seed = 8))
    if (id == "bars") {
      close(ledgr_run(exp, list(qty = 3), run_id = "archived"))
      ledgr_run_archive(s, "archived", reason = "prior work")
    } else {
      sw <- ledgr_sweep(exp, ledgr_grid_named(one = list(strategy = list(qty = 1)),
        two = list(strategy = list(qty = 2))), seed = 9L)
      ledgr_sweep_save(sw, s, sweep_id = "audit")
      pick <- ledgr_candidate(ledgr_sweep_open(s, "audit")[2:1, ], 1L)
      close(ledgr_promote(exp, pick, run_id = "selected", note = "row two"))
      wf <- ledgr_walk_forward(exp, data.frame(qty = 1:2),
        ledgr_folds_rolling("2020-01-01", "2020-01-10", train_window = "3 days",
          test_window = "3 days"), ledgr_rule_argmax("annualized_return"), seed = 8)
      saveRDS(wf$session_id, record("session"))
      lapply(wf$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run))
    }
  }
  invisible(NULL)
}
if (role != "inspect") {
  for (id in if (role == "other") "bars" else ids) create(id)
  if (role == "other") quit(save = "no")
}
compare <- function(x, y) {
  if (!identical(x, y)) {
    print(head(all.equal(x, y, tolerance = 0), 12))
    stop("handoff difference")
  }
}
durable <- function() {
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  tables <- sort(DBI::dbListTables(con))
  lapply(setNames(tables, tables), function(tbl) {
    d <- DBI::dbGetQuery(con, paste("SELECT * FROM", DBI::dbQuoteIdentifier(con, tbl), "ORDER BY ALL"))
    if ("run_id" %in% names(d)) d <- d[!d$run_id %in% "variation", , drop = FALSE]
    row.names(d) <- NULL
    d
  })
}
answers <- function(s, id) {
  bt <- ledgr_run_open(s, id)
  on.exit(close(bt))
  rows <- lapply(c("ledger", "fills", "equity", "diagnostics"), function(k) {
    lapply(ledgr_results(bt, k), identity)
  })
  if (id %in% ids) stopifnot(tail(rows[[3]]$equity, 1) == 1006.75)
  if (id == "short") stopifnot(identical(rows[[3]]$equity, c(120, 120)))
  list(rows = rows, completion = ledgr_run_completion(bt),
    explain = ledgr_run_explain(bt, "AAA"), promotion = ledgr_promotion_context(bt))
}
inspect <- function() {
  inventory <- ledgr_snapshot_list(path)
  stopifnot(setequal(inventory$snapshot_id, ids))
  out <- list(inventory = inventory)
  for (id in ids) {
    s <- ledgr_snapshot_open(path, id, verify = TRUE)
    runs <- ledgr_run_list(s, include_archived = TRUE)
    stopifnot((nrow(runs) > 0L) == pop)
    out[[id]] <- list(runs = runs, results = lapply(setNames(runs$run_id, runs$run_id), function(x) answers(s, x)))
    if (pop && id == "bars") stopifnot("archived" %in% runs$run_id, !"archived" %in% ledgr_run_list(s)$run_id)
    if (pop && id == "sessions") {
      sw <- ledgr_sweep_open(s, "audit")
      wf <- ledgr_walk_forward_open(s, readRDS(record("session")))
      if (bundled) {
        for (info in list(ledgr_run_strategy(s, "sessions"), ledgr_sweep_strategy(s, "audit"))) {
          stopifnot(is.null(info$strategy_function), identical(info$strategy_record$kind, "composed_helpers"))
        }
      }
      note <- out$sessions$results$selected$promotion
      tests <- Filter(Negate(is.null), wf$test_runs)
      stopifnot(note$note == "row two", note$source_sweep$sweep_id == "audit",
                note$selected_candidate$candidate_id == "two",
                length(tests) > 0L, all(unlist(tests, use.names = FALSE) %in% runs$run_id))
      out$selection <- list(sweep = lapply(sw, identity), walk = lapply(wf, identity))
    }
    ledgr_snapshot_close(s)
  }
  out
}
if (role != "inspect") {
  reference <- inspect()
  saveRDS(list(public = reference, tables = durable()), record(role))
  cat(kind, role, find.package("ledgr"), "author OK\n")
  quit(save = "no")
}

# Across builds, require identical generated IDs and links too. Compare
# common public fields explicitly. Format, projection fields, snapshot
# metadata logs and wall clocks are checked within each build only.
stable <- function(x) {
  x$inventory <- x$inventory[setdiff(names(x$inventory), c("created_at_utc", "sealed_at_utc", "meta_json"))]
  for (id in ids) {
    runs <- x[[id]]$runs
    omit <- c("created_at_utc", "archived_at_utc", "elapsed_sec",
              "schema_version", "snapshot_source", "snapshot_evidence_invalid")
    x[[id]]$runs <- lapply(runs[setdiff(names(runs), omit)], identity)
  }
  x$sessions$results$selected$promotion$promoted_at_utc <- NULL
  if (!is.null(x$selection$walk)) {
    x$selection$walk$test_runs <- unname(Filter(Negate(is.null), x$selection$walk$test_runs))
  }
  x
}
prior <- readRDS(record("create"))
if (file.exists(record("baseline"))) compare(stable(prior$public), stable(readRDS(record("baseline"))$public))
# Materialize the process-local expected schema in memory before observing
# persistent writes. This does not open or prove the recipient store.
invisible(ledgr:::ledgr_current_schema_catalogue())
seen <- new.env()
seen$hits <- seen$writes <- character()
seen$fold <- seen$callbacks <- seen$parsed <- 0L
watch <- function(label, ...) {
  if (any(grepl(old, c(...), fixed = TRUE))) seen$hits <- c(seen$hits, label)
}
sql <- function(query) {
  watch("SQL", query)
  q <- trimws(gsub("[[:space:]]+", " ", query))
  if (grepl("^(INSERT|DELETE|UPDATE|MERGE|COPY|CREATE|DROP|ALTER|REPLACE|TRUNCATE) ", q, ignore.case = TRUE) &&
      !grepl("^(CREATE TEMP TABLE|INSERT INTO|DROP TABLE IF EXISTS) temp_fills_[[:xdigit:]]+( |$)", q)) {
    seen$writes <- c(seen$writes, q)
  }
}
observe <- function(name, body, where = baseenv()) {
  invisible(suppressMessages(trace(name, tracer = body, where = where, print = FALSE)))
}
duck <- asNamespace("duckdb")
observe("file.exists", quote(.GlobalEnv$watch("exists", ...)))
observe("file.info", quote(.GlobalEnv$watch("info", ...)))
observe("file.access", quote(.GlobalEnv$watch("access", names)))
observe("normalizePath", quote(.GlobalEnv$watch("normalize", path)))
observe("rapi_startup", quote(.GlobalEnv$watch("open", dbdir)), duck)
observe("rapi_prepare", quote(.GlobalEnv$sql(query)), duck)
if (bundled) observe("ledgr_strategy_parse_definition", quote(seen$parsed <- seen$parsed + 1L), asNamespace("ledgr"))
observe("ledgr_call_strategy_fn", quote(seen$callbacks <- seen$callbacks + 1L), asNamespace("ledgr"))
observe("ledgr_fold_envelope", quote(seen$fold <- seen$fold + 1L), asNamespace("ledgr"))
# Exercise all detectors on a disposable decoy in this cwd, never the source.
invisible(file.exists(old))
invisible(file.info(old))
invisible(file.access(old))
invisible(normalizePath(old, mustWork = FALSE))
con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = old)
invisible(DBI::dbExecute(con, "CREATE TABLE control AS SELECT 1 AS probe"))
DBI::dbDisconnect(con, shutdown = TRUE)
con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
invisible(DBI::dbExecute(con, "ATTACH 'author-only-51.duckdb' AS positive_control (READ_ONLY)"))
DBI::dbDisconnect(con, shutdown = TRUE)
stopifnot(all(c("exists", "info", "access", "normalize", "open", "SQL") %in% seen$hits),
          length(seen$writes) > 0, file.rename(old, "control.duckdb"))
seen$hits <- seen$writes <- character()
compare(durable(), prior$tables)
elapsed <- function(expr) unname(system.time(force(expr), gcFirst = FALSE)[["elapsed"]])
first <- elapsed(compare(inspect(), prior$public))
again <- elapsed(compare(inspect(), prior$public))
stopifnot(seen$parsed == 0L)
recovery <- 0
if (pop) {
  s <- ledgr_snapshot_open(path, "sessions")
  exp <- experiment(s)
  if (bundled) stopifnot(seen$parsed > 0L)
  close(ledgr_run(exp, list(qty = 1), run_id = "sessions", seed = 8))
  conflict <- tryCatch(ledgr_run(exp, list(qty = 2), run_id = "sessions", seed = 8), error = identity)
  stopifnot(inherits(conflict, "ledgr_run_hash_mismatch"))
  recovery <- elapsed({
    for (id in c("bars", "sessions", "short")) {
      state <- ledgr_state_reconstruct(id, ledgr:::get_connection(s))
      key <- if (id == "short") "stopped" else id
      compare(state$equity_curve$equity, prior$public[[key]]$results[[id]]$rows[[3]]$equity)
    }
  })
  ledgr_snapshot_close(s)
}
compare(durable(), prior$tables)
if (length(seen$writes)) print(substr(head(seen$writes), 1L, 120L))
stopifnot(!length(seen$hits), !length(seen$writes), seen$fold == 0L, seen$callbacks == 0L)
if (pop) {
  s <- ledgr_snapshot_open(path, "sessions")
  bt <- ledgr_run(experiment(s), list(qty = 2), run_id = "variation", seed = 8)
  stopifnot(tail(ledgr_results(bt, "equity")$equity, 1) == 1013.75)
  close(bt)
  ledgr_snapshot_close(s)
  stopifnot(seen$fold == 1L, seen$callbacks > 0L, length(seen$writes) > 0L)
  compare(durable(), prior$tables)
}
stopifnot(!length(seen$hits))
cat(kind, args[5], "first/repeat/recovery (s)", first, again, recovery, "old path hits 0\n")
