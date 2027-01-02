# Static admission before fingerprinting. Values need definite bindings.
# Calls can skip non-functions, including arguments supplied by dispatch.
ledgr_strategy_scope <- function(definition, declared = NULL, composed = NULL) {
  calls <- fallbacks <- values <- ambiguous <- dynamic <- strings <- character()
  packages <- exports <- operators <- model <- ambient <- character()
  qualified_functions <- list()
  defaults <- list()
  functionals <- ledgr_strategy_functionals()
  mutations <- character()
  supers <- FALSE
  direct <- c(".GlobalEnv", ".Options", "globalenv", "pos.to.env", "getOption", "options")

  # Record the frames of a call, not its arguments. A nested function
  # can run after a later assignment has changed its outer binding.
  use <- function(name, frame, call = FALSE, slot = FALSE) {
    if (name %in% direct) ambient <<- c(ambient, name)
    if (call) {
      if (slot) frame$slots <- c(frame$slots, name)
      if (name %in% frame$functions) frame$local_calls <- c(frame$local_calls, name)
      else frame$calls <- c(frame$calls, name)
      return(invisible(NULL))
    }
    while (!is.null(frame)) {
      if (name %in% frame$locals) return(invisible(NULL))
      if (name %in% frame$uncertain) ambiguous <<- c(ambiguous, name)
      frame$prior <- c(frame$prior, name)
      frame <- frame$parent
    }
    values <<- c(values, name)
    invisible(NULL)
  }

  scope <- function(expr, parent) {
    f <- new.env(parent = emptyenv())
    f$parent <- parent
    f$expr <- expr
    f$locals <- names(expr[[2L]])
    # S10 installs all definitions before entering the root. A helper may
    # refer to a later one by value, even in a default.
    if (is.null(parent) && length(composed)) {
      f$locals <- c(f$locals, composed)
      f$functions <- composed
    }
    for (i in seq_along(expr[[2L]])) {
      if (!identical(expr[[2L]][[i]], quote(expr = ))) {
        default <- expr[[2L]][[i]]
        defaults[[length(defaults) + 1L]] <<- default
        visit(default, f)
      }
    }
    visit(expr[[3L]], f, TRUE)
    if (length(f$slots)) {
      dynamic <<- c(dynamic, intersect(f$slots, f$dynamic_slots))
      for (name in intersect(f$slots, names(f$qualified_slots))) {
        qualified_functions <<- c(qualified_functions, f$qualified_slots[[name]])
      }
      if (!is.null(parent)) parent$slots <- c(parent$slots, setdiff(f$slots, f$locals))
    }
    # A prior local function is certain only if never invalidated. Keep
    # free calls distinct from calls with a possible in-definition binding.
    outside <- unique(c(f$calls, intersect(f$local_calls, f$nonfunctions)))
    maybe <- outside[outside %in% c(f$locals, f$uncertain)]
    free <- outside[!outside %in% maybe]
    if (is.null(parent)) {
      calls <<- c(calls, free)
      fallbacks <<- c(fallbacks, maybe, f$fallbacks)
    } else {
      for (name in free) use(name, parent, TRUE)
      for (name in unique(c(maybe, f$fallbacks))) {
        if (name %in% parent$functions) parent$local_calls <- c(parent$local_calls, name)
        else parent$fallbacks <- c(parent$fallbacks, name)
      }
    }
    invisible(NULL)
  }

  write <- function(name, f, certain, callable = FALSE, nonfunction = FALSE) {
    if (name %in% f$prior) ambiguous <<- c(ambiguous, name)
    if (!callable) {
      f$nonfunctions <- c(f$nonfunctions, name)
      if (nonfunction) f$dynamic_slots <- c(f$dynamic_slots, name)
      if (name %in% f$functions) f$functions <- setdiff(f$functions, name)
    } else {
      if (certain) f$functions <- c(f$functions, name)
    }
    if (certain) f$locals <- c(f$locals, name)
    else if (!name %in% f$locals) f$uncertain <- c(f$uncertain, name)
  }

  # A branch has its own definite assignments only until the join.
  # The R frame itself is shared, so record all possible writes there.
  branch <- function(x, f, formula) {
    before <- f$locals
    known <- f$functions
    visit(x, f, TRUE, formula)
    introduced <- setdiff(f$locals, before)
    f$uncertain <- c(f$uncertain, introduced)
    f$locals <- before
    f$functions <- known
    introduced
  }

  # Literal operands still participate in the all-text safety scan. Only
  # bquote interpolations re-enter ordinary lexical analysis.
  literal <- function(x, f, interpolate) {
    if (is.symbol(x)) {
      name <- as.character(x)
      if (name %in% c(".GlobalEnv", ".Options")) ambient <<- c(ambient, name)
    } else {
      if (is.character(x)) strings <<- c(strings, x)
      else if (is.call(x) || is.pairlist(x)) {
        if (is.call(x) && identical(x[[1L]], quote(`::`)) && length(x) == 3L &&
            is.character(x[[3L]]) && x[[3L]] %in% c(".GlobalEnv", ".Options")) {
          ambient <<- c(ambient, x[[3L]])
        }
        eval_args <- interpolate && is.call(x) && is.symbol(x[[1L]]) &&
          as.character(x[[1L]]) %in% c(".", "..")
        for (i in seq_along(x)) {
          if (identical(x[[i]], quote(expr = ))) next
          if (eval_args && i > 1L) visit(x[[i]], f)
          else literal(x[[i]], f, interpolate)
        }
      }
    }
    invisible(NULL)
  }

  # A default or nested closure may be forced after a later assignment.
  # Collect potential shadowing once per lexical frame, including writes
  # in defaults. Nested functions have their own frames.
  potential_bindings <- function(expr, parent) {
    found <- names(expr[[2L]])
    pending <- list()
    shadowed <- function(name) name %in% found || is_local(name, parent)
    scan <- function(x, interpolation = FALSE) {
      if (is.call(x)) {
        op <- x[[1L]]
        if (interpolation) {
          # bquote traverses even a literal function's text in the
          # caller's frame. Only .() and ..() evaluate their contents.
          if (is.symbol(op) && as.character(op) %in% c(".", "..")) interpolation <- FALSE
        } else {
          if (identical(op, quote(`function`))) return(invisible(NULL))
          key <- NULL
          if (identical(op, quote(quote)) || identical(op, quote(bquote))) key <- as.character(op)
          else if (is.call(op) && identical(op[[1L]], quote(`::`)) &&
                   ledgr_strategy_call_head_name(x) %in% c("base::quote", "base::bquote")) key <- "::"
          if (!is.null(key) && !shadowed(key)) {
            pending[[key]] <<- c(pending[[key]], list(x))
            if (key == "quote" || (key == "::" && as.character(op[[3L]]) == "quote")) return(invisible(NULL))
            matched <- tryCatch(match.call(base::bquote, x), error = function(e) NULL)
            scan(matched$expr, TRUE)
            scan(matched$splice)
            return(invisible(NULL))
          }
          if (is.symbol(op) && as.character(op) %in% c("<-", "=", "for") && length(x) >= 2L) {
            target <- x[[2L]]
            # A replacement like names(quote) <- value writes quote.
            while (is.call(target) && length(target) >= 2L) target <- target[[2L]]
            if (is.symbol(target)) found <<- c(found, as.character(target))
          }
        }
      } else {
        if (!is.pairlist(x)) return(invisible(NULL))
      }
      for (i in seq_along(x)) {
        if (!identical(x[[i]], quote(expr = ))) scan(x[[i]], interpolation)
      }
    }
    scan(expr[[2L]])
    scan(expr[[3L]])
    # A shadowed quote can itself install bquote (or vice versa).
    # Only open deferred operands when their head can be non-base.
    # Once shadowed, nested calls with that head are scanned directly.
    repeat {
      opened <- FALSE
      for (name in names(pending)) {
        if (!shadowed(name)) next
        batch <- pending[[name]]
        pending[[name]] <- NULL
        for (node in batch) for (i in seq_along(node)[-1L]) {
          if (!identical(node[[i]], quote(expr = ))) scan(node[[i]])
        }
        opened <- TRUE
      }
      if (!opened) break
    }
    unique(c(found, character()))
  }
  is_local <- function(name, f) {
    if (length(declared) && name %in% declared) return(TRUE)
    while (!is.null(f)) {
      if (is.null(f$potential)) f$potential <- potential_bindings(f$expr, f$parent)
      if (name %in% f$potential) return(TRUE)
      f <- f$parent
    }
    FALSE
  }

  visit <- function(x, f, certain = FALSE, formula = FALSE) {
    if (is.symbol(x)) {
      name <- as.character(x)
      if (!formula || name %in% c(".GlobalEnv", ".Options")) return(use(name, f))
      model <<- c(model, name)
      return(invisible(NULL))
    }
    if (!is.call(x)) {
      if (is.character(x)) strings <<- c(strings, x)
      return(invisible(NULL))
    }
    op <- x[[1L]]
    n <- length(x)
    if (is.symbol(op)) {
      head <- as.character(op)
      use(head, f, TRUE)
      # A backticked name containing :: is still one ordinary symbol.
      if (startsWith(head, "base::")) head <- ""
    } else {
      head <- ledgr_strategy_call_head_name(x)
      if (is.na(head) || !identical(op[[1L]], quote(`::`)) || is_local("::", f)) head <- ""
      visit(op, f)
    }
    if (head %in% c("::", ":::") && is_local(head, f)) head <- ""
    if (head == "function") {
      scope(x, f)
      return(invisible(NULL))
    }
    if (head %in% c("::", ":::") && n == 3L) {
      pkg <- as.character(x[[2L]])
      symbol <- as.character(x[[3L]])
      if (length(pkg) != 1L || length(symbol) != 1L) {
        dynamic <<- c(dynamic, head)
      } else {
        packages <<- c(packages, pkg)
        exports <<- c(exports, symbol)
        if (pkg == "base" && symbol %in% direct) ambient <<- c(ambient, symbol)
        operators <<- c(operators, head)
      }
      return(invisible(NULL))
    }
    quotation <- head %in% c("quote", "bquote", "base::quote", "base::bquote")
    if (quotation && (startsWith(head, "base::") || !is_local(head, f))) {
      # Resolution must still verify the unqualified head against base.
      quasi <- head %in% c("bquote", "base::bquote")
      if (quasi) {
        matched <- tryCatch(match.call(base::bquote, x), error = function(e) NULL)
        if (is.null(matched) || "where" %in% names(matched)) dynamic <<- c(dynamic, head)
        if ("expr" %in% names(matched)) literal(matched$expr, f, TRUE)
        if ("splice" %in% names(matched)) visit(matched$splice, f)
      } else {
        if (n == 2L) literal(x[[2L]], f, FALSE)
        else dynamic <<- c(dynamic, head)
      }
      return(invisible(NULL))
    }
    if (quotation) formula <- FALSE
    if (head %in% c("~", "base::~")) {
      formula <- head == "base::~" || !is_local("~", f)
      # Formula construction does not execute assignments in the model.
      certain <- FALSE
    }
    # A locally defined control operator can ignore any of its promises.
    # Keep analysing its arguments, without assuming base control flow.
    if (head %in% c("if", "while", "for", "repeat", "{", "<-", "=") && is_local(head, f)) {
      head <- ""
    }
    # A promise need not be forced. Its block is sequential if entered,
    # but a write cannot establish a definite binding outside that block.
    if (!certain && head %in% c("{", "if", "while", "for", "repeat")) {
      branch(x, f, formula)
      return(invisible(NULL))
    }
    if (head == "{" && n > 1L) {
      for (i in 2:n) visit(x[[i]], f, certain, formula)
      return(invisible(NULL))
    }
    if (head %in% c("<-", "=", "<<-") && n == 3L) {
      lhs <- x[[2L]]
      rhs <- x[[3L]]
      visit(rhs, f, certain, formula)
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
        qualified <- is.call(rhs) && identical(rhs[[1L]], quote(`::`)) && length(rhs) == 3L
        if (qualified) f$qualified_slots[[as.character(lhs)]] <- c(f$qualified_slots[[as.character(lhs)]], list(rhs))
        write(as.character(lhs), f, certain, is.call(rhs) && identical(rhs[[1L]], quote(`function`)),
              is.atomic(rhs) || is.null(rhs))
      } else {
        if (head != "<<-") dynamic <<- c(dynamic, head)
      }
      return(invisible(NULL))
    }
    if (head == "if" && n >= 3L) {
      visit(x[[2L]], f, TRUE, formula)
      yes <- branch(x[[3L]], f, formula)
      if (n == 4L) {
        no <- branch(x[[4L]], f, formula)
        # Both arms assign a value. This proves no callable binding.
        if (certain) f$locals <- c(f$locals, intersect(yes, no))
      }
      return(invisible(NULL))
    }
    if (head == "for" && n == 4L) {
      visit(x[[3L]], f, TRUE, formula)
      name <- as.character(x[[2L]])
      locals <- f$locals
      write(name, f, TRUE)
      branch(x[[4L]], f, formula)
      f$locals <- locals
      if (!name %in% locals) f$uncertain <- c(f$uncertain, name)
      return(invisible(NULL))
    }
    if (head %in% c("while", "repeat")) {
      if (head == "while") visit(x[[2L]], f, TRUE, formula)
      branch(x[[n]], f, formula)
      return(invisible(NULL))
    }
    if (head %in% c("attr<-", "base::attr<-") && n >= 2L && identical(x[[2L]], quote(ctx))) {
      mutations <<- c(mutations, "attr(ctx, ...) <- ...")
    }
    functional <- if (is.symbol(op)) head else sub("^base::", "", head)
    if (functional %in% names(functionals) && n >= 2L) {
      arg <- ledgr_strategy_functional_target(x, functional, functionals[[functional]])
      if (is.symbol(arg)) use(as.character(arg), f, TRUE, slot = TRUE)
      else if (is.call(arg) && identical(arg[[1L]], quote(`::`)) && length(arg) == 3L) {
        qualified_functions[[length(qualified_functions) + 1L]] <<- arg
      } else if (is.character(arg)) {
        dynamic <<- c(dynamic, functional)
      }
    }
    # Base builtins evaluate their arguments. A closure need not, except
    # for the known strict .Internal wrapper inherits(). Do not consult a
    # user's bindings here. Resolution still checks each unqualified head.
    strict <- first <- FALSE
    if (certain && !formula && nzchar(head)) {
      qualified <- startsWith(head, "base::")
      key <- if (qualified) substring(head, 7L) else head
      if ((qualified || !is_local(key, f)) && exists(key, baseenv(), inherits = FALSE) &&
          !bindingIsActive(key, baseenv())) {
        strict <- key == "inherits" || typeof(get(key, baseenv(), inherits = FALSE)) == "builtin"
        first <- key %in% c("&&", "||")
      }
    }
    if (n > 1L) for (i in 2:n) {
      if (identical(x[[i]], quote(expr = ))) next
      if (i == 3L && head %in% c("$", "@", "$<-", "@<-")) {
        if (is.symbol(x[[i]]) && as.character(x[[i]]) %in% c(".GlobalEnv", ".Options")) {
          ambient <<- c(ambient, as.character(x[[i]]))
        }
        next
      }
      visit(x[[i]], f, strict || (first && i == 2L), formula)
    }
    invisible(NULL)
  }

  scope(definition, NULL)
  # A separate ordinary use still needs a provider. Conversely, an
  # ordinary use must not hide a one-sided fallback (e.g. detached stats).
  optional <- setdiff(fallbacks, c(calls, values))
  list(calls = unique(c(calls, fallbacks)), values = unique(values), ambiguous = unique(ambiguous),
       fallbacks = unique(fallbacks), optional = optional, model = unique(model),
       ambient = unique(ambient), defaults = defaults,
       dynamic = unique(dynamic), strings = unique(strings),
       mutations = mutations, supers = supers, qualified_functions = qualified_functions,
       qualified = list(package = packages, name = exports, operator = operators))
}
