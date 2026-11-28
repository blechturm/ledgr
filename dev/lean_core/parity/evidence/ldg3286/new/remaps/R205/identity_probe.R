# R205 identity probe (LDG-3286; correction round 1, review F11). After the
# switch the package's ledgr_history_substrate_bar_matrices() is lean
# preparation's: it takes only hydrated bars (prepare.R, class "lean_bars"),
# not a bar data frame (holistic B H7; LDG-3285 switch_list: replace_body).
# The test helpers that build a substrate from an in-memory bar frame then
# pass it through ledgr_test_hydrated_bars() (after_1.R). This probe shows,
# on the installed pin plus the candidate lean core (debug on), that every
# such fixture builds a substrate equal to the pin's apart from environment
# identity, that the duplicate refusal keeps its class, and that two mutated
# builders are rejected (a transposed cell index; a lost duplicate flag).
# Round 1: the probe asserts every outcome and exits non-zero on any failure;
# it loads the installed pin library (no source tree); the risk fixture gets
# its strategy and cost resolver; tests are read from the repository (tests/
# is unchanged since the pin).
#   Rscript identity_probe.R <repo> <pin library> <row dir> [negative]
# With "negative" the builder is corrupted (observed set FALSE on present
# cells) and the probe must fail.
a <- commandArgs(TRUE)
repo <- a[[1L]]; lib <- a[[2L]]; row <- a[[3L]]
negative <- length(a) >= 4L && identical(a[[4L]], "negative")
src <- file.path(repo, "dev", "lean_core", "parity", "evidence", "ldg3286", "new", "remaps", "R205")  # the builder and its mutations
source(file.path(repo, "dev", "lean_core", "load.R"))
lean <- lean_core_load(lib, debug = TRUE)
stopifnot(file.exists(file.path(lib, "LEDGR_INSTALLED_FROM_COMMIT")))
tdir <- file.path(repo, "tests", "testthat")
setwd(repo)  # helpers call testthat::test_path() at top level (tests/testthat under the wd); no worker is started here
env <- new.env(parent = globalenv())
for (h in list.files(tdir, pattern = "^helper-.*[.]R$", full.names = TRUE)) sys.source(h, envir = env)
defs_of <- function(file) {
  for (e in parse(file.path(tdir, file), keep.source = FALSE)) {
    if (is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=") && is.call(e[[3L]]) &&
        identical(e[[3L]][[1L]], as.name("function"))) eval(e, env)
  }
}
for (f in c("test-history-substrate.R", "test-history-frame.R", "test-indicator-causality.R",
            "test-execution-spec.R", "test-risk-fold.R")) defs_of(f)
builder_src <- paste(readLines(file.path(src, "after_1.R")), collapse = "\n")
if (negative) {
  corrupted <- sub("planes$observed[lin] <- TRUE", "planes$observed[lin] <- FALSE", builder_src, fixed = TRUE)
  stopifnot(!identical(corrupted, builder_src))
  builder_src <- corrupted
}
eval(parse(text = builder_src, keep.source = FALSE), env)   # the proposed builder
builder <- env$ledgr_test_hydrated_bars
stopifnot(is.function(builder))

ns <- asNamespace("ledgr")
pkg <- get("ledgr_history_substrate", envir = ns)
trace("ledgr_history_substrate", where = ns, print = FALSE,
      tracer = quote(assign("probe_args", as.list(environment()), envir = globalenv())),
      exit = quote(assign("probe_calls", c(get("probe_calls", envir = globalenv()), list(get("probe_args", envir = globalenv()))), envir = globalenv())))
