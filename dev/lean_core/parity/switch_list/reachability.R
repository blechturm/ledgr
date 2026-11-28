# LDG-3285 (Cut 28): which R/ functions does the switched package still
# reach? A second version of dev/spikes/switch_probe/reachability.R that
# answers holistic review B's H2:
# - roots are the exports, every S3 method registered in NAMESPACE
#   (getNamespaceInfo(ns, "S3methods")) and .onLoad/.onAttach;
# - the lean fold is one node per production function of loop.R, plan.R,
#   fifo.R, marks.R, facts.R, checks.R and prepare.R, without the old P3
#   seat (lean_plan_clean, lean_plan_stage, lean_stage_plan) and the
#   harness installers;
# - each lean function's `if (<condition naming .lean_debug>)` branches are
#   cut out of its production body and counted separately, so a package
#   function the lean core reaches only from a debug site is listed as such,
#   with the sites;
# - the lean aliases of package functions (lean_pin_ctx_dollar,
#   lean_pin_output_handler) count as references to them; the harness
#   fallback lean_pin_envelope does not.
# The switch replaces ledgr_fold_envelope (the lean envelope),
# ledgr_history_substrate_for_experiment (lean preparation) and adds the lean
# fast path to `$.ledgr_pulse_context` (deletion-readiness addendum 1, rule 1).
# Static analysis: dynamic dispatch it cannot see makes "unreached" an upper
# bound, to be confirmed by the suite.
#
#   Rscript reachability_v2.R --lib=<pin library> --tree=<repository> --out=<dir>
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
tree <- normalizePath(arg("tree"), winslash = "/", mustWork = TRUE)
out <- arg("out")
# --broken=<kind> reintroduces one known mistake so its control must fail:
# body_only (read bodies, not defaults), no_s3 (no S3 roots), any_debug (any
# condition naming .lean_debug is debug-only), flat_lean (every lean function
# a production root).
broken <- { b <- grep("^--broken=", commandArgs(TRUE), value = TRUE); if (length(b)) sub("^--broken=", "", b[[1L]]) else "" }
dir.create(out, recursive = TRUE, showWarnings = FALSE)
.libPaths(unique(c(lib, .libPaths())))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"), file.path(lib, "ledgr")))
ns <- asNamespace("ledgr")
fns <- Filter(function(n) is.function(get(n, envir = ns)), ls(ns, all.names = TRUE))


# Names a function refers to: the globals of the whole function (formals and
# their defaults included, nested closures included) plus string literals
# (do.call, get, match.fun, registerS3method). Cut 28 review round 1, R1: an
# earlier version read the body only and missed default-argument calls.
names_of_fn <- function(f) {
  if (identical(broken, "body_only")) f <- eval(call("function", NULL, body(f)))
  g <- tryCatch(codetools::findGlobals(f, merge = TRUE), error = function(e) all.names(body(f)))
  txt <- paste(deparse(f), collapse = "\n")
  s <- unique(unlist(regmatches(txt, gregexpr("\"[A-Za-z._$][A-Za-z0-9._$]*\"", txt))))
  unique(c(g, gsub("\"", "", s)))
}
edges <- lapply(stats::setNames(fns, fns), function(n) intersect(names_of_fn(get(n, envir = ns)), fns))

# Lean production functions, each split into production and debug parts.
lean_dir <- file.path(tree, "dev", "lean_core")
lean_files <- c("loop.R", "plan.R", "fifo.R", "marks.R", "facts.R", "checks.R", "prepare.R")
lean_env <- new.env(parent = ns)
lean_env$.lean_debug <- FALSE
lean_file_of <- list()
for (f in lean_files) {
  before <- ls(lean_env, all.names = TRUE)
  sys.source(file.path(lean_dir, f), envir = lean_env, keep.source = FALSE)
  for (n in setdiff(ls(lean_env, all.names = TRUE), before)) lean_file_of[[n]] <- f
}
old_seat <- c("lean_plan_clean", "lean_plan_stage", "lean_stage_plan")
lean_fns <- Filter(function(n) is.function(lean_env[[n]]) && identical(environment(lean_env[[n]]), lean_env) &&
  !grepl("_install$", n) && !n %in% old_seat, ls(lean_env, all.names = TRUE))
