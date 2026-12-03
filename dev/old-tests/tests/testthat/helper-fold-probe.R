# The fold probe (seam seed v3, rfc_lean_core_test_seams_v0_2_3_seed_v3.md,
# Sections 4.2 to 4.4, 5 and 6; LDG-3286 inventory row R198).
#
# ledgr_test_fold_probe() builds a test-side copy of the body of
# ledgr_fold_envelope_plain with three kinds of edit, and installs it as the
# ledgr_fold_envelope seat for the calling block:
#   wrap    closure name -> list(observe, callbacks, enter, exit): the closure
#           assignment `name <- function(...)` among the body's top-level
#           statements is followed by `name <- WRAP("name", name, environment())`,
#           so callers that find the stage by name get the wrapper.
#   replace list(where, old, new, id, n): an exact statement replacement.
#   mark    list(where, after, observe, callbacks, id, n): a recorder call after
#           one exact statement.
#   result  names of fields of the seat's return value, copied per seat entry.
# `where` is a closure name (its body, including functions defined inside
# it), or "<envelope>" for the envelope's own statements outside nested
# function definitions. `old` and `after` are one statement (a language
# object) or a run of consecutive statements (a list of them), compared with
# identical() after srcrefs are dropped; each must match exactly `n` times
# (default 1) in its scope. `new` is one statement or a list. Replacements are
# applied first (a mutation comes before the observations), then marks, then
# wraps. A replace records a `reach` event each time its new code runs.
# enter(ev) runs after the enter event and may abort (a fault with a test-only
# class); exit(ev, value) returns the value the caller gets. A wrap's
# `observe` names resolve in the envelope frame, a mark's in the frame where
# its statement ran, both with inherits = FALSE; `ev$frame` and a callback's
# argument are that live frame. The seat dispatches as production does: debug
# on calls the probed plain function; debug off evaluates the probed body,
# compiled (on first use), in new.env(hash = TRUE, parent = environment()).
#
# ledgr_test_fn_probe() does the same for top-level package functions (R132:
# ledgr_lot_simple and ledgr_lot_general): each named function is replaced for
# the block by a wrapper that records one invocation per call (entry, return
# kind, error) around a copy whose body carries the replaces and marks. A
# function already probed in the same frame refuses a second probe.
#
# ledgr_test_mutate() changes a product function before any probe is built
# (a witness): the mutated copy replaces the namespace binding for the block;
# for the envelope the compiled body is kept coherent with it.
#
# ledgr_test_probe_check(rec, fired, silent, counts) fails when the seat was
# never entered, a configured site is in neither list, a fired site has no
# event, a silent site has one, or an exact count differs.
#
# The record (an environment of class ledgr_test_probe_record):
#   rec$kind      "fold" or "fn"
#   rec$sites     data.frame(site, kind = wrap/mark/replace)
#   rec$entries   seat entries (fold) or probed-function calls (fn)
#   rec$events    list of events: list(site, scope, phase = enter/exit/error/
#                 mark/reach, entry, invocation, i, observed, callbacks, and
#                 value (exit of a wrap), kind ("NULL"/"result", exit of a
#                 probed function) or error = list(class, message))
#   rec$results   per seat entry, the copied `result` fields
#   rec$cache     "miss", "hit" or "invalidated" (the cache is keyed on the
#                 full specification; an entry built from another body,
#                 formals or namespace environment is discarded and rebuilt,
#                 and a seat whose source changed after it was built refuses)
# Observations are frozen when taken: a value holding an environment, a
# function or an external pointer refuses (ledgr_test_probe_error) unless the
# observation declares an adapter (name = function(value) projection), for
# example ledgr_test_probe_env_snapshot. Callbacks get the live frame and only
# their frozen results enter the record.
#
# What it does not prove: the probe runs a transformed copy of the current
# namespace plain body, not the installed seat or its bytecode (seed 4.2).
# Nothing here belongs in R/.

ledgr_test_probe_state <- new.env(parent = emptyenv())
ledgr_test_probe_state$cache <- list()

ledgr_test_probe_abort <- function(...) {
  rlang::abort(paste0(...), class = "ledgr_test_probe_error", call = NULL)
}

# --- language helpers -------------------------------------------------------

ledgr_test_probe_missing <- function(x, k) {
  v <- x[[k]]
  missing(v)
}

# Drops srcref attributes and the srcref element of function expressions, so
# anchors parsed in a test file compare identical() to the namespace body.
ledgr_test_probe_strip <- function(x) {
  if (is.pairlist(x) && !is.null(x)) {
    for (k in seq_along(x)) {
      if (!ledgr_test_probe_missing(x, k) && !is.null(x[[k]])) x[[k]] <- ledgr_test_probe_strip(x[[k]])
    }
    return(x)
  }
  if (!is.call(x)) return(x)
  # Under covr every traced statement is `if (TRUE) { .Call(covr:::covr_count,
  # key); statement }`; the probe reads the statement itself, so its anchors
  # and closure assignments are found as in the uninstrumented body (the probed
  # copy then runs uncounted).
  if (ledgr_test_probe_is_covr_trace(x)) return(ledgr_test_probe_strip(x[[3L]][[3L]]))
  # A parsed function expression keeps a fourth element (its srcref, else
  # NULL); it stays, set to NULL, as rlang's trace code expects it.
  if (identical(x[[1L]], as.name("function")) && length(x) >= 4L) x[4L] <- list(NULL)
  attributes(x) <- NULL
  for (k in seq_along(x)) {
    # x[k] <- list(.) keeps an element that strips to NULL (an unwrapped
    # covr-traced NULL statement) instead of deleting it.
    if (!ledgr_test_probe_missing(x, k) && !is.null(x[[k]])) x[k] <- list(ledgr_test_probe_strip(x[[k]]))
  }
  # covr 4.1 braces the traced true branch of an if with an else, so
  # `if (c) a else b` and `if (c) { a } else b` read alike there. Anchors and
  # bodies both pass through here, so a one-statement braced true branch is
  # read as its statement on both sides (the same evaluation).
  if (identical(x[[1L]], as.name("if")) && length(x) == 4L && is.call(x[[3L]]) &&
      identical(x[[3L]][[1L]], as.name("{")) && length(x[[3L]]) == 2L) {
    x[3L] <- list(x[[3L]][[2L]])
  }
  x
}

