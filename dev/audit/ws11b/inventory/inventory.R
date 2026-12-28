# Rscript inventory.R <worktree> <output-dir> [<private adapter R dir> ...]
# Private inputs are optional. Pass production R directories only. The output
# discloses only per-surface aggregate counts of literal ledgr:: calls.
args <- commandArgs(TRUE)
stopifnot(length(args) >= 2L)
root <- normalizePath(args[[1L]], winslash = "/", mustWork = TRUE)
area <- file.path(root, "dev/audit/ws11b/inventory")
scratch <- "E:/ledgr-tmp/ws11b/inventory"
dir.create(file.path(scratch, "tmp"), recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = file.path(scratch, "tmp"))
audit_lib <- "E:/ledgr-tmp/ws11b/lib"
.libPaths(c(audit_lib, .libPaths()))
library(ledgr)
stopifnot(as.character(packageVersion("ledgr")) == "0.3.0",
          normalizePath(find.package("ledgr")) == normalizePath(file.path(audit_lib, "ledgr")))
out <- normalizePath(args[[2L]], winslash = "/", mustWork = TRUE)
stopifnot(out %in% c(normalizePath(area, winslash = "/"), normalizePath(scratch, winslash = "/")))
source(file.path(area, "families.R"), encoding = "UTF-8")

read_lines <- function(path) readLines(path, warn = FALSE, encoding = "UTF-8")
collapse <- function(x) paste(sort(unique(as.character(x)), method = "radix"), collapse = " | ")
compact <- function(x) trimws(gsub("[[:space:]]+", " ", x))
write_table <- function(x, file) {
  write.csv(x, file.path(out, file), row.names = FALSE, na = "", fileEncoding = "UTF-8")
}
files_under <- function(path, pattern) {
  list.files(file.path(root, path), pattern, recursive = TRUE, full.names = TRUE)
}

# NAMESPACE declarations and installed tables are read independently.
decl <- parse(file.path(root, "NAMESPACE"))
directive <- vapply(decl, function(x) as.character(x[[1L]]), "")
explicit <- unlist(lapply(decl[directive == "export"], function(x) as.character(as.list(x)[-1L])))
pairs <- t(vapply(decl[directive == "S3method"],
                  function(x) as.character(as.list(x)[2:3]), c("", "")))
method_names <- paste(pairs[, 1L], pairs[, 2L], sep = ".")
ns <- asNamespace("ledgr")
ns_exports <- getNamespaceExports(ns)
attached <- ls("package:ledgr")
installed <- getNamespaceInfo(ns, "S3methods")
installed_methods <- paste(installed[, 1L], installed[, 2L], sep = ".")
generic_owner <- function(generic) {
  if (generic %in% c("Math", "Ops", "Summary", "Complex")) return("base group")
  for (pkg in c("ledgr", "base", "utils", "graphics", "stats", "tibble")) {
    if (generic %in% getNamespaceExports(pkg)) return(pkg)
  }
  ""
}
methods <- data.frame(
  name = method_names, generic = pairs[, 1L], class = pairs[, 2L],
  generic_owner = vapply(pairs[, 1L], generic_owner, ""),
  installed = method_names %in% installed_methods, dispatch = FALSE,
  stringsAsFactors = FALSE
)
for (i in seq_len(nrow(methods))) {
  method <- methods[i, ]
  if (!nzchar(method$generic_owner)) next
  found <- if (method$generic_owner == "base group") {
    get0(method$name, get(".__S3MethodsTable__.", asNamespace("base")), inherits = FALSE)
  } else {
    getS3method(method$generic, method$class, optional = TRUE,
                envir = asNamespace(method$generic_owner))
  }
  methods$dispatch[i] <- is.function(found) &&
    identical(found, get0(method$name, ns, inherits = FALSE))
}

