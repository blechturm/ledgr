# O6 (LDG-3292): one row per registered fault (the 139 of
# evidence/ldg3285/examined.csv: loop_parity.R, cut18_witness.R,
# fifo_parity.R, plan_parity.R) with its disposition, how it was rehosted on
# the installed candidate and its verdict, from the result files of the O6
# runs, with the maintainer decisions of amendment_ws49d applied last
# (o6/ws49d_decisions.csv). Loads no ledgr.
#
#   Rscript o6_summary.R --evidence=<evidence/ldg3292> --out=<faults.csv>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
ev <- arg("evidence")
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
ex <- rd(file.path(here, "evidence", "ldg3285", "examined.csv")); ex <- ex[ex$kind == "fault", ]
disp <- rd(file.path(here, "evidence", "ldg3285", "dispositions.csv")); disp <- disp[disp$kind == "fault", ]
gate <- rd(file.path(ev, "o6", "o6_gate_results.csv"))
for (f in c("o6_gate_results_extra.csv")) if (file.exists(file.path(ev, "o6", f))) gate <- rbind(gate, rd(file.path(ev, "o6", f)))
c18 <- rd(file.path(ev, "o6", "o6_cut18_results.csv"))
fifo <- rbind(rd(file.path(ev, "o3", "fifo_mutations_debug0.csv"))[, c("mutation", "debug", "fails_parity")],
              rd(file.path(ev, "o3", "fifo_mutations_debug1.csv"))[, c("mutation", "debug", "fails_parity")])
wc <- rbind(rd(file.path(ev, "i5", "worker_controls_d0.csv")), rd(file.path(ev, "i5", "worker_controls_d1.csv")))
worker_map <- c(worker_lean_not_installed = "fold_unobserved", worker_record_dropped = "record_dropped",
  worker_record_duplicated = "record_duplicated", worker_prefold_unrecorded = "record_dropped", worker_wrong_build = "other_lib",
  worker_terminal_write = "worker_terminal_write")
cw345 <- c("store_execute", "store_bind", "store_query", "store_append", "control_wrong_store_path", "write_in_loop", "hold_in_loop",
  "expand_whole", "expand_extra", "nonfill_block_unsplit", "batch_fault", "fault_before_append")
