# LDG-3285 (Cut 28): the refusal census. Joins every refusal and assertion
# site (refusal_sites.csv) with the switch plan of its function
# (switch_list.csv, name_map.csv) and the debug-site classes. A site in a
# package function the switch leaves unchanged keeps its production refusal
# unchanged, with its existing tests; every other site needs a row in the
# hand-written dispositions file. The census fails on a site with no
# disposition, a disposition for no site, or a disposition outside the
# vocabulary.
#   Rscript refusal_census.R --evidence=<ldg3285 dir> [--dispositions=<csv>]
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
ev <- arg("evidence")
s <- utils::read.csv(file.path(ev, "refusal_sites.csv"), stringsAsFactors = FALSE)
pl <- utils::read.csv(file.path(ev, "list", "switch_list.csv"), stringsAsFactors = FALSE)
nm <- utils::read.csv(file.path(ev, "list", "name_map.csv"), stringsAsFactors = FALSE)
lean <- grepl("^dev/", s$file)
s$plan <- ifelse(lean, paste0("lean:", nm$plan[match(s$fn, nm$lean_fn)]), pl$plan[match(s$fn, pl$fn)])
s$plan[is.na(s$plan) | s$plan == "lean:NA"] <- "not a function"
auto <- s$plan %in% c("unchanged", "keep_inert")
s$disposition <- ifelse(s$plan == "unchanged", "production_unchanged", ifelse(s$plan == "keep_inert", "kept_inert", ""))
s$authority <- ifelse(s$plan == "unchanged", "the switch leaves the function unchanged; its existing tests stay",
                      ifelse(s$plan == "keep_inert", "Cut 27 decision 10", ""))
need <- s[!auto, ]
utils::write.csv(need, file.path(ev, "census", "sites_needing_disposition.csv"), row.names = FALSE)
cat("sites", nrow(s), "; automatic", sum(auto), "; needing a disposition", nrow(need), "\n")
print(table(need$plan))
d_path <- arg("dispositions")
if (!is.null(d_path)) {
  vocab <- c("production_unchanged", "production_moved_verbatim", "production_retained_elsewhere", "debug_only", "retired", "not_a_refusal")
  d <- utils::read.csv(d_path, stringsAsFactors = FALSE)
  miss <- setdiff(need$site_id, d$site_id); extra <- setdiff(d$site_id, need$site_id)
  bad <- d$site_id[!d$disposition %in% vocab | !nzchar(d$authority)]
  dup <- d$site_id[duplicated(d$site_id)]
  i <- match(d$site_id, s$site_id)
  s$disposition[i] <- d$disposition; s$authority[i] <- d$authority
  s$boundary <- ""; s$boundary[i] <- d$boundary
  s$witness <- ""; s$witness[i] <- d$witness
  utils::write.csv(s, file.path(ev, "census", "refusal_census.csv"), row.names = FALSE)
  cat("dispositions:", nrow(d), "\n"); print(table(d$disposition))
  if (length(miss) || length(extra) || length(bad) || length(dup)) {
    cat("missing:", head(miss, 20), "\nunknown:", extra, "\nbad:", bad, "\nduplicated:", dup, "\n"); quit(status = 1L)
  }
  cat("census complete: every site has a disposition\n")
}
