#' Check a strategy before running it
#'
#' Run this while writing a strategy. It looks for common mistakes such as
#' using a threshold from your workspace or calling a function masked by
#' another package. Move settings into `params`, qualify package calls with
#' `pkg::fn()` and read market data through the public pulse APIs.
#'
#' - `tier_1` means ledgr can rebuild the definition with ledgr and packages
#'   distributed with R.
#' - `tier_2` also needs recorded direct packages or contains detected
#'   ambient random draws.
#' - `tier_3` means ledgr refuses the strategy before registering a run.
#'
#' Only use code and packages you trust. Preflight encourages reproducible
#' programming habits. It cannot certify code safety or identical results.
#' For example, a direct `getOption()` is refused but indirect reads can
#' escape detection. You are responsible for external data, method dispatch
#' and other runtime behaviour. Preflight, experiment construction and
#' trusted recovery can load namespaces and run package hooks. They never
#' call the strategy. Inspect shared code before requesting trusted recovery.
#' If preflight cannot load a package used by your strategy, install a
#' trusted copy and check that its namespace loads before trying again.
#'
#' Tier 3 strategies fail before execution with condition classes
#' `ledgr_strategy_tier3` and `ledgr_strategy_preflight_error`; there is no
#' `force = TRUE` override on `ledgr_run()` or `ledgr_sweep()`. Covered
#' forbidden calls include direct wall-clock/process-environment calls such as
#' `Sys.time()`, `Sys.Date()`, and `Sys.getenv()`, visible indirection such as
#' `do.call("Sys.time", list())`, dynamic lookup/evaluation helpers such as
#' `get()`, `eval()`, and `assign()`, global assignment with `<<-`, and visible
#' context mutation such as `attr(ctx, "secret") <- 1`.
#'
#' Strategies read the pulse context only through its public fields, its
#' public functions and exported ledgr helpers such as
#' [ledgr_history_frame()]. The preflight refuses as Tier 3 common access to
#' private context internals: extracting a private context field from any
#' object (`ctx$.history`, `x[[".notes"]]`); naming a field that holds
#' prepared data beyond the pulse anywhere, also inside `quote()`; naming a
#' non-exported ledgr object (`ledgr:::name`, or the bare name other than a
#' member or a name the strategy binds itself); calling, assigning through
#' (`base::body(f) <-`), or putting in a functional's function slot an
#' environment-reaching function (`environment()`, `parent.frame()`,
#' `asNamespace()`, `getFromNamespace()`, `get0()`, `mget()`, `body<-`,
#' `formals<-`, `as.function()`, `unserialize()` and their `rlang`
#' equivalents, also attached, as `lapply(x, "environment")` or as
#' `baseenv()$environment(...)`); and `substitute()` or `bquote()` with an
#' environment to evaluate in. A field, column or label called `environment`,
#' a strategy's own `config_hash` and a dot-prefixed name such as a model's
#' `$.fitted` are ordinary data.
#'
#' The check is static and best-effort, not a sandbox: R offers no private
#' memory. A strategy that deliberately subverts evaluation by a route the
#' check does not recognise (a function reached through an alias,
#' parentheses or `getElement()`, another package's replacement function,
#' `trace()`, names built at run time, iteration over the context, objects
#' from outside its body) is outside ledgr's guarantee, as is one that reads
#' a future-data file. ledgr guarantees that its own history, feature and
#' fact APIs return only data known at the decision time.
#'
#' Ambient strategy RNG calls such as `runif(1)` are Tier 2 under the execution
#' seed contract for ordinary sequential runs, but they are not certified for
#' parallel equivalence. Strategies that need pulse-specific
#' stochastic inputs in those paths should derive them from `ctx$pulse_seed`
#' without reading ambient `.Random.seed`, for example with
#' `withr::with_seed(ctx$pulse_seed, sample.int(n, 1))`. Preflight detects only
#' direct calls to `runif()`, `rnorm()` and `sample()`, also inside
#' `with_seed()`, which is why that recipe uses `sample.int()`. Other draws,
#' such as `sample.int()` or `rbinom()` outside `with_seed()`, are not detected
#' and are not certified either. Custom indicator generation has a stricter
#' deterministic feature contract; do not infer indicator RNG policy from
#' strategy preflight.
#'
#' @param strategy A function with signature `function(ctx, params)`.
#' @param helpers A named list of plain R functions, for example
#'   `list(score = score, allocate = allocate)`. Names must be unique and
#'   syntactic. Reserve `ctx`, `params`, `...` and `..1`-style names. Declare
#'   dependencies too. Pass context and settings as
#'   arguments. For package functions use `pkg::fn()` in the strategy.
#'   Rebuild the list after editing or sourcing your script. A visible
#'   definition that differs from the list conflicts even if unused.
#'   This comparison ignores comments and enclosing environments. It
#'   cannot detect a change behind a wrapper with identical code.
#' @return A `ledgr_strategy_preflight` object with fields `tier`, `allowed`,
#'   `reason`, `unresolved_symbols`, `package_dependencies`,
#'   `qualified_package_dependencies`, `providers`, `requirements`,
#'   `worker_dependencies`, `ambient_rng_symbols`, and `notes`.
#'   With helpers, `reachable` and `unused` name the functions included
#'   and omitted. `problems` lists paths to conflicts and `helper_call`
#'   suggests a list to rebuild. No helper is called.
#' @section Articles:
#' Reproducibility model:
#' `vignette("reproducibility", package = "ledgr")`
#' `system.file("doc", "reproducibility.html", package = "ledgr")`
#' @examples
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets
#' }
#' ledgr_strategy_preflight(strategy)
#' above_cutoff <- function(x, threshold) !is.na(x) & x > threshold
#' rule <- function(ctx, params) {
#'   target <- ctx$flat()
#'   target[above_cutoff(ctx$close, params$threshold)] <- 1
#'   target
#' }
#' ledgr_strategy_preflight(rule, helpers = list(above_cutoff = above_cutoff))
#' @export
ledgr_strategy_preflight <- function(strategy, helpers = list()) {
  if (!is.function(strategy)) {
    rlang::abort("`strategy` must be a function.", class = "ledgr_invalid_strategy_preflight")
  }
  ledgr_strategy_prepare(strategy, helpers)$preflight
}

