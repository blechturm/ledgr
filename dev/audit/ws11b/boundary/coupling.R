# One-off source measurement. Arguments: baseline archive root, v0.2.2 archive
# root, git log file, current worktree (test/reference evidence), report, scratch.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 6L)
Sys.setenv(TMPDIR = file.path(args[6], "tmp"))

symbol <- function(x) if (is.symbol(x)) as.character(x) else ""
ordered <- function(x) sort(unique(x), method = "radix")
csv <- function(x) paste(ordered(x), collapse = ", ")
missing_arg <- unname(alist(x = ))

scan_definition <- function(fn, imports) {
  calls <- packages <- character()
  own <- all <- nesting <- nonlocal <- 0L
  walk <- function(node, nested = FALSE, depth = 0L) {
    if (!is.call(node)) return(invisible(NULL))
    parts <- as.list(node)
    head <- symbol(parts[[1L]])
    if (nzchar(head)) calls <<- c(calls, head)
    if (head %in% names(imports)) packages <<- c(packages, imports[[head]])
    if (head %in% c("::", ":::")) packages <<- c(packages, as.character(parts[[2L]]))
    lookup <- head %in% c("requireNamespace", "getExportedValue", "ledgr_has_namespace") ||
      (is.call(parts[[1L]]) && identical(parts[[1L]], quote(utils::packageVersion)))
    if (lookup && length(parts) > 1L && is.character(parts[[2L]])) {
      packages <<- c(packages, parts[[2L]])
    }
    if (head %in% c("if", "for", "while", "repeat", "switch")) {
      all <<- all + 1L
      if (!nested) own <<- own + 1L
      depth <- depth + 1L
      nesting <<- max(nesting, depth)
    }
    if (head %in% c("<<-", "->>")) nonlocal <<- nonlocal + 1L
    if (head == "function") {
      walk(parts[[3L]], TRUE, depth)
      return(invisible(NULL))
    }
    for (i in seq_along(parts)) {
      if (!identical(unname(parts[i]), missing_arg)) walk(parts[[i]], nested, depth)
    }
  }
  walk(fn[[3L]])
  list(calls = ordered(calls), packages = ordered(packages), own = own, all = all,
       nesting = nesting, nonlocal = nonlocal,
       body = paste(deparse(fn[[3L]], width.cutoff = 500L, control = "keepInteger"), collapse = "\n"))
}

read_definitions <- function(root, imports = list()) {
  paths <- list.files(file.path(root, "R"), pattern = "[.]R$", full.names = TRUE)
  paths <- paths[basename(paths) != "cpp11.R"]
  definitions <- unlist(lapply(paths, function(path) {
    source <- parse(path, keep.source = TRUE, encoding = "UTF-8")
    refs <- attr(source, "srcref")
    Filter(Negate(is.null), lapply(seq_along(source), function(i) {
      node <- source[[i]]
      if (!is.call(node) || symbol(node[[1L]]) != "<-" || length(node) != 3L ||
          !is.symbol(node[[2L]]) || !is.call(node[[3L]]) ||
          symbol(node[[3L]][[1L]]) != "function") return(NULL)
      ref <- refs[[i]]
      c(list(name = symbol(node[[2L]]), file = basename(path), line = ref[1L],
             span = ref[3L] - ref[1L] + 1L), scan_definition(node[[3L]], imports))
    }))
  }), recursive = FALSE)
  names(definitions) <- vapply(definitions, `[[`, "", "name")
  stopifnot(!anyDuplicated(names(definitions)))
  index <- data.frame(name = names(definitions), stringsAsFactors = FALSE)
  for (field in c("file", "body")) index[[field]] <- vapply(definitions, `[[`, "", field)
  for (field in c("line", "span", "own", "all", "nesting", "nonlocal")) {
    index[[field]] <- vapply(definitions, `[[`, 0L, field)
  }
  calls <- lapply(definitions, function(definition) intersect(definition$calls, names(definitions)))
  list(index = index, calls = calls, files = length(paths),
       packages = lapply(definitions, `[[`, "packages"))
}

