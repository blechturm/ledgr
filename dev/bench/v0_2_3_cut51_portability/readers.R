# Run from the checkout with an installed package on R_LIBS. Synthetic only.
# Use "before" with the accepted admission build to expose eager attachment.
library(ledgr)
source("tests/testthat/helper-data.R")
before <- identical(commandArgs(trailingOnly = TRUE), "before")
s <- availability_snapshot(list(AAA = c(10, 11, NA, 13), CLOCK = rep(1, 4)))
exp <- ledgr_experiment(s, function(ctx, params) c(AAA = 1, CLOCK = 1),
  opening = ledgr_opening(1000, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
  valuation_policy = ledgr_valuation_stale(0, exhausted = "freeze"),
  cost_model = ledgr_cost_zero())
embedded <- ledgr_run(exp, run_id = "embedded")
cfg <- embedded$config
close(embedded)
substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
ledgr_snapshot_close(s)
source_path <- normalizePath(s$db_path, winslash = "/")
local_store <- ledgr_snapshot_from_df(constant_bars(list(AAA = rep(42, 4))),
  snapshot_id = s$snapshot_id, db_path = tempfile(fileext = ".duckdb"))
cfg$db_path <- local_store$db_path
ledgr_snapshot_close(local_store)
ledgr:::ledgr_run_config(cfg, run_id = "external", history_substrate = substrate,
  snapshot_source = source_path)
bt <- ledgr_run_open(local_store, "external")
ns <- asNamespace("ledgr")
seen <- new.env(parent = emptyenv())
trace("rapi_prepare", where = asNamespace("duckdb"), print = FALSE,
  tracer = quote(seen$sql <- c(seen$sql, as.character(query))))
trace("ledgr_prove_source", where = ns, print = FALSE,
  tracer = quote(seen$proof <- seen$proof + 1L))
trace("ledgr_snapshot_hash", where = ns, print = FALSE,
  tracer = quote(seen$hash <- seen$hash + 1L))
trace("ledgr_diagnostic_validate_run", where = ns, print = FALSE,
  tracer = quote(seen$validation <- seen$validation + 1L))
trace("ledgr_diagnostic_decode", where = ns, print = FALSE,
  tracer = quote(seen$decode <- seen$decode + 1L))
observe <- function(expr) {
  seen$sql <- character()
  seen$proof <- seen$hash <- seen$validation <- seen$decode <- 0L
  time <- system.time(force(expr), gcFirst = FALSE)
  sql <- trimws(gsub("[[:space:]]+", " ", seen$sql))
  writes <- grep("^(INSERT|DELETE|UPDATE|MERGE|COPY|CREATE|DROP|ALTER) ", sql, value = TRUE)
  temp <- grep("^CREATE TEMP TABLE temp_fills_[[:xdigit:]]+ ", writes, value = TRUE)
  if (length(temp)) {
    stopifnot(length(temp) == 1L)
    name <- strsplit(temp, " ", fixed = TRUE)[[1L]][4L]
    own <- startsWith(writes, paste0("CREATE TEMP TABLE ", name, " ")) |
      startsWith(writes, paste0("INSERT INTO ", name, " ")) |
      writes == paste("DROP TABLE IF EXISTS", name)
    # Standalone fills close a temporary connection, which drops the
    # table implicitly. Held reads perform an explicit DROP.
    stopifnot(sum(own) %in% 2:3, any(startsWith(writes, paste0("INSERT INTO ", name, " "))))
    writes <- writes[!own]
  }
  c(attach = sum(startsWith(sql, "ATTACH ")), detach = sum(startsWith(sql, "DETACH ")),
    path = sum(grepl(source_path, sql, fixed = TRUE)), writes = length(writes),
    proof = seen$proof, hash = seen$hash, validation = seen$validation, decode = seen$decode,
    elapsed = unname(time[["elapsed"]]))
}
ledgr:::ledgr_snapshot_verified_reset()
reads <- rbind(
  list = observe(ledgr_run_list(local_store)),
  info = observe(ledgr_run_info(local_store, "external")),
  compare = observe(ledgr_run_compare(local_store)),
  ledger = observe(ledgr_results(bt, "ledger")),
  equity = observe(ledgr_results(bt, "equity")),
  returns = observe(ledgr_results(bt, "returns")),
  metrics = observe(ledgr_compute_metrics(bt)),
  fills = observe(ledgr_run_fills(bt)),
  trades = observe(ledgr_results(bt, "trades")),
  diagnostics = observe(ledgr_results(bt, "diagnostics")),
  explain = observe(ledgr_run_explain(bt, "AAA")),
  completion = observe(ledgr_run_completion(bt)),
  summary = observe(invisible(capture.output(summary(bt))))
)
print(reads)
control <- observe(ledgr_run_label(local_store, "external", "probe"))
stopifnot(control["writes"] > 0L, all(reads[, "writes"] == 0L))
if (before) {
  stopifnot(reads["ledger", "attach"] > 0L, reads["metrics", "decode"] > 0L,
    reads["list", "attach"] > 0L, reads["fills", "proof"] == 0L)
} else {
  stopifnot(all(reads[1:7, 1:8] == 0L),
    all(reads[8:13, c("attach", "detach", "path", "proof")] == 1L),
    reads["fills", "hash"] == 1L, sum(reads[, "hash"]) == 1L,
    all(reads[8:9, "decode"] == 0L), reads["diagnostics", "validation"] == 1L,
    all(reads[10:13, "decode"] > 0L))
}
close(bt)
ledgr_snapshot_close(local_store)
cat(if (before) "BEFORE_REPRODUCED\n" else "READERS_PASS\n")
