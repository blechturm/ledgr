# Cut 29, LDG-3294: the fault set and its sites on the current tree.
# Sources (decision 2): O6's CAUGHT product faults (o6/faults.csv with
# o6/sites.csv and o6/sites_cut18.csv; the FIFO faults of fifo_parity.R as
# line replacements), item 6's registered product faults (i6_probe_core.R
# ip_registered, AST edits, translated here to text sites), and the four O8
# faults (o8/sites_o8.csv); the registered controls; the worker-channel
# controls listed apart. Every product fault becomes text edits at sites in
# R/ (file, function, anchor line, new lines, where), each with the reach
# marker, and is checked against the given commit: "ok" when every edit's
# anchor occurs exactly once in its function, else "anchor_missing" (a
# re-anchor row in reanchor.csv may then supply the edit; layout changes
# alone never retire a fault). Execution condition per fault: debug off when
# it was caught with debug off, else debug on; its registered publication
# bound(s).
#
#   Rscript faults.R --repo=<worktree> --commit=<sha> --out=<dir>
# Writes <out>/faults.csv and <out>/sites.csv.
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
repo <- arg("repo"); commit <- arg("commit"); out <- arg("out")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
par <- file.path(repo, "dev", "lean_core", "parity")
ev <- file.path(par, "evidence", "ldg3292")
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
edit_env <- new.env(); sys.source(file.path(par, "loop_edits.R"), envir = edit_env)
mk <- "base::assign(\".o6_reached\", TRUE, envir = .GlobalEnv)"
site <- function(fault, edit, file, fn, at, lines, where, note = "") data.frame(fault = fault, edit = as.character(edit), file = file,
  fn = fn, at = at, lines = paste(lines, collapse = "\n"), where = where, note = note, stringsAsFactors = FALSE)

# 1. O6: loop_parity.R and plan_parity.R faults with sites; cut18 faults.
f6 <- rd(file.path(ev, "o6", "faults.csv"))
cw6 <- c("worker_lean_not_installed", "worker_record_dropped", "worker_prefold_unrecorded", "worker_record_duplicated",
         "worker_wrong_build", "worker_terminal_write")
s6 <- rbind(rd(file.path(ev, "o6", "sites.csv")), rd(file.path(ev, "o6", "sites_cut18.csv")))
caught <- f6[f6$verdict == "CAUGHT" & !f6$id %in% cw6, ]
cond <- function(detail) {
  m <- unlist(regmatches(detail, gregexpr("d[01]( b[0-9]+)?:CAUGHT|d[01] fails_parity TRUE", detail)))
  d <- unique(as.integer(substr(m, 2L, 2L)))
  b <- unique(sub("^b", "", unlist(regmatches(m, gregexpr("b[0-9]+", m)))))
  debug <- if (0L %in% d) 0L else 1L
  bm <- unlist(regmatches(m[grepl(paste0("^d", debug), m)], gregexpr("b[0-9]+", m[grepl(paste0("^d", debug), m)])))
  list(debug = debug, bounds = if (length(bm)) paste(sort(unique(sub("^b", "", bm))), collapse = "/") else "65536")
}
sites <- list(); faults <- list()
add_fault <- function(id, registry, kind, cd, note = "") faults[[length(faults) + 1L]] <<- data.frame(fault = id, registry = registry,
  kind = kind, debug = cd$debug, bounds = cd$bounds, note = note, stringsAsFactors = FALSE)
