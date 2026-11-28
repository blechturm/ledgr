# Controls for oracle_check.R --dispositions (LDG-3285, Cut 28): each scenario
# runs the checker in a child process and requires its exit status and a
# message. Every change is made on scratch copies of the candidate outputs
# and of the disposition table; the records are only read.
#
#   Rscript oracle_dispositions_controls.R --records=<dir> --manifest=<dir>
#     --candidate=<dir> --dispositions=<csv> --scratch=<empty dir> --out=<csv>
#     [--baseline=<check_full.csv>]
#
# --candidate is a complete candidate (every recorded workload and case, as
# the Cut 27 recording run wrote it). The "correct" candidate is a copy with
# the outputs of every retired workload and case removed.
# Scenarios:
# - baseline (with --baseline): no --dispositions; the result file and the
#   printed summary are byte-identical to the committed full check;
# - correct: PASS, every retirement reported RETIRED;
# - full_candidate: the complete candidate (retired outputs present): FAIL;
# - extra_retirement: one more retire_harness_only row, for a workload whose
#   output is present: FAIL;
# - unlisted_omission (a surviving workload's output removed) and
#   unlisted_omission_case (a surviving case removed): FAIL;
# - unused_disposition (compare_under_difference on an identical workload):
#   FAIL; used_difference (the same row, the workload's table changed and
#   listed in --accepted): PASS;
# - unknown_id, unknown_fault, duplicate, bad_class, retarget_no_witness,
#   duplicate_output, unknown_output: FAIL.
local({
  argv <- commandArgs(TRUE)
  arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("oc", list(here = here, records = normalizePath(arg("records"), winslash = "/", mustWork = TRUE),
                    manifest = normalizePath(arg("manifest"), winslash = "/", mustWork = TRUE),
                    candidate = normalizePath(arg("candidate"), winslash = "/", mustWork = TRUE),
                    dispositions = normalizePath(arg("dispositions"), winslash = "/", mustWork = TRUE),
                    scratch = arg("scratch"), out = arg("out"), baseline = arg("baseline", "")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
sha <- function(x) digest::digest(x, algo = "sha256")
dir.create(oc$scratch, recursive = TRUE, showWarnings = FALSE)
# A fresh, writable copy (the records' read-only attribute never reaches here,
# but the copies are made writable as oracle_controls.R does).
copy_tree <- function(from, to) {
  if (dir.exists(to)) {
    old <- list.files(to, recursive = TRUE, full.names = TRUE)
    if (length(old)) Sys.chmod(old, "0666")
    unlink(to, recursive = TRUE)
  }
  dir.create(to, recursive = TRUE, showWarnings = FALSE)
  for (d in list.dirs(from, recursive = FALSE, full.names = FALSE)) {
    dir.create(file.path(to, d), showWarnings = FALSE)
    files <- list.files(file.path(from, d), full.names = TRUE)
    if (!all(file.copy(files, file.path(to, d)))) stop("copy failed: ", from, "/", d)
    Sys.chmod(file.path(to, d, basename(files)), "0666")
  }
  to
}
must <- function(ok, what) if (!isTRUE(ok)) stop("control setup failed: ", what, call. = FALSE)
check <- function(name, candidate, dispositions = "", accepted = "") {
  log <- file.path(oc$scratch, paste0(name, ".log"))
  res <- file.path(oc$scratch, paste0(name, ".csv"))
  args <- c(shQuote(file.path(oc$here, "oracle_check.R")), paste0("--records=", oc$records), paste0("--manifest=", oc$manifest),
            paste0("--candidate=", candidate), paste0("--out=", res))
  if (nzchar(accepted)) args <- c(args, paste0("--accepted=", accepted))
  if (nzchar(dispositions)) args <- c(args, paste0("--dispositions=", dispositions))
  status <- system2(rscript, args, stdout = log, stderr = file.path(oc$scratch, paste0(name, ".err")))
  list(status = status, text = paste(readLines(log, warn = FALSE), collapse = "\n"), log = log, res = res)
}
rows <- list()
expect <- function(name, r, status, pattern, extra = TRUE) {
  ok <- identical(as.integer(r$status), as.integer(status)) && grepl(pattern, r$text, fixed = TRUE) && isTRUE(extra)
  rows[[length(rows) + 1L]] <<- data.frame(scenario = name, exit = r$status, expected_exit = status, expected_text = pattern,
                                            result = if (ok) "OK" else "WRONG", stringsAsFactors = FALSE)
  cat(sprintf("%-24s exit %d (expected %d, '%s'): %s\n", name, r$status, status, pattern, if (ok) "OK" else "WRONG"))
}
disp <- utils::read.csv(oc$dispositions, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
write_disp <- function(name, d) { f <- file.path(oc$scratch, paste0(name, "_dispositions.csv")); utils::write.csv(d, f, row.names = FALSE); f }
gone <- disp$disposition %in% c("retarget", "retire_harness_only")
retired_gate <- disp$id[gone & disp$kind == "workload"]
retired_case <- disp$id[gone & disp$kind == "case"]
n_retired <- length(retired_gate) + 2L * length(retired_case)

if (nzchar(oc$baseline)) {
  r <- check("baseline", oc$candidate)
  same <- identical(unname(tools::md5sum(r$res)), unname(tools::md5sum(oc$baseline))) &&
    identical(readLines(r$log, warn = FALSE), readLines(sub("[.]csv$", ".log", oc$baseline), warn = FALSE))
  expect("baseline", r, 0L, "ORACLE CHECK PASS", same)
}

# The correct candidate: the retired outputs removed.
correct <- copy_tree(oc$candidate, file.path(oc$scratch, "cand_correct"))
for (id in retired_gate) unlink(file.path(correct, "gate", paste0(id, "_lean.rds")))
must(!any(file.exists(file.path(correct, "gate", paste0(retired_gate, "_lean.rds")))), "a retired workload's output was not removed")
for (d in c("d0", "d1")) {
  cf <- file.path(correct, "cut18", paste0("cut18_lean_", d, ".rds"))
  y <- readRDS(cf)
  must(all(retired_case %in% names(y)), "a retired case is not in the candidate")
  saveRDS(y[setdiff(names(y), retired_case)], cf)
  must(!any(retired_case %in% names(readRDS(cf))), "a retired case was not removed")
}
r <- check("correct", correct, oc$dispositions)
res <- utils::read.csv(r$res, stringsAsFactors = FALSE)
expect("correct", r, 0L, "ORACLE CHECK PASS", sum(res$status == "RETIRED") == n_retired)

expect("full_candidate", check("full_candidate", oc$candidate, oc$dispositions), 1L, "extra retirement")

extra <- disp[disp$kind == "workload", , drop = FALSE][1L, ]
extra$id <- "crossover_3x40"; extra$recorded_in <- "loop_parity.R"; extra$disposition <- "retire_harness_only"
must(file.exists(file.path(correct, "gate", "crossover_3x40_lean.rds")), "crossover_3x40's output is absent")
expect("extra_retirement", check("extra_retirement", correct, write_disp("extra_retirement", rbind(disp, extra))), 1L, "extra retirement")

c1 <- copy_tree(correct, file.path(oc$scratch, "cand_omission"))
unlink(file.path(c1, "gate", "tight_cash_lean.rds"))
must(!file.exists(file.path(c1, "gate", "tight_cash_lean.rds")), "the output was not removed")
expect("unlisted_omission", check("unlisted_omission", c1, oc$dispositions), 1L, "candidate output missing")

c2 <- copy_tree(correct, file.path(oc$scratch, "cand_omission_case"))
cf <- file.path(c2, "cut18", "cut18_lean_d1.rds")
y <- readRDS(cf); saveRDS(y[names(y) != "R3|plain_in_order"], cf)
must(!"R3|plain_in_order" %in% names(readRDS(cf)), "the case was not removed")
expect("unlisted_omission_case", check("unlisted_omission_case", c2, oc$dispositions), 1L, "case only in the record")

diffrow <- extra; diffrow$disposition <- "compare_under_difference"; diffrow$authority <- "control: an enumerated difference"
expect("unused_disposition", check("unused_disposition", correct, write_disp("unused", rbind(disp, diffrow))), 1L, "unused disposition")

# used_difference: one cell of crossover_3x40 changed and accepted
c3 <- copy_tree(correct, file.path(oc$scratch, "cand_changed"))
cf <- file.path(c3, "gate", "crossover_3x40_lean.rds")
x <- readRDS(cf)
hit <- NULL
for (pth in names(x)) for (t in names(x[[pth]])) {
  d <- x[[pth]][[t]]
  if (is.null(hit) && is.data.frame(d) && nrow(d) > 0L) {
    for (col in names(d)) if (is.null(hit) && is.character(d[[col]]) && !is.na(d[[col]][[1L]]) && grepl("[0-9]$", d[[col]][[1L]])) {
      v <- d[[col]][[1L]]; last <- as.integer(substring(v, nchar(v)))
      d[[col]][[1L]] <- paste0(substring(v, 1L, nchar(v) - 1L), (last + 1L) %% 10L)
      x[[pth]][[t]] <- d
      hit <- list(path = pth, table = t)
    }
  }
}
must(!is.null(hit), "no numeric cell to change")
saveRDS(x, cf)
acc <- data.frame(kind = "gate", key = "crossover_3x40", path = hit$path, table = hit$table,
                  authority = "control: a listed difference", candidate_sha256 = sha(x[[hit$path]][[hit$table]]))
af <- file.path(oc$scratch, "accepted.csv"); utils::write.csv(acc, af, row.names = FALSE)
expect("used_difference", check("used_difference", c3, write_disp("used", rbind(disp, diffrow)), af), 0L, "ACCEPTED 1")

u <- extra; u$id <- "no_such_workload"
expect("unknown_id", check("unknown_id", correct, write_disp("unknown_id", rbind(disp, u))), 1L, "unknown id")
uf <- disp[disp$kind == "fault", , drop = FALSE][1L, ]; uf$id <- "no_such_fault"
expect("unknown_fault", check("unknown_fault", correct, write_disp("unknown_fault", rbind(disp, uf))), 1L, "unknown fault id")
expect("duplicate", check("duplicate", correct, write_disp("duplicate", rbind(disp, disp[disp$kind == "case", , drop = FALSE][1L, ]))),
       1L, "duplicate disposition")
b <- disp; b$disposition[[1L]] <- "retire"
expect("bad_class", check("bad_class", correct, write_disp("bad_class", b)), 1L, "unknown disposition class")
b <- disp; j <- which(b$disposition == "retarget")[[1L]]; b$replacement_witness[[j]] <- ""
expect("retarget_no_witness", check("retarget_no_witness", correct, write_disp("retarget_no_witness", b)), 1L, "without a replacement witness")

c4 <- copy_tree(correct, file.path(oc$scratch, "cand_duplicate"))
cf <- file.path(c4, "cut18", "cut18_lean_d0.rds")
y <- readRDS(cf); saveRDS(c(y, y["R3|plain_in_order"]), cf)
must(sum(names(readRDS(cf)) == "R3|plain_in_order") == 2L, "the case was not duplicated")
expect("duplicate_output", check("duplicate_output", c4, oc$dispositions), 1L, "given twice")

c5 <- copy_tree(correct, file.path(oc$scratch, "cand_unknown"))
file.copy(file.path(c5, "gate", "tight_cash_lean.rds"), file.path(c5, "gate", "no_such_workload_lean.rds"))
must(file.exists(file.path(c5, "gate", "no_such_workload_lean.rds")), "the extra output was not written")
expect("unknown_output", check("unknown_output", c5, oc$dispositions), 1L, "candidate output for no recorded workload")

res <- do.call(rbind, rows)
utils::write.csv(res, oc$out, row.names = FALSE)
cat(if (all(res$result == "OK")) "CONTROLS PASS\n" else "CONTROLS FAIL\n")
quit(save = "no", status = if (all(res$result == "OK")) 0L else 1L)
