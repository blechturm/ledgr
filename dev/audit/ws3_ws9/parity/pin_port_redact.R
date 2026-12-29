# Usage: Rscript --vanilla dev/audit/ws3_ws9/parity/pin_port_redact.R <own-fresh-out> [...]
# Redact only this task's scratch captures, including multiply escaped legacy
# path locators. Recorded outcomes and the installed library are never edited.
a <- commandArgs(TRUE)
stopifnot(length(a) > 0L)
bs <- intToUtf8(92L)
sep <- paste0("[/", bs, bs, "]+")
segment <- paste0("[^/", bs, bs, " ;:\"']+")
pattern <- paste0("[A-Za-z]:", sep, "[Uu]sers", sep, segment)
redact <- function(x) {
  if (is.character(x)) return(gsub(pattern, "<USER_HOME>", as.character(x), perl = TRUE))
  if (is.data.frame(x)) {
    for (n in names(x)) x[[n]] <- redact(x[[n]])
    return(x)
  }
  if (is.list(x)) return(lapply(x, redact))
  x
}
json_form <- function(x) {
  if (is.data.frame(x)) {
    for (n in names(x)) x[[n]] <- json_form(x[[n]])
    return(x)
  }
  if (inherits(x, "POSIXt")) return(format(x, "%Y-%m-%dT%H:%M:%OS6Z", tz = "UTC"))
  if (is.numeric(x)) return(vapply(x, function(v) if (is.na(v)) NA_character_ else sprintf("%.17g", v), ""))
  if (is.logical(x)) return(as.logical(x))
  if (is.list(x)) return(lapply(x, json_form))
  x
}
count <- 0L
for (folder in a) {
  resolved <- normalizePath(folder, winslash = "/", mustWork = TRUE)
  stopifnot(startsWith(resolved, "E:/ledgr-tmp/pin-port-all/"))
  for (file in list.files(resolved, pattern = "_tables[.]rds$", recursive = TRUE, full.names = TRUE)) {
    value <- redact(readRDS(file))
    # Earlier development captures also kept a redundant native sweep object.
    # The canonical tables and public witnesses contain all used evidence.
    if ("raw_sweeps" %in% names(value)) value$raw_sweeps <- NULL
    saveRDS(value, file)
    jsonlite::write_json(json_form(value), sub("[.]rds$", ".json", file),
      dataframe = "rows", auto_unbox = TRUE, na = "null", null = "null", digits = NA)
    count <- count + 1L
  }
}
cat(count, "scratch captures redacted\n")
