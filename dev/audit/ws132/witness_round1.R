# One historical witness per process, loading that commit's package in scratch.
# Usage: through run_round1.ps1, witness_round1.R <a..h> <commit|current> <git executable>
a <- commandArgs(TRUE)
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", TMPDIR = "E:/ledgr-tmp/ws132/round1-temp",
           TMP = "E:/ledgr-tmp/ws132/round1-temp", TEMP = "E:/ledgr-tmp/ws132/round1-temp")
root <- normalizePath(".", winslash = "/")
where <- root
if (a[[2L]] != "current") {
  where <- tempfile("historical-")
  dir.create(where)
  tar <- tempfile(fileext = ".tar")
  stopifnot(system2(a[[3L]], c("-c", "safe.directory=*", "archive", "--format=tar",
    paste0("--output=", shQuote(tar)), a[[2L]], "R", "src", "inst", "DESCRIPTION", "NAMESPACE")) == 0L)
  utils::untar(tar, exdir = where, tar = "internal")
  dll <- list.files(file.path(root, "src"), pattern = "[.]dll$", full.names = TRUE)
  stopifnot(length(dll) > 0L, all(file.copy(dll, file.path(where, "src"))))
}
suppressMessages(pkgload::load_all(where, quiet = TRUE, compile = FALSE))
suppressPackageStartupMessages(library(testthat))
source(file.path(root, "tests/testthat/helper-data.R"))
expressions <- parse(file.path(root, "tests/testthat/test-persistence-fold-evidence.R"))
titles <- c(
  a = "caller macros under supported settings preserve validation and the decision record",
  b = "a combining accent instrument remains an instrument decision under noaccent",
  c = "fixed dictionary order is proved in the order used to emit holds",
  d = "a held nonmember needs a sealed close only when its decision must be generated",
  e = "a stored point returns its recorded target beside an omitted nonmember hold",
  f = "declared projection proves its published axis flags and held suffix",
  g = "a decoded decision cannot lose or change its header or membership before projection",
  h = "deciding pulses without context cells store no header and compute no digest",
  i = "interval member evidence is preserved live reopened and in a copied store")
header <- paste("Witness", a[[1L]], "commit", a[[2L]], "DuckDB", as.character(packageVersion("duckdb")))
cat(header, "\n")
output <- capture.output(with_reporter(SummaryReporter$new(), {
  for (expr in expressions) {
    if (is.call(expr) && identical(expr[[1L]], as.name("<-")) &&
        identical(expr[[2L]], as.name("member_record_fixture"))) eval(expr)
    if (a[[1L]] == "g" && a[[2L]] != "current") next
    if (is.call(expr) && identical(expr[[1L]], as.name("test_that")) &&
        identical(expr[[2L]], unname(titles[[a[[1L]]]]))) eval(expr)
  }
  # Before the refactor the header lookup lived in require_axis, rather than
  # availability_headers. Exercise that original boundary at the same gap.
  if (a[[1L]] == "g" && a[[2L]] != "current") test_that("decoded decisions require their headers across the lookup gap", {
    f <- member_record_fixture()
    decode <- ledgr:::ledgr_backtest_diagnostics_filtered
    old_axis <- ledgr:::ledgr_availability_require_axis
    for (surface in c("availability", "explanation")) {
      for (fault in c("deleted", "digest", "facts")) {
        saved <- DBI::dbGetQuery(f$con, "SELECT * FROM run_diagnostic_pulses")
        reached <- FALSE
        damage <- function() {
          if (reached) return(invisible(NULL))
          reached <<- TRUE
          if (fault == "deleted") DBI::dbExecute(f$con, "DELETE FROM run_diagnostic_pulses WHERE ts_utc = ?", params = list(f$first))
          if (fault == "digest") DBI::dbExecute(f$con, paste("UPDATE run_diagnostic_pulses SET member_digest =",
            "'9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2' WHERE ts_utc = ?"), params = list(f$first))
          if (fault == "facts") DBI::dbExecute(f$con, "UPDATE snapshot_membership SET instrument_id = 'AAA' WHERE instrument_id = 'BBB'")
        }
        with_mocked_bindings({
          read <- function() if (surface == "explanation") ledgr::ledgr_run_explain(f$bt, "CCC", f$first) else ledgr::ledgr_results(f$bt, "availability")
          expect_error(read(), "decision-axis evidence", class = "ledgr_diagnostic_corrupt")
          expect_true(reached)
        }, ledgr_backtest_diagnostics_filtered = function(...) {
          out <- decode(...); if (surface == "explanation") damage(); out
        }, ledgr_availability_require_axis = function(...) {
          if (surface == "availability") damage()
          old_axis(...)
        }, .package = "ledgr")
        DBI::dbExecute(f$con, "DELETE FROM run_diagnostic_pulses")
        DBI::dbAppendTable(f$con, "run_diagnostic_pulses", saved)
        if (fault == "facts") DBI::dbExecute(f$con, "UPDATE snapshot_membership SET instrument_id = 'BBB' WHERE instrument_id = 'AAA'")
      }
    }
  })
  if (a[[1L]] == "e") test_that("the stored point closes candidate hold cells", {
    f <- member_record_fixture(function(ctx, params) {
      x <- ctx$hold(); x[["CCC"]] <- 2; x
    })
    invisible(ledgr::ledgr_run_explain(f$bt, "CCC", f$first))
    meta <- ledgr:::ledgr_diagnostic_run_axis(f$con, f$bt$run_id)
    ax <- ledgr:::ledgr_diagnostic_register(f$con, "point_control_", meta$axis)
    on.exit(ax$release(), add = TRUE)
    stmt <- ledgr:::ledgr_diagnostic_holds_cte(f$con, meta, ax$relation, "CCC", f$first)
    got <- DBI::dbGetQuery(f$con, paste0("WITH ", stmt,
      " SELECT (SELECT count(*) FROM cells) AS cells, (SELECT count(*) FROM holds) AS holds"))
    expect_equal(got$cells, 0)
    expect_equal(got$holds, 0)
  })
}))
output <- gsub(root, "<checkout>", output, fixed = TRUE)
if (where != root) output <- gsub(where, "<historical scratch>", output, fixed = TRUE)
cat(output, sep = "\n")
writeLines(c(header, output), file.path(root, "dev/audit/ws132", paste0("witness_round1_", a[[1L]], "_",
  if (a[[2L]] == "current") "after" else "before", ".txt")))
failed <- any(grepl("== Failed", output, fixed = TRUE))
if (a[[2L]] != "current" && !failed) stop("STOP: witness did not fail before its fix")
if (a[[2L]] == "current" && failed) quit(status = 1L)
