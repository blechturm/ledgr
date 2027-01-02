records <- read.delim("dev/release_tooling/records.tsv", colClasses = "character", na.strings = NULL)
required <- c("H1 revision 3", "Installed rule 5", "Rule 4 golden roots",
              "Sharadar continuity", "Triggered WSL")
missing <- setdiff(required, records$record)
if (length(missing)) stop("Missing records: ", toString(missing))
stopifnot(!anyDuplicated(records$record))
check <- function(record, owner, path, command, state) {
  if (state != "complete") return("pending")
  if (!file.exists(path) || dir.exists(path)) return("missing file")
  if (command == "reviewed record") return("")
  if (!startsWith(command, "Rscript --vanilla ")) return("missing checker")
  if (system(sub("{path}", shQuote(path), command, fixed = TRUE)) != 0L) return("checker failed")
  ""
}
errors <- vapply(seq_len(nrow(records)), function(i) {
  reason <- tryCatch(do.call(check, records[i, ]), error = conditionMessage)
  if (nzchar(reason)) paste(records$record[i], reason) else ""
}, "")
if (any(nzchar(errors))) stop(paste(errors[nzchar(errors)], collapse = "\n"), call. = FALSE)
