# Cut 37 (LDG-3333) scratch: reconciles census.csv with the library walk.
#   Rscript census_reconcile37.R <old census.csv> <census_walk.csv> <tree> <new census.csv> <report dir>
# Helpers: exactly the walk's. Surviving rows keep category and binding;
# first_root comes from the walk; location from a static scan of <tree>/R
# (the same pattern census.R uses with --source, without loading the tree).
# New helpers are classified below, by reading each one.
a <- commandArgs(TRUE)
old <- utils::read.csv(a[[1L]], stringsAsFactors = FALSE)
walk <- utils::read.csv(a[[2L]], stringsAsFactors = FALSE)
tree <- a[[3L]]
report <- a[[5L]]
dir.create(report, recursive = TRUE, showWarnings = FALSE)

where <- character()
for (f in list.files(file.path(tree, "R"), pattern = "[.]R$", full.names = TRUE)) {
  lines <- readLines(f, warn = FALSE)
  hit <- regmatches(lines, regexec("^([A-Za-z0-9_.]+) <- function", lines))
  for (i in which(lengths(hit) == 2L)) {
    name <- hit[[i]][[2L]]
    if (!is.null(where[name]) && !is.na(where[name])) stop("defined twice: ", name)
    where[[name]] <- paste0("R/", basename(f), ":", i)
  }
}
if (anyNA(where[walk$helper])) stop("no source location: ", paste(walk$helper[is.na(where[walk$helper])], collapse = ", "))

reason <- function(category) {
  r <- unique(old$binding[old$category == category])
  if (length(r) != 1L) stop("category without one reason: ", category)
  r
}
infrastructure <- c(
  # The rule-5 snapshot hash engine and its SQL (R/snapshot-hash-sql.R,
  # R/snapshots-hash.R): they compute or verify the snapshot hash itself.
  grep("^ledgr_r5_", walk$helper, value = TRUE), "ledgr_snapshot_hash_instrument_field",
  # Connection close, the snapshot header read, and the sealed-status guard
  # over that header (preparation reads status, root and seal metadata).
  "ledgr_close_duckdb", "ledgr_snapshot_read_header", "ledgr_feature_snapshot_header")
fold_facts <- c(
  # Callees of ledgr_history_membership_segment_counts(), already a fold-facts
  # row: they count membership segments for the substrate's segment guard.
  "ledgr_history_membership_header_count", "ledgr_history_membership_mixed_count")
engine <- c("ledgr_prepare_bars", "ledgr_hydrate", "ledgr_chunk_width", "ledgr_bar_axis")
added <- setdiff(walk$helper, old$helper)
classified <- c(infrastructure, fold_facts, engine)
if (!setequal(added, classified) || anyDuplicated(classified)) {
  stop("added helpers and classifications differ: ",
       paste(c(setdiff(added, classified), setdiff(classified, added)), collapse = ", "))
}
if (!all(walk$bound[match(engine, walk$helper)]) || any(walk$bound[match(c(infrastructure, fold_facts), walk$helper)])) {
  stop("a classification disagrees with the engine's bound list")
}
new_rows <- rbind(
  data.frame(helper = infrastructure, category = "infrastructure", binding = reason("infrastructure")),
  data.frame(helper = fold_facts, category = "fold facts", binding = reason("fold facts")),
  data.frame(helper = engine, category = "input mapping and treatment (substrate construction included)",
             binding = "engine version"))
kept <- old[old$helper %in% walk$helper, c("helper", "category", "binding")]
all_rows <- rbind(kept, new_rows)
all_rows <- all_rows[match(walk$helper, all_rows$helper), ]
new <- data.frame(helper = walk$helper, location = unname(where[walk$helper]), first_root = walk$first_root,
                  category = all_rows$category, binding = all_rows$binding, stringsAsFactors = FALSE)
new <- new[order(new$location, new$helper, method = "radix"), ]
con <- file(a[[4L]], open = "wb")
utils::write.csv(new, con, row.names = FALSE, eol = "\r\n")
close(con)

# ---- report ------------------------------------------------------------------
removed <- old[!old$helper %in% walk$helper, ]
m <- merge(old, new, by = "helper", suffixes = c(".old", ".new"))
semantic <- m[m$category.old != m$category.new | m$binding.old != m$binding.new, ]
cat("old rows", nrow(old), "new rows", nrow(new), "removed", nrow(removed), "added", length(added), "surviving", nrow(m), "\n")
cat("surviving rows with a changed category or binding:", nrow(semantic), "\n")
cat("surviving rows with a changed location:", sum(m$location.old != m$location.new),
    "; with a changed first_root:", sum(m$first_root.old != m$first_root.new), "\n")
cat("added by category:\n")
print(table(new$category[new$helper %in% added]))
utils::write.csv(removed[c("helper", "category")], file.path(report, "census_removed.csv"), row.names = FALSE)
utils::write.csv(new[new$helper %in% added, c("helper", "location", "first_root", "category")],
                 file.path(report, "census_added.csv"), row.names = FALSE)
utils::write.csv(m[m$location.old != m$location.new, c("helper", "location.old", "location.new")],
                 file.path(report, "census_relocated.csv"), row.names = FALSE)
if (nrow(semantic) > 0L) quit(save = "no", status = 1L)
