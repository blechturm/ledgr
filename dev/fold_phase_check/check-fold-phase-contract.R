# Fold phase ownership check (LTB-0279; lean fold core synthesis Q3: stage
# ownership and P2 isolation are binding). Rebuilt in Cut 28 on the lean
# stages (LDG-3291 rows R044 and R196; Cut 27 amendment_test_inventory (5)).
#
# The fold is one function, ledgr_fold_envelope_plain (R/fold-loop.R). Its
# stages are closures defined among the envelope body's top-level statements:
# p1_value, p2_decide, p3_plan, p4_apply, p5_commit and e_advance. For each
# stage the check derives, from the parsed source alone:
#   reads   the envelope-frame names the stage uses (not its own locals);
#   writes  the envelope-frame names it writes with `<<-`, and the
#           environment-valued envelope names it writes into (`live$x <- `)
#           or hands to a call (by reference).
# Both sets include what the stage does through the envelope helper closures
# it calls, transitively (holistic B H12: P1 through settle, P2-P4 through
# loop_add_decisions, P2 through loop_add_sizing and pulse_context), so a
# write moved into a helper stays visible. run_loop is the pulse loop and
# loop_publish (with the closures it calls) the terminal transfer.
#
# Findings are "<kind>:<scope>[:<detail>]", scope "ledgr_fold_envelope_plain/<closure>"
# or "ledgr_fold_envelope_plain" for the envelope's own statements. Kinds:
#   envelope_missing, stage_missing   the subject is absent (never vacuous)
#   data_frame_argument     a stage formal names a frame or the substrate
#   data_frame_slot         a write of a data frame into envelope state
#   second_mutable_aggregate a stage builds an environment or aliases one
#   ctx_references_carrier  a stage writes into the strategy context or hands
#                           it the fold's frame
#   slot_owner              a stage writes state outside its allowed writes
#   service_owner           a service is called outside its owning scope
#   substrate_reference     a stage reads the prepared substrate
#   duplicated_inline_stage_body  the loop or the envelope inlines stage work
#   environment_vector_write a stage writes a vector by reference
#   returned_data_frame     a stage returns a data frame
#   stage_call_count        run_loop calls a stage other than once
#   stage_call_order        run_loop calls the stages out of order
#   envelope_slot_owner     the loop, the transfer or the envelope after the
#                           stage definitions writes stage-owned state

ledgr_fold_phase_function_sources <- function(paths) {
  out <- list()
  for (path in paths) {
    expressions <- parse(path, keep.source = FALSE)
    for (expr in expressions) {
      if (!is.call(expr) || !identical(expr[[1L]], as.name("<-")) ||
          !is.symbol(expr[[2L]]) || !is.call(expr[[3L]]) ||
          !identical(expr[[3L]][[1L]], as.name("function"))) {
        next
      }
      out[[as.character(expr[[2L]])]] <- expr[[3L]]
    }
  }
  out
}

# The stages in loop order, and E.
ledgr_fold_phase_stages <- c("p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit", "e_advance")

# Allowed writes per stage: the envelope state each stage owns, including
# writes made through the helper closures it calls (B H12). Built from the
# Cut 28 envelope (R/fold-loop.R) and reviewed against its stage headers.
ledgr_fold_phase_allowed_writes <- list(
  p1_value = c("book", "cash", "ctx_pos", "eq", "event_seq", "facts_state", "hd_all_explicit",
    "last_fully_valued", "live", "marks_state", "n_done", "n_eq", "pos", "position_facts",
    "status", "stop_reason", "strategy_state"),
  p2_decide = c("dcap", "dr", "hd_all_explicit", "hd_intent", "hd_pre", "hd_sizing",
    "live", "marks_state", "nd", "nsz", "processed", "pulse_notes", "scap", "status", "stop_reason", "szr"),
  p3_plan = c("dcap", "dr", "hd_all_explicit", "hd_stop_detail", "live", "nd", "processed", "status",
    "stop_reason"),
  p4_apply = c("book", "cash", "dcap", "dr", "event_seq", "facts_state", "fcap", "fl", "hd_fill_start",
    "hd_nfill", "hd_nrej", "last_executed", "live", "nd", "nf", "nrj", "pos", "position_facts", "rcap", "rj"),
  p5_commit = c("facts_state", "hd_has_recon", "hd_recon", "live", "n_committed", "strategy_state"),
  e_advance = c("full_run", "processed")
)