# Assign each top-level definition to at most one responsibility. For mixed
# sources, match the named definition or family before the enclosing file.
responsibility <- function(n, f) {
  if (f == "indicator-ttr.R") {
    if (grepl("catalogue|warmup_rules|adapter_ttr_rows", n)) return("TTR catalogue and warmup")
    return("TTR bridge")
  }
  if (n == "ledgr_dependency_versions" || f == "run-preparation.R" ||
      n %in% c("ledgr_run_match_feature_fields", "ledgr_run_check_feature_set")) return("Preparation receipt")
  if (f == "indicator-builtins.R" || n %in% c("ledgr_bounded_ema_series", "ledgr_simple_rsi_series", "ledgr_strict_sma_series")) return("Native indicators")
  if (f == "indicator-adapters.R") return("Custom indicator wrappers")
  if (f == "indicator-dev.R" || grepl("^ledgr_indicator_(register|remove|get|list)$", n)) return("Indicator development and registry")
  if (f %in% c("indicator.R", "feature-adapters.R", "feature-map.R", "feature-parameters.R", "features-engine.R",
               "indicator-bundle.R", "indicator-history.R", "feature-alias-map.R", "feature-inspection.R",
               "history-features.R", "precompute-features.R")) return("Shared feature rules")
  if (grepl("^validation-", f)) return("Statistical diagnostics")
  if (f %in% c("business-objective.R", "sweep-filter.R")) return("Objectives and filters")
  if (f == "plot.R") return("Plotting")
  if (grepl("^(print|format)\\.ledgr_", n) || f == "display-text.R" ||
      grepl("^ledgr_print_|^ledgr_sweep_review_(print_|top_display|top_cols|issue_cols|issue_settings_text|cause_text)|^ledgr_summary_(time_label|window_line|lead_lines)$|^ledgr_selection_(table_lines|count_lines)$", n)) return("Text presentation")
  if (f == "sweep-retention.R") return("Retained sweep evidence")
  if (f == "sweep-review.R" && n != "ledgr_temp_store") return("Sweep review and ranking")
  if (n %in% c("ledgr_compute_equity_curve", "ledgr_compute_equity_curve_impl", "ledgr_results", "as_tibble.ledgr_backtest", "ledgr_result_with_run_id", "ledgr_match_result_table")) return("Result projection")
  if (f %in% c("sim-bars.R", "sim-pit-inputs.R", "demo-strategies.R")) return("Synthetic and teaching inputs")
  if (f %in% c("signal-strategy.R", "strategy-types.R") ||
      n == "ledgr_align_weights" ||
      (f == "strategy-helpers.R" && grepl("signal|select|weight_equal", n))) return("Signal and selection helpers")
  if (f == "strategy-helpers.R") return("Target sizing")
  if (f == "snapshot_adapters.R" && grepl("yahoo", n)) return("Yahoo connector")
  if (n == "ledgr_facts_sessions_qlcal") return("qlcal connector")
  if (f %in% c("snapshot_adapters.R", "availability-facts.R", "availability-ingest.R", "availability-inspection.R",
               "availability-persistence.R", "fact-evidence.R", "observation-fields.R", "snapshots-create.R",
               "snapshots-seal.R", "snapshots-hash.R", "snapshot-verification.R", "snapshot-quarantine.R",
               "snapshot-native.R", "snapshot-hash-sql.R")) return("Canonical input, seal and fact reads")
  if (f %in% c("execution-timing.R", "quantity-step.R", "compiled-spot-fifo.R", "lot-accounting.R",
               "cost-model.R", "availability-economics.R")) return("Shared spot execution rules")
  if (f == "metric-context.R") return("Shared metric conventions")
  if (f %in% c("history-frame.R", "history-substrate.R", "history-policy.R", "history-treatment.R", "history-prepare.R")) return("Shared causal history")
  if (f %in% c("walk-forward.R", "walk-forward-folds.R", "walk-forward-grid.R", "walk-forward-comparison.R",
               "walk-forward-selection.R", "walk-forward-identity.R", "walk-forward-list.R", "walk-forward-inspection.R")) return("Walk-forward orchestration and evidence")
  "Other core"
}

