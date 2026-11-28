# Controls for placement_sites.R (supplement re-review 1, N1 and N2). A small
# synthetic candidate meets every row of call_placements.csv; each control
# reintroduces one mistake and must fail with exactly its expected problem.
# The last control is a model of today's code: R/ plus the lean modules with
# lean_ renamed to ledgr_; it must show exactly the placements the switch
# still has to make.
#   Rscript placement_sites_controls.R --repo=<repository> --scratch=<empty dir> --out=<csv>
a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
repo <- normalizePath(a("repo"), winslash = "/"); scratch <- a("scratch"); out <- a("out")
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
source(file.path(repo, "dev/lean_core/parity/switch_list/placement_sites.R"))
cp <- utils::read.csv(file.path(repo, "dev/lean_core/parity/evidence/ldg3285/call_placements.csv"),
  stringsAsFactors = FALSE, colClasses = "character", na.strings = character())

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
  'ledgr_facts_dispose <- function(m) ledgr_disposition_post(ids = m)',
  'ledgr_lot_general <- function(book, input) {',
  '  debug <- .ledgr_debug',
  '  if (debug) {',
  '    ledgr_lot_applied(input)',
  '    ledgr_lot_book_validate(book, reduction = FALSE)',
  '  }',
  '  book',
  '}',
  'ledgr_output_handler <- function(sink) {',
  '  validate_append <- function(rows) if (.ledgr_debug) ledgr_validate_accounting_append(rows)',
  '  list(append = function(rows) { validate_append(rows); sink$append(rows) })',
  '}',
  'ledgr_facts_accept <- function(facts_state, rows) { if (.ledgr_debug) ledgr_validate_accounting_append(rows, prior_event_seq = facts_state$bseq); facts_state$bseq <- max(rows$event_seq) }',
  '# Shared functions keep their other production callers.',
  'ledgr_import_external <- function(x) { ledgr_assert_whole_second_utc(x, label = "y"); ledgr_carrier_new(x, "equity", NA_integer_) }')

edit <- function(lines, from, to) { i <- grep(from, lines, fixed = TRUE); stopifnot(length(i) == 1L); lines[i] <- sub(from, to, lines[i], fixed = TRUE); lines }
controls <- list(
  conforming = list(good, character()),
  owner_missing = list(edit(good, "ledgr_lot_general <- function", "ledgr_lot_other <- function"),
    c("placement owner missing: ledgr_lot_general -> ledgr_lot_applied", "placement owner missing: ledgr_lot_general -> ledgr_lot_book_validate")),
  site_absent = list(edit(good, "settle <- function(value, i) ledgr_carrier_settlement_install(fs, value, i)", "settle <- function(value, i) NULL"),
    "placement has 0 sites, 1 expected: ledgr_fold_envelope_plain/settle -> ledgr_carrier_settlement_install"),
  unguarded_call = list(edit(good, "if (.ledgr_debug && n > 0L) ledgr_fill_input_check", "if (n > 0L) ledgr_fill_input_check"),
    "placement runs in production, debug expected: ledgr_fill_event_payload -> ledgr_fill_input_check"),
  whole_install_guarded = list(edit(good, "settle <- function(value, i) ledgr_carrier_settlement_install(fs, value, i)",
      "settle <- function(value, i) if (.ledgr_debug) ledgr_carrier_settlement_install(fs, value, i)"),
    "placement runs only in debug, production expected: ledgr_fold_envelope_plain/settle -> ledgr_carrier_settlement_install"),
  same_message_elsewhere = list(c(edit(good, "if (.ledgr_debug && !is.double(positions))", "if (!is.double(positions))"),
      'ledgr_other <- function(p) if (.ledgr_debug) rlang::abort("Settlement returned positions that are not on the run axis.", class = "ledgr_invalid_fold_execution")'),
    "placement runs in production, debug expected: ledgr_carrier_settlement_install -> rlang::abort (Settlement returned positions that are n)"),
  extra_site = list(edit(good, "rows <- list(status = \"WROTE\")", "rows <- ledgr_carrier_new(list(status = \"WROTE\"), \"publication\", NA_integer_)"),
    c("placement has 3 sites, 2 expected: ledgr_fill_event_payload -> ledgr_carrier_new (publication)",
      "placement runs in production, debug expected: ledgr_fill_event_payload -> ledgr_carrier_new (publication)")),
  coercion_dropped = list(edit(good, "positions <- as.numeric(positions)", "positions <- positions"),
    "placement has 0 sites, 1 expected: ledgr_carrier_settlement_install -> as.numeric"),
  alias_not_debug = list(edit(good, "debug <- .ledgr_debug", "debug <- TRUE"),
    c("placement flag debug is not assigned from .ledgr_debug in its owner: ledgr_lot_general -> ledgr_lot_applied",
      "placement flag debug is not assigned from .ledgr_debug in its owner: ledgr_lot_general -> ledgr_lot_book_validate")))