#' @export
print.ledgr_strategy_preflight <- function(x, ...) {
  cat("ledgr Strategy Preflight\n")
  cat("=========================\n\n")
  cat("Tier:    ", x$tier, "\n", sep = "")
  cat("Allowed: ", if (isTRUE(x$allowed)) "TRUE" else "FALSE", "\n", sep = "")
  cat("Reason:  ", x$reason, "\n", sep = "")
  if (!is.null(x$reachable)) {
    show_names <- function(label, n) cat(label, if (length(n)) paste(n, collapse = ", ") else "none", "\n", sep = "")
    show_names("Included helpers: ", x$reachable)
    show_names("Unused helpers: ", x$unused)
    if (length(x$providers)) show_names("Providers: ", paste0(unlist(x$providers), "::", names(x$providers)))
  }
  if (length(x$unresolved_symbols) > 0L) {
    cat("Unresolved Symbols: ", paste(x$unresolved_symbols, collapse = ", "), "\n", sep = "")
  }
  if (length(x$package_dependencies) > 0L) {
    versions <- x$requirements
    packages <- if (length(versions)) paste(names(versions), unlist(versions)) else x$package_dependencies
    cat("Package Dependencies: ", paste(packages, collapse = ", "), "\n", sep = "")
  }
  if (length(x$notes) > 0L) {
    cat("\nNotes:\n")
    for (note in x$notes) {
      cat("- ", note, "\n", sep = "")
    }
  }
  invisible(x)
}

# Dot-prefixed members of a ledgr pulse context. They are private runtime
# carriers: `.history` holds the whole prepared history substrate and the
# others hold lookup state behind the public accessors (LDG-3072).
ledgr_pulse_context_private_fields <- function() {
  c(
    ".feature_vector", ".history", ".notes",
    ".schedule_query",
    ".positions", ".pulse_lookup", ".quantity_digits", ".safety_state"
  )
}

