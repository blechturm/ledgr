# Unchanged build. Disposable synthetic files, including one altered copy.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../native_persistence/probe.R"))
grid <- function() {
  path <- tempfile(fileext = ".duckdb")
  s <- make_book(path)
  ex <- ledgr_experiment(s, function(ctx, params) {
    if (params$n == 2) stop("fixture")
    t <- ctx$flat()
    t[] <- params$n
    t
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  g <- ledgr_grid_named(z = list(strategy = list(n = 2L)),
                        a = list(strategy = list(n = 1L, extra = list(c(0, -0), numeric()))))
  sw <- ledgr_sweep(ex, g, seed = 12L)
  key <- ledgr_sweep_save(sw, s, sweep_id = "grid")
  ledgr_snapshot_close(s)
  read <- function(p) {
    h <- ledgr_snapshot_open(p, verify = TRUE)
    on.exit(ledgr_snapshot_close(h))
    a <- ledgr_sweep_open(h, key)
    lapply(c("candidate_id","candidate_row","status","params","feature_params","execution_seed"),
           function(k) a[[k]])
  }
  original <- read(path)
  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(path, copy))
  con <- DBI::dbConnect(duckdb::duckdb(), copy)
  DBI::dbExecute(con, "UPDATE sweeps SET grid_json = '[]'")
  DBI::dbDisconnect(con, shutdown = TRUE)
  cat("candidate states", original[[3]], "same after empty grid copy", identical(original, read(copy)), "\n")
  cat("live nested value preserved by current save", identical(original[[4]], sw$params), "\n")
}
grid()
cat("constructors", names(ledgr:::ledgr_param_constructor_registry()), "\n")
# Replay the published Stage 8 variant without editing its input.
w <- readLines(file.path(here, "../parameter_identity/probe_previous.R"), warn = FALSE)
w <- w[!startsWith(w, "observe(c(")]
w <- sub('ledgr_rule_argmax("sharpe_ratio"))', 'ledgr_rule_argmax("sharpe_ratio"), seed = 42L)', w, fixed = TRUE)
w <- append(w, c("  for (i in 1:2) {", "    a <- ledgr_candidate(wf, i)",
  "    key <- paste0('full', i)",
  "    b <- withCallingHandlers(ledgr_promote(ex, a, run_id = key), warning = function(e) {",
  "      cat(class(e)[1], '\\n'); invokeRestart('muffleWarning') })",
  "    p <- a$provenance$walk_forward",
  "    cat(p$selection_source, p$selected_train_metric_value, p$selected_test_metric_value,",
  "        a$execution_seed, b$config$engine$seed, is.null(ledgr_promotion_context(b)), '\\n')",
  "    close(b)",
  "    tryCatch(close(ledgr_promote(ex, a, run_id = key)), error = function(e) cat(class(e)[1], '\\n'))",
  "  }"), after = grep("for [(]bt in", w) - 1L)
eval(parse(text = w))
observe(c(2L, 3L))
for (n in c(1000L, 10000L)) {
  f <- data.frame(provenance_json = rep('{"build":"constant","vendor":"fixture"}', n))
  tm <- system.time(x <- ledgr:::ledgr_fact_provenance(f, rep("fixture", n), "observed"))
  cat("repeated fact input", n, "distinct outputs", length(unique(x)), "seconds", tm[["elapsed"]], "\n")
}
