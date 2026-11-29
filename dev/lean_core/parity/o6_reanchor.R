# O6 (LDG-3292): the hand re-anchors of registered gate mutations whose
# anchor line changed after the scripted move (the switch's hand merges and
# edits), written to evidence/ldg3292/o6/reanchor.csv for o6_translate.R.
# Each keeps the variant's fault (what it changes) and moves only its anchor
# to the code that now does the same work; `reason` says what changed. A
# signal override restates a predicate that named a retired lean debug
# comparator's message.
#
#   Rscript o6_reanchor.R --out=<reanchor.csv>
mk <- "base::assign(\".o6_reached\", TRUE, envir = .GlobalEnv)"
r <- function(mutation, edit, file, fn, at, lines, where, reason, error_override = "", tables_override = "") {
  data.frame(mutation = mutation, edit = as.character(edit), file = file, fn = fn, at = at, lines = paste(lines, collapse = "\n"),
             where = where, reason = reason, error_override = error_override, tables_override = tables_override, stringsAsFactors = FALSE)
}
rows <- list(
  r("fill_price_ulp", 1, "R/fold-loop.R", "loop_publish", "    ca <- ledgr_facts_rows(facts_state)   # accepted corporate-action rows",
    c(mk, "    if (nf > 0L) fl$price[[1L]] <<- fl$price[[1L]] * (1 + .Machine$double.eps)"), "after",
    "the anchor's comment lost '(slice 4)' at the switch"),
  r("patch_container", 1, "R/strategy-state.R", "ledgr_strategy_state_apply_values", "  if (!is.list(update) || is.data.frame(update) ||",
    c(mk, "  if (FALSE) if (!is.list(update) || is.data.frame(update) ||"), "replace",
    "the merged owner's container check spans three lines (seed v2 4.5 merge); the fault still skips it"),
  r("commit_late", 1, "R/fold-loop.R", "p5_commit", "    n_committed <<- nf                # the pulse's fills are committed here, before reconciliation",
    mk, "replace", "the anchor's comment was reworded at the switch"),
  r("reused_lookup", 1, "R/fold-loop.R", "pulse_context", "      cache = new.env(parent = emptyenv())), parent = emptyenv())",
    c(paste0("      cache = {", mk, "; if (!exists(\".o6_cache\", envir = .GlobalEnv)) assign(\".o6_cache\", new.env(parent = emptyenv()), envir = .GlobalEnv);"),
      "        get(\".o6_cache\", envir = .GlobalEnv)}), parent = emptyenv())"), "replace",
    "the shared cache lived in the retired harness entry (lean_entry$shared_cache); a session-global cache shares it the same way",
    error_override = "."),
  r("live_positions", 1, "R/fold-loop.R", "pulse_context", "    lookup$preparation_counts <- counts$prep",
    c(mk, "    rm(\"positions\", envir = lookup)", "    makeActiveBinding(\"positions\", function() { p <- pos; names(p) <- ids; p }, lookup)"), "after",
    "lean_context became the envelope closure pulse_context (name map)"),
  r("state_view_fast", 1, "R/strategy-state.R", "ledgr_strategy_state_view", "    class(values) <- c(\"ledgr_strategy_state_view\", \"list\")",
    c(mk, "    class(values) <- \"ledgr_strategy_state_view\""), "replace",
    "the view's fast path names its value `values` in the merged owner", error_override = "."),
  r("cost_columns_short", 1, "R/cost-model.R", "ledgr_cost_model_resolve", "  price <- round(price, digits = as.integer(price_round_digits))",
    c(mk, "  fee <- fee[-1L]"), "after",
    "the merged resolve checks its own output shape (debug) before returning, so the short fee column is made before that check"),
  r("targets_wrong_refusal", 1, "R/strategy-contracts.R", "ledgr_validate_strategy_targets",
    "    if (is.numeric(targets) && identical(attributes(targets), axis_attr) && all(is.finite(targets))) return(targets)",
    c(mk, "    rlang::abort(\"wrong target refusal\", class = \"ledgr_invalid_strategy_result\")"), "replace",
    "lean_targets' plain accept path merged into the package validator (seed v2 4.1)", error_override = "wrong target refusal"),
  r("capture_validation_deferred", 1, "R/fold-facts.R", "ledgr_facts_accept",
    "    p <- ledgr_validate_accounting_append(rows, prior_event_seq = facts_state$bseq, prior_ts_utc = facts_state$bts)",
    c(mk, "    p <- list(event_seq = rows$event_seq, ts_utc = rows$ts_utc)"), "replace",
    "the generic validator now runs in debug only (amendment_ws48 (7)), inside its debug branch"),
  r("room_without_entry", 1, "R/fold-facts.R", "ledgr_facts_run_state", "  facts_state$hmax <- facts_state$entry + as.integer(max_events)",
    c(mk, "  facts_state$hmax <- as.integer(max_events)"), "replace",
    "the capacity hook retired; the statement holds max_events directly (seam seed 4.3)"),
  r("worker_capacity_lowered", 1, "R/fold-loop.R", "ledgr_fold_envelope_plain", "  capacity <- as.integer(max_events)",
    c(mk, "  capacity <- 1L"), "after", "the capacity hook retired (seam seed 4.3)"),
  # CW-11 (retarget of the negative control control_unreached): its site, the
  # deleted debug packet, re-sited in a retained debug-only property check
  # (loop_publish's sorted-bounds assertion); with debug off the fault never
  # runs, so the driver must report UNREACHED and not count it.
  r("control_unreached", 1, "R/fold-loop.R", "loop_publish", "    if (.ledgr_debug && (anyNA(cs) || is.unsorted(cs) ||",
    c(paste0("    if (.ledgr_debug && { ", mk, "; stop(\"control: never reached with debug off\") }) NULL"),
      "    if (.ledgr_debug && (anyNA(cs) || is.unsorted(cs) ||"), "replace",
    "lean_loop_debug_packet (a class (b) comparator) is deleted (CW-11)"),
  # CW-6 (retarget): the terminal transfer also writes a persistent DuckDB
  # store; in a sweep worker the runner's no-persistent-write detector must
  # catch it (oracle_workers_controls.R).
  r("worker_terminal_write", 1, "R/fold-loop.R", "run_loop", "    loop_publish()",
    c(mk, "    local({ con <- DBI::dbConnect(duckdb::duckdb(), tempfile(fileext = \".duckdb\")); DBI::dbExecute(con, \"CREATE TABLE o6_probe (x INTEGER)\"); DBI::dbDisconnect(con, shutdown = TRUE) })"),
    "after", "hooks$publish (the harness's publication seam) retired; the write follows the publication it wrapped")
)
out <- do.call(rbind, rows)
utils::write.csv(out, sub("^--out=", "", grep("^--out=", commandArgs(TRUE), value = TRUE)[[1L]]), row.names = FALSE)
cat(nrow(out), "re-anchors\n")
