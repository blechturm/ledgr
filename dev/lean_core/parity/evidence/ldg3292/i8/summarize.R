# LDG-3292 item 8: reduces driver.R's cells to per-worker records and the
# gate table's results.
#
#   Rscript summarize.R --work=<driver work dir> --out=<evidence dir>
#
# A phase window runs from one worker mark to the next; its peak is the
# largest sampled private commit of that process inside the window, or at
# either boundary mark (a window shorter than the sampling interval keeps
# its boundary values). A "lifetime" figure is the process's own peak
# private commit (Windows PeakPagefileUsage) read at a mark, as in
# dev/bench/v0_2_3_cut12_prep_memory/memory.R. Cells repeat twice; a gate
# compares the larger value of each arm over repeats and processes, as
# LDG-3217's summarize.R does.

arg <- function(name) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (!length(hit)) stop("Missing --", name, "=.", call. = FALSE)
  sub(paste0("^--", name, "="), "", hit[[1L]])
}
work <- arg("work")
out <- arg("out")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
cells <- list.files(file.path(work, "cells"), full.names = TRUE)
kv <- function(f) {
  x <- utils::read.csv(f, stringsAsFactors = FALSE)
  stats::setNames(as.list(x$value), x$key)
}
num <- function(x) suppressWarnings(as.numeric(x))

