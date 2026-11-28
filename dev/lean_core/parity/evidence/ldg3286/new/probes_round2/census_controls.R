# LDG-3286 round 2: controls for census_round1.R. It must find the review's
# three examples and the shared scan constants, in the spelling the review
# named, and census3286.R's own patterns must miss each new pair (otherwise
# the round adds nothing). Reads the committed outputs; exits non-zero on a
# failed assertion.
#   Rscript census_controls.R <repo>
args <- commandArgs(TRUE)
repo <- if (length(args)) args[[1L]] else "C:/Users/maxth/Documents/GitHub/ledgr"
d <- file.path(repo, "dev", "lean_core", "parity", "evidence", "ldg3286")
pr <- utils::read.csv(file.path(d, "new", "census_round1_pairs.csv"), stringsAsFactors = FALSE)
cen <- utils::read.csv(file.path(d, "census.csv"), stringsAsFactors = FALSE)
gap <- utils::read.csv(file.path(d, "new", "gap_census.csv"), stringsAsFactors = FALSE)
fail <- character()
check <- function(ok, what) {
  cat(sprintf("%-4s %s\n", if (isTRUE(ok)) "ok" else "FAIL", what))
  if (!isTRUE(ok)) fail <<- c(fail, what)
}
has <- function(test_re, subject, spelling = NULL, ctx = NULL, status = "new") {
  k <- grepl(test_re, pr$test) & pr$subject == subject & pr$status == status
  if (!is.null(spelling)) k <- k & pr$spelling == spelling
  if (!is.null(ctx)) k <- k & pr$ctx == ctx
  any(k)
}
check(has("^\\[LTB-0015\\]", "ledgr_execution_spec", "ns_value"), "LTB-0015: captured value ledgr:::ledgr_execution_spec found")
check(has("^\\[LTB-0015\\]", "ledgr_execution_spec", "arg_name", "local_mocked_bindings"), "LTB-0015: mock binding name found")
check(has("^\\[LTB-0021\\]", "ledgr_accounting_fills_from_replay", "ns_call"), "LTB-0021: changed fills reader call found")
check(has("^\\[LTB-0485\\]", "ledgr_run_store_fetch", "ns_value", "ledgr_test_body_occurrences"), "LTB-0485: body-occurrence scan of ledgr_run_store_fetch found")
for (cst in c("ws4a_kernel_names", "ws4a_d3_whole", "ws4a_d3_region", "ws4a_d11_sources", "ws4a_d2_examined", "ws4a_pub_closures")) {
  check(any(pr$kind == "constant" & pr$test == cst), paste("scan constant", cst, "is a unit with subject hits"))
}
# census3286.R and gap_census.R never listed the three blocks.
for (re in c("^\\[LTB-0015\\]", "^\\[LTB-0021\\]", "^\\[LTB-0485\\]")) {
  check(!any(grepl(re, cen$test)) && !any(grepl(re, gap$test)), paste(re, "absent from census.csv and gap_census.csv"))
}
# census3286.R had no constant units at all.
check(!any(cen$kind == "constant"), "census.csv has no constant units")
# Negative control: census3286.R's execution_spec pattern misses the captured spelling.
txt <- readLines(file.path(repo, "tests", "testthat", "test-execution-spec.R"), warn = FALSE)
blk <- txt[grep("[LTB-0015]", txt, fixed = TRUE):(grep("[LTB-0015]", txt, fixed = TRUE) + 46L)]
check(!any(grepl("ledgr_execution_spec\\(", blk)) && any(grepl("ledgr:::ledgr_execution_spec$", blk)),
  "census3286.R's 'ledgr_execution_spec\\(' pattern cannot match LTB-0015; its value spelling is there")
if (length(fail)) { cat("FAILED:", length(fail), "\n"); quit(status = 1L) }
cat("all assertions hold\n")