assign("probe_calls", list(), envir = globalenv())
fixtures <- list(
  ws43_plain = quote(ws43_history_substrate(100 + seq_len(12) + sin(seq_len(12)))),
  ws43_gaps = quote(ws43_history_substrate(c(10, NA, 12, NA, NA, 15), fields = list(volume = c(1, 2, NA, 4, 5, 6)))),
  ws43_panel = quote(ws43_panel_substrate(list(AAA = c(1, 2, NA, 4, 5), BBB = c(NA, 7, 8, 9, 10)))),
  ws41 = quote(ws41_history_fixture()),
  ws42_hostile = quote(ws42_hostile_substrate()),
  execution_spec = quote(ledgr_test_execution_spec()),
  risk_fold = quote(ledgr_risk_fold_test_execution(strategy = function(ctx, params) ctx$hold(),
    cost_resolver = ledgr_test_cost_resolver(spread_bps = 0, commission_fixed = 0)))
)
ran <- vapply(names(fixtures), function(n) {
  tryCatch({ eval(fixtures[[n]], env); "ok" }, error = function(e) paste("error:", conditionMessage(e)))
}, "")
untrace("ledgr_history_substrate", where = ns)
captured <- get("probe_calls", envir = globalenv())
cat("fixtures:", paste(names(ran), ran, sep = "=", collapse = "; "), "\n")
cat("captured constructor calls:", length(captured), "\n")
rebuild <- function(args, make) {
  args$bars <- make(args$bars, args$instrument_ids, args$axis)
  do.call(lean$ledgr_history_substrate, args)
}
same <- function(x, y) isTRUE(identical(x, y)) || isTRUE(all.equal(x, y, check.environment = FALSE, tolerance = 0))
rows <- lapply(seq_along(captured), function(k) {
  args <- captured[[k]]
  old <- do.call(pkg, args)
  new <- tryCatch(rebuild(args, builder), error = identity)
  data.frame(call = k, n_inst = length(args$instrument_ids), n_axis = length(args$axis),
             bar_rows = if (is.data.frame(args$bars)) nrow(args$bars) else 0L,
             identical = identical(old, new), equal_no_env = !inherits(new, "error") && same(old, new),
             pin_twice_identical = identical(old, do.call(pkg, args)))
})
res <- do.call(rbind, rows)
print(res)
# The duplicate refusal: same class through both paths.
dup_args <- captured[[which.max(vapply(captured, function(a) length(a$instrument_ids), 1L))]]
dup_args$bars <- rbind(dup_args$bars, dup_args$bars[1L, , drop = FALSE])
cls <- function(expr) tryCatch({ force(expr); "no error" }, error = function(e) paste(class(e), collapse = " "))
dup_old <- cls(do.call(pkg, dup_args))
dup_new <- cls(rebuild(dup_args, builder))
# Witnesses: two mutated builders.
m <- utils::read.csv(file.path(src, "mutation_probe.csv"), stringsAsFactors = FALSE)
wit <- lapply(seq_len(nrow(m)), function(k) {
  txt <- sub(m$old[[k]], m$new[[k]], builder_src, fixed = TRUE)
  stopifnot(!identical(txt, builder_src))
  e2 <- new.env(parent = globalenv())
  eval(parse(text = txt, keep.source = FALSE), e2)
  bad <- e2$ledgr_test_hydrated_bars
  diffs <- vapply(captured, function(args) {
    !tryCatch(same(do.call(pkg, args), rebuild(args, bad)), error = function(e) FALSE)
  }, logical(1))
  data.frame(mutation = m$name[[k]], fixtures_differing = sum(diffs),
             duplicate_refusal = cls(rebuild(dup_args, bad)))
})
wit <- do.call(rbind, wit)
print(wit)
out <- data.frame(
  check = c(paste0("call_", res$call), "duplicate_refusal", paste0("witness_", wit$mutation)),
  result = c(paste0(ifelse(res$identical, "identical", ifelse(res$equal_no_env, "equal apart from environment identity", "DIFFERENT")),
                    "; pin built twice identical: ", res$pin_twice_identical),
             paste0("pin: ", dup_old, " | builder: ", dup_new),
             paste0(wit$fixtures_differing, " of ", length(captured), " fixtures differ; duplicate case: ", wit$duplicate_refusal)),
  stringsAsFactors = FALSE)
dir.create(row, showWarnings = FALSE, recursive = TRUE)
utils::write.csv(out, file.path(row, "identity_probe.csv"), row.names = FALSE)
utils::write.csv(data.frame(fixture = names(ran), status = ran), file.path(row, "identity_probe_fixtures.csv"), row.names = FALSE)

# Assertions (round 1, F11): any failure stops with a non-zero exit.
fail <- character()
check <- function(ok, what) if (!isTRUE(ok)) fail <<- c(fail, what)
check(all(ran == "ok"), paste("fixture setup failed:", paste(names(ran)[ran != "ok"], collapse = ", ")))
check(length(captured) == 7L, paste("expected 7 constructor calls, captured", length(captured)))
check(all(res$equal_no_env), paste("substrates DIFFERENT for calls", paste(res$call[!res$equal_no_env], collapse = ",")))
check(grepl("ledgr_history_duplicate_bar", dup_old, fixed = TRUE) && identical(dup_old, dup_new),
  paste("duplicate refusal classes differ:", dup_old, "|", dup_new))
tr <- wit[wit$mutation == "transposed_cell", ]
lo <- wit[wit$mutation == "lost_duplicate_flag", ]
check(nrow(tr) == 1L && tr$fixtures_differing == 5L, "transposed_cell: expected exactly 5 differing fixtures")
check(nrow(lo) == 1L && lo$fixtures_differing == 0L && identical(lo$duplicate_refusal, "no error"),
  "lost_duplicate_flag: expected no fixture difference and the duplicate refusal lost")
if (length(fail)) {
  cat("R205 FAIL:\n", paste0("- ", fail, collapse = "\n"), "\n")
  quit(status = 1L)
}
cat("R205 PASS: 7 substrates equal to the pin's, duplicate refusal class kept, both witnesses rejected\n")