workers <- list(); windows <- list(); caps <- list(); sweeps <- list(); ducks <- list(); trees <- list(); origins <- list()
for (cd in cells) {
  meta <- utils::read.csv(file.path(cd, "cell.csv"), stringsAsFactors = FALSE)
  s <- utils::read.csv(file.path(cd, "samples.csv"))
  wdirs <- list.files(cd, pattern = "^worker_[0-9]+$", full.names = TRUE)
  rep <- if (grepl("_r[0-9]+$", meta$cell)) as.integer(sub(".*_r([0-9]+)$", "\\1", meta$cell)) else NA_integer_
  key <- data.frame(cell = meta$cell, arm = meta$arm, workload = meta$workload, mode = meta$mode,
                    procs = meta$procs, workers = meta$workers, duck = meta$duck, rep = rep,
                    power_plan = meta$power_plan, driver_affinity_cpus = meta$driver_affinity_cpus,
                    foreign_r = meta$foreign_r, mean_interval_s = meta$mean_interval_s)
  # Sampled sum over every descendant at each sampling instant.
  tsum <- stats::aggregate(cbind(private_mib, wset_mib) ~ t, data = s, FUN = sum)
  for (wd in wdirs) {
    info <- kv(file.path(wd, "info.csv"))
    mk <- utils::read.csv(file.path(wd, "marks.csv"), stringsAsFactors = FALSE)
    pid <- as.numeric(info$pid)
    sp <- s[s$pid == pid, ]
    at <- function(phase, col = "peak_private_mib") {
      v <- mk[[col]][mk$phase == phase]
      if (length(v)) v[[1L]] else NA_real_
    }
    tm <- function(phase) {
      v <- mk$t[mk$phase == phase]
      if (length(v)) v[[1L]] else NA_real_
    }
    win <- function(name, from, to) {
      a <- tm(from); b <- tm(to)
      if (is.na(a) || is.na(b)) return(NULL)
      inside <- sp$private_mib[sp$t >= a & sp$t <= b]
      ws <- sp$wset_mib[sp$t >= a & sp$t <= b]
      tin <- tsum$private_mib[tsum$t >= a & tsum$t <= b]
      data.frame(window = name, from = from, to = to, seconds = round(b - a, 3), samples = length(inside),
                 start_private_mib = at(from, "private_mib"),
                 peak_private_mib = max(c(inside, at(from, "private_mib"), at(to, "private_mib"))),
                 peak_wset_mib = max(c(ws, at(from, "wset_mib"), at(to, "wset_mib"))),
                 lifetime_peak_rise_mib = at(to) - at(from),
                 tree_sum_peak_private_mib = if (length(tin)) max(tin) else NA_real_)
    }
    base <- cbind(key, worker = basename(wd), pid = pid, lib_commit = info$lib_commit, rdb_md5 = info$rdb_md5,
                  loaded_path = info$loaded_path, wd = info$wd, snapshot_hash = info$snapshot_hash, debug = info$debug)
    if (identical(meta$mode, "run") && !isTRUE(meta$duck)) {
      ob <- grep("^enter order_bad", mk$phase, value = TRUE)
      w <- rbind(
        win("preparation (run start to first strategy call)", "run start", "first strategy call"),
        win("fold (first strategy call to fold exit)", "first strategy call", "fold exit"),
        win("terminal materialization (terminal start to fold exit)", "terminal start", "fold exit"),
        win("terminal batches (terminal start to order validation call 3)", "terminal start", "enter order_bad 3"),
        win("evidence write", "enter write_run_evidence", "exit write_run_evidence"),
        win("finalization (ledgr_run_finalize)", "enter ledgr_run_finalize", "exit ledgr_run_finalize"),
        win("after fold (fold exit to ledgr_run return)", "fold exit", "run returned"),
        win("reader: fills", "run returned", "fills read"),
        win("reader: equity", "fills read", "equity read"),
        win("reader: full diagnostics", "equity read", "diagnostics read"),
        win("reader: point explanation", "diagnostics read", "explain point"),
        win("reader: history explanation", "explain point", "explain history"),
        do.call(rbind, lapply(seq_along(ob), function(i) {
          win(sprintf("store-wide order validation call %d", i), sprintf("enter order_bad %d", i), sprintf("exit order_bad %d", i))
        })))
      windows[[length(windows) + 1L]] <- cbind(base[, c("cell", "arm", "workload", "procs", "rep", "worker")], w)
      # Where the run's lifetime peak (to ledgr_run's return) was set: the
      # first mark that shows it.
      set_between <- function(last) {
        upto <- mk[seq_len(which(mk$phase == last)[[1L]]), ]
        i <- which(upto$peak_private_mib >= max(upto$peak_private_mib))[[1L]]
        paste(upto$phase[max(1L, i - 1L)], "->", upto$phase[[i]])
      }
      workers[[length(workers) + 1L]] <- cbind(base,
        preparation_peak_set_between = set_between("first strategy call"),
        process_peak_set_between = set_between("snapshot closed"),
        opened_peak_mib = at("snapshot opened"), entry_peak_mib = at("fold entry"),
        preparation_peak_mib = at("first strategy call"), run_peak_mib = at("run returned"),
        process_peak_mib = at("snapshot closed"), process_peak_wset_mib = at("snapshot closed", "peak_wset_mib"),
        run_peak_set_between = set_between("run returned"),
        run_s = num(info$run_s), diagnostics_s = num(info$diagnostics_s), diagnostic_rows = num(info$diagnostic_rows),
        diagnostics_mib = num(info$diagnostics_mib), explain_point = info$explain_point, explain_history = info$explain_history,
        n_fills = num(info$n_fills), n_equity = num(info$n_equity), final_equity = info$final_equity,
        equity_digest = info$equity_digest, fills_digest_without_fee = info$fills_digest_without_fee,
        order_bad_calls = num(info$order_bad_calls), fetch_calls = num(info$fetch_calls),
        largest_fetch_rows = num(info$largest_fetch_rows), fetched_rows = num(info$fetched_rows))
      if (file.exists(file.path(wd, "capacity.csv"))) {
        caps[[length(caps) + 1L]] <- cbind(base[, c("cell", "arm", "workload", "procs", "rep", "worker")],
                                           utils::read.csv(file.path(wd, "capacity.csv")))
      }
    }
    if (identical(meta$mode, "sweep") && !isTRUE(meta$duck)) {  # DuckDB-census cells are traced, not measured
      og <- utils::read.csv(file.path(wd, "worker_origin.csv"), stringsAsFactors = FALSE, colClasses = "character")
      if (nrow(og)) origins[[length(origins) + 1L]] <- cbind(base[, c("cell", "arm", "workload", "workers", "rep", "loaded_path", "rdb_md5")], og)
      dpid <- as.numeric(og$worker_pid)
      dpeak <- vapply(dpid, function(p) max(c(0, s$private_mib[s$pid == p])), 0)
      dwset <- vapply(dpid, function(p) max(c(0, s$wset_mib[s$pid == p])), 0)
      a <- tm("sweep start"); b <- tm("sweep returned")
      rs <- s[s$t >= a & s$t <= b & s$pid %in% c(pid, dpid), ]
      both <- if (nrow(rs)) stats::aggregate(cbind(private_mib, wset_mib) ~ t, data = rs, FUN = sum) else NULL
      sweeps[[length(sweeps) + 1L]] <- cbind(base,
        parent_peak_private_mib = at("snapshot closed"), parent_peak_wset_mib = at("snapshot closed", "peak_wset_mib"),
        daemon_peak_private_mib = paste(round(dpeak), collapse = ";"), daemon_peak_wset_mib = paste(round(dwset), collapse = ";"),
        parent_plus_daemon_peak_private_mib = if (is.null(both)) NA_real_ else max(both$private_mib),
        parent_plus_daemon_peak_wset_mib = if (is.null(both)) NA_real_ else max(both$wset_mib),
        tree_sum_peak_private_mib = max(tsum$private_mib),
        sweep_s = num(info$sweep_s), candidates = num(info$candidates), candidates_done = num(info$candidates_done),
        candidate_final_equity = info$candidate_final_equity, candidate_n_trades = info$candidate_n_trades,
        staged_invariant_bytes = num(info$staged_invariant_bytes), daemon_origins = num(info$daemon_origins),
        daemon_origin_ok = info$daemon_origin_ok)
    }
    if (isTRUE(meta$duck)) {
      ducks[[length(ducks) + 1L]] <- cbind(base[, c("cell", "arm", "workload", "mode")], utils::read.csv(file.path(wd, "duckdb.csv")))
    }
  }
  if (meta$procs > 1L) {
    wk <- lapply(wdirs, function(wd) utils::read.csv(file.path(wd, "marks.csv"), stringsAsFactors = FALSE))
    a <- min(vapply(wk, function(m) m$t[m$phase == "run start"][[1L]], 0))
    b <- max(vapply(wk, function(m) m$t[m$phase == "first strategy call"][[1L]], 0))
    trees[[length(trees) + 1L]] <- cbind(key, tree_peak_private_mib = max(tsum$private_mib),
      tree_peak_wset_mib = max(tsum$wset_mib),
      preparation_tree_peak_private_mib = max(tsum$private_mib[tsum$t >= a & tsum$t <= b]),
      tree_peak_bound_mib = sum(vapply(wk, function(m) m$peak_private_mib[m$phase == "snapshot closed"][[1L]], 0)))
  }
}
bind <- function(x) if (length(x)) do.call(rbind, x) else NULL
workers <- bind(workers); windows <- bind(windows); caps <- bind(caps); sweeps <- bind(sweeps)
ducks <- bind(ducks); trees <- bind(trees); origins <- bind(origins)
ord <- function(x, cols) x[do.call(order, unname(as.list(x[cols]))), , drop = FALSE]
utils::write.csv(ord(workers, c("workload", "procs", "arm", "rep", "worker")), file.path(out, "run_workers.csv"), row.names = FALSE)
utils::write.csv(ord(windows, c("workload", "procs", "arm", "rep", "worker")), file.path(out, "run_windows.csv"), row.names = FALSE)
utils::write.csv(ord(caps, c("workload", "procs", "rep", "worker")), file.path(out, "capacity.csv"), row.names = FALSE)
utils::write.csv(ord(sweeps, c("workers", "arm", "rep")), file.path(out, "sweeps.csv"), row.names = FALSE)
utils::write.csv(origins, file.path(out, "worker_origin.csv"), row.names = FALSE)
utils::write.csv(ducks, file.path(out, "duckdb_leftover.csv"), row.names = FALSE)
utils::write.csv(ord(trees, c("workload", "arm", "rep")), file.path(out, "tree_two_process.csv"), row.names = FALSE)
cellmeta <- bind(lapply(cells, function(cd) utils::read.csv(file.path(cd, "cell.csv"), stringsAsFactors = FALSE)))
utils::write.csv(cellmeta, file.path(out, "cells.csv"), row.names = FALSE)

