# Cut 58 WS119 (LDG-3439) acceptance 4: a copied file read without TTR.
#
#   Rscript copy_without_ttr.R <candidate lib> <out dir> <work dir>
#
# Mode `make` (TTR installed) writes one store: a run with no features
# ("empty"), a run with a TTR feature ("present"), a run whose feature
# preparation fails ("unavailable") and a walk-forward session, then copies
# the file. Mode `read` runs in a fresh process whose library holds ledgr and
# its imports but not TTR (helpers.R ws119_nottr_deps()). It reads the three
# preparation answers, the session list, summary(bt) and every summary
# component of each run, prints them, and checks TTR is neither installed nor
# loaded, every handle is released and the copy's md5 is unchanged.
helpers <- file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE),
                                                                       value = TRUE)[[1L]]), winslash = "/")), "helpers.R")
source(helpers)
args <- commandArgs(TRUE)

ws119_copy_make <- function(lib, work) {
  ws119_use_lib(lib)
  unlink(work, recursive = TRUE)
  dir.create(work, recursive = TRUE)
  db <- file.path(work, "author.duckdb")
  ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:29
  price <- 10 + sin(seq_along(ts) / 3) * 2 + seq_along(ts) / 10
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = price, high = price + 1, low = price - 1,
                     close = price, volume = 100)
  s <- ledgr_snapshot_from_df(bars, db_path = db, snapshot_id = "copy-demo")
  make_exp <- function(features, fn = function(ctx, params) ctx$flat()) {
    ledgr_experiment(s, fn, features = features, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  }
  close(ledgr_run(make_exp(list()), run_id = "empty"))
  band <- ledgr_ind_ttr("BBands", input = "close", output = "up", n = 4L)
  close(ledgr_run(make_exp(list(band), function(ctx, params) {
    t <- ctx$flat()
    ok <- is.finite(ctx$ttr_bbands_4_up)
    t[ok & ctx$close < ctx$ttr_bbands_4_up] <- 10
    t
  }), run_id = "present"))
  bad <- ledgr_indicator("bad", fn = function(window) stop("planned preparation failure"), requires_bars = 1L)
  err <- tryCatch(ledgr_run(make_exp(list(bad)), run_id = "unavailable"), error = identity)
  stopifnot(inherits(err, "error"))
  ex <- make_exp(list(), function(ctx, params) {
    t <- ctx$flat()
    t[] <- params$qty
    t
  })
  grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)))
  folds <- ledgr_folds_rolling(ts[1], ts[30] + 1, train_window = "10 days", test_window = "10 days")
  wf <- ledgr_walk_forward(ex, grid, folds, ledgr_rule_argmax("annualized_return"), seed = 1L)
  invisible(lapply(wf$test_runs, close))
  saveRDS(list(session_id = wf$session_id, ttr = as.character(utils::packageVersion("TTR"))),
          file.path(work, "author.rds"))
  ledgr_snapshot_close(s)
  stopifnot(file.copy(db, file.path(work, "copy.duckdb")))
  cat("made", db, "\n")
}

