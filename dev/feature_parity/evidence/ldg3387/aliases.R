# Pass an installed library and a new CSV path. Use the same WS91 fixtures on both builds.
local({
  args <- commandArgs(TRUE)
  suppressPackageStartupMessages(library(ledgr, lib.loc = args[[1L]]))
  ns <- asNamespace("ledgr")
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))))
  source(file.path(here, "../..", "corpus.R"), local = TRUE)
  strategy <- function(ctx, params) {
    if (!identical(ctx$signal, ctx[[params$id]])) stop("alias mismatch")
    ctx$hold()
  }
  measure <- function(clock, build, ind) {
    fx <- build(tempfile(fileext = ".duckdb"), strategy, ledgr_feature_map(signal = ind))
    on.exit(ledgr_snapshot_close(fx$snapshot))
    run <- ledgr_run(fx$exp, params = list(id = ind$id), run_id = "native")
    on.exit(close(run), add = TRUE, after = FALSE)
    info <- ledgr_run_info(fx$snapshot, "native")
    def <- ns$ledgr_precompute_feature_def_from_indicator(ind)
    data.frame(clock, id = ind$id, alias = "signal", snapshot = ledgr_snapshot_info(fx$snapshot)$snapshot_hash,
               fingerprint = ns$ledgr_indicator_fingerprint(ind),
               active = ns$ledgr_active_feature_fingerprint(def),
               config = info$config_hash, engine = ns$ledgr_feature_engine_version())
  }
  defs <- list(ledgr_ind_sma(20), ledgr_ind_ema(10), ledgr_ind_rsi(14), ledgr_ind_returns(1),
               ledgr_indicator("ema_7", function(window) 42, requires_bars = 8))
  rows <- lapply(defs, function(ind) rbind(measure("bar_native", fx_bar_native, ind),
                                          measure("declared_sessions", fx_declared, ind)))
  now <- do.call(rbind, rows)
  stopifnot(nrow(now) == 10L, !anyNA(now), !file.exists(args[[2L]]))
  write.csv(now, args[[2L]], row.names = FALSE)
  if (length(args) == 3L) {
    base <- read.csv(args[[3L]], colClasses = "character")
    changed <- now$id %in% c("sma_20", "ema_10", "rsi_14")
    for (field in c("clock", "id", "alias", "snapshot")) stopifnot(identical(base[[field]], now[[field]]))
    for (field in c("fingerprint", "active", "config")) {
      cat(field, "changed on", paste(now$id[base[[field]] != now[[field]]], collapse = ", "), "\n")
      stopifnot(identical(base[[field]] != now[[field]], changed))
    }
    stopifnot(all(base$engine != now$engine))
  }
})
