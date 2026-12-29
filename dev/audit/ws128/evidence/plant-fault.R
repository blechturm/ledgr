# The runner loads one edited source binding from a scratch copy per R process.
plant_fault <- function(fault, scratch) {
  history <- "R/history-frame.R"
  display <- "R/display-text.R"
  consistent <- "ledgr_history_require_consistent"
  edit <- switch(fault,
    presence = list(history, "print.ledgr_history",
      "tryCatch(ledgr_history_require_consistent(x),",
      "tryCatch(list(meta = ledgr_history_require_result(x)),"),
    exact_name = list(history, consistent, 'ts <- x[["ts_utc"]]', "ts <- x$ts_utc"),
    value = list(history, consistent, '!numeric_column(x[["value"]]) ||', "FALSE ||"),
    source_type = list(history, consistent,
      "(has_source && (!is.character(source) || !is.null(dim(source))))", "FALSE"),
    source_agreement = list(history, consistent,
      '  if (has_source && !isTRUE(all(source == meta[["source"]][["label"]]))) mismatch()',
      "  # source agreement check bypassed"),
    declaration = list(display, "ledgr_sweep_print_prefer",
      "if (length(at) < 2L) return(settings)", "return(settings)"))
  stopifnot(length(edit) == 4L, dir.exists(scratch))
  source <- readLines(edit[[1L]], encoding = "UTF-8")
  at <- which(grepl(edit[[3L]], source, fixed = TRUE))
  stopifnot(length(at) == 1L)
  source[at] <- sub(edit[[3L]], edit[[4L]], source[at], fixed = TRUE)
  copy <- file.path(scratch, paste0(fault, "-", basename(edit[[1L]])))
  writeLines(source, copy, useBytes = TRUE)
  on.exit(unlink(copy), add = TRUE)

  ns <- asNamespace("ledgr")
  mutated <- new.env(parent = ns)
  sys.source(copy, envir = mutated)
  replacement <- mutated[[edit[[2L]]]]
  environment(replacement) <- ns
  utils::assignInNamespace(edit[[2L]], replacement, ns = "ledgr")
  if (fault == "presence") registerS3method("print", "ledgr_history", replacement, envir = ns)
  cat("Planted", fault, "in", edit[[1L]], "\n")
}
