# Operator test 5 and the seed check of the private first look. Prints counts,
# booleans, grid row numbers, magnitudes of differences and names of R
# functions only; no result value, instrument, date or identifier.
#   Rscript --vanilla test5_seed.R <reference_root> <candidate_root> <ledgr_lib> <ledgr_repo> <recorded worker dir>
a <- commandArgs(TRUE)
rd <- function(root, w, t) utils::read.csv(file.path(root, w, "r1", paste0(t, ".csv")), colClasses = "character",
                                           na.strings = character(), check.names = FALSE)
num <- function(v) suppressWarnings(as.numeric(v))
rel <- function(x, y) { d <- abs(x - y) / pmax(abs(x), abs(y)); d[x == y] <- 0; d }
# 1. Does a sweep candidate equal the single run of the same strategy, on each side?
for (side in 1:2) {
  eq <- rd(a[[side]], "w2_minvar", "equity"); eq <- eq[order(eq$ts_utc, method = "radix"), ]
  sw <- rd(a[[side]], "w4_sweep", "sweep_candidates"); sw <- sw[order(num(sw$candidate_row)), ]
  hit <- which(sw$final_equity == eq$equity[[nrow(eq)]])
  cat(c("reference", "candidate")[side], "| sweep rows whose final equity equals the single run's exactly:", length(hit),
      "| grid row", paste(sw$candidate_row[hit], collapse = ","), "\n")
}
sx <- rd(a[[1L]], "w4_sweep", "sweep_candidates"); sy <- rd(a[[2L]], "w4_sweep", "sweep_candidates")
sx <- sx[order(num(sx$candidate_row)), ]; sy <- sy[order(num(sy$candidate_row)), ]
for (col in c("final_equity", "total_return", "annualized_return", "volatility", "sharpe_ratio", "max_drawdown", "n_trades", "win_rate", "avg_trade", "time_in_market")) {
  cat(sprintf("sweep %-18s differing rows %s | largest relative difference %.1e\n", col,
              paste(sx$candidate_row[sx[[col]] != sy[[col]]], collapse = ","), max(rel(num(sx[[col]]), num(sy[[col]])), na.rm = TRUE)))
}
cat("sweep params equal as text:", all(sx$params == sy$params), "| seeds: equal rows", sum(sx$execution_seed == sy$execution_seed),
    "of", nrow(sx), "| distinct per side", length(unique(sx$execution_seed)), length(unique(sy$execution_seed)), "\n")
wx <- rd(a[[1L]], "w4_wf", "wf_scores"); wy <- rd(a[[2L]], "w4_wf", "wf_scores")
ord <- function(d) d[order(num(d$fold_seq), d$window, d$metric_name, d$n_trades, num(d$metric_value), method = "radix"), ]
wx <- ord(wx); wy <- ord(wy)
r <- rel(num(wx$metric_value), num(wy$metric_value))
cat("walk-forward metric values differing:", sum(wx$metric_value != wy$metric_value), "of", nrow(wx),
    "| largest relative difference", sprintf("%.1e", max(r, na.rm = TRUE)),
    "| by window:", paste(sprintf("%s %d", names(table(wx$window[wx$metric_value != wy$metric_value])),
                                 table(wx$window[wx$metric_value != wy$metric_value])), collapse = ", "),
    "| metrics involved:", paste(sort(unique(wx$metric_name[wx$metric_value != wy$metric_value])), collapse = ","), "\n")
cat("walk-forward seeds: equal rows", sum(wx$execution_seed == wy$execution_seed), "of", nrow(wx),
    "| missing on the reference", sum(wx$execution_seed == "NA"), "| missing on the candidate", sum(wy$execution_seed == "NA"), "\n")
# 2. Do the four strategies draw random numbers? Static scan of each strategy
#    and of every function in its enclosing environments below the global one.
.libPaths(c(normalizePath(a[[3L]], winslash = "/"), .libPaths())); suppressMessages(library(ledgr))
source(file.path(a[[5L]], "common.R"))
for (e in parse(file.path(a[[5L]], "worker.R"), keep.source = FALSE)) {
  if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.name(e[[2L]]) &&
      as.character(e[[2L]]) %in% c("history_strategy", "scale_momentum")) eval(e, globalenv())
}
rng <- c("runif", "rnorm", "sample", "sample.int", "rbinom", "rexp", "rpois", "rt", "rchisq", "rgamma", "rbeta", "set.seed",
         ".Random.seed", "RNGkind", "mvrnorm", "rmultinom", "rlnorm", "rweibull", "rcauchy", "rlogis", "rgeom", "rhyper",
         "rnbinom", "rsignrank", "rwilcox", "rmvnorm", "rstudent", "jitter")
scan <- function(fn) {
  found <- intersect(all.names(body(fn)), rng)
  env <- environment(fn); helpers <- 0L
  while (!identical(env, globalenv()) && !identical(env, emptyenv()) && !isNamespace(env)) {
    for (n in ls(env, all.names = TRUE)) {
      v <- get(n, envir = env)
      if (is.function(v) && !is.primitive(v)) { found <- union(found, intersect(all.names(body(v)), rng)); helpers <- helpers + 1L }
    }
    env <- parent.env(env)
  }
  sprintf("random-number calls: %s | helper functions scanned %d", if (length(found)) paste(found, collapse = ",") else "none", helpers)
}
minvar <- function(commit, labels) port_flat_strategy(eval_chunks(article_chunks(a[[4L]], commit), labels)$min_variance)
cat("accepted article strategy |", scan(minvar(accepted_minvar_commit, c("strategy", "strategy-params"))), "\n")
cat("tag article strategy      |", scan(minvar(tag_commit, c("strategy-params", "strategy"))), "\n")
cat("history strategy          |", scan(history_strategy), "\n")
cat("walk-forward momentum     |", scan(scale_momentum), "\n")
