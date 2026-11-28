# Controls for oracle_check.R's scoped acceptances (LDG-3292, its second
# acceptance item): each scenario runs the checker in a child process on a
# scratch copy of the candidate outputs and of the acceptance table and
# requires its exit status and a message. The records are only read; each
# scenario's change is undone before the next.
#
#   Rscript oracle_accept_controls.R --records=<dir> --manifest=<dir> --candidate=<dir>
#     --accepted=<csv> --dispositions=<csv> --scratch=<empty dir> --out=<csv>
#
# Scenarios:
# - positive: the candidate and the frozen acceptances: PASS (gate only);
# - unrelated_cell: one cell outside every rule of an accepted runs table
#   changed: FAIL (the tables still differ after the transformation);
# - unrelated_cell_kv: one other key's value in an accepted sweep_attrs table: FAIL;
# - unknown_authority: an item names an authority outside the registry: FAIL;
# - authority_mismatch: a row's authority column is not its items': FAIL;
# - wrong_digest: a row's candidate_sha256 changed: FAIL;
# - unused_acceptance: a row for a table that is identical: FAIL;
# - unused_item: an item that changes no cell added to an accepted row: FAIL;
# - unscoped_row: a row with empty rules: FAIL;
# - identity_inconsistent: one walk-forward table's run ids get another
#   12-hex prefix than the session mapping: FAIL;
# - wrong_transformation: a map item's target value changed: FAIL.
local({
  argv <- commandArgs(TRUE)
  arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("oc", list(here = here, records = arg("records"), manifest = arg("manifest"), candidate = arg("candidate"),
                    accepted = arg("accepted"), dispositions = arg("dispositions"), scratch = arg("scratch"), out = arg("out")),
         globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
dir.create(oc$scratch, recursive = TRUE, showWarnings = FALSE)
cand <- file.path(oc$scratch, "candidate")
if (dir.exists(cand)) stop("scratch candidate exists; give an empty --scratch", call. = FALSE)
dir.create(file.path(cand, "gate"), recursive = TRUE)
ok <- file.copy(list.files(file.path(oc$candidate, "gate"), full.names = TRUE), file.path(cand, "gate"))
if (!all(ok)) stop("copy failed", call. = FALSE)
acc0 <- utils::read.csv(oc$accepted, stringsAsFactors = FALSE, colClasses = "character")
acc_file <- file.path(oc$scratch, "accepted.csv")
run_check <- function(tag) {
  out <- file.path(oc$scratch, paste0("check_", tag, ".csv"))
  log <- suppressWarnings(system2(rscript, c(file.path(oc$here, "oracle_check.R"), paste0("--records=", oc$records),
    paste0("--manifest=", oc$manifest), paste0("--candidate=", cand), paste0("--accepted=", acc_file),
    paste0("--dispositions=", oc$dispositions), "--gate-only=1", paste0("--out=", out)), stdout = TRUE, stderr = TRUE))
  status <- attr(log, "status") %||% 0L
  res <- if (file.exists(out)) utils::read.csv(out, stringsAsFactors = FALSE) else NULL
  list(status = status, log = log, res = res)
}
`%||%` <- function(a, b) if (is.null(a)) b else a
results <- list()
scenario <- function(tag, expect_status, expect_detail, acc = acc0, edit = NULL) {
  utils::write.csv(acc, acc_file, row.names = FALSE)
  restore <- NULL
  if (!is.null(edit)) {
    f <- file.path(cand, "gate", paste0(edit$workload, "_lean.rds"))
    orig <- readRDS(f)
    saveRDS(edit$fn(orig), f)
    restore <- function() saveRDS(orig, f)
  }
  r <- run_check(tag)
  if (!is.null(restore)) restore()
  fails <- if (is.null(r$res)) character() else r$res$detail[r$res$status == "FAIL"]
  hit <- if (is.null(expect_detail)) TRUE else any(grepl(expect_detail, fails, fixed = TRUE))
  pass <- identical(as.integer(r$status), as.integer(expect_status)) && hit
  results[[length(results) + 1L]] <<- data.frame(scenario = tag, expected_status = expect_status, status = r$status,
    expected_detail = expect_detail %||% "", n_fail = length(fails), first_fail = if (length(fails)) substr(fails[[1L]], 1, 200) else "",
    verdict = if (pass) "OK" else "CONTROL FAILED", stringsAsFactors = FALSE)
  cat(sprintf("%-24s status %s  %s\n", tag, r$status, if (pass) "OK" else "CONTROL FAILED"))
}

scenario("positive", 0L, NULL)
# an accepted runs table and an accepted sweep_attrs table
ri <- which(acc0$table == "runs" & grepl("config_json", acc0$rules))[[1L]]
scenario("unrelated_cell", 1L, "after the scoped transformation the tables still differ", edit = list(workload = acc0$key[[ri]],
  fn = function(o) { t <- o[[acc0$path[[ri]]]]$runs; t$status[[1L]] <- paste0(t$status[[1L]], "x"); o[[acc0$path[[ri]]]]$runs <- t; o }))
si <- which(acc0$table == "sweep_attrs")[[1L]]
scenario("unrelated_cell_kv", 1L, "after the scoped transformation the tables still differ", edit = list(workload = acc0$key[[si]],
  fn = function(o) { t <- o[[acc0$path[[si]]]]$sweep_attrs; k <- which(t[[1L]] == "seed_contract")
    if (!length(k)) k <- which(!t[[1L]] %in% c("execution_assumptions", "identity_rule_version", "feature_engine_version"))[[1L]]
    t$value[[k[[1L]]]] <- paste0(t$value[[k[[1L]]]], "x"); o[[acc0$path[[si]]]]$sweep_attrs <- t; o }))
a <- acc0; a$rules[[ri]] <- sub("|IDENTITY_RULE_6", "|NOT_AN_AUTHORITY", a$rules[[ri]], fixed = TRUE)
a$authority[[ri]] <- paste(sort(unique(vapply(strsplit(strsplit(a$rules[[ri]], ";")[[1L]], "|", fixed = TRUE), `[[`, "", 4L))), collapse = "+")
scenario("unknown_authority", 1L, "unknown authority", acc = a)
a <- acc0; a$authority[[ri]] <- "IDENTITY_RULE_6"
scenario("authority_mismatch", 1L, "is not the items' authorities", acc = a)
a <- acc0; a$candidate_sha256[[ri]] <- paste(rev(strsplit(a$candidate_sha256[[ri]], "")[[1L]]), collapse = "")
scenario("wrong_digest", 1L, "the candidate's table digest differs", acc = a)
# an identical table: crossover_3x40's run equity_curve
extra <- acc0[ri, ]; extra$key <- "crossover_3x40"; extra$path <- "run"; extra$table <- "equity_curve"
scenario("unused_acceptance", 1L, "accepted difference not observed", acc = rbind(acc0, extra))
a <- acc0; a$rules[[ri]] <- paste0(a$rules[[ri]], ";status|map|DONE>DONE|IDENTITY_RULE_6")
scenario("unused_item", 1L, "", acc = a)
a <- acc0; a$rules[[ri]] <- ""
scenario("unscoped_row", 1L, "unscoped acceptance", acc = a)
wi <- which(grepl("wf_prefix", acc0$rules) & acc0$table == "equity_curve")
if (length(wi)) {
  wi <- wi[[1L]]
  scenario("identity_inconsistent", 1L, "", edit = list(workload = acc0$key[[wi]], fn = function(o) {
    t <- o[[acc0$path[[wi]]]]$equity_curve
    t$run_id <- sub("^wf_[0-9a-f]{12}_", "wf_000000000000_", t$run_id); o[[acc0$path[[wi]]]]$equity_curve <- t; o }))
}
mi <- which(grepl("schema_version|map|125>126", acc0$rules, fixed = TRUE))[[1L]]
a <- acc0; a$rules[[mi]] <- sub("125>126", "125>127", a$rules[[mi]], fixed = TRUE)
scenario("wrong_transformation", 1L, "after the scoped transformation the tables still differ", acc = a)
res <- do.call(rbind, results)
utils::write.csv(res, oc$out, row.names = FALSE)
cat(if (all(res$verdict == "OK")) "ACCEPT CONTROLS PASS\n" else "ACCEPT CONTROLS FAIL\n")
quit(save = "no", status = if (all(res$verdict == "OK")) 0L else 1L)
