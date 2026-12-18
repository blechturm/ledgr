# Cut 44, workstream 73 close review (F2): shows that the identity tests
# detect a coerced identity rule. In memory only, it replaces the exact
# comparison at the entry of config_hash_payload() with a coercing one
# (as.integer() of the stored rule), then runs one test file of a source
# tree against that faulted namespace. The tests must fail.
#
#   Rscript plant_identity_coercion.R <source tree> <library> <test file>
#
# Exits 0 when the faulted build fails at least one expectation (the fault
# is detected) and 1 when every expectation still passes. No file changes.
a <- commandArgs(TRUE)
stopifnot(length(a) == 3L)
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", NOT_CRAN = "true")
setwd(a[[1L]])
.libPaths(c(a[[2L]], .libPaths()))
suppressPackageStartupMessages({
  library(testthat)
  library(ledgr)
})
ns <- asNamespace("ledgr")
original <- get("config_hash_payload", envir = ns)
text <- deparse(original)
at <- grep("identical(config[[\"identity_rule_version\"]], ledgr_identity_rule_version)", text, fixed = TRUE)
stopifnot(length(at) == 1L)
text[[at]] <- sub("identical(config[[\"identity_rule_version\"]], ledgr_identity_rule_version)",
  "identical(suppressWarnings(as.integer(config[[\"identity_rule_version\"]])), ledgr_identity_rule_version)",
  text[[at]], fixed = TRUE)
faulted <- eval(parse(text = text), envir = ns)
environment(faulted) <- environment(original)
unlockBinding("config_hash_payload", ns)
assign("config_hash_payload", faulted, envir = ns)
config <- list(identity_rule_version = 7, data = list(snapshot_hash = "hash"),
  risk_chain = list(risk_chain_hash = "risk", risk_plan_json = "{}"))
accepted <- !inherits(tryCatch(get("config_hash", envir = ns)(config), error = identity), "error")
cat("the faulted build hashes a config whose rule is the double 7:", accepted, "\n")
res <- as.data.frame(testthat::test_file(file.path("tests/testthat", a[[3L]]), reporter = "silent", stop_on_failure = FALSE))
cat(sprintf("%s under the fault: expectations %d, failed %d, errors %d\n", a[[3L]], sum(res$nb), sum(res$failed), sum(res$error)))
detected <- accepted && (sum(res$failed) + sum(res$error)) > 0L
cat("FAULT", if (detected) "DETECTED" else "NOT DETECTED", "\n")
quit(status = if (detected) 0L else 1L)
