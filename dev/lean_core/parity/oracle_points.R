# The observation points (a) and (b) of the seam seed v3, Section 4.4
# (inst/design/rfc/rfc_lean_core_test_seams_v0_2_3_seed_v3.md; LDG-3285 Q1,
# Q2, CW-1 and CW-2), installed test-side on the installed switched package
# by the candidate runner (oracle_candidate.R sources this file after the
# workload definitions). They replace the retired harness hooks
# lean_entry$capacity (hooks$capacity) and lean_entry$committed
# (hooks$committed) for LDG-3292 O1. Nothing here is a production branch:
# each point is a transformation of the installed package's own plain fold
# body, built by the fold probe of tests/testthat/helper-fold-probe.R
# (sourced, not edited).
#
# (a) CW-1, the capture's event capacity and the fold's fill-event limit: for
#     a workload with a declared limit k (o1_capacity below), two exact
#     replacements lower both to k: the envelope statement
#     `capacity <- as.integer(max_events)` (S2 envelope scope) and
#     `facts_state$hmax <- facts_state$entry + as.integer(max_events)` in
#     ledgr_facts_run_state (top-level-function probe). Lowering both keeps the
#     retaining handler's entry-row offset. output_handler$init_buffers() is
#     not touched. Marks after each replaced statement record the effective
#     values; every fold entry must show capacity k and hmax - entry k, and
#     the workload must itself declare k (its `lean$lean_entry$capacity <- k`
#     assignment, recorded through an active binding).
# (b) CW-2, the committed-prefix reads: two S2 marks, after
#     `pulse_notes$sizing_skipped <- character()` in p2_decide (just before
#     the strategy call) and after the complete `recon <- c(...)` assignment
#     in p5_commit (just before ledgr_fold_reconciliation_check). Their
#     callback reads the active fold's pre_events, retains, facts_state, fl,
#     ids, run_id and n_committed from the envelope frame, synchronously, with
#     the deleted in-envelope reader's rules (dev/lean_core/loop.R before
#     2dd1cc4a, lines 365-376): count = NROW(pre_events) + retains *
#     facts_state$nrows + n_committed; events() materialized in scratch memory
#     through ledgr_output_handler(ledgr_output_sink_memory()),
#     ledgr_facts_rows, ledgr_facts_emit and ledgr_facts_emit_ca. The rows are
#     exactly lw_prefix_reads' (loop_workloads.R): a strategy read gives the
#     context's ts_utc and the count (for a memory read: nrow(events()) and the
#     digest of the event table); a reconciliation read gives "reconciliation",
#     count() and an empty digest. Only those rows are frozen (the probe's
#     callback results). The runner's lw_prefix_reads below replaces
#     loop_workloads.R's for the observed workloads; the workload files are
#     not edited.
#     Pre-commit leg visibility (Cut 28 amendment_ws49d (6), LDG-3292 O8): a
#     third mark, b_handler, after `output_handler$init_buffers(max_events)`
#     in the envelope wraps the handler's leg and event methods
#     (write_fill_events, append_event_rows, record_accounting_fact,
#     append_compiled_spot_batch) with a call counter; each strategy and
#     reconciliation read also records the output handler's FILL events (a
#     retaining handler), its pending event count and that counter. Every
#     read must take that observation and see 0: no fill row or leg reaches
#     the handler before the terminal transfer (row column
#     handler_legs_max). The immutable-recorder half of the D3 row is
#     retired (amendment_ws49d (6)).
#
# Points (c) and (d) (batch bound, pulse window) are not implemented here.
#
# Per observed workload the runner records, in <out>/points_debug<d>.csv:
# seat entries, strategy and reconciliation reads, the declared and the
# effective limits, the workload's branch predicate (loop_reach) on the
# candidate's own tables, and a verdict; any failed point check fails the
# runner's exit status (the outputs are still written).
#
# --points-control=<name> (oracle_points_controls.R only; never in a positive
# run): k_mismatch (point (a) uses 3, not witness_capacity's declared 2),
# no_capacity_point (the (a) replacements are not installed), reader_count_off
# (the reader's count is one too high), recon_refusal (a test-only refusal
# right after `n_committed <<- nf` on pulse 2, before the reconciliation read).