for (k in seq_len(nrow(caught))) {
  id <- caught$id[[k]]; cd <- cond(caught$detail[[k]])
  if (identical(id, "reason_levels_swapped")) { add_fault(id, caught$recorded_in[[k]], "product (value binding)", cd); next }
  if (identical(id, "hold_target_changed")) {
    add_fault(id, caught$recorded_in[[k]], "alias", cd, "retargeted by O6 to the gate variants hold_position and implicit_row_old_rule, which are in this set")
    next
  }
  if (caught$recorded_in[[k]] == "fifo_parity.R") next
  s <- s6[s6$mutation == id & s6$status %in% c("ok", "reanchored"), ]
  if (!nrow(s)) stop("no site for ", id, call. = FALSE)
  add_fault(id, caught$recorded_in[[k]], "product", cd)
  for (j in seq_len(nrow(s))) sites[[length(sites) + 1L]] <- site(id, s$edit[[j]], s$file[[j]], s$fn[[j]], s$at[[j]], s$lines[[j]], s$where[[j]])
}
# FIFO (fifo_parity.R): one line of R/lot-accounting.R replaced; the site's
# function is the one holding the line at the commit.
lot <- system2("git", c("-C", repo, "show", paste0(commit, ":R/lot-accounting.R")), stdout = TRUE)
fifo <- list(
  ordered_total_by_sum = c("total <- total - old_basis[[k]] + new_basis[[k]]",
                           "total <- book$total_cost_basis + sum(new_basis[seq_len(k)] - old_basis[seq_len(k)])"),
  no_dust_snap = c("left[abs(left) <= tol] <- 0", "left <- left"),
  swapped_fee_split = c("list(close = close_fee, open = open_fee)", "list(close = open_fee, open = close_fee)"),
  kahan_step_on_openings = c("if (consuming[[k]]) {", "if (TRUE) {"),
  merged_repeated_openings = c("block <- ledgr_lot_blocks(pos, new_run)", "block <- cumsum(new_run)"),
  last_row_refusal = c("k <- first[[1L]]", "k <- first[[length(first)]]"),
  simple_admits_over = c("lot * side < 0 & abs(lot) == quantity", "lot * side < 0 & abs(lot) <= quantity"),
  simple_close_sign = c("((price[k] - p[slot[k]]) * -s) * take", "((price[k] - p[slot[k]]) * s) * take"),
  control_simple_unrelated_error = c("((price[k] - p[slot[k]]) * -s) * take", "stop(\"control: unrelated failure\")"))
starts <- grep("^[A-Za-z_.][A-Za-z0-9_.]* <- function", lot)
for (id in names(fifo)) {
  hit <- grep(fifo[[id]][[1L]], lot, fixed = TRUE)
  if (length(hit) != 1L) stop("fifo anchor for ", id, " found ", length(hit), " times", call. = FALSE)
  fn <- sub(" <- function.*$", "", lot[[max(starts[starts <= hit])]])
  at <- lot[[hit]]
  new <- sub(fifo[[id]][[1L]], fifo[[id]][[2L]], at, fixed = TRUE)
  indent <- sub("^( *).*$", "\\1", at)
  sites[[length(sites) + 1L]] <- site(id, 1L, "R/lot-accounting.R", fn, at, c(paste0(indent, mk), new), "replace")
  if (identical(id, "control_simple_unrelated_error")) next
  r <- caught[caught$id == id, ]
  add_fault(id, "fifo_parity.R", "product", cond(r$detail))
}
# 2. Item 6 (i6_probe_core.R ip_registered, i6_bound.R --mutate): AST edits
# through the fold probe, translated to text sites at the same statements.
# batch_fault's predicate "a ledger_events append completed" read the
# probe's record; here it is "a previous batch tick ran" (a global count).
p4 <- "      last_executed <<- max(last_executed, fill$exec_ts, na.rm = TRUE)"
in_p4 <- function(id, call, dead = NULL) site(id, 2L, "R/fold-loop.R", "p4_apply", p4,
  c(p4, paste0("      if (nf == n_fill) { ", mk, "; ", if (!is.null(dead)) paste0("if (FALSE) ", dead, "; "), call, " }")), "replace")
setup <- function(id, bind) site(id, 1L, "R/fold-loop.R", "ledgr_fold_envelope_plain", "  n_committed <- 0L                   # fill events of completed P5s",
  c("  n_committed <- 0L", "  scratch <- DBI::dbConnect(duckdb::duckdb())", "  DBI::dbExecute(scratch, \"CREATE TABLE probe (value INTEGER)\")",
    if (bind) "  stmt <- DBI::dbSendStatement(scratch, \"INSERT INTO probe VALUES (?)\")"), "replace")
