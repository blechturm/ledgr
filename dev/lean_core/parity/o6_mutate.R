# O6 (LDG-3292): installs one registered mutation on the installed candidate,
# in this process and in every sweep worker (oracle_candidate.R sources this
# file when given --mutation=<name>; oracle_workers.R ships it to workers).
#
# The edits are the translated sites of o6_translate.R (--sites=<csv>, every
# edit of the mutation ok or reanchored), applied as text to the R/ sources
# of the candidate's commit (--commit=<sha>, read with git show from the
# worktree --repo, default the repository holding this script). Each
# top-level definition the edits change is evaluated in the ledgr namespace
# and bound over the installed one; before that the unedited definition must
# have a body identical() to the installed binding (the source is the
# installed build's). For ledgr_fold_envelope_plain the compiled seat body
# is rebuilt with ledgr_fold_envelope_compile(), so both dispatch paths run
# the mutation. --bound=<rows> also lowers loop_publish's terminal batch
# bound (`bound <- 65536L`, seam seed 4.4 (c)). Nothing installed is edited.
#
# Reach: the mutation's own marker, base::assign(".o6_reached", TRUE,
# envir = .GlobalEnv), placed where its fault executes; o6_reached() reads
# it in the parent, and workers report theirs with each task.

o6_mutation <- arg("mutation", "")
o6_bound <- arg("bound", "")
o6_repo <- normalizePath(arg("repo", file.path(here, "..", "..", "..")), winslash = "/")
o6_commit <- arg("commit", "")
o6_sites_file <- arg("sites", file.path(here, "evidence", "ldg3292", "o6", "sites.csv"))
o6_installed <- list()   # name -> mutated function definition (a call), for the workers
o6_reset <- function() if (exists(".o6_reached", envir = .GlobalEnv, inherits = FALSE)) rm(".o6_reached", envir = .GlobalEnv)
o6_reached <- function() exists(".o6_reached", envir = .GlobalEnv, inherits = FALSE)

# Binds mutated definitions (name -> `function` call) in namespace `nsx`;
# also used in workers (shipped with the task).
o6_bind <- function(defs, nsx) {
  for (nm in names(defs)) {
    f <- eval(defs[[nm]], envir = nsx)
    unlockBinding(nm, nsx); assign(nm, f, envir = nsx); lockBinding(nm, nsx)
    if (identical(nm, "ledgr_fold_envelope_plain")) {
      code <- get("ledgr_fold_envelope_compile", envir = nsx)(body(f))
      unlockBinding("ledgr_fold_envelope_code", nsx); assign("ledgr_fold_envelope_code", code, envir = nsx); lockBinding("ledgr_fold_envelope_code", nsx)
    }
    s3 <- get(".__S3MethodsTable__.", envir = nsx)
    if (exists(nm, envir = s3, inherits = FALSE)) assign(nm, f, envir = s3)
  }
  invisible(TRUE)
}

# CW-12 (plan_parity.R's reason_levels_swapped, retargeted): the package's
# rejection reason dictionary with its second and third levels swapped
# (execution_bar_missing and insufficient_cash), a value binding, not an edit.
if (identical(o6_mutation, "reason_levels_swapped")) {
  lv <- get(".ledgr_plan_reason_levels", envir = ns)
  unlockBinding(".ledgr_plan_reason_levels", ns); assign(".ledgr_plan_reason_levels", replace(lv, 2:3, lv[3:2]), envir = ns)
  lockBinding(".ledgr_plan_reason_levels", ns)
  cat("o6: mutation reason_levels_swapped installed: .ledgr_plan_reason_levels\n")
  o6_mutation <- ""
}
if (nzchar(o6_mutation) || nzchar(o6_bound)) {
  if (!nzchar(o6_commit)) stop("o6: --commit= is required with --mutation or --bound", call. = FALSE)
  edit_env <- new.env()
  sys.source(file.path(here, "loop_edits.R"), envir = edit_env)
  sites <- utils::read.csv(o6_sites_file, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
  s <- sites[sites$mutation == o6_mutation, ]
  if (nzchar(o6_mutation) && !nrow(s)) stop("o6: no sites for mutation ", o6_mutation, call. = FALSE)
  if (any(!s$status %in% c("ok", "reanchored"))) stop("o6: mutation ", o6_mutation, " has unsited edits", call. = FALSE)
  edits <- lapply(seq_len(nrow(s)), function(k) edit_env$lean_edit(s$file[[k]], s$fn[[k]], s$at[[k]],
    if (nzchar(s$lines[[k]])) strsplit(s$lines[[k]], "\n", fixed = TRUE)[[1L]] else character(), s$where[[k]], mark = FALSE))
  if (nzchar(o6_bound)) edits[[length(edits) + 1L]] <- edit_env$lean_edit("R/fold-loop.R", "loop_publish", "    bound <- 65536L",
    sprintf("    bound <- %dL", as.integer(o6_bound)), "replace", mark = FALSE)
  defs_of <- function(x) {
    ex <- parse(text = x, keep.source = FALSE)
    out <- list()
    for (e in ex) if (is.call(e) && as.character(e[[1L]]) %in% c("<-", "=")) out[[gsub("^`|`$", "", paste(deparse(e[[2L]]), collapse = ""))]] <- e[[3L]]
    out
  }
  for (f in unique(vapply(edits, `[[`, "", "file"))) {
    x <- system2("git", c("-C", o6_repo, "show", paste0(o6_commit, ":", f)), stdout = TRUE)
    y <- edit_env$lean_apply_edits(x, Filter(function(e) identical(e$file, f), edits))
    a <- defs_of(x); b <- defs_of(y)
    changed <- names(b)[!vapply(names(b), function(n) identical(a[[n]], b[[n]]), logical(1L))]
    if (!length(changed)) stop("o6: the edits change no definition in ", f, call. = FALSE)
    for (n in changed) {
      inst <- get(n, envir = ns)
      orig <- eval(a[[n]], envir = ns)
      if (!identical(body(orig), body(inst)) || !identical(formals(orig), formals(inst))) {
        stop(sprintf("o6: %s in %s at %s is not the installed binding", n, f, o6_commit), call. = FALSE)
      }
      o6_installed[[n]] <- b[[n]]
    }
  }
  o6_bind(o6_installed, ns)
  cat(sprintf("o6: mutation %s%s installed: %s\n", o6_mutation, if (nzchar(o6_bound)) paste0(" (bound ", o6_bound, ")") else "",
              paste(names(o6_installed), collapse = ", ")))
}
