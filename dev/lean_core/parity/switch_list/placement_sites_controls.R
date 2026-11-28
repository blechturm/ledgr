# Controls for placement_sites.R (supplement re-reviews 1 and 2). A small
# synthetic candidate meets every row of call_placements.csv; each control
# reintroduces one mistake and must fail with exactly its expected problem.
# The last control is a model of today's code: R/ plus the lean modules,
# renamed through the name map; it must show exactly the placements the
# switch still has to make.
#   Rscript placement_sites_controls.R --repo=<repository> --scratch=<empty dir> --out=<csv>
a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
repo <- normalizePath(a("repo"), winslash = "/"); scratch <- a("scratch"); out <- a("out")
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
source(file.path(repo, "dev/lean_core/parity/switch_list/placement_sites.R"))
cp <- utils::read.csv(file.path(repo, "dev/lean_core/parity/evidence/ldg3285/call_placements.csv"),
  stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
# The problem text placement_problems() writes for a row.
row_of <- function(owner, target) { i <- which(cp$owner == owner & cp$target == target); stopifnot(length(i) >= 1L); cp[i[[1L]], ] }
what <- function(owner, target, literal = NULL) {
  r <- if (is.null(literal)) row_of(owner, target) else cp[cp$owner == owner & cp$target == target & cp$literal == literal, ]
  paste0(r$owner, " -> ", r$target, if (nzchar(r$literal)) paste0(" (", substr(r$literal, 1L, 40L), ")") else "")
}
in_prod <- function(...) paste0("placement runs in production, debug expected: ", what(...))
only_debug <- function(...) paste0("placement runs only in debug, production expected: ", what(...))
count <- function(n, e, ...) paste0("placement has ", n, " sites, ", e, " expected: ", what(...))

good <- c(
  'ledgr_fill_event_payload <- function(fill, i, run_id, instrument_id, event_seq) {',
  '  n <- length(i)',
  '  if (.ledgr_debug && n > 0L) ledgr_fill_input_check(fill, i)',
  '  if (.ledgr_debug && (!is.numeric(event_seq) || event_seq < 1)) {',
  '    rlang::abort("`event_seq` must be an integer >= 1.", class = "ledgr_invalid_args")',
  '  }',
  '  if (n == 0L) { x <- list(status = "NO_OP"); return(if (.ledgr_debug) ledgr_carrier_new(x, "publication", NA_integer_) else x) }',
  '  if (.ledgr_debug) ledgr_assert_whole_second_utc(.POSIXct(fill$exec_ts[i], tz = "UTC"), label = "x")',
  '  rows <- list(status = "WROTE")',
  '  if (.ledgr_debug) ledgr_carrier_new(rows, "publication", NA_integer_) else rows',
  '}',
  'ledgr_fold_envelope_plain <- function(execution, output_handler) {',
  '  state0 <- ledgr_carrier_import_state(execution$state, ids)',
  '  settle <- function(value, i) ledgr_carrier_settlement_install(fs, value, i)',
  '  p1_value <- function(i) if (.ledgr_debug) ledgr_facts_debug_settled(fs, i)',
  '  p2_decide <- function(i) {',
  '    if (.ledgr_debug && i < 0L) rlang::abort(sprintf("Lean sizing skipped an instrument at pulse %d, unreachable in slice 2.", i), class = "ledgr_internal_error")',
  '    if (.ledgr_debug) ledgr_validate_post_risk_quantities(tq, n)',
  '  }',
  '  p3_plan <- function(i) {',
  '    batch <- ledgr_plan_result(g, k)',
  '    if (.ledgr_debug) ledgr_fold_plan_event_kinds(batch)',
  '    if (.ledgr_debug && use_compiled) ledgr_require_compiled_spot_fifo_event_kinds(kinds)',
  '    batch',
  '  }',
  '  p5_commit <- function(i) ledgr_fold_reconciliation_check(1, 2, 3, 4, 5, 6)',
  '  eq <- list(n = 1L)',
  '  equity <- if (.ledgr_debug) ledgr_carrier_new(eq, "equity", NA_integer_) else eq',
  '  list(equity = equity)',
  '}',
  'ledgr_carrier_settlement_install <- function(fold_state, value, bar_index = NULL) {',
  '  positions <- value$positions',
  '  if (.ledgr_debug && !is.double(positions)) {',
  '    rlang::abort("Settlement returned positions that are not on the run axis.", class = "ledgr_invalid_fold_execution")',
  '  }',
  '  positions <- as.numeric(positions)',
  '  fold_state$position_facts <- ledgr_position_facts_apply(fold_state$position_facts, 1L, 0, positions, bar_index, FALSE)',
  '  fold_state$positions <- positions',
  '}',
  'ledgr_facts_dispose <- function(m) {',
  '  if (.ledgr_debug) ledgr_facts_debug_posted(m)',
  '  if (.ledgr_debug) ledgr_facts_debug_settled(m)',
  '  p <- ledgr_disposition_post(ids = m)',
  '  if (.ledgr_debug) ledgr_facts_debug_posted(p)',
  '  if (.ledgr_debug) ledgr_facts_debug_settled(p)',
  '  p',
  '}',
  'ledgr_lot_general <- function(book, input) {',
  '  debug <- .ledgr_debug',
  '  if (debug) {',
  '    ledgr_lot_applied(input)',
  '    ledgr_lot_book_validate(book, reduction = FALSE)',
  '  }',
  '  book',
  '}',
  'ledgr_lot_apply <- function(book, input) {',
  '  simple <- ledgr_lot_simple(book, input)',
  '  if (.ledgr_debug && !identical(simple, ledgr_lot_general(book, input))) rlang::abort("Lean simple lot path differs from the general kernel.", class = "ledgr_internal_error")',
  '  simple',
  '}',
  'ledgr_output_handler <- function(sink) {',
  '  validate_append <- function(rows) if (.ledgr_debug) ledgr_validate_accounting_append(rows)',
  '  list(append = function(rows) { validate_append(rows); sink$append(rows) })',
  '}',
  'ledgr_facts_accept <- function(facts_state, rows) { if (.ledgr_debug) ledgr_validate_accounting_append(rows, prior_event_seq = facts_state$bseq); facts_state$bseq <- max(rows$event_seq) }',
  'ledgr_fill_leg_block <- function(block, applied) { legs <- list(qty = applied$close_qty); if (.ledgr_debug) ledgr_carrier_new(legs, "leg", NA_integer_) else legs }',
  'ledgr_carrier_provider_view <- function(view, valuation) {',
  '  axis <- view$axis',
  '  plane <- function(x) {',
  '    if (.ledgr_debug && !identical(names(x), axis)) rlang::abort("Provider and valuation outputs must be keyed by the decision axis in axis order.", class = "ledgr_internal_error")',
  '    unname(x)',
  '  }',
  '  plane(view$member)',
  '}',
  'ledgr_columnar_diagnostic_writer <- function(chunk_rows, can_encode) {',
  '  if (!is.numeric(chunk_rows)) rlang::abort("`chunk_rows` must be a positive integer.", class = "ledgr_invalid_args")',
  '  append_block <- function(fields) if (.ledgr_debug && !identical(names(fields), "a")) rlang::abort("Diagnostic block columns differ from the writer schema.", class = "ledgr_invalid_fold_execution")',
  '  append_implicit <- function(fields) if (.ledgr_debug && !can_encode) rlang::abort("Implicit diagnostics require a durable codec writer.", class = "ledgr_internal_error")',
  '  list(append_block = append_block, append_implicit = append_implicit)',
  '}',
  'ledgr_carrier_execution_view <- function(provider, exec_ts, ids) {',
  '  view <- provider$execution_view(exec_ts, ids)',
  '  if (.ledgr_debug && !identical(names(view$member), ids)) rlang::abort("The execution view must be keyed by the candidate IDs in order.", class = "ledgr_internal_error")',
  '  if (anyNA(view$code)) rlang::abort("An execution-view reason is outside the pulse-plan dictionary.", class = "ledgr_invalid_pulse_plan")',
  '  x <- list(member = unname(view$member))',
  '  if (.ledgr_debug) ledgr_carrier_new(x, "execution_view", NA_integer_) else x',
  '}',
  'ledgr_plan_result <- function(groups, kinds) { x <- list(fill = groups$fill); if (.ledgr_debug) ledgr_carrier_plan(x, 1L, 1L, 1L) else x }',
  'ledgr_cost_model_resolve <- function(steps, side, qty, open) {',
  '  cols <- list(price = open, fee = 0 * qty)',
  '  if (.ledgr_debug && length(cols$price) != length(qty)) rlang::abort("The cost resolver must return one price and one fee per fill.", class = c("ledgr_invalid_pulse_plan", "ledgr_invalid_fold_execution"))',
  '  cols',
  '}',
  'ledgr_hydrate <- function(r, v) {',
  '  if (.ledgr_debug && anyNA(r)) stop("ledgr_hydrate: a fetched bar is outside the universe", call. = FALSE)',
  '  if (.ledgr_debug && any(v)) stop("ledgr_hydrate: a chunk wrote a cell an earlier chunk wrote", call. = FALSE)',
  '  r',
  '}',
  'ledgr_history_substrate_bar_matrices <- function(bars) { if (.ledgr_debug && !inherits(bars, "ledgr_bars")) stop("lean preparation takes bars from ledgr_hydrate()", call. = FALSE); bars }',
  '# Shared functions keep their other production callers.',
  'ledgr_import_external <- function(x) { ledgr_assert_whole_second_utc(x, label = "y"); ledgr_carrier_new(x, "equity", NA_integer_) }')

edit <- function(lines, from, to) { i <- grep(from, lines, fixed = TRUE); stopifnot(length(i) == 1L); lines[i] <- sub(from, to, lines[i], fixed = TRUE); lines }
P <- "ledgr_carrier_provider_view/plane"
controls <- list(
  conforming = list(good, character()),
  owner_missing = list(edit(good, "ledgr_lot_general <- function", "ledgr_lot_other <- function"),
    paste0("placement owner missing: ", c(what("ledgr_lot_general", "ledgr_lot_applied"), what("ledgr_lot_general", "ledgr_lot_book_validate")))),
  site_absent = list(edit(good, "settle <- function(value, i) ledgr_carrier_settlement_install(fs, value, i)", "settle <- function(value, i) NULL"),
    count(0, 1, "ledgr_fold_envelope_plain/settle", "ledgr_carrier_settlement_install")),
  unguarded_call = list(edit(good, "if (.ledgr_debug && n > 0L) ledgr_fill_input_check", "if (n > 0L) ledgr_fill_input_check"),
    in_prod("ledgr_fill_event_payload", "ledgr_fill_input_check")),
  whole_install_guarded = list(edit(good, "settle <- function(value, i) ledgr_carrier_settlement_install(fs, value, i)",
      "settle <- function(value, i) if (.ledgr_debug) ledgr_carrier_settlement_install(fs, value, i)"),
    only_debug("ledgr_fold_envelope_plain/settle", "ledgr_carrier_settlement_install")),
  same_message_elsewhere = list(c(edit(good, "if (.ledgr_debug && !is.double(positions))", "if (!is.double(positions))"),
      'ledgr_other <- function(p) if (.ledgr_debug) rlang::abort("Settlement returned positions that are not on the run axis.", class = "ledgr_invalid_fold_execution")'),
    in_prod("ledgr_carrier_settlement_install", "rlang::abort")),
  extra_site = list(edit(good, "rows <- list(status = \"WROTE\")", "rows <- ledgr_carrier_new(list(status = \"WROTE\"), \"publication\", NA_integer_)"),
    c(count(3, 2, "ledgr_fill_event_payload", "ledgr_carrier_new"), in_prod("ledgr_fill_event_payload", "ledgr_carrier_new"))),
  coercion_dropped = list(edit(good, "positions <- as.numeric(positions)", "positions <- positions"),
    count(0, 1, "ledgr_carrier_settlement_install", "as.numeric")),
  alias_not_debug = list(edit(good, "debug <- .ledgr_debug", "debug <- TRUE"),
    paste0("placement flag debug is not assigned from .ledgr_debug in its owner: ", c(what("ledgr_lot_general", "ledgr_lot_applied"), what("ledgr_lot_general", "ledgr_lot_book_validate")))),
  # Re-review 2: a mandatory debug check removed entirely (P3).
  mandatory_removed = list(edit(good, "validate_append <- function(rows) if (.ledgr_debug) ledgr_validate_accounting_append(rows)", "validate_append <- function(rows) NULL"),
    count(0, 1, "ledgr_output_handler/validate_append", "ledgr_validate_accounting_append")),
  epoch_check_removed = list(edit(good, "if (.ledgr_debug) ledgr_assert_whole_second_utc(.POSIXct(fill$exec_ts[i], tz = \"UTC\"), label = \"x\")", "NULL"),
    count(0, 1, "ledgr_fill_event_payload", "ledgr_assert_whole_second_utc")),
  # Re-review 2, P1: the added sites, each left in production.
  provider_assert_production = list(edit(good, "if (.ledgr_debug && !identical(names(x), axis))", "if (!identical(names(x), axis))"),
    in_prod(P, "rlang::abort")),
  provider_conversion_dropped = list(edit(good, "    unname(x)", "    x"), count(0, 1, P, "unname")),
  leg_validation_production = list(edit(good, "if (.ledgr_debug) ledgr_carrier_new(legs, \"leg\", NA_integer_) else legs", "ledgr_carrier_new(legs, \"leg\", NA_integer_)"),
    in_prod("ledgr_fill_leg_block", "ledgr_carrier_new")),
  writer_schema_production = list(edit(good, "if (.ledgr_debug && !identical(names(fields), \"a\"))", "if (!identical(names(fields), \"a\"))"),
    in_prod("ledgr_columnar_diagnostic_writer/append_block", "rlang::abort")),
  plan_result_production = list(edit(good, "if (.ledgr_debug) ledgr_carrier_plan(x, 1L, 1L, 1L) else x", "ledgr_carrier_plan(x, 1L, 1L, 1L)"),
    in_prod("ledgr_plan_result", "ledgr_carrier_plan")),
  # A call in a debug condition's && tail runs only in debug; the same call
  # moved into a production condition is caught.
  # Re-review 3, Q1 and Q2: the compiled kind check and the merged cost check.
  compiled_kinds_unguarded = list(edit(good, "if (.ledgr_debug && use_compiled) ledgr_require_compiled_spot_fifo_event_kinds(kinds)", "if (use_compiled) ledgr_require_compiled_spot_fifo_event_kinds(kinds)"),
    in_prod("ledgr_fold_envelope_plain/p3_plan", "ledgr_require_compiled_spot_fifo_event_kinds")),
  compiled_kinds_omitted = list(edit(good, "if (.ledgr_debug && use_compiled) ledgr_require_compiled_spot_fifo_event_kinds(kinds)", "NULL"),
    count(0, 1, "ledgr_fold_envelope_plain/p3_plan", "ledgr_require_compiled_spot_fifo_event_kinds")),
  cost_assertion_deleted = list(edit(good, "if (.ledgr_debug && length(cols$price) != length(qty)) rlang::abort", "if (FALSE) NULL else if (.ledgr_debug) invisible"),
    count(0, 1, "ledgr_cost_model_resolve", "rlang::abort")),
  cost_assertion_production = list(edit(good, "if (.ledgr_debug && length(cols$price) != length(qty)) rlang::abort", "if (length(cols$price) != length(qty)) rlang::abort"),
    in_prod("ledgr_cost_model_resolve", "rlang::abort")),
  comparison_production = list(edit(good, "if (.ledgr_debug && !identical(simple, ledgr_lot_general(book, input))) rlang::abort", "if (!identical(simple, ledgr_lot_general(book, input))) rlang::abort"),
    in_prod("ledgr_lot_apply", "rlang::abort")))

res <- list()
for (nm in names(controls)) {
  f <- file.path(scratch, paste0(nm, ".R")); writeLines(controls[[nm]][[1L]], f)
  got <- placement_problems(f, cp)
  ok <- setequal(got, controls[[nm]][[2L]])
  res[[nm]] <- data.frame(control = nm, expected = paste(controls[[nm]][[2L]], collapse = " | "), got = paste(got, collapse = " | "), ok = ok)
}

# Today's code as a model: R/ then the lean modules renamed through the name
# map (moves, merges and envelope closures), any other lean_ to ledgr_, and
# .lean_debug to .ledgr_debug; a later definition replaces an earlier one.
mdir <- file.path(scratch, "model"); dir.create(mdir, showWarnings = FALSE)
nmap <- utils::read.csv(file.path(repo, "dev/lean_core/parity/evidence/ldg3285/list/name_map.csv"), stringsAsFactors = FALSE)
nmap <- nmap[nzchar(nmap$new_name) & startsWith(nmap$lean_fn, "lean_"), ]
from <- sub("^.*/", "", nmap$lean_fn); to <- sub("^.*/", "", nmap$new_name)
to <- ifelse(make.names(to) == to, to, paste0("`", to, "`"))   # e.g. $.ledgr_pulse_context
ord <- order(-nchar(from)); from <- from[ord]; to <- to[ord]
lean <- file.path(repo, "dev/lean_core", c("loop.R", "plan.R", "fifo.R", "marks.R", "facts.R", "checks.R", "prepare.R"))
for (lf in lean) {
  x <- readLines(lf, warn = FALSE)
  x <- gsub(".lean_debug", ".ledgr_debug", x, fixed = TRUE)
  for (k in seq_along(from)) x <- gsub(paste0("\\b", from[k], "\\b"), to[k], x, perl = TRUE)
  x <- gsub("\\blean_", "ledgr_", x, perl = TRUE)
  writeLines(x, file.path(mdir, paste0("zz_", basename(lf))))
}
model_files <- c(list.files(file.path(repo, "R"), pattern = "[.]R$", full.names = TRUE), list.files(mdir, full.names = TRUE))
# The same model as a candidate tree, for switch_check.R --sources-only=1.
mtree <- file.path(scratch, "model_tree", "R"); dir.create(mtree, recursive = TRUE, showWarnings = FALSE)
invisible(file.copy(model_files, mtree, overwrite = TRUE))
model_expected <- c(
  in_prod("ledgr_fill_event_payload", "ledgr_fill_input_check"),
  in_prod("ledgr_fill_event_payload", "rlang::abort"),
  in_prod("ledgr_fill_event_payload", "ledgr_assert_whole_second_utc"),
  in_prod("ledgr_fill_event_payload", "ledgr_carrier_new"),
  in_prod("ledgr_fold_envelope_plain", "ledgr_carrier_new"),
  in_prod("ledgr_output_handler/validate_append", "ledgr_validate_accounting_append"),
  in_prod("ledgr_facts_accept", "ledgr_validate_accounting_append"),
  in_prod("ledgr_carrier_settlement_install", "rlang::abort"),
  in_prod("ledgr_fill_leg_block", "ledgr_carrier_new"),
  in_prod(P, "rlang::abort"),
  in_prod("ledgr_columnar_diagnostic_writer/append_block", "rlang::abort"),
  in_prod("ledgr_columnar_diagnostic_writer/append_implicit", "rlang::abort"),
  count(0, 1, "ledgr_fold_envelope_plain/p3_plan", "ledgr_fold_plan_event_kinds"),
  count(0, 1, "ledgr_fold_envelope_plain/p3_plan", "ledgr_require_compiled_spot_fifo_event_kinds"),
  count(0, 1, "ledgr_cost_model_resolve", "rlang::abort"))
got <- placement_problems(model_files, cp)
res$todays_code_model <- data.frame(control = "todays_code_model", expected = paste(model_expected, collapse = " | "), got = paste(got, collapse = " | "), ok = setequal(got, model_expected))
res <- do.call(rbind, res)
utils::write.csv(res, out, row.names = FALSE)
for (k in seq_len(nrow(res))) cat(sprintf("%-28s %s\n", res$control[k], if (res$ok[k]) "OK" else paste("FAIL; got:", res$got[k])))
if (!all(res$ok)) quit(status = 1L)
cat("PLACEMENT CONTROLS PASS\n")
