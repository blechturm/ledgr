# LDG-3292 item 6: the controls of observation points (c) and (d) and the
# terminal faults (CW-4, CW-3's detectors, CW-5), each a fresh i6_bound.R
# child process in the given debug mode, judged against the positive runs
# of the same mode (their points rows and tables, under --positive).
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript i6_bound_controls.R --lib=<candidate> --positive=<dir>
#     --scratch=<dir> --out=<csv>
#
# --positive holds the positive runs: batch1_d<d>/, bound8_d<d>/, normal_d<d>/
# (gate/<id>_lean.rds and points_*.csv).
#
# (c) controls (rehosted at their product owners, each reach counted apart
# from its detector, its own predicate failing while the tables stay
# identical to the positive run's):
#   expand_whole  loop_publish's range end replaced by the whole run (bound 1)
#   expand_extra  an extra whole-run loop_expand beside the bounded transfer
#   nonfill_block_unsplit  ledgr_facts_emit_ca writes a captured block whole
#                 (ledgr_test_mutate of the installed function; s4_dividend_mixed)
# (d) controls (positive controls of each silent detector, and the window's
# own cleanup):
#   store_poke    a store statement (DBI::dbExecute on a scratch store) while pulses run
#   sink_poke     an output-handler call (pending_event_count) while pulses run
#   hold_poke     a hold expansion (loop_expand) inside P5
#   early_publication  loop_publish() called inside the pulse loop: its sink,
#                 store and hold activity classified with the window open
#   no_unwind_close    the window's unwinding close removed: the escaping
#                 P5 refusal (witness_capacity) leaves the window open and
#                 the exception diagnostic or the rollback is misclassified
#   caught_error  an error raised and caught inside the pulse loop: the
#                 window stays open until the loop ends, the run is unchanged
#   cleanup (from the positive rows): success (crossover_3x40), stop
#                 (reconciliation_stop) close at the loop's end; the escaping
#                 refusal (witness_capacity) closes on unwinding
# Terminal faults (CW-5): after the first, a middle and the final completed
# ledger_events append of the fold (bound 1), and the registered batch_fault
# (the first, bound 8): rolled back (no ledger event left, the run's tables
# differ, the fault's own message recorded); the control fault_before_append
# (the first batch tick, no append before it; bounds 1 and 8) must classify
# as a fault without an append, never as a rollback witness.
local({
  argv <- commandArgs(TRUE)
  a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("bc", list(here = here, lib = a("lib"), positive = a("positive"), scratch = a("scratch"), out = a("out")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
d <- Sys.getenv("LEDGR_INTERNAL_DEBUG", "0")
dir.create(bc$scratch, recursive = TRUE, showWarnings = FALSE)
pos_dir <- function(arm) file.path(bc$positive, sprintf("%s_d%s", arm, d))
pos_rows <- function(arm) {
  f <- list.files(pos_dir(arm), pattern = "^points_.*[.]csv$", full.names = TRUE)
  utils::read.csv(f[[1L]], stringsAsFactors = FALSE, na.strings = c("NA"))
}
pos_tables <- function(arm, id) readRDS(file.path(pos_dir(arm), "gate", paste0(id, "_lean.rds")))
run <- function(tag, workloads, args) {
  out <- file.path(bc$scratch, tag)
  log <- file.path(bc$scratch, paste0(tag, ".log"))
  st <- suppressWarnings(system2(rscript, c(file.path(bc$here, "i6_bound.R"), paste0("--lib=", bc$lib), paste0("--out=", out),
    paste0("--workloads=", paste(workloads, collapse = ",")), paste0("--tag=", tag), args), stdout = log, stderr = log))
  f <- file.path(out, sprintf("points_%s_debug%s.csv", tag, d))
  rows <- if (file.exists(f)) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = c("NA")) else NULL
  list(status = st, rows = rows, tables = function(id) readRDS(file.path(out, "gate", paste0(id, "_lean.rds"))))
}
# Two candidate runs in two processes differ only by environment: the
# session temp directory in a database path and the walk-forward
# wall-clock (the frozen acceptances' ENV_DB_PATH and ENV_WALL_CLOCK items,
# oracle_accept_build.R); both are normalized on both sides, nothing else.
env_tmp_re <- "Rtmp[A-Za-z0-9]+(/|\\\\+)(loop_parity|oracle_candidate)(/|\\\\+)"
normalize <- function(t) lapply(t, function(p) lapply(p, function(x) {
  if (!is.data.frame(x)) return(x)
  for (col in names(x)) if (is.character(x[[col]])) x[[col]] <- gsub(env_tmp_re, "<SESSION_TMP>/", x[[col]], perl = TRUE)
  if ("selected_at_utc" %in% names(x)) x$selected_at_utc[grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$", x$selected_at_utc)] <- "<WALL_CLOCK>"
  x
}))
same_tables <- function(a, b) identical(normalize(a), normalize(b))
events_left <- function(t) sum(vapply(t, function(p) if (is.data.frame(p$ledger_events)) nrow(p$ledger_events) else 0L, 0L))
messages <- function(t) unlist(lapply(t, function(p) unlist(lapply(p, function(x) if (is.data.frame(x)) unlist(x[intersect(names(x), c("message", "error_msg", "detail_json"))])))))
results <- list()
note <- function(control, workload, bound, expect, seen, ok, detail = "") {
  results[[length(results) + 1L]] <<- data.frame(debug = as.integer(d), control = control, workload = workload, bound = bound,
    expect = expect, seen = seen, verdict = if (isTRUE(ok)) "CAUGHT" else "MISSED", detail = detail, stringsAsFactors = FALSE)
}
has <- function(x, pattern) !is.na(x) && grepl(pattern, x)

# (c) controls: own predicate fails, tables identical, reach counted.
for (ctl in c("expand_whole", "expand_extra")) {
  r <- run(paste0(ctl, "_d", d), c("crossover_3x40", "tight_cash"), c("--bound=1", paste0("--control=", ctl)))
  for (i in seq_len(NROW(r$rows))) {
    x <- r$rows[i, ]
    same <- same_tables(r$tables(x$workload), pos_tables("batch1", x$workload))
    note(ctl, x$workload, 1L, "range predicate (an expansion spans more than one pulse at bound one), tables identical",
         sprintf("max range %s, reach %s, tables %s", x$max_range_pulses, x$control_reach, if (same) "identical" else "DIFFER"),
         x$control_reach > 0L && x$max_range_pulses > 1L && has(x$problems, "an expansion spans") && same, x$problems)
  }
}
r <- run(paste0("nonfill_block_unsplit_d", d), "s4_dividend_mixed", c("--bound=1", "--mutate=nonfill_block_unsplit"))
for (i in seq_len(NROW(r$rows))) {
  x <- r$rows[i, ]
  same <- same_tables(r$tables(x$workload), pos_tables("batch1", x$workload))
  note("nonfill_block_unsplit", x$workload, 1L, "append-size predicate (an append or delivery past the bound), tables identical",
       sprintf("max append %s, max durable event delivery %s, reach %s, tables %s", x$max_append_rows, x$max_event_delivery_durable,
               x$control_reach, if (same) "identical" else "DIFFER"),
       x$control_reach > 0L && has(x$problems, "past the bound") && same, x$problems)
}
# (d) detector controls at the registered bound 8.
three <- c("crossover_3x40", "reconciliation_stop", "tight_cash")
for (ctl in c("store_poke", "sink_poke", "hold_poke")) {
  r <- run(paste0(ctl, "_d", d), three, c("--bound=8", paste0("--control=", ctl)))
  for (i in seq_len(NROW(r$rows))) {
    x <- r$rows[i, ]
    same <- same_tables(r$tables(x$workload), pos_tables("bound8", x$workload))
    fired <- switch(ctl, store_poke = has(x$store_window, "rapi_execute"), sink_poke = has(x$sink_window, "pending_event_count"),
                    hold_poke = isTRUE(x$holds_in_window > 0L))
    note(ctl, x$workload, 8L, sprintf("%s detector fires while pulses run, tables identical", sub("_poke", "", ctl)),
         sprintf("store [%s] sink [%s] holds in window %s, reach %s, tables %s", x$store_window, x$sink_window, x$holds_in_window,
                 x$control_reach, if (same) "identical" else "DIFFER"), x$control_reach > 0L && fired && same, x$problems)
  }
}
r <- run(paste0("finalizer_poke_d", d), "crossover_3x40", c("--bound=8", "--control=finalizer_poke"))
x <- r$rows[1L, ]
note("finalizer_poke", "crossover_3x40", 8L, "a duckdb finalizer run while pulses run is recorded apart, not as store access",
     sprintf("finalizers in window %s, store [%s], reach %s, verdict %s", x$finalizers_in_window, x$store_window, x$control_reach, x$verdict),
     x$control_reach > 0L && isTRUE(x$finalizers_in_window > 0L) && !has(x$store_window, "rapi") && identical(x$verdict, "OK"), x$problems)
r <- run(paste0("inert_fill_price_ulp_d", d), "crossover_3x40", "--mutate=fill_price_ulp")
x <- r$rows[1L, ]
same <- same_tables(r$tables("crossover_3x40"), pos_tables("normal", "crossover_3x40"))
note("inert_fill_price_ulp", "crossover_3x40", 65536L, "a product change in the normal-bound arm changes its tables (the retired inert mode's control)",
     sprintf("reach %s, tables %s", x$control_reach, if (same) "IDENTICAL" else "differ"), x$control_reach > 0L && !same, x$problems)
r <- run(paste0("early_publication_d", d), "crossover_3x40", c("--bound=8", "--control=early_publication"))
x <- r$rows[1L, ]
note("early_publication", "crossover_3x40", 8L, "publication inside the window: sink, store and hold activity classified in the window",
     sprintf("sink [%s] store [%s] holds in window %s, reach %s", x$sink_window, x$store_window, x$holds_in_window, x$control_reach),
     x$control_reach > 0L && has(x$sink_window, "write_fill_events|write_run_diagnostics|flush") && has(x$store_window, "ledgr_store_append") &&
       isTRUE(x$holds_in_window > 0L), x$problems)
r <- run(paste0("no_unwind_close_d", d), "witness_capacity", "--control=no_unwind_close")
x <- r$rows[1L, ]
note("no_unwind_close", "witness_capacity", 65536L, "without the unwinding close the escaping refusal leaves the window open",
     sprintf("opens %s, closed %s/%s, sink [%s], store [%s]", x$opens, x$closes_mark, x$closes_unwind, x$sink_window, x$store_window),
     has(x$problems, "pulse window") || has(x$problems, "while pulses ran"), x$problems)
r <- run(paste0("caught_error_d", d), "crossover_3x40", "--control=caught_error")
x <- r$rows[1L, ]
same <- same_tables(r$tables("crossover_3x40"), pos_tables("normal", "crossover_3x40"))
note("caught_error", "crossover_3x40", 65536L, "a caught error does not close the window; no detector fires; tables identical",
     sprintf("opens %s, closed %s/%s, reach %s, tables %s", x$opens, x$closes_mark, x$closes_unwind, x$control_reach, if (same) "identical" else "DIFFER"),
     x$control_reach > 0L && identical(x$verdict, "OK") && x$opens == 1L && x$closes_mark == 1L && x$closes_unwind == 0L && same, x$problems)
# Cleanup on success, stop and an escaping error (the positive rows).
b1 <- pos_rows("batch1")
for (w in list(c("crossover_3x40", "success", "1", "0"), c("reconciliation_stop", "stop", "1", "0"), c("witness_capacity", "escaping_error", "0", "1"))) {
  x <- b1[b1$workload == w[[1L]], ]
  note(paste0("cleanup_", w[[2L]]), w[[1L]], 1L, sprintf("window closed %s normally, %s on unwinding; no detector fired", w[[3L]], w[[4L]]),
       sprintf("opens %s, closed %s/%s, verdict %s", x$opens, x$closes_mark, x$closes_unwind, x$verdict),
       nrow(x) == 1L && x$opens == 1L && x$closes_mark == as.integer(w[[3L]]) && x$closes_unwind == as.integer(w[[4L]]) && identical(x$verdict, "OK"))
}
# Terminal faults.
b8 <- pos_rows("bound8")
fault_case <- function(label, id, bound, k, kind) {
  r <- run(sprintf("fault_%s_b%d_%s_d%s", label, bound, id, d), id, c(paste0("--bound=", bound), paste0("--fault=", kind), paste0("--fault-k=", k)))
  x <- r$rows[1L, ]
  t <- r$tables(id)
  differ <- !same_tables(t, pos_tables(if (bound == 1L) "batch1" else "bound8", id))
  left <- events_left(t)
  msg <- any(grepl("i6 witness: terminal fault", messages(t), fixed = TRUE))
  fired <- !is.na(x$fault_appends)
  rollback <- differ && left == 0L && fired && x$fault_appends >= 1L
  without <- differ && fired && x$fault_appends == 0L
  if (identical(kind, "before_append")) {
    note(paste0("fault_", label), id, bound, "fault with no completed events append before it: classified fault_without_append, not rollback",
         sprintf("fired after %s appends, events left %d, tables %s, message %s", x$fault_appends, left, if (differ) "differ" else "IDENTICAL", msg),
         without && !rollback && msg, x$faults_fired)
  } else {
    note(paste0("fault_", label), id, bound, sprintf("rolled back after the completed events append %d", k),
         sprintf("fired after %s appends, events left %d, tables %s, message %s", x$fault_appends, left, if (differ) "differ" else "IDENTICAL", msg),
         rollback && x$fault_appends == k && msg, x$faults_fired)
  }
}
for (id in three) {
  n1 <- b1$events_appends[b1$workload == id]
  ks <- unique(c(first = 1L, middle = as.integer(ceiling(n1 / 2)), final = as.integer(n1)))
  labels <- c("first", "middle", "final")[seq_along(ks)]
  if (n1 >= 1L) for (j in seq_along(ks)) fault_case(labels[[j]], id, 1L, ks[[j]], labels[[j]])
  fault_case("before_append", id, 1L, 0L, "before_append")
  if (b8$events_appends[b8$workload == id] >= 1L) fault_case("batch_fault", id, 8L, 1L, "first")
  fault_case("before_append", id, 8L, 0L, "before_append")
}
out <- do.call(rbind, results)
utils::write.csv(out, bc$out, row.names = FALSE)
print(out[, c("control", "workload", "bound", "seen", "verdict")], right = FALSE, row.names = FALSE)
cat(sprintf("%d controls, %d CAUGHT\n", nrow(out), sum(out$verdict == "CAUGHT")))
if (any(out$verdict != "CAUGHT")) quit(save = "no", status = 1L)
cat("BOUND CONTROLS PASS\n")
