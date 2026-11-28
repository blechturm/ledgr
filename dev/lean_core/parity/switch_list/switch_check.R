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
# - a placement in call_placements.csv missing at its owner, with the wrong
#   number of sites, or in the wrong branch (placement_sites.R);
# - a baseline file whose digest differs from the manifest.
# - an installed placement owner whose definition differs from the candidate
#   tree's, a class (a) debug site with no placement or exclusion, or a
#   debug-only refusal missing from its owner's debug branch.
#   Rscript switch_check.R --baseline=<ldg3285 dir> --pin=<pin library>
#     --candidate=<candidate library> --candidate-tree=<candidate repository>
#     [--additions=<csv>] [--tamper=<fn>]   (--tamper: a control that edits one
#     function in the loaded candidate, which must fail the check)
#   Rscript switch_check.R --baseline=<dir> --candidate-tree=<tree> --sources-only=1
#     (a control: the source checks alone, on a model tree, no libraries)
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
base <- normalizePath(arg("baseline"), winslash = "/", mustWork = TRUE)
sources_only <- identical(arg("sources-only", ""), "1")   # a control: the source checks alone, on a model tree
if (!sources_only) { pin_lib <- normalizePath(arg("pin"), winslash = "/", mustWork = TRUE); cand_lib <- normalizePath(arg("candidate"), winslash = "/", mustWork = TRUE) }
cand_tree <- normalizePath(arg("candidate-tree"), winslash = "/", mustWork = TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
problems <- character()
fail <- function(...) problems <<- c(problems, paste0(...))

# 1. The baseline is the frozen one (digests over LF line ends, baseline_digest.R).
source(file.path(here, "baseline_digest.R"))
man <- utils::read.csv(file.path(base, "baseline_manifest.csv"), stringsAsFactors = FALSE)
for (k in seq_len(nrow(man))) {
  f <- file.path(base, man$file[k])
  if (!file.exists(f)) fail("baseline file missing: ", man$file[k])
  else if (!identical(md5_lf(f), man$md5[k])) fail("baseline file changed since it was frozen: ", man$file[k])
}
# Every class (a) debug site has a placement row or a stated exclusion
# (debug_site_placements.csv), and each named placement exists.
dcls <- utils::read.csv(file.path(base, "classify_debug_sites.csv"), stringsAsFactors = FALSE)
dsp <- utils::read.csv(file.path(base, "debug_site_placements.csv"), stringsAsFactors = FALSE, na.strings = character())
cp0 <- utils::read.csv(file.path(base, "call_placements.csv"), stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
for (s in setdiff(dcls$site_id[dcls$class == "a"], dsp$site_id)) fail("class (a) debug site without a placement or exclusion: ", s)
for (k in seq_len(nrow(dsp))) {
  if (identical(dsp$placement[k], "excluded")) { if (!nzchar(dsp$reason[k])) fail("exclusion without a reason: ", dsp$site_id[k]); next }
  for (p in trimws(strsplit(dsp$placement[k], ";", fixed = TRUE)[[1L]])) {
    if (!p %in% paste(cp0$owner, "->", cp0$target)) fail("debug site ", dsp$site_id[k], " names a placement the table lacks: ", p)
  }
}
pl <- utils::read.csv(file.path(base, "list", "switch_list.csv"), stringsAsFactors = FALSE)
nm <- utils::read.csv(file.path(base, "list", "name_map.csv"), stringsAsFactors = FALSE)
cen <- utils::read.csv(file.path(base, "census", "refusal_census.csv"), stringsAsFactors = FALSE)

source(file.path(here, "placement_sites.R"))
if (!sources_only) {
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
# 2b. The placement owners checked from the candidate tree are the installed
# ones: each owner's source definition, evaluated, deparses as the installed
# function does (supplement re-review 2, P5). The validators a placement row
# calls in debug are included, so their refusals are checked on the installed
# body too (supplement re-review 3, Q3).
src_defs <- placement_parse(list.files(file.path(cand_tree, "R"), pattern = "[.]R$", full.names = TRUE))
vc0 <- unlist(strsplit(cp0$census_site_ids[cp0$branch == "debug" & nzchar(cp0$census_site_ids)], " "))
vc_rows <- cen[cen$site_id %in% vc0, ]
vc_owners <- ifelse(startsWith(vc_rows$file, "dev/"), nm$new_name[match(vc_rows$fn, nm$lean_fn)], vc_rows$fn)
vc_owners[vc_rows$file == "R/fold-carrier.R" & vc_rows$fn == "ledgr_plan_resolve"] <- "ledgr_cost_model_resolve"
for (f in unique(c(sub("/.*", "", cp0$owner), vc_owners[!is.na(vc_owners)]))) {
  if (is.null(src_defs[[f]]) || is.null(cand$bodies[[f]])) next   # a missing owner is reported by the placement check
  s <- paste(deparse(eval(src_defs[[f]], baseenv()), width.cutoff = 500L), collapse = "\n")
  if (!identical(s, cand$bodies[[f]])) fail("installed placement owner differs from the candidate tree: ", f)
}
}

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
  # Deletion-readiness seed v2 Section 4.4 deletes ledgr_plan_resolve and keeps
  # its output-shape assertion in debug on the merged resolve (re-review 3, Q2).
  if (identical(file, "R/fold-carrier.R") && identical(fn, "ledgr_plan_resolve")) return("ledgr_cost_model_resolve")
  j <- match(fn, pl$fn)
  if (!is.na(j) && pl$plan[j] == "merged_into") return(pl$target[j])
  fn
}
own_keys <- paste(cs$fn, key(cs$class, cs$message), sep = " :: ")[!cs$debug_only]
# Placements (call_placements.csv): each row is checked at its own site, its
# owner, by placement_sites.R: the site exists the expected number of times
# and sits in its branch (debug or production). A row governs only its owner,
# so shared functions keep their other production callers. Census sites a
# debug row names are checked there, not by global class and message.
cp <- utils::read.csv(file.path(base, "call_placements.csv"), stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
for (p in placement_problems(list.files(file.path(cand_tree, "R"), pattern = "[.]R$", full.names = TRUE), cp)) fail(p)
via_call <- unlist(strsplit(cp$census_site_ids[cp$branch == "debug" & nzchar(cp$census_site_ids)], " "))
bw <- utils::read.csv(file.path(base, "behaviour_witnessed.csv"), stringsAsFactors = FALSE)
behaviour_witnessed <- bw$site_id
own_debug_keys <- paste(cs$fn, key(cs$class, cs$message), sep = " :: ")[cs$debug_only]
keep_prod <- cen$disposition %in% c("production_unchanged", "production_moved_verbatim") & (nzchar(cen$message) | nzchar(cen$class))
prod_required <- paste(mapply(owner_of, cen$file[keep_prod], cen$fn[keep_prod]), key(cen$class[keep_prod], cen$message[keep_prod]), sep = " :: ")
for (k in seq_len(nrow(cen))) {
  if (!nzchar(cen$message[k]) && !nzchar(cen$class[k])) next   # no literal to look for; the verbatim diff (O5) covers it
  kk <- key(cen$class[k], cen$message[k])
  # A lean site's message or class may name a lean_ function or class that the
  # switch renames to ledgr_ (name map rule; R205): the renamed spelling counts
  # as the same refusal in its owner, and nothing else does.
  if (startsWith(cen$file[k], "dev/")) {
    kr <- gsub("\\blean_", "ledgr_", kk, perl = TRUE)
    o0 <- owner_of(cen$file[k], cen$fn[k])
    if (!paste(o0, kk, sep = " :: ") %in% c(own_keys, own_debug_keys) && paste(o0, kr, sep = " :: ") %in% c(own_keys, own_debug_keys)) kk <- kr
  }
  disp <- cen$disposition[k]
  if (disp %in% c("production_unchanged", "production_moved_verbatim")) {
    o <- owner_of(cen$file[k], cen$fn[k])
    if (is.na(o) || !paste(o, kk, sep = " :: ") %in% own_keys)
      fail("refusal no longer raised in production by its owner ", o, ": ", cen$site_id[k], " (", substr(kk, 1L, 80L), ")")
  }
  if (disp == "production_retained_elsewhere" && !kk %in% prod_keys)
    fail("refusal no longer raised in production: ", cen$site_id[k], " (", substr(kk, 1L, 80L), ")")
  # A debug-only refusal must still exist in its final owner, whatever places
  # it (supplement re-review 3, Q3). A refusal its placement row covers may be
  # unguarded inside a validator called only in debug; any other must sit in
  # its owner's debug branch, and not in the owner's production code unless
  # another census row keeps the same refusal there (re-review 2, P4). The
  # behaviour-witnessed sites are LDG-3292's.
  if (disp == "debug_only" && !cen$site_id[k] %in% behaviour_witnessed) {
    o <- owner_of(cen$file[k], cen$fn[k])
    ok <- paste(o, kk, sep = " :: ")
    if (is.na(o) || !ok %in% union(own_keys, own_debug_keys)) {
      fail("debug-only refusal missing from its owner: ", cen$site_id[k], " (owner ", o, ")")
    } else if (!cen$site_id[k] %in% via_call) {
      if (!ok %in% own_debug_keys) fail("debug-only refusal missing from its owner's debug branch: ", cen$site_id[k], " (owner ", o, ")")
      if (ok %in% own_keys && !ok %in% prod_required) fail("debug-only refusal raised in production by its owner: ", cen$site_id[k], " (owner ", o, ")")
    }
  }
  if (disp == "retired" && (kk %in% prod_keys || kk %in% debug_keys) &&
      !any(cen$disposition[key(cen$class, cen$message) == kk] %in% c("production_unchanged", "production_moved_verbatim", "production_retained_elsewhere", "debug_only")))
    fail("retired refusal still raised: ", cen$site_id[k])
}
cat(sprintf("switch check: %d problems\n", length(problems)))
if (length(problems)) { cat(problems, sep = "\n"); quit(status = 1L) }
cat("SWITCH CHECK PASS\n")
