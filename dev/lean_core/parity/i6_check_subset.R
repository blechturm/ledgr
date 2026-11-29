# LDG-3292 item 6: oracle_check.R on a workload subset. The batch-one,
# normal-bound, planner and growth runs write candidate outputs for a listed
# subset of workloads; this builds the matching subset of the record archive
# and of the frozen scoped acceptances and runs the unchanged checker on it.
#
#   Rscript i6_check_subset.R --checker=<oracle_check.R> --records=<pin outcomes>
#     --manifest=<dir with oracle_records.csv, oracle_tables.csv> --accepted=<csv>
#     --candidate=<dir with gate/> --scratch=<dir> --out=<csv>
#
# The subset is the candidate's gate/<id>_lean.rds files. Each listed
# workload's record file is copied (read only) into <scratch>/records/gate/,
# its manifest rows (oracle_records.csv, oracle_tables.csv) and its
# acceptance rows are kept as they are, and oracle_check.R compares: every
# record against its manifest sha256, every candidate table identical to its
# record or a scoped acceptance whose transformed record equals it and whose
# digest matches, and every kept acceptance used. A workload with no record
# in the archive fails.
local({
  argv <- commandArgs(TRUE)
  a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  assign("cs", list(checker = a("checker"), records = a("records"), manifest = a("manifest"), accepted = a("accepted"),
                    candidate = a("candidate"), scratch = a("scratch"), out = a("out")), globalenv())
})
ids <- sub("_lean[.]rds$", "", list.files(file.path(cs$candidate, "gate"), pattern = "_lean[.]rds$"))
rec <- utils::read.csv(file.path(cs$manifest, "oracle_records.csv"), stringsAsFactors = FALSE)
tab <- utils::read.csv(file.path(cs$manifest, "oracle_tables.csv"), stringsAsFactors = FALSE, na.strings = "NA")
acc <- utils::read.csv(cs$accepted, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
missing <- setdiff(ids, rec$key[rec$kind == "gate"])
if (length(missing)) stop("no record for: ", paste(missing, collapse = ", "), call. = FALSE)
dir.create(file.path(cs$scratch, "records", "gate"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(cs$scratch, "manifest"), recursive = TRUE, showWarnings = FALSE)
r <- rec[rec$kind == "gate" & rec$key %in% ids, ]
# A copy kept from an earlier check is reused when its sha256 is the
# manifest's (the copies keep the archive's read-only attribute).
for (j in seq_len(nrow(r))) {
  to <- file.path(cs$scratch, "records", r$file[[j]])
  if (file.exists(to) && identical(digest::digest(file = to, algo = "sha256"), r$sha256[[j]])) next
  if (!file.copy(file.path(cs$records, r$file[[j]]), to, overwrite = TRUE)) stop("copy failed: ", r$file[[j]], call. = FALSE)
}
utils::write.csv(r, file.path(cs$scratch, "manifest", "oracle_records.csv"), row.names = FALSE)
utils::write.csv(tab[tab$kind == "gate" & tab$key %in% ids, ], file.path(cs$scratch, "manifest", "oracle_tables.csv"), row.names = FALSE)
utils::write.csv(acc[acc$kind == "gate" & acc$key %in% ids, ], file.path(cs$scratch, "accepted.csv"), row.names = FALSE)
cat(sprintf("subset: %d workloads, %d tables, %d acceptances\n", length(ids), sum(tab$kind == "gate" & tab$key %in% ids),
            sum(acc$kind == "gate" & acc$key %in% ids)))
st <- system2(file.path(R.home("bin"), "Rscript.exe"), c(cs$checker, paste0("--records=", file.path(cs$scratch, "records")),
  paste0("--manifest=", file.path(cs$scratch, "manifest")), paste0("--candidate=", cs$candidate), paste0("--out=", cs$out),
  paste0("--accepted=", file.path(cs$scratch, "accepted.csv"))))
quit(save = "no", status = st)
