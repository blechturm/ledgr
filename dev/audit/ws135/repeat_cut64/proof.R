Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
args <- commandArgs(TRUE)
.libPaths(c(args, .libPaths()))
library(ledgr)
helpers <- list.files("tests/testthat", "^helper-.*[.]R$", full.names = TRUE)
for (helper in helpers) sys.source(helper, envir = .GlobalEnv)
topic <- parse("tests/testthat/test-persistence-fold-evidence.R")
fixture <- Filter(function(e) is.call(e) && identical(e[[1L]], quote(`<-`)) &&
  identical(e[[2L]], quote(member_record_fixture)), as.list(topic))
stopifnot(length(fixture) == 1L)
eval(fixture[[1L]])

check_proof <- function() {
  f <- member_record_fixture()
  schema <- ledgr:::ledgr_experiment_store_version(f$con)
  stopifnot(identical(schema, 137L))
  read <- function() ledgr_run_explain(f$bt, "CCC", f$first)
  require_view <- ledgr:::ledgr_availability_require_view
  seen <- 0L
  testthat::with_mocked_bindings({
    good <- read()
    stopifnot(nrow(good) == 1L, identical(good$instrument_id, "CCC"), seen == 1L)
    cat("Schema 137: clean explanation returned one row and invoked the R view proof once.\n")
    seen <- 0L
    updated <- DBI::dbExecute(f$con, paste(
      "UPDATE run_diagnostic_pulses SET member_digest = ? WHERE run_id = ? AND ts_utc = ?"),
      params = list(ledgr:::ledgr_member_digest_empty, f$bt$run_id, f$first))
    bad <- tryCatch(read(), ledgr_diagnostic_corrupt = identity)
    stopifnot(updated == 1L, inherits(bad, "ledgr_diagnostic_corrupt"), seen == 0L,
              identical(as.numeric(bad$ts_utc), as.numeric(f$first)),
              grepl("decision-axis evidence", conditionMessage(bad), fixed = TRUE))
    cat("Changed one header digest. The same explanation refused with ledgr_diagnostic_corrupt",
        "at the changed pulse in the reconstructing SQL, before the R view proof.\n")
  }, ledgr_diagnostic_persisted_state = function(...) list("unnoticed"),
  ledgr_availability_require_view = function(...) {
    seen <<- seen + 1L
    require_view(...)
  }, .package = "ledgr")
}
check_proof()
