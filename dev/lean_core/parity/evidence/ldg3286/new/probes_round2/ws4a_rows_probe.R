# LDG-3286 round 2 probe for R232 (D11) and R233 (D2) on today's R/ sources
# (the pin's tree; R/ is unchanged since 7f65733f). It loads only the
# top-level ws4a_* definitions of test-ws4a-carrier.R (no test block runs)
# and checks:
# R232: D11's predicate is clean on ledgr_carrier_settlement_install; the
#   proposed witness (an added non-net positions write in it) is caught; a
#   simulated LR-18 edit that wraps the shape check in a debug branch keeps
#   all three named sources as writes; a simulated edit that also drops the
#   as.numeric() coercion breaks D11's exactness check (so the gate is real).
# R233: D2's predicate is clean on the three kept members; the proposed
#   injection into ledgr_columnar_diagnostic_writer is caught.
# Exits non-zero on a failed assertion.
#   Rscript ws4a_rows_probe.R <repo>
args <- commandArgs(TRUE)
repo <- if (length(args)) args[[1L]] else "C:/Users/maxth/Documents/GitHub/ledgr"
.libPaths(c("C:/Users/maxth/ledgr-wt/pin-lib-7f65733f", .libPaths()))
suppressPackageStartupMessages(library(ledgr))
env <- new.env(parent = globalenv())
env$ledgr_test_source_root <- function(...) repo
ex <- parse(file.path(repo, "tests", "testthat", "test-ws4a-carrier.R"), keep.source = FALSE)
for (e in ex) {
  if (is.call(e) && is.symbol(e[[1L]]) && as.character(e[[1L]]) %in% c("<-", "=") && is.symbol(e[[2L]]) && startsWith(as.character(e[[2L]]), "ws4a_")) {
    eval(e, env)
  }
}
fail <- character()
check <- function(ok, what) {
  cat(sprintf("%-4s %s\n", if (isTRUE(ok)) "ok" else "FAIL", what))
  if (!isTRUE(ok)) fail <<- c(fail, what)
}
fns <- env$ws4a_sources()
si <- "ledgr_carrier_settlement_install"
src <- env$ws4a_d11_sources[names(env$ws4a_d11_sources) == si]
writes_of <- function(f) vapply(env$ws4a_assigns(f), env$ws4a_txt, "")
check(length(env$ws4a_d11_hits(fns[si])) == 0L, "R232: D11 predicate clean on settlement_install today")
check(all(src %in% writes_of(fns[[si]])), "R232: the three named sources are writes today")
check(length(env$ws4a_d11_hits(list(ledgr_carrier_settlement_install = env$ws4a_inject(fns[[si]], "fold_state$positions <- planned")))) > 0L,
  "R232 witness: an added non-net positions write in settlement_install is caught")
# Simulated LR-18 edit: the shape check moves into if (.ledgr_debug) { ... }.
f <- fns[[si]]
b <- as.list(f[[3L]])
k <- which(vapply(b, function(s) is.call(s) && identical(s[[1L]], as.name("if")) && grepl("is.double", paste(deparse(s[[2L]]), collapse = "")), logical(1)))
check(length(k) == 1L, "R232: located the shape check statement")
b[[k]] <- call("if", as.name(".ledgr_debug"), b[[k]])
f_debug <- f; f_debug[[3L]] <- as.call(b)
check(all(src %in% writes_of(f_debug)) && length(env$ws4a_d11_hits(list(ledgr_carrier_settlement_install = f_debug))) == 0L,
  "R232: with the check in a debug branch, the three sources stay writes and the predicate stays clean")
b2 <- b[!vapply(b, function(s) identical(paste(deparse(s), collapse = ""), "positions <- as.numeric(positions)"), logical(1))]
f_drop <- f; f_drop[[3L]] <- as.call(b2)
check(!all(src %in% writes_of(f_drop)), "R232 gate: dropping the as.numeric() coercion breaks D11's exactness check")
kept <- c("ledgr_output_handler", "ledgr_output_sink_memory", "ledgr_columnar_diagnostic_writer")
check(all(kept %in% names(fns)), "R233: the three kept members are parsed")
check(length(env$ws4a_d2_hits(fns[kept])) == 0L, "R233: D2 predicate clean on the kept members today")
check(length(env$ws4a_d2_hits(env$ws4a_inject_into(fns, "ledgr_columnar_diagnostic_writer", "pending <- c(pending, list(rows))"))) > 0L,
  "R233 witness: the injection into ledgr_columnar_diagnostic_writer is caught")
check(length(env$ws4a_d2_hits(env$ws4a_inject_into(fns, "ledgr_output_handler", "pending <- c(pending, list(rows))"))) > 0L,
  "R233: the same injection into ledgr_output_handler is caught (the kept handler stays covered)")
# R231: D9's scan applied to the candidate terminal transfer in dev/lean_core
# (lean names; ledgr_facts_emit and ledgr_fold_envelope_plain/loop_publish
# after the switch). Records the current hits (the allow-list Cut 28 must
# re-derive) and shows the proposed witness is caught there.
checker <- new.env(parent = baseenv())
sys.source(file.path(repo, "tools", "check-fold-phase-contract.R"), envir = checker)
lean <- checker$ledgr_fold_phase_function_sources(file.path(repo, "dev", "lean_core", c("facts.R", "loop.R")))
# The parser returns top-level functions; the closure is taken from the
# envelope's body the way ws4a_publication takes handler closures.
cl <- Filter(function(a) identical(env$ws4a_txt(a[[2L]]), "lean_loop_publish") && is.call(a[[3L]]) &&
  identical(a[[3L]][[1L]], as.name("function")), env$ws4a_assigns(lean$lean_fold_envelope_plain))
if (length(cl) == 1L) lean[["lean_fold_envelope_plain/lean_loop_publish"]] <- cl[[1L]][[3L]]
tt <- intersect(c("lean_facts_emit", "lean_fold_envelope_plain/lean_loop_publish"), names(lean))
cat("R231 terminal-transfer entries parsed:", paste(tt, collapse = ", "), "\n")
check(length(tt) == 2L, "R231: lean_facts_emit and lean_fold_envelope_plain/lean_loop_publish are parsed by the D9 parser")
if (length(tt) == 2L) {
  h <- env$ws4a_d9_hits(lean[tt])
  cat("R231 current D9 hits on the candidate transfer (", length(h), "):\n", paste0("  ", h, "\n"), sep = "")
  inj <- env$ws4a_d9_hits(env$ws4a_inject_into(lean, "lean_facts_emit",
    "staged <- lapply(seq_along(rows), function(k) list(qty = qty[[k]], fee = fee[[k]]))"))
  check(length(setdiff(inj, h)) > 0L, "R231 witness: a per-fill list built in the transfer is caught beyond the current hits")
  check(length(h) > 0L, "R231: the candidate transfer has batch-level list hits, so the allow-list must be re-derived (maintainer)")
}
if (length(fail)) { cat("FAILED:", length(fail), "\n"); quit(status = 1L) }
cat("all assertions hold\n")