# Rd markup is parsed rather than matching alias-looking text in examples.
rd_tag <- function(rd, tag) Filter(function(x) identical(attr(x, "Rd_tag"), tag), rd)
rd_text <- function(rd) paste(unlist(rd, use.names = FALSE), collapse = "")
rd_field <- function(rd, tag) rd_text(rd_tag(rd, paste0("\\", tag)))
rd_files <- files_under("man", "[.]Rd$")
docs <- lapply(rd_files, tools::parse_Rd, encoding = "UTF-8")
names(docs) <- vapply(docs, rd_field, "", tag = "name")
aliases <- lapply(docs, function(rd) vapply(rd_tag(rd, "\\alias"), rd_text, ""))
title <- vapply(docs, function(rd) compact(rd_field(rd, "title")), "")
value <- vapply(docs, function(rd) compact(rd_field(rd, "value")), "")
inputs <- vapply(docs, function(rd) compact(rd_field(rd, "usage")), "")
description <- vapply(docs, function(rd) compact(rd_field(rd, "description")), "")
contract_value <- ifelse(nzchar(value), value, description)
doc_body <- vapply(docs, function(rd) rd_text(Filter(function(x) {
  attr(x, "Rd_tag") %in% c("\\description", "\\details", "\\value", "\\section")
}, rd)), "")
topic_of <- function(name) names(aliases)[vapply(aliases, function(x) name %in% x, FALSE)]
all_aliases <- unique(unlist(aliases, use.names = FALSE))
installed_help <- tools::Rd_db("ledgr")
installed_aliases <- unique(unlist(lapply(installed_help, function(rd) {
  vapply(rd_tag(rd, "\\alias"), rd_text, "")
}), use.names = FALSE))
data_names <- utils::data(package = "ledgr")$results[, "Item"]
condition_names <- setdiff(aliases[["ledgr_condition_classes"]], "ledgr_condition_classes")

# Resolve each configured reference entry in topic/alias space, recording the
# navigation separately from the help database. Current reference YAML uses
# literal aliases or starts_with() only; fail on a new selector syntax.
site <- yaml::read_yaml(file.path(root, "_pkgdown.yml"))
reference <- do.call(rbind, lapply(site$reference, function(section) {
  do.call(rbind, lapply(unlist(section$contents), function(entry) {
    if (grepl('^starts_with\\("[^"]+"\\)$', entry)) {
      prefix <- sub('^starts_with\\("([^"]+)"\\)$', "\\1", entry)
      selected <- union(names(docs)[startsWith(names(docs), prefix)],
                        names(docs)[vapply(aliases, function(x) any(startsWith(x, prefix)), FALSE)])
    } else {
      stopifnot(!grepl("[(]", entry))
      selected <- union(intersect(entry, names(docs)), topic_of(entry))
    }
    data.frame(section = section$title, entry = entry,
               topic = if (length(selected)) selected else "")
  }))
}))
articles <- do.call(rbind, lapply(site$articles, function(section) {
  data.frame(section = section$title, article = unlist(section$contents))
}))
article_source <- files_under("vignettes", "[.]qmd$")
article_keys <- sub("[.]qmd$", "", substring(article_source, nchar(root) + 12L))
articles$source_exists <- articles$article %in% article_keys
articles$installed_source <- vapply(articles$article, function(x) {
  nzchar(system.file("doc", paste0(basename(x), ".html"), package = "ledgr"))
}, FALSE)
articles$in_installed_vignette_index <- basename(articles$article) %in%
  utils::vignette(package = "ledgr")$results[, "Item"]
method_help <- function(method) {
  direct <- topic_of(method$name)
  if (length(direct)) return(direct)
  if (method$generic %in% explicit) return(topic_of(method$generic))
  character()
}

