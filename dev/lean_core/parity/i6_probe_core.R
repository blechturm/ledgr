# LDG-3292 item 6: the seam seed's observation points (c) and (d)
# (inst/design/rfc/rfc_lean_core_test_seams_v0_2_3_seed_v3.md, Section 4.4;
# LDG-3285 CW-3, CW-4, CW-5), test-side on the installed switched package.
# Sourced by the parent runner (i6_bound.R, through i6_points.R) and in each
# participating sweep worker (i6_worker_eval below). Needs
# tests/testthat/helper-fold-probe.R (sourced, not edited) and `ns`.
#
# (c) the batch bound (replaces hooks$batch_rows()):
#     - `bound <- 65536L` in loop_publish is replaced by the proof's bound
#       (1 for batch one, 8 for the registered terminal faults) and a mark
#       after the effective statement records `bound`; the normal-bound arm
#       makes no replacement and must observe 65536;
#     - a mark after `p <- seq.int(a, b)`, the first statement of
#       loop_expand, records every actual expansion (a, b), discarded extra
#       expansions included;
#     - a mark after `lay <- loop_layout()` records each pulse's row count
#       (the oversized-pulse population: rows above the bound);
#     - runner-side: every completed nonempty ledgr_store_append inside the
#       fold (table, rows, phase) and every output-handler delivery (method,
#       delivered size: write_fill_events i, append_event_rows,
#       write_run_diagnostics, write_run_diagnostic_implicit and
#       write_run_evidence rows), durable and memory sinks apart.
# (d) the "while pulses run" window (replaces live$in_pulses):
#     - the first statement of run_loop is replaced by: open the window,
#       on.exit(close the window if still open: the escaping-error path,
#       when the original run_loop invocation unwinds), the statement;
#     - a mark after the complete `for (i in seq_len(n_pulse))` statement
#       closes it on normal execution (before the terminal transfer);
#     - a mark after `hc <- which(hold)` in loop_expand's can_encode branch
#       records each hold expansion and whether the window was open;
#     - runner-side detectors, as the retired lean_watch_backend and
#       lean_watch_handler: every duckdb rapi_* bridge and ledgr_store_append
#       (store), and every output-handler method but run_transaction (sink),
#       recorded when called with the window open.
# Nothing here is a production branch; the probe is built after any product
# mutation (ledgr_test_mutate) and installed for the calling frame only.

ip <- new.env(parent = emptyenv())
ip_reset <- function() {
  ip$fold <- 0L              # fold entries (ledgr_execute_fold) in this workload
  ip$depth <- 0L
  ip$phase <- "none"         # none / pre (in the fold, before run_loop) / pulses / post
  ip$opens <- 0L; ip$closes_mark <- 0L; ip$closes_unwind <- 0L
  ip$store_window <- character()   # store calls while pulses run
  ip$finalizer_window <- character()   # duckdb finalizers that ran while pulses ran (not store access)
  ip$sink_window <- character()    # output-handler calls while pulses run
  ip$appends <- list()             # completed nonempty store appends inside a fold
  ip$append_errors <- list()       # store appends refused (table, class, message), in order
  ip$deliveries <- list()          # output-handler deliveries after the pulses
  ip$rapi_calls <- 0L; ip$append_calls <- 0L; ip$handler_calls <- 0L   # detector reach
  ip$fault_log <- list()
  ip$fault_fired <- integer()      # folds in which the terminal fault fired
  ip$fault_reach <- 0L             # a registered fault's reach marks
}
ip_reset()
ip$fault <- NULL     # list(kind = "after_events_append" | "before_append", k, label)
ip$bound <- NULL     # the (c) replacement; NULL: the normal bound, observed
ip$registered <- ""  # a registered fault (ip_registered)
ip$control <- ""     # a (d) control: early_publication, no_unwind_close, store_poke, sink_poke, hold_poke

