# Resolve an entire definition against the original lexical chain. Do not
# use get(..., mode = "function") here: it can force a user's promise on
# the way to a perfectly ordinary package binding.
ledgr_strategy_lookup <- function(env, symbols, calls, values) {
  found <- problems <- list()
  imports <- FALSE
  while (length(symbols) && !identical(env, emptyenv())) {
    here <- symbols[rlang::env_has(env, symbols)]
    if (length(here)) {
      base <- identical(env, baseenv()) || isBaseNamespace(env)
      namespace <- isNamespace(env)
      tag <- environmentName(env)
      attached <- startsWith(tag, "package:") && tag %in% search() &&
        identical(env, as.environment(tag)) &&
        substring(tag, 9L) %in% loadedNamespaces() &&
        identical(attr(env, "path"), getNamespaceInfo(substring(tag, 9L), "path"))
      pkg <- if (base) "base" else if (namespace) getNamespaceName(env) else if (attached) substring(tag, 9L) else ""
      active <- rlang::env_binding_are_active(env, here)
      # pkgload attaches an unlocked development package. Inspect its
      # ordinary exports by value too, but never force a user promise.
      lazy <- if (base || namespace || imports || (attached && environmentIsLocked(env))) {
        active
      } else {
        rlang::env_binding_are_lazy(env, here)
      }
      for (name in here) {
        if (active[[name]] || lazy[[name]]) {
          problems[[name]] <- if (active[[name]]) "active binding" else "unforced promise"
          next
        }
        value <- get(name, env, inherits = FALSE)
        if (name %in% calls && !is.function(value)) {
          if (!name %in% values) next
          problems[[name]] <- "non-function value in function position"
          next
        }
        found[[name]] <- list(value = value, package = pkg, imports = imports)
      }
      symbols <- symbols[!symbols %in% c(names(found), names(problems))]
    }
    imports <- isNamespace(env) && !isBaseNamespace(env)
    env <- parent.env(env)
  }
  list(found = found, problems = problems)
}

# SR3. Fixed precedence independent of attachments. Consult declarations
# for a cold standard namespace so a miss never runs a package hook.
ledgr_strategy_providers <- c("ledgr", "stats", "graphics", "grDevices",
                              "utils", "datasets", "methods", "base")
ledgr_strategy_default_providers <- local({
  table <- NULL
  function(symbols) {
    if (is.null(table)) {
      index <- new.env(hash = TRUE, parent = emptyenv())
      for (pkg in rev(ledgr_strategy_providers)) {
        keys <- if (pkg == "base") ls(baseenv(), all.names = TRUE)
        else if (pkg %in% loadedNamespaces()) getNamespaceExports(pkg)
        else parseNamespaceFile(pkg, R.home("library"))$exports
        if (length(keys)) {
          entries <- as.list(rep.int(pkg, length(keys)))
          names(entries) <- keys
          list2env(entries, envir = index)
        }
      }
      table <<- index
    }
    unlist(mget(symbols, table, ifnotfound = list(NA_character_), inherits = FALSE), use.names = TRUE)
  }
})

ledgr_strategy_wrong_provider <- function(name, pkg) {
  rlang::abort(sprintf("Cannot verify recorded provider %s::%s. Restore this package and export or inspect the stored text.",
                       pkg, name), class = "ledgr_strategy_provider_unavailable")
}

ledgr_strategy_export <- function(pkg, name) {
  tryCatch({
    ns <- loadNamespace(pkg)
    if (!ledgr_strategy_package_exports(pkg, name) ||
        (exists(name, ns, inherits = FALSE) && bindingIsActive(name, ns))) {
      ledgr_strategy_wrong_provider(name, pkg)
    }
    getExportedValue(pkg, name)
  }, error = function(e) ledgr_strategy_wrong_provider(name, pkg))
}

ledgr_strategy_requirements <- function(packages, recorded = NULL) {
  versions <- list()
  for (pkg in packages) {
    version <- tryCatch(unname(as.character(getNamespaceVersion(loadNamespace(pkg)))),
                        error = function(e) "<not installed>")
    expected <- if (is.null(recorded)) "<installed>" else recorded[[pkg]]
    if (version == "<not installed>" || (!is.null(recorded) && !identical(version, expected))) {
      rlang::abort(sprintf(paste(
        "Strategy needs %s %s, found %s. Restore the package or inspect the stored text without trust.",
        "If the fold already committed, use ledgr_state_reconstruct(run_id, con) to finish publication."
      ), pkg, expected, version), class = "ledgr_strategy_version_mismatch")
    }
    versions[[pkg]] <- version
  }
  versions
}

