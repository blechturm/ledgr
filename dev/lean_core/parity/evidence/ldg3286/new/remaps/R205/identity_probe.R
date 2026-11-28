# R205 identity probe (LDG-3286). After the switch the package's
# ledgr_history_substrate_bar_matrices() is lean preparation's: it takes only
# hydrated bars (prepare.R, class "lean_bars"), not a bar data frame
# (holistic B H7; LDG-3285 switch_list: replace_body). The test helpers that
# build a substrate from an in-memory bar frame then pass it through
# ledgr_test_hydrated_bars() (after_1.R). This probe shows, on the pin plus
# the candidate lean core (debug on), that every such fixture builds a
# substrate identical() to the pin's, and that two mutated builders are
# rejected (a transposed cell index; a lost duplicate flag).
#   Rscript identity_probe.R <repo> <pin source archive> <row dir>
a <- commandArgs(TRUE)
repo <- a[[1L]]; pin <- a[[2L]]; row <- a[[3L]]
source(file.path(repo, "dev", "lean_core", "load.R"))
lean <- lean_core_load(pin, debug = TRUE)
tdir <- file.path(pin, "tests", "testthat")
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
eval(parse(file.path(row, "after_1.R"), keep.source = FALSE), env)   # the proposed builder
builder <- env$ledgr_test_hydrated_bars

ns <- asNamespace("ledgr")
pkg <- get("ledgr_history_substrate", envir = ns)
calls <- list()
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
  risk_fold = quote(ledgr_risk_fold_test_execution())
)
ran <- vapply(names(fixtures), function(n) {
  r <- tryCatch({ eval(fixtures[[n]], env); "ok" }, error = function(e) paste("error:", conditionMessage(e)))
  r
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
  new <- rebuild(args, builder)
  data.frame(call = k, n_inst = length(args$instrument_ids), n_axis = length(args$axis),
             bar_rows = if (is.data.frame(args$bars)) nrow(args$bars) else 0L,
             identical = identical(old, new), equal_no_env = same(old, new),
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
mut_src <- paste(readLines(file.path(row, "after_1.R")), collapse = "\n")
m <- utils::read.csv(file.path(row, "mutation_probe.csv"), stringsAsFactors = FALSE)
wit <- lapply(seq_len(nrow(m)), function(k) {
  txt <- sub(m$old[[k]], m$new[[k]], mut_src, fixed = TRUE)
  stopifnot(!identical(txt, mut_src))
  e2 <- new.env(parent = globalenv())
  eval(parse(text = txt, keep.source = FALSE), e2)
  bad <- e2$ledgr_test_hydrated_bars
  diffs <- vapply(captured, function(args) {
    r <- tryCatch(same(do.call(pkg, args), rebuild(args, bad)), error = function(e) FALSE)
    !r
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
utils::write.csv(out, file.path(row, "identity_probe.csv"), row.names = FALSE)
utils::write.csv(data.frame(fixture = names(ran), status = ran), file.path(row, "identity_probe_fixtures.csv"), row.names = FALSE)
