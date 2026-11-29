# LDG-3292 item 6: the four observation points of the seam seed v3 Section
# 4.4 in one fold probe per workload, test-side on the installed switched
# package, for the batch-one and normal-bound runner (i6_bound.R, which
# sources this file after the workload definitions).
#
# (a) and (b) are oracle_points.R's (CW-1, CW-2), copied here because one
# workload takes one fold probe and those points must share it with (c) and
# (d) (i6_probe_core.R): (a) lowers the envelope's `capacity <-
# as.integer(max_events)` and ledgr_facts_run_state's hmax to the workload's
# declared limit k; (b) marks after `pulse_notes$sizing_skipped <-
# character()` (p2_decide) and after the complete `recon <- c(...)`
# (p5_commit) and reads the committed prefix there with the deleted
# in-envelope reader's rules. The workload sets, the reader and the checks
# are oracle_points.R's; only the probe now also carries (c) and (d).
#
# Sweep workers (s5_workers_*, s5_walk_forward_workers): the runner replaces
# ledgr_sweep_eval_candidate_tasks_parallel, as oracle_workers.R does, with a
# wrapper whose submit evaluates each task in its worker under
# i6_worker_eval() (i6_probe_core.R and the helper sourced there), so (c) and
# (d) are installed, observed and restored inside each participating worker;
# the worker returns its origin, debug mode, process and summary beside the
# unchanged result.

repo_root <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
helper_file <- file.path(repo_root, "tests/testthat/helper-fold-probe.R")
core_file <- file.path(here, "i6_probe_core.R")
sys.source(helper_file, envir = globalenv())
sys.source(core_file, envir = globalenv())
ip_install_detectors()

i6_capacity <- c(
  witness_capacity = 2L,
  s4_life_capacity_p1 = 2L, s4_life_capacity_p1_ok = 3L, s4_life_capacity_p5 = 2L, s4_life_capacity_p5_ok = 3L,
  s4_life_capacity_p1_run = 2L, s4_life_capacity_p1_ok_run = 3L, s4_life_capacity_p5_run = 2L,
  s4_life_capacity_p5_ok_run = 3L,
  s4_wrap_life_p1 = 2L, s4_wrap_life_p1_eq = 3L, s4_wrap_life_p5 = 2L, s4_wrap_life_p5_eq = 3L,
  s4_wrap_life_p1_run = 2L, s4_wrap_life_p1_eq_run = 3L, s4_wrap_life_p5_run = 2L, s4_wrap_life_p5_eq_run = 3L,
  s5_compiled_capacity_at = 9L, s5_compiled_capacity_over = 8L)
i6_prefix <- c("witness_prefix_reads", "witness_prefix_reads_sweep", "witness_state_refusal",
  "s4_prefix_opening_sweep", "s4_prefix_opening_run", "s4_prefix_dividend_sweep", "s4_prefix_dividend_bought",
  "s4_prefix_dividend_run", "s4_prefix_dividend_stop", "s4_capacity_prefix", "s4_capacity_after_fill",
  "s4_capacity_fill", "s4_prefix_dispose_sweep", "s4_prefix_terminal_sweep", "s4_prefix_dispose_stop",
  "s4_life_capacity_p1", "s4_life_capacity_p1_ok", "s4_life_capacity_p5", "s4_life_capacity_p5_ok",
  "s4_wrap_plan_p1", "s4_wrap_plan_p1_eq", "s4_wrap_plan_p5", "s4_wrap_plan_p5_eq",
  "s4_wrap_life_p1", "s4_wrap_life_p1_eq", "s4_wrap_life_p5", "s4_wrap_life_p5_eq",
  "s5_compiled_capacity_at", "s5_compiled_capacity_over")
i6_ab <- union(names(i6_capacity), i6_prefix)
i6_original <- list(ledgr_fold_envelope = get("ledgr_fold_envelope", envir = ns),
                    ledgr_fold_envelope_plain = get("ledgr_fold_envelope_plain", envir = ns),
                    ledgr_fold_envelope_code = get("ledgr_fold_envelope_code", envir = ns),
                    ledgr_facts_run_state = get("ledgr_facts_run_state", envir = ns),
                    ledgr_facts_emit_ca = get("ledgr_facts_emit_ca", envir = ns))