alias <- c(lean_pin_ctx_dollar = "$.ledgr_pulse_context", lean_pin_output_handler = "ledgr_output_handler")
# Debug-only: the condition is .lean_debug or a && chain that starts with it
# (`if (.lean_debug || x)` also runs in production).
debug_cond <- function(e) {
  while (is.call(e) && identical(e[[1L]], as.name("&&"))) e <- e[[2L]]
  if (identical(broken, "any_debug")) return(".lean_debug" %in% all.names(e) || identical(e, as.name("debug")))
  identical(e, as.name(".lean_debug")) || identical(e, as.name("debug"))   # fifo.R: debug <- .lean_debug
}
split_debug <- function(e) {
  dbg <- list()
  walk <- function(e) {
    if (!is.call(e)) return(e)
    if (identical(e[[1L]], as.name("if")) && debug_cond(e[[2L]])) {
      dbg[[length(dbg) + 1L]] <<- e[1:3]
      return(if (length(e) == 4L) walk(e[[4L]]) else NULL)
    }
    for (k in seq_along(e)[-1L]) if (!identical(e[[k]], quote(expr = ))) {
      v <- walk(e[[k]])
      if (is.null(v)) e[k] <- list(NULL) else e[[k]] <- v
    }
    e
  }
  prod <- walk(e)
  list(prod = prod, debug = dbg)
}
# A lean function is node "L:<name>"; a name defined in the lean files means
# the lean definition (prepare.R's ledgr_history_substrate_bar_matrices too).
lean_node <- function(n) paste0("L:", n)
resolve <- function(nms) {
  nms <- c(nms, unname(alias[intersect(names(alias), nms)]))
  c(lean_node(intersect(nms, lean_fns)), setdiff(intersect(nms, fns), lean_fns))
}
lean_prod <- list(); lean_dbg <- list(); lean_rows <- list()
for (n in lean_fns) {
  f <- lean_env[[n]]
  sp <- split_debug(body(f))
  fp <- f; body(fp) <- if (is.null(sp$prod)) quote(NULL) else sp$prod
  lean_prod[[lean_node(n)]] <- resolve(names_of_fn(fp))
  lean_dbg[[lean_node(n)]] <- resolve(unique(unlist(lapply(sp$debug, function(d) names_of_fn(eval(call("function", NULL, d)))))))
  lean_rows[[n]] <- data.frame(lean_fn = n, file = lean_file_of[[n]], debug_sites = length(sp$debug), stringsAsFactors = FALSE)
}

# Production runs lean_envelope_code, the compiled body of lean_fold_envelope_plain
# (loop.R, the hashed-frame pattern); the plain function itself is the debug path.
lean_prod[[lean_node("lean_fold_envelope")]] <- union(lean_prod[[lean_node("lean_fold_envelope")]], lean_node("lean_fold_envelope_plain"))
ex <- getNamespaceExports(ns)
s3 <- getNamespaceInfo(ns, "S3methods")
s3_names <- ifelse(is.na(s3[, 3L]), paste(s3[, 1L], s3[, 2L], sep = "."), s3[, 3L])
roots <- intersect(unique(c(ex, if (!identical(broken, "no_s3")) s3_names, ".onLoad", ".onAttach")), fns)

