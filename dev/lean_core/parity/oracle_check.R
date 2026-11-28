# The recorded oracle's checker (Cut 27 decision 7, LDG-3282): compares a
# candidate's outputs with the pin's records without loading the pin, or
# ledgr at all (asserted at the end).
#
#   Rscript oracle_check.R --records=<dir> --manifest=<dir> --candidate=<dir>
#     --out=<csv> [--accepted=<csv>]
#
# Records: as oracle_manifest.R describes, under --records; the manifest
# (oracle_records.csv, oracle_tables.csv) under --manifest. Candidate: the
# same layout with the candidate's outputs, gate/<workload>_lean.rds
# (loop_parity.R --dump-lean) and cut18/cut18_lean_d0.rds and
# cut18_lean_d1.rds (cut18_witness.R --dump).
#
# Fails (exit 1) on:
# - a record the manifest lists that is missing, or whose sha256 differs
#   (corrupt); a file under --records the manifest does not list (extra);
#   a loaded record whose tables disagree with oracle_tables.csv;
# - a candidate output missing for a recorded workload or case;
# - a path, table or case present on one side only;
# - a table or case not identical() to the record, unless --accepted lists
#   it (kind, key, path, table, authority, candidate_sha256): an accepted
#   difference must name its authority (a ledger entry or format/identity
#   change) and the candidate's exact table digest; an accepted row that no
#   comparison uses also fails.
#
# --dispositions=<csv> (LDG-3285, Cut 28; evidence/ldg3285/population.md):
# the approved dispositions of records whose harness subject or callable
# retires at the switch (kind, id, recorded_in, subject, disposition,
# authority, replacement_witness, notes). The record archive is still checked
# in full (step 1, and every record against oracle_tables.csv). Then:
# - the table must be well formed: known kind (workload, case, fault) and
#   disposition (compare_unchanged, compare_under_difference, retarget,
#   retire_harness_only), a subject and an authority on every row, a
#   replacement witness on every retarget, no (kind, id) twice (a fault:
#   no (recorded_in, id) twice); a workload id
#   must be a recorded workload, a case id a recorded case, a fault id a name
#   in its recorded_in file (relative to this script's directory);
# - a retarget or retire_harness_only row takes its workload or case out of
#   the comparison: its record is still validated, and a candidate output
#   for it must be absent (present: an extra retirement);
# - every other recorded workload and case is a surviving output: required
#   exactly once (missing: an unlisted omission; a candidate output, path,
#   table or case name for no record, or given twice, fails);
# - a compare_under_difference row is unused, and fails, unless some
#   comparison of its workload or case is ACCEPTED through --accepted.
# Fault rows are checked for form only here; O6 (LDG-3292) executes them.
# Without --dispositions the checker behaves exactly as before.
local({
  argv <- commandArgs(TRUE)
  arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  assign("ck", list(records = arg("records"), manifest = arg("manifest"), candidate = arg("candidate"),
                    out = arg("out"), accepted = arg("accepted", ""), dispositions = arg("dispositions", "")), globalenv())
})
sha <- function(x) digest::digest(x, algo = "sha256")
sha_file <- function(f) digest::digest(file = f, algo = "sha256")
rec <- utils::read.csv(file.path(ck$manifest, "oracle_records.csv"), stringsAsFactors = FALSE)
tab <- utils::read.csv(file.path(ck$manifest, "oracle_tables.csv"), stringsAsFactors = FALSE, na.strings = "NA")
acc <- if (nzchar(ck$accepted)) utils::read.csv(ck$accepted, stringsAsFactors = FALSE) else
  data.frame(kind = character(), key = character(), path = character(), table = character(),
             authority = character(), candidate_sha256 = character())
acc$used <- rep(FALSE, nrow(acc))
out <- list()
note <- function(kind, key, path, table, status, detail = "") {
  out[[length(out) + 1L]] <<- data.frame(kind = kind, key = key, path = path, table = table, status = status,
                                          detail = detail, stringsAsFactors = FALSE)
}

# 1. the records against the manifest
present <- sort(list.files(ck$records, recursive = TRUE), method = "radix")
for (f in setdiff(present, rec$file)) note("record", f, "", "", "FAIL", "extra record file not in the manifest")
ok_rec <- logical(nrow(rec))
for (i in seq_len(nrow(rec))) {
  p <- file.path(ck$records, rec$file[[i]])
  if (!file.exists(p)) { note("record", rec$file[[i]], "", "", "FAIL", "missing record file"); next }
  if (!identical(sha_file(p), rec$sha256[[i]])) { note("record", rec$file[[i]], "", "", "FAIL", "record sha256 differs from the manifest (corrupt)"); next }
  ok_rec[[i]] <- TRUE
}

