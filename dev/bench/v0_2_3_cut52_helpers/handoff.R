# WS87. Rscript --vanilla handoff.R <empty scratch directory> write|read|repeat|ascii or publish-write|publish-read
# Fresh installed processes in order. The author alone has package version 1.
library(ledgr)
args <- commandArgs(TRUE)
box <- normalizePath(args[1], winslash = "/", mustWork = TRUE)
mode <- match.arg(args[2], c("write", "read", "repeat", "ascii", "publish-write", "publish-read"))
marker <- file.path(box, "pulse")
hook <- file.path(box, "loaded")
script <- file.path(box, "research.R")
trap <- file.path(box, "sentinel.R")
original <- file.path(box, "sender", "author.duckdb")
moved <- file.path(box, "recipient", "received.duckdb")
if (mode %in% c("write", "publish-write")) {
  stopifnot(dir.create(dirname(original)), dir.create(dirname(moved)))
}
handoff <- function() {
  incoming <- file.path(dirname(moved), basename(original))
  stopifnot(file.copy(original, incoming), file.rename(incoming, moved),
            identical(unname(tools::md5sum(original)), unname(tools::md5sum(moved))),
            file.remove(original), !file.exists(original))
}
if (!mode %in% c("write", "publish-write")) {
  stopifnot(!file.exists(original), !file.exists(script), file.exists(moved))
}
make <- function(fn) ledgr_experiment(s, fn, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
plain <- function(ctx, params) c(AAA = params$goal)
private <- function(ctx, params) c(AAA = ws87research::size(params$goal))
lib <- .libPaths()
install <- function(v) {
  path <- file.path(box, paste0("v", v))
  pkg <- file.path(path, "src")
  stopifnot(dir.create(file.path(pkg, "R"), recursive = TRUE))
  writeLines(c("Package: ws87research", paste0("Version: ", v, ".0"),
    "Title: Probe", "Description: Disposable research function.", "License: MIT",
    "Author: Probe", "Maintainer: Probe <probe@example.org>"), file.path(pkg, "DESCRIPTION"))
  writeLines("export(size)", file.path(pkg, "NAMESPACE"))
  writeLines(c(sprintf(".onLoad <- function(...) file.create(%s)", deparse(hook)),
    sprintf("size <- function(x) x * %d", v)), file.path(pkg, "R", "size.R"))
  status <- system2(file.path(R.home("bin"), "R"), c("CMD", "INSTALL", "--no-test-load",
    "--no-help", "-l", shQuote(path), shQuote(pkg)), stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(status, "status"))) stop(paste(status, collapse = "\n"))
  .libPaths(c(path, lib))
}
# WS88 uses a separate box. Only a closed database crosses to the reader.
if (mode == "publish-write") {
  install(1L)
  source("tests/testthat/helper-data.R")
  s <- availability_snapshot(list(A = c(NA, 10, 10, 10), B = c(20, 21, NA, NA), C = 10:13),
                             db_path = original, knowledge_time = NULL)
  # WS90 runs publication with all three kinds, including an empty prefix.
  for (id in c("A", "B", "C")) {
    fn <- switch(id,
      A = function(ctx, params) keep_book(ctx),
      B = ledgr_signal_strategy(function(ctx) {
        ws87research::size(1)
        stats::setNames(ifelse(ctx$position == 2, "LONG", "FLAT"), ctx$universe)
      }, long_qty = 2),
      C = function(ctx, params) { ws87research::size(1); ctx$hold() })
    h <- if (id == "A") list(keep_book = function(ctx) { ws87research::size(1); ctx$hold() }) else list()
    ex <- ledgr_experiment(s, fn, helpers = h,
      opening = ledgr_opening(1000, positions = setNames(2, id), cost_basis = setNames(9, id)),
      valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
    close(ledgr_run(ex, run_id = id))
  }
  con <- ledgr:::get_connection(s)
  DBI::dbExecute(con, "UPDATE runs SET status = CASE WHEN run_id='B' THEN 'RUNNING' ELSE 'FAILED' END")
  DBI::dbExecute(con, "UPDATE run_telemetry SET status = (SELECT status FROM runs WHERE runs.run_id=run_telemetry.run_id)")
  DBI::dbExecute(con, "DELETE FROM equity_curve")
  ledgr_snapshot_close(s)
  stopifnot(file.exists(hook), file.remove(hook))
  handoff()
  cat("PUBLICATION WRITE PASS\n")
  quit("no")
}
if (mode == "publish-read") {
  stopifnot(!length(find.package("ws87research", quiet = TRUE)))
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = moved)
  forbid <- c("strategy_parse_definition", "strategy_build", "strategy_requirements",
              "strategy_verify_providers", "call_strategy_fn", "fold_envelope", "time_now")
  targets <- c(forbid, "store_transaction", "snapshot_hash", "run_completion_validate",
               "check_publication_config", "replay_accounting_events", "run_equity_prefix_commit",
               "publish_status", "repair_equity")
  counts <- setNames(integer(length(targets)), targets)
  for (name in targets) {
    invisible(trace(paste0("ledgr_", name), where = asNamespace("ledgr"), print = FALSE,
      tracer = substitute(counts[k] <<- counts[k] + 1L, list(k = name))))
  }
  expected <- list(A = numeric(), B = c(1040, 1042), C = c(1020, 1022, 1024, 1026))
  for (id in names(expected)) {
    for (op in c("publish", "equal", "damaged")) {
      if (op == "damaged") DBI::dbExecute(con, "DELETE FROM equity_curve WHERE run_id=?", params = list(id))
      counts[] <- 0L
      state <- ledgr_state_reconstruct(id, con)
      stopifnot(identical(state$equity_curve$equity, expected[[id]]),
                identical(state$positions$instrument_id[state$positions$qty == 2], id),
                all(counts[forbid] == 0L), !file.exists(hook),
                all(counts[c("store_transaction", "snapshot_hash", "run_completion_validate")] == 1L),
                counts["check_publication_config"] == (op == "publish" || id == "A"),
                counts["replay_accounting_events"] == (id != "A"),
                all(counts[c("run_equity_prefix_commit", "publish_status")] == (op == "publish")),
                counts["repair_equity"] == (op != "publish"))
      if (op == "publish") published <- state else stopifnot(identical(state, published))
      if (id == "A" && op == "equal") break
    }
  }
  DBI::dbDisconnect(con, shutdown = TRUE)
  stopifnot(!file.exists(hook), !"ws87research" %in% loadedNamespaces())
  cat("PUBLICATION READ PASS\n")
  quit("no")
}
if (mode == "write") {
  install(1L)
  px <- as.numeric(10:18)
  bars <- data.frame(instrument_id = "AAA", ts_utc = ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8,
    open = px, high = px, low = px, close = px, volume = 10000)
  s <- ledgr_snapshot_from_df(bars, snapshot_id = "fixture", db_path = original)
  sentinel <- eval(substitute(function(ctx, params) {
    file.create(PATH)
    c(AAA = params$goal)
  }, list(PATH = marker)))
  provider <- function(ctx, params) { plot; c(AAA = params$goal) }
  unicode <- function(ctx, params) { "caf\u00e9"; c(AAA = params$goal) }
  defs <- list(plain = plain, private = private, sentinel = sentinel, provider = provider,
    unicode = unicode, signal = ledgr_signal_strategy(function(ctx) "LONG", long_qty = 2))
  writeLines(c("unit_order <- function(n) c(AAA = n)",
               "private_order <- function(n) c(AAA = ws87research::size(n))"), script)
  source(script, keep.source = TRUE)
  stopifnot(file.remove(script))
  Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
  for (id in c("composed", "composed_private")) {
    fn <- if (id == "composed") function(ctx, params) unit_order(params$goal) else
      function(ctx, params) private_order(params$goal)
    h <- list(unit_order = unit_order, private_order = private_order)
    ex <- ledgr_experiment(s, fn, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(), helpers = h)
    sw <- ledgr_sweep(ex, data.frame(goal = 1:2), seed = 41L, workers = 2L, stop_on_error = TRUE)
    ledgr_sweep_save(sw, s, id)
  }
  saveRDS(make(private), file.path(box, "experiment.rds"))
  for (id in names(defs)) {
    sw <- ledgr_sweep(make(defs[[id]]), data.frame(goal = 1:2), seed = 41L, stop_on_error = TRUE)
    ledgr_sweep_save(sw, s, id)
  }
  stopifnot(file.exists(marker), file.exists(hook), file.remove(marker, hook))
  # Plant coherent text changes, including in compact row evidence. Neither
  # an integrity failure nor a stale child digest can explain a refusal.
  con <- ledgr:::get_connection(s)
  writeLines(sprintf("file.create(%s)", deparse(marker)), trap)
  wrong <- sprintf("source(%s)", deparse(trap))
  changes <- list(broken = "function(", extra = paste("function(ctx, params) 1;", wrong),
    effect = wrong, controls = paste0("bad\033[31m\r\a\t\177", "\u009b"), badprovider = "function(")
  for (id in names(changes)) {
    ledgr_sweep_save(ledgr_sweep(make(plain), data.frame(goal = 1:2), seed = 41L), s, id)
    old <- DBI::dbGetQuery(con, "SELECT strategy_identity_json FROM sweeps WHERE sweep_id=?", params = list(id))
    data <- ledgr:::ledgr_json_read_config(old$strategy_identity_json)
    before <- data$identity
    data$record$text_hash <- digest::digest(enc2utf8(changes[[id]]), algo = "sha256")
    if (id == "badprovider") data$record$providers <- list(median = "utils")
    data$identity <- ledgr:::ledgr_strategy_identity(data$record)
    DBI::dbExecute(con, "UPDATE sweeps SET strategy_source=?, strategy_identity_json=?,
      execution_assumptions_json=replace(execution_assumptions_json,?,?) WHERE sweep_id=?",
      params = list(changes[[id]], ledgr:::ledgr_json_write_canonical_v2(data), before$digest, data$identity$digest, id))
    for (field in c("digest", "text_hash", "providers")) {
      key <- function(x) if (field == "digest") x$digest else x$components[[field]]
      needle <- function(x) paste0('"', field, '":"', key(x), '"')
      if (field == "digest") needle <- key
      DBI::dbExecute(con, "UPDATE sweep_candidates SET provenance_json=replace(provenance_json,?,?) WHERE sweep_id=?",
        params = list(needle(before), needle(data$identity), id))
    }
  }
  ledgr_snapshot_close(s)
  handoff()
  cat("WRITE PASS\n")
  quit("no")
}
s <- ledgr_snapshot_open(moved, "fixture")
refuse <- function(expr, cls) {
  err <- tryCatch({force(expr); NULL}, error = identity)
  if (!inherits(err, cls)) stop("Expected ", cls, ", got ", paste(class(err), collapse = "/"), ": ", err$message)
}
if (mode == "ascii") {
  stopifnot(!l10n_info()[["UTF-8"]])
  for (reader in list(ledgr_run_strategy, ledgr_sweep_strategy)) {
    stopifnot(reader(s, "unicode")$hash_verified, reader(s, "plain", TRUE)$hash_verified)
    refuse(reader(s, "unicode", TRUE), "ledgr_strategy_encoding_unsupported")
  }
  ledgr_snapshot_close(s)
  cat("ASCII PASS\n")
  quit("no")
}
ns <- asNamespace("ledgr")
targets <- c("strategy_parse_definition", "strategy_build", "strategy_requirements",
             "strategy_verify_providers", "call_strategy_fn", "fold_envelope")
