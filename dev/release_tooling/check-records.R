records <- read.delim("dev/release_tooling/records.tsv", colClasses = "character", na.strings = NULL)
required <- c("H1", "Installed rule 5", "Rule 4 golden roots", "Rule 6 platform results",
              "Sharadar continuity", "Sharadar reuse and disclosure", "Triggered WSL")
missing <- setdiff(required, records$record)
if (length(missing)) stop("Missing records: ", toString(missing))
stopifnot(!anyDuplicated(records$record))
check <- function(record, owner, path, command, state) {
  if (state != "complete") return("pending")
  if (!file.exists(path) || dir.exists(path)) return("missing file")
  if (command == "reviewed record") return("")
  if (!startsWith(command, "Rscript --vanilla ")) return("missing checker")
  if (grepl("{slots}", command, fixed = TRUE)) {
    slots <- tempfile()
    dir.create(slots)
    on.exit(unlink(slots, recursive = TRUE))
    obs <- read.csv(path)
    stopifnot(is.integer(obs$slot), !anyNA(obs$slot), !anyDuplicated(obs$slot))
    for (row in split(obs, obs$slot)) write.csv(row, file.path(slots, paste0(row$slot[1], ".csv")), row.names = FALSE)
    command <- sub("{slots}", shQuote(slots), command, fixed = TRUE)
  }
  if (system(sub("{path}", shQuote(path), command, fixed = TRUE)) != 0L) return("checker failed")
  ""
}
errors <- vapply(seq_len(nrow(records)), function(i) {
  reason <- tryCatch(do.call(check, records[i, ]), error = conditionMessage)
  if (nzchar(reason)) paste(records$record[i], reason) else ""
}, "")
if (any(nzchar(errors))) stop(paste(errors[nzchar(errors)], collapse = "\n"), call. = FALSE)