# AST calls for Rd examples and calls from other exported functions. The
# former are checked but never evaluated by this census. Check the public
# namespace, lexical example definitions and bare calls separately.
scan_calls <- function(code) {
  calls <- list()
  local <- character()
  visit <- function(node) {
    if (is.expression(node) || is.pairlist(node)) {
      for (i in seq_along(node)) if (!identical(node[[i]], quote(expr = ))) visit(node[[i]])
    }
    if (!is.call(node)) return(invisible(NULL))
    head <- node[[1L]]
    if (is.call(head) && is.symbol(head[[1L]]) && as.character(head[[1L]]) %in% c("::", ":::")) {
      calls[[length(calls) + 1L]] <<- c(as.character(head[[3L]]),
                                      as.character(head[[2L]]), as.character(head[[1L]]))
    }
    if (is.symbol(head)) {
      name <- as.character(head)
      calls[[length(calls) + 1L]] <<- c(name, "", "")
      if (name %in% c("<-", "=") && is.symbol(node[[2L]])) {
        local <<- c(local, as.character(node[[2L]]))
      }
    }
    for (i in seq_along(node)[-1L]) if (!identical(node[[i]], quote(expr = ))) visit(node[[i]])
  }
  visit(code)
  data <- if (length(calls)) do.call(rbind, calls) else matrix(character(), 0L, 3L)
  colnames(data) <- c("name", "package", "qualifier")
  list(calls = data, local = unique(local))
}
example_code <- lapply(docs, rd_field, tag = "examples")
examples <- lapply(example_code, function(code) {
  tryCatch(scan_calls(parse(text = code)), error = identity)
})
bad_examples <- names(examples)[vapply(examples, inherits, FALSE, what = "error")]
example_problems <- list()
example_names <- vector("list", length(examples))
names(example_names) <- names(examples)
for (topic in setdiff(names(examples), bad_examples)) {
  x <- examples[[topic]]
  calls <- x$calls
  bare <- calls[, "package"] == ""
  ledgr_call <- calls[, "package"] == "ledgr" |
    (bare & !calls[, "name"] %in% x$local &
       (startsWith(calls[, "name"], "ledgr_") | calls[, "name"] %in% method_names))
  example_names[[topic]] <- unique(calls[ledgr_call, "name"])
  bad <- ledgr_call & (!calls[, "name"] %in% ns_exports | calls[, "qualifier"] == ":::")
  example_problems[[topic]] <- paste0(calls[bad, "package"], calls[bad, "qualifier"],
                                     calls[bad, "name"], recycle0 = TRUE)
}
export_calls <- setNames(lapply(explicit, function(name) {
  x <- getExportedValue("ledgr", name)
  if (!is.function(x)) return(character())
  calls <- scan_calls(body(x))$calls
  unique(calls[calls[, "package"] %in% c("", "ledgr"), "name"])
}), explicit)

# File paths are static leads, using literal callee spelling followed by "(".
# Read once per corpus and return repository-relative paths only.
read_sources <- function(paths) {
  paths <- paths[!startsWith(paths, file.path(root, "dev/audit/ws11b/"))]
  setNames(lapply(paths, function(path) sub("^[[:space:]]*#.*$", "", read_lines(path))),
           substring(paths, nchar(root) + 2L))
}
corpora <- list(
  vignettes = read_sources(article_source),
  readme = read_sources(file.path(root, c("README.Rmd", "README.md"))),
  tests = read_sources(files_under("tests", "[.][Rr]$")),
  dev = read_sources(files_under("dev", "[.][Rr]$"))
)
pattern_for <- function(name) {
  paste0("(?<![[:alnum:]_.])\\Q", name, "\\E(?![[:alnum:]_.])")
}
consumer_names <- unique(c(explicit, method_names, data_names, condition_names, methods$class, all_aliases))
consumer_hits <- lapply(corpora, function(sources) {
  hits <- setNames(vector("list", length(consumer_names)), consumer_names)
  pattern <- "(?<![[:alnum:]_.])(?:[[:alnum:]_.]*ledgr_[[:alnum:]_.]+|LEDGR_[[:alnum:]_]+)(?![[:alnum:]_.])"
  for (file in names(sources)) {
    lines <- sources[[file]]
    symbols <- unique(unlist(regmatches(lines, gregexpr(pattern, lines, perl = TRUE)), use.names = FALSE))
    for (symbol in intersect(symbols, consumer_names)) hits[[symbol]] <- c(hits[[symbol]], file)
  }
  hits
})
private_counts <- NULL
private_unavailable <- private_internal <- NA_integer_
if (length(args) > 2L) {
  private_dirs <- args[-(1:2)]
  stopifnot(all(dir.exists(private_dirs)))
  private_counts <- setNames(integer(length(consumer_names)), consumer_names)
  private_unavailable <- private_internal <- 0L
  for (dir in private_dirs) {
    for (file in list.files(dir, "[.][Rr]$", recursive = TRUE, full.names = TRUE)) {
      # Do not let parse diagnostics echo private source or file names.
      parsed <- tryCatch(parse(text = read_lines(file)), error = function(e) NULL)
      if (is.null(parsed)) stop("Unable to parse a private adapter source file.", call. = FALSE)
      calls <- scan_calls(parsed)$calls
      called <- calls[calls[, "package"] == "ledgr" & calls[, "qualifier"] == "::", "name"]
      private_unavailable <- private_unavailable + sum(!called %in% c(ns_exports, data_names))
      private_internal <- private_internal + sum(calls[, "package"] == "ledgr" & calls[, "qualifier"] == ":::")
      counts <- table(called[called %in% names(private_counts)])
      private_counts[names(counts)] <- private_counts[names(counts)] + as.integer(counts)
    }
  }
}