# --- results ----------------------------------------------------------------
res <- list()
add <- function(gate_id, gate, workload, metric, pin, cand, criterion, verdict, note = "") {
  res[[length(res) + 1L]] <<- data.frame(gate_id = gate_id, gate = gate, workload = workload, metric = metric,
    pin = pin, candidate = cand, ratio = if (is.numeric(pin) && is.numeric(cand) && isTRUE(pin > 0)) round(cand / pin, 3) else NA_real_,
    criterion = criterion, verdict = verdict, note = note, stringsAsFactors = FALSE)
}
mx <- function(d, col) round(max(d[[col]], na.rm = TRUE), 1)
side <- function(d, a) d[d$arm == a, , drop = FALSE]
moms <- c("momentum_500x1260", "momentum_500x2520", "momentum_500x5040")

# Integrity of every cell: arm libraries, neutral working directory, plan.
integ <- all(workers$loaded_path == paste0(ifelse(workers$arm == "pin", "C:/Users/maxth/ledgr-wt/pin-lib-7f65733f",
                                                  "C:/Users/maxth/ledgr-wt/cut28-lib-final"), "/ledgr")) &&
  all(!grepl("cut28-switch", workers$wd)) && all(cellmeta$power_plan == "High performance") &&
  all(cellmeta$driver_affinity_cpus == "0-15") && length(unique(workers$rdb_md5[workers$arm == "pin"])) == 1L &&
  length(unique(workers$rdb_md5[workers$arm == "cand"])) == 1L