i6_output_handler <- get("ledgr_output_handler", envir = ns)
i6_output_sink_memory <- get("ledgr_output_sink_memory", envir = ns)
i6_facts_rows <- get("ledgr_facts_rows", envir = ns)
i6_facts_emit <- get("ledgr_facts_emit", envir = ns)
i6_facts_emit_ca <- get("ledgr_facts_emit_ca", envir = ns)
i6_restored <- function() all(vapply(names(i6_original), function(b) identical(get(b, envir = ns), i6_original[[b]]), logical(1L)))

i6 <- new.env(parent = emptyenv())
i6$active <- NULL; i6$reading <- NULL; i6$calls <- 0L; i6$declared <- list()
i6_entry <- new.env(parent = emptyenv())
makeActiveBinding("capacity", function(v) {
  if (missing(v)) return(i6$capacity_value)
  i6$declared[[length(i6$declared) + 1L]] <- v
  i6$capacity_value <- v
}, i6_entry)
lean$lean_entry <- i6_entry
lean$lean_fold_envelope <- NULL

i6_read <- function(kind, frame) {
  r <- i6$reading
  if (is.null(r)) return(NULL)
  env <- parent.env(frame)
  if (!exists("p2_decide", envir = env, inherits = FALSE) || !exists("pre_events", envir = env, inherits = FALSE)) {
    stop("i6 point (b): the mark's parent frame is not the fold envelope", call. = FALSE)
  }
  g <- function(n) get(n, envir = env, inherits = FALSE)
  pre_events <- g("pre_events"); retains <- g("retains"); facts_state <- g("facts_state"); n_committed <- g("n_committed")
  count <- NROW(pre_events) + retains * facts_state$nrows + n_committed
  if (identical(kind, "reconciliation")) return(data.frame(ts_utc = "reconciliation", events = count, digest = "", stringsAsFactors = FALSE))
  ts <- unclass(get("ctx", envir = frame, inherits = FALSE))$ts_utc
  if (!isTRUE(r$memory)) return(data.frame(ts_utc = ts, events = count, digest = "", stringsAsFactors = FALSE))
  fl <- g("fl"); ids <- g("ids"); run_id <- g("run_id")
  h <- i6_output_handler(i6_output_sink_memory(run_id))
  h$init_buffers(max(1L, NROW(pre_events) + facts_state$nrows + n_committed))
  h$append_event_rows(pre_events)
  ca <- i6_facts_rows(facts_state)
  all <- max(1L, facts_state$nrows + n_committed)
  cur <- i6_facts_emit(h, fl, ids, seq_len(n_committed), ca, 1L, all, function() NULL)
  i6_facts_emit_ca(h, ca, cur, .Machine$integer.max, all, function() NULL)
  events <- h$events()
  data.frame(ts_utc = ts, events = nrow(events), digest = digest::digest(as.data.frame(events)), stringsAsFactors = FALSE)
}
i6_recon_stmt <- quote(recon <- c(
  ledgr_availability_marked_gross(pos, close),
  cash - sum(fill_cash),
  gross_sq,
  if (has_risk) ledgr_availability_marked_gross(tq, close) else gross_sq,
  cash,
  expected))

lw_prefix_reads <- function(memory, workload = NULL) {
  a <- i6$active
  if (is.null(a) || !a$id %in% i6_prefix) stop("i6: lw_prefix_reads called outside a prefix-observed workload", call. = FALSE)
  if (!is.null(i6$reading)) stop("i6: nested lw_prefix_reads", call. = FALSE)
  i6$calls <- i6$calls + 1L
  from <- length(a$rec$events)
  i6$reading <- list(memory = memory)
  on.exit(i6$reading <- NULL)
  tables <- if (is.function(workload)) workload() else if (memory) loop_witnesses$witness_sweep() else loop_constructed$sell_buy_same_pulse()
  i6$reading <- NULL
  evs <- a$rec$events[seq_len(length(a$rec$events) - from) + from]
  evs <- Filter(function(ev) ev$phase == "mark" && ev$site %in% c("b_strategy", "b_reconciliation"), evs)
  rows <- lapply(evs, function(ev) ev$callbacks$read)
  if (any(vapply(rows, is.null, logical(1L)))) stop("i6: a read inside the observed window returned no row", call. = FALSE)
  tables[[if (memory) "sweep" else "run"]]$prefix_reads <- do.call(rbind, rows)
  tables
}

