# Shared comparison for the parity ports (dense_port.R, pin_port.R). Sourced,
# not run. Lists differences; gates nothing.

attempt <- function(expr) tryCatch(expr, error = function(e) structure(paste0(class(e)[[1L]], ": ", conditionMessage(e)), class = "refused"))
refused <- function(x) inherits(x, "refused")

# Values compared exactly. Times are compared as seconds. A recorded text
# column is read back as a number or a logical when this build's column is
# one (the pin records store doubles with 17 significant digits, which
# round-trip). Otherwise by own type when the types agree, else as text.
comparable <- function(x) {
  if (inherits(x, "POSIXct")) return(as.numeric(x))
  if (is.list(x)) return(vapply(x, function(v) paste(format(v, digits = 17L), collapse = ";"), ""))
  if (is.factor(x)) return(as.character(x))
  x
}
time_like <- function(x) inherits(x, "POSIXct") || (is.character(x) && any(!is.na(x)) && all(grepl("^\\d{4}-\\d{2}-\\d{2}", x[!is.na(x)])))
as_seconds <- function(x) if (inherits(x, "POSIXct")) as.numeric(x) else
  as.numeric(as.POSIXct(sub("Z$", "", sub("T", " ", x)), tz = "UTC", tryFormats = c("%Y-%m-%d %H:%M:%OS", "%Y-%m-%d")))
show <- function(x) if (is.numeric(x)) format(x, digits = 17L) else as.character(x)
reread <- function(text, like) {
  if (!is.character(text)) return(text)
  parsed <- if (is.numeric(like)) suppressWarnings(as.numeric(text)) else if (is.logical(like)) as.logical(text) else return(text)
  if (all(is.na(parsed) == (is.na(text) | text %in% c("NA", "")))) parsed else text
}

# One row per column of one table pair. `oracle` and `now` are data frames,
# NULL (absent) or, for `now`, a refusal.
compare_table <- function(case, table, oracle, now) {
  row <- function(column, status, ...) data.frame(case = case, table = table, column = column, status = status,
    rows_oracle = if (is.data.frame(oracle)) nrow(oracle) else NA_integer_, rows_now = if (is.data.frame(now)) nrow(now) else NA_integer_,
    ..., stringsAsFactors = FALSE)
  blank <- list(differing = NA_integer_, max_abs = NA_real_, first_row = NA_integer_, oracle_value = NA_character_, now_value = NA_character_)
  if (is.null(now)) return(do.call(row, c(list("", "no counterpart read on this build"), blank)))
  if (refused(now)) return(do.call(row, c(list("", "reader refuses"), replace(blank, "now_value", substr(unclass(now), 1L, 200L)))))
  if (is.null(oracle)) return(do.call(row, c(list("", "not in the oracle"), blank)))
  out <- list()
  for (column in setdiff(names(oracle), names(now))) out[[length(out) + 1L]] <- do.call(row, c(list(column, "column only in the oracle"), blank))
  for (column in setdiff(names(now), names(oracle))) out[[length(out) + 1L]] <- do.call(row, c(list(column, "column only on this build"), blank))
  n <- min(nrow(oracle), nrow(now))
  if (nrow(oracle) != nrow(now)) out[[length(out) + 1L]] <- do.call(row, c(list("", "row count differs"), blank))
  for (column in intersect(names(oracle), names(now))) {
    x <- oracle[[column]][seq_len(n)]; y <- now[[column]][seq_len(n)]
    if (time_like(x) && time_like(y)) { x <- as_seconds(x); y <- as_seconds(y) } else { x <- comparable(x); y <- comparable(y) }
    x <- reread(x, y); y <- reread(y, x)
    numeric <- is.numeric(x) && is.numeric(y)
    if (!identical(class(x), class(y)) && !numeric) { x <- as.character(x); y <- as.character(y) }
    equal <- function(u, v) (is.na(u) & is.na(v)) | (!is.na(u) & !is.na(v) & u == v)
    same <- equal(x, y)
    if (all(same)) { out[[length(out) + 1L]] <- do.call(row, c(list(column, "same"), replace(blank, "differing", 0L))); next }
    i <- which(!same)[[1L]]
    # The dense oracle's prices were stored at eight decimals; say so when
    # that is the whole difference in a column.
    status <- if (numeric && all(equal(x, round(y, 8L)))) "values differ; equal once this build's are rounded to 8 decimals" else "values differ"
    out[[length(out) + 1L]] <- row(column, status, differing = sum(!same),
      max_abs = if (numeric) suppressWarnings(max(abs(x - y)[!same], na.rm = TRUE)) else NA_real_,
      first_row = i, oracle_value = show(x[[i]]), now_value = show(y[[i]]))
  }
  do.call(rbind, out)
}