reach <- function(edges, roots) {
  seen <- character(); todo <- roots
  while (length(todo)) {
    seen <- union(seen, todo)
    todo <- setdiff(unique(unlist(edges[todo])), seen)
  }
  seen
}
before <- reach(edges, roots)
# After the switch: the envelope and preparation bindings are the lean entry
# points, and the context method gains the lean fast path (addendum rule 1).
after_graph <- function(with_debug) {
  if (identical(broken, "flat_lean")) for (k in names(lean_prod)) lean_prod[[k]] <- union(lean_prod[[k]], lean_dbg[[k]])
  e <- c(edges, lean_prod)
  if (with_debug) for (k in names(lean_dbg)) e[[k]] <- union(e[[k]], lean_dbg[[k]])
  e[["ledgr_fold_envelope"]] <- lean_node("lean_fold_envelope")
  e[["ledgr_history_substrate_for_experiment"]] <- lean_node("lean_history_substrate_for_experiment")
  e[["$.ledgr_pulse_context"]] <- union(e[["$.ledgr_pulse_context"]], lean_node("lean_ctx_dollar"))
  e
}
after_prod_all <- reach(after_graph(FALSE), roots)
after_dbg_all <- reach(after_graph(TRUE), roots)
after_prod <- intersect(after_prod_all, fns)
after_all <- intersect(after_dbg_all, fns)
lean_reached_prod <- sub("^L:", "", grep("^L:", after_prod_all, value = TRUE))
lean_reached_dbg <- sub("^L:", "", grep("^L:", after_dbg_all, value = TRUE))
lean_prod_refs <- intersect(unique(unlist(lean_prod[lean_node(lean_reached_prod)])), fns)
# The debug sites through which each package function is reached only in debug.
debug_sites <- list()
for (n in lean_reached_dbg) for (g in intersect(lean_dbg[[lean_node(n)]], fns)) debug_sites[[g]] <- c(debug_sites[[g]], n)
for (n in names(lean_rows)) {
  lean_rows[[n]]$reached <- if (n %in% lean_reached_prod) "production" else if (n %in% lean_reached_dbg) "debug only" else "not reached"
}
lean_debug_refs <- names(debug_sites)

# code lines per function, from R/ (non-blank, non-comment)
lines_of <- list(); file_of <- list()
for (f in list.files(file.path(tree, "R"), pattern = "[.]R$", full.names = TRUE)) {
  exprs <- parse(f, keep.source = TRUE)
  src <- attr(exprs, "srcref")
  for (i in seq_along(exprs)) {
    e <- exprs[[i]]
    if (is.call(e) && as.character(e[[1L]]) %in% c("<-", "=") && length(e) == 3L &&
        is.call(e[[3L]]) && identical(e[[3L]][[1L]], as.name("function"))) {
      nm <- as.character(e[[2L]])
      txt <- as.character(src[[i]])
      lines_of[[nm]] <- sum(!grepl("^\\s*$", txt) & !grepl("^\\s*#", txt))
      file_of[[nm]] <- basename(f)
    }
  }
}
tab <- data.frame(fn = fns, stringsAsFactors = FALSE)
tab$file <- vapply(tab$fn, function(n) if (is.null(file_of[[n]])) NA_character_ else file_of[[n]], "")
tab$lines <- vapply(tab$fn, function(n) if (is.null(lines_of[[n]])) NA_real_ else lines_of[[n]], 0)
tab$reach_today <- tab$fn %in% before
tab$reach_after_production <- tab$fn %in% after_prod
tab$reach_after_with_debug <- tab$fn %in% after_all
tab$lean_production_calls <- tab$fn %in% lean_prod_refs
tab$lean_debug_sites <- vapply(tab$fn, function(n) paste(unique(debug_sites[[n]]), collapse = " "), "")
tab$status <- ifelse(!tab$reach_today, ifelse(tab$reach_after_production, "unreached today, reached after", "unreached today"),
  ifelse(tab$reach_after_production, "kept",
    ifelse(tab$reach_after_with_debug, "after the switch, reached only from lean debug sites", "old fold only")))
utils::write.csv(tab[order(tab$status, tab$file, tab$fn), ], file.path(out, "reachability_v2.csv"), row.names = FALSE)
utils::write.csv(do.call(rbind, lean_rows), file.path(out, "lean_functions.csv"), row.names = FALSE)