family_index <- function(name) {
  ix <- which(vapply(families$pattern, grepl, FALSE, x = name, perl = TRUE))
  if (length(ix)) ix[[1L]] else NA_integer_
}
unmapped <- explicit[is.na(vapply(explicit, family_index, 1L))]
if (length(unmapped)) stop("No family for: ", collapse(unmapped))
row <- function(name, surface_type, kind, topics, owner = name, evidence = "", generic = "",
                alternative = "", direct = topics, search_name = name,
                input = collapse(inputs[topics]), output = collapse(contract_value[topics])) {
  fam <- family_index(owner)
  spec <- match(name, specific$name)
  if (!nzchar(evidence)) evidence <- if (!is.na(spec)) specific$owns[[spec]] else families$owns[fam]
  if (!nzchar(alternative)) {
    alternative <- if (!is.na(spec)) specific$alternative[[spec]] else families$alternative[fam]
  }
  data.frame(
    name = name, surface_type = surface_type, kind = kind,
    responsibility = families$responsibility[fam], workflows = families$tasks[fam],
    help_topic = collapse(topics), direct_help = collapse(direct),
    pkgdown_section = collapse(reference$section[reference$topic %in% topics]),
    purpose = collapse(title[topics]), input_contract = input,
    output_contract = output, adjacent = families$adjacent[fam],
    owns_semantics_validation_or_evidence = evidence, equivalent_or_alternative = alternative,
    generic = generic,
    examples = collapse(names(example_names)[vapply(example_names, function(x) search_name %in% x, FALSE)]),
    vignettes = collapse(consumer_hits$vignettes[[search_name]]),
    readme = collapse(consumer_hits$readme[[search_name]]),
    tests = collapse(consumer_hits$tests[[search_name]]),
    other_exports = collapse(setdiff(names(export_calls)[vapply(export_calls, function(x) search_name %in% x, FALSE)], name)),
    dev_scripts = collapse(consumer_hits$dev[[search_name]]),
    private_adapter_calls = unname(private_counts[search_name] %||% NA_integer_),
    stringsAsFactors = FALSE
  )
}
`%||%` <- function(x, fallback) if (is.null(x)) fallback else x
is_generic <- function(name) "UseMethod" %in% all.names(body(getExportedValue("ledgr", name)))
export_rows <- lapply(explicit, function(name) {
  kind <- "exported function"
  if (is_generic(name)) kind <- "S3 generic"
  else if (grepl(fixture_pattern, name)) kind <- "teaching/fixture helper"
  else if (grepl(low_level_pattern, name) || name %in% c("ledgr_run_strategy", "ledgr_sweep_strategy")) {
    kind <- "recovery or low-level interface"
  } else if (grepl(projection_pattern, name)) kind <- "projection of another public result"
  else if (grepl(extension_pattern, name, perl = TRUE)) kind <- "extension or adapter interface"
  row(name, "explicit export", kind, topic_of(name))
})

