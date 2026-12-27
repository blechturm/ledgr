# Cut 58 WS114 oracle check (LDG-3428): compares a candidate's controls with
# the base controls LDG-3427 saved, value by value.
#
#   Rscript oracle_check.R <candidate controls dir> <base controls dir> <report file>
#
# Both directories are outputs of controls.R. Allowed differences, from the
# ticket: the two new completion fields and the sizing class; the overview's
# `status` field was added in review round 1. Everything else must be
# identical(). Exits non-zero on any failed check.
args <- commandArgs(TRUE)
if (length(args) < 3L) stop("usage: oracle_check.R <candidate dir> <base dir> <report file>")
cand <- readRDS(file.path(args[[1]], "controls.rds"))
base <- readRDS(file.path(args[[2]], "controls.rds"))
report <- args[[3]]
stopifnot(isTRUE(base$meta$base_routes), !isTRUE(cand$meta$base_routes))

new_completion <- c("first_insufficient_cash_instrument_id", "first_insufficient_cash_decision_ts_utc")
# The candidate value with the allowed differences removed.
as_base <- function(k, value) {
  if (inherits(value, "error")) return(value)
  if (identical(k, "completion")) {
    out <- value[setdiff(names(value), new_completion)]
    return(structure(out, class = class(value)))
  }
  if (identical(k, "sizing")) return(unclass(value))
  value
}
withheld_of <- function(metrics) attr(metrics, "withheld", exact = TRUE) %||% character()
reason_of <- function(metrics) attr(metrics, "withheld_reason", exact = TRUE) %||% NA_character_
`%||%` <- function(a, b) if (is.null(a)) b else a

rows <- list()
check <- function(fixture, mode, item, ok, detail = "") {
  rows[[length(rows) + 1L]] <<- data.frame(fixture = fixture, mode = mode, check = item,
                                           pass = isTRUE(ok), detail = detail, stringsAsFactors = FALSE)
}
focused_keys <- c("completion", "valuation", "actions", "sizing")
field_keys <- c("schedule", "warmup", "execution_timing", "quantity_step", "off_session_bars")
summary_names <- c("run_id", "status", "metrics", "withheld", "withheld_reason", focused_keys, field_keys)

for (fx in names(base$values)) for (mode in c("live", "reopened")) {
  b <- base$values[[fx]][[mode]]
  c0 <- cand$values[[fx]][[mode]]
  s <- c0$summary
  check(fx, mode, "summary value class and names",
        inherits(s, "ledgr_backtest_summary") && identical(names(s), summary_names))
  check(fx, mode, "run_id", identical(s$run_id, base$fixtures[[fx]]$run_id))
  # Review round 1 (F4) added the persisted run status; every fixture records
  # completion evidence, so it equals the base completion status.
  check(fx, mode, "status equals the base completion status", identical(s$status, b$completion$completion_status))
  for (k in focused_keys) {
    check(fx, mode, sprintf('summary(bt, what = "%s") equals base', k), identical(as_base(k, c0[[k]]), b[[k]]))
    check(fx, mode, sprintf("summary(bt)$%s equals base", k), identical(as_base(k, s[[k]]), b[[k]]))
    check(fx, mode, sprintf('identical(summary(bt, what = "%s"), summary(bt)$%s)', k, k), identical(c0[[k]], s[[k]]))
  }
  check(fx, mode, "completion gains the two first-refusal fields last",
        identical(names(c0$completion), c(names(b$completion), new_completion)) &&
          is.character(c0$completion[[new_completion[[1L]]]]) &&
          inherits(c0$completion[[new_completion[[2L]]]], "POSIXct") &&
          identical(attr(c0$completion[[new_completion[[2L]]]], "tzone"), "UTC"))
  check(fx, mode, "sizing gains class ledgr_sizing_summary",
        identical(class(c0$sizing), c("ledgr_sizing_summary", "list")))
  for (k in field_keys) check(fx, mode, sprintf("summary(bt)$%s equals base", k), identical(s[[k]], b[[k]]))
  pairs <- list(default = list(s, b$metrics), metric_context = list(c0$summary_context, b$metrics_context),
                risk_free_rate = list(c0$summary_rate, b$metrics_rate))
  for (p in names(pairs)) {
    sv <- pairs[[p]][[1L]]
    bm <- pairs[[p]][[2L]]
    check(fx, mode, sprintf("metrics (%s) equal base with attributes", p), identical(sv$metrics, bm))
    check(fx, mode, sprintf("withheld and withheld_reason (%s) equal base attributes", p),
          identical(sv$withheld, withheld_of(bm)) && identical(sv$withheld_reason, reason_of(bm)))
    check(fx, mode, sprintf("ledgr_compute_metrics (%s) unchanged", p),
          identical(c0[[c(default = "metrics", metric_context = "metrics_context", risk_free_rate = "metrics_rate")[[p]]]], bm))
  }
}

# Damaged copies: the owning route refuses with the base class, at least one
# intact focused route returns its base value, and the overview refuses with
# the owning class.
for (case in names(base$damage)) {
  bd <- base$damage[[case]]$routes
  cd <- cand$damage[[case]]$routes
  owner <- if (identical(case, "metrics")) "metrics" else case
  check(case, "damaged", sprintf("owning route (%s) refuses with the base class", owner),
        identical(cd[[owner]]$status, "error") && identical(cd[[owner]]$class, bd[[owner]]$class),
        paste(cd[[owner]]$class))
  intact <- vapply(setdiff(focused_keys, owner), function(k) {
    identical(cd[[k]]$status, "ok") && identical(bd[[k]]$status, "ok") &&
      identical(as_base(k, cd[[k]]$value), bd[[k]]$value)
  }, logical(1))
  check(case, "damaged", "at least one intact focused route returns its base value", any(intact),
        paste(names(intact)[intact], collapse = ", "))
  check(case, "damaged", "overview refuses with the owning class",
        identical(cd$overview$status, "error") && identical(cd$overview$class, bd[[owner]]$class),
        paste(cd$overview$class))
  for (k in c(focused_keys, "metrics", "print")) {
    check(case, "damaged", sprintf("%s outcome as base", k),
          identical(cd[[k]]$status, bd[[k]]$status) && identical(cd[[k]]$class, bd[[k]]$class),
          paste(cd[[k]]$status, cd[[k]]$class))
  }
}

out <- do.call(rbind, rows)
write.csv(out, report, row.names = FALSE)
cat(sprintf("%d checks, %d failed\n", nrow(out), sum(!out$pass)))
if (any(!out$pass)) {
  print(out[!out$pass, ], row.names = FALSE)
  quit(status = 1L)
}
