# LDG-3285: the examined population for the harness-case dispositions. Lists
# every recorded gate workload and cut18 case (the LDG-3282 manifest) and
# every registered fault (loop_parity.R's loop_mutations, cut18_witness.R's
# cut18_witness_mutations, fifo_parity.R's mutations, plan_parity.R's
# mutation switch), marks those dispositions.csv names as affected and gives
# the reason for the rest. Fails if a disposition names nothing in the
# population, or matches it twice. Loads no ledgr.
#
#   Rscript examined_build.R [--out=<csv>]   (default: examined.csv beside this script)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(n, d) { v <- grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
out <- arg("out", file.path(here, "examined.csv"))
parity <- normalizePath(file.path(here, "..", ".."), winslash = "/")
m3282 <- file.path(parity, "evidence", "ldg3282")
rec <- utils::read.csv(file.path(m3282, "oracle_records.csv"), stringsAsFactors = FALSE)
tab <- utils::read.csv(file.path(m3282, "oracle_tables.csv"), stringsAsFactors = FALSE, na.strings = "NA")
disp <- utils::read.csv(file.path(here, "dispositions.csv"), stringsAsFactors = FALSE, colClasses = "character", na.strings = character())

# --- the population ---------------------------------------------------------------
top_list_names <- function(file, var) {
  for (e in parse(file.path(parity, file), keep.source = FALSE)) {
    if (is.call(e) && identical(e[[1L]], as.name("<-")) && identical(e[[2L]], as.name(var))) return(names(as.list(e[[3L]]))[-1L])
  }
  stop("no ", var, " in ", file)
}
cut18_faults <- function() {
  ex <- parse(file.path(parity, "cut18_witness.R"), keep.source = FALSE)
  n <- character()
  for (e in ex) if (is.call(e) && identical(e[[1L]], as.name("<-"))) {
    lhs <- e[[2L]]
    if (identical(lhs, as.name("cut18_witness_mutations"))) n <- c(n, names(as.list(e[[3L]]))[-1L])
    if (is.call(lhs) && identical(lhs[[1L]], as.name("$")) && identical(lhs[[2L]], as.name("cut18_witness_mutations"))) n <- c(n, as.character(lhs[[3L]]))
  }
  n
}
fifo_faults <- function() {
  for (e in parse(file.path(parity, "fifo_parity.R"), keep.source = FALSE)) {
    if (is.call(e) && identical(e[[1L]], as.name("<-")) && identical(e[[2L]], as.name("mutations"))) return(names(as.list(e[[3L]]))[-1L])
  }
  stop("no mutations in fifo_parity.R")
}
plan_faults <- function() {
  src <- readLines(file.path(parity, "plan_parity.R"), warn = FALSE)
  a <- grep("^switch[(]mutation,", src)
  b <- a + grep("^[)]", src[(a + 1L):length(src)])[[1L]]
  n <- sub("^  ([a-z_]+) = .*", "\\1", grep("^  [a-z_]+ = ", src[a:b], value = TRUE))
  setdiff(n, "none")
}
a0 <- c("avail_acquisition", "avail_incomplete", "avail_terminal_resume", "dense_cost", "dense_dividend_state",
        "dense_risk_features", "failures", "walk_forward")
workload_file <- function(id) {
  if (id %in% a0) return("dev/bench/v0_2_3_output_freeze/fixtures.R")
  if (grepl("^(crossover_|fill_heavy_|momentum_|prep_fixture$)", id)) return("loop_parity.R")
  pre <- c(s2_ = "loop_workloads_slice2.R", s3_ = "loop_workloads_slice3.R", s4_ = "loop_workloads_slice4.R",
           s5_ = "loop_workloads_slice5.R", ovf_ = "loop_workloads_overflow.R", fe_ = "loop_workloads_features.R")
  for (p in names(pre)) if (startsWith(id, p)) return(pre[[p]])
  "loop_workloads.R"
}
pop <- rbind(
  data.frame(kind = "workload", id = rec$key[rec$kind == "gate"], stringsAsFactors = FALSE),
  data.frame(kind = "case", id = tab$path[tab$kind == "cut18"], stringsAsFactors = FALSE),
  data.frame(kind = "fault", id = top_list_names("loop_parity.R", "loop_mutations"), stringsAsFactors = FALSE),
  data.frame(kind = "fault", id = cut18_faults(), stringsAsFactors = FALSE),
  data.frame(kind = "fault", id = fifo_faults(), stringsAsFactors = FALSE),
  data.frame(kind = "fault", id = plan_faults(), stringsAsFactors = FALSE))
pop$recorded_in <- c(vapply(pop$id[pop$kind == "workload"], workload_file, ""),
                     rep("cut18_witness.R", sum(pop$kind == "case")),
                     rep(c("loop_parity.R", "cut18_witness.R", "fifo_parity.R", "plan_parity.R"),
                         c(length(top_list_names("loop_parity.R", "loop_mutations")), length(cut18_faults()), length(fifo_faults()), length(plan_faults()))))
# every workload id appears in its file (the s4_wrap_ names are built in a loop)
for (i in which(pop$kind == "workload" & !startsWith(pop$id, "s4_wrap_"))) {
  f <- pop$recorded_in[[i]]
  path <- if (startsWith(f, "dev/")) file.path(parity, "..", "..", "..", f) else file.path(parity, f)
  if (!any(grepl(pop$id[[i]], readLines(path, warn = FALSE), fixed = TRUE))) stop("workload ", pop$id[[i]], " not found in ", f)
}