# Service rules: a call pattern and the scopes that may make it. A stage's
# scope covers the helpers it calls; "run_loop" the pulse loop, "transfer"
# loop_publish and its helpers, "envelope" the envelope's own statements.
ledgr_fold_phase_service_rules <- list(
  valuation = list(pattern = "\\bledgr_marks_pulse\\s*\\(", owners = "p1_value"),
  corporate_action_posting = list(pattern = "\\bledgr_facts_(post|dispose)\\s*\\(|\\$check_quantity_effects\\s*\\(",
    owners = "p1_value"),
  equity_record = list(pattern = "\\beq\\$[A-Za-z_]+\\[\\[[^]]*\\]\\]\\s*<<-", owners = "p1_value"),
  decision_history = list(pattern = "\\bhistory_reader\\$(view|bars)\\s*\\(", owners = "p2_decide"),
  context_build = list(pattern = "\\bledgr_pulse_context_build\\s*\\(", owners = "p2_decide"),
  strategy_call = list(pattern = "\\bledgr_call_strategy_fn\\s*\\(|\\bstrategy_fn\\s*\\(", owners = "p2_decide"),
  risk_application = list(pattern = "\\bledgr_apply_risk_plan\\s*\\(", owners = "p2_decide"),
  execution_view = list(pattern = "\\bledgr_carrier_execution_view\\s*\\(|\\bexec_view\\s*\\(", owners = "p3_plan"),
  planner = list(pattern = "\\bledgr_plan_pulse\\s*\\(", owners = "p3_plan"),
  lot_kernel = list(pattern = "\\bledgr_lot_fill(_checked)?\\s*\\(|\\bledgr_lot_(simple|general)\\s*\\(", owners = "p4_apply"),
  position_facts = list(pattern = "\\bledgr_position_facts_apply\\s*\\(", owners = "p4_apply"),
  fill_record = list(pattern = "\\bfl\\$[A-Za-z_]+\\[[^]]*\\]\\s*<<-", owners = "p4_apply"),
  holder_of_record = list(pattern = "\\$bind_boundary\\s*\\(", owners = c("p4_apply", "run_loop")),
  capacity = list(pattern = "\\bledgr_event_buffer_capacity_exceeded\\b|\\bledgr_facts_capacity\\s*\\(", owners = "p5_commit"),
  commitment = list(pattern = "\\bn_committed\\s*<<-", owners = "p5_commit"),
  reconciliation = list(pattern = "\\bledgr_fold_reconciliation_check\\s*\\(", owners = "p5_commit"),
  state_update = list(pattern = "\\bledgr_strategy_state_(apply_values|defaults)\\s*\\(", owners = "p5_commit"),
  handler_publication = list(pattern = paste0("\\boutput_handler\\$(write_fill_events|record_accounting_fact|",
    "append_compiled_spot_batch|append_event_rows|flush_pulse_events|flush_pending|pending_event_count|",
    "write_run_diagnostics|write_run_diagnostic_implicit|write_run_evidence)\\s*\\(|\\bledgr_facts_emit(_ca)?\\s*\\("),
    owners = "transfer"),
  diagnostic_writer = list(pattern = "\\bledgr_fold_diagnostic_writer\\s*\\(|\\bwriter\\$(append_block|append_implicit|record_coverage|drain|release)\\s*\\(",
    owners = "transfer"),
  handler_lifecycle = list(pattern = "\\boutput_handler\\$(init_buffers|run_transaction|write_exception_diagnostic)\\s*\\(",
    owners = "envelope")
)