ip_window_open <- function() {
  ip$phase <- "pulses"; ip$opens <- ip$opens + 1L
  invisible(NULL)
}
ip_window_unwind <- function() {
  if (identical(ip$phase, "pulses")) { ip$phase <- "post"; ip$closes_unwind <- ip$closes_unwind + 1L }
  invisible(NULL)
}
ip_window_mark <- function(frame) {
  if (identical(ip$phase, "pulses")) { ip$phase <- "post"; ip$closes_mark <- ip$closes_mark + 1L }
  "closed"
}
ip_events_appends <- function() {
  sum(vapply(ip$appends, function(a) a$fold == ip$fold && identical(a$table, "ledger_events"), logical(1L)))
}
# The terminal fault (CW-5), at the transfer's batch ticks and before the
# diagnostics drain: after the k-th completed events append of the fold, or
# (the control) at the first tick, whatever was appended.
ip_fault_check <- function(site) {
  f <- ip$fault
  if (is.null(f) || ip$fold %in% ip$fault_fired) return(invisible(NULL))
  n_ev <- ip_events_appends()
  fire <- if (identical(f$kind, "before_append")) identical(site, "tick") else n_ev >= f$k
  if (!fire) return(invisible(NULL))
  ip$fault_fired <- c(ip$fault_fired, ip$fold)
  ip$fault_log[[length(ip$fault_log) + 1L]] <- list(fold = ip$fold, site = site, events_appends = n_ev)
  rlang::abort(sprintf("i6 witness: terminal fault (%s) after %d completed ledger_events appends", f$label, n_ev),
               class = "i6_terminal_fault")
}
ip_store_poke <- function() {
  if (is.null(ip$scratch)) stop("i6: no scratch store prepared", call. = FALSE)
  DBI::dbExecute(ip$scratch, "INSERT INTO probe VALUES (1)")
  invisible(NULL)
}

ip_finalizer_setup <- function() ip$fin_obj <- duckdb::duckdb()
ip_finalize_now <- function() {
  if (is.null(ip$fin_obj)) return(invisible(NULL))
  ip$fin_obj <- NULL
  invisible(gc())
}

ip_rebind <- function(home, name, value) {
  locked <- bindingIsLocked(name, home)
  if (locked) unlockBinding(name, home)
  assign(name, value, envir = home)
  if (locked) lockBinding(name, home)
}

# Runner-side detectors, installed once per process (parent or worker).
ip_install_detectors <- function() {
  if (isTRUE(ip$installed)) return(invisible(NULL))
  duckdb_ns <- asNamespace("duckdb")
  for (name in grep("^rapi_", ls(duckdb_ns), value = TRUE)) local({
    f <- get(name, envir = duckdb_ns)
    label <- paste0("duckdb:::", name)
    ip_rebind(duckdb_ns, name, function(...) {
      ip$rapi_calls <- ip$rapi_calls + 1L
      if (identical(ip$phase, "pulses")) {
        # duckdb registers rapi_disconnect and rapi_shutdown as R finalizers
        # (reg.finalizer in dbConnect and duckdb()); R runs a finalizer by
        # evaluating it in the global environment when a collection happens,
        # so an object abandoned earlier can be finalized while pulses run.
        # Such a call is recorded apart (no statement on any store), every
        # other bridge call while pulses run is store access.
        if (identical(parent.frame(), globalenv())) ip$finalizer_window <- c(ip$finalizer_window, label)
        else ip$store_window <- c(ip$store_window, label)
      }
      f(...)
    })
  })
  local({
    f <- get("ledgr_store_append", envir = ns)
    ip_rebind(ns, "ledgr_store_append", function(con, name, value) {
      ip$append_calls <- ip$append_calls + 1L
      if (identical(ip$phase, "pulses")) ip$store_window <- c(ip$store_window, "ledgr::ledgr_store_append")
      # A refused append is recorded (table, class, message) as it is
      # raised, before any later cleanup condition can replace it.
      out <- withCallingHandlers(f(con, name, value), error = function(e) {
        ip$append_errors[[length(ip$append_errors) + 1L]] <- list(table = as.character(name), class = class(e)[[1L]], message = conditionMessage(e))
      })
      if (ip$depth > 0L && !identical(ip$phase, "pulses") && NROW(value) > 0L) {
        ip$appends[[length(ip$appends) + 1L]] <- list(fold = ip$fold, phase = ip$phase, table = as.character(name), rows = NROW(value))
      }
      out
    })
  })
  local({
    inner <- get("ledgr_execute_fold", envir = ns)
    delivery <- c("write_fill_events", "append_event_rows", "write_run_diagnostics", "write_run_diagnostic_implicit", "write_run_evidence")
    size_of <- function(nm, a) switch(nm, write_fill_events = length(a$i), write_run_evidence = NROW(if (!is.null(a$diagnostics)) a$diagnostics else a[[2L]]),
                                      NROW(a[[1L]]))
    ip_rebind(ns, "ledgr_execute_fold", function(execution, output_handler) {
      ip$depth <- ip$depth + 1L
      ip$fold <- ip$fold + 1L
      fold <- ip$fold
      prev <- ip$phase
      ip$phase <- "pre"
      on.exit({ ip$depth <- ip$depth - 1L; ip$phase <- if (ip$depth > 0L) prev else "none" })
      h <- output_handler
      sink <- if (is.function(h$set_schedule_counts)) "durable" else "memory"
      for (nm in setdiff(names(h)[vapply(h, is.function, logical(1L))], "run_transaction")) local({
        f <- h[[nm]]; m <- nm
        h[[m]] <<- function(...) {
          ip$handler_calls <- ip$handler_calls + 1L
          if (identical(ip$phase, "pulses")) ip$sink_window <- c(ip$sink_window, m)
          out <- f(...)
          if (m %in% delivery && identical(ip$phase, "post")) {
            ip$deliveries[[length(ip$deliveries) + 1L]] <- list(fold = fold, sink = sink, method = m, size = size_of(m, list(...)))
          }
          out
        }
      })
      inner(execution, h)
    })
  })
  ip$installed <- TRUE
  invisible(NULL)
}

