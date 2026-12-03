# Cut 29, LDG-3299: the closing counts of decision 11, by LDG-3294's counting rule (inventory.R):
# physical lines (`wc -l`), maintained test source wherever located, fixture data in bytes, R/ by the
# same convention, generated output and dev/test_cut/ apart.
#
# Maintained test source after the cut adds what the cut created outside tests/: the pin reference
# extractor (tools/extract-pin-reference.R, tools/pin-reference/) and the recorded refusal cases
# (dev/test_cut/pin_refusals/, read by the extractor's check). Moving maintained logic into
# dev/test_cut/ does not exempt it.
#
# The rebuilt fold layer = (a) every block of tests/testthat/test-fold-*.R; (b) every other block
# that names a non-exported scope function (inventory.R's static rule, scope_files.csv); (c) every
# block an LDG-3298 ledger row sends a fold-core block to; plus the helper functions those blocks
# name, transitively, each once; plus the checker share, the pin extractor and the refusal cases.
#
#   Rscript budgets.R --repo=<worktree> --lib=<installed build> --census=<census csv>[,<census csv>...] --out=<dir>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
repo <- arg("repo"); out <- arg("out"); here <- file.path(repo, "dev", "test_cut")
.libPaths(c(arg("lib"), .libPaths()))
dir.create(out, showWarnings = FALSE, recursive = TRUE)
rd <- function(p) utils::read.csv(p, stringsAsFactors = FALSE, colClasses = "character")
nlines <- function(p) length(readLines(p, warn = FALSE))
tdir <- file.path(repo, "tests", "testthat")
source(file.path(repo, "tests", "test-control-plane.R"))
pf <- ledgr_test_preflight(tdir)

ext <- do.call(rbind, lapply(unique(pf$file), function(f) {
  ex <- parse(file.path(tdir, f), keep.source = TRUE)
  idx <- which(vapply(ex, ledgr_test_is_block, logical(1)))
  sr <- attr(ex, "srcref")[idx]
  lines <- readLines(file.path(tdir, f), warn = FALSE)
  data.frame(file = f, line = vapply(sr, function(s) s[[1L]], 1L), last = vapply(sr, function(s) s[[3L]], 1L),
             text = vapply(sr, function(s) paste(lines[s[[1L]]:s[[3L]]], collapse = "\n"), ""))
}))
inv <- merge(pf, ext, by = c("file", "line"))
if (nrow(inv) != nrow(pf)) stop("block extents do not match the preflight", call. = FALSE)
inv$lines <- inv$last - inv$line + 1L

# (b) direct references to non-exported scope functions.
scope <- rd(file.path(here, "scope_files.csv"))
scope_defs <- unique(unlist(lapply(file.path(repo, "R", basename(scope$file)), function(p) {
  if (!file.exists(p)) return(character())
  ex <- parse(p, keep.source = FALSE)
  nm <- vapply(ex, function(e) if (is.call(e) && is.name(e[[1L]]) && as.character(e[[1L]]) %in% c("<-", "=") && is.name(e[[2L]]) &&
    is.call(e[[3L]]) && identical(e[[3L]][[1L]], as.name("function"))) as.character(e[[2L]]) else NA_character_, "")
  nm[!is.na(nm)]
})))
internal <- setdiff(scope_defs, getNamespaceExports(asNamespace("ledgr")))
internal <- internal[grepl("^[A-Za-z][A-Za-z0-9._]*$", internal)]
word <- function(n) paste0("(?<![A-Za-z0-9._])", gsub(".", "[.]", n, fixed = TRUE), "(?![A-Za-z0-9._])")
direct <- vapply(inv$text, function(t) any(vapply(internal, function(n) grepl(word(n), t, perl = TRUE), logical(1))), logical(1))

# (c) destinations of fold-core ledger rows.
led <- rd(file.path(repo, "dev", "test_cut", "evidence", "ldg3298", "blocks.csv"))
led <- led[led$fold_core == "TRUE" & nzchar(led$new_file), ]
dest_file <- basename(led$new_file)
dest <- (inv$block_id %in% led$new_block_id[nzchar(led$new_block_id)]) |
  paste(inv$file, inv$title) %in% paste(dest_file, led$new_title)

inv$fold_file <- grepl("^test-fold-", inv$file)
inv$fold_direct <- direct
inv$fold_dest <- dest
inv$fold_layer <- inv$fold_file | inv$fold_direct | inv$fold_dest

