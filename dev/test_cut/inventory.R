# Cut 29, LDG-3294: the block inventory of the fold-core contract scope and
# the frozen counts (decision 11).
#
# Per block (the control plane's census, tests/test-control-plane.R): its
# lines, profile, registered claims, file topic (file_topics.csv), and from
# the traced run (trace.R) the scope functions it entered, fold-envelope
# entry, sweep workers started and snapshots built; statically, the
# non-exported scope functions its source names (a direct module test).
#   fold_core      names a non-exported scope function, or sits in a
#                  fold-core topic file and entered a scope function;
#   fold_reaching  entered a scope function, subject elsewhere (a possible
#                  detector, outside the fold baseline);
#   other          neither.
# The envelope-entry list is a cross-check, not the definition.
#
# Counting rule (physical lines, `wc -l` convention: every line of the file):
#   maintained test source = tests/**/*.R, tests/*.yml, and the test-runner
#     tools (tools/run-test-profile.R, check-test-gate.R,
#     prepare-cran-test-library.R, check-release-test-profiles.R,
#     run-heavy-protocol.R), wherever located;
#   fixture data = files under tests/testthat/fixtures that are not R source,
#     reported in bytes;
#   R/ = R/*.R by the same convention;
#   the old fold layer = the lines of fold_core blocks plus every helper
#     function (tests/testthat/helper-*.R top-level definition) that a
#     fold_core block names, each helper counted once;
#   dev/test_cut/ is reported apart.
#
#   Rscript inventory.R --lib=<installed build> --repo=<worktree> --trace=<trace dir> --timing=<block timing csv> --out=<dir>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
repo <- arg("repo"); out <- arg("out"); dir.create(out, recursive = TRUE, showWarnings = FALSE)
.libPaths(c(arg("lib"), .libPaths()))
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
tdir <- file.path(repo, "tests", "testthat")
source(file.path(repo, "tests", "test-control-plane.R"))
pf <- ledgr_test_preflight(tdir)
nlines <- function(p) length(readLines(p, warn = FALSE))

# Block extents from the parse.
ext <- do.call(rbind, lapply(unique(pf$file), function(f) {
  ex <- parse(file.path(tdir, f), keep.source = TRUE)
  idx <- which(vapply(ex, ledgr_test_is_block, logical(1)))
  sr <- attr(ex, "srcref")[idx]
  lines <- readLines(file.path(tdir, f), warn = FALSE)
  data.frame(file = f, line = vapply(sr, function(s) s[[1L]], 1L), last = vapply(sr, function(s) s[[3L]], 1L),
             text = vapply(sr, function(s) paste(lines[s[[1L]]:s[[3L]]], collapse = "\n"), ""))
}))
inv <- merge(pf, ext, by = c("file", "line"))
inv$lines <- inv$last - inv$line + 1L

# Claims per block.
claims <- yaml::read_yaml(file.path(repo, "tests", "claims.yml"))$claims
cl <- do.call(rbind, lapply(claims, function(c) data.frame(claim = c$id, block_id = unlist(c$detecting_blocks), source = c$source)))
inv$claims <- vapply(inv$block_id, function(b) if (is.na(b)) "" else paste(cl$claim[cl$block_id == b], collapse = ";"), "")

# Topics.
topics <- rd(file.path(here, "file_topics.csv"))
miss <- setdiff(unique(inv$file), topics$file)
if (length(miss)) stop("file_topics.csv lacks: ", paste(miss, collapse = ", "), call. = FALSE)
inv$topic <- topics$topic[match(inv$file, topics$file)]
inv$topic_fold <- as.logical(topics$fold_core[match(inv$file, topics$file)])