# Stage work the loop and the envelope must call, never inline.
ledgr_fold_phase_inline_sentinels <- c("ledgr_call_strategy_fn", "strategy_fn", "ledgr_pulse_context_build",
  "ledgr_apply_risk_plan", "ledgr_plan_pulse", "ledgr_lot_fill_checked", "ledgr_lot_fill",
  "ledgr_marks_pulse", "ledgr_fold_reconciliation_check")

# Closures that may build an environment: settle's settlement frame and the
# pulse context's lookup service, both rebuilt on every call.
ledgr_fold_phase_transient_env_owners <- c("settle", "pulse_context")
ledgr_fold_phase_forbidden_formals <- c("ctx", "bars", "feature_table", "features_wide", "history_frame",
  "history_substrate", "substrate")

# --- source analysis ----------------------------------------------------------

ledgr_fold_phase_is_def <- function(s) {
  is.call(s) && (identical(s[[1L]], as.name("<-")) || identical(s[[1L]], as.name("="))) &&
    is.symbol(s[[2L]]) && is.call(s[[3L]]) && identical(s[[3L]][[1L]], as.name("function"))
}

# The base symbol of an assignment target (x, x$a, x[i], x$a[[i]] ...).
ledgr_fold_phase_target <- function(lhs) {
  while (is.call(lhs)) lhs <- lhs[[2L]]
  if (is.symbol(lhs)) as.character(lhs) else NA_character_
}

ledgr_fold_phase_is_missing <- function(x, k) {
  v <- x[[k]]
  missing(v)
}

# Walks `e` and calls visit(x) on every call.
ledgr_fold_phase_walk <- function(e, visit) {
  if (!is.call(e)) return(invisible(NULL))
  visit(e)
  for (k in seq_along(e)) {
    if (k == 1L && is.symbol(e[[1L]])) next
    if (ledgr_fold_phase_is_missing(e, k) || is.null(e[[k]])) next
    ledgr_fold_phase_walk(e[[k]], visit)
  }
  invisible(NULL)
}

# Symbols used as values in `e` (not assignment targets, not call heads).
ledgr_fold_phase_uses <- function(e) {
  out <- character()
  walk <- function(x) {
    if (is.symbol(x)) {
      nm <- as.character(x)
      if (nzchar(nm)) out <<- c(out, nm)
      return(invisible(NULL))
    }
    if (!is.call(x)) return(invisible(NULL))
    head <- x[[1L]]
    if (is.symbol(head) && as.character(head) %in% c("<-", "<<-", "=")) {
      lhs <- x[[2L]]
      # The target itself is written; its index and field expressions are read.
      while (is.call(lhs)) {
        if (length(lhs) > 2L) for (k in 3:length(lhs)) if (!ledgr_fold_phase_is_missing(lhs, k)) walk(lhs[[k]])
        lhs <- lhs[[2L]]
      }
      walk(x[[3L]])
      return(invisible(NULL))
    }
    if (is.symbol(head) && as.character(head) %in% c("$", "@")) {
      walk(x[[2L]])
      return(invisible(NULL))
    }
    if (is.symbol(head) && identical(as.character(head), "function")) {
      walk(x[[3L]])
      return(invisible(NULL))
    }
    start <- if (is.symbol(head)) 2L else 1L
    if (length(x) >= start) for (k in start:length(x)) {
      if (!ledgr_fold_phase_is_missing(x, k) && !is.null(x[[k]])) walk(x[[k]])
    }
    invisible(NULL)
  }
  walk(e)
  unique(out)
}

# Names assigned with `<-` or `=` anywhere in `fn` (its locals), and its formals.
ledgr_fold_phase_locals <- function(fn) {
  out <- names(as.list(fn[[2L]]))
  ledgr_fold_phase_walk(fn[[3L]], function(x) {
    head <- x[[1L]]
    if (is.symbol(head) && as.character(head) %in% c("<-", "=") && is.symbol(x[[2L]])) {
      out <<- c(out, as.character(x[[2L]]))
    }
    if (is.symbol(head) && identical(as.character(head), "for") && is.symbol(x[[2L]])) {
      out <<- c(out, as.character(x[[2L]]))
    }
  })
  unique(out)
}