# The private fields that hold prepared data beyond the pulse: the history
# carrier and the lookup closures that reach it and the run's feature
# projection. Named anywhere, as a string or as a symbol (also inside
# `quote()`), they are refused; the other private fields (`.notes`,
# `.positions`, `.safety_state`) hold pulse-local state, so only their
# literal extraction is refused.
ledgr_pulse_context_future_carriers <- function() {
  c(".feature_vector", ".history", ".pulse_lookup")
}

# Functions that return a closure, call, frame or namespace environment, read
# a binding out of one, or rebuild a function inside an existing enclosure.
# Public context functions are closures over prepared state that extends past
# the pulse (for example the feature accessor's projection and the context
# itself), and ledgr's namespace holds the private history accessors, so a
# strategy may not reach either (LDG-3072). `base` covers base, utils and
# methods; `rlang` its equivalents.
ledgr_strategy_environment_functions <- function() {
  list(
    base = c(
      "environment", "environment<-", "parent.env", "parent.env<-",
      "parent.frame", "sys.function", "sys.frame", "sys.frames", "sys.call",
      "sys.calls", "sys.parent", "sys.parents", "sys.on.exit", "sys.status",
      "as.environment", "topenv", "asNamespace", "getNamespace",
      ".getNamespace", "loadNamespace", "getNamespaceInfo", "getFromNamespace",
      "get0", "mget", "dynGet", "getAnywhere", "body<-", "formals<-",
      "as.function", "unserialize"
    ),
    rlang = c(
      "fn_env", "get_env", "env_parent", "env_parents", "env_tail",
      "caller_env", "caller_fn", "current_env", "current_fn",
      "as_environment", "env_get", "env_get_list", "ns_env", "pkg_env",
      "ns_imports_env", "fn_body<-", "fn_fmls<-"
    )
  )
}

# Functions that call a function they are given by name or as a value, with
# the argument that names it, so an environment-reaching name in that slot is
# a call (`lapply(x, "environment")`, `match.fun("environment")`,
# `do.call("environment", ...)`). Their other arguments are data.
ledgr_strategy_functionals <- function() {
  c(
    lapply = "FUN", sapply = "FUN", vapply = "FUN", mapply = "FUN",
    Map = "f", rapply = "f", eapply = "FUN", tapply = "FUN", apply = "FUN",
    outer = "FUN", Reduce = "f", Filter = "f", Find = "f", Position = "f",
    match.fun = "FUN", do.call = "what", Vectorize = "FUN"
  )
}

# The argument of a functional call that names the function it calls, matched
# against the functional's formals; NULL when it cannot be matched.
ledgr_strategy_functional_target <- function(node, name, slot) {
  definition <- get(name, envir = baseenv())
  call <- node
  call[[1L]] <- as.name(name)
  matched <- tryCatch(match.call(definition, call), error = function(e) NULL)
  if (is.null(matched)) return(NULL)
  matched[[slot]]
}

# Objects of ledgr's namespace that are not exported.
ledgr_strategy_ledgr_internal_names <- local({
  cache <- NULL
  function() {
    if (is.null(cache)) {
      ns <- asNamespace("ledgr")
      cache <<- setdiff(
        ls(ns, all.names = TRUE),
        ls(getNamespaceInfo(ns, "exports"), all.names = TRUE)
      )
    }
    cache
  }
})

