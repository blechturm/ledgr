# LDG-3292 item 6: one table of every proof family's outcome per debug mode,
# from the evidence the drivers wrote (no ledgr loaded).
#
#   Rscript i6_summary.R --evidence=<evidence/ldg3292/i6> --out=<csv>
#
# Also compares each batch-one and normal-bound workload's parent fold
# entries with LDG-3283's frozen lean fold count (loop_freeze.csv and its
# changes) where the frozen row records no refusal and no backstop: the pin
# arm's harness count is informational (an inert-mode row counted no fold).
local({
  argv <- commandArgs(TRUE)
  a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  assign("sm", list(ev = a("evidence"), out = a("out")), globalenv())
})
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
rd <- function(f) if (file.exists(f)) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = c("NA")) else NULL
rows <- list()
add <- function(family, proof, debug, result, detail) rows[[length(rows) + 1L]] <<- data.frame(family = family, proof = proof,
  debug = debug, result = result, detail = detail, stringsAsFactors = FALSE)
pc <- rd(file.path(sm$ev, "prep_check.csv"))
if (!is.null(pc)) for (d in 0:1) {
  x <- pc[pc$debug == d, ]
  add("preparation", "boundary/refusal, hydration chunk (8, 12, run) and mutations", d, if (all(x$ok)) "PASS" else "FAIL",
      sprintf("%d runs (%d parity, %d mutations caught), all matching LDG-3283's records: %s", nrow(x), sum(x$mutation == "none"),
              sum(x$verdict == "caught"), all(x$matches_record)))
}
for (d in 0:1) {
  x <- rd(file.path(sm$ev, sprintf("prep_digests_debug%d.csv", d)))
  if (!is.null(x)) add("preparation", "history-read digest streams", d, if (all(x$verdict == "identical")) "PASS" else "FAIL",
    sprintf("%s reads over %d workloads identical to the pin's streams; manifest rows match: %s", sum(x$reads), nrow(x), all(x$manifest_match)))
  e <- file.path(sm$ev, sprintf("prep_edges_d%d.csv", d))
  if (file.exists(e)) add("preparation", "edge events (fixture inputs only; loads no ledgr)", d,
    if (identical(gsub("\r", "", readLines(e)), gsub("\r", "", readLines(file.path(here, "evidence", "prep_edges.csv"))))) "PASS" else "FAIL",
    "identical to evidence/prep_edges.csv")
}
fz <- utils::read.csv(file.path(here, "loop_freeze.csv"), stringsAsFactors = FALSE, na.strings = character(), colClasses = c(refused = "character", backstop = "character"))
ch <- utils::read.csv(file.path(here, "loop_freeze_changes.csv"), stringsAsFactors = FALSE, na.strings = character(), colClasses = c(refused = "character", backstop = "character"))
for (i in seq_len(nrow(ch))) {
  k <- which(fz$mode == ch$mode[[i]] & fz$workload == ch$workload[[i]] & fz$debug == ch$debug[[i]])
  if (ch$action[[i]] == "update" && length(k) == 1L) fz[k, c("lean_folds", "refused", "backstop")] <- ch[i, c("lean_folds", "refused", "backstop")]
  if (ch$action[[i]] == "add" && length(k) == 0L) fz <- rbind(fz, ch[i, names(fz)])
}
freeze_rows <- list()
for (arm in c("batch1", "normal", "bound8", "plan", "extra")) for (d in 0:1) {
  p <- rd(file.path(sm$ev, sprintf("points_%s_debug%d.csv", arm, d)))
  k <- rd(file.path(sm$ev, sprintf("check_%s_d%d.csv", arm, d)))
  if (is.null(p)) next
  st <- if (is.null(k)) "no check" else paste(names(table(k$status)), table(k$status), collapse = ", ")
  ok <- all(p$verdict == "OK") && !is.null(k) && !any(k$status == "FAIL")
  add(if (arm %in% c("plan", "extra")) "planner" else "batch bound", arm, d, if (ok) "PASS" else "FAIL",
      sprintf("%d workloads, %d point rows OK; oracle: %s; max range %d, max store append %d, oversized pulses %d, workers %d%s",
              nrow(p), sum(p$verdict == "OK"), st, max(p$max_range_pulses, na.rm = TRUE), max(p$max_append_rows, na.rm = TRUE),
              sum(p$oversized_pulses, na.rm = TRUE), sum(nzchar(p$workers %||% "") & !is.na(p$workers)),
              if (arm %in% c("plan", "extra")) sprintf("; planner calls: min %d", min(p$plan_calls, na.rm = TRUE)) else ""))
  if (arm %in% c("batch1", "normal")) {
    mode <- if (arm == "batch1") "batch1" else "inert"
    f <- fz[fz$mode == mode & fz$debug == d, ]
    m <- merge(p[, c("workload", "entries")], f[, c("workload", "lean_folds", "refused", "backstop")], by = "workload", all.x = TRUE)
    m$arm <- arm; m$debug <- d
    freeze_rows[[length(freeze_rows) + 1L]] <- m
  }
}
for (d in 0:1) {
  g <- rd(file.path(sm$ev, sprintf("growth_d%d.csv", d)))
  if (!is.null(g)) add("growth", "rejection record growth, used prefix, ordering, against the pin", d, if (all(g$ok)) "PASS" else "FAIL",
    paste(g$detail, collapse = " | "))
  g2 <- rd(file.path(sm$ev, sprintf("growth_control_d%d.csv", d)))
  g3 <- rd(file.path(sm$ev, sprintf("growth_control_oracle_d%d.csv", d)))
  if (!is.null(g2)) add("growth", "control rejection_order_swapped_at_growth", d,
    if (!g2$ok[g2$check == "against_pin"] && !is.null(g3) && any(g3$status == "FAIL")) "CAUGHT" else "MISSED",
    sprintf("%s; oracle: %s", g2$detail[g2$check == "against_pin"], if (is.null(g3)) "no check" else paste(names(table(g3$status)), table(g3$status), collapse = ", ")))
  c1 <- rd(file.path(sm$ev, sprintf("controls_d%d.csv", d)))
  if (!is.null(c1)) add("batch bound", "controls and terminal faults", d, if (all(c1$verdict == "CAUGHT")) "PASS" else "FAIL",
    sprintf("%d of %d CAUGHT: %s", sum(c1$verdict == "CAUGHT"), nrow(c1), paste(unique(c1$control), collapse = ", ")))
  x <- rd(file.path(sm$ev, sprintf("dispatch_d%d.csv", d)))
  if (!is.null(x)) add("dispatch", "state view fast path", d, if (all(x$ok) && all(x$same_side_as_record)) "PASS" else "FAIL",
    sprintf("%d case/branch rows ok; workload fast-side calls %s (recorded %s)", sum(x$ok), paste(x$calls[x$branch == "state_view:fast" & !grepl("^(direct|outside)", x$case)], collapse = "/"),
            paste(x$recorded_calls[x$branch == "state_view:fast" & !grepl("^(direct|outside)", x$case)], collapse = "/")))
}
out <- do.call(rbind, rows)
utils::write.csv(out, sm$out, row.names = FALSE)
print(out[, c("family", "proof", "debug", "result")], right = FALSE, row.names = FALSE)
if (length(freeze_rows)) {
  fr <- do.call(rbind, freeze_rows)
  fr$comparable <- !is.na(fr$lean_folds) & fr$refused == "" & fr$backstop == ""
  fr$same <- fr$comparable & fr$entries == fr$lean_folds
  utils::write.csv(fr, sub("[.]csv$", "_freeze_entries.csv", sm$out), row.names = FALSE)
  cat(sprintf("fold entries against the frozen lean fold count: %d comparable rows, %d equal\n", sum(fr$comparable), sum(fr$same)))
}