ledgr_test_probe_is_covr_trace <- function(x) {
  is.call(x) && identical(x[[1L]], as.name("if")) && length(x) == 3L && isTRUE(x[[2L]]) &&
    is.call(x[[3L]]) && identical(x[[3L]][[1L]], as.name("{")) && length(x[[3L]]) == 3L &&
    is.call(x[[3L]][[2L]]) && identical(x[[3L]][[2L]][[1L]], as.name(".Call")) &&
    identical(x[[3L]][[2L]][[2L]], quote(covr:::covr_count))
}

ledgr_test_probe_block <- function(stmts) as.call(c(list(as.name("{")), stmts))

# Rewrites every statement run of `e` identical() to `old` (a list of
# statements) by edit(matched, last), a list of statements. Statement
# positions are the elements of `{` blocks and the bodies of if, for, while,
# repeat and (with into_functions) function. Returns list(expr, count).
ledgr_test_probe_edit <- function(e, old, edit, into_functions) {
  count <- 0L
  n_old <- length(old)
  same <- function(stmts, j) {
    for (t in seq_len(n_old)) if (!identical(stmts[[j + t - 1L]], old[[t]])) return(FALSE)
    TRUE
  }
  block <- function(stmts) {
    out <- list()
    n <- length(stmts)
    j <- 1L
    while (j <= n) {
      if (j + n_old - 1L <= n && same(stmts, j)) {
        count <<- count + 1L
        out <- c(out, edit(stmts[seq.int(j, j + n_old - 1L)], j + n_old - 1L == n))
        j <- j + n_old
      } else {
        out <- c(out, list(walk(stmts[[j]])))
        j <- j + 1L
      }
    }
    out
  }
  bare <- function(x) {
    if (n_old == 1L && identical(x, old[[1L]])) {
      count <<- count + 1L
      s <- edit(list(x), TRUE)
      return(if (length(s) == 1L) s[[1L]] else ledgr_test_probe_block(s))
    }
    walk(x)
  }
  walk <- function(x) {
    if (!is.call(x)) return(x)
    h <- x[[1L]]
    if (identical(h, as.name("function"))) {
      if (into_functions && !is.null(x[[3L]])) x[[3L]] <- bare(x[[3L]])
      return(x)
    }
    if (identical(h, as.name("{"))) return(ledgr_test_probe_block(block(as.list(x)[-1L])))
    at <- if (identical(h, as.name("if"))) c(3L, 4L) else if (identical(h, as.name("for"))) 4L else
      if (identical(h, as.name("while"))) 3L else if (identical(h, as.name("repeat"))) 2L else integer()
    for (k in seq_along(x)) {
      if (ledgr_test_probe_missing(x, k) || is.null(x[[k]])) next
      x[[k]] <- if (k %in% at) bare(x[[k]]) else walk(x[[k]])
    }
    x
  }
  list(expr = bare(e), count = count)
}

# The closures defined among the envelope body's top-level statements.
ledgr_test_probe_defs <- function(body) {
  vapply(as.list(body)[-1L], function(s) {
    if (is.call(s) && (identical(s[[1L]], as.name("<-")) || identical(s[[1L]], as.name("="))) &&
        is.name(s[[2L]]) && is.call(s[[3L]]) && identical(s[[3L]][[1L]], as.name("function"))) {
      as.character(s[[2L]])
    } else {
      NA_character_
    }
  }, character(1))
}

# The index in `body` of the one top-level definition of closure `name`.
ledgr_test_probe_scope_index <- function(body, name) {
  hit <- which(ledgr_test_probe_defs(body) == name)
  if (length(hit) != 1L) {
    ledgr_test_probe_abort(sprintf(
      "Probe scope `%s` is not a closure defined exactly once among the envelope body's top-level statements (%d definition(s)).",
      name, length(hit)))
  }
  hit + 1L
}

# Applies one edit in one scope and checks its multiplicity.
ledgr_test_probe_apply <- function(body, scope, old, edit, n, site, kind) {
  if (identical(kind, "fn") || identical(scope, "<envelope>")) {
    r <- ledgr_test_probe_edit(body, old, edit, into_functions = identical(kind, "fn"))
    out <- r$expr
  } else {
    j <- ledgr_test_probe_scope_index(body, scope)
    r <- ledgr_test_probe_edit(body[[j]][[3L]], old, edit, into_functions = TRUE)
    out <- body
    out[[j]][[3L]] <- r$expr
  }
  if (r$count != n) {
    ledgr_test_probe_abort(sprintf(
      "Probe site `%s`: its anchor matches %d time(s) in scope `%s`; expected exactly %d.",
      site, r$count, scope, n))
  }
  out
}