rows <- list()
for (k in seq_len(nrow(ex))) {
  id <- ex$id[[k]]; src <- ex$recorded_in[[k]]
  d <- disp[disp$id == id & disp$recorded_in == src, ]
  dispo <- if (nrow(d)) d$disposition[[1L]] else "not affected"
  route <- ""; verdict <- ""; detail <- ""
  if (identical(dispo, "retire_harness_only")) {
    route <- "retired harness-only (ldg3285)"; verdict <- "RETIRED"; detail <- d$replacement_witness[[1L]]
  } else if (src == "cut18_witness.R") {
    r <- c18[c18$fault == id, ]
    route <- "o6_cut18_driver.R (merged owner, O4 comparison)"
    verdict <- if (nrow(r) && all(r$verdict == "CAUGHT")) "CAUGHT" else if (nrow(r)) paste(unique(r$verdict), collapse = "/") else "NOT RUN"
    detail <- paste(sprintf("%s:%s", r$debug, r$verdict), collapse = " ")
  } else if (src == "fifo_parity.R") {
    r <- fifo[fifo$mutation == id, ]
    route <- "O3 (evidence/ldg3292/o3, fifo_parity.R on the merged kernel; another agent)"
    verdict <- if (nrow(r) && all(r$fails_parity == "TRUE")) (if (grepl("^control", id)) "CONTROL OK" else "CAUGHT") else "SEE O3"
    detail <- paste(sprintf("d%s fails_parity %s", r$debug, r$fails_parity), collapse = " ")
  } else if (src == "plan_parity.R") {
    target <- switch(id, fill_price_ulp = "fill_price_ulp", hold_target_changed = c("hold_position", "implicit_row_old_rule"),
                     reason_levels_swapped = "reason_levels_swapped")
    r <- gate[gate$mutation %in% target, ]
    route <- paste("retarget:", d$replacement_witness[[1L]])
    verdict <- if (nrow(r) && all(r$verdict == "CAUGHT")) "CAUGHT" else if (nrow(r)) paste(unique(r$verdict), collapse = "/") else "NOT RUN"
    detail <- paste(unique(sprintf("%s %s d%s:%s", r$mutation, r$workload, r$debug, r$verdict)), collapse = "; ")
  } else if (id %in% names(worker_map)) {
    r <- wc[wc$scenario == worker_map[[id]], ]
    route <- sprintf("CW-6: oracle_workers_controls.R scenario %s", worker_map[[id]])
    verdict <- if (nrow(r) == 2L && all(r$verdict == "OK")) "CAUGHT" else if (nrow(r)) paste(unique(r$verdict), collapse = "/") else "NOT RUN"
    detail <- paste(sprintf("d%s:%s", r$debug, r$verdict), collapse = " ")
  } else if (id %in% cw345) {
    route <- paste("retarget:", d$replacement_witness[[1L]], "- rehosted by item 6 (evidence/ldg3292/i6, i6_bound_controls.R); not duplicated here")
    verdict <- "ITEM 6"
  } else if (id %in% c("control_unrelated", "control_unreached")) {
    r <- gate[gate$mutation == id, ]
    expect <- if (id == "control_unrelated") "WRONG_SIGNAL" else "UNREACHED"
    route <- "negative control, o6_driver.R --extra (must not count as caught)"
    verdict <- if (nrow(r) && all(r$verdict == expect)) "CONTROL OK" else if (nrow(r)) paste(unique(r$verdict), collapse = "/") else "NOT RUN"
    detail <- paste(sprintf("%s d%s:%s", r$workload, r$debug, r$verdict), collapse = "; ")
  } else if (src == "loop_parity.R") {
    r <- gate[gate$mutation == id, ]
    route <- if (nrow(r)) "o6_driver.R (oracle comparison under the frozen acceptances)" else "not run"
    main <- r[!grepl("^extra", r$disposition), ]
    verdict <- if (!nrow(r)) "NOT RUN" else if (nrow(main) && all(main$verdict == "CAUGHT")) "CAUGHT" else paste(sort(unique(main$verdict)), collapse = "/")
    if (nzchar(verdict) && !nrow(main) && nrow(r)) verdict <- paste(sort(unique(r$verdict)), collapse = "/")
    detail <- paste(unique(sprintf("%s d%s b%s:%s%s", r$workload, r$debug, r$batch_rows, r$verdict, ifelse(grepl("^extra", r$disposition), " (extra)", ""))), collapse = "; ")
  }
  rows[[k]] <- data.frame(recorded_in = src, id = id, disposition = dispo, route = route, verdict = verdict,
    detail = substr(detail, 1, 900), stringsAsFactors = FALSE)
}
out <- do.call(rbind, rows)
# Cut 28 amendment_ws49d (1)-(4): the maintainer's decisions on the six faults
# left open, applied over the rows above (o6/ws49d_decisions.csv)
ws <- file.path(ev, "o6", "ws49d_decisions.csv")
if (file.exists(ws)) {
  dec <- rd(ws)
  for (k in seq_len(nrow(dec))) {
    i <- which(out$id == dec$id[[k]] & out$recorded_in == "loop_parity.R")
    if (length(i) != 1L) stop("ws49d decision for an unknown fault: ", dec$id[[k]], call. = FALSE)
    out$disposition[[i]] <- dec$disposition[[k]]; out$route[[i]] <- dec$route[[k]]; out$verdict[[i]] <- dec$verdict[[k]]
    out$detail[[i]] <- substr(paste0(dec$authority[[k]], ": ", dec$evidence[[k]], " (before: ", out$detail[[i]], ")"), 1, 900)
  }
}
utils::write.csv(out, arg("out"), row.names = FALSE)
print(table(out$recorded_in, out$verdict))
