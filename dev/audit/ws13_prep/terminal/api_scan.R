# WS13 readiness, priority 6: static scan of certification scripts against
# the release's public API. Reads files at origin/release/v0.3.0 through git
# (no checkout), extracts every ledgr_* call and every ledgr:: / ledgr:::
# reference, and classifies each name as exported, internal (defined in R/
# but not exported) or missing (defined nowhere in R/). Also lists every
# Rscript/source target that does not exist at the release. Nothing is run.
#
# Usage: Rscript api_scan.R <ledgr git checkout> <output dir>

args <- commandArgs(TRUE)
stopifnot(length(args) == 2L)
repo <- args[[1L]]
out_dir <- args[[2L]]
ref <- "origin/release/v0.3.0"
git <- function(...) system2("git", c("-C", repo, ...), stdout = TRUE)
show <- function(path) git("show", paste0(ref, ":", path))
tree <- git("ls-tree", "-r", "--name-only", ref)

ns_lines <- show("NAMESPACE")
exports <- sub("^export\\((.*)\\)$", "\\1", grep("^export\\(", ns_lines, value = TRUE))
r_files <- grep("^R/.*[.]R$", tree, value = TRUE)
defined <- unique(unlist(lapply(r_files, function(f) {
  x <- show(f)
  m <- regmatches(x, regexpr("^`?[A-Za-z.][A-Za-z0-9._]*`?\\s*(<-|=)\\s*function", x))
  gsub("`", "", sub("\\s*(<-|=)\\s*function$", "", m))
})))

targets <- c(
  grep("^dev/bench/v0_2_2_long_window_regression/[^/]*[.]R$", tree, value = TRUE),
  grep("^dev/bench/v0_2_3_install_floor/[^/]*[.]R$", tree, value = TRUE),
  grep("^tools/[^/]*[.]R$", tree, value = TRUE),
  grep("^dev/build-site[.]R$", tree, value = TRUE),
  grep("^dev/fold_phase_check/.*[.]R$", tree, value = TRUE),
  grep("^dev/pin_reference/.*[.]R$", tree, value = TRUE)
)

rows <- list()
missing_files <- list()
for (f in targets) {
  x <- show(f)
  x_code <- sub("#.*$", "", x)
  for (i in seq_along(x_code)) {
    calls <- unique(c(
      regmatches(x_code[i], gregexpr("ledgr:{2,3}[A-Za-z.][A-Za-z0-9._]*", x_code[i]))[[1L]],
      regmatches(x_code[i], gregexpr("(?<![A-Za-z0-9._:$])ledgr_[A-Za-z0-9._]*(?=\\s*\\()", x_code[i], perl = TRUE))[[1L]]
    ))
    for (call in calls) {
      name <- sub("^ledgr:{2,3}", "", call)
      status <- if (name %in% exports) "exported" else if (name %in% defined) "internal" else "missing"
      if (status == "internal") {
        status <- if (grepl("^ledgr::[^:]", call)) "internal via ::" else if (grepl("^ledgr:::", call)) "internal" else "internal, bare (needs load_all)"
      }
      rows[[length(rows) + 1L]] <- data.frame(script = f, line = i, symbol = call, status = status,
                                              stringsAsFactors = FALSE)
    }
    # Script targets named in Rscript/source/file.path calls.
    refs <- regmatches(x_code[i], gregexpr("(tools|dev)/[A-Za-z0-9_./-]+[.]R", x_code[i]))[[1L]]
    for (r in refs) if (!r %in% tree) {
      missing_files[[length(missing_files) + 1L]] <- data.frame(script = f, line = i, target = r,
                                                                stringsAsFactors = FALSE)
    }
  }
}
rows <- unique(do.call(rbind, rows))
missing_files <- if (length(missing_files)) unique(do.call(rbind, missing_files)) else
  data.frame(script = character(), line = integer(), target = character())

# Locally defined helpers inside the scanned scripts are not product calls.
local_defs <- unique(unlist(lapply(targets, function(f) {
  x <- show(f)
  m <- regmatches(x, regexpr("^\\s*ledgr_[A-Za-z0-9._]*\\s*(<-|=)\\s*function", x))
  trimws(sub("\\s*(<-|=)\\s*function$", "", m))
})))
rows$status[rows$status == "missing" & rows$symbol %in% local_defs] <- "script-local"

out <- c(
  sprintf("# Static API scan at %s (%s)", ref, git("rev-parse", "--short", ref)),
  sprintf("Scanned %d scripts; %d exports, %d functions defined in R/.", length(targets), length(exports), length(defined)),
  "",
  "## Calls not exported at the release",
  "| script | line | symbol | status |",
  "| --- | --- | --- | --- |",
  with(rows[rows$status %in% c("missing", "internal via ::"), ], sprintf("| %s | %d | %s | %s |", script, line, symbol, status)),
  "",
  "## Internal calls (defined in R/, not public)",
  "| script | symbol | status | lines |",
  "| --- | --- | --- | --- |",
  {
    int <- rows[startsWith(rows$status, "internal") & rows$status != "internal via ::", ]
    if (nrow(int)) {
      key <- unique(int[c("script", "symbol", "status")])
      vapply(seq_len(nrow(key)), function(j) {
        l <- int$line[int$script == key$script[j] & int$symbol == key$symbol[j]]
        sprintf("| %s | %s | %s | %s |", key$script[j], key$symbol[j], key$status[j], paste(l, collapse = ", "))
      }, "")
    } else character()
  },
  "",
  "## Script targets that do not exist at the release",
  "| script | line | target |",
  "| --- | --- | --- |",
  with(missing_files, sprintf("| %s | %d | %s |", script, line, target)),
  "",
  "## Scripts scanned",
  paste0("- ", targets)
)
writeLines(out, file.path(out_dir, "api_scan.md"), useBytes = TRUE)
cat(out, sep = "\n")