# Sweep workers under (c) and (d).
i6w <- new.env(parent = emptyenv())
i6w_reset <- function() { i6w$calls <- 0L; i6w$submitted <- 0L; i6w$valued <- 0L; i6w$records <- list(); i6w$problems <- character() }
i6w_reset()
local({
  inner <- get("ledgr_sweep_eval_candidate_tasks_parallel", envir = ns)
  mirai_fn <- getExportedValue("mirai", "mirai")
  wrapper <- function(tasks, workers, submit = NULL, value = NULL, ...) {
    if (!is.null(submit) || !is.null(value)) stop("i6w: a caller passed its own submit or value", call. = FALSE)
    i6w$calls <- i6w$calls + 1L
    bound <- ip$bound
    registered <- ip$registered
    submit <- function(task) {
      i6w$submitted <- i6w$submitted + 1L
      mirai_fn({
        if (!exists("i6_worker_eval", envir = globalenv(), inherits = FALSE)) {
          sys.source(i6_helper, envir = globalenv()); sys.source(i6_core, envir = globalenv())
        }
        get("i6_worker_eval", envir = globalenv())(task, i6_bound, i6_registered)
      }, task = task, i6_helper = helper_file, i6_core = core_file, i6_bound = bound, i6_registered = registered)
    }
    value <- function(promise) {
      r <- promise[]
      i6w$valued <- i6w$valued + 1L
      if (inherits(r, "errorValue") || !is.list(r) || is.null(r$record)) {
        i6w$problems <- c(i6w$problems, paste("a valued task returned no worker record:", if (inherits(r, "errorValue")) as.character(r) else class(r)[[1L]]))
        return(r)
      }
      i6w$records[[length(i6w$records) + 1L]] <- r$record
      r$result
    }
    before <- i6w$valued
    out <- inner(tasks, workers, submit, value, ...)
    if (length(tasks) > 0L && i6w$valued == before) i6w$problems <- c(i6w$problems, "a parallel call valued no task")
    out
  }
  ip_rebind(ns, "ledgr_sweep_eval_candidate_tasks_parallel", wrapper)
})
i6w_summary <- function(bound) {
  if (i6w$calls == 0L) return(NULL)
  p <- i6w$problems
  r <- i6w$records
  g <- function(f, type) vapply(r, function(x) x[[f]], type)
  paths <- g("path", ""); dbg <- g("debug", logical(1L)); pids <- g("pid", integer(1L))
  if (length(r) != i6w$valued) p <- c(p, "valued tasks and worker records differ in number")
  if (any(paths != origin)) p <- c(p, "a worker's ledgr origin is not the parent's")
  if (any(dbg != debug)) p <- c(p, "a worker's debug mode is not the parent's")
  if (any(pids == Sys.getpid())) p <- c(p, "a task ran in the parent process")
  entries <- g("entries", integer(1L))
  if (any(entries < 1L)) p <- c(p, "a worker task entered no fold")
  if (!all(g("bound_ok", logical(1L)))) p <- c(p, sprintf("a worker's effective bound is not %d", bound))
  maxr <- max(c(0L, g("max_range_pulses", integer(1L))))
  if (bound == 1L && maxr > 1L) p <- c(p, "a worker expanded more than one pulse at bound one")
  maxd <- max(c(0L, g("max_event_delivery_memory", integer(1L)), g("max_diag_delivery_memory", integer(1L)),
                g("max_event_delivery_durable", integer(1L)), g("max_diag_delivery_durable", integer(1L)), g("max_append_rows", integer(1L))))
  if (maxd > bound) p <- c(p, "a worker delivered more rows than the bound")
  win <- paste(unique(c(g("store_window", ""), g("sink_window", ""))), collapse = ";")
  if (nzchar(gsub(";", "", win)) || sum(g("holds_in_window", integer(1L))) > 0L) p <- c(p, "a worker's store, sink or hold detector fired while pulses ran")
  if (any(g("window_left_open", logical(1L)))) p <- c(p, "a worker's pulse window was left open")
  sp <- function(f) paste(setdiff(unique(unlist(strsplit(g(f, ""), ";", fixed = TRUE))), ""), collapse = ";")
  list(problems = unique(p), text = sprintf("calls %d, tasks %d/%d, workers %d, entries %d, bounds %s, max range %d, max delivery %d",
    i6w$calls, i6w$valued, i6w$submitted, length(unique(pids)), sum(entries),
    paste(unique(unlist(lapply(r, `[[`, "bounds"))), collapse = "/"), maxr, maxd),
    store = sp("store_window"), sink = sp("sink_window"), holds = sum(g("holds_in_window", integer(1L))),
    reach = sum(g("fault_reach", integer(1L))), max_range = maxr, workers = length(unique(pids)))
}