ws119_copy_read <- function(lib, deps, work, out) {
  .libPaths(c(lib, deps), include.site = FALSE)
  stopifnot(!length(find.package("TTR", quiet = TRUE)))
  ws119_use_lib(lib, floor = FALSE, extra = deps)
  copy <- file.path(work, "copy.duckdb")
  author <- readRDS(file.path(work, "author.rds"))
  before <- unname(tools::md5sum(copy))
  checks <- list()
  check <- function(name, ok, detail = "") checks[[length(checks) + 1L]] <<- data.frame(
    check = name, status = if (isTRUE(ok)) "PASS" else "FAIL", detail = detail, stringsAsFactors = FALSE)
  text <- character()
  show <- function(title, value) {
    text <<- c(text, paste("====", title), utils::capture.output(print(value)), "")
  }
  options(width = 80)
  s <- ledgr_snapshot_open(copy, "copy-demo", verify = TRUE)
  empty <- ledgr_run_preparation(s, "empty")
  show("ledgr_run_preparation(s, \"empty\")", empty)
  check("preparation empty: typed zero rows on a DONE run", nrow(empty) == 0L && identical(attr(empty, "status"), "DONE") &&
          is.character(empty$provider_version), paste(nrow(empty), "rows"))
  unavailable <- tryCatch(ledgr_run_preparation(s, "unavailable"), error = identity)
  text <- c(text, "==== ledgr_run_preparation(s, \"unavailable\")", paste(class(unavailable)[1], conditionMessage(unavailable)), "")
  check("preparation unavailable: FAILED run refuses with ledgr_run_preparation_unavailable",
        inherits(unavailable, "ledgr_run_preparation_unavailable"), class(unavailable)[1])
  present <- ledgr_run_preparation(s, "present")
  show("ledgr_run_preparation(s, \"present\")", present)
  check("preparation present: the TTR definition with its recorded version, attested",
        identical(present$feature_id, "ttr_bbands_4_up") && identical(present$kind, "verified_adapter") &&
          identical(present$provider_version, author$ttr) && isTRUE(present$provider_attested),
        paste(present$feature_id, present$kind, present$provider_version, present$provider_attested))
  sessions <- ledgr_walk_forward_list(s)
  show("ledgr_walk_forward_list(s)", sessions)
  check("session list: the author's session, readable", identical(sessions$session_id, author$session_id) &&
          identical(sessions$invalid_evidence, FALSE), paste(nrow(sessions), "sessions"))
  for (run in c("empty", "present")) {
    bt <- ledgr_run_open(s, run)
    show(sprintf("print(ledgr_run_open(s, \"%s\"))", run), bt)
    overview <- summary(bt)
    show(sprintf("summary(bt) for %s", run), overview)
    parts <- c("completion", "valuation", "actions", "sizing")
    values <- lapply(stats::setNames(nm = parts), function(k) tryCatch(summary(bt, what = k), error = identity))
    for (k in parts) show(sprintf("summary(bt, what = \"%s\") for %s", k, run), values[[k]])
    ok <- vapply(parts, function(k) !inherits(values[[k]], "error") && identical(values[[k]], overview[[k]]), logical(1))
    check(sprintf("every summary component reads on %s and equals the overview's", run), all(ok),
          paste(parts[!ok], collapse = ", "))
    close(bt)
  }
  ledgr_snapshot_close(s)
  check("TTR not installed and not loaded", !length(find.package("TTR", quiet = TRUE)) && !"TTR" %in% loadedNamespaces())
  check("every handle released (copy renamed afterwards)", ws119_released(copy))
  check("copy md5 unchanged", identical(unname(tools::md5sum(copy)), before), before)
  res <- do.call(rbind, checks)
  ws119_write_csv(res, file.path(out, "copy-without-ttr.csv"))
  writeLines(c(sprintf("ledgr %s from %s; library paths: %s", utils::packageVersion("ledgr"), find.package("ledgr"),
                       paste(.libPaths(), collapse = "; ")), "", ws119_mask(text)),
             file.path(out, "copy-without-ttr.txt"), useBytes = TRUE)
  cat(sprintf("copy without TTR: %d checks, %d FAIL\n", nrow(res), sum(res$status == "FAIL")))
  print(res[c("status", "check")], right = FALSE)
}

mode <- args[[1L]]
if (identical(mode, "make")) {
  ws119_copy_make(args[[2L]], args[[3L]])
} else if (identical(mode, "read")) {
  ws119_copy_read(args[[2L]], args[[3L]], args[[4L]], args[[5L]])
} else {
  lib <- normalizePath(args[[1L]], winslash = "/", mustWork = TRUE)
  out <- args[[2L]]
  work <- args[[3L]]
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  dir.create(work, recursive = TRUE, showWarnings = FALSE)
  deps <- ws119_nottr_deps(file.path(dirname(work), "nottr-deps"))
  st <- ws119_child(c("make", lib, file.path(work, "store")), file.path(work, "tmp-make"))
  if (st != 0L) stop("make failed")
  st <- ws119_child(c("read", lib, deps, file.path(work, "store"), out), file.path(work, "tmp-read"),
                    extra_env = c(R_LIBS_USER = file.path(work, "no-user-lib")))
  quit(status = st)
}