# Trace.
hits <- rd(file.path(arg("trace"), "trace_hits.csv"))
scope_fns <- setdiff(unique(hits$fn), c("ledgr_snapshot_from_df", "ledgr_snapshot_seal", "ledgr_parallel_mirai_start"))
bkey <- paste(inv$file, inv$title, sep = "\t")
hkey <- paste(hits$file, hits$title, sep = "\t")
per <- function(fn_set) tapply(hits$calls[hits$fn %in% fn_set], hkey[hits$fn %in% fn_set], sum)
s_scope <- tapply(hits$fn[hits$fn %in% scope_fns], hkey[hits$fn %in% scope_fns], function(z) length(unique(z)))
env <- per("ledgr_fold_envelope"); wk <- per("ledgr_parallel_mirai_start"); sb <- per(c("ledgr_snapshot_from_df", "ledgr_snapshot_seal"))
g <- function(t) { v <- as.integer(t[bkey]); v[is.na(v)] <- 0L; v }
inv$scope_fns_entered <- g(s_scope); inv$envelope_calls <- g(env); inv$worker_starts <- g(wk); inv$snapshot_builds <- g(sb)
tb <- rd(file.path(arg("trace"), "trace_blocks.csv"))
inv$traced <- bkey %in% paste(tb$file, tb$title, sep = "\t")

# Direct references to non-exported scope functions: every top-level definition of the scope
# files, not only those the trace saw called (WS50 close review round 1, finding 6). The frozen
# inventory of c5472752 used the traced names; this rule is the corrected census.
scope <- rd(file.path(here, "scope_files.csv"))
scope_defs <- unique(unlist(lapply(file.path(repo, "R", basename(scope$file)), function(p) {
  ex <- parse(p, keep.source = FALSE)
  nm <- vapply(ex, function(e) if (is.call(e) && is.name(e[[1L]]) && as.character(e[[1L]]) %in% c("<-", "=") && is.name(e[[2L]]) &&
    is.call(e[[3L]]) && identical(e[[3L]][[1L]], as.name("function"))) as.character(e[[2L]]) else NA_character_, "")
  nm[!is.na(nm)]
})))
exports <- getNamespaceExports(asNamespace("ledgr"))
internal <- setdiff(union(scope_fns, scope_defs), exports)
internal <- internal[grepl("^[A-Za-z][A-Za-z0-9._]*$", internal)]
hitm <- vapply(internal, function(n) grepl(paste0("(?<![A-Za-z0-9._])", gsub(".", "[.]", n, fixed = TRUE), "(?![A-Za-z0-9._])"),
  inv$text, perl = TRUE), logical(nrow(inv)))
inv$direct_fns <- apply(hitm, 1L, function(r) paste(internal[r], collapse = ";"))

inv$class <- ifelse(nzchar(inv$direct_fns) | (inv$topic_fold & inv$scope_fns_entered > 0L), "fold_core",
              ifelse(inv$scope_fns_entered > 0L, "fold_reaching", "other"))

# Times (installed suite, debug off).
tm <- rd(arg("timing"))
inv$seconds <- tm$real[match(paste(inv$file, inv$title), paste(tm$file, tm$test))]

# Helpers used by fold-core blocks.
hfiles <- list.files(tdir, "^helper.*[.][rR]$", full.names = TRUE)
hdefs <- do.call(rbind, lapply(hfiles, function(p) {
  ex <- parse(p, keep.source = TRUE); sr <- attr(ex, "srcref")
  ok <- vapply(ex, function(e) is.call(e) && is.name(e[[1L]]) && as.character(e[[1L]]) %in% c("<-", "=") && is.name(e[[2L]]), logical(1L))
  if (!any(ok)) return(NULL)
  data.frame(helper_file = basename(p), name = vapply(ex[ok], function(e) as.character(e[[2L]]), ""),
             lines = vapply(sr[ok], function(s) s[[3L]] - s[[1L]] + 1L, 1L),
             text = vapply(sr[ok], function(s) paste(as.character(s), collapse = "\n"), ""))
}))
# Helpers a fold_core block names, and transitively every helper those helpers name, each once.
fold_text <- paste(inv$text[inv$class == "fold_core"], collapse = "\n")
names_in <- function(txt) hdefs$name[vapply(hdefs$name, function(n) grepl(paste0("(?<![A-Za-z0-9._])", gsub(".", "[.]", n, fixed = TRUE), "(?![A-Za-z0-9._])"), txt, perl = TRUE), logical(1L))]
used <- names_in(fold_text); frontier <- used
while (length(frontier)) {
  nxt <- setdiff(names_in(paste(hdefs$text[hdefs$name %in% frontier], collapse = "\n")), used)
  used <- c(used, nxt); frontier <- nxt
}
hdefs$used_by_fold_core <- hdefs$name %in% used
hdefs$text <- NULL