o1_control <- arg("points-control", "")
if (!o1_control %in% c("", "k_mismatch", "no_capacity_point", "reader_count_off", "recon_refusal")) {
  stop("unknown --points-control: ", o1_control, call. = FALSE)
}
repo_root <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
sys.source(file.path(repo_root, "tests/testthat/helper-fold-probe.R"), envir = globalenv())

# (a): the 19 workloads that declare a lower fill-event limit, with that limit
# as the workload files state it (loop_workloads.R witness_capacity;
# loop_workloads_slice4.R s4_life_capacity, s4_wrap_cases; loop_workloads_slice5.R
# s5_compiled_capacity_*).
o1_capacity <- c(
  witness_capacity = 2L,
  s4_life_capacity_p1 = 2L, s4_life_capacity_p1_ok = 3L, s4_life_capacity_p5 = 2L, s4_life_capacity_p5_ok = 3L,
  s4_life_capacity_p1_run = 2L, s4_life_capacity_p1_ok_run = 3L, s4_life_capacity_p5_run = 2L,
  s4_life_capacity_p5_ok_run = 3L,
  s4_wrap_life_p1 = 2L, s4_wrap_life_p1_eq = 3L, s4_wrap_life_p5 = 2L, s4_wrap_life_p5_eq = 3L,
  s4_wrap_life_p1_run = 2L, s4_wrap_life_p1_eq_run = 3L, s4_wrap_life_p5_run = 2L, s4_wrap_life_p5_eq_run = 3L,
  s5_compiled_capacity_at = 9L, s5_compiled_capacity_over = 8L)
# (b): the 29 workloads that read the committed prefix (lw_prefix_reads).
o1_prefix <- c("witness_prefix_reads", "witness_prefix_reads_sweep", "witness_state_refusal",
  "s4_prefix_opening_sweep", "s4_prefix_opening_run", "s4_prefix_dividend_sweep", "s4_prefix_dividend_bought",
  "s4_prefix_dividend_run", "s4_prefix_dividend_stop", "s4_capacity_prefix", "s4_capacity_after_fill",
  "s4_capacity_fill", "s4_prefix_dispose_sweep", "s4_prefix_terminal_sweep", "s4_prefix_dispose_stop",
  "s4_life_capacity_p1", "s4_life_capacity_p1_ok", "s4_life_capacity_p5", "s4_life_capacity_p5_ok",
  "s4_wrap_plan_p1", "s4_wrap_plan_p1_eq", "s4_wrap_plan_p5", "s4_wrap_plan_p5_eq",
  "s4_wrap_life_p1", "s4_wrap_life_p1_eq", "s4_wrap_life_p5", "s4_wrap_life_p5_eq",
  "s5_compiled_capacity_at", "s5_compiled_capacity_over")
o1_observed <- union(names(o1_capacity), o1_prefix)
# The production bindings the probes replace, to check each restore.
o1_original <- list(ledgr_fold_envelope = get("ledgr_fold_envelope", envir = ns),
                    ledgr_facts_run_state = get("ledgr_facts_run_state", envir = ns))
# The deleted reader built its scratch handler with the factory bound when the
# harness loaded (lean_pin_output_handler), not through the namespace at read
# time, so a workload's patch of the factory (a0_observe_memory registers
# every memory handler by run_id) never saw it. The same here: the factory as
# installed, captured once.
o1_output_handler <- get("ledgr_output_handler", envir = ns)
o1_output_sink_memory <- get("ledgr_output_sink_memory", envir = ns)
o1_facts_rows <- get("ledgr_facts_rows", envir = ns)
o1_facts_emit <- get("ledgr_facts_emit", envir = ns)
o1_facts_emit_ca <- get("ledgr_facts_emit_ca", envir = ns)
o1_restored <- function() {
  all(vapply(names(o1_original), function(b) identical(get(b, envir = ns), o1_original[[b]]), logical(1L)))
}

# The runner's state for the active observed workload.
o1 <- new.env(parent = emptyenv())
o1$active <- NULL      # list(id, rec, frec) while an observed workload runs
o1$reading <- NULL     # list(memory) while lw_prefix_reads runs
o1$calls <- 0L         # lw_prefix_reads calls in the active workload
o1$declared <- list()  # values the workload assigned to lean$lean_entry$capacity
o1$leg_calls <- 0L    # leg and event method calls of the active fold's output handler (b_handler)

