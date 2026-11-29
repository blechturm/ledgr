# O4 (LDG-3288 acceptance 5; run by LDG-3292): oracle_check.R on the cut18
# records alone. The recorded archive's manifest (evidence/ldg3282) lists the
# gate records too, whose candidate outputs O1 writes; this check scopes the
# manifest, the record directory and the disposition table to the cut18
# record, then runs oracle_check.R unchanged.
#
#   Rscript o34_cut18_check.R --records=<pin outcomes dir> --candidate=<dir with cut18/>
#     --work=<empty dir> --out=<csv> [--accepted=<csv>]
#
# --accepted (LDG-3292 O4 rerun, amendment_ws49b (2)): passed to
# oracle_check.R unchanged (evidence/ldg3292/o4_final/accepted_cut18.csv: the
# four call-field acceptances in each mode).
#
# Scoping: oracle_records.csv and oracle_tables.csv keep their kind == "cut18"
# rows; the record cut18/cut18_pin.rds is copied into <work>/records and must
# match the manifest digest (oracle_check.R checks it again); the
# disposition table keeps its case and fault rows (its workload rows name
# gate records outside this scope). Exit status is oracle_check.R's.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
work <- arg("work")
dir.create(work, recursive = TRUE, showWarnings = FALSE)
if (length(list.files(work))) stop("--work= must be empty", call. = FALSE)
man <- file.path(here, "evidence", "ldg3282")
rec <- utils::read.csv(file.path(man, "oracle_records.csv"), stringsAsFactors = FALSE)
tab <- utils::read.csv(file.path(man, "oracle_tables.csv"), stringsAsFactors = FALSE, na.strings = "NA", colClasses = "character")
rec <- rec[rec$kind == "cut18", ]
tab <- tab[tab$kind == "cut18", ]
stopifnot(nrow(rec) == 1L, nrow(tab) == 145L)
dir.create(file.path(work, "manifest"))
dir.create(file.path(work, "records", "cut18"), recursive = TRUE)
utils::write.csv(rec, file.path(work, "manifest", "oracle_records.csv"), row.names = FALSE)
utils::write.csv(tab, file.path(work, "manifest", "oracle_tables.csv"), row.names = FALSE)
src <- file.path(arg("records"), rec$file[[1L]])
stopifnot(identical(digest::digest(file = src, algo = "sha256"), rec$sha256[[1L]]))
stopifnot(file.copy(src, file.path(work, "records", rec$file[[1L]])))
disp <- utils::read.csv(file.path(here, "evidence", "ldg3285", "dispositions.csv"), stringsAsFactors = FALSE,
                        colClasses = "character", na.strings = character())
utils::write.csv(disp[disp$kind != "workload", ], file.path(work, "dispositions.csv"), row.names = FALSE)
status <- system2(file.path(R.home("bin"), "Rscript"),
  c(file.path(here, "oracle_check.R"), paste0("--records=", file.path(work, "records")),
    paste0("--manifest=", file.path(work, "manifest")), paste0("--candidate=", arg("candidate")),
    paste0("--out=", arg("out")), paste0("--dispositions=", file.path(work, "dispositions.csv")),
    if (length(grep("^--accepted=", commandArgs(TRUE)))) paste0("--accepted=", arg("accepted"))))
quit(save = "no", status = status)
