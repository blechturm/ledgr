# Admission and trusted reconstruction share the same source shape. No
# user expression is evaluated to discover whether it returns a function.
ledgr_strategy_encoding <- function(x, label) {
  if (l10n_info()[["UTF-8"]]) return(invisible(NULL))
  check <- function(s) {
    if (any(grepl("[^\\x01-\\x7f]", s, perl = TRUE, useBytes = TRUE))) {
      rlang::abort(sprintf("Non-ASCII content in %s. Use an R session with a native UTF-8 locale.", label),
                   class = "ledgr_strategy_encoding_unsupported")
    }
  }
  visit <- function(node) {
    # Call and formal tags are not entries in attributes().
    if (is.call(node) || is.pairlist(node)) check(names(node))
    attrs <- attributes(node)
    if (length(attrs)) {
      for (key in setdiff(names(attrs), c("srcref", "srcfile", "wholeSrcref"))) {
        check(key)
        visit(attrs[[key]])
      }
    }
    if (is.symbol(node)) check(as.character(node))
    else if (is.character(node)) check(node)
    else if (is.call(node) || is.pairlist(node) || is.list(node) || is.expression(node)) {
      for (i in seq_along(node)) {
        if (!identical(node[[i]], quote(expr = ))) visit(node[[i]])
      }
    }
  }
  visit(x)
}

ledgr_strategy_parse_definition <- function(text, label) {
  ledgr_strategy_encoding(text, label)
  parsed <- tryCatch(parse(text = text, keep.source = FALSE, encoding = "UTF-8"),
    error = function(e) rlang::abort(sprintf("Cannot parse %s.", label),
                                    class = "ledgr_strategy_parse_failed", parent = e))
  if (length(parsed) != 1L) {
    rlang::abort(sprintf("%s must contain exactly one expression.", label),
                 class = "ledgr_strategy_parse_failed")
  }
  expr <- parsed[[1L]]
  ledgr_strategy_encoding(expr, label)
  if (!is.call(expr) || !identical(expr[[1L]], quote(`function`)) ||
      length(expr) != 4L || !is.pairlist(expr[[2L]]) || !is.null(expr[[4L]])) {
    rlang::abort(sprintf("%s must be a single function definition.", label),
                 class = "ledgr_strategy_not_function")
  }
  expr
}

ledgr_strategy_definition <- function(fn) {
  as.call(list(quote(`function`), formals(fn), body(fn), NULL))
}

ledgr_strategy_same_definition <- function(x, y) {
  identical(x, y, num.eq = FALSE, single.NA = FALSE, ignore.srcref = FALSE)
}

ledgr_strategy_build <- function(expr, bindings) {
  env <- list2env(bindings, parent = baseenv())
  attr(env, "ledgr_providers") <- attr(bindings, "ledgr_providers", exact = TRUE)
  lockEnvironment(env, bindings = TRUE)
  fn <- eval(expr, envir = baseenv())
  environment(fn) <- env
  fn
}

ledgr_strategy_policy <- function(expr, scope) {
  qualified <- scope$qualified
  free <- unique(c(scope$calls, scope$values))
  seen <- c(free, qualified$name)
  if (length(scope$ambient)) {
    return(paste("Direct workspace or option access:", paste(scope$ambient, collapse = ", "),
                 "Use params for research settings."))
  }
  if (scope$supers) return("Strategy uses global assignment (`<<-`).")
  if (length(scope$mutations)) return(paste("Unsupported context mutation", scope$mutations[1L]))
  # Keep the existing private-context checker for its complete set of
  # spelling rules. Visit defaults as well as the executable body.
  # all.names() and the checker's name walk skip formal pairlists.
  # Include their defaults explicitly in the all-text scan.
  if (length(scope$defaults)) expr <- as.call(c(list(quote(`{`), expr), scope$defaults))
  private <- ledgr_strategy_private_context_access(expr, free, qualified, scope$strings)
  private <- unique(c(private, intersect(free, ledgr_pulse_context_future_carriers()),
                      intersect(free, ledgr_strategy_ledgr_internal_names())))
  if (length(private)) {
    return(paste("Strategy reaches private context internals:", paste(private, collapse = ", "),
                 "Use public context fields or ledgr_history_frame()."))
  }
  forbidden <- intersect(seen, c(ledgr_determinism_forbidden_calls(TRUE), ledgr_strategy_rng_mutation_functions()))
  if (length(forbidden)) return(paste("Forbidden calls or RNG mutation:", paste(forbidden, collapse = ", ")))
  if (length(scope$dynamic)) {
    return(paste("Use an explicit function instead of dynamic lookup in", paste(scope$dynamic, collapse = ", ")))
  }
  if (length(scope$ambiguous)) {
    return(paste("Uncertain local binding:", paste(scope$ambiguous, collapse = ", "),
                 "Assign it before the condition or call, or qualify an external name."))
  }
  NULL
}