# Map class names to documents that describe them as returned values or
# dispatch targets. Supplemental loci cover named return classes with no
# registered method and help topics built around a generic or result.
extra_class <- c(
  ledgr_backtest = "ledgr_run", ledgr_backtest_summary = "summary.ledgr_backtest",
  ledgr_candidate_comparison = "print.ledgr_candidate_comparison",
  ledgr_corporate_action_policy = "ledgr_corporate_action_policy",
  ledgr_corporate_action_summary = "ledgr_corporate_action_summary",
  ledgr_cost_model = "ledgr_cost_spread_bps", ledgr_timing_model = "ledgr_timing_next_open",
  ledgr_extracted_strategy = "ledgr_run_strategy", ledgr_result_table = "ledgr_results",
  ledgr_return_panel = "ledgr_return_panel", ledgr_run_preparation = "ledgr_run_preparation",
  ledgr_sizing_summary = "summary.ledgr_backtest", ledgr_sweep_retention = "ledgr_sweep_retention",
  ledgr_walk_forward_sessions = "ledgr_walk_forward_list", ledgr_walk_forward_results = "ledgr_walk_forward",
  ledgr_feature_grid = "ledgr_feature_grid", ledgr_candidate_reproduction_key = "ledgr_candidate_reproduction_key"
)
table_classes <- paste0("ledgr_result_", c("equity", "returns", "fills", "trades",
                                         "availability", "ledger", "diagnostics", "reconciliation"))
extra_class <- c(extra_class, setNames(rep("ledgr_results", length(table_classes)), table_classes))
def_class <- paste(value, inputs, description)
names(def_class) <- names(docs)
class_topics <- function(cl) {
  matches <- names(def_class)[grepl(pattern_for(cl), def_class, perl = TRUE)]
  # A class can share its spelling with a constructor, including in usage.
  # Prefer the defining topic, otherwise place its class-specific method help first.
  method_aliases <- methods$name[methods$class == cl]
  unique(c(unname(extra_class[intersect(cl, names(extra_class))]), topic_of(cl),
           unlist(lapply(method_aliases, topic_of), use.names = FALSE), matches))
}
extra_owner <- c(ledgr_backtest = "ledgr_run", ledgr_backtest_summary = "ledgr_compute_metrics",
  ledgr_candidate_comparison = "ledgr_walk_forward", ledgr_corporate_action_summary = "ledgr_run_explain",
  ledgr_corporate_action_policy = "ledgr_corporate_actions",
  ledgr_run_completion = "ledgr_run_explain", ledgr_valuation_summary = "ledgr_run_explain",
  ledgr_result_table = "ledgr_results", ledgr_sizing_summary = "ledgr_run_explain",
  ledgr_walk_forward_sessions = "ledgr_walk_forward_list", ledgr_run_explanation = "ledgr_run_explain",
  ledgr_pulse_context = "ledgr_pulse_snapshot", ledgr_strategy_state_view = "ledgr_strategy_preflight",
  ledgr_executable_grid = "ledgr_strategy_grid", ledgr_fact_family = "ledgr_facts",
  ledgr_facts_report = "ledgr_facts_validate", ledgr_facts_resolution = "ledgr_facts_resolve",
  ledgr_extracted_strategy = "ledgr_run_strategy", ledgr_config = "ledgr_db_init",
  ledgr_indicator_bundle = "ledgr_indicator", ledgr_history = "ledgr_history_frame",
  ledgr_metrics = "ledgr_compute_metrics", ledgr_param_ref = "ledgr_param",
  ledgr_comparison = "ledgr_run_compare", ledgr_precomputed_features = "ledgr_precompute_features",
  ledgr_risk_model = "ledgr_risk_chain", ledgr_objective_criterion = "ledgr_business_objective",
  ledgr_universe_rule = "ledgr_universe_members", ledgr_valuation_policy = "ledgr_valuation_stale",
  ledgr_selection_rule = "ledgr_rule_argmax", ledgr_timing_model = "ledgr_timing_next_open",
  default = "ledgr_candidate"
)
extra_owner <- c(extra_owner, setNames(rep("ledgr_results", length(table_classes)), table_classes))
class_owner <- function(cl) if (cl %in% names(extra_owner)) unname(extra_owner[cl]) else cl
method_rows <- lapply(seq_len(nrow(methods)), function(i) {
  method <- methods[i, ]
  direct <- topic_of(method$name)
  topics <- unique(c(method_help(method), head(class_topics(method$class), 1L)))
  evidence <- switch(method$generic,
    print = "Presentation of a public result or declaration",
    close = "Resource lifecycle for the documented handle",
    summary = "Validated overview or focused evidence read",
    "Generic-specific behavior for the class; see usage or class help"
  )
  row(method$name, "S3 registration", "registered method", topics, class_owner(method$class),
      evidence = evidence, generic = paste0(method$generic_owner, "::", method$generic), direct = direct)
})
class_rows <- lapply(setdiff(unique(c(methods$class, names(extra_class))), "default"), function(cl) {
  topics <- head(class_topics(cl), 1L)
  if (!length(topics)) return(NULL)
  row(cl, "documented value", "result class", topics, class_owner(cl),
      evidence = "Class of the documented value or declaration; dispatch follows the registered generic",
      direct = topic_of(cl))
})