# Instrument decisions, keyed by decision time and instrument. Row order and
# sequence numbers changed with the diagnostic codec; the key did not.
decisions <- function(d) {
  if (!is.data.frame(d) || nrow(d) == 0L) return(NULL)
  d <- d[d$stage == "decision" & !is.na(d$instrument_id) & nzchar(as.character(d$instrument_id)), , drop = FALSE]
  if (nrow(d) == 0L) return(NULL)
  d$key <- paste(as_seconds(d$decision_ts_utc), d$instrument_id)
  d[order(d$key, method = "radix"), , drop = FALSE]
}
compare_decisions <- function(tag, oracle, now) {
  o <- decisions(oracle); n <- decisions(now)
  label <- "run_diagnostics, instrument decisions by time and instrument"
  plain <- function(status) data.frame(case = tag, table = label, column = "", status = status,
    rows_oracle = if (is.null(o)) 0L else nrow(o), rows_now = if (is.null(n)) 0L else nrow(n),
    differing = NA_integer_, max_abs = NA_real_, first_row = NA_integer_, oracle_value = NA_character_, now_value = NA_character_)
  if (is.null(o) || is.null(n)) return(plain(if (is.null(o)) "no decision rows in the oracle" else "no decision rows on this build"))
  both <- intersect(o$key, n$key)
  drop <- c("key", "diagnostic_seq", "run_id")
  rbind(if (length(both) < nrow(o) || length(both) < nrow(n)) plain(sprintf("keys differ: %d only in the oracle, %d only on this build",
      nrow(o) - length(both), nrow(n) - length(both))),
    compare_table(tag, label, o[match(both, o$key), setdiff(names(o), drop), drop = FALSE],
      n[match(both, n$key), setdiff(names(n), drop), drop = FALSE]))
}
stage_counts <- function(case, side, d) {
  if (!is.data.frame(d) || nrow(d) == 0L) return(data.frame(case = case, side = side, stage = "(no rows)", outcome = "", reason_code = "", rows = 0L))
  n <- as.data.frame(table(stage = d$stage, outcome = d$outcome, reason_code = d$reason_code), stringsAsFactors = FALSE)
  n <- n[n$Freq > 0L, ]
  data.frame(case = case, side = side, stage = n$stage, outcome = n$outcome, reason_code = n$reason_code, rows = n$Freq)
}

# One row per kind of difference: what differs, in how many comparisons.
difference_kinds <- function(rows) {
  open <- rows[rows$status != "same", ]
  if (nrow(open) == 0L) return(NULL)
  key <- paste(open$table, open$column, open$status, sep = "\r")
  do.call(rbind, lapply(split(open, factor(key, levels = unique(key))), function(x) data.frame(
    table = x$table[[1L]], column = x$column[[1L]], status = x$status[[1L]], comparisons = nrow(x),
    which = if (nrow(x) == length(unique(rows$case))) "all" else paste(x$case, collapse = "; "),
    max_abs = if (all(is.na(x$max_abs))) NA_real_ else max(x$max_abs, na.rm = TRUE),
    example_oracle = x$oracle_value[[1L]], example_now = x$now_value[[1L]], stringsAsFactors = FALSE)))
}