ledgr_strategy_prepare_definition <- function(fn, label = "strategy", recorded = NULL, parsed = NULL,
                                               declared = NULL, composed = NULL) {
  if (is.null(recorded)) recorded <- attr(environment(fn), "ledgr_providers", exact = TRUE)
  problems <- list()
  if (is.null(parsed)) {
    original <- ledgr_strategy_definition(fn)
    ledgr_strategy_encoding(original, label)
    text <- ledgr_deparse_one(fn)
    expr <- tryCatch(ledgr_strategy_parse_definition(text, label),
                     ledgr_strategy_parse_failed = function(e) NULL,
                     ledgr_strategy_not_function = function(e) NULL)
    if (is.null(expr) || (!ledgr_strategy_same_definition(original, expr) &&
                          !ledgr_strategy_same_definition(utils::removeSource(original), expr))) {
      problems$source <- sprintf("%s cannot round-trip exactly. Use an exactly representable expression or params.", label)
    }
  } else {
    expr <- original <- parsed
    text <- NULL
  }
  scope <- ledgr_strategy_scope(if (length(problems)) original else expr, declared, composed)
  # Also include private fields inside a default even when the name is
  # hidden from all.names() by the pairlist of formals.
  reason <- ledgr_strategy_policy(original, scope)
  if (!is.null(reason)) problems$policy <- reason
  packages <- sort(unique(scope$qualified$package), method = "radix")
  packages <- packages[!vapply(packages, ledgr_strategy_package_is_tier1, logical(1))]
  rng <- sort(intersect(c(scope$calls, scope$values, scope$qualified$name),
                        ledgr_strategy_ambient_rng_functions()), method = "radix")
  if (length(declared)) {
    # Helper edges are verified by the graph walk in each original scope.
    # Keep the ordinary policy scan above, including the private carriers.
    edges <- intersect(c(scope$calls, scope$values), declared)
    helper_values <- intersect(scope$values, declared)
    scope$calls <- setdiff(scope$calls, declared)
    scope$values <- setdiff(scope$values, declared)
  }
  resolutions <- ledgr_strategy_resolve(scope, environment(fn), recorded)
  problems <- c(problems, resolutions$problems)
  allowed <- !length(problems)
  versions <- list()
  built <- NULL
  if (allowed && !length(declared)) {
    versions <- ledgr_strategy_requirements(packages)
    for (arg in scope$qualified_functions) {
      pkg <- as.character(arg[[2L]])
      name <- as.character(arg[[3L]])
      if (!is.function(ledgr_strategy_export(pkg, name))) {
        problems[[name]] <- sprintf("%s::%s is not a callable argument.", pkg, name)
      }
    }
    allowed <- !length(problems)
    if (allowed && is.null(parsed)) {
      attr(resolutions$bindings, "ledgr_providers") <- resolutions$providers
      built <- ledgr_strategy_build(expr, resolutions$bindings)
    }
  }
  tier <- if (!allowed) "tier_3" else if (length(packages) || length(rng)) "tier_2" else "tier_1"
  notes <- c(if (length(scope$model)) paste("Model-data names not inspected:", paste(scope$model, collapse = ", ")),
             if (length(rng)) paste("Ambient RNG calls:", paste(rng, collapse = ", ")),
             if (length(packages)) paste("Direct packages:", paste(packages, collapse = ", ")))
  reason <- if (!allowed) paste(unlist(problems, use.names = FALSE), collapse = " ") else
    if (length(notes)) paste(notes, collapse = " ") else "Static preflight checked source and lexical bindings."
  preflight <- structure(list(
    tier = tier, allowed = allowed, reason = reason,
    unresolved_symbols = sort(unique(c(names(resolutions$problems), scope$ambiguous, character())), method = "radix"),
    package_dependencies = packages, qualified_package_dependencies = packages,
    worker_dependencies = list(require_namespace = packages),
    ambient_rng_symbols = rng, notes = c(notes, character()),
    providers = resolutions$providers, requirements = versions
  ), class = "ledgr_strategy_preflight")
  result <- list(preflight = preflight, fn = built, source = text, providers = resolutions$providers,
                 requirements = versions)
  if (length(declared)) {
    result$hints <- resolutions$hints
    result$edges <- edges
    result$fallbacks <- intersect(edges, scope$fallbacks)
    result$values <- helper_values
    result$free <- c(scope$calls, scope$values)
    result$expr <- expr
  }
  result
}