condition_sections <- rd_tag(docs[["ledgr_condition_classes"]], "\\section")
names(condition_sections) <- vapply(condition_sections, function(x) compact(rd_text(x[[1L]])), "")
condition_text <- vapply(condition_sections, rd_text, "")
condition_rows <- lapply(condition_names, function(name) {
  noted <- names(condition_text)[grepl(pattern_for(name), condition_text, perl = TRUE)]
  row(name, "documented value", "condition class", "ledgr_condition_classes", owner = name,
      evidence = "Documented refusal, warning or error discriminator", alternative = "Condition handling by class",
      output = collapse(noted))
})
data_rows <- lapply(data_names, function(name) {
  row(name, "public dataset", "teaching/fixture helper", topic_of(name), name,
      evidence = "Packaged teaching data", alternative = "Analyst-built synthetic input")
})
component_rows <- lapply(seq_len(nrow(documented)), function(i) {
  entry <- documented[i, ]
  stopifnot(entry$topic %in% names(docs))
  row(entry$name, "documented value", entry$kind, entry$topic, entry$owner,
      evidence = entry$owns, search_name = entry$owner)
})
ctx_schema <- lapply(grep("^(top|plane) \\|", strsplit(doc_body[["ledgr_strategy_context"]], "\n")[[1L]],
                         value = TRUE), function(line) {
  fields <- trimws(strsplit(line, "|", fixed = TRUE)[[1L]])
  name <- paste0("ctx$", fields[[2L]], if (fields[[4L]] == "function") "()")
  row(name, "documented value", "documented component/table schema", "ledgr_strategy_context",
      owner = "ledgr_strategy_preflight", evidence = "Pulse-visible named member with documented axis and missingness",
      search_name = "ledgr_strategy_context", input = "Strategy callback or public pulse inspection",
      output = paste(fields[4:8], collapse = " / "))
})
typed_values <- names(value)[grepl("\\b(tibble|table|data[ .-]frame|panel|named list|matrix)\\b",
                                  value, perl = TRUE, ignore.case = TRUE)]
# A help topic is the unit for schemas described together. Explicit sub-
# surfaces above record the individually selectable result variants.
typed_rows <- lapply(setdiff(typed_values, unique(documented$topic)), function(topic) {
  candidates <- intersect(aliases[[topic]], explicit)
  if (!length(candidates)) return(NULL)
  row(paste0(topic, " value schema"), "documented value", "documented component/table schema",
      topic, owner = candidates[[1L]], evidence = "Documented returned table or structured value",
      search_name = candidates[[1L]])
})