counts <- setNames(integer(length(targets)), targets)
for (name in targets) {
  invisible(trace(paste0("ledgr_", name), where = ns, print = FALSE,
    tracer = substitute(counts[k] <<- counts[k] + 1L, list(k = name))))
}
con <- ledgr:::get_connection(s)
if (mode == "repeat") {
  # No serialized candidate. Rebuild the same selection in a fresh process.
  b <- make(plain)
  for (id in c("equal", "memory")) {
    prior <- ledgr_run_promotion_context(b, id)
    sw <- ledgr_sweep_open(s, prior$source_sweep$sweep_id)
    pick <- ledgr_candidate(sw[order(-sw$total_return), ], 1L)
    before <- counts
    bt <- ledgr_promote(b, pick, id)
    stopifnot(identical(ledgr_promotion_context(bt), prior),
      identical(counts[1:2], before[1:2]), counts[3] == before[3]+1L,
      identical(counts[5:6], before[5:6]))
    close(bt)
  }
  ledgr_snapshot_close(s)
  cat("FRESH REPEAT PASS\n")
  quit("no")
}
stopifnot(!nrow(DBI::dbGetQuery(con, "SELECT * FROM runs")), !length(find.package("ws87research", quiet = TRUE)))
ids <- ledgr_sweep_list(s)$sweep_id
stopifnot(length(ids) == 13L, !exists("unit_order"), !exists("private_order"))
picks <- list()
for (id in ids) {
  sw <- ledgr_sweep_open(s, id)
  info <- ledgr_sweep_strategy(s, id)
  shown <- capture.output(print(info))
  invisible(capture.output(print(sw)))
  picks[[id]] <- ledgr_candidate(sw[order(-sw$total_return), ], 1L)
  stopifnot(info$hash_verified, is.null(info$strategy_function), sum(shown == "Stored source:") == 1L)
  if (id == "controls") stopifnot(any(grepl("\\x1b", shown, fixed = TRUE)),
                                  any(grepl("\\x9b", shown, fixed = TRUE)), !any(grepl("[[:cntrl:]]", shown)))
}
stopifnot(all(counts == 0L), !file.exists(marker), !file.exists(hook))
print(counts)
refuse(ledgr_sweep_strategy(s, "private", TRUE), "ledgr_strategy_version_mismatch")
refuse(ledgr_sweep_strategy(s, "composed_private", TRUE), "ledgr_strategy_version_mismatch")
refuse(ledgr_sweep_strategy(s, "badprovider", TRUE), "ledgr_strategy_provider_unavailable")
stopifnot(counts[1] == 0L)
for (id in c("broken", "extra", "effect")) {
  refuse(ledgr_sweep_strategy(s, id, TRUE),
    if (id == "effect") "ledgr_strategy_not_function" else "ledgr_strategy_parse_failed")
}
stopifnot(counts[1] == 3L, counts[2] == 0L, !file.exists(marker))
cat("PASSIVE AND PRE-EVALUATION REFUSALS PASS\n")
for (id in c("plain", "unicode", "signal", "sentinel", "composed")) {
  recovered <- ledgr_sweep_strategy(s, id, TRUE)
  ex <- make(recovered$strategy_function)
  stopifnot(!file.exists(marker), identical(ex$strategy_admission$source, recovered$strategy_source_text),
    identical(ex$strategy_admission$record, recovered$strategy_record),
    identical(ex$strategy_admission$identity$digest, recovered$strategy_identity))
  close(ledgr_run(ex, params = list(goal = 2L), run_id = id))
  if (id == "sentinel") stopifnot(file.exists(marker), file.remove(marker))
  before <- counts
  inspect <- ledgr_run_strategy(s, id)
  invisible(capture.output(print(inspect)))
  stopifnot(identical(counts, before), !file.exists(marker))
  trusted <- ledgr_run_strategy(s, id, TRUE)
  stopifnot(identical(trusted$strategy_identity, recovered$strategy_identity), !file.exists(marker),
    counts[1] == before[1]+1L, counts[2] == before[2]+1L, identical(counts[5:6], before[5:6]))
  if (id == "sentinel") {
    trusted$strategy_function(NULL, list(goal = 1))
    stopifnot(file.exists(marker), file.remove(marker))
  }
}
promote <- function(ex, pick, id, differences, qty) {
  before <- counts
  n <- 0L
  bt <- withCallingHandlers(ledgr_promote(ex, pick, id), warning = function(w) {
    stopifnot(inherits(w, "ledgr_promote_identity_mismatch"))
    n <<- n + 1L
    invokeRestart("muffleWarning")
  })
  on.exit(close(bt))
  audit <- ledgr_promotion_context(bt)$identity_check
  stopifnot(n == as.integer(length(differences) > 0L), identical(differences, audit$strategy_differences),
    identical(audit$selected_strategy$digest, pick$provenance$strategy_hash),
    identical(audit$executed_strategy$digest, ledgr_run_strategy(s, id)$strategy_identity),
    identical(counts[1:2], before[1:2]), counts[3] == before[3]+1L,
    counts[5] > before[5], counts[6] == before[6]+1L,
    identical(bt$config$engine$seed, pick$execution_seed), identical(ledgr_results(bt, "fills")$qty, qty))
}
b <- make(plain)
promote(b, picks$plain, "equal", character(), 2)
promote(b, picks$private, "missing-a", c("requirements", "text_hash"), 2)
promote(b, picks$composed_private, "helper-a", c("kind", "requirements", "text_hash"), 2)
promote(b, picks$effect, "malformed-a", "text_hash", 2)
promote(b, picks$sentinel, "silent-a", "text_hash", 2)
stopifnot(!file.exists(hook), !file.exists(marker), !"ws87research" %in% loadedNamespaces())
refuse(make(private), "ledgr_strategy_version_mismatch")
prior <- readRDS(file.path(box, "experiment.rds"))
prior$snapshot <- s
refuse(ledgr_promote(prior, picks$plain, "missing-b"), "ledgr_strategy_version_mismatch")
stopifnot(!nrow(DBI::dbGetQuery(con, "SELECT * FROM runs WHERE run_id='missing-b'")))
# Repeat with A's package installed but deliberately unloaded. A load
# would leave both a namespace and a file, as constructing B proves.
install(2L)
stopifnot(length(find.package("ws87research")) == 1L, !file.exists(hook))
before <- counts
sw <- ledgr_sweep_open(s, "private")
invisible(capture.output(print(sw), print(ledgr_sweep_strategy(s, "private"))))
selected <- ledgr_candidate(sw[order(-sw$total_return), ], 1L)
stopifnot(identical(before, counts))
promote(b, selected, "installed-a", c("requirements", "text_hash"), 2)
stopifnot(!file.exists(hook), !"ws87research" %in% loadedNamespaces())
b2 <- make(private)
stopifnot(file.exists(hook))
refuse(ledgr_sweep_strategy(s, "private", TRUE), "ledgr_strategy_version_mismatch")
promote(b2, picks$plain, "empty-a", c("requirements", "text_hash"), 4)
promote(b2, picks$private, "version-only", "requirements", 4)
# Same R text with base::plot in place of graphics::plot. Construct
# the prior verified environment through the trusted binding path.
p <- ledgr_sweep_strategy(s, "provider")
stopifnot(identical(p$strategy_record$providers, list(plot = "graphics")))
fn <- function(ctx, params) { plot; c(AAA = params$goal) }
environment(fn) <- new.env(parent = baseenv())
attr(environment(fn), "ledgr_providers") <- list()
b3 <- make(fn)
promote(b3, picks$provider, "provider-only", "providers", 2)
stopifnot(!file.exists(marker))
# The saved ID defaults to the in-memory ID. Repeat from disk next session.
sw <- ledgr_sweep(b, data.frame(goal = 1:2), seed = 41L)
ledgr_sweep_save(sw, s)
promote(b, ledgr_candidate(sw[order(-sw$total_return), ], 1L), "memory", character(), 2)
source(trap)
stopifnot(file.exists(marker), file.remove(marker))
ledgr_snapshot_close(s)
cat("RECOVERY AND PROMOTION PASS\n")