ledgr_strategy_verify_providers <- function(providers, env = NULL) {
  bindings <- list()
  if (!is.null(env) && (!identical(parent.env(env), baseenv()) ||
                       !setequal(ls(env, all.names = TRUE), names(providers)))) {
    rlang::abort("The strategy enclosure differs from its verified providers.",
                 class = "ledgr_strategy_provider_unavailable")
  }
  for (name in names(providers)) {
    pkg <- providers[[name]]
    if (!pkg %in% ledgr_strategy_providers || pkg == "base" || name == "function") {
      ledgr_strategy_wrong_provider(name, pkg)
    }
    value <- ledgr_strategy_export(pkg, name)
    if (!is.null(env) && (bindingIsActive(name, env) || rlang::env_binding_are_lazy(env, name) ||
                          !identical(get(name, env, inherits = FALSE), value))) {
      ledgr_strategy_wrong_provider(name, pkg)
    }
    bindings[name] <- list(value)
  }
  bindings
}

ledgr_strategy_resolve <- function(scope, env, recorded = NULL) {
  symbols <- unique(c(scope$calls, scope$values))
  problems <- providers <- bindings <- list()
  hints <- character()
  if (is.null(recorded)) {
    original <- ledgr_strategy_lookup(env, symbols, scope$calls, scope$values)
    winners <- ledgr_strategy_default_providers(symbols)
  } else {
    providers <- recorded
    bindings <- ledgr_strategy_verify_providers(providers, env)
    extra <- setdiff(names(providers), symbols)
    if (length(extra)) ledgr_strategy_wrong_provider(extra[1L], providers[[extra[1L]]])
  }
  for (name in symbols) {
    if (is.null(recorded)) {
      unsafe <- original$problems[[name]]
      if (!is.null(unsafe)) {
        problems[[name]] <- sprintf("%s is an %s. Use an ordinary explicit function or params.", name, unsafe)
        next
      }
      pkg <- winners[[name]]
      actual <- original$found[[name]]
      fallback <- name %in% scope$fallbacks
      if (!is.null(actual) && !nzchar(actual$package) && !actual$imports &&
          !(name %in% scope$optional && is.function(actual$value) && !is.na(pkg))) {
        if (is.function(actual$value)) {
          origin <- environment(actual$value)
          if (typeof(actual$value) == "closure" && !isNamespace(origin)) hints <- c(hints, name)
          hint <- if (isNamespace(origin)) paste0(getNamespaceName(origin), "::", name) else "an explicit helper or pkg::fn"
          expected <- if (is.na(pkg)) "" else sprintf(" instead of %s::%s", pkg, name)
          problems[[name]] <- sprintf("%s resolves to a user function%s. Use %s.", name, expected, hint)
        } else {
          expected <- if (is.na(pkg)) "" else sprintf(" instead of %s::%s", pkg, name)
          problems[[name]] <- sprintf("%s resolves to user data%s. Use params or a causal feature.", name, expected)
        }
        next
      }
      # A value-only export (pi, for example) does not provide a
      # function. With no original function either, lookup fails alike.
      if (is.null(actual) && name %in% scope$optional &&
          (is.na(pkg) || !is.function(ledgr_strategy_export(pkg, name)))) next
      if (is.na(pkg) || (fallback && is.null(actual))) {
        if (is.null(actual) && name %in% scope$calls) hints <- c(hints, name)
        from <- if (is.null(actual)) "unresolved" else actual$package
        hint <- if (!is.null(actual) && nzchar(from)) paste0(from, "::", name) else "an explicit helper or pkg::fn"
        problems[[name]] <- sprintf("%s resolves to %s, expected %s. Use %s or rename it.",
                                    name, from, if (is.na(pkg)) "a verified provider" else pkg, hint)
        next
      }
      if (pkg == "base" && !is.null(actual) && actual$package == "base") next
      value <- ledgr_strategy_export(pkg, name)
      if (!is.null(actual) && !identical(actual$value, value)) {
        problems[[name]] <- sprintf("%s masks %s::%s. Qualify or rename it.", name, pkg, name)
        next
      }
      if (pkg != "base") {
        providers[[name]] <- pkg
        bindings[name] <- list(value)
      }
    } else {
      pkg <- providers[[name]] %||% "base"
      if (pkg == "base" && name %in% scope$optional) {
        # A base call or double absence was admitted. The enclosure
        # agrees with the record. Never fill it from a new search.
        next
      }
      value <- if (pkg == "base") ledgr_strategy_export("base", name) else bindings[[name]]
    }
    if (name %in% scope$calls && !is.function(value)) {
      problems[[name]] <- sprintf("%s::%s is not a function. Qualify or rename it.", pkg, name)
    }
  }
  order <- order(names(providers) %||% character(), method = "radix")
  list(providers = providers[order], bindings = bindings[order], problems = problems, hints = hints)
}