# 1b. the disposition table (only with --dispositions)
retired <- list(gate = character(), cut18 = character())
differ_rows <- NULL
if (nzchar(ck$dispositions)) {
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  cols <- c("kind", "id", "recorded_in", "subject", "disposition", "authority", "replacement_witness", "notes")
  classes <- c("compare_unchanged", "compare_under_difference", "retarget", "retire_harness_only")
  disp <- utils::read.csv(ck$dispositions, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
  if (length(miss <- setdiff(cols, names(disp)))) {
    note("disposition", "", "", "", "FAIL", paste("disposition table lacks column(s):", paste(miss, collapse = ", ")))
    disp <- disp[0L, , drop = FALSE]
  }
  gate_ids <- rec$key[rec$kind == "gate"]
  case_ids <- tab$path[tab$kind == "cut18"]
  # a fault name is unique within its registry file; workloads and cases are unique outright
  dkey <- paste(disp$kind, ifelse(disp$kind == "fault", disp$recorded_in, ""), disp$id)
  dup <- duplicated(dkey) | duplicated(dkey, fromLast = TRUE)
  ok_disp <- logical(nrow(disp))
  for (j in seq_len(nrow(disp))) {
    d <- disp[j, ]
    bad <- c(
      if (!d$kind %in% c("workload", "case", "fault")) paste0("unknown kind '", d$kind, "'"),
      if (!d$disposition %in% classes) paste0("unknown disposition class '", d$disposition, "'"),
      if (!nzchar(d$id) || !nzchar(d$subject) || !nzchar(d$authority)) "incomplete row (id, subject and authority are required)",
      if (identical(d$disposition, "retarget") && !nzchar(d$replacement_witness)) "a retarget without a replacement witness",
      if (dup[[j]]) "duplicate disposition (the same kind and id, and for a fault the same recorded_in, given twice)",
      if (d$kind == "workload" && !d$id %in% gate_ids) "unknown id: not a recorded workload",
      if (d$kind == "case" && !d$id %in% case_ids) "unknown id: not a recorded case",
      if (d$kind == "fault" && !(nzchar(d$recorded_in) && file.exists(file.path(here, d$recorded_in)) &&
          any(grepl(paste0("(^|[^A-Za-z0-9_.])", gsub(".", "[.]", d$id, fixed = TRUE), "($|[^A-Za-z0-9_.])"),
                    readLines(file.path(here, d$recorded_in), warn = FALSE))))) "unknown fault id: not a name in its recorded_in file")
    k <- if (d$kind == "case") "cut18" else d$kind
    if (length(bad)) note(k, d$id, "", "", "FAIL", paste(bad, collapse = "; "))
    else ok_disp[[j]] <- TRUE
    if (length(bad) == 0L && d$kind == "fault") note("fault", d$id, "", "", "DISPOSITION", paste0(d$disposition, ": ", d$authority))
  }
  gone <- ok_disp & disp$disposition %in% c("retarget", "retire_harness_only")
  retired$gate <- disp$id[gone & disp$kind == "workload"]
  retired$cut18 <- disp$id[gone & disp$kind == "case"]
  retired$detail <- stats::setNames(paste0(disp$disposition, ": ", disp$authority), paste(disp$kind, disp$id))
  differ_rows <- disp[ok_disp & disp$disposition == "compare_under_difference" & disp$kind != "fault", , drop = FALSE]
  # a candidate output for no recorded workload
  for (f in setdiff(sub("_lean[.]rds$", "", list.files(file.path(ck$candidate, "gate"), pattern = "_lean[.]rds$")), gate_ids)) {
    note("gate", f, "", "", "FAIL", "candidate output for no recorded workload")
  }
}

# 2. each record against its candidate output
accept <- function(kind, key, path, table, cand) {
  j <- which(acc$kind == kind & acc$key == key & acc$path == path & acc$table == table)
  if (length(j) != 1L) return("")
  acc$used[[j]] <<- TRUE
  if (identical(acc$candidate_sha256[[j]], sha(cand))) acc$authority[[j]] else NA_character_
}
compare <- function(kind, key, path, table, a, b) {
  if (identical(a, b)) return(note(kind, key, path, table, "IDENTICAL"))
  auth <- accept(kind, key, path, table, b)
  if (is.na(auth)) note(kind, key, path, table, "FAIL", "accepted difference listed, but the candidate's table digest differs")
  else if (nzchar(auth)) note(kind, key, path, table, "ACCEPTED", auth)
  else note(kind, key, path, table, "FAIL", "different, not an accepted difference")
}
for (i in which(ok_rec)) {
  r <- rec[i, ]
  pin <- readRDS(file.path(ck$records, r$file))
  expect <- tab[tab$kind == r$kind & tab$key == r$key, ]
  if (r$kind == "gate") {
    got <- do.call(rbind, lapply(names(pin), function(p) do.call(rbind, lapply(names(pin[[p]]), function(t)
      data.frame(path = p, table = t, sha256 = sha(pin[[p]][[t]]), stringsAsFactors = FALSE)))))
    if (!identical(paste(got$path, got$table, got$sha256), paste(expect$path, expect$table, expect$sha256))) {
      note("gate", r$key, "", "", "FAIL", "record tables disagree with oracle_tables.csv"); next
    }
    cf <- file.path(ck$candidate, "gate", paste0(r$key, "_lean.rds"))
    if (r$key %in% retired$gate) {
      if (file.exists(cf)) note("gate", r$key, "", "", "FAIL", "extra retirement: a candidate output is present for a retired workload")
      else note("gate", r$key, "", "", "RETIRED", retired$detail[[paste("workload", r$key)]])
      next
    }
    if (!file.exists(cf)) { note("gate", r$key, "", "", "FAIL", "candidate output missing"); next }
    cand <- readRDS(cf)
    if (nzchar(ck$dispositions) && (anyDuplicated(names(cand)) || any(vapply(cand, function(p) anyDuplicated(names(p)) > 0L, logical(1L))))) {
      note("gate", r$key, "", "", "FAIL", "a path or table is given twice in the candidate output")
    }
    for (p in union(names(pin), names(cand))) for (t in union(names(pin[[p]]), names(cand[[p]]))) {
      a <- pin[[p]][[t]]; b <- cand[[p]][[t]]
      if (is.null(a) || is.null(b)) note("gate", r$key, p, t, "FAIL", if (is.null(a)) "table only in the candidate" else "table only in the record")
      else compare("gate", r$key, p, t, a, b)
    }
  } else {
    if (!identical(sort(names(pin)), sort(expect$path)) ||
        !identical(vapply(names(pin), function(k) sha(pin[[k]]), ""), stats::setNames(expect$sha256, expect$path)[names(pin)])) {
      note("cut18", r$key, "", "", "FAIL", "record cases disagree with oracle_tables.csv"); next
    }
    for (d in c("d0", "d1")) {
      cf <- file.path(ck$candidate, "cut18", paste0("cut18_lean_", d, ".rds"))
      if (!file.exists(cf)) { note("cut18", d, "", "", "FAIL", "candidate output missing"); next }
      cand <- readRDS(cf)
      if (nzchar(ck$dispositions) && anyDuplicated(names(cand))) {
        note("cut18", d, "", "", "FAIL", paste("a case is given twice in the candidate output:", paste(unique(names(cand)[duplicated(names(cand))]), collapse = ", ")))
      }
      for (k in union(names(pin), names(cand))) {
        if (k %in% retired$cut18) {
          if (!is.null(cand[[k]])) note("cut18", d, k, "", "FAIL", "extra retirement: a candidate outcome is present for a retired case")
          else note("cut18", d, k, "", "RETIRED", retired$detail[[paste("case", k)]])
        } else if (is.null(pin[[k]]) || is.null(cand[[k]])) note("cut18", d, k, "", "FAIL", if (is.null(pin[[k]])) "case only in the candidate" else "case only in the record")
        else compare("cut18", d, k, "", pin[[k]], cand[[k]])
      }
    }
  }
}
for (j in which(!acc$used)) note(acc$kind[[j]], acc$key[[j]], acc$path[[j]], acc$table[[j]], "FAIL", "accepted difference not observed")
for (j in seq_len(NROW(differ_rows))) {
  d <- differ_rows[j, ]
  so_far <- do.call(rbind, out)
  hit <- if (d$kind == "workload") so_far$kind == "gate" & so_far$key == d$id else so_far$kind == "cut18" & so_far$path == d$id
  if (!any(hit & so_far$status == "ACCEPTED")) {
    note(if (d$kind == "workload") "gate" else "cut18", d$id, "", "", "FAIL",
         "unused disposition: compare_under_difference, but no comparison is an accepted difference")
  }
}
res <- do.call(rbind, out)
if ("ledgr" %in% loadedNamespaces()) stop("oracle_check.R loaded ledgr")
utils::write.csv(res, ck$out, row.names = FALSE)
cat(sprintf("%s\n", paste(names(table(res$status)), table(res$status), sep = " ", collapse = ", ")))
bad <- res[res$status == "FAIL", ]
if (nrow(bad)) print(utils::head(bad, 20), row.names = FALSE)
cat(if (nrow(bad)) "ORACLE CHECK FAIL\n" else "ORACLE CHECK PASS\n")
quit(save = "no", status = if (nrow(bad)) 1L else 0L)