# Static reads of private context internals. Strategy preflight is a
# best-effort static check, not a sandbox (Cut 16 decision 30); it refuses:
# - a `$`, `@`, `[[` or `[` extraction whose literal name is a private context
#   field, on any object (a context is easily aliased);
# - a future-bearing carrier named anywhere: as a string, or as a symbol,
#   including inside `quote()`, `bquote()` or `substitute()`;
# - a symbol naming a non-exported ledgr object anywhere, and a qualified
#   `ledgr:::name` reference to one;
# - an environment-reaching function in call position: called, qualified,
#   passed as a value, extracted as a member and called
#   (`baseenv()$environment(...)`), or named in a string or member given to a
#   functional (`lapply(x, "environment")`, `match.fun("environment")`);
# - `substitute()` or `bquote()` given an environment or list to evaluate in.
# An ordinary name that equals an environment-reaching function's
# (`params$environment`, a column `d[["environment"]]`, the label
# "environment") is data and keeps its tier, as does a dot-prefixed name that
# is not a private context field (`fit$.fitted`, `d[[".pred"]]`).
ledgr_strategy_private_context_access <- function(expr,
                                                  symbols,
                                                  qualified,
                                                  string_constants) {
  out <- character()
  env_fns <- ledgr_strategy_environment_functions()
  reaching <- c(env_fns$base, env_fns$rlang)
  private <- ledgr_pulse_context_private_fields()
  carriers <- ledgr_pulse_context_future_carriers()
  functionals <- ledgr_strategy_functionals()
  literal_name <- function(x) {
    if (is.symbol(x)) return(as.character(x))
    if (is.character(x) && length(x) == 1L && !is.na(x)) return(x)
    NA_character_
  }
  extraction_name <- function(node) {
    if (!is.call(node) || length(node) < 3L) return(NA_character_)
    head <- ledgr_strategy_call_head_name(node)
    if (head %in% c("$", "@")) return(literal_name(node[[3L]]))
    if (head %in% c("[[", "[") && is.character(node[[3L]])) return(literal_name(node[[3L]]))
    NA_character_
  }
  visit <- function(node) {
    if (is.call(node)) {
      head <- ledgr_strategy_call_head_name(node)
      if (length(node) >= 3L && head %in% c("$", "@", "$<-", "@<-")) {
        name <- literal_name(node[[3L]])
        if (!is.na(name) && name %in% private) out <<- c(out, paste0(sub("<-$", "", head), name))
      } else if (length(node) >= 3L && head %in% c("[[", "[", "[[<-", "[<-")) {
        for (i in seq.int(3L, length(node))) {
          if (identical(node[[i]], quote(expr = )) || !is.character(node[[i]])) next
          name <- literal_name(node[[i]])
          if (!is.na(name) && name %in% private) {
            open <- sub("<-$", "", head)
            out <<- c(out, sprintf("%s\"%s\"%s", open, name, if (identical(open, "[[")) "]]" else "]"))
          }
        }
      }
      # A member extracted and called: x$environment(...).
      member <- extraction_name(node[[1L]])
      if (!is.na(member) && member %in% reaching) {
        operator <- ledgr_strategy_call_head_name(node[[1L]])
        out <<- c(out, if (operator %in% c("$", "@")) {
          sprintf("%s%s()", operator, member)
        } else {
          sprintf("%s\"%s\"%s()", operator, member, if (identical(operator, "[[")) "]]" else "]")
        })
      }
      # An environment-reaching name in a functional's function slot.
      functional <- sub("^(base|utils|methods)::", "", head)
      if (functional %in% names(functionals) && length(node) >= 2L) {
        arg <- ledgr_strategy_functional_target(node, functional, functionals[[functional]])
        if (!is.null(arg)) {
          name <- if (is.character(arg)) literal_name(arg) else extraction_name(arg)
          if (!is.na(name) && name %in% reaching) {
            out <<- c(out, sprintf("%s(\"%s\")", functional, name))
          }
        }
      }
      # A replacement function written with a package prefix:
      # `base::body(f) <- value` assigns through `body<-`.
      if (head %in% c("<-", "=") && length(node) >= 3L && is.call(node[[2L]])) {
        target <- ledgr_strategy_call_head_name(node[[2L]])
        if (!is.na(target) && grepl(":::?", target)) {
          setter <- paste0(sub("^.*:::?", "", target), "<-")
          if (setter %in% reaching) out <<- c(out, sprintf("%s<-()", target))
        }
      }
      # substitute() or bquote() evaluating in a supplied environment or list.
      if (head %in% c("substitute", "base::substitute") && length(node) >= 3L) {
        out <<- c(out, "substitute(<expr>, <env>)")
      }
      if (head %in% c("bquote", "base::bquote")) {
        call <- node
        call[[1L]] <- as.name("bquote")
        matched <- tryCatch(match.call(base::bquote, call), error = function(e) NULL)
        if (!is.null(matched) && !is.null(matched$where)) {
          out <<- c(out, "bquote(<expr>, where = <env>)")
        }
      }
    }
    if (is.recursive(node)) {
      for (i in seq_along(node)) {
        if (!identical(node[[i]], quote(expr = ))) visit(node[[i]])
      }
    }
    invisible(NULL)
  }
  visit(expr)
  # Free symbols in call position, attached rlang included (`fn_env()` with
  # rlang attached is the same access as `rlang::fn_env()`).
  out <- c(out, sprintf("%s()", intersect(symbols, reaching)))
  # Every symbol of the body, including those inside quote(), bquote() and
  # substitute(): carriers are refused there, and so are non-exported ledgr
  # objects, except the member name after `$` or `@` and names the body binds
  # itself (a local `config_hash`, `res$config_hash`).
  all_symbols <- all.names(expr, functions = TRUE, unique = TRUE)
  out <- c(out, intersect(all_symbols, carriers))
  named <- ledgr_strategy_named_symbols(expr)
  internal_hits <- setdiff(
    intersect(named$used, ledgr_strategy_ledgr_internal_names()),
    named$bound
  )
  out <- c(out, sprintf("%s (not exported)", internal_hits))
  if (length(qualified$name)) {
    hit <- (qualified$package %in% c("base", "utils", "methods") & qualified$name %in% env_fns$base) |
      (qualified$package == "rlang" & qualified$name %in% env_fns$rlang)
    out <- c(out, sprintf("%s%s%s()", qualified$package[hit], qualified$operator[hit], qualified$name[hit]))
    own <- qualified$package == "ledgr"
    internal <- own & !vapply(
      qualified$name,
      function(name) ledgr_strategy_package_exports("ledgr", name),
      logical(1)
    )
    out <- c(out, sprintf("%s%s%s (not exported)", qualified$package[internal], qualified$operator[internal], qualified$name[internal]))
  }
  out <- c(out, sprintf("\"%s\"", intersect(string_constants, carriers)))
  sort(unique(out), method = "radix")
}

