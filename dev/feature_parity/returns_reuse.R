# LDG-3386: preserve unchanged definitions independently of the SMA and store
# checks. Rscript --vanilla returns_reuse.R --lib=<library> --out=<new dir>
# Add --old=<saved dir> to test a different engine against those payloads.
local({
  argv <- commandArgs(TRUE)
  arg <- function(name) sub("^[^=]+=", "", grep(paste0("^--", name, "="), argv, value = TRUE))
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))))
  lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
  out <- arg("out")
  old <- arg("old")
  stopifnot(length(lib) == 1L, length(out) == 1L, length(old) <= 1L,
            !file.exists(out), dir.create(out, recursive = TRUE))
  suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
  ns <- asNamespace("ledgr")
  source(file.path(here, "corpus.R"), local = TRUE)
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(q = 1)))
  check <- function(clock, build) {
    fixture <- function(n) build(tempfile(fileext = ".duckdb"), fx_spy, list(ledgr::ledgr_ind_returns(n)))
    original <- fixture(1L)
    on.exit(ledgr::ledgr_snapshot_close(original$snapshot))
    path <- file.path(out, paste0(clock, ".rds"))
    saveRDS(ledgr::ledgr_precompute_features(original$exp, grid), path)
    pre <- readRDS(path)
    independent <- fixture(1L)
    on.exit(ledgr::ledgr_snapshot_close(independent$snapshot), add = TRUE)
    fresh <- ledgr::ledgr_precompute_features(independent$exp, grid)
    # The independent seal can have another snapshot ID. Compare actual
    # values and planes, even when the strategy holds throughout.
    inputs <- c("snapshot_hash", "universe", "clock_kind", "history_identity", "scoring_range",
                "grid_labels", "candidate_features", "feature_union", "history_axis")
    stopifnot(identical(pre$clock_kind, clock), all(inputs %in% names(pre)),
              identical(pre[inputs], fresh[inputs]), identical(pre$payload, fresh$payload),
              identical(pre$feature_engine_version, fresh$feature_engine_version))
    run <- function(exp, payload = NULL, refusal = NULL) {
      entries <- 0L
      result <- withCallingHandlers(
        tryCatch(ledgr::ledgr_sweep(exp, grid, precomputed_features = payload), error = identity),
        oracle_entry = function(e) entries <<- entries + 1L)
      if (!is.null(refusal)) {
        stopifnot(inherits(result, refusal), entries == 0L)
        cat(clock, refusal, entries, "entries\n")
        return(invisible(NULL))
      }
      if (inherits(result, "error")) stop(result)
      stopifnot(entries == length(independent$axis), identical(as.character(result$status), "DONE"))
      as.data.frame(result)[, c("candidate_id", "status", "stop_reason", "final_equity", "n_trades")]
    }
    stopifnot(identical(run(independent$exp, pre), run(independent$exp)))
    changed <- fixture(2L)
    on.exit(ledgr::ledgr_snapshot_close(changed$snapshot), add = TRUE)
    run(changed$exp, pre, "ledgr_precomputed_feature_mismatch")
    if (length(old)) {
      saved <- readRDS(file.path(old, basename(path)))
      stopifnot(identical(saved[inputs], fresh[inputs]),
                !identical(saved$feature_engine_version, fresh$feature_engine_version))
      run(independent$exp, saved, "ledgr_precomputed_engine_mismatch")
    }
    cat(clock, "reuse matches fresh,", length(independent$axis), "entries each\n")
    data.frame(clock, snapshot_hash = pre$snapshot_hash, universe = paste(pre$universe, collapse = ","),
               start = pre$scoring_range$start, end = pre$scoring_range$end,
               history = paste(deparse(pre$history_identity), collapse = " "),
               label = pre$grid_labels, params_hash = pre$candidate_features$params_hash,
               feature = pre$feature_union$feature_id, fingerprint = pre$feature_union$fingerprint,
               engine = pre$feature_engine_version)
  }
  rows <- rbind(check("bar_native", fx_bar_native), check("declared_sessions", fx_declared))
  utils::write.csv(rows, file.path(out, "returns.csv"), row.names = FALSE)
})
