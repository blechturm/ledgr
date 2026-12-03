# LDG-3298: compose the bundles' edits of tests/claims.yml into one file.
#
# Each bundle edited claims.yml in its own worktree. This compares each
# bundle's file with the base, claim by claim (an entry is its text from its
# "  - id:" line to the next; comment-only lines are dropped), and composes:
#   - an entry no bundle changed keeps the base text;
#   - an entry one bundle changed takes that bundle's text;
#   - an entry several bundles changed only in detecting_blocks takes the
#     base text with detecting_blocks = base - every removal + every addition;
#   - an entry removed by a bundle is removed when its composed
#     detecting_blocks is empty, and is a conflict otherwise;
#   - new entries are appended per bundle, under "# <bundle>".
# Anything else is a conflict. Conflicts are written and nothing else is.
#
# A bundle may end only the links of blocks it removes or writes (--owners, a
# CSV of block_id and owners, ";"-separated, from the work tables); ending another
# bundle's link is a conflict.
#
#   Rscript merge_claims.R --base=<claims.yml> --owners=<block owners csv>
#     --bundles=F1=<path>,F2=<path>,... --out=<claims.yml>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
chunks <- function(path) {
  x <- readLines(path, warn = FALSE, encoding = "UTF-8")
  x <- x[!grepl("^\\s*#", x)]
  start <- grep("^  - id: ", x)
  head <- x[seq_len(start[[1L]] - 1L)]
  ends <- c(start[-1L] - 1L, length(x))
  body <- lapply(seq_along(start), function(k) { y <- x[start[[k]]:ends[[k]]]; y[nzchar(trimws(y)) | seq_along(y) == 1L] })
  ids <- sub('^  - id: "([^"]+)".*$', "\\1", x[start])
  if (anyDuplicated(ids)) stop(path, ": duplicate ids ", paste(ids[duplicated(ids)], collapse = ", "), call. = FALSE)
  list(head = head, body = stats::setNames(body, ids))
}
blocks_of <- function(ch) {
  l <- grep("^    detecting_blocks: ", ch, value = TRUE)
  if (length(l) != 1L) stop("an entry without one detecting_blocks line: ", ch[[1L]], call. = FALSE)
  v <- regmatches(l, gregexpr('"[^"]+"', l))[[1L]]
  gsub('"', "", v)
}
blocks_line <- function(b) sprintf("    detecting_blocks: [%s]", paste(sprintf('"%s"', b), collapse = ", "))
without_blocks <- function(ch) ch[!grepl("^    detecting_blocks: ", ch)]

own <- utils::read.csv(arg("owners"), colClasses = "character")
owners <- stats::setNames(own$owner, own$block_id)
base <- chunks(arg("base"))
spec <- strsplit(strsplit(arg("bundles"), ",", fixed = TRUE)[[1L]], "=", fixed = TRUE)
bundles <- stats::setNames(lapply(spec, function(s) chunks(s[[2L]])), vapply(spec, `[[`, "", 1L))
conflicts <- character()
out_body <- list()
for (id in names(base$body)) {
  b0 <- base$body[[id]]
  changed <- Filter(function(bn) !identical(bundles[[bn]]$body[[id]], b0), names(bundles))
  removed <- Filter(function(bn) is.null(bundles[[bn]]$body[[id]]), changed)
  edited <- setdiff(changed, removed)
  # A bundle ends only the links of blocks it owns (owners: block_id -> bundle).
  rm_blocks <- unique(unlist(lapply(changed, function(bn) {
    ch <- bundles[[bn]]$body[[id]]; gone <- setdiff(blocks_of(b0), if (is.null(ch)) character() else blocks_of(ch))
    foreign <- gone[!vapply(gone, function(g) !is.na(owners[g]) && bn %in% strsplit(owners[[g]], ";", fixed = TRUE)[[1L]], logical(1L))]
    if (length(foreign)) conflicts <<- c(conflicts, sprintf("%s: %s ends link(s) of blocks it does not own: %s", id, bn, paste(foreign, collapse = ", ")))
    setdiff(gone, foreign) })))
  add_blocks <- unique(unlist(lapply(edited, function(bn) setdiff(blocks_of(bundles[[bn]]$body[[id]]), blocks_of(b0)))))
  final_blocks <- union(setdiff(blocks_of(b0), rm_blocks), add_blocks)
  other <- Filter(function(bn) !identical(without_blocks(bundles[[bn]]$body[[id]]), without_blocks(b0)), edited)
  if (length(removed)) {
    if (length(final_blocks)) { conflicts <- c(conflicts, sprintf("%s removed by %s but still detected by %s", id,
      paste(removed, collapse = "+"), paste(final_blocks, collapse = ", "))); out_body[[id]] <- b0 }
    if (length(other)) conflicts <- c(conflicts, sprintf("%s removed by %s and edited by %s", id, paste(removed, collapse = "+"), paste(other, collapse = "+")))
    next
  }
  if (length(other) > 1L) {
    texts <- unique(lapply(other, function(bn) without_blocks(bundles[[bn]]$body[[id]])))
    if (length(texts) > 1L) { conflicts <- c(conflicts, sprintf("%s edited differently by %s", id, paste(other, collapse = "+"))); out_body[[id]] <- b0; next }
  }
  ch <- if (length(other)) bundles[[other[[1L]]]]$body[[id]] else b0
  ch[grepl("^    detecting_blocks: ", ch)] <- blocks_line(final_blocks)
  out_body[[id]] <- ch
}
added <- list()
for (bn in names(bundles)) {
  new <- setdiff(names(bundles[[bn]]$body), names(base$body))
  clash <- intersect(new, unlist(lapply(added, names)))
  if (length(clash)) conflicts <- c(conflicts, sprintf("%s added by %s and by another bundle", paste(clash, collapse = ", "), bn))
  added[[bn]] <- bundles[[bn]]$body[new]
}
if (length(conflicts)) {
  writeLines(conflicts, paste0(arg("out"), ".conflicts.txt"))
  cat(length(conflicts), "conflicts; see", paste0(arg("out"), ".conflicts.txt"), "\n"); quit(status = 1L)
}
note <- c("  # Converted claims: their detecting blocks link themselves through their",
          "  # in-file declarations (tests/test-control-plane.R, ledgr_test_claim).")
at <- match("LCL-0553", names(out_body))
lines <- c(base$head, unlist(out_body[seq_len(at - 1L)], use.names = FALSE), note,
           unlist(out_body[at:length(out_body)], use.names = FALSE))
for (bn in names(added)) if (length(added[[bn]])) lines <- c(lines, paste0("  # ", bn), unlist(added[[bn]], use.names = FALSE))
writeBin(charToRaw(enc2utf8(paste0(paste(lines, collapse = "\n"), "\n"))), arg("out"))
cat(sprintf("%d base claims kept, %d removed, %d added\n", length(out_body), length(base$body) - length(out_body),
            sum(lengths(added))))