# The envelope anchors read from the installed plain body (so they match it
# exactly): run_loop's first statement and its complete pulse loop.
ip_anchor <- function(closure, k) {
  b <- body(get("ledgr_fold_envelope_plain", envir = ns))
  j <- ledgr_test_probe_scope_index(b, closure)
  fb <- b[[j]][[3L]][[3L]]
  ledgr_test_probe_strip(fb[[k + 1L]])
}

# The (c)/(d) part of one fold probe: list(replace, mark, wrap).
ip_spec_cd <- function(bound = ip$bound, control = ip$control, fault = ip$fault, registered = ip$registered) {
  first <- ip_anchor("run_loop", 1L)
  pulse_loop <- ip_anchor("run_loop", 2L)
  if (!identical(pulse_loop[[1L]], as.name("for"))) stop("i6: run_loop's second statement is not the pulse loop", call. = FALSE)
  open <- bquote(.(ip_window_open)())
  unwind <- bquote(on.exit(.(ip_window_unwind)(), add = TRUE))
  replace <- list(list(id = "d_window", where = "run_loop", old = first,
    new = if (identical(control, "no_unwind_close")) list(open, first) else list(open, unwind, first)))
  bound_stmt <- quote(bound <- 65536L)
  if (!is.null(bound)) {
    new_bound <- bquote(bound <- .(as.integer(bound)))
    replace <- c(replace, list(list(id = "c_bound", where = "loop_publish", old = bound_stmt, new = new_bound)))
    bound_stmt <- new_bound
  }
  mark <- list(
    list(id = "c_bound_value", where = "loop_publish", after = bound_stmt, observe = "bound"),
    list(id = "c_expand", where = "loop_expand", after = quote(p <- seq.int(a, b)), observe = c("a", "b")),
    list(id = "c_layout", where = "loop_publish", after = quote(lay <- loop_layout()),
         callbacks = list(rows = function(frame) as.integer(get("lay", envir = frame, inherits = FALSE)$rows))),
    list(id = "d_close", where = "run_loop", after = pulse_loop, callbacks = list(closed = ip_window_mark)),
    list(id = "d_hold", where = "loop_expand", after = quote(hc <- which(hold)),
         callbacks = list(hold = function(frame) list(n = length(get("hc", envir = frame, inherits = FALSE)), window = identical(ip$phase, "pulses")))))
  # The (d) detectors' positive controls (each a call while pulses run) and
  # the reached early-publication control.
  last_exec <- quote(last_executed <<- max(last_executed, fill$exec_ts, na.rm = TRUE))
  poke <- switch(control,
    store_poke = bquote(if (nf == n_fill) .(ip_store_poke)()),
    sink_poke = quote(if (nf == n_fill) output_handler$pending_event_count()),
    # an abandoned duckdb driver finalized while pulses run: recorded as a
    # finalizer, not as store access (the classification's positive control)
    # (the driver is made before the workload, ip_finalizer_setup(), and
    # released and collected here)
    finalizer_poke = bquote(if (nf == n_fill) .(ip_finalize_now)()),
    NULL)
  if (!is.null(poke)) replace <- c(replace, list(list(id = paste0("ctl_", control), where = "p4_apply", old = last_exec, new = list(last_exec, poke))))
  if (identical(control, "hold_poke")) {
    rc <- quote(hd_has_recon[[i]] <<- TRUE)
    replace <- c(replace, list(list(id = "ctl_hold_poke", where = "p5_commit", old = rc,
      new = list(rc, quote(if (i == 1L) loop_expand(1L, 1L, loop_layout(), state0$positions))))))
  }
  if (identical(control, "early_publication")) {
    # In p5_commit, so the pulse loop statement (the close mark's anchor) is unchanged.
    rc <- quote(hd_has_recon[[i]] <<- TRUE)
    replace <- c(replace, list(list(id = "ctl_early_publication", where = "p5_commit", old = rc, new = list(rc, quote(if (i == 1L) loop_publish())))))
  }
  if (identical(control, "caught_error")) {
    # An error raised and caught inside the pulse loop: the window stays open.
    rc <- quote(hd_has_recon[[i]] <<- TRUE)
    replace <- c(replace, list(list(id = "ctl_caught_error", where = "p5_commit", old = rc,
      new = list(rc, quote(tryCatch(stop("i6 witness: an error caught inside the pulse loop"), error = function(e) NULL))))))
  }
  if (identical(control, "expand_whole")) {
    replace <- c(replace, list(list(id = "ctl_expand_whole", where = "loop_publish",
      old = quote(b <- max(a, findInterval(cs[[a]] - lay$rows[[a]] + bound, cs, checkSorted = FALSE, checkNA = FALSE))),
      new = quote(b <- lay$np))))
  }
  if (identical(control, "expand_extra")) {
    replace <- c(replace, list(list(id = "ctl_expand_extra", where = "loop_publish", old = quote(lay <- loop_layout()),
      new = list(quote(lay <- loop_layout()), quote(whole_run_temporary <- loop_expand(1L, lay$np, lay, state0$positions))))))
  }
  if (!is.null(fault)) {
    replace <- c(replace, list(
      list(id = "fault_tick", where = "loop_publish", old = quote(tick <- function() {}), new = bquote(tick <- function() .(ip_fault_check)("tick"))),
      list(id = "fault_drain", where = "loop_publish", old = quote(diagnostics <- writer$drain()),
           new = list(bquote(.(ip_fault_check)("drain")), quote(diagnostics <- writer$drain())))))
  }
  if (nzchar(registered)) replace <- c(replace, ip_registered(registered))
  list(replace = replace, mark = mark,
       wrap = list(loop_publish = list(observe = "n_pulse"), run_loop = list()))
}

