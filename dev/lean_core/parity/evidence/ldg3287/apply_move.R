# LDG-3287 (Cut 28): the scripted move. Moves the lean modules into R/ under
# the committed name map and deletes the package functions the final plan
# replaces or deletes. A name outside the map fails the application.
#   Rscript apply_move.R --repo=<repository>
# Writes name_map.csv beside this script (LDG-3285's map plus
# name_map_additions.csv) and changes R/ and dev/lean_core/ in place.
#
# What it does not do (hand edits after it, each its own commit):
# - the merges whose package owner keeps its own code (deletion-readiness
#   seed v2 Section 4, addendum 1 rules 1, 2, 7 and 8 for the input
#   boundary): those lean functions keep their lean_ names here, so the
#   moved code runs exactly as the harness ran it until each is merged;
# - inside the envelope: the hooks' inert defaults, the old-engine fallback,
#   the coverage refusals and the class (b) comparators.
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
repo <- normalizePath(arg("repo"), winslash = "/", mustWork = TRUE)
here <- file.path(repo, "dev/lean_core/parity/evidence/ldg3287")
rd <- function(p) utils::read.csv(p, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
m <- rd(file.path(repo, "dev/lean_core/parity/evidence/ldg3285/list/name_map.csv"))
add <- rd(file.path(here, "name_map_additions.csv"))
pl <- rd(file.path(repo, "dev/lean_core/parity/evidence/ldg3285/list/switch_list.csv"))

# The committed map: one row per lean name.
map <- rbind(
  data.frame(lean_name = m$lean_fn, file = m$file, plan = m$plan, new_name = m$new_name, source = "ldg3285", stringsAsFactors = FALSE),
  data.frame(lean_name = add$lean_name, file = add$file, plan = add$plan, new_name = add$new_name, source = "additions", stringsAsFactors = FALSE))
stopifnot(!anyDuplicated(map$lean_name))
utils::write.csv(map, file.path(here, "name_map.csv"), row.names = FALSE)

# Lean functions merged by hand into a package owner that keeps its own code.
owner_plan <- pl$plan[match(map$new_name, pl$fn)]
hand <- map$lean_name[map$plan == "merge" & owner_plan %in% c("merge_owner", "keep_debug_check")]
# Renames applied as text on symbols: moves, body replacements (merge into a
# replace_body owner), the envelope replacement, closures (to their inner
# name) and the additions.
ren <- map[map$plan %in% c("move", "merge", "replace", "closure", "rename") & !map$lean_name %in% hand & nzchar(map$new_name), ]
from <- sub("^.*/", "", ren$lean_name); to <- sub("^.*/", "", ren$new_name)
ord <- order(-nchar(from)); from <- from[ord]; to <- to[ord]
to_code <- ifelse(make.names(to) == to | startsWith(to, "."), to, paste0("`", to, "`"))
dropped <- map$lean_name[map$plan %in% c("delete", "decided_by_seam_design")]
dropped <- c(dropped, ".lean_fill", ".lean_opening", ".lean_disposition")   # identical package constants

# Top-level definitions of a file, with the line range of each (and the
# comment lines directly above it).
blocks <- function(path) {
  ex <- parse(path, keep.source = TRUE); sr <- attr(ex, "srcref"); x <- readLines(path, warn = FALSE)
  out <- data.frame(name = character(), start = integer(), end = integer())
  for (i in seq_along(ex)) {
    e <- ex[[i]]
    nm <- if (is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=")) paste(deparse(e[[2L]]), collapse = "") else ""
    s <- sr[[i]][[1L]]
    while (s > 1L && grepl("^\\s*#", x[s - 1L])) s <- s - 1L
    out[nrow(out) + 1L, ] <- list(gsub("^`|`$", "", nm), s, sr[[i]][[3L]])
  }
  out
}
drop_lines <- function(x, b) { keep <- rep(TRUE, length(x)); for (k in seq_len(nrow(b))) keep[b$start[k]:b$end[k]] <- FALSE; x[keep] }

# Package functions the moved code replaces, and the plan's deletions.
replaced <- pl$fn[pl$plan == "replace_body"]
deleted <- pl$fn[pl$plan == "delete"]
gone <- c(replaced, deleted)
edits <- list()   # file -> new lines, written only after every check passes
for (f in list.files(file.path(repo, "R"), pattern = "[.]R$", full.names = TRUE)) {
  b <- blocks(f)
  hit <- b[b$name %in% gone, ]
  if (!nrow(hit)) next
  edits[[f]] <- drop_lines(readLines(f, warn = FALSE), hit)
  gone <- setdiff(gone, hit$name)
}
if (length(gone)) stop("planned package deletions not found: ", paste(gone, collapse = ", "))

# The moved modules and their files in R/.
target <- c("loop.R" = "fold-loop.R", "plan.R" = "fold-plan.R", "fifo.R" = "lot-kernel.R", "marks.R" = "fold-marks.R",
            "facts.R" = "fold-facts.R", "checks.R" = "fold-checks.R", "prepare.R" = "history-prepare.R")
pkg_names <- character()
for (f in list.files(file.path(repo, "R"), pattern = "[.]R$", full.names = TRUE)) pkg_names <- c(pkg_names, blocks(f)$name)
# Names a hand edit still removes after this script: deletions whose call
# sites sit in envelope code the hand edits rewrite.
pending <- map$lean_name[map$plan %in% c("delete", "refusal_census", "decided_by_seam_design")]
pending <- sub("^.*/", "", pending)
problems <- character()
moved <- list()
for (mod in names(target)) {
  src <- file.path(repo, "dev/lean_core", mod)
  b <- blocks(src)
  x <- drop_lines(readLines(src, warn = FALSE), b[b$name %in% dropped, ])
  x <- x[!grepl("^lean_prep\\$chunk <- NULL", x)]   # the setting's default lives in the env constructor below
  x <- gsub(".lean_debug", ".ledgr_debug", x, fixed = TRUE)
  for (k in seq_along(from)) x <- gsub(paste0("(?<![A-Za-z0-9_.])", gsub(".", "\\.", from[k], fixed = TRUE), "(?![A-Za-z0-9_.])"), to_code[k], x, perl = TRUE)
  x <- gsub("^\\.ledgr_prep <- new\\.env\\(parent = emptyenv\\(\\)\\)$", ".ledgr_prep <- list2env(list(chunk = NULL), parent = emptyenv())", x)
  tf <- tempfile(fileext = ".R"); writeLines(x, tf)
  # Every lean_ symbol left must be a hand merge or a pending hand deletion;
  # anything else is a name outside the map.
  pd <- utils::getParseData(parse(tf, keep.source = TRUE))
  syms <- unique(pd$text[pd$token %in% c("SYMBOL", "SYMBOL_FUNCTION_CALL", "SYMBOL_FORMALS", "SYMBOL_SUB")])
  left <- setdiff(grep("(^|_)\\.?lean_|^\\.lean", syms, value = TRUE), c(hand, pending))
  left <- left[grepl("^\\.?lean_|_lean_", left)]
  if (length(left)) problems <- c(problems, paste0(target[[mod]], ": names outside the map: ", paste(left, collapse = ", ")))
  # New names must not collide with package functions the plan keeps.
  clash <- intersect(blocks(tf)$name, setdiff(pkg_names, replaced))
  if (length(clash)) problems <- c(problems, paste0(target[[mod]], ": defines a name the package already has: ", paste(clash, collapse = ", ")))
  moved[[target[[mod]]]] <- x
}
if (length(problems)) stop(paste(problems, collapse = "\n"))

# Every check passed: write.
for (f in names(edits)) writeLines(edits[[f]], f)
for (t in names(moved)) writeLines(moved[[t]], file.path(repo, "R", t))
# The module files leave dev/lean_core/, with the harness and its loader;
# dev/lean_core/parity/ stays.
gone_dev <- file.path(repo, "dev/lean_core", c(names(target), "loop_harness.R", "loop_workers.R", "load.R"))
invisible(file.remove(gone_dev[file.exists(gone_dev)]))
cat("moved", length(target), "modules; package files edited:", paste(sort(basename(names(edits))), collapse = ", "), "\n")
cat("hand merges pending:", paste(hand, collapse = ", "), "\n")
left_pending <- character()
for (t in names(moved)) {
  pd <- utils::getParseData(parse(text = moved[[t]], keep.source = TRUE))
  left_pending <- c(left_pending, intersect(unique(pd$text[pd$token %in% c("SYMBOL", "SYMBOL_FUNCTION_CALL")]), pending))
}
cat("hand deletions pending (call sites left):", paste(sort(unique(left_pending)), collapse = ", "), "\n")