special_topics <- c(ledgr = "ledgr-package", `ledgr-package` = "ledgr-package",
  ledgr_condition_classes = "ledgr_condition_classes", ledgr_identity_fields = "ledgr_identity_fields",
  ledgr_identity = "ledgr_identity_fields", ledgr_strategy_context = "ledgr_strategy_context",
  ctx = "ledgr_strategy_context", ledgr_availability_policy = "ledgr_availability_policy",
  ledgr_objective_criteria = "ledgr_objective_criteria", ledgr_facts_inspection = "ledgr_facts_inspection")
special_rows <- lapply(names(special_topics), function(name) {
  row(name, "documentation", "documentation topic", unname(special_topics[name]),
      evidence = "Help namespace locator for a concept or family", alternative = "Use its documented operations")
})
result <- do.call(rbind, c(export_rows, method_rows, class_rows, condition_rows,
                          data_rows, component_rows, ctx_schema, typed_rows, special_rows))
stopifnot(!anyDuplicated(result[c("name", "surface_type", "kind")]))
write_table(result, "exports.csv")
methods$direct_help <- method_names %in% all_aliases
methods$generic_help <- methods$generic %in% all_aliases
methods$class_help <- vapply(methods$class, function(x) length(class_topics(x)) > 0L, FALSE)
write_table(methods, "dispatch.csv")
write_table(reference, "reference.csv")
write_table(articles, "articles.csv")

# An explicit current-format reader with an Rd usage is distinct from a
# deliberately help-only alias, result class, data, or condition.
doc_nonexports <- setdiff(all_aliases, union(ns_exports, method_names))
explained_aliases <- unique(c(names(special_topics), names(extra_class), data_names, condition_names,
                              vapply(class_rows[!vapply(class_rows, is.null, FALSE)], function(x) x$name, "")))
unexplained_aliases <- setdiff(doc_nonexports, explained_aliases)
live_nonexports <- unexplained_aliases[vapply(unexplained_aliases, function(name) {
  is.function(get0(name, ns, inherits = FALSE))
}, FALSE)]
condition_helper_collisions <- condition_names[vapply(condition_names, function(name) {
  is.function(get0(name, ns, inherits = FALSE))
}, FALSE)]
unresolved_aliases <- setdiff(unexplained_aliases, live_nonexports)
namespace_lines <- read_lines(file.path(root, "NAMESPACE"))
counts <- c(export_lines = sum(grepl("^export\\(", namespace_lines)),
  explicit_directives = sum(directive == "export"), explicit_names = length(unique(explicit)),
  installed_namespace_exports = length(ns_exports), attached_objects = length(attached),
  s3_lines = sum(grepl("^S3method\\(", namespace_lines)),
  s3_directives = sum(directive == "S3method"), s3_pairs = length(unique(method_names)),
  installed_s3_rows = nrow(installed), dispatch_matches = sum(methods$dispatch),
  rd_topics = length(docs), rd_aliases = length(all_aliases), documented_conditions = length(condition_names),
  parsed_example_topics = sum(nzchar(unlist(example_code))) - length(bad_examples),
  pkgdown_topics = length(unique(reference$topic[nzchar(reference$topic)])),
  pkgdown_articles = nrow(articles), inventory_rows = nrow(result))