# --- frozen observations ----------------------------------------------------

# NULL when `x` is a value with no reference-bearing part, else the path of
# the first one.
ledgr_test_probe_problem <- function(x, path = "value") {
  t <- typeof(x)
  if (t %in% c("environment", "closure", "builtin", "special", "externalptr", "weakref",
               "bytecode", "promise", "S4", "...", "any", "char")) {
    return(sprintf("%s has type %s", path, t))
  }
  if (t %in% c("list", "pairlist", "expression")) {
    y <- unclass(x)   # no class methods for [[ or length
    for (k in seq_along(y)) {
      p <- ledgr_test_probe_problem(y[[k]], sprintf("%s[[%d]]", path, k))
      if (!is.null(p)) return(p)
    }
  }
  a <- attributes(x)
  for (nm in names(a)) {
    p <- ledgr_test_probe_problem(a[[nm]], sprintf("attr(%s, \"%s\")", path, nm))
    if (!is.null(p)) return(p)
  }
  NULL
}

ledgr_test_probe_freeze <- function(x, what) {
  p <- ledgr_test_probe_problem(x)
  if (!is.null(p)) {
    ledgr_test_probe_abort(sprintf(
      "Probe %s is not a frozen value (%s); declare a snapshot adapter for it.", what, p))
  }
  x
}

# An exit value is recorded when it is a frozen value, else as a marker of
# its type (live values never enter the record).
ledgr_test_probe_freeze_or_mark <- function(x) {
  p <- ledgr_test_probe_problem(x)
  if (is.null(p)) return(x)
  structure(list(type = typeof(x), class = class(x), problem = p), class = "ledgr_test_probe_unfrozen")
}

# A snapshot adapter: environments become sorted named lists of class
# ledgr_test_env_snapshot, recursively; anything else that is not a frozen
# value (a function, a pointer, an environment met twice) refuses.
ledgr_test_probe_env_snapshot <- function(x) {
  seen <- list()
  snap <- function(v) {
    if (is.environment(v)) {
      for (s in seen) if (identical(s, v)) ledgr_test_probe_abort("Snapshot meets an environment twice.")
      seen[[length(seen) + 1L]] <<- v
      nm <- sort(ls(v, all.names = TRUE), method = "radix")
      out <- lapply(stats::setNames(nm, nm), function(n) snap(get(n, envir = v, inherits = FALSE)))
      return(structure(out, class = "ledgr_test_env_snapshot"))
    }
    if (is.list(v)) {
      a <- attributes(v)
      v <- lapply(unclass(v), snap)
      attributes(v) <- a
    }
    v
  }
  ledgr_test_probe_freeze(snap(x), "environment snapshot")
}

# --- specification ----------------------------------------------------------

ledgr_test_probe_fields <- function(x, allowed, what) {
  if (!is.list(x) || (length(x) > 0L && (is.null(names(x)) || any(!nzchar(names(x)))))) {
    ledgr_test_probe_abort(sprintf("Probe %s must be a list with named fields.", what))
  }
  bad <- setdiff(names(x), allowed)
  if (length(bad) > 0L) {
    ledgr_test_probe_abort(sprintf("Probe %s has unknown field(s): %s.", what, paste(bad, collapse = ", ")))
  }
  x
}

ledgr_test_probe_stmts <- function(x, what) {
  if (is.list(x) && !is.call(x)) {
    if (length(x) == 0L) ledgr_test_probe_abort(sprintf("Probe %s names no statement.", what))
    return(lapply(x, ledgr_test_probe_strip))
  }
  list(ledgr_test_probe_strip(x))
}

ledgr_test_probe_observe <- function(observe, what) {
  if (is.null(observe)) return(list())
  if (is.character(observe)) observe <- as.list(observe)
  if (!is.list(observe)) ledgr_test_probe_abort(sprintf("Probe %s: `observe` is not a list.", what))
  nm <- names(observe)
  if (is.null(nm)) nm <- rep("", length(observe))
  out <- vector("list", length(observe))
  for (k in seq_along(observe)) {
    o <- observe[[k]]
    if (is.character(o) && length(o) == 1L && !nzchar(nm[[k]])) {
      out[[k]] <- list(name = o, adapter = NULL)
    } else if (is.function(o) && nzchar(nm[[k]])) {
      out[[k]] <- list(name = nm[[k]], adapter = o)
    } else {
      ledgr_test_probe_abort(sprintf("Probe %s: each `observe` entry is a name or name = adapter function.", what))
    }
  }
  names(out) <- vapply(out, function(o) o$name, character(1))
  if (anyDuplicated(names(out))) ledgr_test_probe_abort(sprintf("Probe %s observes a name twice.", what))
  out
}

ledgr_test_probe_callbacks <- function(callbacks, what) {
  if (is.null(callbacks)) return(list())
  if (!is.list(callbacks) || length(callbacks) == 0L || is.null(names(callbacks)) ||
      any(!nzchar(names(callbacks))) || !all(vapply(callbacks, is.function, logical(1)))) {
    ledgr_test_probe_abort(sprintf("Probe %s: `callbacks` is a named list of functions.", what))
  }
  callbacks
}

