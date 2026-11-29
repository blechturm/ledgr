# O6 (LDG-3292, its fourth acceptance item): rehosts the registered gate
# mutations whose intended detector is the oracle comparison ("differ") on
# the installed candidate. One driver; each (mutation, debug, bound) group of
# the variant manifest (loop_variants.csv with loop_variant_changes.csv;
# rows whose mutation ldg3285/dispositions.csv retires harness-only are not
# run) runs oracle_candidate.R in a child process with --mutation (and
# --bound below 65536), on the group's workloads; the outputs are compared
# with the records by oracle_check.R on that subset under the frozen
# acceptances (o1/accepted.csv). Per workload:
#   reached   the mutation's marker ran (parent or a worker);
#   detected  oracle_check.R fails on the workload;
#   signal    the variant's own predicates (loop_parity.R): every condition
#             message new against the record matches `error` (none may be
#             new when it has none); one failing table matches `tables`;
#   verdict   CAUGHT (reached, detected, signal), UNREACHED, MISSED (reached,
#             not detected), WRONG_SIGNAL (detected another way).
# A mutation is caught when every one of its rows is CAUGHT, as the variant
# runner required. Controls, per debug mode and bound used: the candidate
# with no mutation at that bound (--bound only) on the same workloads must
# PASS. Mutations whose edits are not all sited (sites.csv) are listed
# UNSITED, with their sites' status.
#
#   Rscript o6_driver.R --lib=<library> --records=<pin outcomes> --commit=<sha>
#     --work=<dir outside the repository> --evidence=<evidence/ldg3292/o6>
#     [--mutations=<a,b>] [--extra=<mutation:workload:debug:bound,...>]
local({
  argv <- commandArgs(TRUE)
  arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("dv", list(here = here, lib = arg("lib"), records = arg("records"), commit = arg("commit"), repo = arg("repo", normalizePath(file.path(here, "..", "..", ".."), winslash = "/")), work = arg("work"),
                    evidence = arg("evidence"), only = arg("mutations", ""), extra = arg("extra", "")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
key <- function(x) paste(x$mutation, x$workload, x$debug, x$batch_rows, sep = "|")
man <- rd(file.path(dv$here, "loop_variants.csv")); ch <- rd(file.path(dv$here, "loop_variant_changes.csv"))
man <- man[!key(man) %in% key(ch[ch$action == "retire", ]), ]
man <- rbind(man, ch[ch$action == "add", names(man)])
disp <- rd(file.path(dv$here, "evidence", "ldg3285", "dispositions.csv"))
fd <- disp[disp$kind == "fault" & disp$recorded_in == "loop_parity.R", ]
man$disposition <- fd$disposition[match(man$mutation, fd$id)]
man$disposition[is.na(man$disposition)] <- "unaffected"
sites <- rd(file.path(dv$evidence, "sites.csv"))
sited <- tapply(sites$status, sites$mutation, function(s) all(s %in% c("ok", "reanchored")))
run <- man[man$disposition != "retire_harness_only" & man$expect == "differ", ]
if (nzchar(dv$only)) run <- run[run$mutation %in% strsplit(dv$only, ",")[[1L]], ]
# --extra=<mutation:workload:debug:bound,...>: rows beyond the manifest (a
# registered fault at another debug setting), reported with disposition
# "extra:<the fault's disposition>".
if (nzchar(dv$extra)) {
  ex <- do.call(rbind, lapply(strsplit(strsplit(dv$extra, ",")[[1L]], ":", fixed = TRUE), function(p)
    data.frame(mutation = p[[1L]], workload = p[[2L]], debug = p[[3L]], batch_rows = p[[4L]], expect = "differ", stringsAsFactors = FALSE)))
  ex$disposition <- paste0("extra:", fd$disposition[match(ex$mutation, fd$id)])
  ex$disposition[ex$disposition == "extra:NA"] <- "extra:unaffected"
  run <- rbind(if (nzchar(dv$only)) run else run[0, ], ex[, names(run)])
}
# value-binding faults (o6_mutate.R) have no edit sites; their reach is read
# from the record (CW-12: a rejection carrying one of the swapped levels)
value_faults <- "reason_levels_swapped"
unsited <- unique(run$mutation[!run$mutation %in% c(names(sited)[sited], value_faults)])
run <- run[run$mutation %in% c(names(sited)[sited], value_faults), ]
dir.create(dv$work, recursive = TRUE, showWarnings = FALSE)
dir.create(dv$evidence, recursive = TRUE, showWarnings = FALSE)
accepted <- file.path(dirname(dv$evidence), "o1", "accepted.csv")
manifest <- file.path(dv$here, "evidence", "ldg3282")
rec <- utils::read.csv(file.path(manifest, "oracle_records.csv"), stringsAsFactors = FALSE)
tab <- utils::read.csv(file.path(manifest, "oracle_tables.csv"), stringsAsFactors = FALSE, na.strings = "NA", colClasses = "character")
acc <- rd(accepted)

candidate <- function(dir, d, workloads, mutation = "", bound = "") {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  Sys.setenv(LEDGR_INTERNAL_DEBUG = d)
  on.exit(Sys.unsetenv("LEDGR_INTERNAL_DEBUG"))
  suppressWarnings(system2(rscript, c(file.path(dv$here, "oracle_candidate.R"), paste0("--lib=", dv$lib), paste0("--out=", dir),
    paste0("--workloads=", paste(workloads, collapse = ",")), paste0("--commit=", dv$commit), paste0("--repo=", dv$repo),
    if (nzchar(mutation)) paste0("--mutation=", mutation), if (nzchar(bound)) paste0("--bound=", bound)),
    stdout = file.path(dir, "candidate.log"), stderr = file.path(dir, "candidate.log")))
}
# oracle_check.R on the candidate's workload subset (records, manifest rows
# and acceptance rows of those workloads only).
check_subset <- function(dir) {
  ids <- sub("_lean[.]rds$", "", list.files(file.path(dir, "gate"), pattern = "_lean[.]rds$"))
  s <- file.path(dir, "subset")
  dir.create(file.path(s, "records", "gate"), recursive = TRUE, showWarnings = FALSE)
  dir.create(file.path(s, "manifest"), showWarnings = FALSE)
  r <- rec[rec$kind == "gate" & rec$key %in% ids, ]
  stopifnot(nrow(r) == length(ids))
  for (f in r$file) file.copy(file.path(dv$records, f), file.path(s, "records", f), overwrite = TRUE)
  Sys.chmod(list.files(file.path(s, "records"), recursive = TRUE, full.names = TRUE), "0666")
  utils::write.csv(r, file.path(s, "manifest", "oracle_records.csv"), row.names = FALSE)
  utils::write.csv(tab[tab$kind == "gate" & tab$key %in% ids, ], file.path(s, "manifest", "oracle_tables.csv"), row.names = FALSE)
  utils::write.csv(acc[acc$key %in% ids, ], file.path(s, "accepted.csv"), row.names = FALSE)
  out <- file.path(dir, "check.csv")
  st <- suppressWarnings(system2(rscript, c(file.path(dv$here, "oracle_check.R"), paste0("--records=", file.path(s, "records")),
    paste0("--manifest=", file.path(s, "manifest")), paste0("--candidate=", dir), paste0("--accepted=", file.path(s, "accepted.csv")),
    paste0("--out=", out)), stdout = file.path(dir, "check.log"), stderr = file.path(dir, "check.log")))
  res <- tryCatch(utils::read.csv(out, stringsAsFactors = FALSE), error = function(e)
    data.frame(kind = character(), key = character(), path = character(), table = character(), status = character()))
  list(status = st, res = res)
}
# condition messages: run_conditions/condition rows, run and sweep error
# messages, parents and escaped errors (diagnostic detail is data, not a condition)
msg_cols <- c("message", "error_msg", "parent_message")
messages <- function(x) {
  out <- character()
  walk <- function(v) {
    if (is.data.frame(v)) { for (cn in intersect(names(v), msg_cols)) out <<- c(out, as.character(v[[cn]])) }
    else if (is.list(v)) { for (k in seq_along(v)) { if (identical(names(v)[k], "message") && is.character(v[[k]])) out <<- c(out, v[[k]]) else walk(v[[k]]) } }
  }
  walk(x)
  unique(out[!is.na(out) & nzchar(out)])
}

reg_src <- file.path(dv$here, "loop_parity.R")
pattern <- function(m, field) { s <- sites[sites$mutation == m, field]; if (length(s)) s[[1L]] else "" }
rows <- list(); controls <- list()
groups <- split(run, paste(run$mutation, run$debug, run$batch_rows, sep = "|"))
bounds <- unique(run[, c("debug", "batch_rows")])
for (k in seq_len(nrow(bounds))) {
  d <- bounds$debug[[k]]; b <- bounds$batch_rows[[k]]
  ws <- unique(run$workload[run$debug == d & run$batch_rows == b])
  dir <- file.path(dv$work, sprintf("control_d%s_b%s", d, b))
  st <- candidate(dir, d, ws, bound = if (b != "65536") b else "")
  ck <- check_subset(dir)
  controls[[length(controls) + 1L]] <- data.frame(debug = d, batch_rows = b, workloads = length(ws), candidate_exit = st,
    check_exit = ck$status, verdict = if (st == 0L && ck$status == 0L) "PASS" else "FAIL", stringsAsFactors = FALSE)
  cat(sprintf("control d%s b%s: %d workloads, candidate %s, check %s\n", d, b, length(ws), st, ck$status))
}
for (g in groups) {
  m <- g$mutation[[1L]]; d <- g$debug[[1L]]; b <- g$batch_rows[[1L]]
  dir <- file.path(dv$work, sprintf("%s_d%s_b%s", m, d, b))
  st <- candidate(dir, d, g$workload, mutation = m, bound = if (b != "65536") b else "")
  logf <- file.path(dir, sprintf("candidate_debug%s.csv", d))
  lg <- if (file.exists(logf)) utils::read.csv(logf, stringsAsFactors = FALSE) else NULL
  ck <- if (is.null(lg)) NULL else check_subset(dir)
  err <- pattern(m, "error"); tabs <- pattern(m, "tables")
  for (w in g$workload) {
    l <- if (is.null(lg)) NULL else lg[lg$workload == w, ]
    reached <- !is.null(l) && nrow(l) == 1L && (isTRUE(l$reached) || isTRUE(l$workers_reached))
    if (m %in% value_faults) reached <- any(grepl("insufficient_cash|execution_bar_missing",
      unlist(readRDS(file.path(dv$records, "gate", paste0(w, ".rds"))))))
    f <- if (is.null(ck)) NULL else ck$res[ck$res$kind == "gate" & ck$res$key == w & ck$res$status == "FAIL", ]
    detected <- NROW(f) > 0L
    new_msgs <- character()
    cf <- file.path(dir, "gate", paste0(w, "_lean.rds"))
    if (file.exists(cf)) new_msgs <- setdiff(messages(readRDS(cf)), messages(readRDS(file.path(dv$records, "gate", paste0(w, ".rds")))))
    sig_error <- if (nzchar(err)) all(grepl(err, new_msgs)) else !length(new_msgs)
    sig_tables <- !nzchar(tabs) || (detected && any(grepl(tabs, f$table)))
    verdict <- if (!reached) "UNREACHED" else if (!detected) "MISSED" else if (!(sig_error && sig_tables)) "WRONG_SIGNAL" else "CAUGHT"
    rows[[length(rows) + 1L]] <- data.frame(mutation = m, workload = w, debug = d, batch_rows = b, disposition = g$disposition[[1L]],
      candidate_exit = st, reached = reached, detected = detected, failing_tables = paste(unique(f$table), collapse = ","),
      new_messages = substr(paste(new_msgs, collapse = " | "), 1, 300), error = err, tables = tabs, verdict = verdict, stringsAsFactors = FALSE)
  }
  cat(sprintf("%s d%s b%s: %s\n", m, d, b, paste(vapply(rows[(length(rows) - length(g$workload) + 1L):length(rows)], function(r) r$verdict, ""), collapse = " ")))
}
res <- do.call(rbind, rows)
utils::write.csv(res, file.path(dv$evidence, "o6_gate_results.csv"), row.names = FALSE)
utils::write.csv(do.call(rbind, controls), file.path(dv$evidence, "o6_gate_controls.csv"), row.names = FALSE)
per <- aggregate(verdict ~ mutation + disposition, res, function(v) if (all(v == "CAUGHT")) "CAUGHT" else paste(sort(unique(v)), collapse = "/"))
per <- rbind(per, if (length(unsited)) data.frame(mutation = unsited, disposition = man$disposition[match(unsited, man$mutation)],
  verdict = "UNSITED") else NULL)
utils::write.csv(per, file.path(dv$evidence, "o6_gate_mutations.csv"), row.names = FALSE)
print(table(per$verdict))
cat(sprintf("O6 GATE: %d mutations, %d caught\n", nrow(per), sum(per$verdict == "CAUGHT")))