# Counts.
test_r <- c(list.files(file.path(repo, "tests"), "[.][rR]$", recursive = TRUE, full.names = TRUE))
test_yml <- list.files(file.path(repo, "tests"), "[.]yml$", full.names = TRUE)
# Maintained suite runners and checkers (round 1, finding 7, adds check-heavy-protocol.R and
# check-coverage.R). The codebase and phase checkers check R/, not the suite, and are not counted.
runner <- file.path(repo, "tools", c("run-test-profile.R", "check-test-gate.R", "prepare-cran-test-library.R",
                                     "check-release-test-profiles.R", "run-heavy-protocol.R",
                                     "check-heavy-protocol.R", "check-coverage.R"))
runner <- runner[file.exists(runner)]
fixtures <- list.files(file.path(tdir, "fixtures"), recursive = TRUE, full.names = TRUE)
fixtures <- fixtures[!grepl("[.][rR]$", fixtures)]
r_files <- list.files(file.path(repo, "R"), "[.][rR]$", full.names = TRUE)
counts <- data.frame(
  measure = c("test R files (tests/**/*.R)", "test metadata (tests/*.yml)", "test-runner tools", "maintained test source (sum)",
              "R/ (R/*.R)", "fixture data bytes (tests/testthat/fixtures, non-R)", "test files with blocks", "blocks",
              "fold_core blocks", "fold_core block lines", "helper lines used by fold_core blocks", "old fold layer (blocks + helpers)",
              "fold_reaching blocks", "other blocks", "dev/test_cut/ lines (one-off tooling, apart)"),
  value = c(sum(vapply(test_r, nlines, 1L)), sum(vapply(test_yml, nlines, 1L)), sum(vapply(runner, nlines, 1L)), NA,
            sum(vapply(r_files, nlines, 1L)), sum(file.size(fixtures)), length(unique(inv$file)), nrow(inv),
            sum(inv$class == "fold_core"), sum(inv$lines[inv$class == "fold_core"]), sum(hdefs$lines[hdefs$used_by_fold_core]), NA,
            sum(inv$class == "fold_reaching"), sum(inv$class == "other"),
            sum(vapply(Filter(function(p) !dir.exists(p), list.files(here, full.names = TRUE)), nlines, 1L))))
counts$value[[4L]] <- sum(counts$value[1:3])
counts$value[[12L]] <- counts$value[[10L]] + counts$value[[11L]]
inv$text <- NULL
utils::write.csv(inv[order(inv$file, inv$line), ], file.path(out, "inventory.csv"), row.names = FALSE)
utils::write.csv(hdefs, file.path(out, "helpers.csv"), row.names = FALSE)
utils::write.csv(counts, file.path(out, "counts.csv"), row.names = FALSE)
print(counts, row.names = FALSE)
cat("envelope cross-check: fold_core blocks entering the envelope:", sum(inv$class == "fold_core" & inv$envelope_calls > 0L),
    "; fold_core blocks that do not:", sum(inv$class == "fold_core" & inv$envelope_calls == 0L),
    "; fold_reaching entering it:", sum(inv$class == "fold_reaching" & inv$envelope_calls > 0L), "\n")