# The envelope's frame: its formals and every name its top-level statements assign.
ledgr_fold_phase_frame <- function(envelope) {
  st <- as.list(envelope[[3L]])[-1L]
  assigned <- unlist(lapply(st, function(s) {
    if (is.call(s) && (identical(s[[1L]], as.name("<-")) || identical(s[[1L]], as.name("="))) && is.symbol(s[[2L]])) {
      as.character(s[[2L]])
    }
  }))
  env_vars <- unlist(lapply(st, function(s) {
    if (is.call(s) && identical(s[[1L]], as.name("<-")) && is.symbol(s[[2L]]) && is.call(s[[3L]]) &&
        is.symbol(s[[3L]][[1L]])) {
      head <- as.character(s[[3L]][[1L]])
      if (head %in% c("new.env", "list2env", "as.environment") || grepl("_run_state$", head)) as.character(s[[2L]])
    }
  }))
  list(names = unique(c(names(as.list(envelope[[2L]])), assigned)), env_vars = unique(env_vars))
}

# Per closure: its own reads, writes, called closures and body.
ledgr_fold_phase_closure_facts <- function(fn, frame, closures) {
  locals <- ledgr_fold_phase_locals(fn)
  uses <- ledgr_fold_phase_uses(fn[[3L]])
  reads <- setdiff(intersect(uses, frame$names), c(locals, closures))
  # A local that shadows a frame name is still read where it is assigned from
  # itself (pos <- pos[ctx_pos]); such names count as reads.
  shadow_reads <- character()
  ledgr_fold_phase_walk(fn[[3L]], function(x) {
    if (is.symbol(x[[1L]]) && as.character(x[[1L]]) %in% c("<-", "=") && is.symbol(x[[2L]])) {
      nm <- as.character(x[[2L]])
      if (nm %in% frame$names && nm %in% ledgr_fold_phase_uses(x[[3L]])) shadow_reads <<- c(shadow_reads, nm)
    }
  })
  reads <- union(reads, setdiff(shadow_reads, closures))
  writes <- character()
  env_writes <- character()
  calls <- character()
  ledgr_fold_phase_walk(fn[[3L]], function(x) {
    head <- x[[1L]]
    if (!is.symbol(head)) return(invisible(NULL))
    h <- as.character(head)
    if (identical(h, "<<-")) writes <<- c(writes, ledgr_fold_phase_target(x[[2L]]))
    if (h %in% c("<-", "=") && is.call(x[[2L]])) {
      t <- ledgr_fold_phase_target(x[[2L]])
      if (!is.na(t) && t %in% frame$env_vars && !(t %in% locals)) env_writes <<- c(env_writes, t)
    }
    if (h %in% closures) calls <<- c(calls, h)
    # An environment-valued envelope name handed to a call is written by reference.
    if (!(h %in% c("<-", "<<-", "=", "$", "[[", "[", "function", "if", "for", "while", "{", "("))) {
      for (k in seq_along(x)[-1L]) {
        if (ledgr_fold_phase_is_missing(x, k)) next
        a <- x[[k]]
        if (is.symbol(a) && as.character(a) %in% frame$env_vars && !(as.character(a) %in% locals)) {
          env_writes <<- c(env_writes, as.character(a))
        }
      }
    }
  })
  # `<<-` reaches the envelope frame only for frame names; other targets are
  # locals of an enclosing closure (loop_expand's `parts`).
  writes <- intersect(stats::na.omit(writes), frame$names)
  list(reads = sort(unique(reads)), writes = sort(unique(writes)),
       env_writes = sort(unique(env_writes)), calls = unique(calls), fn = fn)
}

