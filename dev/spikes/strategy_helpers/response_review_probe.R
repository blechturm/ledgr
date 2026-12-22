# Stage 4. Run from the checkout root with installed ledgr on R_LIBS.
# Supply a new evidence directory, or --check [--gut] to diff a scratch rerun.
args <- commandArgs(TRUE)
study <- "dev/spikes/strategy_helpers"
script <- file.path(study, "response_review_probe.R")

scope <- function() {
  paths <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
  git <- function(...) {
    x <- system2("git", c("-C", shQuote(getwd()), "-c", "core.safecrlf=false",
                         ..., "--", paths), stdout = TRUE)
    stopifnot(is.null(attr(x, "status")))
    x
  }
  # Stage 4 runs with the working seed and routing edits already present.
  files <- git("ls-files", "--others", "--exclude-standard")
  list(git("diff", "--no-ext-diff", "--binary", "HEAD"), git("diff", "--cached", "--binary"),
       files, lapply(files, function(f) readBin(f, "raw", file.size(f))))
}
run <- function() {
  before <- scope()
  on.exit(stopifnot(identical(before, scope())))
  check <- args[1] == "--check"
  gut <- "--gut" %in% args
  stopifnot(length(args) == 1L || identical(args, c("--check", "--gut")))
  out <- if (check) tempfile("stage4-") else args[1]
  stopifnot(!file.exists(out), dir.create(out))
  db <- tempfile(fileext = ".duckdb")
  for (stage in c("author", "reader")) {
    status <- system2(file.path(R.home("bin"), "Rscript"),
      c("--vanilla", shQuote(script), stage, shQuote(db), shQuote(out), if (gut) "--gut"))
    stopifnot(status == 0L)
  }
  if (!check) return(invisible(NULL))
  expected <- file.path(study, "response_evidence")
  files <- list.files(expected, pattern = "[.]csv$")
  stopifnot(length(files) > 0L, identical(files, list.files(out)))
  changed <- character()
  for (f in files) {
    old <- readLines(file.path(expected, f))
    new <- readLines(file.path(out, f))
    if (identical(old, new)) next
    changed <- c(changed, f)
    message(f, "\n- ", paste(setdiff(old, new), collapse = "\n- "),
            "\n+ ", paste(setdiff(new, old), collapse = "\n+ "))
  }
  if (length(changed)) stop("Evidence differs in ", paste(changed, collapse = ", "))
  if (gut) stop("Negative control unexpectedly reproduced the record.")
  message("Reproduced the stage 4 evidence.")
}
if (!args[1] %in% c("author", "reader")) {
  run()
  quit(save = "no")
}

library(ledgr)
db <- args[2]
out <- args[3]
store <- function(name, rows) write.csv(rows, file.path(out, paste0(name, ".csv")), row.names = FALSE)
snapshot <- function() {
  px <- as.numeric(10:18)
  bars <- data.frame(instrument_id = "AAA", ts_utc = ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8,
                     open = px, high = px, low = px, close = px, volume = 10000)
  ledgr_snapshot_from_df(bars, price_basis = "split_adjusted", snapshot_id = "study", db_path = db)
}
make <- function(fn) ledgr_experiment(s, fn, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
params <- list(weights = 1)
grid <- data.frame(weights = 1:2)
collapse <- function(x) paste(x, collapse = "/")
result <- function(bt) {
  force(bt)
  on.exit(close(bt))
  info <- ledgr_run_info(s, bt$run_id)
  list(qty = collapse(ledgr_results(bt, "fills")$qty), hash = info$config_hash,
       source = info$strategy_source_hash, equity = tail(ledgr_results(bt, "equity")$equity, 1))
}
execute <- function(fn, id) {
  tryCatch(result(ledgr_run(make(fn), params = params, seed = 42, run_id = id)),
    error = function(e) {
      message(id, " ", conditionMessage(e))
      list(qty = class(e)[1], equity = NA_real_)
    })
}
if (args[1] == "reader") {
  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(db, copy), !"package:dplyr" %in% search())
  s <- ledgr_snapshot_open(copy, "study", verify = TRUE)
  ids <- sort(ledgr_run_list(s)$run_id, method = "radix")
  rows <- lapply(ids, function(id) {
    old <- result(ledgr_run_open(s, id))
    text <- ledgr_run_strategy(s, id)
    stopifnot(text$hash_verified, is.null(text$strategy_function))
    f <- ledgr_run_strategy(s, id, trust = TRUE)$strategy_function
    b <- execute(f, paste0("fresh-", id))
    data.frame(id, tier = text$reproducibility_level, warning = length(text$warnings) > 0,
               original = old$qty, recovered = b$qty,
               same_source = if (!is.null(b$source)) identical(old$source, b$source) else NA,
               same_config = if (!is.null(b$hash)) identical(old$hash, b$hash) else NA)
  })
  store("recovery", do.call(rbind, rows))
  ledgr_snapshot_close(s)
  quit(save = "no")
}