# Symbols a body uses (every symbol except the member name after `$` or `@`)
# and binds itself (assignment targets, `for` variables, formals of inner
# functions).
ledgr_strategy_named_symbols <- function(expr) {
  used <- character()
  bound <- character()
  visit <- function(node) {
    if (is.symbol(node)) {
      used <<- c(used, as.character(node))
      return(invisible(NULL))
    }
    if (!is.call(node)) return(invisible(NULL))
    head <- ledgr_strategy_call_head_name(node)
    if (head %in% c("<-", "=", "<<-") && length(node) >= 3L && is.symbol(node[[2L]])) {
      bound <<- c(bound, as.character(node[[2L]]))
    }
    if (identical(head, "for") && length(node) >= 2L && is.symbol(node[[2L]])) {
      bound <<- c(bound, as.character(node[[2L]]))
    }
    if (identical(head, "function") && length(node) >= 2L && !is.null(node[[2L]])) {
      bound <<- c(bound, names(node[[2L]]))
    }
    for (i in seq_along(node)) {
      if (identical(node[[i]], quote(expr = ))) next
      if (i == 3L && head %in% c("$", "@", "$<-", "@<-")) next
      if (i == 2L && identical(head, "function")) next
      visit(node[[i]])
    }
    invisible(NULL)
  }
  visit(expr)
  list(used = unique(used), bound = unique(bound))
}

ledgr_strategy_rng_mutation_functions <- function() {
  c("set.seed", "RNGkind")
}

ledgr_strategy_ambient_rng_functions <- function() {
  c("runif", "rnorm", "sample")
}

ledgr_strategy_priority_packages <- local({
  cache <- NULL
  function() {
    if (!is.null(cache)) {
      return(cache)
    }
    # The priority set is session-local. Package installs during the same R
    # session are picked up after restart, which is enough for preflight policy.
    # installed.packages() loads tools even when we only need Priority.
    # Read the installed metadata once without loading any package.
    dirs <- unlist(lapply(.libPaths(), list.dirs, recursive = FALSE), use.names = FALSE)
    paths <- file.path(dirs, "Meta", "package.rds")
    priority <- vapply(paths[file.exists(paths)], function(path) {
      fields <- tryCatch(readRDS(path)$DESCRIPTION, error = function(e) NULL)
      if (isTRUE(fields["Priority"] %in% c("base", "recommended"))) {
        return(unname(fields["Package"]))
      }
      NA_character_
    }, character(1), USE.NAMES = FALSE)
    cache <<- priority[!is.na(priority)]
    cache
  }
})