add("I0", "cell integrity", "all", "arm library, rdb md5, neutral wd, High performance, affinity 0-15", NA_real_, NA_real_,
    "every worker loads its arm library from a neutral directory", if (integ) "pass" else "fail")

for (p in 1:2) for (wl in moms) {
  d <- workers[workers$workload == wl & workers$procs == p, ]
  if (!nrow(d)) next
  pin <- mx(side(d, "pin"), "preparation_peak_mib"); cand <- mx(side(d, "cand"), "preparation_peak_mib")
  add(if (p == 1L) "G1" else "G2", sprintf("W3 preparation peak, %d harness process%s", p, if (p > 1L) "es" else ""), wl,
      "lifetime peak private commit at the first strategy call, MiB (max over repeats and processes)", pin, cand,
      "candidate <= pin (ratio <= 1.000); no waiver applied", if (cand <= pin) "pass" else "fail",
      paste0("per process (pin | candidate): ", paste(round(side(d, "pin")$preparation_peak_mib), collapse = "/"), " | ",
             paste(round(side(d, "cand")$preparation_peak_mib), collapse = "/"), "; peak first shown between marks: pin ",
             paste(unique(side(d, "pin")$preparation_peak_set_between), collapse = " or "), "; candidate ",
             paste(unique(side(d, "cand")$preparation_peak_set_between), collapse = " or ")))
}
for (wl in moms) {
  d <- workers[workers$workload == wl & workers$procs == 1L, ]
  if (!nrow(d)) next
  f <- function(a) { x <- side(d, a); max(x$largest_fetch_rows / x$fetched_rows) }
  add("G4", "W3 no whole-history long bar frame", wl, "largest single bar fetch / all bars fetched", round(f("pin"), 3), round(f("cand"), 3),
      "candidate < 1.000 (no single whole-history fetch)", if (f("cand") < 1) "pass" else "fail")
}
g <- function(a, wl) mx(side(workers[workers$workload == wl & workers$procs == 1L, ], a), "preparation_peak_mib")
if (all(moms %in% workers$workload)) add("G5", "history-length growth of the preparation peak", "momentum 1,260 -> 5,040", "MiB added",
    round(g("pin", moms[3]) - g("pin", moms[1]), 1), round(g("cand", moms[3]) - g("cand", moms[1]), 1),
    "reported, not bounded (W3)", "observation")
