# WS132 (inside Cut 64): the catalogue delta of the member digest column.
#
# Usage: Rscript --vanilla dev/spikes/membership_axis/catalogue_delta.R <ledgr library> <out dir> [duckdb library]
#
# Renders ledgr's current schema definition twice in private in-memory
# databases: as it is, and with `run_diagnostic_pulses` carrying the proposed
# `member_digest` column and its format check. It then reads both through
# ledgr's own normalized catalogue and writes the rows that differ. Nothing
# in the package is changed and no store is touched. This is the input WS126
# needs for the one combined format transition; it assigns no schema number.
#
# <ledgr library> is an installed build with SOURCE_COMMIT.txt beside the
# package folder. [duckdb library], when given, is put first on the library
# path so the same build can be read under another DuckDB version.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 2L, dir.exists(a[[2L]]))
if (length(a) >= 3L) .libPaths(c(a[[3L]], .libPaths()))
lib <- normalizePath(a[[1L]], winslash = "/")
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
duckdb_version <- as.character(utils::packageVersion("duckdb"))

proposed <- paste(
  "CREATE TABLE run_diagnostic_pulses(",
  "run_id VARCHAR, ts_utc TIMESTAMP, base_seq INTEGER NOT NULL,",
  "cells INTEGER NOT NULL, holds INTEGER NOT NULL,",
  "member_digest VARCHAR NOT NULL,",
  "CHECK((base_seq >= 0)), CHECK((cells >= 1)),",
  "CHECK(((holds >= 0) AND (holds <= cells))),",
  "CHECK(regexp_full_match(member_digest, '[0-9a-f]{64}')),",
  "PRIMARY KEY(run_id, ts_utc))"
)

# Replace the one statement that creates run_diagnostic_pulses.
current <- ledgr:::ledgr_current_schema_definition()
stopifnot(grepl("^CREATE TABLE run_diagnostic_pulses\\(", current$tables[["run_diagnostic_pulses"]]))
changed <- current
changed$tables[["run_diagnostic_pulses"]] <- proposed

catalogue <- function(definition) {
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr:::ledgr_schema_render_current(con, definition)
  # The format check, exercised on the engine that will enforce it.
  if (identical(definition, changed)) {
    try_insert <- function(digest) {
      tryCatch({
        DBI::dbExecute(con, "INSERT INTO run_diagnostic_pulses VALUES ('r', TIMESTAMP '2020-01-01', 0, 1, 0, ?)", params = list(digest))
        DBI::dbExecute(con, "DELETE FROM run_diagnostic_pulses")
        "accepted"
      }, error = function(e) "refused")
    }
    empty <- "9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2"
    cat("format check:",
        "\n  the empty-list digest:", try_insert(empty),
        "\n  upper case:", try_insert(toupper(empty)),
        "\n  63 characters:", try_insert(substr(empty, 1L, 63L)),
        "\n  65 characters:", try_insert(paste0(empty, "0")),
        "\n  a non-hex character:", try_insert(sub("^9", "g", empty)),
        "\n  NULL:", try_insert(NA_character_), "\n")
  }
  ledgr:::ledgr_schema_normalized_catalogue(con)
}
before <- catalogue(current)
after <- catalogue(changed)

rows <- function(x) {
  if (is.data.frame(x)) {
    if (nrow(x) == 0L) return(character())
    return(do.call(paste, c(lapply(names(x), function(n) paste0(n, "=", as.character(x[[n]]))), sep = " ; ")))
  }
  as.character(x)
}
out <- list()
for (part in union(names(before), names(after))) {
  old <- rows(before[[part]])
  new <- rows(after[[part]])
  for (r in setdiff(new, old)) out[[length(out) + 1L]] <- data.frame(part = part, change = "added", row = r, stringsAsFactors = FALSE)
  for (r in setdiff(old, new)) out[[length(out) + 1L]] <- data.frame(part = part, change = "removed", row = r, stringsAsFactors = FALSE)
}
delta <- if (length(out)) do.call(rbind, out) else data.frame(part = character(), change = character(), row = character())
delta$build <- build
delta$duckdb <- duckdb_version
file <- file.path(a[[2L]], sprintf("catalogue_delta_%s_duckdb%s.csv", build, duckdb_version))
utils::write.csv(delta, file, row.names = FALSE, fileEncoding = "UTF-8")
cat("ledgr", build, "duckdb", duckdb_version, "| parts:", paste(names(after), collapse = ", "),
    "| rows added", sum(delta$change == "added"), "removed", sum(delta$change == "removed"), "\n")
for (i in seq_len(nrow(delta))) cat(sprintf("%-8s %-12s %s\n", delta$change[[i]], delta$part[[i]], delta$row[[i]]))