revision_metrics <- function(tree) {
  i <- tree$index
  by_name <- stats::setNames(i$file, i$name)
  cross <- lengths(Map(function(name, callees) {
    callees[by_name[callees] != by_name[[name]]]
  }, i$name, tree$calls))
  q <- function(x, p) as.integer(stats::quantile(x, p, type = 1L))
  dup <- duplicated(i$body) | duplicated(i$body, fromLast = TRUE)
  c(files = tree$files, definitions = nrow(i), span_lines = sum(i$span),
    span_median = q(i$span, .5), span_p95 = q(i$span, .95), span_max = max(i$span),
    decisions_own = sum(i$own), decisions_all = sum(i$all),
    decisions_own_p95 = q(i$own, .95), decisions_all_p95 = q(i$all, .95),
    nesting_p95 = q(i$nesting, .95), nesting_max = max(i$nesting),
    nonlocal_sites = sum(i$nonlocal), nonlocal_defs = sum(i$nonlocal > 0L),
    cross_file_pairs = sum(cross), cross_file_callees_p95 = q(cross, .95),
    equal_bodies = sum(dup), equal_body_groups = length(unique(i$body[dup])))
}

namespace <- parse(file.path(args[1], "NAMESPACE"))
exported <- vapply(Filter(function(x) symbol(x[[1L]]) == "export", as.list(namespace)),
                   function(x) symbol(x[[2L]]), "")
s3 <- Filter(function(x) symbol(x[[1L]]) == "S3method", as.list(namespace))
methods <- vapply(s3, function(x) paste(as.character(x[[2L]]), as.character(x[[3L]]), sep = "."), "")
imports <- list()
for (entry in Filter(function(x) symbol(x[[1L]]) == "importFrom", as.list(namespace))) {
  for (name in as.list(entry)[-(1:2)]) imports[[symbol(name)]] <- symbol(entry[[2L]])
}
description <- read.dcf(file.path(args[1], "DESCRIPTION"))
package_list <- function(field) trimws(sub("[(].*", "", strsplit(description[1, field], ",", fixed = TRUE)[[1L]]))
hard <- package_list("Imports")
optional <- package_list("Suggests")
current <- read_definitions(args[1], imports)
old <- read_definitions(args[2])
i <- current$index
i$owner <- mapply(responsibility, i$name, i$file, USE.NAMES = FALSE)

reached <- function(roots) {
  seen <- character()
  while (length(roots)) {
    seen <- c(seen, roots)
    roots <- setdiff(unlist(current$calls[roots], use.names = FALSE), seen)
  }
  seen
}

cochange <- function(path) {
  log <- readLines(path, warn = FALSE)
  is_commit <- startsWith(log, "commit:")
  included <- grepl("^R/[^/]+[.]R$", log) & log != "R/cpp11.R"
  commits <- split(log[included], cumsum(is_commit)[included])
  multiple <- Filter(function(paths) length(unique(paths)) > 1L, commits)
  pairs <- unlist(lapply(multiple, function(paths) {
    combn(ordered(paths), 2L, function(pair) paste(pair, collapse = " + "))
  }), use.names = FALSE)
  counts <- sort(table(pairs), decreasing = TRUE)
  list(commits = sum(is_commit), with_r = length(commits), multiple = length(multiple), counts = counts)
}

