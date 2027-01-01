# SR7 checks declarations, not a transitive comparison of workspaces.
# Walk each distinct lexical chain once for the full set of names.
ledgr_helper_declarations <- function(root, helpers) {
  keys <- names(helpers)
  if (is.null(keys) || anyNA(keys) || any(!nzchar(keys)) || anyDuplicated(keys) ||
      any(make.names(keys) != keys) || any(keys %in% c("...", "ctx", "params")) ||
      any(grepl("^\\.\\.[0-9]+$", keys))) {
    rlang::abort("Use unique syntactic helper names distinct from ctx, params and ...",
                 class = "ledgr_invalid_args")
  }
  for (key in keys) {
    fn <- helpers[[key]]
    if (typeof(fn) != "closure" || isNamespace(environment(fn)) ||
        length(setdiff(names(attributes(fn)), c("srcref", "srcfile", "wholeSrcref")))) {
      rlang::abort(sprintf("Helper '%s' must be a plain R function. Use pkg::fn() for package code.", key),
                   class = "ledgr_invalid_args")
    }
  }
  definitions <- lapply(helpers, function(fn) utils::removeSource(ledgr_strategy_definition(fn)))
  scopes <- lapply(c(list(root), helpers), environment)
  labels <- c("strategy", keys)
  problems <- character()
  visible <- vector("list", length(scopes))
  # Most lists come from a single script. Avoid comparing a shared
  # environment against each earlier entry on that common path.
  distinct <- integer()
  for (i in seq_along(scopes)) {
    previous <- which(vapply(scopes[distinct], identical, logical(1), scopes[[i]]))
    if (length(previous)) {
      visible[[i]] <- visible[[distinct[previous[1L]]]]
      next
    }
    distinct <- c(distinct, i)
    lookup <- ledgr_strategy_lookup(scopes[[i]], keys, keys, character())
    for (key in names(lookup$found)) {
      fn <- lookup$found[[key]]$value
      if (typeof(fn) != "closure" ||
          !ledgr_strategy_same_definition(utils::removeSource(ledgr_strategy_definition(fn)), definitions[[key]])) {
        lookup$problems[[key]] <- "different visible definition"
      }
    }
    visible[[i]] <- lookup
  }
  for (i in seq_along(visible)) {
    issues <- visible[[i]]$problems
    for (key in names(issues)) {
      problems <- c(problems, sprintf("%s -> %s: %s. Rebuild the list or rename the helper.",
                                      labels[i], key, issues[[key]]))
    }
  }
  list(problems = problems, visible = visible)
}

# Each helper has its own formals and the outer helper frame as parent.
# The separate call frame keeps the root's locals out of every helper.
ledgr_helper_function <- function(root, definitions, providers) {
  statements <- lapply(names(definitions), function(key) call("<-", as.name(key), definitions[[key]]))
  invoke <- as.call(list(call("(", root), quote(ctx), quote(params)))
  expr <- as.call(list(quote(`function`), root[[2L]],
                       as.call(c(list(quote(`{`)), statements, list(invoke))), NULL))
  # Only the function literal is evaluated. Whole-definition admission
  # verifies the previously resolved providers and builds the sealed copy.
  ledgr_strategy_build(expr, structure(ledgr_strategy_verify_providers(providers),
                                       ledgr_providers = providers))
}

