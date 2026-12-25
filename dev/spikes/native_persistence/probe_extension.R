# Additional public cases after the Spike 2 review. Keep the frozen comparison intact.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "probe.R"))
feature_experiment <- function(s) {
  ledgr_experiment(s, function(ctx, params) {
    target <- ctx$flat()
    w <- params$weights
    if (!is.na(ctx$average[["A"]])) {
      target[] <- if (is.list(w)) w[[1L]] else w * 10
    }
    target
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
}
extra <- function() {
  path <- tempfile(fileext = ".duckdb")
  copy <- tempfile(fileext = ".duckdb")
  s <- make_book(path)
  ex <- feature_experiment(s)
  grid <- ledgr_grid_named(
    decimal = list(feature = list(n = 2L), strategy = list(weights = 0.1)),
    longer = list(feature = list(n = 3L), strategy = list(weights = 0.1)),
    named = list(feature = list(n = 2L), strategy = list(weights = list(front = 1, back = 2))),
    labelled = list(feature = list(n = c(window = 2L)), strategy = list(weights = 0.1)))
  x <- ledgr_sweep(ex, grid, seed = 12L)
  print(as.data.frame(x)[, c("candidate_id", "status", "final_equity")])
  stopifnot(all(x$status == "DONE"))
  id <- ledgr_sweep_save(x, s, sweep_id = "extra")
  picks <- lapply(x$candidate_id, function(k) ledgr_candidate(x, which = k))
  live <- lapply(picks, function(p) promoted(ex, p, paste0("live-", p$candidate_id)))
  ledgr_snapshot_close(s)
  stopifnot(file.copy(path, copy))
  s <- ledgr_snapshot_open(copy, verify = TRUE)
  on.exit(ledgr_snapshot_close(s))
  ex <- feature_experiment(s)
  saved <- ledgr_sweep_open(s, id)
  for (i in seq_along(picks)) {
    a <- picks[[i]]
    b <- ledgr_candidate(saved, which = a$candidate_id)
    cat(a$candidate_id, "seed equal", identical(a$execution_seed, b$execution_seed),
        "swept", x$final_equity[i], "saved", saved$final_equity[match(a$candidate_id, saved$candidate_id)], "\n")
    for (field in c("params", "feature_params")) {
      cat(field, deparse(a[[field]]), "->", deparse(b[[field]]),
          "same", identical(a[[field]], b[[field]], num.eq = FALSE), "\n")
    }
    result <- tryCatch(promoted(ex, b, paste0("saved-", b$candidate_id)), error = identity)
    cat("live qty", live[[i]]$fills$qty, "final", tail(live[[i]]$equity$equity, 1L), "\n")
    if (inherits(result, "error")) {
      cat("refused", class(result)[1L], conditionMessage(result), "\n")
    } else {
      cat("reopened qty", result$fills$qty, "final", tail(result$equity$equity, 1L),
          "same fills", identical(live[[i]]$fills, result$fills),
          "same equity", identical(live[[i]]$equity, result$equity), "\n")
    }
  }
}
extra()