ledgr_test_probe_count_arg <- function(n, what) {
  n <- if (is.null(n)) 1L else n
  if (!is.numeric(n) || length(n) != 1L || is.na(n) || n < 1 || n != round(n)) {
    ledgr_test_probe_abort(sprintf("Probe %s: `n` is a positive whole number.", what))
  }
  as.integer(n)
}

# The normalized specification. `scopes` are the probed function names of a
# function probe (the default and the only allowed `where`).
ledgr_test_probe_spec <- function(wrap = list(), replace = list(), mark = list(), result = character(),
                                  kind = "fold", scopes = character()) {
  fold <- identical(kind, "fold")
  if (!is.list(wrap) || (length(wrap) > 0L && (is.null(names(wrap)) || any(!nzchar(names(wrap)))))) {
    ledgr_test_probe_abort("Probe `wrap` is a list named by closure.")
  }
  if (!fold && length(wrap) > 0L) ledgr_test_probe_abort("A function probe takes no `wrap`.")
  if (anyDuplicated(names(wrap))) ledgr_test_probe_abort("Probe `wrap` names a closure twice.")
  wraps <- list()
  for (nm in names(wrap)) {
    w <- ledgr_test_probe_fields(wrap[[nm]], c("observe", "callbacks", "enter", "exit"), sprintf("wrap `%s`", nm))
    for (f in c("enter", "exit")) {
      if (!is.null(w[[f]]) && !is.function(w[[f]])) ledgr_test_probe_abort(sprintf("Probe wrap `%s`: `%s` is a function.", nm, f))
    }
    wraps[[nm]] <- list(observe = ledgr_test_probe_observe(w[["observe"]], sprintf("wrap `%s`", nm)),
      callbacks = ledgr_test_probe_callbacks(w[["callbacks"]], sprintf("wrap `%s`", nm)), enter = w[["enter"]], exit = w[["exit"]])
  }
  where_of <- function(where, what) {
    if (fold) {
      if (!is.character(where) || length(where) != 1L || is.na(where) || !nzchar(where)) {
        ledgr_test_probe_abort(sprintf("Probe %s: `where` names one scope.", what))
      }
      return(where)
    }
    if (is.null(where)) return(scopes)
    if (!is.character(where) || length(where) == 0L || !all(where %in% scopes)) {
      ledgr_test_probe_abort(sprintf("Probe %s: `where` names a function that is not probed.", what))
    }
    unique(where)
  }
  if (!is.list(replace) || !is.list(mark)) ledgr_test_probe_abort("Probe `replace` and `mark` are lists of entries.")
  replaces <- list()
  for (k in seq_along(replace)) {
    r <- ledgr_test_probe_fields(replace[[k]], c("where", "old", "new", "id", "n"), sprintf("replace %d", k))
    id <- if (is.null(r[["id"]])) sprintf("replace%d", k) else r[["id"]]
    if (!("old" %in% names(r)) || !("new" %in% names(r))) ledgr_test_probe_abort(sprintf("Probe replace `%s` needs `old` and `new`.", id))
    replaces[[id]] <- list(where = where_of(r[["where"]], sprintf("replace `%s`", id)),
      old = ledgr_test_probe_stmts(r[["old"]], sprintf("replace `%s` old", id)),
      new = ledgr_test_probe_stmts(r[["new"]], sprintf("replace `%s` new", id)),
      n = ledgr_test_probe_count_arg(r[["n"]], sprintf("replace `%s`", id)))
  }
  marks <- list()
  for (k in seq_along(mark)) {
    m <- ledgr_test_probe_fields(mark[[k]], c("where", "after", "observe", "callbacks", "id", "n"), sprintf("mark %d", k))
    id <- if (is.null(m[["id"]])) sprintf("mark%d", k) else m[["id"]]
    if (!("after" %in% names(m))) ledgr_test_probe_abort(sprintf("Probe mark `%s` needs `after`.", id))
    marks[[id]] <- list(where = where_of(m[["where"]], sprintf("mark `%s`", id)),
      after = ledgr_test_probe_stmts(m[["after"]], sprintf("mark `%s` after", id)),
      observe = ledgr_test_probe_observe(m[["observe"]], sprintf("mark `%s`", id)),
      callbacks = ledgr_test_probe_callbacks(m[["callbacks"]], sprintf("mark `%s`", id)),
      n = ledgr_test_probe_count_arg(m[["n"]], sprintf("mark `%s`", id)))
  }
  if (!is.character(result) || anyNA(result)) ledgr_test_probe_abort("Probe `result` is a character vector of field names.")
  ids <- c(names(wraps), names(replaces), names(marks))
  if (anyDuplicated(ids) || any(!nzchar(ids))) ledgr_test_probe_abort("Probe site ids must be unique and nonempty.")
  list(kind = kind, wrap = wraps, replace = replaces, mark = marks, result = unique(result),
       sites = data.frame(site = ids, kind = rep(c("wrap", "replace", "mark"),
         c(length(wraps), length(replaces), length(marks))), stringsAsFactors = FALSE))
}

# --- the record and its hooks -----------------------------------------------

