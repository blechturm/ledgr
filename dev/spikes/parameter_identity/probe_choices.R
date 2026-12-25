# Current-package observations for the Stage 4 product questions.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "probe_stage4.R"))
make_domain <- function(s) {
  book(s, function(ctx, params) {
    t <- ctx$flat()
    w <- params$w
    t[] <- if (is.factor(w)) 2 else if (inherits(w, "POSIXct")) 3 else
      if (is.list(w)) w$risk$max else if (is.numeric(w) && 1 / w < 0) 5 else 1
    t
  })
}
domain <- function(s) {
  ex <- make_domain(s)
  values <- list(factor = factor("a", levels = c("b", "a")),
                 time = as.POSIXct("2025-01-01", tz = "UTC"), nested = list(risk = list(max = 4)),
                 minus = -as.numeric("0"), plus = as.numeric("0"))
  stopifnot(1 / values$plus == Inf, 1 / values$minus == -Inf)
  for (key in names(values)) attempt({
    w <- values[[key]]
    z <- run(s, ex, list(w = w), key)
    cat(key, "direct", z$final, "\n")
    routes <- if (is.list(w)) c("named", "strategy") else c("named", "strategy", "frame")
    for (route in routes) attempt({
      cat(key, route, " ")
      g <- switch(route, named = ledgr_grid_named(one = list(strategy = list(w = w))),
                  strategy = ledgr_strategy_grid(w = w), frame = data.frame(w = w))
      sw <- ledgr_sweep(ex, g, seed = 12L, stop_on_error = TRUE)
      pick <- ledgr_candidate(sw, which = sw$candidate_id)
      cat(deparse(pick$params$w), sw$final_equity, "\n")
    })
  })
  pair(s, "sign", ex, ex, list(w = values$plus), list(w = values$minus))
  pair(s, "class-factor", ex, ex, list(w = values$factor), list(w = "a"))
  pair(s, "class-time", ex, ex, list(w = values$time), list(w = "2025-01-01T00:00:00Z"))
  grid <- do.call(ledgr_grid_named, lapply(values, function(w) list(strategy = list(w = w))))
  sw <- ledgr_sweep(ex, grid, seed = 12L, stop_on_error = TRUE)
  ledgr_sweep_save(sw, s, sweep_id = "domain")
}
feature <- function(s) {
  for (def in list(ledgr_ind_sma(ledgr_param("n")),
                   ledgr_ind_ttr_outputs("BBands", "close", n = ledgr_param("n")))) attempt({
    map <- if (inherits(def, "ledgr_parameterized_indicator")) ledgr_feature_map(mean2 = def) else ledgr_feature_map(def)
    ex <- book(s, function(ctx, params) ctx$flat(), map)
    for (n in list(2L, c(window = 2L))) attempt({
      bt <- ledgr_run(ex, feature_params = list(n = n), seed = 12L)
      cat("feature", deparse(n), bt$run_id, substr(bt$config$features$feature_set_hash, 1, 12),
          vapply(bt$config$features$defs, function(d) d$id, ""), "\n")
      close(bt)
    })
  })
}
draw_rule <- function(ctx, params) {
  t <- ctx$flat()
  t[] <- params$base + ctx$pulse_seed %% 5L
  t
}
draws <- function(s) {
  ex <- book(s, draw_rule)
  spec <- list(strategy = list(base = 1))
  g <- ledgr_grid_named(red = spec, blue = spec)
  for (grid in list(g, ledgr_grid_named(blue = spec, red = spec))) attempt({
    sw <- ledgr_sweep(ex, grid, seed = 12L, stop_on_error = TRUE)
    for (k in sw$candidate_id) {
      pick <- ledgr_candidate(sw, which = k)
      cat(k, pick$execution_seed, sw$final_equity[match(k, sw$candidate_id)], "\n")
    }
  })
  direct <- data.frame(base = 1)
  label <- ledgr_sweep(ex, direct, seed = 12L)$candidate_id
  named <- do.call(ledgr_grid_named, setNames(list(spec), label))
  for (route in list(direct, named)) {
    z <- ledgr_sweep(ex, route, seed = 12L, stop_on_error = TRUE)
    p <- ledgr_candidate(z, which = label)
    cat("fixed label", label, deparse(p$params), p$execution_seed, z$final_equity, "\n")
  }
  folds <- ledgr_folds_rolling("2025-01-01", "2025-01-05", train_window = "2 days", test_window = "2 days")
  attempt(walk_order(folds))
  for (grid in list(ledgr_grid_named(red = spec), ledgr_grid_named(blue = spec),
                    ledgr_grid_named(red = spec, blue = list(strategy = list(base = 2))), g)) attempt({
    cat("walk-forward", grid$labels, "\n")
    walk(grid, folds)
  })
}
walk_order <- function(folds) {
  paths <- c(tempfile(fileext = ".duckdb"), tempfile(fileext = ".duckdb"))
  ledgr_snapshot_close(make_book(paths[1L]))
  stopifnot(file.copy(paths[1L], paths[2L]))
  once <- function(path, x) {
    s <- ledgr_snapshot_open(path, verify = TRUE)
    on.exit(ledgr_snapshot_close(s))
    wf <- ledgr_walk_forward(book(s, position), ledgr_grid_named(one = list(strategy = x)),
                             folds, ledgr_rule_argmax("annualized_return"), seed = 12L)
    bt <- wf$test_runs[[1L]]
    on.exit(close(bt), add = TRUE, after = FALSE)
    cat("walk order", names(x), unique(wf$scores$session_id), bt$run_id,
        "qty", ledgr_results(bt, "fills")$qty, "\n")
  }
  x <- list(z = 1, a = 2)
  once(paths[1L], x)
  once(paths[1L], rev(x))
  once(paths[2L], rev(x))
}
walk <- function(grid, folds) {
  path <- tempfile(fileext = ".duckdb")
  s <- make_book(path)
  ex <- book(s, draw_rule)
  wf <- attempt(withCallingHandlers(
    ledgr_walk_forward(ex, grid, folds, ledgr_rule_argmax("annualized_return"), seed = 12L),
    error = function(e) {
      # Inspect the package's own pending write on failure, before stack unwinding.
      for (frame in sys.frames()) if (exists("score_rows", frame, inherits = FALSE)) {
        rows <- frame$score_rows
        if (!is.data.frame(rows)) next
        key <- c("session_id", "fold_seq", "window", "candidate_key", "metric_name")
        cat("pending scores", nrow(rows), "duplicate primary keys", sum(duplicated(rows[key])), "\n")
        break
      }
    }))
  if (!is.null(wf)) {
    print(unique(as.data.frame(wf$scores)[c("candidate_label", "window", "execution_seed", "status")]))
    lapply(wf$test_runs, close)
  }
  ledgr_snapshot_close(s)
  db <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(db, shutdown = TRUE))
  print(DBI::dbGetQuery(db, paste("SELECT (SELECT count(*) FROM runs) AS runs,",
    "(SELECT count(*) FROM walk_forward_sessions) AS sessions,",
    "(SELECT count(*) FROM walk_forward_scores) AS scores")))
}
study <- function() {
  path <- tempfile(fileext = ".duckdb")
  s <- make_book(path)
  domain(s)
  ledgr_snapshot_close(s)
  s <- ledgr_snapshot_open(path, verify = TRUE)
  on.exit(ledgr_snapshot_close(s))
  ex <- make_domain(s)
  sw <- ledgr_sweep_open(s, "domain")
  for (k in sw$candidate_id) attempt({
    pick <- ledgr_candidate(sw, which = k)
    z <- promoted(ex, pick, paste0("promote-", k))
    cat(k, "reopened", deparse(pick$params$w), sw$final_equity[match(k, sw$candidate_id)],
        "promoted", tail(z$equity$equity, 1), "\n")
  })
  feature(s)
  draws(s)
}
if (sys.nframe() == 0L) study()
