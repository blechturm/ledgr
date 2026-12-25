# Stage 4. Run against an installed package in a fresh Rscript session.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../native_persistence/probe.R"))

attempt <- function(expr) tryCatch(expr, error = function(e) {
  cat("REFUSED", class(e)[1L], conditionMessage(e), "\n")
  NULL
})
book <- function(s, rule, features = list()) {
  ledgr_experiment(s, rule, features = features, opening = ledgr_opening(1000),
                   cost_model = ledgr_cost_zero())
}
run <- function(s, ex, params, id = NULL) {
  bt <- ledgr_run(ex, params = params, seed = 12L, run_id = id)
  on.exit(close(bt))
  info <- ledgr_run_info(s, bt$run_id)
  list(id = bt$run_id, hash = info$config_hash, feature = bt$config$features$feature_set_hash,
       qty = ledgr_results(bt, "fills")$qty,
       final = tail(ledgr_results(bt, "equity")$equity, 1))
}
pair <- function(s, tag, a, b, x, y) {
  cat("\n", tag, "\n", sep = "")
  first <- run(s, a, x)
  again <- run(s, a, x)
  second <- run(s, b, y)
  fresh <- run(s, b, y, paste0("fresh-", tag))
  cat("legitimate repeat", identical(first, again), "same default ID", identical(first$id, second$id),
      "fresh hashes equal", identical(first$hash, fresh$hash),
      "same feature hash", is.character(first$feature) && identical(first$feature, fresh$feature), "\n")
  cat("A / B / forced fresh B, qty", first$qty, second$qty, fresh$qty,
      "final", first$final, second$final, fresh$final, "\n")
}
position <- function(ctx, params) {
  target <- ctx$flat()
  target[] <- params[[1L]]
  target
}
signals <- function(ctx, params) {
  target <- ctx$flat()
  target[] <- ctx$signal[["A"]]
  target
}
indicator <- function(w, capture) {
  force(w)
  if (capture) {
    ledgr_indicator("weight", function(window) if (is.list(w)) 2 else w[[1L]], 1L)
  } else {
    ledgr_indicator("weight", function(window, params) {
      if (is.list(params$w)) 2 else params$w[[1L]]
    }, 1L, params = list(w = w))
  }
}
custom <- function(s, tag, x, y, capture) {
  ia <- indicator(x, capture)
  ib <- indicator(y, capture)
  a <- book(s, signals, ledgr_feature_map(signal = ia))
  b <- book(s, signals, ledgr_feature_map(signal = ib))
  fingerprint <- ledgr:::ledgr_indicator_fingerprint
  cat(tag, "indicator fingerprints equal", identical(fingerprint(ia), fingerprint(ib)), "\n")
  g <- data.frame(dummy = 1)
  pre <- ledgr_precompute_features(a, g)
  for (ex in list(a, b)) {
    z <- ledgr_sweep(ex, g, seed = 12L, stop_on_error = TRUE)
    cat("sweep fresh", z$final_equity, "with A precompute ")
    attempt(cat(ledgr_sweep(ex, g, precomputed_features = pre, seed = 12L,
                            stop_on_error = TRUE)$final_equity, "\n"))
  }
  pair(s, tag, a, b, list(), list())
}
grids <- function(x) {
  df <- as.data.frame(x, stringsAsFactors = FALSE)
  sg <- do.call(ledgr_strategy_grid, x)
  list(frame = df, strategy = sg, crossed = ledgr_grid_cross(strategy = sg),
       crossed_frame = ledgr_grid_cross(strategy = df),
       named = ledgr_grid_named(one = list(strategy = x)))
}
routes <- function(s) {
  ex <- book(s, position)
  x <- list(z = 1, a = 2)
  pair(s, "direct", ex, ex, x, rev(x))
  for (values in list(x, rev(x))) {
    gs <- grids(values)
    for (nm in names(gs)) attempt({
      z <- ledgr_sweep(ex, gs[[nm]], seed = 12L, stop_on_error = TRUE)
      pick <- ledgr_candidate(z, which = z$candidate_id)
      cat(names(values), nm, pick$candidate_id, deparse(pick$params), pick$execution_seed,
          z$final_equity, "\n")
    })
  }
}
main <- function() {
  s <- make_book(tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(s))
  ex <- experiment(s)
  x <- c(front = 1, back = 2)
  y <- rev(x)
  pair(s, "order", ex, ex, list(weights = x), list(weights = y))
  pair(s, "shape", ex, ex, list(weights = c(1, 2)), list(weights = list(1, 2)))
  pair(s, "control", ex, ex, list(weights = 3), list(weights = 4))
  routes(s)
  for (capture in c(FALSE, TRUE)) {
    tag <- if (capture) "capture" else "param"
    attempt(custom(s, paste0(tag, "-order"), x, y, capture))
    attempt(custom(s, paste0(tag, "-shape"), c(1, 2), list(1, 2), capture))
    attempt(custom(s, paste0(tag, "-control"), 3, 4, capture))
  }
}
if (sys.nframe() == 0L) main()