# The envelope's closures and their facts, with reads and writes made
# transitive over the closures each one calls.
ledgr_fold_phase_envelope_facts <- function(envelope) {
  frame <- ledgr_fold_phase_frame(envelope)
  st <- as.list(envelope[[3L]])[-1L]
  defs <- Filter(ledgr_fold_phase_is_def, st)
  closures <- vapply(defs, function(s) as.character(s[[2L]]), character(1))
  # The run section: the envelope's statements after its last closure
  # definition (state is initialized between the definitions).
  last_def <- if (length(defs)) max(which(vapply(st, ledgr_fold_phase_is_def, logical(1)))) else NA_integer_
  facts <- stats::setNames(lapply(defs, function(s) ledgr_fold_phase_closure_facts(s[[3L]], frame, closures)), closures)
  reach <- function(name) {
    seen <- character()
    todo <- name
    while (length(todo)) {
      cur <- todo[[1L]]
      todo <- todo[-1L]
      if (cur %in% seen || is.null(facts[[cur]])) next
      seen <- c(seen, cur)
      todo <- c(todo, facts[[cur]]$calls)
    }
    seen
  }
  scopes <- lapply(stats::setNames(closures, closures), function(name) {
    r <- reach(name)
    list(closures = r,
         reads = sort(unique(unlist(lapply(r, function(n) facts[[n]]$reads)))),
         writes = sort(unique(unlist(lapply(r, function(n) c(facts[[n]]$writes, facts[[n]]$env_writes))))),
         text = paste(unlist(lapply(r, function(n) deparse(facts[[n]]$fn, width.cutoff = 500L))), collapse = "\n"))
  })
  # The envelope's own statements: the top level outside closure definitions.
  own <- Filter(Negate(ledgr_fold_phase_is_def), st)
  after <- if (is.na(last_def)) list() else st[seq_along(st) > last_def]
  list(frame = frame, facts = facts, scopes = scopes, closures = closures,
       own_text = paste(unlist(lapply(own, deparse, width.cutoff = 500L)), collapse = "\n"),
       after = after)
}

# The read and write sets of the stages (for review; LDG-3291 evidence).
ledgr_fold_phase_stage_sets <- function(paths) {
  definitions <- ledgr_fold_phase_function_sources(paths)
  envelope <- definitions[["ledgr_fold_envelope_plain"]]
  if (is.null(envelope)) return(NULL)
  ef <- ledgr_fold_phase_envelope_facts(envelope)
  present <- intersect(ledgr_fold_phase_stages, names(ef$scopes))
  data.frame(stage = present,
    reads = vapply(present, function(s) paste(ef$scopes[[s]]$reads, collapse = " "), character(1)),
    writes = vapply(present, function(s) paste(ef$scopes[[s]]$writes, collapse = " "), character(1)),
    via = vapply(present, function(s) paste(setdiff(ef$scopes[[s]]$closures, s), collapse = " "), character(1)),
    stringsAsFactors = FALSE, row.names = NULL)
}

ledgr_fold_phase_contains_call <- function(e, heads) {
  found <- FALSE
  ledgr_fold_phase_walk(e, function(x) {
    if (is.symbol(x[[1L]]) && as.character(x[[1L]]) %in% heads) found <<- TRUE
    if (is.call(x[[1L]]) && identical(x[[1L]][[1L]], as.name("::")) && as.character(x[[1L]][[3L]]) %in% heads) found <<- TRUE
  })
  found
}