sm <- aggregate(lines ~ status, tab, sum)
cat("namespace functions:", length(fns), "; roots:", length(roots), "(S3 methods", length(intersect(s3_names, fns)), ")",
    "; lean production functions:", length(lean_fns), "; package functions lean production calls:", length(lean_prod_refs),
    "; only from lean debug sites:", length(setdiff(lean_debug_refs, lean_prod_refs)), "\n")
print(merge(as.data.frame(table(status = tab$status)), sm, all.x = TRUE), row.names = FALSE)

# Dynamic calls whose target is computed (cut review R1): do.call, match.fun,
# get, get0, exists, getExportedValue or registerS3method with a first argument
# that is neither a string literal nor a namespace function. Each is listed for
# review; a deletion candidate must not be reachable through one.
dyn_heads <- c("do.call", "match.fun", "get", "get0", "exists", "getExportedValue", "registerS3method")
dyn <- list()
for (f in list.files(file.path(tree, "R"), pattern = "[.]R$", full.names = TRUE)) {
  pd <- utils::getParseData(parse(f, keep.source = TRUE))
  calls <- pd[pd$token == "SYMBOL_FUNCTION_CALL" & pd$text %in% dyn_heads, ]
  for (k in seq_len(nrow(calls))) {
    expr_id <- pd$parent[pd$id == calls$parent[k]]
    kids <- pd[pd$parent == expr_id & pd$token == "expr", ]
    if (nrow(kids) < 2L) next
    first <- kids[order(kids$line1, kids$col1), ][2L, ]
    txt <- utils::getParseText(pd, first$id)
    literal <- grepl("^[\"']", txt)
    known <- txt %in% fns || txt %in% c("rbind", "cbind", "c", "paste", "paste0", "list", "mapply", "Map", "data.frame", "rlang::abort", "structure")
    if (!literal && !known) dyn[[length(dyn) + 1L]] <- data.frame(file = basename(f), line = calls$line1[k], call = calls$text[k],
      target = substr(txt, 1L, 80L), stringsAsFactors = FALSE)
  }
}
dyn <- do.call(rbind, dyn)
utils::write.csv(dyn, file.path(out, "dynamic_calls.csv"), row.names = FALSE)
cat("dynamic call sites with a computed target:", nrow(dyn), "\n")

# Controls (cut review R1): the analysis must get each of these right.
st <- stats::setNames(tab$status, tab$fn)
lr <- do.call(rbind, lean_rows)
lean_st <- stats::setNames(lr$reached, lr$lean_fn)
controls <- data.frame(
  control = c("an invoked default: ledgr_current_schema_definition() is the default of ledgr_current_schema_statements()",
              "an S3 root: print.ledgr_backtest is reached only as a registered method",
              "a debug-only helper: lean_debug_same is reached only from debug branches",
              "a condition that also runs in production: .lean_debug || !is.null(marks) keeps ledgr_availability_validate_strategy_targets",
              "the compiled envelope body: lean_p4_apply is reached in production through lean_envelope_code"),
  expected = c("kept", "kept", "debug only", "kept", "production"),
  actual = c(st[["ledgr_current_schema_definition"]], st[["print.ledgr_backtest"]], lean_st[["lean_debug_same"]],
             st[["ledgr_availability_validate_strategy_targets"]],
             if ("lean_p4_apply" %in% names(lean_st)) lean_st[["lean_p4_apply"]] else
               if (any(grepl("lean_p4_apply", deparse(body(lean_env$lean_fold_envelope_plain))))) "production (closure of the envelope)" else "missing"),
  stringsAsFactors = FALSE)
controls$pass <- controls$actual == controls$expected | (controls$expected == "production" & startsWith(controls$actual, "production"))
utils::write.csv(controls, file.path(out, "controls.csv"), row.names = FALSE)
print(controls[, c("expected", "actual", "pass")], row.names = FALSE)
if (!all(controls$pass)) stop("a reachability control failed")
