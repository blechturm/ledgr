# One-off for Cut 70 LDG-3459: remove each protection in turn and list which
# expectations of the connections topic then fail. Not a standing check.
# Usage: Rscript cut70_removal.R <worktree>
pkg <- commandArgs(trailingOnly = TRUE)[[1L]]
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", TMPDIR = "E:/ledgr-tmp", TMP = "E:/ledgr-tmp", TEMP = "E:/ledgr-tmp")
suppressMessages(pkgload::load_all(pkg, quiet = TRUE))
ns <- asNamespace("ledgr")
run <- function() {
  results <- suppressMessages(testthat::test_dir(file.path(pkg, "tests", "testthat"), filter = "persistence-connections",
    reporter = testthat::SilentReporter$new(), stop_on_failure = FALSE, load_package = "none"))
  bad <- character()
  for (r in results) for (e in r$results) {
    if (inherits(e, "expectation_success") || inherits(e, "expectation_skip")) next
    bad <- c(bad, as.character(if (!is.null(e$srcref)) e$srcref[[1L]] else NA))
  }
  if (length(bad)) paste(unique(bad), collapse = ",") else "none fail"
}
set <- function(name, value) {
  unlockBinding(name, ns)
  assign(name, value, envir = ns)
  lockBinding(name, ns)
}
# Replace the k-th call to `callee` inside the body of `name` with TRUE.
without_call <- function(name, callee, k) {
  seen <- 0L
  walk <- function(x) {
    if (is.call(x)) {
      if (identical(x[[1L]], as.name(callee))) {
        seen <<- seen + 1L
        if (seen == k) return(TRUE)
      }
      for (i in seq_along(x)) {
        el <- x[[i]]
        if (missing(el) || is.null(el)) next
        x[[i]] <- walk(el)
      }
    }
    x
  }
  fn <- get(name, envir = ns)
  original <- fn
  body(fn) <- walk(body(fn))
  stopifnot(seen >= k)
  set(name, fn)
  original
}
report <- function(label, mutate) {
  restore <- mutate()
  on.exit(restore(), add = TRUE)
  cat(sprintf("%-62s failing lines: %s\n", label, run()))
}
swap <- function(name, value) function() {
  original <- get(name, envir = ns)
  set(name, value)
  function() set(name, original)
}
cut <- function(name, callee, k) function() {
  original <- without_call(name, callee, k)
  function() set(name, original)
}
cat(sprintf("%-62s failing lines: %s\n", "unchanged", run()))
report("pin removed", swap("ledgr_store_settings_pin", function(con) invisible(TRUE)))
report("gate check removed", cut("ledgr_store_assert_current", "ledgr_store_settings_refuse", 1L))
report("all checks after the gate removed", swap("ledgr_store_settings_check", function(con, parent = NULL) invisible(TRUE)))
report("list: empty-result check removed", cut("ledgr_snapshot_list", "ledgr_store_settings_check", 1L))
report("list: return check removed", cut("ledgr_snapshot_list", "ledgr_store_settings_check", 2L))
report("info: return check removed", cut("ledgr_snapshot_info", "ledgr_store_settings_check", 1L))
report("validate_schema: return check removed", cut("ledgr_validate_schema", "ledgr_store_settings_check", 1L))
report("seal: already-sealed check removed", cut("ledgr_snapshot_seal", "ledgr_store_settings_check", 1L))
report("seal: FAILED-marker guard removed", cut("ledgr_snapshot_seal", "ledgr_store_settings_check", 2L))
report("seal: pre-commit check removed", cut("ledgr_snapshot_seal", "ledgr_store_settings_check", 3L))
report("recovery: pre-commit check removed", cut("ledgr_recover_run", "ledgr_store_settings_check", 1L))
report("handover: reset removed", swap("ledgr_store_settings_release", function(con) invisible(TRUE)))
report("handover: plain RESET instead of RESET SESSION", swap("ledgr_store_settings_release", function(con) {
  for (setting in c("default_order", "default_null_order", "default_collation")) DBI::dbExecute(con, paste("RESET", setting))
  invisible(TRUE)
}))