for (wl in unique(workers$workload)) {
  d <- workers[workers$workload == wl & workers$procs == 1L, ]
  add("G6", "run peak and the step that sets it", wl, "lifetime peak private commit at ledgr_run return, MiB",
      mx(side(d, "pin"), "run_peak_mib"), mx(side(d, "cand"), "run_peak_mib"), "none (observation)", "observation",
      paste0("pin set at: ", paste(unique(side(d, "pin")$run_peak_set_between), collapse = " | "),
             "; candidate set at: ", paste(unique(side(d, "cand")$run_peak_set_between), collapse = " | ")))
  add("G6", "process peak including reads", wl, "lifetime peak private commit at the end, MiB",
      mx(side(d, "pin"), "process_peak_mib"), mx(side(d, "cand"), "process_peak_mib"), "none (observation)", "observation",
      paste0("pin set at: ", paste(unique(side(d, "pin")$process_peak_set_between), collapse = " | "),
             "; candidate set at: ", paste(unique(side(d, "cand")$process_peak_set_between), collapse = " | ")))
}
if (!is.null(trees)) for (wl in moms) {
  d <- trees[trees$workload == wl, ]
  if (!nrow(d)) next
  add("G8", "preparation-phase process-tree peak, two harness processes", wl,
      "sampled sum of both processes' private commit from the first run start to the last first strategy call, MiB",
      mx(side(d, "pin"), "preparation_tree_peak_private_mib"), mx(side(d, "cand"), "preparation_tree_peak_private_mib"),
      "none (WS28 residual, measured again here)", "observation")
}
wmax <- function(wl, a, name) {
  x <- windows[windows$workload == wl & windows$procs == 1L & windows$arm == a & windows$window == name, ]
  if (nrow(x)) round(max(x$peak_private_mib), 1) else NA_real_
}
for (wl in unique(workers$workload)) {
  ob <- workers[workers$workload == wl & workers$procs == 1L, ]
  vw <- windows[windows$workload == wl & windows$procs == 1L & grepl("^store-wide order validation", windows$window), ]
  rise <- function(a) round(max(stats::aggregate(lifetime_peak_rise_mib ~ cell, data = vw[vw$arm == a, ], FUN = sum)$lifetime_peak_rise_mib), 1)
  add("G9", "LDG-3210 cold store-wide validation", wl, "lifetime peak rise inside the order-validation calls, MiB (calls per run)",
      rise("pin"), rise("cand"), "none (routed to WS9b; reduce without weakening refusal)", "observation",
      sprintf("calls per run: pin %s, candidate %s", paste(unique(side(ob, "pin")$order_bad_calls), collapse = "/"),
              paste(unique(side(ob, "cand")$order_bad_calls), collapse = "/")))
  for (nm in c("terminal batches (terminal start to order validation call 3)",
               "terminal materialization (terminal start to fold exit)", "finalization (ledgr_run_finalize)",
               "after fold (fold exit to ledgr_run return)", "reader: full diagnostics", "reader: point explanation",
               "reader: history explanation")) {
    id <- if (grepl("^reader", nm)) "G19" else if (grepl("terminal", nm)) "G17" else "G18"
    add(id, paste("D3 peak:", nm), wl, "sampled peak private commit in the window, MiB", wmax(wl, "pin", nm), wmax(wl, "cand", nm),
        "none (D3: no memory ceiling; observation)", "observation",
        if (grepl("terminal", nm)) "the pin has no terminal phase: it writes inside the loop" else "")
  }
}
if (!is.null(caps)) for (wl in unique(caps$workload)) {
  x <- caps[caps$workload == wl & caps$procs == 1L, ][1L, ]
  add("G16", "D3 capacity: used / allocated typed records at terminal start", wl, "rows", NA_real_, NA_real_,
      "none (observation)", "observation",
      sprintf("fills %d/%d, decisions %d/%d, rejections %d/%d, sizing %d/%d, pulse headers %d/%d, equity %d/%d; event capacity %d; batch row limit %d; %d terminal batches, largest %d rows / %.1f MiB; owned records %.1f MiB (fills %.1f, decisions %.1f, headers %.1f, equity %.1f)",
              x$fills_used, x$fills_allocated, x$decisions_used, x$decisions_allocated, x$rejections_used, x$rejections_allocated,
              x$sizing_used, x$sizing_allocated, x$pulse_headers_used, x$pulse_headers_allocated, x$equity_used, x$equity_allocated,
              x$event_capacity, x$batch_row_limit, x$terminal_batches, x$terminal_batch_max_rows, x$terminal_batch_max_mib,
              x$fills_mib + x$decisions_mib + x$rejections_mib + x$sizing_mib + x$headers_mib + x$equity_mib,
              x$fills_mib, x$decisions_mib, x$headers_mib, x$equity_mib))
}
if (!is.null(sweeps)) {
  for (w in sort(unique(sweeps$workers))) {
    d <- sweeps[sweeps$workers == w, ]
    for (col in c("parent_peak_private_mib", "parent_peak_wset_mib", "parent_plus_daemon_peak_private_mib")) {
      add("G14", sprintf("WS9b sweep memory, %d worker%s", w, if (w > 1L) "s" else ""), unique(d$workload), col,
          mx(side(d, "pin"), col), mx(side(d, "cand"), col), "none on portable (the 1.10 bound is H1's)", "observation",
          if (w > 1L && col == "parent_plus_daemon_peak_private_mib") paste0("daemon peaks, pin: ", paste(side(d, "pin")$daemon_peak_private_mib, collapse = " | "),
                                                    "; candidate: ", paste(side(d, "cand")$daemon_peak_private_mib, collapse = " | ")) else "")
    }
  }
  d2 <- sweeps[sweeps$workers > 1L, ]
  ok <- all(d2$daemon_origin_ok == "TRUE") && all(d2$daemon_origins == d2$workers)
  add("G14", "WS9b worker origin", unique(d2$workload), "each daemon's loaded ledgr path and rdb md5 equal its arm; no source path sent",
      NA_real_, NA_real_, "every daemon runs its arm library", if (ok) "pass" else "fail")
  outc <- unique(paste(sweeps$candidate_final_equity, sweeps$candidate_n_trades))
  add("G11", "sweep outcome agreement (sequential vs two-worker, pin vs candidate)", unique(sweeps$workload),
      "candidate final equity and trade count", NA_real_, NA_real_, "identical in every sweep cell",
      if (length(outc) == 1L && all(sweeps$candidates_done == sweeps$candidates)) "pass" else "fail", outc[[1L]])
  tr <- function(a) { x <- side(d2, a); max(x$staged_invariant_bytes / 2^20 * (x$workers - 1) / x$parent_plus_daemon_peak_private_mib) }
  add("G12", "shared-memory transport ratio", unique(d2$workload), "(workers - 1) * staged_invariant_bytes / parent-plus-daemon private commit",
      round(tr("pin"), 4), round(tr("cand"), 4), "< 0.10 keeps shared-memory transport rejected; >= 0.10 routes it to a maintainer decision",
      if (tr("cand") < 0.10) "pass (below 10%)" else "routed: maintainer decision",
      sprintf("staged invariant %.1f MiB on both arms", max(d2$staged_invariant_bytes) / 2^20))
}
if (!is.null(ducks)) for (i in seq_len(nrow(ducks))) {
  x <- ducks[i, ]
  if (x$at == "start") next
  add("G20", "DuckDB leftover objects", paste(x$workload, x$mode), x$at, NA_real_, NA_real_, "none (observation)", "observation",
      sprintf("%s: connections created %d, explicitly disconnected %d, open alive before gc %d (valid %d); drivers created %d, explicitly shut down %d, collected before this check without shutdown %d, alive before gc %d (valid %d), finalized by this gc %d",
              x$arm, x$conn_created, x$conn_explicitly_closed, x$conn_open_alive_before_gc, x$conn_valid_alive_before_gc,
              x$drv_created, x$drv_explicitly_shutdown, x$drv_collected_open_before_gc, x$drv_alive_before_gc,
              x$drv_valid_alive_before_gc, x$drv_finalized_by_this_gc))
}
# Result agreement of the run cells: per arm across repeats, and pin against
# candidate on equity and fee-free fills (the leg-fee split may differ in the
# last bit; amendment fee split).
for (wl in unique(workers$workload)) {
  d <- workers[workers$workload == wl, ]
  same <- length(unique(d$equity_digest)) == 1L && length(unique(d$fills_digest_without_fee)) == 1L
  add("I1", "run result agreement", wl, "equity and fee-free fills digests, all repeats and both arms", NA_real_, NA_real_,
      "identical", if (same) "pass" else "fail", sprintf("%d fills, final equity %s", d$n_fills[[1L]], d$final_equity[[1L]]))
}
res <- do.call(rbind, res)
utils::write.csv(res, file.path(out, "results.csv"), row.names = FALSE)
print(res[, c("gate_id", "workload", "pin", "candidate", "ratio", "verdict")], row.names = FALSE)