# The registered faults of loop_parity.R that LDG-3285 retargets to these
# detectors (CW-3, CW-4, CW-5; routed to item 6 in evidence/ldg3292/o6/
# faults.csv), each its own edit at its registered site, the lean names
# mapped to the package's (name map: lean_p4_apply -> p4_apply, lean_loop_expand
# -> loop_expand, lean_loop_layout -> loop_layout, lean_loop_publish ->
# loop_publish, the publish tick). As in loop_parity.R's store_variant(), a
# store fault's scratch store (and, for store_bind and its negative control,
# its prepared statement) is made in the envelope before the pulses, with no
# reach mark there; the reach mark (ip_fault_reached) sits inside the branch
# that runs the fault, as loop_edits.R placed its marker. Registered
# expectations: ip_registered_expect.
ip_fault_reached <- function() { ip$fault_reach <- ip$fault_reach + 1L; invisible(NULL) }
ip_events_appended <- function() any(vapply(ip$appends, function(a) identical(a$table, "ledger_events"), logical(1L)))
ip_registered <- function(name) {
  last_exec <- quote(last_executed <<- max(last_executed, fill$exec_ts, na.rm = TRUE))
  reached <- bquote(.(ip_fault_reached)())
  setup <- function(bind) list(id = "reg_setup", where = "<envelope>", old = quote(n_committed <- 0L), new = c(list(quote(n_committed <- 0L),
    quote(scratch <- DBI::dbConnect(duckdb::duckdb())), quote(DBI::dbExecute(scratch, "CREATE TABLE probe (value INTEGER)"))),
    if (bind) list(quote(stmt <- DBI::dbSendStatement(scratch, "INSERT INTO probe VALUES (?)")))))
  in_p4 <- function(call, dead = NULL) {
    body <- c(list(as.name("{"), reached), if (!is.null(dead)) list(call("if", FALSE, dead)), list(call))
    list(id = "reg_fault", where = "p4_apply", old = last_exec, new = list(last_exec, call("if", quote(nf == n_fill), as.call(body))))
  }
  switch(name,
    store_execute = list(setup(FALSE), in_p4(quote(DBI::dbExecute(scratch, "INSERT INTO probe VALUES (1)")))),
    store_bind = list(setup(TRUE), in_p4(quote(DBI::dbBind(stmt, list(7L))))),
    store_query = list(setup(FALSE), in_p4(quote(DBI::dbGetQuery(scratch, "INSERT INTO probe VALUES (2) RETURNING value")))),
    store_append = list(setup(FALSE), in_p4(quote(ledgr_store_append(scratch, "probe", data.frame(value = 1L))))),
    control_wrong_store_path = list(setup(TRUE), in_p4(quote(DBI::dbExecute(scratch, "INSERT INTO probe VALUES (3)")), dead = quote(DBI::dbBind(stmt, list(7L))))),
    write_in_loop = list(in_p4(quote(output_handler$write_fill_events(fill = fill, i = seq_len(n_fill),
      instrument_id = ids[fill$pos], event_seq = event_seq - n_fill, use_transaction = FALSE)))),
    hold_in_loop = list(list(id = "reg_fault", where = "p5_commit", old = quote(hd_has_recon[[i]] <<- TRUE),
      new = list(quote(hd_has_recon[[i]] <<- TRUE), bquote(if (i == 1L) { .(reached); loop_expand(1L, 1L, loop_layout(), state0$positions) })))),
    batch_fault = list(list(id = "reg_fault", where = "loop_publish", old = quote(tick <- function() {}),
      new = bquote(tick <- function() { .(reached); if (.(ip_events_appended)()) stop("lean witness: batch fault") }))),
    fault_before_append = list(list(id = "reg_fault", where = "loop_publish", old = quote(tick <- function() {}),
      new = bquote(tick <- function() { .(reached); stop("lean witness: early batch fault") }))),
    expand_whole = list(list(id = "reg_fault", where = "loop_publish",
      old = quote(b <- max(a, findInterval(cs[[a]] - lay$rows[[a]] + bound, cs, checkSorted = FALSE, checkNA = FALSE))),
      new = list(reached, quote(b <- lay$np)))),
    expand_extra = list(list(id = "reg_fault", where = "loop_publish", old = quote(lay <- loop_layout()),
      new = list(quote(lay <- loop_layout()), reached, quote(whole_run_temporary <- loop_expand(1L, lay$np, lay, state0$positions))))),
    stop("i6: unknown registered fault ", name, call. = FALSE))
}
# Expected signal, path pattern (the detector record must match it), error
# pattern (every new condition must match; NULL: none may appear) and table
# pattern ("^$": no table may differ; NULL: not required), as loop_parity.R
# registered each variant.
ip_registered_expect <- list(
  store_execute = list(expect = "store", path = "rapi_execute", tables = "^$"),
  store_bind = list(expect = "store", path = "rapi_bind", tables = "^$"),
  store_query = list(expect = "store", path = "rapi_execute", tables = "^$"),
  store_append = list(expect = "store", path = "ledgr::ledgr_store_append", tables = "^$"),
  control_wrong_store_path = list(expect = "store", path = "rapi_bind", tables = "^$", negative = TRUE),
  write_in_loop = list(expect = "sink", path = "write_fill_events", error = "event_seq values must be integral and strictly increasing"),
  hold_in_loop = list(expect = "hold", tables = "^$"),
  batch_fault = list(expect = "rollback", error = "lean witness: batch fault"),
  fault_before_append = list(expect = "fault_without_append", error = "lean witness: early batch fault"),
  expand_whole = list(expect = "unbounded", tables = "^$"),
  expand_extra = list(expect = "unbounded", tables = "^$"))

