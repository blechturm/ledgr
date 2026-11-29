# LDG-3292 item 6 (follow-up for item 4, O6): the twelve registered
# loop_parity.R faults that evidence/ldg3292/o6/faults.csv routes to item 6,
# each rehosted on its own at its registered site on the installed
# candidate (i6_probe_core.R ip_registered; nonfill_block_unsplit is its
# registered mutation of ledgr_facts_emit_ca, i6_bound.R --mutate), on every
# registered workload and bound (loop_variants.csv and the adds of
# loop_variant_changes.csv), in the given debug mode. Each row is one
# fresh i6_bound.R process and is judged as loop_parity.R judged a variant:
#   CAUGHT     its reach mark ran (counted apart from the detector), its
#              expected signal fired, the detector record matches its path
#              pattern, every condition new against the positive run matches
#              its error pattern (none allowed without one) and, with a table
#              pattern "^$", no table differs from the positive run;
#   UNREACHED  the reach mark never ran; UNRELATED a new condition the fault
#              does not intend; MISSED otherwise.
# Signals: store (a bridge or ledgr_store_append call while pulses run, in
# the parent or a worker), sink (an output-handler call while pulses run),
# hold (a hold expansion while pulses run), unbounded (an expansion over more
# than one pulse, or an append or delivery over the bound, at bound one),
# rollback (tables differ, no ledger event left, a ledger_events append
# completed before the fault), fault_without_append (tables differ, no
# ledger_events append before the fault). control_wrong_store_path is the
# negative control: its store signal fires but its declared path (rapi_bind)
# is not reached, so it must come back MISSED.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript i6_registered_faults.R --lib=<candidate> --positive=<dir>
#     --scratch=<dir> --out=<csv>
local({
  argv <- commandArgs(TRUE)
  a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("rf", list(here = here, lib = a("lib"), positive = a("positive"), scratch = a("scratch"), out = a("out")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
d <- Sys.getenv("LEDGR_INTERNAL_DEBUG", "0")
dir.create(rf$scratch, recursive = TRUE, showWarnings = FALSE)
faults <- c("write_in_loop", "store_execute", "store_bind", "store_query", "store_append", "hold_in_loop", "batch_fault",
            "fault_before_append", "expand_whole", "expand_extra", "nonfill_block_unsplit", "control_wrong_store_path")
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
v <- rd(file.path(rf$here, "loop_variants.csv"))
vc <- rd(file.path(rf$here, "loop_variant_changes.csv"))
reg <- unique(rbind(v[v$mutation %in% faults, c("mutation", "workload", "batch_rows")],
                    vc[vc$action == "add" & vc$mutation %in% faults, c("mutation", "workload", "batch_rows")]))
# control_wrong_store_path's registration: loop_variants.R's negative
# control, crossover_3x40 at bound 8 (recorded with debug off; run in both modes here)
if (!"control_wrong_store_path" %in% reg$mutation) {
  reg <- rbind(reg, data.frame(mutation = "control_wrong_store_path", workload = "crossover_3x40", batch_rows = 8L))
}
reg <- reg[order(match(reg$mutation, faults), reg$workload), ]
expect <- local({ e <- new.env(); sys.source(file.path(rf$here, "i6_probe_core.R"), envir = e, toplevel.env = e); e$ip_registered_expect })
expect$nonfill_block_unsplit <- list(expect = "unbounded", tables = "^$")

run <- function(tag, workload, args) {
  out <- file.path(rf$scratch, tag)
  log <- file.path(rf$scratch, paste0(tag, ".log"))
  st <- suppressWarnings(system2(rscript, c(file.path(rf$here, "i6_bound.R"), paste0("--lib=", rf$lib), paste0("--out=", out),
    paste0("--workloads=", workload), paste0("--tag=", tag), args), stdout = log, stderr = log))
  f <- file.path(out, sprintf("points_%s_debug%s.csv", tag, d))
  list(status = st, row = if (file.exists(f)) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = c("NA"))[1L, ] else NULL,
       tables = if (file.exists(file.path(out, "gate", paste0(workload, "_lean.rds")))) readRDS(file.path(out, "gate", paste0(workload, "_lean.rds"))))
}
env_tmp_re <- "Rtmp[A-Za-z0-9]+(/|\\\\+)(loop_parity|oracle_candidate)(/|\\\\+)"
normalize <- function(t) lapply(t, function(p) lapply(p, function(x) {
  if (!is.data.frame(x)) return(x)
  for (col in names(x)) if (is.character(x[[col]])) x[[col]] <- gsub(env_tmp_re, "<SESSION_TMP>/", x[[col]], perl = TRUE)
  if ("selected_at_utc" %in% names(x)) x$selected_at_utc[grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$", x$selected_at_utc)] <- "<WALL_CLOCK>"
  x
}))
differing <- function(a, b) {
  a <- normalize(a); b <- normalize(b); out <- character()
  for (p in union(names(a), names(b))) for (t in union(names(a[[p]]), names(b[[p]]))) if (!identical(a[[p]][[t]], b[[p]][[t]])) out <- c(out, t)
  unique(out)
}
cond_messages <- function(tables) {
  out <- character()
  for (p in tables) for (x in p) {
    if (!is.data.frame(x)) next
    for (col in intersect(names(x), c("message", "error_msg"))) out <- c(out, as.character(x[[col]]))
    if (all(c("outcome", "detail_json") %in% names(x))) out <- c(out, as.character(x$detail_json[x$outcome %in% "error"]))
  }
  unique(out[!is.na(out) & nzchar(out)])
}
events_left <- function(t) sum(vapply(t, function(p) if (is.data.frame(p$ledger_events)) nrow(p$ledger_events) else 0L, 0L))
# The positive run of each registered workload and bound (the same mode).
positives <- list()
positive_of <- function(workload, bound) {
  key <- paste(workload, bound)
  if (!is.null(positives[[key]])) return(positives[[key]])
  arm <- if (bound == 1L) "batch1" else if (bound == 8L) "bound8" else "normal"
  f <- file.path(rf$positive, sprintf("%s_d%s", arm, d), "gate", paste0(workload, "_lean.rds"))
  t <- if (file.exists(f)) readRDS(f) else {
    r <- run(sprintf("positive_%s_b%d_d%s", workload, bound, d), workload, if (bound != 65536L) paste0("--bound=", bound))
    if (is.null(r$row) || !identical(r$row$verdict, "OK")) stop("positive run failed: ", key, call. = FALSE)
    r$tables
  }
  positives[[key]] <<- t
  t
}
s <- function(x) if (is.null(x) || is.na(x)) "" else as.character(x)
rows <- list()
for (k in seq_len(nrow(reg))) {
  f <- reg$mutation[[k]]; w <- reg$workload[[k]]; b <- as.integer(reg$batch_rows[[k]])
  e <- expect[[f]]
  registration <- "loop_parity.R / loop_variants.csv"
  # amendment_ws49d (9) (tickets.yml, 2026-11-29): write_in_loop with debug
  # off on a durable run is registered with its outcome, the store's
  # duplicate-key refusal with nothing kept (the event_seq validator that
  # refused it before the store is debug-only, R/output-handler.R:447-460).
  # The condition the user sees is DuckDB's "Current transaction is aborted",
  # which masks the constraint error; that masking routes to the cleanup cut
  # (amendment_ws49d (10)) and is recorded as it is, not fixed here.
  if (identical(f, "write_in_loop") && identical(d, "0") && w %in% c("crossover_3x40", "reconciliation_stop", "tight_cash")) {
    e <- list(expect = "store_duplicate_key_refusal", path = "write_fill_events", error = "Current transaction is aborted")
    registration <- "amendment_ws49d (9); the masking of the constraint error routes to the cleanup cut, amendment_ws49d (10), not fixed here"
  }
  args <- c(if (b != 65536L) paste0("--bound=", b), if (f == "nonfill_block_unsplit") "--mutate=nonfill_block_unsplit" else paste0("--registered=", f))
  r <- run(sprintf("%s_%s_b%d_d%s", f, w, b, d), w, args)
  x <- r$row
  pos <- positive_of(w, b)
  diff_tabs <- if (is.null(r$tables)) "<no tables>" else differing(r$tables, pos)
  new_errors <- if (is.null(r$tables)) character() else setdiff(cond_messages(r$tables), cond_messages(pos))
  reach <- if (f == "nonfill_block_unsplit") x$control_reach else x$fault_reach + x$worker_reach
  record <- c(s(x$store_window), s(x$sink_window), s(x$worker_store), s(x$worker_sink))
  appended <- isTRUE(x$events_appends > 0L)
  differ <- length(diff_tabs) > 0L
  maxd <- max(c(x$max_event_delivery_durable, x$max_event_delivery_memory, x$max_diag_delivery_durable, x$max_diag_delivery_memory), na.rm = TRUE)
  # The run's outcome as the user sees it (the run path's tables).
  rt <- if (is.null(r$tables)) NULL else r$tables$run
  ascii <- function(z) iconv(gsub("[\r\n]+", " ", paste(z, collapse = " | ")), from = "UTF-8", to = "ASCII", sub = "?")
  user_class <- if (is.data.frame(rt$run_conditions) && nrow(rt$run_conditions)) ascii(rt$run_conditions$class) else ""
  user_message <- if (is.data.frame(rt$run_conditions) && nrow(rt$run_conditions)) ascii(rt$run_conditions$message) else ""
  runs_status <- if (is.data.frame(rt$runs)) paste(rt$runs$status, collapse = ";") else ""
  ledger_kept <- if (is.data.frame(rt$ledger_events)) nrow(rt$ledger_events) else NA_integer_
  first_error <- s(x$first_append_error)
  seen <- c(
    store_duplicate_key_refusal = grepl("^ledger_events: .*duplicate key", first_error) && identical(runs_status, "FAILED") && identical(ledger_kept, 0L) &&
      nzchar(s(x$sink_window)),
    store = nzchar(s(x$store_window)) || nzchar(s(x$worker_store)),
    sink = nzchar(s(x$sink_window)) || nzchar(s(x$worker_sink)),
    hold = isTRUE(x$holds_in_window > 0L) || isTRUE(x$worker_holds > 0L),
    unbounded = b == 1L && (isTRUE(x$max_range_pulses > 1L) || isTRUE(x$worker_max_range > 1L) || isTRUE(x$max_append_rows > 1L) || maxd > 1L),
    rollback = differ && events_left(r$tables) == 0L && appended,
    fault_without_append = differ && !appended)
  path_ok <- is.null(e$path) || any(grepl(e$path, record, fixed = TRUE))
  unrelated <- if (is.null(e$error)) new_errors else new_errors[!grepl(e$error, new_errors)]
  tables_ok <- is.null(e$tables) || (identical(e$tables, "^$") && !differ)
  verdict <- if (is.null(x)) "NOT RUN" else if (!isTRUE(reach > 0L)) "UNREACHED" else if (length(unrelated)) "UNRELATED" else
    if (isTRUE(seen[[e$expect]]) && tables_ok && path_ok) "CAUGHT" else "MISSED"
  wanted <- if (isTRUE(e$negative)) "MISSED" else "CAUGHT"
  rows[[k]] <- data.frame(debug = as.integer(d), fault = f, workload = w, bound = b, expect = e$expect, path = s(e$path),
    reach = reach, signals = paste(names(seen)[seen], collapse = ";"), detector_record = paste(setdiff(record, ""), collapse = " | "),
    differing_tables = paste(diff_tabs, collapse = ";"),
    # ASCII only in evidence: duckdb's messages carry a non-ASCII bullet, written as "?"
    new_errors = iconv(paste(substr(new_errors, 1L, 160L), collapse = " | "), from = "UTF-8", to = "ASCII", sub = "?"),
    events_left = if (is.null(r$tables)) NA_integer_ else events_left(r$tables), events_appends = x$events_appends,
    first_append_error = first_error, user_condition_class = user_class, user_condition_message = user_message,
    runs_status = runs_status, ledger_rows_kept = ledger_kept, registration = registration,
    workers = s(x$workers), verdict = verdict, wanted = wanted, ok = identical(verdict, wanted), stringsAsFactors = FALSE)
  cat(sprintf("%-26s %-22s b%-5d %-10s (wanted %s)\n", f, w, b, verdict, wanted)); flush.console()
}
out <- do.call(rbind, rows)
utils::write.csv(out, rf$out, row.names = FALSE)
cat(sprintf("%d registered fault rows, %d as wanted\n", nrow(out), sum(out$ok)))
if (!all(out$ok)) quit(save = "no", status = 1L)
cat("REGISTERED FAULTS PASS\n")
