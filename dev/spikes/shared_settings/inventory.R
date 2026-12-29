# Investigation B: a static count of setting-sensitive SQL forms in R/.
#
# Usage: Rscript --vanilla dev/spikes/shared_settings/inventory.R <package root> <out dir>
#
# Line-based and heuristic. SQL in ledgr is built with paste0() across lines,
# so a clause and its direction can sit on different lines; a count here is
# a lead for sizing, not a per-statement verdict. Writes inventory.csv
# (file, class, lines) and inventory_lines.csv (every counted line).
#
# Classes
#   order_no_direction   ORDER BY whose own line names neither ASC nor DESC
#   order_text_default   ORDER BY on an identifier column, not encode()d and
#                        without COLLATE
#   order_protected      ORDER BY through encode() or an explicit COLLATE
#   equal_text_default   identifier column compared with = or IN, not encode()d
#   equal_protected      comparison through encode() or COLLATE
#   group_text_default   GROUP BY, PARTITION BY or DISTINCT on an identifier
#                        column, not encode()d
#   division             a SQL line that divides with a single slash

a <- commandArgs(trailingOnly = TRUE)
root <- a[[1L]]; out_dir <- a[[2L]]
files <- list.files(file.path(root, "R"), pattern = "[.]R$", full.names = TRUE)
id <- "(run_id|snapshot_id|instrument_id|parent_instrument_id|set_id|fact_id|universe_id|venue_id|sweep_id|session_id|candidate_key|candidate_id|owner_kind|parent_id|member|source|label|tag|key|family|scope_id|table_name)"
sql_line <- "(SELECT |FROM |WHERE | JOIN |ORDER BY|GROUP BY|PARTITION BY|DISTINCT |INSERT INTO|UPDATE |DELETE FROM| AND | ON )"
rows <- list()
for (file in files) {
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  keep <- grepl("\"", lines, fixed = TRUE) & grepl(sql_line, lines) & !grepl("^\\s*#", lines)
  for (i in which(keep)) {
    x <- lines[[i]]
    protected <- grepl("encode\\(|COLLATE", x)
    hit <- character()
    if (grepl("ORDER BY", x, fixed = TRUE)) {
      if (!grepl("\\b(ASC|DESC)\\b", x)) hit <- c(hit, "order_no_direction")
      order_part <- sub("^.*ORDER BY", "", x)
      if (protected) hit <- c(hit, "order_protected") else
        if (grepl(paste0("\\b", id, "\\b"), order_part)) hit <- c(hit, "order_text_default")
    }
    if (grepl(paste0("\\b", id, "\\s*(=|IN \\(|<>|IS DISTINCT FROM)"), x)) {
      hit <- c(hit, if (protected) "equal_protected" else "equal_text_default")
    }
    if (!protected && grepl(paste0("(GROUP BY|PARTITION BY|DISTINCT)[^\"]*\\b", id, "\\b"), x)) hit <- c(hit, "group_text_default")
    if (grepl("[a-z_)] / [a-zA-Z_(0-9]", x) && grepl("SELECT|AS |MIN\\(|MAX\\(|SUM\\(", x)) hit <- c(hit, "division")
    for (class in unique(hit)) rows[[length(rows) + 1L]] <- data.frame(file = basename(file), line = i, class = class,
      text = substr(trimws(x), 1L, 160L), stringsAsFactors = FALSE)
  }
}
found <- do.call(rbind, rows)
counts <- stats::aggregate(line ~ file + class, found, length)
names(counts)[[3L]] <- "lines"
counts <- counts[order(counts$class, -counts$lines, counts$file), ]
utils::write.csv(counts, file.path(out_dir, "inventory.csv"), row.names = FALSE, fileEncoding = "UTF-8")
utils::write.csv(found, file.path(out_dir, "inventory_lines.csv"), row.names = FALSE, fileEncoding = "UTF-8")
total <- stats::aggregate(lines ~ class, counts, sum)
total$files <- stats::aggregate(file ~ class, counts, length)$file
print(total, row.names = FALSE)
cat("\nfiles with the most unprotected identifier comparisons\n")
print(utils::head(counts[counts$class == "equal_text_default", c("file", "lines")], 12L), row.names = FALSE)
cat("\nfiles with identifier ORDER BY on the default collation\n")
print(utils::head(counts[counts$class == "order_text_default", c("file", "lines")], 12L), row.names = FALSE)