ledgr_fold_phase_source_findings <- function(paths) {
  definitions <- ledgr_fold_phase_function_sources(paths)
  envelope <- definitions[["ledgr_fold_envelope_plain"]]
  if (is.null(envelope)) return("envelope_missing:ledgr_fold_envelope_plain")
  ef <- ledgr_fold_phase_envelope_facts(envelope)
  scope_id <- function(name) paste0("ledgr_fold_envelope_plain/", name)
  findings <- character()
  add <- function(kind, scope, detail = NULL) {
    findings <<- c(findings, paste(c(kind, scope, detail), collapse = ":"))
  }
  missing_stages <- setdiff(c(ledgr_fold_phase_stages, "run_loop", "loop_publish"), ef$closures)
  for (s in missing_stages) add("stage_missing", scope_id(s))
  stages <- intersect(ledgr_fold_phase_stages, ef$closures)
  df_heads <- c("data.frame", "as.data.frame", "tibble", "as_tibble", "data.table")
  env_heads <- c("new.env", "list2env", "as.environment")
  ref_heads <- c("setv", "ledgr_event_buffer_setv", "set", ".Call")

  for (s in stages) {
    sc <- ef$scopes[[s]]
    fn <- ef$facts[[s]]$fn
    if (any(ledgr_fold_phase_forbidden_formals %in% names(as.list(fn[[2L]])))) add("data_frame_argument", scope_id(s))
    bodies <- lapply(sc$closures, function(n) ef$facts[[n]]$fn[[3L]])
    names(bodies) <- sc$closures
    for (n in names(bodies)) {
      b <- bodies[[n]]
      ledgr_fold_phase_walk(b, function(x) {
        h <- if (is.symbol(x[[1L]])) as.character(x[[1L]]) else ""
        if (h %in% c("<<-", "<-", "=") && ledgr_fold_phase_contains_call(x[[3L]], df_heads)) {
          t <- ledgr_fold_phase_target(x[[2L]])
          if (identical(h, "<<-") || (!is.na(t) && t %in% ef$frame$env_vars)) add("data_frame_slot", scope_id(s), t)
        }
        if (h %in% env_heads && !(n %in% ledgr_fold_phase_transient_env_owners)) add("second_mutable_aggregate", scope_id(s), n)
        if (h %in% c("<-", "=") && is.symbol(x[[2L]]) && is.symbol(x[[3L]]) &&
            as.character(x[[3L]]) %in% ef$frame$env_vars) {
          add("second_mutable_aggregate", scope_id(s), as.character(x[[2L]]))
        }
        if (h %in% c("<-", "<<-", "=") && is.call(x[[2L]]) && identical(ledgr_fold_phase_target(x[[2L]]), "ctx")) {
          add("ctx_references_carrier", scope_id(s))
        }
        if (!(h %in% c("<-", "<<-", "=", "function"))) {
          for (k in seq_along(x)[-1L]) {
            if (ledgr_fold_phase_is_missing(x, k)) next
            a <- x[[k]]
            if (is.call(a) && is.symbol(a[[1L]]) && as.character(a[[1L]]) %in% c("environment", "parent.frame", "sys.frame")) {
              add("ctx_references_carrier", scope_id(s), h)
            }
          }
        }
        if (h %in% ref_heads || (is.call(x[[1L]]) && identical(x[[1L]][[1L]], as.name("::")) &&
            as.character(x[[1L]][[3L]]) %in% ref_heads)) {
          add("environment_vector_write", scope_id(s), n)
        }
        if (identical(h, "return") && length(x) > 1L && ledgr_fold_phase_contains_call(x[[2L]], df_heads)) {
          add("returned_data_frame", scope_id(s))
        }
        if (identical(h, "list") && any(vapply(as.list(x)[-1L], function(a) {
          is.call(a) && is.symbol(a[[1L]]) && as.character(a[[1L]]) %in% df_heads
        }, logical(1)))) {
          add("returned_data_frame", scope_id(s))
        }
      })
    }
    # The stage's value is its last expression.
    last <- utils::tail(as.list(fn[[3L]]), 1L)[[1L]]
    if (is.call(last) && is.symbol(last[[1L]]) && as.character(last[[1L]]) %in% df_heads) add("returned_data_frame", scope_id(s))
    extra <- setdiff(sc$writes, ledgr_fold_phase_allowed_writes[[s]])
    for (v in extra) add("slot_owner", scope_id(s), v)
    if ("substrate" %in% sc$reads || grepl("history_substrate", sc$text, fixed = TRUE)) add("substrate_reference", scope_id(s))
  }

  # Service owners over every scope: a stage (with its helpers), run_loop,
  # the transfer (loop_publish with its helpers) and the envelope's own
  # statements.
  transfer <- if ("loop_publish" %in% ef$closures) ef$scopes$loop_publish else NULL
  texts <- list()
  for (s in stages) texts[[s]] <- ef$scopes[[s]]$text
  if ("run_loop" %in% ef$closures) {
    texts$run_loop <- deparse(ef$facts$run_loop$fn, width.cutoff = 500L)
    texts$run_loop <- paste(texts$run_loop, collapse = "\n")
  }
  if (!is.null(transfer)) texts$transfer <- transfer$text
  texts$envelope <- ef$own_text
  for (rule in names(ledgr_fold_phase_service_rules)) {
    r <- ledgr_fold_phase_service_rules[[rule]]
    for (scope in names(texts)) {
      if (!(scope %in% r$owners) && grepl(r$pattern, texts[[scope]], perl = TRUE)) {
        add("service_owner", if (identical(scope, "envelope")) "ledgr_fold_envelope_plain" else
          if (identical(scope, "transfer")) scope_id("loop_publish") else scope_id(scope), rule)
      }
    }
  }

  # The loop calls each stage once, in order, and inlines no stage work; the
  # envelope's own statements inline none either.
  if ("run_loop" %in% ef$closures) {
    rl <- ef$facts$run_loop$fn[[3L]]
    order <- character()
    ledgr_fold_phase_walk(rl, function(x) {
      if (is.symbol(x[[1L]]) && as.character(x[[1L]]) %in% ledgr_fold_phase_stages) order <<- c(order, as.character(x[[1L]]))
    })
    for (s in ledgr_fold_phase_stages) {
      if (sum(order == s) != 1L) add("stage_call_count", scope_id("run_loop"), s)
    }
    if (all(table(factor(order, ledgr_fold_phase_stages)) == 1L) && !identical(order, ledgr_fold_phase_stages)) {
      add("stage_call_order", scope_id("run_loop"))
    }
    if (ledgr_fold_phase_contains_call(rl, ledgr_fold_phase_inline_sentinels)) {
      add("duplicated_inline_stage_body", scope_id("run_loop"))
    }
  }
  for (a in ef$after) {
    if (ledgr_fold_phase_contains_call(a, ledgr_fold_phase_inline_sentinels)) {
      add("duplicated_inline_stage_body", "ledgr_fold_envelope_plain")
    }
  }

  # Stage-owned state is written only by its stages: not by the loop, the
  # transfer, or the envelope's statements after the stage definitions.
  owned <- unique(unlist(ledgr_fold_phase_allowed_writes))
  outside <- list()
  if ("run_loop" %in% ef$closures) outside$run_loop <- unique(c(ef$facts$run_loop$writes, ef$facts$run_loop$env_writes))
  if (!is.null(transfer)) outside$loop_publish <- transfer$writes
  envelope_writes <- character()
  for (a in ef$after) {
    ledgr_fold_phase_walk(a, function(x) {
      if (is.symbol(x[[1L]]) && as.character(x[[1L]]) %in% c("<-", "<<-", "=")) {
        envelope_writes <<- c(envelope_writes, ledgr_fold_phase_target(x[[2L]]))
      }
    })
  }
  for (scope in names(outside)) {
    for (v in intersect(outside[[scope]], setdiff(owned, c("live", "facts_state", "marks_state")))) {
      add("envelope_slot_owner", scope_id(scope), v)
    }
  }
  for (v in intersect(stats::na.omit(envelope_writes), owned)) add("envelope_slot_owner", "ledgr_fold_envelope_plain", v)
  unique(findings)
}

ledgr_fold_phase_check <- function(root) {
  paths <- list.files(file.path(root, "R"), pattern = "\\.R$", full.names = TRUE)
  findings <- ledgr_fold_phase_source_findings(paths)
  if (length(findings)) {
    stop(
      paste(c("Fold phase contract findings:", findings), collapse = "\n"),
      call. = FALSE
    )
  }
  invisible(TRUE)
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  root <- normalizePath(args[[1L]], winslash = "/", mustWork = TRUE)
  ledgr_fold_phase_check(root)
  cat("LEDGR_FOLD_PHASE_CONTRACT_OK\n")
}