ledgr_test_probe_record_new <- function(spec) {
  rec <- new.env(parent = emptyenv())
  rec$kind <- spec$kind
  rec$spec <- spec
  rec$sites <- spec$sites
  rec$entries <- 0L
  rec$events <- list()
  rec$results <- list()
  rec$inv <- new.env(parent = emptyenv())
  rec$cache <- NA_character_
  class(rec) <- "ledgr_test_probe_record"
  rec
}

ledgr_test_probe_next_inv <- function(rec, scope) {
  n <- if (exists(scope, envir = rec$inv, inherits = FALSE)) get(scope, envir = rec$inv) + 1L else 1L
  assign(scope, n, envir = rec$inv)
  n
}

ledgr_test_probe_cur_inv <- function(rec, scope) {
  if (exists(scope, envir = rec$inv, inherits = FALSE)) get(scope, envir = rec$inv) else NA_integer_
}

ledgr_test_probe_env_i <- function(env) {
  if (!is.environment(env) || !exists("i", envir = env, inherits = FALSE)) return(NA_integer_)
  v <- get("i", envir = env, inherits = FALSE)
  if (is.numeric(v) && length(v) == 1L) as.integer(v) else NA_integer_
}

# The pulse argument of a wrapped stage call, read from the matched call.
ledgr_test_probe_call_i <- function(fn, call, env) {
  mc <- tryCatch(match.call(fn, call, envir = env), error = function(e) NULL)
  if (is.null(mc)) return(NA_integer_)
  ie <- mc[["i"]]
  if (is.null(ie)) return(NA_integer_)
  v <- eval(ie, env)
  if (is.numeric(v) && length(v) == 1L) as.integer(v) else NA_integer_
}

ledgr_test_probe_take <- function(observe, callbacks, frame, site) {
  observed <- list()
  for (o in observe) {
    if (!exists(o$name, envir = frame, inherits = FALSE)) {
      ledgr_test_probe_abort(sprintf("Probe site `%s`: observation `%s` is not bound in its scope.", site, o$name))
    }
    v <- get(o$name, envir = frame, inherits = FALSE)
    if (!is.null(o$adapter)) v <- o$adapter(v)
    observed[o$name] <- list(ledgr_test_probe_freeze(v, sprintf("observation `%s` at site `%s`", o$name, site)))
  }
  called <- list()
  for (nm in names(callbacks)) {
    called[nm] <- list(ledgr_test_probe_freeze(callbacks[[nm]](frame), sprintf("callback `%s` at site `%s`", nm, site)))
  }
  list(observed = observed, callbacks = called)
}

ledgr_test_probe_event <- function(rec, site, scope, phase, invocation, i, observe, callbacks, frame, extra = list()) {
  taken <- ledgr_test_probe_take(observe, callbacks, frame, site)
  ev <- c(list(site = site, scope = scope, phase = phase, entry = rec$entries, invocation = invocation, i = i,
               observed = taken$observed, callbacks = taken$callbacks), extra)
  rec$events[[length(rec$events) + 1L]] <- ev
  ev
}

# The hooks spliced into a probed body as values. get_rec() returns the
# active record (the seat's, for a fold probe).
ledgr_test_probe_hooks <- function(get_rec) {
  list(
    wrap = function(name, fn, frame) {
      force(fn)
      rec <- get_rec()
      if (!is.function(fn) || isTRUE(attr(fn, "ledgr_test_probe_wrapper", exact = TRUE))) {
        ledgr_test_probe_abort(sprintf("Probe wrap `%s`: the captured value is not the original closure.", name))
      }
      if (!identical(environment(fn), frame)) {
        ledgr_test_probe_abort(sprintf("Probe wrap `%s`: the captured closure's environment is not the envelope frame.", name))
      }
      cfg <- rec$spec$wrap[[name]]
      takes_i <- "i" %in% names(formals(fn))
      w <- function(...) {
        inv <- ledgr_test_probe_next_inv(rec, name)
        i <- if (takes_i) ledgr_test_probe_call_i(fn, sys.call(), parent.frame()) else NA_integer_
        ev <- ledgr_test_probe_event(rec, name, name, "enter", inv, i, cfg$observe, cfg$callbacks, frame)
        if (!is.null(cfg$enter)) cfg$enter(c(ev, list(frame = frame)))
        out <- withCallingHandlers(withVisible(fn(...)), error = function(e) {
          ledgr_test_probe_event(rec, name, name, "error", inv, i, cfg$observe, cfg$callbacks, frame,
            list(error = list(class = class(e), message = conditionMessage(e))))
        })
        value <- out$value
        ev <- ledgr_test_probe_event(rec, name, name, "exit", inv, i, cfg$observe, cfg$callbacks, frame,
          list(value = ledgr_test_probe_freeze_or_mark(value)))
        if (!is.null(cfg$exit)) value <- cfg$exit(c(ev, list(frame = frame)), value)
        if (out$visible) value else invisible(value)
      }
      attr(w, "ledgr_test_probe_wrapper") <- TRUE
      w
    },
    mark = function(id, scope, env) {
      rec <- get_rec()
      cfg <- rec$spec$mark[[id]]
      inv <- if (identical(scope, "<envelope>")) rec$entries else ledgr_test_probe_cur_inv(rec, scope)
      ledgr_test_probe_event(rec, id, scope, "mark", inv, ledgr_test_probe_env_i(env), cfg$observe, cfg$callbacks, env)
      invisible(NULL)
    },
    mark_pass = function(id, scope, env, value) {
      out <- withVisible(value)
      rec <- get_rec()
      cfg <- rec$spec$mark[[id]]
      inv <- if (identical(scope, "<envelope>")) rec$entries else ledgr_test_probe_cur_inv(rec, scope)
      ledgr_test_probe_event(rec, id, scope, "mark", inv, ledgr_test_probe_env_i(env), cfg$observe, cfg$callbacks, env)
      if (out$visible) out$value else invisible(out$value)
    },
    reach = function(id, scope, env) {
      rec <- get_rec()
      inv <- if (identical(scope, "<envelope>")) rec$entries else ledgr_test_probe_cur_inv(rec, scope)
      ledgr_test_probe_event(rec, id, scope, "reach", inv, ledgr_test_probe_env_i(env), list(), list(), env)
      invisible(NULL)
    },
    count = function(scope) {
      ledgr_test_probe_next_inv(get_rec(), scope)
      invisible(NULL)
    }
  )
}