# Runs one workload under one fold probe carrying (a)/(b) where the workload
# needs them and (c)/(d) always. opts: bound (NULL: normal), control, fault,
# mutate (ledgr_test_mutate arguments, applied before the probe).
i6_run <- function(id, run, opts = list()) {
  invisible(gc())   # earlier workloads' abandoned objects are finalized here, outside any pulse window
  ip_reset()
  ip$bound <- opts$bound; ip$control <- opts$control %||% ""; ip$fault <- opts$fault; ip$registered <- opts$registered %||% ""
  i6w_reset()
  mrec <- NULL
  mut_marks <- list()
  if (!is.null(opts$mutate)) {
    do.call(ledgr_test_mutate, c(opts$mutate, list(.env = environment())))
    # The mutation's reach, counted independently of its detector: a mark
    # after each replacement's last statement, in a probe of the mutated
    # function, or (an envelope mutation) in the fold probe built below from
    # the mutated plain body.
    last_of <- function(x) if (is.list(x) && !is.call(x)) x[[length(x)]] else x
    if (identical(opts$mutate$name, "ledgr_fold_envelope_plain")) {
      mut_marks <- lapply(seq_along(opts$mutate$replace), function(j)
        list(id = paste0("ctl_mut_reach", j), where = opts$mutate$replace[[j]]$where, after = last_of(opts$mutate$replace[[j]]$new)))
    } else {
      mrec <- ledgr_test_fn_probe(opts$mutate$name, mark = lapply(seq_along(opts$mutate$replace), function(j)
        list(id = paste0("mut_reach", j), after = last_of(opts$mutate$replace[[j]]$new))), .env = environment())
    }
  }
  k <- if (id %in% names(i6_capacity)) i6_capacity[[id]] else NULL
  prefix <- id %in% i6_prefix
  cd <- ip_spec_cd()
  replace <- cd$replace
  mark <- c(cd$mark, mut_marks)
  if (prefix) {
    mark <- c(mark, list(
      list(id = "b_strategy", where = "p2_decide", after = quote(pulse_notes$sizing_skipped <- character()),
           callbacks = list(read = function(frame) i6_read("strategy", frame))),
      list(id = "b_reconciliation", where = "p5_commit", after = i6_recon_stmt,
           callbacks = list(read = function(frame) i6_read("reconciliation", frame)))))
  }
  if (!is.null(k)) {
    new_cap <- bquote(capacity <- as.integer(.(k)))
    replace <- c(replace, list(list(id = "a_capacity", where = "<envelope>", old = quote(capacity <- as.integer(max_events)), new = new_cap)))
    mark <- c(mark, list(list(id = "a_capacity_value", where = "<envelope>", after = new_cap, observe = c("capacity", "max_events"))))
  }
  # The rejection record's growth and its used prefix at publication
  # (the growth witness): each doubling, and the record as the terminal
  # expansion reads it, read from the envelope frame.
  if (isTRUE(opts$growth)) {
    env_of <- function(frame) parent.env(frame)
    mark <- c(mark, list(
      list(id = "g_grow", where = "p4_apply", after = quote(rj <<- grow(rj, rcap)),
           callbacks = list(cap = function(frame) { e <- env_of(frame); c(rcap = e$rcap, nrj = e$nrj, length = length(e$rj$pulse)) })),
      list(id = "g_prefix", where = "loop_publish", after = quote(lay <- loop_layout()),
           callbacks = list(record = function(frame) {
             e <- env_of(frame)
             used <- seq_len(e$nrj)
             list(nrj = e$nrj, rcap = e$rcap, lengths = vapply(e$rj, length, integer(1L)),
                  prefix = lapply(e$rj, function(v) v[used]),
                  tail_unused = lapply(e$rj, function(v) v[seq.int(e$nrj + 1L, length.out = length(v) - e$nrj)]),
                  hd_nrej = e$hd_nrej, ids = e$ids, pulses_iso = e$pulses_iso)
           }))))
  }
  rec <- ledgr_test_fold_probe(wrap = cd$wrap, replace = replace, mark = mark, .env = environment())
  frec <- NULL
  if (!is.null(k)) {
    new_hmax <- bquote(facts_state$hmax <- facts_state$entry + as.integer(.(k)))
    frec <- ledgr_test_fn_probe("ledgr_facts_run_state",
      replace = list(list(id = "a_hmax", old = quote(facts_state$hmax <- facts_state$entry + as.integer(max_events)), new = new_hmax)),
      mark = list(list(id = "a_hmax_value", after = new_hmax, callbacks = list(room = function(frame) {
        fs <- get("facts_state", envir = frame, inherits = FALSE)
        c(entry = fs$entry, hmax = fs$hmax)
      }))), .env = environment())
  }
  i6$active <- list(id = id, rec = rec, frec = frec)
  i6$calls <- 0L; i6$declared <- list(); i6$capacity_value <- NULL
  # (a)/(b) workloads see the harness view (their lean branches declare k or
  # read the prefix); every other workload sees no harness, as the pin's arm.
  lean$lean_fold_envelope <- if (id %in% i6_ab) get("ledgr_fold_envelope", envir = ns) else NULL
  on.exit({ lean$lean_fold_envelope <- NULL; i6$active <- NULL; i6$reading <- NULL; i6$capacity_value <- NULL }, add = TRUE)
  if (identical(ip$control, "finalizer_poke")) ip_finalizer_setup()
  if (identical(ip$control, "store_poke")) {
    ip$scratch <- DBI::dbConnect(duckdb::duckdb())
    DBI::dbExecute(ip$scratch, "CREATE TABLE probe (value INTEGER)")
    on.exit({ DBI::dbDisconnect(ip$scratch, shutdown = TRUE); ip$scratch <- NULL }, add = TRUE)
  }
  tables <- tryCatch(run(), finally = for (b in names(i6_original)) if (bindingIsLocked(b, ns)) unlockBinding(b, ns))
  bound <- if (is.null(ip$bound)) 65536L else as.integer(ip$bound)
  s <- ip_summary(rec, bound)
  w <- i6w_summary(bound)
  problems <- character()
  n_site <- function(r, site, phase) sum(vapply(r$events, function(ev) identical(ev$site, site) && identical(ev$phase, phase), logical(1L)))
  # A sweep whose candidates all run in workers enters no fold in the parent;
  # its workers' records must then show the fold entries (i6w_summary).
  if (rec$entries == 0L && (is.null(w) || length(i6w$records) == 0L)) problems <- c(problems, "the probed seat was never entered")
  if (prefix && i6$calls != 1L) problems <- c(problems, sprintf("lw_prefix_reads called %d times", i6$calls))
  if (!prefix && i6$calls != 0L) problems <- c(problems, "lw_prefix_reads called by a workload outside the prefix set")
  declared <- unlist(Filter(Negate(is.null), i6$declared))
  if (is.null(k)) {
    if (length(declared)) problems <- c(problems, "a capacity declared by a workload outside the capacity set")
  } else {
    if (!length(declared) || any(declared != k)) problems <- c(problems, sprintf("declared capacity %s, point (a) uses %d", paste(declared, collapse = "/"), k))
    caps <- vapply(Filter(function(ev) ev$site == "a_capacity_value", rec$events), function(ev) ev$observed$capacity, integer(1L))
    if (length(caps) != rec$entries || any(caps != k)) problems <- c(problems, "an effective envelope capacity differs from k")
    rooms <- lapply(Filter(function(ev) ev$site == "a_hmax_value", frec$events), function(ev) ev$callbacks$room)
    if (length(rooms) != rec$entries || any(vapply(rooms, function(r) r[["hmax"]] - r[["entry"]] != k, logical(1L)))) {
      problems <- c(problems, "the capture's room (hmax - entry) differs from k at a seat entry")
    }
  }
  # (c): the effective bound at every publication with pulses; at bound one
  # every expansion spans one pulse; every completed store append after the
  # pulses and every delivery within the bound.
  if (!s$bound_ok) problems <- c(problems, sprintf("effective bound(s) %s, expected %d at %d publication(s)", paste(unique(s$bounds), collapse = "/"), bound, s$publishes_with_pulses))
  if (bound == 1L && s$max_range_pulses > 1L) problems <- c(problems, sprintf("an expansion spans %d pulses at bound one", s$max_range_pulses))
  if (s$max_append_rows > bound) problems <- c(problems, sprintf("a store append of %d rows past the bound %d", s$max_append_rows, bound))
  maxd <- max(s$max_event_delivery_durable, s$max_event_delivery_memory, s$max_diag_delivery_durable, s$max_diag_delivery_memory)
  if (maxd > bound) problems <- c(problems, sprintf("a handler delivery of %d rows past the bound %d", maxd, bound))
  if (s$appends_pre > 0L) problems <- c(problems, "a store append inside the fold before the pulses")
  # (d): nothing while pulses run; the window opened at every run_loop entry
  # and closed exactly once each (normally or on unwinding).
  if (nzchar(s$store_window)) problems <- c(problems, paste("store access while pulses ran:", s$store_window))
  if (nzchar(s$sink_window)) problems <- c(problems, paste("output-handler calls while pulses ran:", s$sink_window))
  if (s$holds_in_window > 0L) problems <- c(problems, sprintf("%d hold expansion(s) while pulses ran", s$holds_in_window))
  if (s$opens != s$run_loops || s$closes_mark + s$closes_unwind != s$opens || s$window_left_open) {
    problems <- c(problems, sprintf("pulse window: %d run_loop entries, %d opened, %d closed normally, %d on unwinding", s$run_loops, s$opens, s$closes_mark, s$closes_unwind))
  }
  if (!is.null(w)) problems <- c(problems, w$problems)
  branch <- if (is.null(loop_reach[[id]])) NA else tryCatch(isTRUE(loop_reach[[id]](tables)), error = function(e) FALSE)
  if (identical(branch, FALSE)) problems <- c(problems, "the workload's branch predicate (loop_reach) fails on the candidate's tables")
  row <- data.frame(workload = id, debug = debug, bound = bound, control = ip$control,
    fault = if (is.null(ip$fault)) "" else ip$fault$label, registered = ip$registered, fault_reach = s$fault_reach,
    first_append_error = s$first_append_error,
    worker_store = if (is.null(w)) "" else w$store, worker_sink = if (is.null(w)) "" else w$sink, worker_holds = if (is.null(w)) 0L else w$holds,
    worker_reach = if (is.null(w)) 0L else w$reach, worker_max_range = if (is.null(w)) 0L else w$max_range,
    entries = rec$entries, run_loops = s$run_loops,
    publishes = s$publishes, publishes_with_pulses = s$publishes_with_pulses, bounds = paste(unique(s$bounds), collapse = "/"),
    expansions = s$expansions, max_range_pulses = s$max_range_pulses, oversized_pulses = s$oversized_pulses,
    appends_post = s$appends_post, max_append_rows = s$max_append_rows, append_tables = s$append_tables, events_appends = s$events_appends,
    deliveries_durable = s$deliveries_durable, deliveries_memory = s$deliveries_memory,
    max_event_delivery_durable = s$max_event_delivery_durable, max_event_delivery_memory = s$max_event_delivery_memory,
    max_diag_delivery_durable = s$max_diag_delivery_durable, max_diag_delivery_memory = s$max_diag_delivery_memory,
    holds = s$holds, hold_rows = s$hold_rows, holds_in_window = s$holds_in_window,
    opens = s$opens, closes_mark = s$closes_mark, closes_unwind = s$closes_unwind,
    store_window = s$store_window, finalizers_in_window = s$finalizers_in_window, sink_window = s$sink_window,
    rapi_calls = s$rapi_calls, append_calls = s$append_calls, handler_calls = s$handler_calls,
    capacity_k = if (is.null(k)) NA_integer_ else k, declared = paste(declared, collapse = "/"),
    strategy_reads = if (prefix) n_site(rec, "b_strategy", "mark") else NA_integer_,
    reconciliation_reads = if (prefix) n_site(rec, "b_reconciliation", "mark") else NA_integer_,
    workers = if (is.null(w)) "" else w$text,
    faults_fired = paste(vapply(ip$fault_log, function(f) sprintf("fold %d at %s after %d", f$fold, f$site, f$events_appends), ""), collapse = "; "),
    fault_appends = if (length(ip$fault_log)) ip$fault_log[[1L]]$events_appends else NA_integer_,
    control_reach = sum(vapply(rec$events, function(ev) (identical(ev$phase, "reach") && grepl("^ctl_", ev$site)) ||
                                 (identical(ev$phase, "mark") && grepl("^ctl_mut_reach", ev$site)), logical(1L))) +
      if (is.null(mrec)) 0L else sum(vapply(mrec$events, function(ev) identical(ev$phase, "mark"), logical(1L))),
    branch = branch, verdict = if (length(problems)) "FAIL" else "OK", problems = paste(unique(problems), collapse = "; "),
    stringsAsFactors = FALSE)
  growth <- if (isTRUE(opts$growth)) list(
    grows = lapply(Filter(function(ev) ev$site == "g_grow" && ev$phase == "mark", rec$events), function(ev) c(ev$callbacks$cap, i = ev$i)),
    records = lapply(Filter(function(ev) ev$site == "g_prefix" && ev$phase == "mark", rec$events), function(ev) ev$callbacks$record))
  list(tables = tables, row = row, growth = growth)
}