res <- list()
for (nm in names(controls)) {
  f <- file.path(scratch, paste0(nm, ".R")); writeLines(controls[[nm]][[1L]], f)
  got <- placement_problems(f, cp)
  ok <- setequal(got, controls[[nm]][[2L]])
  res[[nm]] <- data.frame(control = nm, expected = paste(controls[[nm]][[2L]], collapse = " | "), got = paste(got, collapse = " | "), ok = ok)
}

# Today's code as a model: R/ then the lean modules, lean_ renamed to ledgr_
# and .lean_debug to .ledgr_debug (a later definition replaces an earlier one).
mdir <- file.path(scratch, "model"); dir.create(mdir, showWarnings = FALSE)
lean <- file.path(repo, "dev/lean_core", c("loop.R", "plan.R", "fifo.R", "marks.R", "facts.R", "checks.R", "prepare.R"))
for (lf in lean) {
  x <- readLines(lf, warn = FALSE)
  x <- gsub(".lean_debug", ".ledgr_debug", x, fixed = TRUE)
  x <- gsub("\\blean_", "ledgr_", x, perl = TRUE)
  writeLines(x, file.path(mdir, paste0("zz_", basename(lf))))
}
model_files <- c(list.files(file.path(repo, "R"), pattern = "[.]R$", full.names = TRUE), list.files(mdir, full.names = TRUE))
# Closures inside the envelope keep their lean_ names until the switch maps them; model them as mapped.
for (f in list.files(mdir, full.names = TRUE)) { x <- readLines(f, warn = FALSE); x <- gsub("\\bledgr_(settle|p5_commit) <- function", "\\1 <- function", x, perl = TRUE); writeLines(x, f) }
model_expected <- c(
  "placement runs in production, debug expected: ledgr_fill_event_payload -> ledgr_fill_input_check",
  "placement runs in production, debug expected: ledgr_fill_event_payload -> rlang::abort (`event_seq` must be an integer >= 1.)",
  "placement runs in production, debug expected: ledgr_fill_event_payload -> ledgr_assert_whole_second_utc",
  "placement runs in production, debug expected: ledgr_fill_event_payload -> ledgr_carrier_new (publication)",
  "placement runs in production, debug expected: ledgr_fold_envelope_plain -> ledgr_carrier_new (equity)",
  "placement runs in production, debug expected: ledgr_output_handler -> ledgr_validate_accounting_append",
  "placement runs in production, debug expected: ledgr_facts_accept -> ledgr_validate_accounting_append",
  "placement runs in production, debug expected: ledgr_carrier_settlement_install -> rlang::abort (Settlement returned positions that are n)")
got <- placement_problems(model_files, cp)
res$todays_code_model <- data.frame(control = "todays_code_model", expected = paste(model_expected, collapse = " | "), got = paste(got, collapse = " | "), ok = setequal(got, model_expected))
res <- do.call(rbind, res)
utils::write.csv(res, out, row.names = FALSE)
for (k in seq_len(nrow(res))) cat(sprintf("%-24s %s\n", res$control[k], if (res$ok[k]) "OK" else paste("FAIL; got:", res$got[k])))
if (!all(res$ok)) quit(status = 1L)
cat("PLACEMENT CONTROLS PASS\n")