# The replaces and marks of `spec` applied to `body` in each scope, with the
# hooks; `kind` "fold" (closure and envelope scopes) or "fn" (the function's
# own body, `fn_name`).
ledgr_test_probe_transform <- function(body, spec, hooks, kind, fn_name = NULL) {
  b <- ledgr_test_probe_strip(body)
  scopes_of <- function(where) if (identical(kind, "fn")) intersect(where, fn_name) else where
  for (id in names(spec$replace)) {
    cfg <- spec$replace[[id]]
    for (scope in scopes_of(cfg$where)) {
      reach <- as.call(list(hooks$reach, id, scope, quote(environment())))
      b <- ledgr_test_probe_apply(b, scope, cfg$old, function(m, last) c(list(reach), cfg$new), cfg$n, id, kind)
    }
  }
  for (id in names(spec$mark)) {
    cfg <- spec$mark[[id]]
    for (scope in scopes_of(cfg$where)) {
      edit <- function(m, last) {
        if (!last) return(c(m, list(as.call(list(hooks$mark, id, scope, quote(environment()))))))
        k <- length(m)
        c(m[-k], list(as.call(list(hooks$mark_pass, id, scope, quote(environment()), m[[k]]))))
      }
      b <- ledgr_test_probe_apply(b, scope, cfg$after, edit, cfg$n, id, kind)
    }
  }
  b
}

# --- the fold probe ---------------------------------------------------------

ledgr_test_probe_build_fold <- function(plain, spec) {
  slot <- new.env(parent = emptyenv())
  slot$stack <- list()
  get_rec <- function() {
    s <- slot$stack
    if (length(s) == 0L) ledgr_test_probe_abort("A probed body ran outside its seat.")
    s[[length(s)]]
  }
  hooks <- ledgr_test_probe_hooks(get_rec)
  b <- ledgr_test_probe_transform(body(plain), spec, hooks, "fold")
  for (nm in names(spec$wrap)) ledgr_test_probe_scope_index(b, nm)
  # Invocation counters for marked closures that are not wrapped.
  counted <- setdiff(unique(unlist(lapply(spec$mark, function(m) m$where))), c("<envelope>", names(spec$wrap)))
  for (s in counted) {
    j <- ledgr_test_probe_scope_index(b, s)
    fb <- b[[j]][[3L]][[3L]]
    rest <- if (is.call(fb) && identical(fb[[1L]], as.name("{"))) as.list(fb)[-1L] else list(fb)
    b[[j]][[3L]][[3L]] <- ledgr_test_probe_block(c(list(as.call(list(hooks$count, s))), rest))
  }
  # Wraps, right after each closure's definition.
  st <- as.list(b)[-1L]
  at <- vapply(names(spec$wrap), function(nm) ledgr_test_probe_scope_index(b, nm) - 1L, integer(1))
  for (nm in names(at)[order(at, decreasing = TRUE)]) {
    st <- append(st, list(as.call(list(as.name("<-"), as.name(nm),
      as.call(list(hooks$wrap, nm, as.name(nm), quote(environment())))))), after = at[[nm]])
  }
  b <- ledgr_test_probe_block(st)
  probed <- plain
  body(probed) <- b
  code <- new.env(parent = emptyenv())
  code_get <- function() {
    if (is.null(code$code)) code$code <- asNamespace("ledgr")$ledgr_fold_envelope_compile(b)
    code$code
  }
  list(plain = probed, code_get = code_get, slot = slot, body = b)
}

ledgr_test_probe_source_key <- function(f) list(body = body(f), formals = formals(f), env = environment(f))

# The cache: one entry per specification, valid only for the source it was
# built from (body, formals, namespace environment).
ledgr_test_probe_cached <- function(spec, key, rec) {
  cache <- ledgr_test_probe_state$cache
  for (k in seq_along(cache)) {
    if (identical(cache[[k]]$spec, spec)) {
      if (identical(cache[[k]]$key, key)) {
        rec$cache <- "hit"
        return(cache[[k]]$built)
      }
      cache[[k]] <- NULL
      ledgr_test_probe_state$cache <- cache
      rec$cache <- "invalidated"
      return(NULL)
    }
  }
  rec$cache <- "miss"
  NULL
}