main <- function() {
  sink(args[5])
  on.exit(sink())
  cat("Revisions: v0.2.2 7539be45; integrated baseline 4bbd890d (Cut 58 product e062efe0)\n")
  print(cbind(v022 = revision_metrics(old), cut58 = revision_metrics(current)))
  cat("\nFold ownership witness (line span / own decisions / all decisions / nonlocal assignments):\n")
  print(i[i$name %in% c("ledgr_fold_envelope_plain", "ledgr_walk_forward_impl", "ledgr_carrier_problem"),
          c("name", "file", "line", "span", "own", "all", "nonlocal")], row.names = FALSE)
  cc <- cochange(args[3])
  cat("\nNonmerge commits / touching R / touching multiple R files:", cc$commits, cc$with_r, cc$multiple, "\n")
  print(head(cc$counts, 10L))
  cat("\nDESCRIPTION Imports:", csv(hard), "\nDESCRIPTION Suggests:", csv(optional),
      "\nLinkingTo:", description[1, "LinkingTo"], "\n")
  cat("NAMESPACE exports / S3 registrations:", length(exported), length(methods), "\n")
  for (owner in setdiff(ordered(i$owner), "Other core")) {
    rows <- i[i$owner == owner, ]
    roots <- rows$name
    direct <- setdiff(unlist(current$calls[roots], use.names = FALSE), roots)
    transitive <- setdiff(reached(roots), roots)
    direct_pkg <- unlist(current$packages[roots], use.names = FALSE)
    transitive_pkg <- setdiff(unlist(current$packages[transitive], use.names = FALSE), direct_pkg)
    cat("\n", owner, " (", nrow(rows), " definitions, ", sum(rows$span), " lines)\n", sep = "")
    cat("  Exports:", csv(intersect(roots, exported)), "\n")
    cat("  Registered methods:", csv(intersect(roots, methods)), "\n")
    cat("  Local external calls (immediate / reachable):", length(unique(direct)), length(transitive), "\n")
    cat("  Called responsibilities (immediate):", csv(i$owner[match(direct, i$name)]), "\n")
    cat("  Imports (immediate / reachable-only):", csv(intersect(hard, direct_pkg)), "/", csv(intersect(hard, transitive_pkg)), "\n")
    cat("  Suggests (immediate / reachable-only):", csv(intersect(optional, direct_pkg)), "/", csv(intersect(optional, transitive_pkg)), "\n")
  }
  cat("\nOther core:", sum(i$owner == "Other core"), "definitions,", sum(i$span[i$owner == "Other core"]), "lines\n")

  roots <- file.path(args[4], "tests", "testthat")
  dedicated <- file.path(roots, "test-context-ttr-adapter.R")
  tests <- list.files(roots, pattern = "^test-.*[.]R$", full.names = TRUE)
  mentions <- Filter(function(path) any(grepl("TTR|ledgr_ind_ttr", readLines(path, warn = FALSE))), tests)
  cat("\nDedicated TTR test file", length(readLines(dedicated, warn = FALSE)),
      "physical lines and", sum(grepl("^test_that[(]", readLines(dedicated, warn = FALSE))), "test blocks\n")
  cat("TTR textual references outside the dedicated test:", csv(basename(setdiff(mentions, dedicated))), "\n")
  doc <- function(path) length(readLines(file.path(args[4], path), warn = FALSE))
  for (path in c("man/ledgr_ind_ttr.Rd", "man/ledgr_ind_ttr_outputs.Rd", "man/ledgr_ind_ttr_warmup_rules.Rd",
                 "vignettes/ttr-indicators.qmd", "vignettes/indicators.qmd", "vignettes/custom-indicators.qmd")) {
    cat("Docs:", path, doc(path), "physical lines\n")
  }
}

main()
write.csv(i[setdiff(names(i), "body")], file.path(args[6], "definitions.csv"), row.names = FALSE)
edge_list <- data.frame(caller = rep(i$name, lengths(current$calls)),
                        callee = unlist(current$calls, use.names = FALSE))
write.csv(edge_list, file.path(args[6], "edges.csv"), row.names = FALSE)
