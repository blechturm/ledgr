# Rscript --vanilla store.R OUTPUT base|candidate. Run each in a fresh
# process on its own installation. Use capture for the base arm. Keep closed files outside git.
library(ledgr)
library(DBI)
arg <- commandArgs(TRUE)
out <- file.path(arg[1], arg[2])
old <- arg[2] == "base"
stopifnot(dir.create(out, recursive = TRUE), !ledgr:::.ledgr_debug,
          ledgr:::ledgr_experiment_store_schema_version == if (old) 133L else 134L)
root <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
# Reuse the reviewed fixture definitions only. Fail if a line moves.
pins <- c(
  "inspection_cost/fixtures.R" = "a4c5d22798c5216b5b200e6223183839ff4ccf7ce5dcf9344924f88da9e24c7c",
  "native_persistence/probe.R" = "b837a0fd0f52206d84ad5c29fc2b7c8505c91332aafb179776e77f40828c3585",
  "native_layout/cost.R" = "eaf7173c094d8ef40a33d31bfd86d18062c8b8a4e257ef8f3f9586ff44d35bc8"
)
fixture <- function(file, lines) {
  source <- readLines(file.path(root, "../spikes", file), encoding = "UTF-8")
  hash <- digest::digest(paste(source, collapse = "\n"), algo = "sha256", serialize = FALSE)
  stopifnot(identical(hash, pins[[file]]))
  eval(parse(text = source[lines]), parent.frame())
}
fixture("inspection_cost/fixtures.R", c(3:12, 34:42))
fixture("native_persistence/probe.R", 4:11)
stats <- list()
clock <- function(name, expr) {
  start <- proc.time()[["elapsed"]]
  value <- force(expr)
  stats[[name]] <<- proc.time()[["elapsed"]] - start
  value
}
# Preserve inputs to the old writer independently of its lossy output.
capture_inputs <- function() {
  inputs <- list()
  for (fn in c("ledgr_json_write_canonical_v2", "ledgr_json_write_canonical_v2_verbatim",
               "canonical_json", "ledgr_json_write_canonical_ndjson")) {
    original <- get(fn, asNamespace("ledgr"))
    first <- as.name(names(formals(original))[1])
    body(original) <- substitute({
      SAVE(NAME, INPUT)
      BODY
    }, list(NAME = fn, BODY = body(original), INPUT = first, SAVE = function(key, x) {
      inputs[[length(inputs) + 1L]] <<- list(key, x)
    }))
    assignInNamespace(fn, original, ns = "ledgr")
  }
  function() inputs
}
if (arg[2] == "base" && "capture" %in% arg) grab <- capture_inputs()
collect <- function(s, id) {
  bt <- ledgr_run_open(s, "case")
  on.exit(close(bt))
  sw <- ledgr_sweep_open(s, "saved")
  wf <- ledgr_walk_forward_open(s, id)
  list(cash = if (!old) ledgr_results(bt, "reconciliation"),
       root = ledgr_snapshot_info(s)$snapshot_hash, equity = ledgr_results(bt, "equity"),
       ledger = ledgr_results(bt, "ledger"), fills = ledgr_results(bt, "fills"),
       diagnostics = ledgr_results(bt, "diagnostics"), why = ledgr_run_explain(bt, "A001"),
       context = ledgr_promotion_context(bt), scores = wf$scores, folds = wf$folds,
       saved = sw, candidate = ledgr_candidate(wf, 2L))
}
small <- function() {
  path <- file.path(out, "book.duckdb")
  s <- clock("setup", book(path))
  b <- clock("commit", portfolio(s))
  d <- clock("trace", ledgr_results(b, "diagnostics"))
  why <- clock("point", ledgr_run_explain(b, "A001"))
  stopifnot(identical(d, clock("trace_again", ledgr_results(b, "diagnostics"))),
            identical(why, clock("point_again", ledgr_run_explain(b, "A001"))))
  close(b)
  close(clock("repeat_run", portfolio(s)))
  folds <- 2L
  fixture("inspection_cost/fixtures.R", 14:22)
  wf <- clock("session", ledgr_walk_forward(ex, g, f, ledgr_rule_argmax("sharpe_ratio"), seed = 42L))
  invisible(lapply(wf$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run)))
  sw <- ledgr_sweep(ex, g, seed = 42L)
  ledgr_sweep_save(sw, s, sweep_id = "saved")
  result <- clock("read", collect(s, wf$session_id))
  stopifnot(identical(d, result$diagnostics), identical(why, result$why),
            identical(result$equity$equity, c(rep(1000, 8), 1001, 1000.75, 1002, 1003)),
            identical(result$fills$price, 14), identical(result$fills$qty, 1),
            identical(wf$scores, result$scores), identical(sw$execution_seed, result$saved$execution_seed))
  con <- ledgr:::get_connection(s)
  tables <- dbListTables(con)
  raw <- lapply(setNames(tables, tables), function(n) dbReadTable(con, n))
  cash <- subset(raw$run_diagnostics, run_id == "case" & stage == "reconciliation")
  stopifnot(nrow(cash) == 12L, is.null(result$context))
  if (old) {
    stopifnot(identical(cash$detail_json[match(26, cash$diagnostic_seq)], d$detail_json[d$diagnostic_seq == 26]))
  } else {
    stopifnot(identical(result$cash$cash_before, c(rep(1000, 4), rep(986, 8))),
              identical(result$cash$diagnostic_seq, d$diagnostic_seq[d$stage == "reconciliation"]))
  }
  saveRDS(raw, file.path(out, "physical.rds"))
  saveRDS(result, file.path(out, "public.rds"))
  ledgr_snapshot_close(s)
  copy <- file.path(out, "copy.duckdb")
  stopifnot(file.copy(path, copy))
  h <- clock("verify", ledgr_snapshot_open(copy, verify = TRUE))
  on.exit(ledgr_snapshot_close(h))
  again <- clock("copy_read", collect(h, wf$session_id))
  for (nm in c("root", "equity", "ledger", "fills", "diagnostics", "why", "scores", "folds"))
    stopifnot(identical(result[[nm]], again[[nm]], num.eq = FALSE))
  stopifnot(identical(result$cash, again$cash, num.eq = FALSE))
  if (exists("grab")) {
    inputs <- grab()
    rows <- Filter(function(z) is.list(z[[2]]) && identical(z[[2]]$exposure_basis, "decision_mark_gross"), inputs)
    stopifnot(length(rows) >= 12L, identical(vapply(rows[1:12], function(z) z[[2]]$cash_before, 0),
      c(rep(1000, 4), rep(986, 8))))
    saveRDS(inputs, file.path(out, "writers.rds"))
  }
  if (!old) {
    base <- readRDS(file.path(arg[1], "base/public.rds"))
    for (nm in c("root", "equity", "ledger", "fills"))
      stopifnot(identical(result[[nm]], base[[nm]], num.eq = FALSE))
    # Compare every original trace column and the exact records before
    # encoding. Cross-version selection envelopes have their own runner.
    prior <- base$diagnostics
    stopifnot(identical(as.list(d[1:20]), as.list(prior[1:20]), num.eq = FALSE),
              all(is.na(prior$feature_identity_json)), all(lengths(d$feature_identity) == 0L))
    rc <- d$stage == "reconciliation"
    stopifnot(all(prior$detail_json[!rc] == "{}"), identical(d$detail[!rc], rep(list(list()), sum(!rc))),
              identical(d$detail[rc], vector("list", sum(rc))))
    inputs <- readRDS(file.path(arg[1], "base/writers.rds"))
    records <- Filter(function(z) is.list(z[[2]]) && identical(z[[2]]$exposure_basis, "decision_mark_gross"), inputs)
    for (key in names(result$cash)[4:10]) {
      expected <- vapply(records[1:12], function(z) z[[2]][[key]], if (key == "exposure_basis") "" else 0)
      stopifnot(identical(result$cash[[key]], expected, num.eq = FALSE))
    }
    names_why <- setdiff(names(base$why), "feature_identity_json")
    stopifnot(identical(as.list(result$why[names_why]), as.list(base$why[names_why]), num.eq = FALSE),
              identical(result$why$execution_ts_utc[4L], result$fills$ts_utc),
              all(result$why$feature_identity_source == "configured"))
    original <- file.path(arg[1], "base/book.duckdb")
    before <- tools::md5sum(original)
    for (open in list(ledgr_snapshot_open, ledgr_db_init)) {
      err <- tryCatch(open(original), error = identity)
      stopifnot(inherits(err, "ledgr_store_rebuild_required"), err$cause == "older",
                identical(err$recorded_version, 133L), identical(before, tools::md5sum(original)))
    }
  }
  cat("root", result$root, "engine", ledgr:::ledgr_feature_engine_version(),
      "diagnostics", nrow(d), "scores", nrow(result$scores), "physical", length(raw), "\n")
}
gates <- function() {
  path <- file.path(out, "gate.duckdb")
  con <- clock("create", ledgr_db_init(path))
  dbDisconnect(con, shutdown = TRUE)
  h <- clock("open", ledgr:::ledgr_store_open(path))
  on.exit(ledgr:::ledgr_close_duckdb(h$con, h$drv))
  clock("checks_500", for (j in 1:500) ledgr:::ledgr_store_assert_current(h$con, path))
  clock("checks_again_500", for (j in 1:500) ledgr:::ledgr_store_assert_current(h$con, path))
}
large <- function() {
  s <- make_book(file.path(out, "grid.duckdb"))
  on.exit(ledgr_snapshot_close(s))
  fixture("native_layout/cost.R", 8:13)
  for (pass in 1:2) {
    key <- paste0("save", pass)
    sw <- clock(paste0("sweep", pass), ledgr_sweep(ex, g, seed = 12L))
    clock(key, ledgr_sweep_save(sw, s, sweep_id = key))
    got <- clock(paste0("reopen", pass), ledgr_sweep_open(s, key))
    stopifnot(nrow(got) == 1000L, all(got$status == "DONE"),
              identical(got$execution_seed, sw$execution_seed),
              identical(got$final_equity, 1000 + (seq_len(1000) %% 3) * 3))
  }
}
n <- 4L
withCallingHandlers({
  gates()
  small()
  if (!exists("grab") && !"short" %in% arg) large()
}, warning = function(w) cat("warning", class(w), conditionMessage(w), "\n"))
print(unlist(stats))
write.csv(as.data.frame(stats), file.path(out, "elapsed.csv"), row.names = FALSE)