tick_line <- "    tick <- function() {"
i6 <- list(
  store_execute = list(setup("store_execute", FALSE), in_p4("store_execute", "DBI::dbExecute(scratch, \"INSERT INTO probe VALUES (1)\")")),
  store_bind = list(setup("store_bind", TRUE), in_p4("store_bind", "DBI::dbBind(stmt, list(7L))")),
  store_query = list(setup("store_query", FALSE), in_p4("store_query", "DBI::dbGetQuery(scratch, \"INSERT INTO probe VALUES (2) RETURNING value\")")),
  store_append = list(setup("store_append", FALSE), in_p4("store_append", "ledgr_store_append(scratch, \"probe\", data.frame(value = 1L))")),
  control_wrong_store_path = list(setup("control_wrong_store_path", TRUE),
    in_p4("control_wrong_store_path", "DBI::dbExecute(scratch, \"INSERT INTO probe VALUES (3)\")", dead = "DBI::dbBind(stmt, list(7L))")),
  write_in_loop = list(site("write_in_loop", 1L, "R/fold-loop.R", "p4_apply", p4, c(p4, paste0("      if (nf == n_fill) { ", mk,
    "; output_handler$write_fill_events(fill = fill, i = seq_len(n_fill), instrument_id = ids[fill$pos], event_seq = event_seq - n_fill, use_transaction = FALSE) }")),
    "replace")),
  hold_in_loop = list(site("hold_in_loop", 1L, "R/fold-loop.R", "p5_commit", "    hd_has_recon[[i]] <<- TRUE",
    c("    hd_has_recon[[i]] <<- TRUE", paste0("    if (i == 1L) { ", mk, "; loop_expand(1L, 1L, loop_layout(), state0$positions) }")), "replace")),
  batch_fault = list(site("batch_fault", 1L, "R/fold-loop.R", "loop_publish", tick_line,
    c(tick_line, paste0("      ", mk), "      n_tick <- base::get0(\".cut29_ticks\", envir = .GlobalEnv, ifnotfound = 0L) + 1L",
      "      base::assign(\".cut29_ticks\", n_tick, envir = .GlobalEnv)", "      if (n_tick > 1L) stop(\"lean witness: batch fault\")"), "replace",
    "the probe's 'ledger_events append completed' predicate is read as 'a previous batch tick ran'")),
  fault_before_append = list(site("fault_before_append", 1L, "R/fold-loop.R", "loop_publish", tick_line,
    c(tick_line, paste0("      ", mk), "      stop(\"lean witness: early batch fault\")"), "replace")),
  expand_whole = list(site("expand_whole", 1L, "R/fold-loop.R", "loop_publish",
    "      b <- max(a, findInterval(cs[[a]] - lay$rows[[a]] + bound, cs, checkSorted = FALSE, checkNA = FALSE))",
    c(paste0("      ", mk), "      b <- lay$np"), "replace")),
  expand_extra = list(site("expand_extra", 1L, "R/fold-loop.R", "loop_publish", "    lay <- loop_layout()",
    c("    lay <- loop_layout()", paste0("    ", mk), "    whole_run_temporary <- loop_expand(1L, lay$np, lay, state0$positions)"), "replace")),
  nonfill_block_unsplit = list(site("nonfill_block_unsplit", 1L, "R/fold-facts.R", "ledgr_facts_emit_ca", "    e <- min(last, cur + bound - 1L)",
    c(paste0("    ", mk), "    e <- last"), "replace")))
i6rec <- rd(file.path(ev, "i6", "registered_faults_d0.csv"))
for (id in names(i6)) {
  for (s in i6[[id]]) sites[[length(sites) + 1L]] <- s
  if (identical(id, "control_wrong_store_path")) next
  b <- unique(i6rec$bound[i6rec$fault == id])
  add_fault(id, "item 6 (i6_registered_faults.R)", "product", list(debug = 0L, bounds = if (length(b)) paste(sort(b), collapse = "/") else "65536"))
}
# 3. O8.
s8 <- rd(file.path(ev, "o8", "sites_o8.csv"))
for (j in seq_len(nrow(s8))) {
  sites[[length(sites) + 1L]] <- site(s8$mutation[[j]], s8$edit[[j]], s8$file[[j]], s8$fn[[j]], s8$at[[j]], s8$lines[[j]], s8$where[[j]])
}
for (id in unique(s8$mutation)) add_fault(id, "O8 (sites_o8.csv)", "product", list(debug = 0L, bounds = "65536"))
# 4. Controls (kept apart) and the worker-channel controls (listed, not run:
# their detector is the retired harness's worker channel, decision 2).
for (id in c("control_unrelated", "control_unreached")) {
  s <- s6[s6$mutation == id, ]
  for (j in seq_len(nrow(s))) sites[[length(sites) + 1L]] <- site(id, s$edit[[j]], s$file[[j]], s$fn[[j]], s$at[[j]], s$lines[[j]], s$where[[j]])
  add_fault(id, "loop_parity.R", "control", list(debug = 0L, bounds = "65536"))
}
add_fault("control_simple_unrelated_error", "fifo_parity.R", "control", list(debug = 0L, bounds = "65536"))
add_fault("control_wrong_store_path", "item 6 (i6_registered_faults.R)", "control", list(debug = 0L, bounds = "65536"))
for (id in cw6) add_fault(id, "loop_parity.R", "worker channel control", list(debug = 0L, bounds = "65536"),
  "CW-6 scenario of oracle_workers_controls.R; its detector is the harness worker channel, not a suite block")