# What (c) and (d) saw in one workload (or one worker task), from the probe
# record and the detector state; `bound` is the effective bound expected.
ip_summary <- function(rec, bound) {
  evs <- rec$events
  site <- function(s, phase = "mark") Filter(function(ev) identical(ev$site, s) && identical(ev$phase, phase), evs)
  bounds <- vapply(site("c_bound_value"), function(ev) as.integer(ev$observed$bound), integer(1L))
  pubs <- site("loop_publish", "enter")
  pub_pulses <- vapply(pubs, function(ev) as.integer(ev$observed$n_pulse), integer(1L))
  ex <- site("c_expand")
  widths <- vapply(ex, function(ev) as.integer(ev$observed$b - ev$observed$a + 1L), integer(1L))
  lay_rows <- unlist(lapply(site("c_layout"), function(ev) ev$callbacks$rows))
  holds <- lapply(site("d_hold"), function(ev) ev$callbacks$hold)
  ap <- ip$appends
  ap_rows <- vapply(ap, function(a) a$rows, integer(1L))
  ap_post <- vapply(ap, function(a) identical(a$phase, "post"), logical(1L))
  dl <- ip$deliveries
  dl_size <- vapply(dl, function(d) as.integer(d$size), integer(1L))
  dl_sink <- vapply(dl, function(d) d$sink, character(1L))
  dl_events <- vapply(dl, function(d) d$method %in% c("write_fill_events", "append_event_rows"), logical(1L))
  mx <- function(x) if (length(x)) max(x) else 0L
  list(entries = rec$entries, run_loops = sum(vapply(evs, function(ev) identical(ev$site, "d_window") && identical(ev$phase, "reach"), logical(1L))),
       publishes = length(pubs), publishes_with_pulses = sum(pub_pulses > 0L),
       bounds = bounds, bound_ok = length(bounds) == sum(pub_pulses > 0L) && all(bounds == bound),
       expansions = length(ex), max_range_pulses = mx(widths),
       oversized_pulses = sum(lay_rows > bound),
       appends_post = sum(ap_post), max_append_rows = mx(ap_rows[ap_post]), appends_pre = sum(!ap_post),
       append_tables = paste(sort(unique(vapply(ap[ap_post], function(a) a$table, ""))), collapse = ";"),
       events_appends = sum(vapply(ap, function(a) identical(a$table, "ledger_events"), logical(1L))),
       deliveries_durable = sum(dl_sink == "durable"), deliveries_memory = sum(dl_sink == "memory"),
       max_event_delivery_durable = mx(dl_size[dl_events & dl_sink == "durable"]),
       max_event_delivery_memory = mx(dl_size[dl_events & dl_sink == "memory"]),
       max_diag_delivery_durable = mx(dl_size[!dl_events & dl_sink == "durable"]),
       max_diag_delivery_memory = mx(dl_size[!dl_events & dl_sink == "memory"]),
       holds = length(holds), holds_in_window = sum(vapply(holds, function(h) isTRUE(h$window), logical(1L))),
       hold_rows = sum(vapply(holds, function(h) as.integer(h$n), integer(1L))),
       opens = ip$opens, closes_mark = ip$closes_mark, closes_unwind = ip$closes_unwind, window_left_open = identical(ip$phase, "pulses"),
       store_window = paste(unique(ip$store_window), collapse = ";"), finalizers_in_window = length(ip$finalizer_window), sink_window = paste(unique(ip$sink_window), collapse = ";"),
       rapi_calls = ip$rapi_calls, append_calls = ip$append_calls, handler_calls = ip$handler_calls, fault_reach = ip$fault_reach,
       first_append_error = if (length(ip$append_errors)) {
         e <- ip$append_errors[[1L]]
         iconv(gsub("[\r\n]+", " ", sprintf("%s: %s: %s", e$table, e$class, e$message)), from = "UTF-8", to = "ASCII", sub = "?")
       } else "")
}

# Worker side: one sweep candidate task evaluated under (c) and (d), the
# probe installed in this worker for this call only. Returns the result and
# the worker's record (origin, debug, pid, the summary).
i6_worker_eval <- function(task, bound, registered = "") {
  ns <- asNamespace("ledgr")
  assign("ns", ns, envir = globalenv())
  ip_install_detectors()
  ip_reset()
  ip$bound <- bound; ip$control <- ""; ip$fault <- NULL; ip$registered <- registered
  spec <- ip_spec_cd(bound = bound, control = "", fault = NULL, registered = registered)
  rec <- ledgr_test_fold_probe(wrap = spec$wrap, replace = spec$replace, mark = spec$mark, .env = environment())
  result <- get("ledgr_sweep_worker_eval_candidate_task", envir = ns)(task)
  s <- ip_summary(rec, if (is.null(bound)) 65536L else as.integer(bound))
  list(result = result, record = c(list(path = normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"),
    debug = isTRUE(get(".ledgr_debug", envir = ns)), pid = Sys.getpid()), s))
}
