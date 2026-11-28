# LDG-3286: the source and caller census for the inventory supplement. Every
# test_that block and helper function in tests/testthat is scanned for the
# subjects Cut 28 changes, taken from LDG-3285's final plan
# (evidence/ldg3285/list) rather than from failure messages:
# - deleted, merged-away, replaced and rebuilt package functions, by name;
# - merge owners, kept debug checks and moved functions, by name (their
#   direct tests may assert behaviour whose placement changes);
# - the retired controls and the live writer;
# - identity rule and store-schema literals;
# - the runner's substrate, the execution spec, the fold history service,
#   the feature fingerprint and the diagnostic writer (the holistic findings);
# - the lot kernel's internals (R132's helper mock);
# - the conditions the refusal census makes debug-only or retires.
# A block that reaches a hit only through a helper is counted through the
# helper (transitively). Output: census.csv (one row per hit block or
# helper, with its families and whether an LDG-3280 row covers it).
#   Rscript census3286.R --tree=<repository> --evidence=<dev/lean_core/parity/evidence> --out=<dir>
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
tree <- arg("tree"); ev <- arg("evidence"); out <- arg("out")
dir.create(out, showWarnings = FALSE, recursive = TRUE)
pl <- utils::read.csv(file.path(ev, "ldg3285", "list", "switch_list.csv"), stringsAsFactors = FALSE)
cen <- utils::read.csv(file.path(ev, "ldg3285", "census", "refusal_census.csv"), stringsAsFactors = FALSE)
inv <- utils::read.csv(file.path(ev, "ldg3280", "census", "inventory.csv"), stringsAsFactors = FALSE, colClasses = "character")
alt <- function(x) paste0("(?<![A-Za-z0-9_.])(", paste(gsub(".", "\\.", gsub("$", "\\$", x, fixed = TRUE), fixed = TRUE), collapse = "|"), ")(?![A-Za-z0-9_])")
names_by <- function(plans) pl$fn[pl$plan %in% plans]
# Classes and messages the census makes debug-only or retires (literal class names only).
moved_cls <- unique(unlist(strsplit(cen$class[cen$disposition %in% c("debug_only", "retired") & nzchar(cen$class)], " ")))
kept_cls <- unique(unlist(strsplit(cen$class[cen$disposition %in% c("production_unchanged", "production_moved_verbatim", "production_retained_elsewhere") & nzchar(cen$class)], " ")))
only_moved <- setdiff(moved_cls, kept_cls)   # classes no production site raises after the switch
moved_msg <- unique(substr(cen$message[cen$disposition %in% c("debug_only", "retired") & nchar(cen$message) >= 20L], 1L, 40L))
fam <- list(
  deleted = alt(names_by(c("delete", "merged_into"))),
  replaced = alt(names_by(c("replace_body", "rebuild"))),
  merge_owner = alt(names_by(c("merge_owner", "keep_debug_check", "move_keep"))),
  retired_control = "execution_mode|event_mode|db_live|audit_log|checkpoint_every|telemetry_stride|write_fill_live|ledgr_write_fill_events|\\bt_pulse\\b|telemetry_samples",
  identity_schema = "identity_rule_version|ledgr_identity_rule_version|ledgr_experiment_store_schema_version|Schema 125|\\b125L\\b|\"125\"",
  runner_substrate = "ledgr_run_fold_impl|ledgr_run_fold\\(|history_substrate\\s*=\\s*NULL",
  execution_spec = "ledgr_execution_spec\\(|ledgr_validate_execution_spec|execution\\$start_idx|spec\\$start_idx",
  history_service = "ledgr_history_substrate_bar_packet|ledgr_history_substrate_fold_reader|bar_reader|packet_reads",
  fingerprint = "feature_engine_version|ledgr_feature_engine_version",
  diagnostic_writer = "ledgr_fold_diagnostic_writer|can_encode|diagnostic_keep",
  lot_internals = "ledgr_lot_add_realized|ledgr_lot_dust|kahan|compensat",
  debug_only_conditions = if (length(only_moved)) alt(only_moved) else "(?!x)x",
  debug_only_messages = paste(gsub("([][{}()+*^$|\\\\?.])", "\\\\\\1", moved_msg), collapse = "|")
)
tdir <- file.path(tree, "tests", "testthat")
files <- list.files(tdir, pattern = "[.]R$", full.names = TRUE)
units <- list()
for (f in files) {
  ex <- parse(f, keep.source = TRUE)
  pd <- utils::getParseData(ex)
  lines <- readLines(f, warn = FALSE)
  calls <- pd[pd$token == "SYMBOL_FUNCTION_CALL" & pd$text == "test_that", ]
  for (j in seq_len(nrow(calls))) {
    p <- pd$parent[pd$id == pd$parent[pd$id == calls$id[j]]]
    node <- pd[pd$id == p, ]
    txt <- utils::getParseText(pd, p)
    ce <- tryCatch(parse(text = txt)[[1L]], error = function(e) NULL)
    title <- if (is.null(ce)) NA_character_ else tryCatch(as.character(eval(ce[[2L]], baseenv()))[1L], error = function(e) NA_character_)
    units[[length(units) + 1L]] <- data.frame(file = basename(f), test = title, kind = "block", first = node$line1, last = node$line2, stringsAsFactors = FALSE)
  }
  srs <- attr(ex, "srcref")
  for (i in seq_along(ex)) {
    e <- ex[[i]]
    if (is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=") && is.call(e[[3L]]) && identical(e[[3L]][[1L]], as.name("function"))) {
      units[[length(units) + 1L]] <- data.frame(file = basename(f), test = paste(deparse(e[[2L]]), collapse = ""), kind = "helper",
        first = srs[[i]][[1L]], last = srs[[i]][[3L]], stringsAsFactors = FALSE)
    }
  }
}
u <- do.call(rbind, units)
u <- u[!duplicated(u[c("file", "first", "kind")]), ]
src <- lapply(stats::setNames(files, basename(files)), readLines, warn = FALSE)
text_of <- function(i) { l <- src[[u$file[i]]][u$first[i]:u$last[i]]; l[!grepl("^\\s*#", l)] }
for (nm in names(fam)) u[[nm]] <- vapply(seq_len(nrow(u)), function(i) any(grepl(fam[[nm]], text_of(i), perl = TRUE)), logical(1))
for (nm in names(fam)) u[[paste0("direct_", nm)]] <- u[[nm]]
# Transitive: a unit calling a helper with a hit inherits the helper's families.
helpers <- u$test[u$kind == "helper"]
calls_helper <- lapply(seq_len(nrow(u)), function(i) {
  t <- paste(text_of(i), collapse = "\n")
  helpers[vapply(helpers, function(h) grepl(paste0("(?<![A-Za-z0-9_.])", gsub(".", "\\.", h, fixed = TRUE), "\\("), t, perl = TRUE), logical(1))]
})
for (pass in 1:4) for (i in seq_len(nrow(u))) for (h in setdiff(calls_helper[[i]], u$test[i])) {
  k <- which(u$kind == "helper" & u$test == h)
  for (nm in names(fam)) u[[nm]][i] <- u[[nm]][i] || any(u[[nm]][k])
}
u$via_helpers <- vapply(calls_helper, paste, "", collapse = " ")
u$families <- apply(u[names(fam)], 1L, function(r) paste(names(fam)[r], collapse = " "))
u$direct <- apply(u[paste0("direct_", names(fam))], 1L, function(r) paste(names(fam)[r], collapse = " "))
hit <- u[nzchar(u$families), ]
rowed <- paste(inv$file, inv$test, sep = " :: ")
hit$row_id <- vapply(seq_len(nrow(hit)), function(i) {
  k <- which(rowed == paste(hit$file[i], hit$test[i], sep = " :: ") | (hit$kind[i] == "helper" & inv$file == hit$file[i] & grepl(hit$test[i], inv$test, fixed = TRUE)))
  paste(inv$row_id[k], collapse = " ")
}, "")
helper_files <- list.files(file.path(tree, "tests", "testthat"), pattern = "^helper")
helper_rowed <- vapply(seq_len(nrow(hit)), function(i) {
  hs <- strsplit(hit$via_helpers[i], " ")[[1L]]
  any(vapply(hs, function(h) any(grepl(h, inv$test, fixed = TRUE)), logical(1)))
}, logical(1))
hit$status <- ifelse(nzchar(hit$row_id), "rowed", ifelse(!nzchar(hit$direct) & helper_rowed, "covered by a helper row", "not rowed"))
utils::write.csv(hit[, c("file", "test", "kind", "first", "last", "direct", "families", "via_helpers", "row_id", "status")], file.path(out, "census.csv"), row.names = FALSE)
print(table(hit$status, hit$kind))
cat("units", nrow(u), "; with a hit", nrow(hit), "; rowed", sum(nzchar(hit$row_id)), "; not rowed", sum(!nzchar(hit$row_id)), "\n")
for (nm in names(fam)) cat(sprintf("%-22s %4d units, %4d direct; %d direct and not rowed\n", nm, sum(hit[[nm]]), sum(hit[[paste0("direct_", nm)]]), sum(hit[[paste0("direct_", nm)]] & hit$status == "not rowed")))
