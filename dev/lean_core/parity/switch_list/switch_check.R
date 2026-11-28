# LDG-3285 (Cut 28): the successor checker. Compares the frozen baseline
# (switch_list.csv, name_map.csv, the refusal census and their manifest)
# with an installed candidate build and its R/ sources, without sourcing
# dev/lean_core modules and without measuring the pin as the candidate.
# It fails on:
# - a function the baseline plans to delete that the candidate still has;
# - a function the baseline marks unchanged whose body differs from the pin's;
# - a planned owner, replaced or moved name the candidate lacks, or a lean_
#   name left in the candidate;
# - a function in the candidate that neither the baseline nor the name map
#   accounts for, unless additions.csv (fn, reason) lists it;
# - a refusal the census keeps in production (moved verbatim, retained
#   elsewhere or unchanged) whose class and message the candidate's R/ no
#   longer raises in production, or a debug_only one it raises in
#   production, or a retired one it still raises;
# - a baseline file whose digest differs from the manifest.
#   Rscript switch_check.R --baseline=<ldg3285 dir> --pin=<pin library>
#     --candidate=<candidate library> --candidate-tree=<candidate repository>
#     [--additions=<csv>] [--tamper=<fn>]   (--tamper: a control that edits one
#     unchanged function in the loaded candidate, which must fail the check)
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
base <- normalizePath(arg("baseline"), winslash = "/", mustWork = TRUE)
pin_lib <- normalizePath(arg("pin"), winslash = "/", mustWork = TRUE)
cand_lib <- normalizePath(arg("candidate"), winslash = "/", mustWork = TRUE)
cand_tree <- normalizePath(arg("candidate-tree"), winslash = "/", mustWork = TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
problems <- character()
fail <- function(...) problems <<- c(problems, paste0(...))

# 1. The baseline is the frozen one.
man <- utils::read.csv(file.path(base, "baseline_manifest.csv"), stringsAsFactors = FALSE)
for (k in seq_len(nrow(man))) {
  f <- file.path(base, man$file[k])
  if (!file.exists(f)) fail("baseline file missing: ", man$file[k])
  else if (!identical(unname(tools::md5sum(f)), man$md5[k])) fail("baseline file changed since it was frozen: ", man$file[k])
}
pl <- utils::read.csv(file.path(base, "list", "switch_list.csv"), stringsAsFactors = FALSE)
nm <- utils::read.csv(file.path(base, "list", "name_map.csv"), stringsAsFactors = FALSE)
cen <- utils::read.csv(file.path(base, "census", "refusal_census.csv"), stringsAsFactors = FALSE)

# 2. Function bodies: the pin's and the candidate's, each in its own process.
bodies_of <- function(lib) {
  script <- gsub("\\\\", "/", tempfile(fileext = ".R")); outf <- gsub("\\\\", "/", tempfile(fileext = ".rds"))
  writeLines(c(sprintf('.libPaths(c("%s", .libPaths()))', lib), 'ns <- asNamespace("ledgr")',
    'f <- Filter(function(n) is.function(get(n, envir = ns)), ls(ns, all.names = TRUE))',
    'b <- vapply(f, function(n) paste(deparse(get(n, envir = ns), width.cutoff = 500L), collapse = "\\n"), "")',
    'tamper <- Sys.getenv("SWITCH_CHECK_TAMPER"); if (nzchar(tamper)) b[[tamper]] <- paste(b[[tamper]], "# tampered")',
    sprintf('saveRDS(list(path = getNamespaceInfo("ledgr", "path"), bodies = b), "%s")', outf)), script)
  status <- system2(file.path(R.home("bin"), "Rscript.exe"), script, stdout = TRUE, stderr = TRUE)
  if (!file.exists(outf)) stop("reading the namespace of ", lib, " failed:\n", paste(status, collapse = "\n"))
  readRDS(outf)
}
Sys.setenv(SWITCH_CHECK_TAMPER = "")
pin <- bodies_of(pin_lib)
Sys.setenv(SWITCH_CHECK_TAMPER = arg("tamper", ""))
cand <- bodies_of(cand_lib)
Sys.setenv(SWITCH_CHECK_TAMPER = "")
if (identical(normalizePath(pin$path, winslash = "/"), normalizePath(cand$path, winslash = "/")) && !nzchar(arg("tamper", ""))) {
  fail("the candidate is the pin (", pin$path, ")")
}
cf <- names(cand$bodies)
deleted <- pl$fn[pl$plan %in% c("delete", "merged_into")]
for (f in intersect(deleted, cf)) fail("planned deletion still present: ", f)
unchanged <- pl$fn[pl$plan %in% c("unchanged", "keep_inert")]
for (f in unchanged) {
  if (!f %in% cf) fail("unchanged function missing: ", f)
  else if (!identical(cand$bodies[[f]], pin$bodies[[f]])) fail("unchanged function differs from the pin: ", f)
}
owners <- pl$fn[pl$plan %in% c("merge_owner", "replace_body", "change", "rebuild", "move_keep", "keep_debug_check")]
for (f in setdiff(owners, cf)) fail("planned owner missing: ", f)
moved <- nm$new_name[nm$plan %in% c("move", "merge", "replace") & nzchar(nm$new_name)]
for (f in setdiff(moved, cf)) fail("moved or merged name missing: ", f)
for (f in grep("^lean_", cf, value = TRUE)) fail("a lean_ name is left in the candidate: ", f)
known <- union(union(pl$fn, moved), nm$new_name)
add_path <- arg("additions")
adds <- if (!is.null(add_path)) utils::read.csv(add_path, stringsAsFactors = FALSE)$fn else character()
for (f in setdiff(cf, union(known, adds))) fail("a candidate function the baseline does not account for: ", f)

# 3. Refusals: the candidate's R/ sites, found as refusal_sites.R finds them.
sites_csv <- tempfile(fileext = ".csv")
tree_copy <- file.path(tempdir(), "switch_check_tree"); dir.create(file.path(tree_copy, "R"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(tree_copy, "dev", "lean_core"), recursive = TRUE, showWarnings = FALSE)
invisible(file.copy(list.files(file.path(cand_tree, "R"), pattern = "[.]R$", full.names = TRUE), file.path(tree_copy, "R"), overwrite = TRUE))
for (lf in c("loop.R", "plan.R", "fifo.R", "marks.R", "facts.R", "checks.R", "prepare.R")) writeLines("", file.path(tree_copy, "dev", "lean_core", lf))
system2(file.path(R.home("bin"), "Rscript.exe"), c(file.path(here, "..", "evidence", "ldg3285", "refusal_sites.R"),
  paste0("--tree=", tree_copy), paste0("--out=", sites_csv)), stdout = TRUE, stderr = TRUE)
cs <- utils::read.csv(sites_csv, stringsAsFactors = FALSE)
key <- function(class, message) paste(class, message, sep = " | ")
prod_keys <- key(cs$class, cs$message)[!cs$debug_only]
debug_keys <- key(cs$class, cs$message)[cs$debug_only]
# The candidate function that owns a site after the switch: the same function
# if it stays, its merge owner, or a lean function's package name.
owner_of <- function(file, fn) {
  if (startsWith(file, "dev/")) {
    j <- match(fn, nm$lean_fn)
    return(if (is.na(j) || !nzchar(nm$new_name[j])) NA_character_ else nm$new_name[j])
  }
  j <- match(fn, pl$fn)
  if (!is.na(j) && pl$plan[j] == "merged_into") return(pl$target[j])
  fn
}
own_keys <- paste(cs$fn, key(cs$class, cs$message), sep = " :: ")[!cs$debug_only]
# Sites placed in debug through their call (call_placements.csv): every call
# of the callee in the candidate's R/ must sit in a debug branch.
cp <- utils::read.csv(file.path(base, "call_placements.csv"), stringsAsFactors = FALSE)
via_call <- unlist(strsplit(cp$site_ids[cp$after_switch == "debug" & nzchar(cp$site_ids)], " "))
calls_outside_debug <- function(callee) {
  bad <- character()
  is_debug <- function(e) { while (is.call(e) && identical(e[[1L]], as.name("&&"))) e <- e[[2L]]; identical(e, as.name(".ledgr_debug")) }
  for (f in list.files(file.path(cand_tree, "R"), pattern = "[.]R$", full.names = TRUE)) {
    for (e in parse(f, keep.source = FALSE)) {
      walk <- function(x, dbg) {
        if (!is.call(x)) return(invisible())
        if (identical(x[[1L]], as.name("if")) && is_debug(x[[2L]])) { walk(x[[3L]], TRUE); if (length(x) == 4L) walk(x[[4L]], dbg); return(invisible()) }
        if (identical(x[[1L]], as.name(callee)) && !dbg) bad <<- c(bad, basename(f))
        for (k in seq_along(x)[-1L]) if (!identical(x[[k]], quote(expr = ))) walk(x[[k]], dbg)
      }
      if (is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=") && length(e) == 3L && !identical(e[[2L]], as.name(callee))) walk(e[[3L]], FALSE)
    }
  }
  unique(bad)
}
for (sid in via_call) {
  callee <- sub("#[0-9]+$", "", sub("^.*::", "", sid))
  out_debug <- calls_outside_debug(callee)
  if (length(out_debug)) fail("a call placed in debug runs in production: ", callee, " in ", paste(out_debug, collapse = ", "), " (", sid, ")")
}
for (k in seq_len(nrow(cen))) {
  if (!nzchar(cen$message[k]) && !nzchar(cen$class[k])) next   # no literal to look for; the verbatim diff (O5) covers it
  kk <- key(cen$class[k], cen$message[k])
  disp <- cen$disposition[k]
  if (disp %in% c("production_unchanged", "production_moved_verbatim")) {
    o <- owner_of(cen$file[k], cen$fn[k])
    if (is.na(o) || !paste(o, kk, sep = " :: ") %in% own_keys)
      fail("refusal no longer raised in production by its owner ", o, ": ", cen$site_id[k], " (", substr(kk, 1L, 80L), ")")
  }
  if (disp == "production_retained_elsewhere" && !kk %in% prod_keys)
    fail("refusal no longer raised in production: ", cen$site_id[k], " (", substr(kk, 1L, 80L), ")")
  if (disp == "debug_only" && !cen$site_id[k] %in% via_call && kk %in% prod_keys && !kk %in% debug_keys)
    fail("debug-only refusal raised in production: ", cen$site_id[k])
  if (disp == "retired" && (kk %in% prod_keys || kk %in% debug_keys) &&
      !any(cen$disposition[key(cen$class, cen$message) == kk] %in% c("production_unchanged", "production_moved_verbatim", "production_retained_elsewhere", "debug_only")))
    fail("retired refusal still raised: ", cen$site_id[k])
}
cat(sprintf("switch check: %d problems\n", length(problems)))
if (length(problems)) { cat(problems, sep = "\n"); quit(status = 1L) }
cat("SWITCH CHECK PASS\n")