# The workloads' harness view: lean$lean_entry$capacity is an active binding
# that records each declaration; lw_lean_installed() is TRUE only while an
# observed workload's probe seat is the installed fold seat.
o1_entry <- new.env(parent = emptyenv())
makeActiveBinding("capacity", function(v) {
  if (missing(v)) return(o1$capacity_value)
  o1$declared[[length(o1$declared) + 1L]] <- v
  o1$capacity_value <- v
}, o1_entry)
lean$lean_entry <- o1_entry
lean$lean_fold_envelope <- NULL

# The deleted reader's two reads, from the mark's live frame (p2_decide's or
# p5_commit's evaluation frame, whose parent is the envelope frame).
o1_read <- function(kind, frame) {
  r <- o1$reading
  if (is.null(r)) return(NULL)
  env <- parent.env(frame)
  if (!exists("p2_decide", envir = env, inherits = FALSE) || !exists("pre_events", envir = env, inherits = FALSE)) {
    stop("o1 point (b): the mark's parent frame is not the fold envelope", call. = FALSE)
  }
  g <- function(n) get(n, envir = env, inherits = FALSE)
  pre_events <- g("pre_events"); retains <- g("retains"); facts_state <- g("facts_state")
  n_committed <- g("n_committed")
  count <- NROW(pre_events) + retains * facts_state$nrows + n_committed
  if (identical(o1_control, "reader_count_off")) count <- count + 1L
  if (identical(kind, "reconciliation")) {
    return(data.frame(ts_utc = "reconciliation", events = count, digest = "", stringsAsFactors = FALSE))
  }
  ts <- unclass(get("ctx", envir = frame, inherits = FALSE))$ts_utc
  if (!isTRUE(r$memory)) return(data.frame(ts_utc = ts, events = count, digest = "", stringsAsFactors = FALSE))
  fl <- g("fl"); ids <- g("ids"); run_id <- g("run_id")
  h <- o1_output_handler(o1_output_sink_memory(run_id))
  h$init_buffers(max(1L, NROW(pre_events) + facts_state$nrows + n_committed))
  h$append_event_rows(pre_events)
  ca <- o1_facts_rows(facts_state)
  all <- max(1L, facts_state$nrows + n_committed)
  cur <- o1_facts_emit(h, fl, ids, seq_len(n_committed), ca, 1L, all, function() NULL)
  o1_facts_emit_ca(h, ca, cur, .Machine$integer.max, all, function() NULL)
  events <- h$events()
  data.frame(ts_utc = ts, events = nrow(events), digest = digest::digest(as.data.frame(events)), stringsAsFactors = FALSE)
}

# Pre-commit leg visibility (Cut 28 amendment_ws49d (6)): the fill events
# and legs the fold's own output handler holds at a point (b) mark (its FILL
# events, for a retaining handler, and its pending events). Publication is
# after the loop, so this is zero at every mark.
# A fill block the handler stages (write_fill_events) is closure-local until
# its flush, so the handler's leg and event methods are also observed: at
# the envelope's `output_handler$init_buffers(max_events)` (mark b_handler)
# a forwarding wrapper of each counts its calls (o1$leg_calls); a call
# before a later point (b) mark is a leg made visible before the terminal
# transfer.
o1_leg_methods <- c("write_fill_events", "append_event_rows", "record_accounting_fact", "append_compiled_spot_batch")
o1_wrap_handler <- function(frame) {
  e <- frame
  while (!exists("output_handler", envir = e, inherits = FALSE)) e <- parent.env(e)
  h <- get("output_handler", envir = e, inherits = FALSE)
  o1$leg_calls <- 0L
  for (nm in intersect(o1_leg_methods, names(h))) if (is.function(h[[nm]])) local({
    f <- h[[nm]]
    h[[nm]] <<- function(...) { o1$leg_calls <- o1$leg_calls + 1L; f(...) }
  })
  assign("output_handler", h, envir = e)
  TRUE
}
o1_handler_legs <- function(frame) {
  # the envelope's argument: in its frame (debug on), or in the seat's frame
  # above the hashed body frame (debug off)
  h <- get("output_handler", envir = parent.env(frame), inherits = TRUE)
  fills <- if (is.function(h$events)) sum(h$events()$event_type == "FILL") else 0L
  as.integer(fills + h$pending_event_count() + o1$leg_calls)
}

o1_recon_stmt <- quote(recon <- c(
  ledgr_availability_marked_gross(pos, close),
  cash - sum(fill_cash),
  gross_sq,
  if (has_risk) ledgr_availability_marked_gross(tq, close) else gross_sq,
  cash,
  expected))