ledgr_test_fold_probe <- function(wrap = list(), replace = list(), mark = list(), result = character(),
                                  .env = parent.frame()) {
  ns <- asNamespace("ledgr")
  plain <- get("ledgr_fold_envelope_plain", envir = ns, inherits = FALSE)
  spec <- ledgr_test_probe_spec(wrap, replace, mark, result, kind = "fold")
  rec <- ledgr_test_probe_record_new(spec)
  key <- ledgr_test_probe_source_key(plain)
  built <- ledgr_test_probe_cached(spec, key, rec)
  if (is.null(built)) {
    built <- ledgr_test_probe_build_fold(plain, spec)
    ledgr_test_probe_state$cache[[length(ledgr_test_probe_state$cache) + 1L]] <- list(spec = spec, key = key, built = built)
  }
  rec$slot <- built$slot
  enter <- function() {
    current <- get("ledgr_fold_envelope_plain", envir = ns, inherits = FALSE)
    if (!identical(ledgr_test_probe_source_key(current), key)) {
      ledgr_test_probe_abort("Stale fold probe: ledgr_fold_envelope_plain changed after the probe was built.")
    }
    rec$entries <- rec$entries + 1L
    built$slot$stack[[length(built$slot$stack) + 1L]] <- rec
    invisible(NULL)
  }
  leave <- function() {
    s <- built$slot$stack
    if (length(s) > 0L) built$slot$stack <- s[-length(s)]
    invisible(NULL)
  }
  copy <- function(value) {
    if (length(spec$result) > 0L) {
      absent <- setdiff(spec$result, names(value))
      if (length(absent) > 0L) {
        ledgr_test_probe_abort(sprintf("Probe result field(s) absent from the seat's value: %s.", paste(absent, collapse = ", ")))
      }
      out <- list()
      for (f in spec$result) out[f] <- list(ledgr_test_probe_freeze(value[[f]], sprintf("result field `%s`", f)))
      rec$results[[rec$entries]] <- out
    }
    value
  }
  # The production dispatch (R/fold-loop.R, ledgr_fold_envelope): debug on
  # calls the probed plain function; debug off evaluates the probed body,
  # compiled, in a hashed child of the seat's own frame.
  seat <- eval(bquote(function(execution, output_handler) {
    .(enter)()
    on.exit(.(leave)(), add = TRUE)
    .ledgr_probe_value <- if (.ledgr_debug) .(built$plain)(execution, output_handler) else
      eval(.(built$code_get)(), new.env(hash = TRUE, parent = environment()))
    .(copy)(.ledgr_probe_value)
  }))
  environment(seat) <- ns
  testthat::local_mocked_bindings(ledgr_fold_envelope = seat, .package = "ledgr", .env = .env)
  rec
}

# --- the top-level-function probe -------------------------------------------

ledgr_test_fn_probe <- function(names, replace = list(), mark = list(), .env = parent.frame()) {
  ns <- asNamespace("ledgr")
  if (!is.character(names) || length(names) == 0L || anyNA(names) || anyDuplicated(names)) {
    ledgr_test_probe_abort("A function probe names distinct package functions.")
  }
  for (nm in names) {
    if (!exists(nm, envir = ns, inherits = FALSE) || !is.function(get(nm, envir = ns, inherits = FALSE))) {
      ledgr_test_probe_abort(sprintf("Probe scope `%s` is not a ledgr function.", nm))
    }
    if (isTRUE(attr(get(nm, envir = ns, inherits = FALSE), "ledgr_test_probe_wrapper", exact = TRUE))) {
      ledgr_test_probe_abort(sprintf("Probe scope `%s` is already probed in this frame; build the second probe in its own function.", nm))
    }
  }
  spec <- ledgr_test_probe_spec(list(), replace, mark, character(), kind = "fn", scopes = names)
  rec <- ledgr_test_probe_record_new(spec)
  hooks <- ledgr_test_probe_hooks(function() rec)
  probed <- list()
  for (nm in names) {
    fn <- get(nm, envir = ns, inherits = FALSE)
    inner <- fn
    body(inner) <- ledgr_test_probe_transform(body(fn), spec, hooks, "fn", nm)
    probed[[nm]] <- local({
      name <- nm
      f <- inner
      w <- function(...) {
        rec$entries <- rec$entries + 1L
        inv <- ledgr_test_probe_next_inv(rec, name)
        ledgr_test_probe_event(rec, name, name, "enter", inv, NA_integer_, list(), list(), NULL)
        out <- withCallingHandlers(withVisible(f(...)), error = function(e) {
          ledgr_test_probe_event(rec, name, name, "error", inv, NA_integer_, list(), list(), NULL,
            list(error = list(class = class(e), message = conditionMessage(e))))
        })
        ledgr_test_probe_event(rec, name, name, "exit", inv, NA_integer_, list(), list(), NULL,
          list(kind = if (is.null(out$value)) "NULL" else "result"))
        if (out$visible) out$value else invisible(out$value)
      }
      attr(w, "ledgr_test_probe_wrapper") <- TRUE
      w
    })
  }
  do.call(testthat::local_mocked_bindings, c(probed, list(.package = "ledgr", .env = .env)))
  rec
}

# --- mutation of the product body (a witness) -------------------------------

