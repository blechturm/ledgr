# Probe a display-only change to one existing catalogue row in local function
# copies. The installed namespace and source files stay untouched.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 3L)
scratch <- normalizePath(args[1], mustWork = TRUE)
Sys.setenv(TMPDIR = file.path(scratch, "tmp"))
.libPaths(c("E:/ledgr-tmp/ws11b/lib", args[3]))
library(ledgr)

main <- function() {
  ns <- asNamespace("ledgr")
  variant <- new.env(parent = ns)
  copy <- function(name) {
    fn <- get(name, envir = ns, inherits = FALSE)
    environment(fn) <- variant
    assign(name, fn, envir = variant)
  }
  for (name in c("ledgr_indicator_history_catalogue", "ledgr_feature_adapters",
                 "ledgr_feature_adapter_ttr", "ledgr_feature_engine_version",
                 "ledgr_validate_precomputed_features", "ledgr_precompute_features_impl")) copy(name)
  evalq({
    original_rows <- get("ledgr_feature_adapter_ttr_rows", envir = parent.env(environment()))
    ledgr_feature_adapter_ttr_rows <- function(row) {
      rows <- original_rows(row)
      for (i in seq_along(rows)) {
        entry <- rows[[i]]
        if (entry$family == "EMA" && entry$variant == "wilder=TRUE") {
          entry$width <- paste(entry$width, "sessions")
          rows[[i]] <- entry
        }
      }
      rows
    }
  }, envir = variant)
  original <- get("ledgr_indicator_history_catalogue", envir = ns)()
  changed <- variant$ledgr_indicator_history_catalogue()
  changed_cells <- sum(as.matrix(original) != as.matrix(changed))
  stopifnot(changed_cells == 1L)

  dates <- as.Date("2024-01-08") + 0:5
  closes <- c(100, 103, 101, 105, 107, 108)
  bars <- data.frame(ts_utc = ledgr_utc(paste(dates, "21:00:00")), instrument_id = "AAA",
                     close = closes, open = closes, high = closes + 1, low = closes - 1)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(tmpdir = scratch, fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot))
  grid <- data.frame(setting = 1L)
  outcomes <- lapply(list(native = ledgr_ind_sma(3L), ttr = ledgr_ind_ttr("SMA", input = "close", n = 3L)),
    function(indicator) {
      experiment <- ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
                                     features = list(indicator), opening = ledgr_opening(cash = 10000),
                                     cost_model = ledgr_cost_zero())
      before <- ledgr_precompute_features(experiment, grid)
      validate <- function(fn, payload) tryCatch({
        fn(payload, experiment, grid)
        "accepted"
      }, error = function(e) class(e)[1L])
      after <- variant$ledgr_precompute_features_impl(experiment, grid, NULL, NULL)
      list(engine_changed = before$feature_engine_version != after$feature_engine_version,
           same_feature_union = identical(before$feature_union, after$feature_union),
           same_calculation_payload = identical(before$payload, after$payload),
           before_admission = validate(get("ledgr_validate_precomputed_features", envir = ns), before),
           old_into_changed = validate(variant$ledgr_validate_precomputed_features, before),
           rebuilt_into_changed = validate(variant$ledgr_validate_precomputed_features, after))
    })

  sink(args[2])
  on.exit(sink(), add = TRUE)
  cat("Installed ledgr", as.character(packageVersion("ledgr")), "with TTR",
      as.character(packageVersion("TTR")), "\n")
  cat("Catalogue forms by source:\n")
  print(table(original$source))
  cat("Distinct TTR families:", length(unique(original$family[original$source == "TTR"])), "\n")
  cat("TTR warmup reference rows:", nrow(ledgr_ind_ttr_warmup_rules()), "\n")
  cat("Catalogue cells changed:", changed_cells, "(TTR EMA Wilder, width text only)\n")
  cat("Six bars, one instrument, one grid candidate per payload.\n")
  for (name in names(outcomes)) {
    cat(name, "\n")
    for (field in names(outcomes[[name]])) cat("  ", field, ": ", outcomes[[name]][[field]], "\n", sep = "")
  }
}

main()