# The runner's committed-prefix observer (replaces loop_workloads.R's for the
# observed workloads): runs the workload with reading on and returns its
# tables with the frozen reads of that window as prefix_reads.
lw_prefix_reads <- function(memory, workload = NULL) {
  a <- o1$active
  if (is.null(a) || !a$id %in% o1_prefix) stop("o1: lw_prefix_reads called outside a prefix-observed workload", call. = FALSE)
  if (!is.null(o1$reading)) stop("o1: nested lw_prefix_reads", call. = FALSE)
  o1$calls <- o1$calls + 1L
  from <- length(a$rec$events)
  o1$reading <- list(memory = memory)
  on.exit(o1$reading <- NULL)
  tables <- if (is.function(workload)) workload() else if (memory) loop_witnesses$witness_sweep() else loop_constructed$sell_buy_same_pulse()
  o1$reading <- NULL
  evs <- a$rec$events[seq_len(length(a$rec$events) - from) + from]
  evs <- Filter(function(ev) ev$phase == "mark" && ev$site %in% c("b_strategy", "b_reconciliation"), evs)
  rows <- lapply(evs, function(ev) ev$callbacks$read)
  if (any(vapply(rows, is.null, logical(1L)))) stop("o1: a read inside the observed window returned no row", call. = FALSE)
  path <- if (memory) "sweep" else "run"
  tables[[path]]$prefix_reads <- do.call(rbind, rows)
  tables
}

