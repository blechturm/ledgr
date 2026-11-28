# O6 (LDG-3292, its fourth acceptance item): translates every registered gate
# mutation of loop_parity.R (loop_mutations, text edits of the deleted
# dev/lean_core sources) to its site in the switched package's R/ sources at a
# given commit, with the scripted move's own renames (evidence/ldg3287:
# name_map.csv, apply_move.R's symbol rule). Loads no ledgr.
#
#   Rscript o6_translate.R --repo=<worktree> --commit=<sha> --out=<sites.csv>
#     [--reanchor=<o6_reanchor.csv>]
#
# Per edit: the new function (a closure keeps its inner name, a moved or
# merged function its new name), the file in R/ that assigns it once, the
# anchor and inserted lines after the rename, and a status: ok (the anchor
# is one line of that function's own body, exactly), reanchored (an entry in
# --reanchor, keyed by mutation and edit number, gives the new site by hand),
# anchor_missing, function_missing, or harness (the edit reads a retired
# harness binding other than the reach marker). The reach marker
# `lean_entry$variant_reached <- TRUE` becomes
# `base::assign(".o6_reached", TRUE, envir = .GlobalEnv)`.
argv <- commandArgs(TRUE)
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
repo <- normalizePath(arg("repo"), winslash = "/", mustWork = TRUE)
commit <- arg("commit")
p <- file.path(repo, "dev/lean_core/parity")
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())

# The registry, evaluated from loop_parity.R's source (its constructors only).
x <- readLines(file.path(p, "loop_parity.R"), warn = FALSE)
s <- grep("^loop_mutations <- list\\(", x)
src <- NULL
for (e in seq(s + 1L, length(x))) { t <- tryCatch(parse(text = x[s:e]), error = function(err) NULL); if (!is.null(t)) { src <- x[s:e]; break } }
reg_env <- new.env()
sys.source(file.path(p, "loop_edits.R"), envir = reg_env)
eval(parse(text = x[grep("^edit <- lean_edit", x):(s - 1L)]), reg_env)
eval(parse(text = src), reg_env)
muts <- get("loop_mutations", reg_env)
marker_old <- "lean_entry$variant_reached <- TRUE"
marker_new <- "base::assign(\".o6_reached\", TRUE, envir = .GlobalEnv)"

# The scripted move's renames (apply_move.R lines 30-39, hand merges included
# here: their new owner is the merged function).
map <- rd(file.path(p, "evidence/ldg3287/name_map.csv"))
ren <- map[map$plan %in% c("move", "merge", "replace", "closure", "rename") & nzchar(map$new_name), ]
from <- sub("^.*/", "", ren$lean_name); to <- sub("^.*/", "", ren$new_name)
ord <- order(-nchar(from)); from <- from[ord]; to <- to[ord]
to_code <- ifelse(make.names(to) == to | startsWith(to, "."), to, paste0("`", to, "`"))
rename <- function(v) {
  v <- gsub(marker_old, marker_new, v, fixed = TRUE)
  v <- gsub(".lean_debug", ".ledgr_debug", v, fixed = TRUE)
  for (k in seq_along(from)) v <- gsub(paste0("(?<![A-Za-z0-9_.])", gsub(".", "\\.", from[k], fixed = TRUE), "(?![A-Za-z0-9_.])"), to_code[k], v, perl = TRUE)
  v
}
new_fn <- function(fn) {
  hit <- map[sub("^.*/", "", map$lean_name) == fn & nzchar(map$new_name), ]
  if (nrow(hit) >= 1L) return(sub("^.*/", "", hit$new_name[[1L]]))
  if (fn %in% c("tick", "feature_fn", "run_loop", "schedule_fn", "grow", "check_uncovered")) return(fn)
  NA_character_
}