ledgr_strategy_compose <- function(root, helpers) {
  keys <- names(helpers)
  checked <- ledgr_helper_declarations(root, helpers)
  problems <- checked$problems
  nodes <- c(list(root), helpers)
  done <- logical(length(nodes))
  reports <- vector("list", length(nodes))
  # Follow only free lexical uses. Cache each analysis, including a failed
  # one, so a shared leaf is checked once and can report both paths.
  walk <- function(i, path) {
    if (done[i]) return(invisible(NULL))
    before <- length(problems)
    label <- paste(path, collapse = " -> ")
    part <- reports[[i]]
    if (is.null(part)) {
      part <- ledgr_strategy_prepare_definition(nodes[[i]], label, declared = keys)
      reports[[i]] <<- part
    }
    if (!part$preflight$allowed) problems <<- c(problems, paste0(label, ": ", part$preflight$reason))
    if (i > 1L) {
      free <- intersect(c("ctx", "params"), c(part$free, part$preflight$unresolved_symbols))
      if (length(free)) problems <<- c(problems, paste(label, "must receive", paste(free, collapse = ", "), "explicitly."))
    }
    # Value lookup cannot skip a data binding the way a call can.
    if (length(part$values)) {
      read <- ledgr_strategy_lookup(environment(nodes[[i]]), part$values, character(), part$values)
      for (key in names(read$found)) if (!is.function(read$found[[key]]$value)) {
        problems <<- c(problems, paste(label, "->", key, "resolves to data. Rename it or use params."))
      }
    }
    for (key in part$edges) {
      if (key %in% part$fallbacks && is.null(checked$visible[[i]]$found[[key]])) {
        problems <<- c(problems, paste(label, "->", key, "would add a callable fallback. Rename the local or formal."))
      }
      if (key %in% path[-1L]) {
        problems <<- c(problems, paste("Helper cycle:", paste(c(path, key), collapse = " -> ")))
      } else {
        walk(match(key, keys) + 1L, c(path, key))
      }
    }
    done[i] <<- length(problems) == before
  }
  walk(1L, "strategy")
  reached <- sort(keys[!vapply(reports[-1L], is.null, logical(1))], method = "radix")
  parts <- Filter(Negate(is.null), reports)
  preflights <- lapply(parts, `[[`, "preflight")
  collect <- function(field) {
    sort(unique(c(character(), unlist(lapply(preflights, `[[`, field),
                                      use.names = FALSE))), method = "radix")
  }
  providers <- do.call(c, unname(lapply(parts, `[[`, "providers")))
  providers <- providers[!duplicated(names(providers))]
  providers <- providers[order(names(providers) %||% character(), method = "radix")]
  if (!length(problems)) {
    if (!length(reached)) {
      result <- ledgr_strategy_prepare(root)
    } else {
      definitions <- lapply(reports[match(reached, keys) + 1L], `[[`, "expr")
      names(definitions) <- reached
      fn <- ledgr_helper_function(parts[[1L]]$expr, definitions, providers)
      result <- tryCatch(
        ledgr_strategy_prepare_definition(fn, "composed strategy", composed = reached),
        ledgr_strategy_provider_unavailable = function(e) {
          # A default forced in the outer frame cannot depend on a binding
          # introduced inside the root. Do not silently substitute a provider.
          report <- preflights[[1L]]
          report$allowed <- FALSE
          report$tier <- "tier_3"
          report$reason <- paste("Cannot preserve lookup in the composed strategy.",
                                 "Pass defaults explicitly or rename conflicting locals.", conditionMessage(e))
          list(preflight = report)
        })
      result$composed <- reached
    }
    report <- result$preflight
    if (!report$allowed) problems <- report$reason
  } else {
    result <- list()
    report <- preflights[[1L]]
    report$allowed <- FALSE
    report$tier <- "tier_3"
    report$providers <- providers
    report$unresolved_symbols <- collect("unresolved_symbols")
    report$package_dependencies <- report$qualified_package_dependencies <- collect("package_dependencies")
    report$worker_dependencies$require_namespace <- report$package_dependencies
    report$ambient_rng_symbols <- collect("ambient_rng_symbols")
    report$notes <- collect("notes")
  }
  report$reachable <- reached
  report$unused <- sort(setdiff(keys, reached), method = "radix")
  report$problems <- unique(problems)
  hints <- unlist(lapply(parts, `[[`, "hints"), use.names = FALSE)
  suggest <- unique(c(reached, setdiff(hints, c("ctx", "params"))))
  suggest <- suggest[make.names(suggest) == suggest]
  report$helper_call <- paste0("helpers = list(", paste(sprintf("%s = %s", suggest, suggest), collapse = ", "), ")")
  if (length(problems)) report$reason <- paste(c(report$problems, report$helper_call), collapse = " ")
  result$preflight <- report
  result
}

# Only trusted recovery parses a stored block. The kind and digest bind
# its text. Verify the shape before treating forward references as local.
ledgr_composed_names <- function(expr) {
  block <- expr[[3L]]
  if (!is.call(block) || !identical(block[[1L]], quote(`{`)) || length(block) < 3L) ledgr_strategy_mismatch()
  invocation <- block[[length(block)]]
  if (!is.call(invocation) || length(invocation) != 3L ||
      !identical(invocation[[2L]], quote(ctx)) || !identical(invocation[[3L]], quote(params)) ||
      !is.call(invocation[[1L]]) || !identical(invocation[[1L]][[1L]], quote(`(`)) ||
      length(invocation[[1L]]) != 2L) ledgr_strategy_mismatch()
  root <- invocation[[1L]][[2L]]
  if (!is.call(root) || !identical(root[[1L]], quote(`function`)) ||
      !identical(root[[2L]], expr[[2L]])) ledgr_strategy_mismatch()
  keys <- vapply(as.list(block)[2:(length(block) - 1L)], function(stmt) {
    if (!is.call(stmt) || length(stmt) != 3L || !identical(stmt[[1L]], quote(`<-`)) ||
        !is.symbol(stmt[[2L]]) || !is.call(stmt[[3L]]) ||
        !identical(stmt[[3L]][[1L]], quote(`function`))) ledgr_strategy_mismatch()
    as.character(stmt[[2L]])
  }, character(1), USE.NAMES = FALSE)
  if (!identical(keys, sort(unique(keys), method = "radix"))) ledgr_strategy_mismatch()
  keys
}