faults <- do.call(rbind, faults); sites <- do.call(rbind, sites)
# Re-anchors on the current tree (the fault unchanged, the anchor moved):
# - the formatting-lint repair (464ea74f) spread the two growth statements
#   over several lines; each fault still corrupts the record at growth;
# - batch_fault and fault_before_append anchor in the nested `tick`.
grow_f <- "  while (facts_state$nmv + length(k) > length(mv$pulse)) mv <- lapply(mv, function(v) {"
reanchor <- rbind(
  site("moves_lost_at_growth", 1L, "R/fold-facts.R", "ledgr_facts_moved", grow_f,
    c("  cut29_grew <- facts_state$nmv + length(k) > length(mv$pulse)", grow_f), "replace",
    "lint repair 464ea74f split the one-line growth statement; the fault still blanks the last record after a growth"),
  site("moves_lost_at_growth", 2L, "R/fold-facts.R", "ledgr_facts_moved", "  r <- facts_state$nmv + seq_along(k)",
    c(paste0("  if (cut29_grew) { ", mk, "; mv$net[[facts_state$nmv]] <- NA_real_ }"), "  r <- facts_state$nmv + seq_along(k)"), "replace",
    "as edit 1"),
  site("record_lost_at_growth", 1L, "R/fold-marks.R", "ledgr_marks_add_rows", "    })",
    c("    })", paste0("    ", mk), "    xr <- lapply(xr, function(v) { v[[marks_state$nx]] <- v[[length(v)]]; v })"), "replace",
    "lint repair 464ea74f split the growth statement; the fault still overwrites the last record right after the growth"))
# The registered signal: the error pattern a detection by error must match
# ("." any error; "": none, so an error is not this fault's signal). From the
# site records (o6 sites with their re-anchor overrides, cut18, O8) and
# i6_probe_core.R ip_registered_expect; the FIFO faults register parity
# differences only.
sig_rows <- rbind(s6[, c("mutation", "error")], s8[, c("mutation", "error")])
i6_sig <- c(write_in_loop = "event_seq values must be integral and strictly increasing", batch_fault = "lean witness: batch fault",
  fault_before_append = "lean witness: early batch fault")
faults$signal <- vapply(faults$fault, function(id) {
  if (id %in% names(i6_sig)) return(i6_sig[[id]])
  e <- sig_rows$error[sig_rows$mutation == id & nzchar(sig_rows$error)]
  if (length(e)) e[[1L]] else ""
}, "")
tick_fix <- sites$fault %in% c("batch_fault", "fault_before_append")
sites$fn[tick_fix] <- "tick"
sites <- rbind(sites[!sites$fault %in% unique(reanchor$fault), ], reanchor)
# 5. Check every edit against the commit.
files <- unique(sites$file)
src <- setNames(lapply(files, function(f) system2("git", c("-C", repo, "show", paste0(commit, ":", f)), stdout = TRUE)), files)
sites$status <- vapply(seq_len(nrow(sites)), function(k) {
  e <- edit_env$lean_edit(sites$file[[k]], sites$fn[[k]], sites$at[[k]], strsplit(sites$lines[[k]], "\n", fixed = TRUE)[[1L]], sites$where[[k]], mark = FALSE)
  tryCatch({ edit_env$lean_apply_edits(src[[sites$file[[k]]]], list(e)); "ok" }, error = function(err) paste("anchor_missing:", conditionMessage(err)))
}, "")
faults$sited <- vapply(faults$fault, function(id) {
  s <- sites[sites$fault == id, ]
  if (!nrow(s)) return(if (faults$kind[faults$fault == id][[1L]] %in% c("product (value binding)", "alias", "worker channel control")) "n/a" else "no sites")
  if (all(s$status == "ok")) "ok" else "anchor_missing"
}, "")
utils::write.csv(faults, file.path(out, "faults.csv"), row.names = FALSE)
utils::write.csv(sites, file.path(out, "sites.csv"), row.names = FALSE)
cat(sprintf("%d faults (%s); %d sites, %d not anchored\n", nrow(faults), paste(names(table(faults$kind)), table(faults$kind), collapse = ", "),
            nrow(sites), sum(sites$status != "ok")))
print(sites[sites$status != "ok", c("fault", "file", "fn", "status")], row.names = FALSE)
