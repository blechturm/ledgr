# Close-review finding 4 witness. Reprocesses the retained diagnostic record
# of the full fixture run (terminal_release.json from the run at f305e6fc)
# with the patched report helpers, taken verbatim from terminal_release.R,
# and with the pre-patch helpers from the branch HEAD for contrast. Faults:
#   F1  field order reversed in the straight and reopened native identities;
#   F2  the first normalized diagnostic count changed from integer to
#       character;
#   T10 the trailing T10 DISPOSITION price (outputs.events[[404L]]) 0 -> 1.
# Each fault is diffed against the unfaulted record (isolated rows) and
# against the pin (the 25 real identity rows plus the fault rows), and the
# strict check_terminal() is run against the unfaulted payload. No build, no
# fixture run.
#
# Usage: Rscript close_review_detector.R <worktree> <terminal_release.json> <committed terminal_diff.csv>

args <- commandArgs(TRUE)
repo <- normalizePath(args[[1L]], winslash = "/")
record_path <- normalizePath(args[[2L]], winslash = "/", mustWork = TRUE)
diff_path <- normalizePath(args[[3L]], winslash = "/", mustWork = TRUE)
script <- file.path(repo, "dev/bench/v0_2_2_long_window_regression")
env <- new.env()
source(file.path(script, "terminal_build.R"), local = env)
source(file.path(script, "check_terminal_record.R"), local = env)
say <- function(...) cat(..., "\n", sep = "")
helpers <- function(exprs) {
  fx <- new.env(parent = globalenv())
  for (e in exprs) {
    if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.name(e[[2L]]) &&
        startsWith(as.character(e[[2L]]), "report_") &&
        !as.character(e[[2L]]) %in% c("report_path", "report_stages")) {
      eval(e, fx)
    }
  }
  fx
}
new <- helpers(parse(file.path(script, "terminal_release.R"), keep.source = FALSE))
old_src <- system2("git", c("-C", repo, "show", "HEAD:dev/bench/v0_2_2_long_window_regression/terminal_release.R"),
                   stdout = TRUE)
old <- helpers(parse(text = old_src, keep.source = FALSE))
rows <- function(d) if (is.null(d)) 0L else nrow(d)
show <- function(d) if (!is.null(d)) print(d, right = FALSE, row.names = FALSE)

say("record: ", record_path, " sha256 ", unname(tools::sha256sum(record_path)))
pin_path <- file.path(script, env$terminal_pin)
say("pin blob: ", env$terminal_git(repo, "hash-object", pin_path))
pin <- env$terminal_payload(jsonlite::read_json(pin_path))
record <- jsonlite::read_json(record_path)
saved <- env$terminal_payload(record)
say("record commit: ", record$commit)

# Real record -----------------------------------------------------------------
real <- new$report_diff(pin, saved)
committed <- utils::read.csv(diff_path, colClasses = "character")
same25 <- rows(real) == 25L && identical(real$path, committed$path) &&
  identical(real$pin, committed$pin) && identical(real$observed, committed$observed)
say("real record: ", rows(real), " rows; identical to the committed terminal_diff.csv (", nrow(committed),
    " rows): ", same25)
say("real record: payload shape identical to the pin: ", identical(new$report_shape(pin), new$report_shape(saved)))
say("real record: strict checker: ", paste(env$check_terminal(record, pin), collapse = "; "))

# Faults -------------------------------------------------------------------------
f1 <- record
for (arm in c("straight", "reopened")) f1$native_identities[[arm]] <- rev(f1$native_identities[[arm]])
f2 <- record
f2$outputs$diagnostics[[1L]] <- as.character(f2$outputs$diagnostics[[1L]])
f3 <- record
price <- f3$outputs$events[[404L]]
stopifnot(startsWith(price, "DISPOSITION|T10|"), endsWith(price, "|0"))
f3$outputs$events[[404L]] <- sub("0$", "1", price)
faults <- list(F1 = f1, F2 = f2, T10 = f3)
ok <- same25
for (name in names(faults)) {
  f <- env$terminal_payload(faults[[name]])
  strict <- env$check_terminal(faults[[name]], saved)
  iso_old <- old$report_diff(saved, f)
  iso_new <- new$report_diff(saved, f)
  vs_pin <- new$report_diff(pin, f)
  shape_differs <- !identical(new$report_shape(saved), new$report_shape(f))
  old_shape_differs <- !identical(old$report_shape(saved$outputs), old$report_shape(f$outputs))
  say("")
  say("== ", name, " ==")
  say("strict check_terminal against the unfaulted payload: ", paste(strict, collapse = "; "))
  say("pre-patch helpers: ", rows(iso_old), " rows; outputs shape differs: ", old_shape_differs)
  show(iso_old)
  say("patched helpers: ", rows(iso_new), " rows; payload shape differs: ", shape_differs)
  show(iso_new)
  extra <- if (is.null(vs_pin)) character() else setdiff(vs_pin$path, real$path)
  keeps25 <- !is.null(vs_pin) && all(real$path %in% vs_pin$path)
  say("patched against the pin: ", rows(vs_pin), " rows = 25 identity rows kept (", keeps25,
      ") + fault rows at ", paste(extra, collapse = ", "))
  expect_paths <- switch(name, F1 = c("/native_identities/straight", "/native_identities/reopened"),
                         F2 = paste0("/outputs/diagnostics/", gsub("/", "~1", names(saved$outputs$diagnostics)[[1L]],
                                                                    fixed = TRUE)),
                         T10 = "/outputs/events/404")
  visible <- !is.null(iso_new) && all(iso_new$pin != iso_new$observed)
  case_ok <- identical(strict, "Terminal record differs from its oracle") && identical(iso_new$path, expect_paths) &&
    visible && keeps25 && identical(sort(extra), sort(expect_paths)) && rows(vs_pin) == 25L + length(expect_paths)
  if (name != "T10") case_ok <- case_ok && shape_differs
  if (name == "T10") case_ok <- case_ok && !shape_differs && identical(iso_new$observed, f$outputs$events[[404L]])
  say(name, ": ", if (case_ok) "explicit" else "NOT EXPLICIT")
  ok <- ok && case_ok
}
say("")
say(if (ok) "DETECTOR_PATCH_OK" else "DETECTOR_PATCH_FAIL")
quit(save = "no", status = if (ok) 0L else 1L)