export_only <- result[result$surface_type == "explicit export", ]
e1 <- do.call(rbind, lapply(unique(families$responsibility), function(family) {
  group <- export_only[export_only$responsibility == family, ]
  task_counts <- vapply(1:6, function(task) sum(grepl(as.character(task), group$workflows, fixed = TRUE)), 1L)
  data.frame(responsibility = family, exports = nrow(group), t(task_counts), check.names = FALSE)
}))
names(e1)[-(1:2)] <- paste0("task_", 1:6)
write_table(e1, "census.csv")
historical <- read.csv(file.path(root, "inst/design/audits/v0_2_2_export_shape_audit_exports.csv"))$export
checks <- list(
  namespace_only = setdiff(explicit, ns_exports), installed_only = setdiff(ns_exports, explicit),
  attached_only = setdiff(attached, ns_exports), declared_s3_only = setdiff(method_names, installed_methods),
  installed_s3_only = setdiff(installed_methods, method_names), dispatch_mismatch = methods$name[!methods$dispatch],
  exports_without_worktree_help = setdiff(explicit, all_aliases),
  exports_without_installed_help = setdiff(explicit, installed_aliases),
  aliases_only_in_worktree = setdiff(all_aliases, installed_aliases),
  aliases_only_installed = setdiff(installed_aliases, all_aliases),
  documented_namespace_functions_not_exported = live_nonexports,
  internal_helpers_sharing_condition_alias = condition_helper_collisions,
  former_producers_now_documented_result_classes = intersect(
    c("ledgr_corporate_action_summary", "ledgr_run_completion", "ledgr_valuation_summary"), explained_aliases),
  unresolved_aliases = unresolved_aliases,
  methods_with_no_exported_generic = methods$name[!nzchar(methods$generic_owner)],
  methods_without_direct_help = methods$name[!methods$direct_help],
  methods_without_direct_generic_or_class_help = methods$name[!methods$direct_help & !methods$generic_help & !methods$class_help],
  example_parse_failures = bad_examples,
  example_non_public_calls = unlist(lapply(names(example_problems)[lengths(example_problems) > 0L], function(topic) {
    paste(topic, unique(example_problems[[topic]]), sep = " -> ")
  }), use.names = FALSE),
  examples_with_explicit_namespace_lookup = names(example_code)[grepl(
    '(asNamespace|getFromNamespace)\\([^\\n]*["\']ledgr["\']', example_code, perl = TRUE)],
  reference_selectors_without_topics = reference$entry[!nzchar(reference$topic)],
  visible_topics_without_reference = setdiff(names(docs)[vapply(docs, function(rd) {
    !any(vapply(rd_tag(rd, "\\keyword"), rd_text, "") == "internal")
  }, FALSE)], reference$topic),
  removed_cut47_topics_present_in_reference = intersect(c("LEDGR_LAST_BAR_NO_FILL", "ledgr_backtest"), reference$entry),
  public_backtest_methods_missing_from_reference = setdiff(
    c("print.ledgr_backtest", "summary.ledgr_backtest", "as_tibble.ledgr_backtest",
      "close.ledgr_backtest", "plot.ledgr_backtest"), reference$topic),
  article_entries_without_source = articles$article[!articles$source_exists],
  article_sources_not_in_navigation = setdiff(article_keys, articles$article),
  added_since_v0_2_2 = setdiff(explicit, historical), retired_since_v0_2_2 = setdiff(historical, explicit)
)
report <- c(
  sprintf("%s: %s", names(counts), counts),
  sprintf("private production source directories scanned: %s", max(0L, length(args) - 2L)),
  sprintf("private qualified calls to inventoried surfaces: %s",
          if (is.null(private_counts)) "unmeasured" else sum(private_counts)),
  sprintf("inventoried surfaces with private qualified calls: %s",
          if (is.null(private_counts)) "unmeasured" else sum(private_counts > 0L)),
  sprintf("private qualified calls missing from installed public API: %s",
          if (is.na(private_unavailable)) "unmeasured" else private_unavailable),
  sprintf("private triple-colon call sites: %s", if (is.na(private_internal)) "unmeasured" else private_internal),
  "", unlist(lapply(names(checks), function(label) {
    values <- sort(unique(as.character(checks[[label]])), method = "radix")
    c(sprintf("%s (%d)", label, length(values)), paste0("  ", values, recycle0 = TRUE))
  }), use.names = FALSE)
)
writeLines(report, file.path(out, "agreement.txt"), useBytes = TRUE)
cat(paste(head(report, length(counts) + 5L), collapse = "\n"), "\n")