# The R/ sources at the commit.
files <- system2("git", c("-C", repo, "ls-tree", "--name-only", commit, "R/"), stdout = TRUE)
files <- files[grepl("[.]R$", files)]
srcs <- lapply(stats::setNames(files, files), function(f) system2("git", c("-C", repo, "show", paste0(commit, ":", f)), stdout = TRUE))
ranges <- lapply(srcs, function(v) tryCatch(lean_assigned_ranges_env(v), error = function(e) NULL))
lean_assigned_ranges_env <- get("lean_assigned_ranges", reg_env)
ranges <- lapply(srcs, function(v) tryCatch(lean_assigned_ranges_env(v), error = function(e) NULL))

`%||%` <- function(a, b) if (is.null(a)) b else a
re <- if (nzchar(arg("reanchor", ""))) rd(arg("reanchor")) else
  data.frame(mutation = character(), edit = character(), file = character(), fn = character(), at = character(),
             lines = character(), where = character(), reason = character(), error_override = character(),
             tables_override = character())
rows <- list()
for (nm in names(muts)) {
  eds <- muts[[nm]]$edits
  for (j in seq_along(eds)) {
    ed <- eds[[j]]
    lines <- ed$lines
    if (isTRUE(ed$mark)) lines <- c(marker_old, lines)
    nf <- new_fn(ed$fn); at <- rename(ed$at); nl <- rename(lines)
    status <- "ok"; file <- NA_character_; note <- ""
    r <- re[re$mutation == nm & re$edit == as.character(j), ]
    if (nrow(r) == 1L) {
      file <- r$file; nf <- r$fn; at <- r$at; nl <- if (nzchar(r$lines)) strsplit(r$lines, "\n", fixed = TRUE)[[1L]] else character()
      ed$where <- r$where; status <- "reanchored"; note <- r$reason
    }
    if (any(grepl("lean_entry|lean_workers|lean_loop_last_times|lean_watch|hooks\\$", c(nl, at)))) {
      status <- "harness"; note <- "reads a retired harness binding"
    } else if (is.na(nf)) {
      status <- "function_missing"; note <- sprintf("no new name for %s", ed$fn)
    } else if (status == "ok" || status == "reanchored") {
      cand <- names(ranges)[vapply(ranges, function(a) !is.null(a) && sum(a$name == nf) == 1L, logical(1L))]
      if (!is.na(file)) cand <- intersect(cand, file)
      if (length(cand) != 1L) {
        status <- "function_missing"; note <- sprintf("%s is assigned once in %d R/ files", nf, length(cand))
      } else {
        file <- cand
        a <- ranges[[file]]; rg <- unlist(a[a$name == nf, c("from", "to")])
        body <- srcs[[file]][rg[[1L]]:rg[[2L]]]
        hits <- sum(body == at)
        if (hits != 1L) {
          status <- "anchor_missing"
          d <- utils::adist(trimws(at), trimws(body))
          note <- sprintf("anchor matches %d times; nearest line: %s", hits, body[which.min(d)])
        }
      }
    }
    err <- paste(muts[[nm]]$error, collapse = ""); tabs <- paste(muts[[nm]]$tables, collapse = "")
    # A re-anchored variant may restate its signal (a reason is required):
    # "<none>" empties the pattern.
    ov <- re[re$mutation == nm & nzchar(re$error_override %||% character(0)), ]
    if (nrow(ov)) err <- if (ov$error_override[[1L]] == "<none>") "" else ov$error_override[[1L]]
    ov <- re[re$mutation == nm & nzchar(re$tables_override %||% character(0)), ]
    if (nrow(ov)) tabs <- if (ov$tables_override[[1L]] == "<none>") "" else ov$tables_override[[1L]]
    rows[[length(rows) + 1L]] <- data.frame(mutation = nm, expect = muts[[nm]]$expect, edit = j, old_file = ed$file, old_fn = ed$fn,
      file = file, fn = nf, where = ed$where, at = at, lines = paste(nl, collapse = "\n"), status = status, note = note,
      error = err, tables = tabs, stringsAsFactors = FALSE)
  }
}
out <- do.call(rbind, rows)
utils::write.csv(out, arg("out"), row.names = FALSE)
print(table(out$status))
st <- tapply(out$status, out$mutation, function(s) all(s %in% c("ok", "reanchored")))
cat(sum(st), "of", length(st), "mutations fully sited\n")