# Runs one observed workload under its points; returns list(tables, row).
o1_run_observed <- function(id, run, extra_replace = list()) {
  k <- if (id %in% names(o1_capacity)) o1_capacity[[id]] else NULL
  if (identical(o1_control, "k_mismatch") && identical(id, "witness_capacity")) k <- 3L
  install_a <- !is.null(k) && !identical(o1_control, "no_capacity_point")
  prefix <- id %in% o1_prefix
  replace <- extra_replace
  if (identical(o1_control, "recon_refusal") && prefix) {
    replace <- c(replace, list(list(id = "control_refusal", where = "p5_commit", old = quote(n_committed <<- nf),
      new = list(quote(n_committed <<- nf), quote(if (i == 2L) rlang::abort("o1 control: refused between commitment and reconciliation",
        class = "o1_control_refusal"))))))
  }
  mark <- list()
  if (prefix) {
    mark <- c(mark, list(
      list(id = "b_strategy", where = "p2_decide", after = quote(pulse_notes$sizing_skipped <- character()),
           callbacks = list(read = function(frame) o1_read("strategy", frame), legs = function(frame) o1_handler_legs(frame))),
      list(id = "b_reconciliation", where = "p5_commit", after = o1_recon_stmt,
           callbacks = list(read = function(frame) o1_read("reconciliation", frame), legs = function(frame) o1_handler_legs(frame))),
      list(id = "b_handler", where = "<envelope>", after = quote(output_handler$init_buffers(max_events)),
           callbacks = list(wrap = function(frame) o1_wrap_handler(frame)))))
  }
  if (install_a) {
    new_cap <- bquote(capacity <- as.integer(.(k)))
    replace <- c(replace, list(list(id = "a_capacity", where = "<envelope>", old = quote(capacity <- as.integer(max_events)),
                                    new = new_cap)))
    mark <- c(mark, list(list(id = "a_capacity_value", where = "<envelope>", after = new_cap,
                              observe = c("capacity", "max_events"))))
  }
  rec <- ledgr_test_fold_probe(replace = replace, mark = mark, .env = environment())
  frec <- NULL
  if (install_a) {
    new_hmax <- bquote(facts_state$hmax <- facts_state$entry + as.integer(.(k)))
    frec <- ledgr_test_fn_probe("ledgr_facts_run_state",
      replace = list(list(id = "a_hmax", old = quote(facts_state$hmax <- facts_state$entry + as.integer(max_events)),
                          new = new_hmax)),
      mark = list(list(id = "a_hmax_value", after = new_hmax, callbacks = list(room = function(frame) {
        fs <- get("facts_state", envir = frame, inherits = FALSE)
        c(entry = fs$entry, hmax = fs$hmax)
      }))), .env = environment())
  }
  o1$active <- list(id = id, rec = rec, frec = frec)
  o1$calls <- 0L
  o1$declared <- list()
  o1$capacity_value <- NULL
  lean$lean_fold_envelope <- get("ledgr_fold_envelope", envir = ns)
  on.exit({ lean$lean_fold_envelope <- NULL; o1$active <- NULL; o1$reading <- NULL; o1$capacity_value <- NULL }, add = TRUE)
  # A workload's own lw_rebind() restore relocks the seat's binding; the
  # probe's restore (at this frame's exit) needs it unlocked.
  tables <- tryCatch(run(), finally = for (b in c("ledgr_fold_envelope", "ledgr_facts_run_state")) {
    if (bindingIsLocked(b, ns)) unlockBinding(b, ns)
  })
  problems <- character()
  n_site <- function(r, site, phase) sum(vapply(r$events, function(ev) identical(ev$site, site) && identical(ev$phase, phase), logical(1L)))
  if (rec$entries == 0L) problems <- c(problems, "the probed seat was never entered")
  n_strategy <- if (prefix) n_site(rec, "b_strategy", "mark") else NA_integer_
  n_recon <- if (prefix) n_site(rec, "b_reconciliation", "mark") else NA_integer_
  if (prefix && o1$calls != 1L) problems <- c(problems, sprintf("lw_prefix_reads called %d times", o1$calls))
  if (!prefix && o1$calls != 0L) problems <- c(problems, "lw_prefix_reads called by a workload outside the prefix set")
  declared <- unlist(Filter(Negate(is.null), o1$declared))
  if (is.null(k)) {
    if (length(declared)) problems <- c(problems, "a capacity declared by a workload outside the capacity set")
  } else {
    if (!length(declared) || any(declared != k)) problems <- c(problems, sprintf("declared capacity %s, point (a) uses %d",
                                                                         paste(declared, collapse = "/"), k))
    caps <- vapply(Filter(function(ev) ev$site == "a_capacity_value", rec$events), function(ev) ev$observed$capacity, integer(1L))
    if (length(caps) != rec$entries || any(caps != k)) problems <- c(problems, "an effective envelope capacity differs from k")
    if (n_site(rec, "a_capacity", "reach") != rec$entries) problems <- c(problems, "the envelope replacement did not run at every seat entry")
    rooms <- lapply(Filter(function(ev) ev$site == "a_hmax_value", frec$events), function(ev) ev$callbacks$room)
    if (length(rooms) != rec$entries || any(vapply(rooms, function(r) r[["hmax"]] - r[["entry"]] != k, logical(1L)))) {
      problems <- c(problems, "the capture's room (hmax - entry) differs from k at a seat entry")
    }
  }
  # Pre-commit leg visibility (amendment_ws49d (6)): at every point (b) read
  # the fold's own output handler holds no fill event or leg yet.
  legs_seen <- if (prefix) unlist(lapply(Filter(function(ev) ev$phase == "mark" && ev$site %in% c("b_strategy", "b_reconciliation"),
    rec$events), function(ev) ev$callbacks$legs)) else integer()
  # one observation at every point (b) mark (none on a workload refused
  # before its first strategy call, s4_capacity_prefix and s4_wrap_plan_p1)
  if (prefix && length(legs_seen) != n_strategy + n_recon) problems <- c(problems, "a point (b) mark took no pre-commit leg observation")
  if (length(legs_seen) && any(legs_seen > 0L)) problems <- c(problems,
    sprintf("fill events or legs are visible in the output handler before the terminal transfer (up to %d)", max(legs_seen)))
  branch <- if (is.null(loop_reach[[id]])) NA else tryCatch(isTRUE(loop_reach[[id]](tables)), error = function(e) FALSE)
  if (identical(branch, FALSE)) problems <- c(problems, "the workload's branch predicate (loop_reach) fails on the candidate's tables")
  row <- data.frame(workload = id, debug = isTRUE(get(".ledgr_debug", envir = ns)), entries = rec$entries,
    capacity_k = if (is.null(k)) NA_integer_ else k, declared = paste(declared, collapse = "/"),
    strategy_reads = n_strategy, reconciliation_reads = n_recon,
    handler_legs_max = if (length(legs_seen)) max(legs_seen) else NA_integer_, branch = branch,
    verdict = if (length(problems)) "FAIL" else "OK", problems = paste(problems, collapse = "; "), stringsAsFactors = FALSE)
  list(tables = tables, row = row)
}
