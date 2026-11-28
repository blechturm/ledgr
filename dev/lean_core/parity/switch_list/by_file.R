# LDG-3285: the code the switch moves, deletes, merges and changes, by file
# (code lines: non-blank, non-comment), from switch_list.csv and the lean
# modules.
#   Rscript by_file.R --evidence=<ldg3285 dir> --tree=<repository>
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
ev <- arg("evidence"); tree <- arg("tree")
pl <- utils::read.csv(file.path(ev, "list", "switch_list.csv"), stringsAsFactors = FALSE)
nm <- utils::read.csv(file.path(ev, "list", "name_map.csv"), stringsAsFactors = FALSE)
pkg <- aggregate(lines ~ file + plan, pl[pl$plan != "unchanged", ], sum)
pkg <- reshape(pkg, idvar = "file", timevar = "plan", direction = "wide")
names(pkg) <- sub("^lines\\.", "", names(pkg)); pkg[is.na(pkg)] <- 0
lean_lines <- list()
for (f in unique(nm$file)) {
  exprs <- parse(file.path(tree, "dev", "lean_core", f), keep.source = TRUE)
  src <- attr(exprs, "srcref")
  for (i in seq_along(exprs)) {
    e <- exprs[[i]]
    if (!(is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=") && length(e) == 3L)) next
    n <- paste(deparse(e[[2L]]), collapse = "")
    txt <- as.character(src[[i]])
    lean_lines[[paste(f, n)]] <- data.frame(file = f, lean_fn = n, lines = sum(nzchar(trimws(txt)) & !grepl("^\\s*#", txt)))
  }
}
ll <- do.call(rbind, lean_lines)
ll$plan <- nm$plan[match(ll$lean_fn, nm$lean_fn)]
ll$plan[is.na(ll$plan)] <- "not a lean function (harness, top-level value or old seat)"
lean <- aggregate(lines ~ file + plan, ll, sum)
utils::write.csv(pkg, file.path(ev, "list", "by_file_package.csv"), row.names = FALSE)
utils::write.csv(lean, file.path(ev, "list", "by_file_lean.csv"), row.names = FALSE)
print(pkg, row.names = FALSE)
cat("\nlean modules:\n"); print(lean, row.names = FALSE)
cat("\ntotals: package lines deleted or merged away", sum(pl$lines[pl$plan %in% c("delete", "merged_into")], na.rm = TRUE),
    "; lean lines that move or merge", sum(ll$lines[ll$plan %in% c("move", "merge", "replace")]),
    "; lean lines deleted", sum(ll$lines[ll$plan == "delete"]), "\n")