# Replaces `name` for the calling block by a copy with each `replace` entry
# (list(where, old, new, n)) applied exactly n times. For the envelope
# (`where` a closure or "<envelope>") the compiled body is replaced by the
# mutated body compiled, so both seat paths run the mutation.
ledgr_test_mutate <- function(name, replace, .env = parent.frame()) {
  ns <- asNamespace("ledgr")
  fn <- get(name, envir = ns, inherits = FALSE)
  if (isTRUE(attr(fn, "ledgr_test_probe_wrapper", exact = TRUE))) {
    ledgr_test_probe_abort(sprintf("`%s` is probed in this frame; mutate it before building the probe.", name))
  }
  envelope <- identical(name, "ledgr_fold_envelope_plain")
  kind <- if (envelope) "fold" else "fn"
  spec <- ledgr_test_probe_spec(list(), replace, list(), character(), kind = kind, scopes = name)
  b <- ledgr_test_probe_strip(body(fn))
  for (id in names(spec$replace)) {
    cfg <- spec$replace[[id]]
    for (scope in cfg$where) b <- ledgr_test_probe_apply(b, scope, cfg$old, function(m, last) cfg$new, cfg$n, id, kind)
  }
  mutated <- fn
  body(mutated) <- b
  if (envelope) {
    # Named arguments, not do.call(): a bytecode value placed in a call runs.
    code <- asNamespace("ledgr")$ledgr_fold_envelope_compile(b)
    testthat::local_mocked_bindings(ledgr_fold_envelope_plain = mutated, ledgr_fold_envelope_code = code,
                                    .package = "ledgr", .env = .env)
  } else {
    do.call(testthat::local_mocked_bindings, c(stats::setNames(list(mutated), name), list(.package = "ledgr", .env = .env)))
  }
  invisible(mutated)
}

# --- reading the record -----------------------------------------------------

ledgr_test_probe_site_count <- function(rec, site) {
  kind <- rec$sites$kind[match(site, rec$sites$site)]
  phase <- switch(kind, wrap = "enter", mark = "mark", replace = "reach")
  sum(vapply(rec$events, function(ev) identical(ev$site, site) && identical(ev$phase, phase), logical(1)))
}

ledgr_test_probe_events <- function(rec, site = NULL, phase = NULL) {
  Filter(function(ev) (is.null(site) || ev$site %in% site) && (is.null(phase) || ev$phase %in% phase), rec$events)
}

# One row per invocation of a wrapped closure or probed function: its seat
# entry, pulse, outcome (exit, error or NA while unfinished), return kind
# (function probes) and the marks attributed to it.
ledgr_test_probe_invocations <- function(rec) {
  enters <- ledgr_test_probe_events(rec, phase = "enter")
  key <- function(ev) paste(ev$scope, ev$invocation, sep = "#")
  ends <- ledgr_test_probe_events(rec, phase = c("exit", "error"))
  end_key <- vapply(ends, key, character(1))
  marks <- ledgr_test_probe_events(rec, phase = "mark")
  mark_key <- vapply(marks, key, character(1))
  rows <- lapply(enters, function(ev) {
    k <- key(ev)
    hit <- which(end_key == k)
    last <- if (length(hit)) ends[[hit[[length(hit)]]]] else NULL
    data.frame(scope = ev$scope, invocation = ev$invocation, entry = ev$entry, i = ev$i,
      outcome = if (is.null(last)) NA_character_ else last$phase,
      kind = if (is.null(last$kind)) NA_character_ else last$kind,
      marks = sum(mark_key == k), stringsAsFactors = FALSE)
  })
  if (length(rows) == 0L) {
    return(data.frame(scope = character(), invocation = integer(), entry = integer(), i = integer(),
      outcome = character(), kind = character(), marks = integer(), stringsAsFactors = FALSE))
  }
  do.call(rbind, rows)
}

ledgr_test_probe_check <- function(rec, fired = character(), silent = character(), counts = NULL) {
  if (!inherits(rec, "ledgr_test_probe_record")) ledgr_test_probe_abort("Not a probe record.")
  sites <- rec$sites$site
  listed <- c(fired, silent, names(counts))
  unknown <- setdiff(listed, sites)
  if (length(unknown) > 0L) ledgr_test_probe_abort(sprintf("Unknown probe site(s): %s.", paste(unknown, collapse = ", ")))
  both <- intersect(fired, silent)
  if (length(both) > 0L) ledgr_test_probe_abort(sprintf("Probe site(s) both fired and silent: %s.", paste(both, collapse = ", ")))
  unlisted <- setdiff(sites, c(fired, silent))
  if (length(unlisted) > 0L) {
    ledgr_test_probe_abort(sprintf("Configured probe site(s) in neither `fired` nor `silent`: %s.", paste(unlisted, collapse = ", ")))
  }
  if (rec$entries == 0L) ledgr_test_probe_abort("The probed seat was never entered.")
  n <- vapply(sites, function(s) ledgr_test_probe_site_count(rec, s), integer(1))
  names(n) <- sites
  for (s in fired) if (n[[s]] == 0L) ledgr_test_probe_abort(sprintf("Probe site `%s` is listed as fired but has no event.", s))
  for (s in silent) if (n[[s]] > 0L) ledgr_test_probe_abort(sprintf("Probe site `%s` is listed as silent but has %d event(s).", s, n[[s]]))
  for (s in names(counts)) {
    if (!identical(n[[s]], as.integer(counts[[s]]))) {
      ledgr_test_probe_abort(sprintf("Probe site `%s` has %d event(s); expected exactly %d.", s, n[[s]], as.integer(counts[[s]])))
    }
  }
  testthat::succeed()
  invisible(n)
}