ledgr_strategy_package_is_tier1 <- function(package) {
  is.character(package) &&
    length(package) == 1L &&
    !is.na(package) &&
    (identical(package, "ledgr") || package %in% ledgr_strategy_priority_packages())
}

# Whether `package` exports `symbol`, looked up in the namespace's export table
# rather than by building the list of every export.
ledgr_strategy_package_exports <- function(package, symbol) {
  if (identical(package, "base")) {
    return(exists(symbol, envir = baseenv(), inherits = FALSE))
  }
  exists(symbol, envir = getNamespaceInfo(package, "exports"), inherits = FALSE)
}

ledgr_strategy_is_attr_ctx_call <- function(node) {
  is.call(node) &&
    length(node) >= 2L &&
    ledgr_strategy_call_head_name(node) %in% c("attr", "base::attr") &&
    identical(as.character(node[[2L]]), "ctx")
}

ledgr_strategy_call_head_name <- function(node) {
  if (!is.call(node) || length(node) < 1L) {
    return(NA_character_)
  }
  head <- node[[1L]]
  if (is.symbol(head)) {
    return(as.character(head))
  }
  if (is.call(head) && length(head) >= 3L) {
    op <- as.character(head[[1L]])
    if (length(op) == 1L && op %in% c("::", ":::")) {
      package <- as.character(head[[2L]])
      name <- as.character(head[[3L]])
      if (length(package) == 1L && length(name) == 1L && nzchar(package) && nzchar(name)) {
        return(sprintf("%s::%s", package, name))
      }
    }
  }
  NA_character_
}

ledgr_abort_strategy_preflight <- function(preflight) {
  unresolved <- preflight$unresolved_symbols
  detail <- if (length(unresolved) > 0L) {
    sprintf(" Unresolved symbol(s): %s.", paste(unresolved, collapse = ", "))
  } else {
    ""
  }
  reason <- if (is.character(preflight$reason) && length(preflight$reason) == 1L && !is.na(preflight$reason) && nzchar(preflight$reason)) {
    sprintf(" Reason: %s", preflight$reason)
  } else {
    ""
  }
  rlang::abort(
    paste0(
      "Strategy preflight classified this strategy as tier_3, so ledgr will not execute it.",
      detail,
      reason,
      " Move external values into `params`, qualify package calls with `pkg::fn()`, or use ledgr's exported helpers.",
      " There is no force override on `ledgr_run()` or `ledgr_sweep()`."
    ),
    class = c("ledgr_strategy_tier3", "ledgr_strategy_preflight_error")
  )
}

ledgr_strategy_preflight_ambient_rng_symbols <- function(preflight) {
  symbols <- preflight$ambient_rng_symbols
  if (is.null(symbols)) {
    return(character())
  }
  sort(unique(as.character(symbols)), method = "radix")
}

ledgr_strategy_preflight_uses_ambient_rng <- function(preflight) {
  length(ledgr_strategy_preflight_ambient_rng_symbols(preflight)) > 0L
}

ledgr_abort_strategy_ambient_rng_for_parallel <- function(preflight) {
  symbols <- ledgr_strategy_preflight_ambient_rng_symbols(preflight)
  if (length(symbols) == 0L) {
    return(invisible(FALSE))
  }
  rlang::abort(
    paste0(
      "Refusing to run a parallel sweep for a strategy that reads ambient RNG state: ",
      paste(symbols, collapse = ", "),
      ". Parallel equivalence is guaranteed only for strategies deterministic in `(ctx, params)`. ",
      "Use `ctx$pulse_seed` to derive pulse-specific stochastic inputs without reading `.Random.seed`."
    ),
    class = c(
      "ledgr_strategy_ambient_rng_parallel",
      "ledgr_strategy_ambient_rng_not_supported",
      "ledgr_strategy_preflight_error"
    )
  )
}