# --- not affected: the reasons ------------------------------------------------------
reason <- rep("", nrow(pop))
w <- pop$kind == "workload"
reason[w] <- "Public callable (ledgr exports and the A0 or gate helpers); no harness hook, seam, debug comparator or retired control. Compared on the switched package by O1 with only the enumerated global differences."
workers <- c("witness_sweep_workers", "s5_workers_sizing", "s5_workers_missing", "s5_workers_facts", "s5_workers_dividend",
             "s5_workers_consecutive", "s5_workers_failing", "s5_workers_compiled_refused", "s5_walk_forward_workers",
             "fe_bar_native", "fe_declared", a0)
reason[w & pop$id %in% workers] <- paste(reason[w & pop$id %in% workers], "Its worker or sweep_w2 paths need the worker observation the LDG-3292 positive runner rehosts (CW-6); the outputs themselves are public.")
spec <- list(
  s5_restart_running = "Counts fold entries by rebinding ledgr_fold_envelope (s5_count_folds): the switched envelope through the decision-3 name map.",
  s5_reopen_incomplete = "Counts fold entries by rebinding ledgr_fold_envelope; its route table is the count: the switched envelope through the name map.",
  s5_recover_completion = "Counts fold entries and injects a ledgr_run_finalize fault by rebinding kept package functions; the envelope through the name map.",
  witness_zero_pulses = "Calls the envelope and ledgr_validate_execution_spec directly: through the name map. If holistic A H6 drops a spec field the workload assigns, the callable follows the removal; the record is unchanged.",
  s5_compiled_missing_native = "Rebinds ledgr_cpp_spot_fifo_batch, kept inert (Cut 27 decision 10).",
  s3_tail_gap = "Calls the window entry and ledgr_history_substrate_for_experiment, kept as the one preparation function (Cut 28 decision 7).",
  s4_wrap_drain_run = "Rebinds ledgr_fold_envelope to wrap append_event_rows: the switched envelope through the name map; natural room, no prefix observer.")
for (n in c("s4_wrap_plan_p1_run", "s4_wrap_plan_p1_eq_run", "s4_wrap_plan_p5_run", "s4_wrap_plan_p5_eq_run")) spec[[n]] <- spec$s4_wrap_drain_run
for (n in names(spec)) reason[w & pop$id == n] <- spec[[n]]
k <- pop$kind == "case"
reason[k] <- "Product callable merged into or moved to its package owner (deletion-readiness seed v2 Section 4, addendum 1, LDG-3288). O4 retargets the call through the decision-3 name map and compares it with cut18_pin.rds."
sel <- k & pop$id %in% c("R1|steps_unsupported_type", "R2|steps_foreign_resolver")
reason[sel] <- paste(reason[sel], "It records a step extractor's decline (NULL); if the merged owner keeps no callable extractor, see README Q4.")
f <- pop$kind == "fault"
reason[f & pop$recorded_in == "loop_parity.R"] <- "Mutation site in lean code that moves into R/ (name map); its detector is the oracle comparison or a retained property check, at the default bound. O6 rehosts it unchanged."
reason[f & pop$recorded_in == "cut18_witness.R"] <- "Mutation site in a lean function merged into its package owner (LDG-3288): re-anchored there; detected by the O4 comparison with cut18_pin.rds."
reason[f & pop$recorded_in == "fifo_parity.R"] <- "Mutation site in fifo.R, which becomes the one lot kernel (Cut 28 decision 6); fifo_parity.R on the recorded captures detects it (O3)."
sel <- f & pop$recorded_in == "fifo_parity.R" & grepl("simple", pop$id)
reason[sel] <- paste(reason[sel], "Its reach signal is the simple-path self-check inside the kernel, not a second package implementation.")
reason[f & pop$recorded_in == "loop_parity.R" & startsWith(pop$id, "control_")] <- "Negative control on lean code that moves into R/; rehosted by O6 with its expected verdict."

# --- join with the dispositions -----------------------------------------------------
pkey <- paste(pop$kind, ifelse(pop$kind == "fault", pop$recorded_in, ""), pop$id)
dkey <- paste(disp$kind, ifelse(disp$kind == "fault", disp$recorded_in, ""), disp$id)
if (anyDuplicated(pkey)) stop("duplicate population member: ", pkey[duplicated(pkey)][[1L]])
if (anyDuplicated(dkey)) stop("duplicate disposition: ", dkey[duplicated(dkey)][[1L]])
if (length(bad <- setdiff(dkey, pkey))) stop("dispositions outside the population: ", paste(bad, collapse = "; "))
for (j in which(disp$kind == "workload")) {
  if (!identical(disp$recorded_in[[j]], pop$recorded_in[pkey == dkey[[j]]])) stop("recorded_in differs for ", disp$id[[j]])
}
hit <- match(pkey, dkey)
pop$affected <- ifelse(is.na(hit), "no", "yes")
pop$disposition <- ifelse(is.na(hit), "", disp$disposition[hit])
pop$reason <- ifelse(is.na(hit), reason, paste("Harness subject or callable retires; see dispositions.csv:", disp$subject[hit]))
if (any(!nzchar(pop$reason))) stop("no reason for: ", paste(pop$id[!nzchar(pop$reason)], collapse = ", "))
utils::write.csv(pop[, c("kind", "id", "recorded_in", "affected", "disposition", "reason")], out, row.names = FALSE)
tally <- table(pop$kind, ifelse(pop$affected == "yes", pop$disposition, "not affected"))
print(tally)
cat(sprintf("examined %d (workloads %d, cases %d, faults %d); affected %d\n", nrow(pop), sum(pop$kind == "workload"),
            sum(pop$kind == "case"), sum(pop$kind == "fault"), sum(pop$affected == "yes")))
if ("ledgr" %in% loadedNamespaces()) stop("examined_build.R loaded ledgr")