s <- snapshot()
# Keep the masked names out of the reader process. Ordinary global strategy closures
# are intentional here, so the two fresh workers have no author bindings.
suppressPackageStartupMessages(library(dplyr))
weights <- function(x) 2 * x$weights
signal <- function(ctx) 2
gamma <- 0.5
threshold <- 2
pi <- 2
ops <- local({
  `%in%` <- function(x, table) FALSE
  function(ctx, params) c(AAA = 1 + as.numeric("AAA" %in% ctx$universe))
})
cases <- list(
  assign_weights = function(ctx, params) { weights <- weights(params); c(AAA = weights) },
  assign_signal = function(ctx, params) { signal <- signal(ctx); c(AAA = signal) },
  local_value = function(ctx, params) { weights <- 1; c(AAA = weights(params)) },
  default = function(ctx, params) { f <- function(x = weights(params)) x; c(AAA = f()) },
  local_fn = function(ctx, params) { weights <- function(x) 2 * x$weights; c(AAA = weights(params)) },
  qualified = function(ctx, params) c(AAA = stats::weights(params)),
  attached_lag = function(ctx, params) c(AAA = lag(c(1, 2))[2]),
  qualified_lag = function(ctx, params) c(AAA = dplyr::lag(c(1, 2))[2]),
  attached_set = function(ctx, params) c(AAA = length(setdiff(1:4, 2))),
  captured_gamma = function(ctx, params) c(AAA = 4 * gamma),
  captured_pi = function(ctx, params) c(AAA = floor(pi)),
  string = function(ctx, params) { label <- "threshold"; c(AAA = threshold) },
  plain = function(ctx, params) c(AAA = threshold),
  operator = ops,
  precise = function(ctx, params) c(AAA = 1 + as.numeric(1.0000000000000002 > 1)),
  rounded = function(ctx, params) c(AAA = 1 + as.numeric(1 > 1))
)
if ("--gut" %in% args) cases$attached_lag <- cases$qualified_lag
bindings <- lapply(names(cases), function(id) {
  f <- cases[[id]]
  globals <- codetools::findGlobals(f, merge = FALSE)
  p <- ledgr_strategy_preflight(f)
  b <- execute(f, id)
  data.frame(id, functions = collapse(globals$functions), variables = collapse(globals$variables),
             tier = p$tier, packages = collapse(p$package_dependencies), qty = b$qty, end = b$equity)
})
store("author", do.call(rbind, bindings))
sweep_end <- function(fn, n) tryCatch({
  z <- ledgr_sweep(make(fn), grid, seed = 42, workers = n, stop_on_error = TRUE)
  stopifnot(length(z$final_equity) == 2, all(is.finite(z$final_equity)))
  collapse(z$final_equity)
}, error = function(e) {message(conditionMessage(e)); class(e)[1]})
sweeps <- lapply(c("attached_lag", "qualified_lag", "attached_set", "assign_weights", "assign_signal",
                   "local_fn", "precise"), function(id) {
  f <- cases[[id]]
  data.frame(id, serial = sweep_end(f, 1L), two_workers = sweep_end(f, 2L))
})
store("workers", do.call(rbind, sweeps))
p <- result(ledgr_run_open(s, "precise"))
q <- result(ledgr_run_open(s, "rounded"))
a <- ledgr_run_strategy(s, "precise")
b <- ledgr_run_strategy(s, "rounded")
repeat_precise <- execute(cases$rounded, "precise")
store("literals", data.frame(precise = sprintf("%.17g", 1.0000000000000002),
  rounded = sprintf("%.17g", 1), same_text = identical(a$strategy_source_text, b$strategy_source_text),
  same_source = identical(p$source, q$source), same_config = identical(p$hash, q$hash),
  precise_qty = p$qty, rounded_qty = q$qty, rounded_on_precise_id = repeat_precise$qty))
ledgr_snapshot_close(s)
source(file.path(study, "identity_review.R"))