hfiles <- list.files(tdir, "^helper.*[.][rR]$", full.names = TRUE)
hdefs <- do.call(rbind, lapply(hfiles, function(p) {
  ex <- parse(p, keep.source = TRUE); sr <- attr(ex, "srcref")
  ok <- vapply(ex, function(e) is.call(e) && is.name(e[[1L]]) && as.character(e[[1L]]) %in% c("<-", "=") && is.name(e[[2L]]), logical(1L))
  if (!any(ok)) return(NULL)
  data.frame(helper_file = basename(p), name = vapply(ex[ok], function(e) as.character(e[[2L]]), ""),
             lines = vapply(sr[ok], function(s) s[[3L]] - s[[1L]] + 1L, 1L),
             text = vapply(sr[ok], function(s) paste(as.character(s), collapse = "\n"), ""))
}))
names_in <- function(txt) hdefs$name[vapply(hdefs$name, function(n) grepl(word(n), txt, perl = TRUE), logical(1L))]
used <- names_in(paste(inv$text[inv$fold_layer], collapse = "\n")); frontier <- used
while (length(frontier)) {
  nxt <- setdiff(names_in(paste(hdefs$text[hdefs$name %in% frontier], collapse = "\n")), used)
  used <- c(used, nxt); frontier <- nxt
}
hdefs$used_by_fold_layer <- hdefs$name %in% used
hdefs$text <- NULL

test_r <- list.files(file.path(repo, "tests"), "[.][rR]$", recursive = TRUE, full.names = TRUE)
test_yml <- list.files(file.path(repo, "tests"), "[.]yml$", full.names = TRUE)
runner <- file.path(repo, "tools", c("run-test-profile.R", "check-test-gate.R", "prepare-cran-test-library.R",
                                     "check-release-test-profiles.R", "run-heavy-protocol.R",
                                     "check-heavy-protocol.R", "check-coverage.R"))
runner <- runner[file.exists(runner)]
extractor <- c(file.path(repo, "tools", "extract-pin-reference.R"),
               list.files(file.path(repo, "tools", "pin-reference"), "[.][rR]$", full.names = TRUE))
refusals <- list.files(file.path(here, "pin_refusals"), "[.][rR]$", full.names = TRUE)
fixtures <- list.files(file.path(tdir, "fixtures"), recursive = TRUE, full.names = TRUE)
fixtures <- fixtures[!grepl("[.][rR]$", fixtures)]
generated <- file.path(repo, "tests", "claims-index.md")
r_files <- list.files(file.path(repo, "R"), "[.][rR]$", full.names = TRUE)
tool_files <- setdiff(Filter(function(p) !dir.exists(p), list.files(here, full.names = TRUE)), refusals)
census <- do.call(rbind, lapply(strsplit(arg("census"), ",", fixed = TRUE)[[1L]], rd))
L <- function(ps) sum(vapply(ps, nlines, 1L))

v <- list(
  "test R files (tests/**/*.R)" = L(test_r),
  "test metadata (tests/*.yml)" = L(test_yml),
  "test-runner tools" = L(runner),
  "pin reference extractor (tools/extract-pin-reference.R, tools/pin-reference/)" = L(extractor),
  "recorded refusal cases (dev/test_cut/pin_refusals/*.R)" = L(refusals))
v[["maintained test source (sum)"]] <- sum(unlist(v))
v[["generated claims index (tests/claims-index.md), apart"]] <- L(generated)
v[["physical total (maintained + generated)"]] <- v[["maintained test source (sum)"]] + v[["generated claims index (tests/claims-index.md), apart"]]
v[["R/ (R/*.R)"]] <- L(r_files)
v[["fixture data bytes (tests/testthat/fixtures, non-R)"]] <- sum(file.size(fixtures))
v[["test files with blocks"]] <- length(unique(inv$file))
v[["blocks"]] <- nrow(inv)
v[["expectations (complete suite, executed census)"]] <- sum(as.integer(census$assertions), na.rm = TRUE)
v[["fold layer blocks"]] <- sum(inv$fold_layer)
v[["fold layer block lines"]] <- sum(inv$lines[inv$fold_layer])
v[["helper lines used by the fold layer"]] <- sum(hdefs$lines[hdefs$used_by_fold_layer])
v[["checker share (extractor + refusal cases)"]] <- L(extractor) + L(refusals)
v[["rebuilt fold layer (blocks + helpers + checker share)"]] <- v[["fold layer block lines"]] + v[["helper lines used by the fold layer"]] + v[["checker share (extractor + refusal cases)"]]
v[["dev/test_cut/ lines (one-off tooling, apart; refusal cases excluded)"]] <- L(tool_files)
counts <- data.frame(measure = names(v), value = unlist(v), row.names = NULL)
inv$text <- NULL
utils::write.csv(counts, file.path(out, "counts_close.csv"), row.names = FALSE)
utils::write.csv(inv[order(inv$file, inv$line), ], file.path(out, "inventory_close.csv"), row.names = FALSE)
utils::write.csv(hdefs, file.path(out, "helpers_close.csv"), row.names = FALSE)
print(counts, row.names = FALSE)
cat("fold layer by rule: file", sum(inv$fold_file), " direct (outside fold files)", sum(inv$fold_direct & !inv$fold_file),
    " ledger destination only", sum(inv$fold_dest & !inv$fold_file & !inv$fold_direct), "\n")
