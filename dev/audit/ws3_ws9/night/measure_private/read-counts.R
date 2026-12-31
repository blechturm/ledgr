# Part 28; untimed DBI tracing only. No package namespace replacement.
# Rscript read-counts.R run LIB MANIFEST SURFACE SCRATCH OUTPUT
# Rscript read-counts.R check LIB OUTPUT UNUSED SCRATCH REPORT
# SURFACE accepts reads.R selectors plus list and info. For session RDS inputs
# supply session_id and reference list(open, folds, scores, grid) in answers;
# selectors session, folds, scores, grid use the public by-ID routes.
# Counts at the DBI generic boundary are not internal proof/decode counts.
# SQL returned rows can contain hashes, aggregates and primitive columns;
# they must never be labelled logical diagnostic rows decoded.
# Rows used below are output rows where a table exists. A summary is a list
# of fields: its dependency-row consumption cannot be observed through DBI.
# No Cut 58 delta allowance is invented. Generic call counts at this build
# require a matched recount at the historical build before trigger disposal.
source("dev/audit/ws3_ws9/night/measure_private/reads.R")
p28_count_log <- new.env(parent = emptyenv())
p28_count_log$rows <- list()
p28_count_log$surface <- ""
p28_dbi_enter <- function(operation, statement = "") {
  i <- length(p28_count_log$rows) + 1L
  p28_count_log$rows[[i]] <- list(surface = p28_count_log$surface,
    operation = operation, statement = paste(statement, collapse = " "), returned_rows = NA_integer_)
  i
}
p28_dbi_exit <- function(i, value) {
  if (is.data.frame(value)) p28_count_log$rows[[i]]$returned_rows <- nrow(value)
  invisible(NULL)
}
p28_count_trace <- function() {
  p28_count_log$tracing <- TRUE
  # Entry index is local to the traced call, so nested DBI calls keep order.
  for (name in c("dbGetQuery", "dbSendQuery", "dbFetch", "dbExecute", "dbSendStatement")) {
    entry <- substitute({ .p28_index <- p28_dbi_enter(OP,
      if (exists("statement", inherits = FALSE)) statement else "") }, list(OP = name))
    trace(name, where = asNamespace("DBI"), tracer = entry,
      exit = quote(p28_dbi_exit(.p28_index, returnValue())), print = FALSE)
  }
}
p28_count_untrace <- function() {
  if (!isTRUE(p28_count_log$tracing)) return(invisible(NULL))
  for (name in c("dbGetQuery", "dbSendQuery", "dbFetch", "dbExecute", "dbSendStatement"))
    untrace(name, where = asNamespace("DBI"))
  p28_count_log$tracing <- FALSE
}
p28_count_check <- function(x) {
  if (x$surface %in% c("promotion", "promotion_id") && any(grepl(
    "selectr.run_id,r.status,r.config_binding", tolower(gsub("[[:space:]]+", "", x$statements$statement)), fixed = TRUE)))
    stop("Opener header found in promotion-reader trace")
  stopifnot(identical(x$build, p28_commit()),
    nzchar(x$input_digest),
    all(x$statements$operation %in% c("dbGetQuery", "dbSendQuery", "dbFetch", "dbExecute", "dbSendStatement")),
    identical(x$statements$surface, rep(x$surface, nrow(x$statements))),
    all(is.na(x$statements$returned_rows) | x$statements$returned_rows >= 0L),
    identical(x$proofs, NA_integer_), identical(x$decoded_rows, NA_integer_))
  p28_equal(x$value, x$expected, "traced reader/full answer")
  p28_equal(x$used_rows, if (is.data.frame(x$value)) nrow(x$value) else NA_integer_, "output rows used")
  p28_equal(x$counts, table(factor(x$statements$operation,
    levels = c("dbGetQuery", "dbSendQuery", "dbFetch", "dbExecute", "dbSendStatement"))), "statement totals")
}
p28_counts <- function(m, surface, scratch) {
  h <- p28_copy(m, scratch, timed = FALSE)
  on.exit(ledgr_snapshot_close(h$snapshot), add = TRUE); on.exit(close(h$bt), add = TRUE)
  if (surface == "promotion") {
    b <- ledgr_run_open(h$snapshot, m$promotion_run_id); on.exit(close(b), add = TRUE)
    p28_run_universe(b$config, m$universe)
  }
  if (surface == "promotion_id") {
    p28_run_universe(ledgr_run_info(h$snapshot, m$promotion_run_id)$config, m$universe)
    ex <- readRDS(m$experiment)(h$snapshot, m$universe)
  }
  # Opening is disclosed separately, outside this reader-only inventory.
  p28_count_log$rows <- list(); p28_count_log$surface <- surface
  p28_count_trace(); on.exit(p28_count_untrace(), add = TRUE)
  value <- switch(surface,
    list = ledgr_run_list(h$snapshot), info = ledgr_run_info(h$snapshot, m$run_id),
    session = ledgr_walk_forward_open(h$snapshot, m$session_id),
    folds = ledgr_walk_forward_folds(h$snapshot, m$session_id),
    scores = ledgr_walk_forward_scores(h$snapshot, m$session_id),
    grid = ledgr_walk_forward_grid(h$snapshot, m$session_id),
    promotion = ledgr_promotion_context(b),
    promotion_id = ledgr_run_promotion_context(ex, m$promotion_run_id),
    p28_read(h$bt, surface, m))
  p28_count_untrace()
  sql <- if (length(p28_count_log$rows)) do.call(rbind,
    lapply(p28_count_log$rows, as.data.frame, stringsAsFactors = FALSE)) else
    data.frame(surface = character(), operation = character(), statement = character(), returned_rows = integer())
  # No timing is collected in this process. Two DBI boundary levels are kept
  # separately rather than added together as an invented statement total.
  if (surface %in% p28_surfaces) expected <- p28_expected(m, surface) else {
    refs <- measure_read_rds(m$answers); expected <- refs$reference[[surface]]
    if (is.null(expected)) stop("Input lacks independently prepared public reference: ", surface)
  }
  if (surface == "session") {
    # This one attribute is a physical locator, changed by the mandated copy.
    p28_equal(attr(value, "db_path"), h$path, "session copy locator")
    attr(value, "db_path") <- attr(expected, "db_path")
  }
  if (surface == "info") {
    p28_equal(value$db_path, h$path, "run-info copy locator")
    value$db_path <- expected$db_path
  }
  list(surface = surface, build = m$build, input_digest = m$input_digest, statements = sql,
    counts = table(factor(sql$operation, levels = c("dbGetQuery", "dbSendQuery", "dbFetch", "dbExecute", "dbSendStatement"))),
    value = value, expected = expected, used_rows = if (is.data.frame(value)) nrow(value) else NA_integer_,
    proofs = NA_integer_, decoded_rows = NA_integer_,
    seam = c("ledgr_backtest_ensure_snapshot: DBI cannot distinguish proof reuse from full verification",
      "ledgr_backtest_diagnostics_filtered: SQL rows precede logical decode; need scoped decoder row observer"))
}
p28_counts_main <- function(a) {
  stopifnot(length(a) == 6L); p28_start(a[[2L]], a[[5L]])
  if (a[[1L]] == "check") {
    x <- measure_read_rds(a[[3L]], verify_digest = TRUE)
    measure_binding(x$input_files$input, x$input_files$grid, x$input_files); p28_count_check(x)
    rows <- p28_faults(x, p28_count_check, c("value", "expected", "used_rows", "counts", "statements", "build", "input_digest", "proofs", "decoded_rows"),
      file.path(a[[5L]], "planted"))
    write.csv(rows, a[[6L]], row.names = FALSE); return(invisible(NULL))
  }
  stopifnot(a[[1L]] == "run", !file.exists(a[[6L]]))
  binding <- measure_binding(a[[3L]])
  m <- measure_input(a[[3L]]); m$build <- p28_commit()
  x <- p28_counts(m, a[[4L]], a[[5L]])
  p28_count_check(x)
  p28_csv(x$statements, paste0(a[[6L]], ".csv"))
  p28_csv(data.frame(operation = names(x$counts), calls = as.integer(x$counts), used_rows = x$used_rows,
    proofs = x$proofs, decoded_rows = x$decoded_rows), paste0(a[[6L]], ".totals.csv"))
  x$input_files <- measure_binding(a[[3L]], expected = binding)
  measure_publish(x, a[[6L]])
}
if (sys.nframe() == 0L) measure_launch(function() p28_entry(p28_counts_main, commandArgs(TRUE), "dev/audit/ws3_ws9/night/measure_private/read-counts.R"), commandArgs(TRUE), "dev/audit/ws3_ws9/night/measure_private/read-counts.R", if (commandArgs(TRUE)[1] %in% c("schedule", "schedule-check")) 7L else 6L)
