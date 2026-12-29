# Run from the repository root with an installed arm on R_LIBS. All data
# here are synthetic. Supply baseline or candidate, then a scratch RDS path.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, args[1] %in% c("baseline", "candidate"))
library(ledgr)
source("tests/testthat/helper-data.R")
ns <- asNamespace("ledgr")
seen <- new.env(parent = emptyenv())
seen$proof <- seen$fold <- seen$binding <- 0L
trace("ledgr_snapshot_hash", quote(seen$proof <- seen$proof + 1L), where = ns, print = FALSE)
trace("ledgr_fold_envelope", quote(seen$fold <- seen$fold + 1L), where = ns, print = FALSE)
if (args[1] == "candidate") {
  trace("ledgr_bind_source", quote(seen$binding <- seen$binding + 1L), where = ns, print = FALSE)
}
count <- function() c(full_hash = seen$proof, fold = seen$fold, binding = seen$binding)
bars <- constant_bars(list(AAA = as.numeric(10:18)))
bars$ts_utc <- bars$ts_utc + 16 * 3600
s <- ledgr_snapshot_from_df(bars, snapshot_id = "study", price_basis = "split_adjusted",
  facts = ledgr_facts(availability_sessions(9L, venue_id = "V",
    knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))))
exp <- ledgr_experiment(s, function(ctx, params) c(AAA = params$qty),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
run <- function() ledgr_run(exp, params = list(qty = 1), seed = 8)
grid <- data.frame(qty = 1:2)
answers <- function(b) {
  lapply(c("equity", "fills", "ledger", "diagnostics"), function(key) {
    lapply(ledgr_results(b, key), identity)
  })
}
ledgr:::ledgr_snapshot_verified_reset()
start <- count()
bt <- run()
cold <- count() - start
again <- run()
warm <- count() - start - cold
before <- count()
sw <- ledgr_sweep(exp, grid, seed = 8)
sweep <- count() - before
before <- count()
wf <- ledgr_walk_forward(exp, grid, ledgr_folds_rolling("2020-01-01", "2020-01-10",
  train_window = "3 days", test_window = "3 days"), ledgr_rule_argmax("annualized_return"), seed = 8)
folds <- count() - before
stopifnot(identical(answers(bt), answers(again)), identical(bt$run_id, again$run_id))
cases <- list(scalar = 1, pair = list(1, 2), mixed = list(1L, 2.1),
              single = list(1L), named = list(a = 1L), nested = list(a = list(1L, 2L)))
other <- ledgr_experiment(s, function(ctx, params) c(AAA = 1),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
for (id in names(cases)) close(ledgr_run(other, params = list(p = cases[[id]]), run_id = id))
a <- list(run = answers(bt), sweep = lapply(sw[1:28], identity),
          folds = lapply(unname(Filter(Negate(is.null), wf$test_runs)), answers), ids = wf$folds$test_run_id,
          identity = DBI::dbGetQuery(ledgr:::get_connection(s),
            "SELECT run_id, config_hash FROM runs ORDER BY run_id"))
print(rbind(cold, warm, sweep, folds))
if (args[1] == "baseline") {
  stopifnot(!file.exists(args[2]))
  saveRDS(a, args[2])
  quit(save = "no")
}
b <- readRDS(args[2])
print(mapply(identical, a, b))
if (!identical(a, b)) print(head(all.equal(a, b), 10))
stopifnot(identical(a, b), all(cold[1:2] == 1), all(warm[1:2] == 0),
          sweep[1] == 0L, sweep[2] == 2L, folds[1] == 0L, folds[2] == 6L)
before <- count()
invisible(summary(bt))
print(count() - before)
stopifnot((count() - before)[3] == 1L)
close(bt)
close(again)
ledgr_snapshot_close(s)
copy <- tempfile(fileext = ".duckdb")
stopifnot(file.copy(s$db_path, copy))
opened <- ledgr_snapshot_open(copy, "study", verify = FALSE)
con <- ledgr:::get_connection(opened)
check <- function(root) ledgr:::ledgr_snapshot_ensure_verified(con, "study", expected_root = root)
before <- count()
root <- exp$snapshot_hash
check(root)
check(root)
stopifnot((count() - before)[1] == 1L)
wrong <- tryCatch(check("wrong"), error = identity)
stopifnot(inherits(wrong, "ledgr_run_snapshot_mismatch"), (count() - before)[1] == 1L)
check(root)
DBI::dbExecute(con, "UPDATE snapshots SET snapshot_hash = 'other'")
stopifnot(inherits(tryCatch(check(root), error = identity), "ledgr_run_snapshot_mismatch"))
DBI::dbExecute(con, "UPDATE snapshots SET snapshot_hash = ?", params = list(root))
check(root)
stopifnot((count() - before)[1] == 3L)
print(count() - before)
ledgr_snapshot_close(opened)
bad <- exp
bad$snapshot_hash <- "wrong"
before <- count()
stopifnot(inherits(tryCatch(ledgr_sweep(bad, grid), error = identity), "ledgr_run_snapshot_mismatch"),
          inherits(tryCatch(ledgr_run(bad, list(qty = 1), run_id = "bad"), error = identity),
                   "ledgr_run_snapshot_mismatch"), (count() - before)[2] == 0L)
cat("PROBE_PASS\n")

# Observe actual DuckDB statements in a disposable process, never in the
# package or test suite. A first successful split run is the positive
# control for registration, ledger transfer and the read-only attachment.
cfg <- bt$config
cfg$db_path <- tempfile(fileext = ".duckdb")
source_path <- normalizePath(cfg$data$snapshot_db_path, winslash = "/")
substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
ledgr_snapshot_close(exp$snapshot)
invoke <- function(id) ledgr:::ledgr_run_config(cfg, run_id = id, history_substrate = substrate,
  snapshot_source = source_path)
seen$sql <- character()
trace("rapi_prepare", where = asNamespace("duckdb"), print = FALSE,
  tracer = quote(seen$sql <- c(seen$sql, as.character(query))))
observe <- function(expr) {
  seen$sql <- character()
  force(expr)
  statements <- trimws(gsub("[[:space:]]+", " ", seen$sql))
  writes <- grep("^(INSERT|DELETE|UPDATE|MERGE|COPY|CREATE|DROP|ALTER) ", statements, value = TRUE)
  # Summary materializes fills in one temporary table. Count that exact
  # lifecycle separately and require that the INSERT and DROP match it.
  temp <- grep("^CREATE TEMP TABLE temp_fills_[[:xdigit:]]+ ", writes, value = TRUE)
  if (length(temp)) {
    stopifnot(length(temp) == 1L)
    name <- strsplit(temp, " ", fixed = TRUE)[[1L]][4L]
    own <- startsWith(writes, paste0("CREATE TEMP TABLE ", name, " ")) |
      startsWith(writes, paste0("INSERT INTO ", name, " ")) |
      writes == paste("DROP TABLE IF EXISTS", name)
    stopifnot(sum(own) == 3L)
    writes <- writes[!own]
  }
  c(attach = sum(startsWith(statements, "ATTACH ")),
    detach = sum(startsWith(statements, "DETACH ")),
    path = sum(grepl(source_path, statements, fixed = TRUE)),
    changes = length(writes),
    checkpoint = sum(startsWith(statements, "CHECKPOINT ")))
}
fresh <- observe(invoke("probe"))
stopifnot(any(grepl("READ_ONLY", seen$sql, fixed = TRUE)),
          any(grepl("ledger_events", seen$sql, fixed = TRUE)),
          paste("CHECKPOINT", tools::file_path_sans_ext(basename(cfg$db_path))) %in% trimws(seen$sql))
done <- observe(invoke("probe"))
original <- cfg$data$snapshot_id
cfg$data$snapshot_id <- "wrong"
conflict <- observe(stopifnot(inherits(tryCatch(invoke("probe"), error = identity), "ledgr_run_hash_mismatch")))
cfg$data$snapshot_id <- original
handle <- ledgr:::new_ledgr_backtest("probe", cfg$db_path, cfg)
nested <- observe(invisible(capture.output(summary(handle))))
close(handle)
print(rbind(fresh, done, conflict, nested))
stopifnot(fresh["changes"] > 0L, fresh["checkpoint"] > 0L, fresh["path"] > 0L,
          all(fresh[1:2] == 1L), all(done[1:2] == 1L), all(nested[1:2] == 1L),
          all(conflict[1:4] == 0L), done["changes"] == 0L, nested["changes"] == 0L)
cat("STATEMENTS_PASS\n")
