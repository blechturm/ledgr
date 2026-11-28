# LDG-3285 (Cut 28; supplement re-review 1, N1 and N2): checks each placement
# in call_placements.csv at its own site in a candidate's R/ sources.
#
# A row names one site: an owner (a package function, or "outer/inner" for a
# closure assigned inside outer), a target call inside it, optionally a
# literal one of the call's arguments must equal (a group name, or a
# refusal's message), the exact number of such calls (or "max:N"), and the
# branch they must sit in. "debug" means inside the taken branch of an
# if (<flag>) or if (<flag> && ...); "production" means outside every such
# branch. The flag is .ledgr_debug unless the row names a local alias, which
# the owner must then assign from .ledgr_debug. Shared functions keep their
# other callers: a row governs only its owner.
#
#   Rscript placement_sites.R --tree=<candidate repository> --placements=<csv>
# or source() it and call placement_problems(files, placements).

placement_parse <- function(files) {
  defs <- list()
  for (f in files) for (e in parse(f, keep.source = FALSE)) {
    if (is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=") && length(e) == 3L &&
        is.name(e[[2L]]) && is.call(e[[3L]]) && identical(e[[3L]][[1L]], as.name("function"))) {
      defs[[as.character(e[[2L]])]] <- e[[3L]]
    }
  }
  defs
}

# The function expression of an owner: "fn" or "fn/closure".
placement_owner <- function(defs, owner) {
  parts <- strsplit(owner, "/", fixed = TRUE)[[1L]]
  fn <- defs[[parts[[1L]]]]
  if (is.null(fn) || length(parts) == 1L) return(fn)
  found <- NULL
  look <- function(x) {
    if (!is.null(found) || !is.call(x)) return(invisible())
    if (as.character(x[[1L]])[1L] %in% c("<-", "=") && length(x) == 3L && identical(x[[2L]], as.name(parts[[2L]])) &&
        is.call(x[[3L]]) && identical(x[[3L]][[1L]], as.name("function"))) { found <<- x[[3L]]; return(invisible()) }
    for (k in seq_along(x)[-1L]) if (!identical(x[[k]], quote(expr = ))) look(x[[k]])
  }
  look(fn[[3L]])
  found
}

placement_target_matches <- function(x, target, literal) {
  head <- x[[1L]]
  name <- if (is.name(head)) as.character(head)
    else if (is.call(head) && as.character(head[[1L]]) %in% c("::", ":::")) paste0(as.character(head[[2L]]), "::", as.character(head[[3L]]))
    else ""
  bare <- sub("^.*::", "", target)
  if (!(identical(name, target) || identical(name, bare) || identical(sub("^.*::", "", name), bare))) return(FALSE)
  if (!nzchar(literal)) return(TRUE)
  any(vapply(as.list(x)[-1L], function(a) is.character(a) && length(a) == 1L && identical(a, literal), logical(1L)))
}

# The target's calls in an owner body, each with whether it sits in a debug branch.
placement_sites <- function(fn, target, literal, flag) {
  is_debug <- function(e) { while (is.call(e) && identical(e[[1L]], as.name("&&"))) e <- e[[2L]]; identical(e, as.name(flag)) }
  out <- logical()
  walk <- function(x, dbg) {
    if (!is.call(x)) return(invisible())
    if (identical(x[[1L]], as.name("if")) && is_debug(x[[2L]])) {
      # The condition's && tail runs only when the flag is set (short circuit).
      walk(x[[2L]], TRUE); walk(x[[3L]], TRUE); if (length(x) == 4L) walk(x[[4L]], dbg)
      return(invisible())
    }
    if (placement_target_matches(x, target, literal)) out <<- c(out, dbg)
    for (k in seq_along(x)[-1L]) if (!identical(x[[k]], quote(expr = ))) walk(x[[k]], dbg)
  }
  walk(fn[[3L]], FALSE)
  out
}

placement_assigns_flag <- function(fn, flag) {
  hit <- FALSE
  look <- function(x) {
    if (hit || !is.call(x)) return(invisible())
    if (as.character(x[[1L]])[1L] %in% c("<-", "=") && length(x) == 3L && identical(x[[2L]], as.name(flag)) &&
        identical(x[[3L]], as.name(".ledgr_debug"))) { hit <<- TRUE; return(invisible()) }
    for (k in seq_along(x)[-1L]) if (!identical(x[[k]], quote(expr = ))) look(x[[k]])
  }
  look(fn[[3L]])
  hit
}

placement_problems <- function(files, placements) {
  defs <- placement_parse(files)
  problems <- character()
  for (k in seq_len(nrow(placements))) {
    r <- placements[k, ]
    what <- paste0(r$owner, " -> ", r$target, if (nzchar(r$literal)) paste0(" (", substr(r$literal, 1L, 40L), ")") else "")
    fn <- placement_owner(defs, r$owner)
    if (is.null(fn)) { problems <- c(problems, paste0("placement owner missing: ", what)); next }
    flag <- if (nzchar(r$debug_flag)) r$debug_flag else ".ledgr_debug"
    if (flag != ".ledgr_debug" && !placement_assigns_flag(fn, flag))
      problems <- c(problems, paste0("placement flag ", flag, " is not assigned from .ledgr_debug in its owner: ", what))
    s <- placement_sites(fn, r$target, r$literal, flag)
    expected <- r$expected_sites
    if (startsWith(expected, "max:")) {
      if (length(s) > as.integer(sub("max:", "", expected))) problems <- c(problems, paste0("placement has ", length(s), " sites, at most ", sub("max:", "", expected), " expected: ", what))
    } else if (length(s) != as.integer(expected)) {
      problems <- c(problems, paste0("placement has ", length(s), " sites, ", expected, " expected: ", what))
    }
    if (r$branch == "debug" && any(!s)) problems <- c(problems, paste0("placement runs in production, debug expected: ", what))
    if (r$branch == "production" && any(s)) problems <- c(problems, paste0("placement runs only in debug, production expected: ", what))
  }
  problems
}

if (sys.nframe() == 0L) {
  a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
  pl <- utils::read.csv(a("placements"), stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
  p <- placement_problems(list.files(file.path(a("tree"), "R"), pattern = "[.]R$", full.names = TRUE), pl)
  cat(sprintf("placements: %d rows, %d problems\n", nrow(pl), length(p)))
  if (length(p)) { cat(p, sep = "\n"); quit(status = 1L) }
  cat("PLACEMENTS PASS\n")
}
