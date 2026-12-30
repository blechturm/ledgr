# Usage: Rscript --vanilla pin_direct_1_unions.R <arm-lib> <checkout> <records> <fresh-out> <pin|current>
# Reuse the union census and the existing public-precompute route. No sweep
# or unported workload runs. Original recorded values are the pin endpoints.
a <- commandArgs(TRUE)
stopifnot(length(a) == 5L, a[5] %in% c("pin","current"), !dir.exists(a[[4L]]),
          startsWith(a[[4L]], "E:/ledgr-tmp/pin-port-all/prep20/review-1/"))
pin <- a[5] == "pin"
.libPaths(c(normalizePath(a[[1L]], winslash = "/"), .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(normalizePath(getNamespaceInfo("ledgr","path")), normalizePath(file.path(a[1],"ledgr"))))
marker <- if (pin) "LEDGR_INSTALLED_FROM_COMMIT" else "SOURCE_COMMIT.txt"
stopifnot(startsWith(readLines(file.path(a[1], marker))[1], if (pin) "7f65733f" else "40343f75"))
dir.create(a[[4L]], recursive = TRUE); out <- a[[4L]]
root <- a[[2L]]; records <- a[[3L]]
# The census is reused literally in this session, with its own commandArgs.
args_census <- c(file.path(records, "gate"), "E:/ledgr-tmp/pin-port-all/prep11-result/identity_checks.csv", file.path(out, "census.csv"))
env <- new.env(parent = globalenv()); env$commandArgs <- function(...) args_census
sys.source(file.path(root, "dev/audit/ws3_ws9/parity/pin_union_census.R"), env)
d <- read.csv(file.path(out, "census.csv"), colClasses = "character")
d <- d[d$in_identity_inventory == "FALSE", ]
stopifnot(nrow(d) == 47L, length(unique(d$workload)) == 45L, sum(d$empty_union == "TRUE") == 45L,
  !anyDuplicated(d[c("workload", "path")]), setequal(d$workload[d$empty_union == "FALSE"],
    c("witness_sweep", "witness_prefix_reads_sweep")),
  identical(readLines(file.path(out, "census.csv")), readLines("E:/ledgr-tmp/pin-port-all/prep19/union_census.csv")))
for (e in parse(file.path(dirname(normalizePath(records)), "pin-src-7f65733f/dev/lean_core/parity/loop_workloads.R")))
  if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.symbol(e[[2L]]) &&
      as.character(e[[2L]]) %in% c("lw_bars", "lw_feature_map")) eval(e)
for (e in parse(file.path(root, "dev/audit/ws3_ws9/parity/pin_capture_identity.R")))
  if (is.call(e) && identical(e[[1L]], as.name("<-")) && identical(e[[2L]], as.name("hold"))) eval(e)
