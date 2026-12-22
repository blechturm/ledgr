# Static admission, before fingerprinting. A scope records bindings known at
# the current statement. Function arguments are promises: seeing a formal
# does not by itself prove that R will stop there in function position.
ledgr_strategy_scope <- function(definition) {
  calls <- values <- ambiguous <- dynamic <- strings <- character()
  packages <- exports <- operators <- character()
  obligations <- list()
  qualified_functions <- list()
  functionals <- ledgr_strategy_functionals()
  mutations <- character()
  supers <- FALSE

  # A local callable can be used as a value, but if the implementation
  # calls a formal we must also know every invocation of that callable.
  use <- function(name, frame, call = FALSE, site = NULL) {
    while (!is.null(frame)) {
      if (name %in% frame$locals) {
        child <- frame$functions[[name]]
        if (!is.null(child)) {
          if (is.null(site)) child$escaped <- TRUE
          else child$sites <- c(child$sites, list(site))
        } else if (call) {
          if (name %in% frame$args && !name %in% frame$written) {
            if (!name %in% frame$required) {
              frame$required <- c(frame$required, name)
              obligations[[length(obligations) + 1L]] <<- list(frame = frame, name = name)
            }
          } else ambiguous <<- c(ambiguous, name)
        }
        return(invisible(NULL))
      }
      if (name %in% frame$uncertain) ambiguous <<- c(ambiguous, name)
      frame$prior <- c(frame$prior, name)
      frame <- frame$parent
    }
    if (call) calls <<- c(calls, name) else values <<- c(values, name)
    invisible(NULL)
  }

  # Only expressions that actually denote functions can discharge an
  # argument obligation. Bare symbols are checked again at binding time.
  prove <- function(arg, frame) {
    if (is.symbol(arg)) {
      use(as.character(arg), frame, TRUE)
      return(TRUE)
    }
    if (!is.call(arg)) return(FALSE)
    if (identical(arg[[1L]], quote(`function`))) return(TRUE)
    if (!identical(arg[[1L]], quote(`::`)) || length(arg) != 3L) return(FALSE)
    qualified_functions[[length(qualified_functions) + 1L]] <<- arg
    TRUE
  }

  scope <- function(expr, parent, assigned = FALSE, site = NULL) {
    f <- new.env(parent = emptyenv())
    f$parent <- parent
    f$args <- f$locals <- names(expr[[2L]])
    f$functions <- list()
    f$escaped <- !assigned && is.null(site)
    f$sites <- if (is.null(site)) list() else list(site)
    f$expr <- expr
    f$prior <- character()
    for (i in seq_along(expr[[2L]])) {
      if (!identical(expr[[2L]][[i]], quote(expr = ))) visit(expr[[2L]][[i]], f)
    }
    visit(expr[[3L]], f, TRUE)
    f
  }

  write <- function(name, f, certain, child = NULL) {
    if (name %in% f$prior || name %in% f$required) ambiguous <<- c(ambiguous, name)
    if (!is.null(f$functions[[name]])) {
      if (!certain || is.null(child)) ambiguous <<- c(ambiguous, name)
      f$functions[[name]] <- NULL
    }
    if (certain) {
      f$locals <- c(f$locals, name)
      if (!is.null(child)) f$functions[[name]] <- child
    } else if (!name %in% f$locals) f$uncertain <- c(f$uncertain, name)
    f$written <- c(f$written, name)
  }

  # A branch has its own definite assignments only until the join.
  # The R frame itself is shared, so record all possible writes there.
  branch <- function(x, f) {
    before <- f$locals
    known <- f$functions
    visit(x, f, TRUE)
    introduced <- setdiff(f$locals, before)
    f$uncertain <- c(f$uncertain, introduced)
    f$locals <- before
    f$functions <- known
    introduced
  }

  visit <- function(x, f, certain = FALSE) {
    if (is.symbol(x)) return(use(as.character(x), f))
    if (!is.call(x)) {
      if (is.character(x)) strings <<- c(strings, x)
      return(invisible(NULL))
    }
    op <- x[[1L]]
    n <- length(x)
    if (is.symbol(op)) {
      head <- as.character(op)
      use(head, f, TRUE, list(node = x, frame = f))
    } else {
      head <- ledgr_strategy_call_head_name(x)
      if (is.na(head)) head <- ""
      if (is.call(op) && identical(op[[1L]], quote(`(`)) &&
          is.call(op[[2L]]) && identical(op[[2L]][[1L]],quote(`function`))) {
        use("(", f, TRUE)
        use("function", f, TRUE)
        scope(op[[2L]], f, site = list(node = x, frame = f))
      } else visit(op, f)
    }
    if (head == "function") {
      scope(x, f)
      return(invisible(NULL))
    }
    if (head %in% c("::", ":::") && n == 3L) {
      pkg <- as.character(x[[2L]])
      symbol <- as.character(x[[3L]])
      if (length(pkg) != 1L || length(symbol) != 1L) dynamic <<- c(dynamic, head)
      else {
        packages <<- c(packages, pkg)
        exports <<- c(exports, symbol)
        operators <<- c(operators, head)
      }
      return(invisible(NULL))
    }
    if (head == "{" && n > 1L) {
      for (i in 2:n) visit(x[[i]], f, certain)
      return(invisible(NULL))
    }
    if (head %in% c("<-", "=", "<<-") && n == 3L) {
      lhs <- x[[2L]]
      rhs <- x[[3L]]
      child <- NULL
      if (is.call(rhs) && identical(rhs[[1L]], quote(`function`)) && is.symbol(lhs)) {
        use("function", f, TRUE)
        child <- scope(rhs, f, assigned = TRUE)
      } else visit(rhs, f)
      if (head == "<<-") supers <<- TRUE
      if (is.call(lhs)) {
        # Replacement reads the object and invokes the setter, not just
        # the getter. A subassignment can invalidate a callable formal.
        visit(lhs, f)
        while (is.call(lhs) && length(lhs) >= 2L) {
          target <- ledgr_strategy_call_head_name(lhs)
          if (ledgr_strategy_is_attr_ctx_call(lhs)) mutations <<- c(mutations, "attr(ctx, ...) <- ...")
          if (!is.na(target) && !grepl("::", target, fixed = TRUE)) {
            use(paste0(target, "<-"), f, TRUE)
          }
          lhs <- lhs[[2L]]
        }
        if (is.symbol(lhs) && as.character(lhs) %in% f$locals) write(as.character(lhs), f, FALSE)
      } else if (is.symbol(lhs) && head != "<<-") {
        write(as.character(lhs), f, certain, child)
      } else if (head != "<<-") dynamic <<- c(dynamic, head)
      return(invisible(NULL))
    }
    if (head == "if" && n >= 3L) {
      visit(x[[2L]], f)
      yes <- branch(x[[3L]], f)
      if (n == 4L) {
        no <- branch(x[[4L]], f)
        # Both arms assign a value. This proves no callable binding.
        if (certain) f$locals <- c(f$locals, intersect(yes, no))
      }
      return(invisible(NULL))
    }
    if (head == "for" && n == 4L) {
      visit(x[[3L]], f)
      name <- as.character(x[[2L]])
      locals <- f$locals
      write(name, f, TRUE)
      branch(x[[4L]], f)
      f$locals <- locals
      if (!name %in% locals) f$uncertain <- c(f$uncertain, name)
      return(invisible(NULL))
    }
    if (head %in% c("while", "repeat")) {
      if (head == "while") visit(x[[2L]], f)
      branch(x[[n]], f)
      return(invisible(NULL))
    }
    if (head %in% c("attr<-", "base::attr<-") && n >= 2L && identical(x[[2L]], quote(ctx))) {
      mutations <<- c(mutations, "attr(ctx, ...) <- ...")
    }
    functional <- if (is.symbol(op)) head else sub("^base::", "", head)
    if (functional %in% names(functionals) && n >= 2L) {
      arg <- ledgr_strategy_functional_target(x, functional, functionals[[functional]])
      if (!prove(arg, f)) dynamic <<- c(dynamic, functional)
    }
    if (n > 1L) for (i in 2:n) {
      if (identical(x[[i]], quote(expr = ))) next
      if (i == 3L && head %in% c("$", "@", "$<-", "@<-")) next
      visit(x[[i]], f)
    }
    invisible(NULL)
  }

  scope(definition, NULL)
  # A call site's binding evidence must dominate every call, including
  # omitted arguments. Reject indirection when we cannot enumerate calls.
  # Passing a formal through another function adds a new obligation.
  # Each (frame, formal) is enqueued once, regardless of declaration order.
  index <- 0L
  while (index < length(obligations)) {
    index <- index + 1L
    f <- obligations[[index]]$frame
    name <- obligations[[index]]$name
    if (f$escaped || !length(f$sites) || name %in% f$written) {
      ambiguous <- c(ambiguous, name)
      next
    }
    template <- eval(f$expr, baseenv())
    for (site in f$sites) {
      matched <- tryCatch(match.call(template, site$node), error = function(e) NULL)
      ok <- if (is.null(matched)) FALSE else if (name %in% names(matched)) {
        prove(matched[[name]], site$frame)
      } else {
        !identical(f$expr[[2L]][[name]], quote(expr = )) && prove(f$expr[[2L]][[name]], f)
      }
      if (!ok) ambiguous <- c(ambiguous, name)
    }
  }
  list(calls = unique(calls), values = unique(values), ambiguous = unique(ambiguous),
       dynamic = unique(dynamic), strings = unique(strings),
       mutations = mutations, supers = supers, qualified_functions = qualified_functions,
       qualified = list(package = packages, name = exports, operator = operators))
}