# These two recipes share the same declarations and grid. The existing
# ancillary hold constructor admits the feature inputs without invoking a
# strategy. 40343f75:R/sweep.R:399,425,2158-2164 uses only candidate fingerprints.
nonempty <- local({
  s <- ledgr_snapshot_from_df(lw_bars(c(A = 30, B = 45, C = 12), 14L, drift = 0.05),
    db_path = file.path(out, "feature-input.duckdb"), snapshot_id = "lw_witness")
  tryCatch({
    e <- ledgr_experiment(s, hold, features = lw_feature_map(), opening = ledgr_opening(cash = 5000),
      cost_model = ledgr_cost_zero(), portfolio_state = list(n = 0L, tag = "start"))
    g <- ledgr_grid_named(a = list(strategy = list(k = 1)), b = list(strategy = list(k = 2)))
    pre <- ledgr_precompute_features(e, g)
    cf <- pre$candidate_features
    fp <- unlist(cf$feature_fingerprints, use.names = FALSE)
    stopifnot(nrow(cf) == 2L, all(cf$status == "ok"), all(lengths(cf$feature_fingerprints) == 2L),
      length(unique(fp)) == 2L, setequal(fp, pre$feature_union$fingerprint),
      all(vapply(cf$feature_ids, function(x) identical(unname(x), c("sma_3", "sma_5")), TRUE)))
    empty <- if (!pin) {
      blank <- ledgr_precompute_features(ledgr_experiment(s, hold, opening = ledgr_opening(cash = 5000),
        cost_model = ledgr_cost_zero()), g)$candidate_features
      stopifnot(all(blank$status == "ok"), all(lengths(blank$feature_fingerprints) == 0L),
                length(unique(blank$feature_set_hash)) == 1L, !anyNA(blank$feature_set_hash))
      blank$feature_set_hash[1]
    }
    list(value = fp, hashes = cf$feature_set_hash, empty = empty,
      reason = "public precompute with ancillary hold and original SMA declarations and grid, no sweep")
  }, finally = ledgr_snapshot_close(s))
})
d$empty_control <- if (pin) NA_character_ else nonempty$empty
d$current <- NA_character_; d$state <- "unavailable evidence"; d$owner <- ""
d$recorded_union <- d$current_union <- d$recorded_rule <- ""
d$reason <- nonempty$reason
for (i in seq_len(nrow(d))) {
  record <- readRDS(file.path(records, "gate", paste0(d$workload[i], ".rds")))[[d$path[i]]]
  attrs <- record$sweep_attrs
  u <- attrs$value[attrs$attribute == "feature_union"]
  stopifnot(length(u) == 1L)
  old <- regmatches(u, gregexpr("[0-9a-f]{64}", u))[[1L]]
  stopifnot(identical(u, paste0("A9:character[", length(old), "](",
    paste(sprintf("64:%s", old), collapse = ""), ")")))
  # The pin's recorded union is an ordered character vector. Check its
  # canonical JSON attribute and digest (pin R/precompute-features.R:628).
  json <- yyjsonr::write_json_str(list(feature_fingerprints = old), opts = yyjsonr::opts_write_json(auto_unbox = TRUE))
  attr(json, "ledgr_canonical_json") <- TRUE
  d$recorded_rule[i] <- digest::digest(json, algo = "sha256")
  stopifnot(identical(d$recorded_rule[i], d$value[i]))
  d$recorded_union[i] <- paste(old, collapse = ";")
  if (d$empty_union[i] == "TRUE") {
    stopifnot(length(old) == 0L)
    if (!pin) stopifnot(nonempty$empty != d$value[i])
    d$reason[i] <- "Pin empty reproduced. Workload not run on current, emptiness unobserved. Cut 55 LDG-3404 changes the empty hash (public control only)."
  } else {
    stopifnot(length(old) == 2L, identical(record$sweep$candidate_id, c("a", "b")),
      identical(record$sweep$params, sprintf("L4:list[1](@1:kA7:numeric[1](1:%d))", 1:2)),
      identical(record$sweep$feature_params, rep("L4:list[0]()", 2)))
    if (pin) {
      stopifnot(setequal(old, nonempty$value), length(nonempty$hashes) == 2L, all(nonempty$hashes == d$value[i]))
      next
    }
    d$current_union[i] <- paste(sort(unique(nonempty$value), method = "radix"), collapse = ";")
    d$current[i] <- nonempty$hashes[1]
    stopifnot(length(nonempty$hashes) == 2L, all(nonempty$hashes == d$current[i]))
  }
  if (!is.na(d$current[i])) {
    d$state[i] <- if (d$value[i] == d$current[i]) "independently established agreement" else "attributed difference"
    if (d$state[i] == "attributed difference") d$owner[i] <- "Cut 55 / LDG-3404, tickets.yml:27517-27521,27529-27536 (indicator and feature-set records), Cut 54 LDG-3397:27049-27055 (indicator params)"
  }
}
for (n in names(d)) if (is.character(d[[n]])) d[[n]] <- gsub("[A-Za-z]:[/\\\\]+[Uu]sers[/\\\\]+[^/\\\\ ;:\"']+", "<home>", d[[n]], perl = TRUE)
if (pin) {
  checked <- d[d$empty_union == "FALSE",c("workload","path","recorded_union","value")]
  checked$precomputed_union <- paste(sort(unique(nonempty$value), method = "radix"), collapse = ";")
  checked$precomputed_hash <- nonempty$hashes[1]
  write.csv(checked, file.path(out, "pin_check.csv"), row.names = FALSE)
  quit(status = 0)
}
write.csv(d, file.path(out, "union_values.csv"), row.names = FALSE)
print(table(d$state)); cat("Non-empty route:", nonempty$reason, "\n")
