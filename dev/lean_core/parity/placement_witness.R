# Behaviour witnesses for the call placements (Cut 28, LDG-3292 acceptance
# item 10; amendment_ws48 (8) and (9), amendment_ws49b (1); seam seed v3).
#
# On the installed final candidate, in a fresh process per debug mode, every
# row of ldg3285/call_placements.csv and every required site of it is
# reached by a small deterministic fixture and witnessed by behaviour, not by
# how the code is written:
#   dbg_call     a debug-only validator call: an S1 pass-through count
#                attributed to the owner and the site (zero with debug off,
#                positive with debug on), and its refusal at the site (a
#                pass-through that corrupts the site's argument refuses with
#                the validator's class with debug on; nothing refuses with
#                debug off).
#   dbg_assert   a direct debug-only assertion: a named violating fixture
#                that satisfies the retained rules refuses with the original
#                class and message at that site with debug on and does not
#                refuse with debug off.
#   prod_call    production work: the site executes (positive count at the
#                owner and site) in both modes; a conditional production
#                refusal (a corrupting pass-through at the site) refuses with
#                its class in both modes.
#   prod_refuse  a production refusal: a violating fixture refuses with the
#                original class and message at the site in both modes.
#   prod_effect  a production base-function site: it executes with debug off
#                (a mark after its statement) and its effect is observed.
# Reach is proved separately for every site by S2 marks (helper-fold-probe.R)
# placed after the site's enclosing statements and the statements before
# them, in the owner's own scope, on a run of the same fixture.
#
# Attribution. A call counts for a site only when the call's expression is
# the site's (taken once from the pristine installed owner), its calling
# frame belongs to the owner (a top-level owner: the calling function is the
# owner's current binding; "A/b": the calling closure is the binding `b` of
# a frame of A, the envelope's frame or a frame of A below the namespace) and
# the site's frame predicate holds. A refusal counts only when, at signal
# time, the stack holds the site's call from an owner frame. Calls from
# another owner or site, unrelated errors and unreached sites fail.
#
# Controls (inside each mode's process, on mocked or mutated installed
# bindings; nothing installed is edited): re-review 2 P2's nested/unused
# owner, negated branch, reassigned alias and locally shadowed flag shapes,
# a removed site, an unrelated error and calls from another owner or site.
# Each must be rejected by the behaviour witness in its informative mode;
# the same control path on the unmutated bindings (K0) must pass.
#
#   Rscript placement_witness.R --lib=<installed candidate library> --out=<dir>
#     (driver: runs debug 0 and 1 in fresh processes; exits 1 on any failure)
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript placement_witness.R --mode=child --debug=0|1 --lib=... --out=...
#
# Writes <out>/witness_debug<d>.csv, <out>/controls_debug<d>.csv and, from
# the driver, <out>/controls.csv and <out>/summary.csv.

arg <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}
self <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/")
here <- dirname(self)
repo <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
lib <- normalizePath(arg("lib", "C:/Users/maxth/ledgr-wt/cut28-lib-final"), winslash = "/", mustWork = TRUE)
out <- normalizePath(arg("out", file.path(here, "evidence", "ldg3292", "i10")), winslash = "/", mustWork = FALSE)
dir.create(out, recursive = TRUE, showWarnings = FALSE)
mode <- arg("mode", "driver")

# --- driver --------------------------------------------------------------------

if (identical(mode, "driver")) {
  rscript <- file.path(R.home("bin"), "Rscript.exe")
  if (!file.exists(rscript)) rscript <- file.path(R.home("bin"), "Rscript")
  status <- c()
  for (d in c("0", "1")) {
    Sys.setenv(LEDGR_INTERNAL_DEBUG = d)
    logf <- file.path(out, sprintf("child_debug%s.log", d))
    s <- system2(rscript, c(shQuote(self), "--mode=child", paste0("--debug=", d), paste0("--lib=", lib), paste0("--out=", out)),
                 stdout = logf, stderr = logf)
    status[[d]] <- s
    cat(sprintf("debug %s: child exit %s (log %s)\n", d, s, logf))
  }
  Sys.unsetenv("LEDGR_INTERNAL_DEBUG")
  rd <- function(f) if (file.exists(f)) utils::read.csv(f, stringsAsFactors = FALSE) else NULL
  w <- lapply(c("0", "1"), function(d) rd(file.path(out, sprintf("witness_debug%s.csv", d))))
  k <- lapply(c("0", "1"), function(d) rd(file.path(out, sprintf("controls_debug%s.csv", d))))
  ok <- all(status == 0L) && !any(vapply(w, is.null, logical(1))) && !any(vapply(k, is.null, logical(1)))
  if (!any(vapply(k, is.null, logical(1)))) {
    kk <- do.call(rbind, k)
    utils::write.csv(kk[order(kk$control, kk$mode), ], file.path(out, "controls.csv"), row.names = FALSE)
  }
  if (!any(vapply(w, is.null, logical(1)))) {
    summ <- do.call(rbind, lapply(w, function(x) {
      p <- x[!is.na(x$row), ]
      rows <- unique(p$row)
      f <- x[x$kind == "lot_input_family", ]
      data.frame(mode = x$mode[[1L]], observed_debug = x$observed_debug[[1L]], placement_rows = length(rows),
        rows_pass = sum(vapply(rows, function(r) all(p$verdict[p$row == r] == "pass"), logical(1))),
        sites = nrow(p), sites_pass = sum(p$verdict == "pass"), family_cases = nrow(f), family_pass = sum(f$verdict == "pass"),
        other_fail = sum(is.na(x$row) & x$kind != "lot_input_family"), fail = sum(x$verdict != "pass"),
        stringsAsFactors = FALSE)
    }))
    utils::write.csv(summ, file.path(out, "summary.csv"), row.names = FALSE)
    print(summ)
    ok <- ok && all(summ$fail == 0L)
  }
  if (!any(vapply(k, is.null, logical(1)))) {
    kk <- do.call(rbind, k)
    cat(sprintf("controls: %d rows, %d informative, %d rejected as expected, %d failures\n", nrow(kk),
                sum(kk$expected_reject), sum(kk$expected_reject & kk$rejected), sum(kk$result != "ok")))
    ok <- ok && all(kk$result == "ok")
  }
  cat(if (ok) "PLACEMENT WITNESS: PASS\n" else "PLACEMENT WITNESS: FAIL\n")
  quit(status = if (ok) 0L else 1L)
}

# --- child: setup ----------------------------------------------------------------

requested <- identical(arg("debug"), "1")
if (!identical(Sys.getenv("LEDGR_INTERNAL_DEBUG"), if (requested) "1" else "0")) {
  stop("LEDGR_INTERNAL_DEBUG does not request the child's mode", call. = FALSE)
}
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
observed <- get(".ledgr_debug", envir = ns, inherits = FALSE)
cat(sprintf("candidate %s; requested debug %s; observed .ledgr_debug %s\n", origin, requested, observed))
if (!identical(observed, requested)) stop("observed debug mode differs from the requested one", call. = FALSE)
DBG <- observed
mode_label <- if (DBG) "debug1" else "debug0"
`%||%` <- function(a, b) if (is.null(a)) b else a

source(file.path(repo, "tests/testthat/helper-fold-probe.R"))
source(file.path(repo, "tests/testthat/helper-terminal-outcomes.R"))
strip <- ledgr_test_probe_strip
work <- tempfile("pw_")
dir.create(work)
placements <- utils::read.csv(file.path(here, "evidence", "ldg3285", "call_placements.csv"), stringsAsFactors = FALSE,
                              colClasses = "character")
families <- utils::read.csv(file.path(here, "evidence", "ldg3285", "behaviour_witnessed.csv"), stringsAsFactors = FALSE)

# Pristine owner functions, read once before any mock.
owner_fns <- unique(sub("/.*$", "", placements$owner))
pristine <- mget(owner_fns, envir = ns)

# --- sites from the pristine owners ------------------------------------------------

pw_head_is <- function(cl, target) {
  h <- cl[[1L]]
  if (identical(target, "rlang::abort")) return(identical(h, quote(rlang::abort)))
  is.name(h) && identical(as.character(h), target)
}
pw_is_site <- function(cl, target, literal) {
  if (identical(target, "sprintf")) {
    return(pw_head_is(cl, "rlang::abort") && length(cl) >= 2L && is.call(cl[[2L]]) &&
             pw_head_is(cl[[2L]], "sprintf") && identical(cl[[2L]][[2L]], literal))
  }
  if (!pw_head_is(cl, target)) return(FALSE)
  if (!nzchar(literal)) return(TRUE)
  at <- if (identical(target, "ledgr_carrier_new")) 3L else 2L
  length(cl) >= at && identical(cl[[at]], literal)
}
# The owner's own scope: its body, or the body of closure `b` defined among
# A's top-level statements.
pw_scope <- function(owner) {
  parts <- strsplit(owner, "/", fixed = TRUE)[[1L]]
  b <- strip(body(pristine[[parts[[1L]]]]))
  if (length(parts) == 1L) return(b)
  for (s in as.list(b)[-1L]) {
    if (is.call(s) && identical(s[[1L]], as.name("<-")) && identical(s[[2L]], as.name(parts[[2L]])) &&
        is.call(s[[3L]]) && identical(s[[3L]][[1L]], as.name("function"))) return(s[[3L]][[3L]])
  }
  NULL
}
# Site calls in the scope (not entering nested function definitions), in
# walk order, each with its enclosing block elements, outermost first.
pw_occurrences <- function(scope, target, literal) {
  found <- list()
  walk <- function(x, blocks) {
    if (!is.call(x) || identical(x[[1L]], as.name("function"))) return(invisible())
    if (pw_is_site(x, target, literal)) found[[length(found) + 1L]] <<- list(call = x, blocks = blocks)
    if (identical(x[[1L]], as.name("{"))) {
      for (k in seq_along(x)[-1L]) walk(x[[k]], c(blocks, list(list(block = x, idx = k))))
      return(invisible())
    }
    for (k in seq_along(x)) {
      if (ledgr_test_probe_missing(x, k) || is.null(x[[k]])) next
      walk(x[[k]], blocks)
    }
  }
  walk(scope, list())
  found
}
pw_class_of <- function(cl, target) {
  if (identical(target, "stop")) return("simpleError")
  if (identical(target, "sprintf") || identical(target, "rlang::abort")) return(eval(cl[["class"]], baseenv()))
  NULL
}
pw_message_of <- function(cl, target, literal) {
  if (identical(target, "sprintf")) return(paste0("^", gsub("%d", "[0-9]+", gsub("([.()])", "\\\\\\1", literal), fixed = TRUE), "$"))
  if (identical(target, "stop")) return(cl[[2L]])
  literal
}

# --- runtime attribution -------------------------------------------------------------

pw_unwrap <- function(f) attr(f, "pw_orig", exact = TRUE) %||% f
pw_cur <- function(name) pw_unwrap(get(name, envir = ns, inherits = FALSE))
pw_is_envelope_frame <- function(e) {
  if (!is.environment(e) || identical(e, emptyenv())) return(FALSE)
  # The plain function's frame (debug on), or the hashed frame below the
  # seat's own frame, which holds the seat's arguments (debug off).
  if (!all(vapply(c("pulse_cols", "execution"), exists, logical(1), envir = e, inherits = FALSE))) return(FALSE)
  p <- parent.env(e)
  if (identical(p, ns)) return(exists("output_handler", envir = e, inherits = FALSE))
  all(vapply(c("execution", "output_handler"), exists, logical(1), envir = p, inherits = FALSE)) && identical(parent.env(p), ns)
}
pw_owner_match <- function(owner, fn, frame) {
  parts <- strsplit(owner, "/", fixed = TRUE)[[1L]]
  if (length(parts) == 1L) {
    if (identical(owner, "ledgr_fold_envelope_plain")) return(pw_is_envelope_frame(frame))
    return(is.function(fn) && identical(fn, pw_cur(owner)))
  }
  if (!is.function(fn)) return(FALSE)
  e <- environment(fn)
  g <- parts[[2L]]
  if (!exists(g, envir = e, inherits = FALSE) || !identical(get(g, envir = e, inherits = FALSE), fn)) return(FALSE)
  if (identical(parts[[1L]], "ledgr_fold_envelope_plain")) return(pw_is_envelope_frame(e))
  identical(parent.env(e), ns) && all(names(formals(pw_cur(parts[[1L]]))) %in% ls(e, all.names = TRUE))
}
pw_site_hit <- function(s, call, fn, frame) {
  identical(call, s$template) && pw_owner_match(s$owner, fn, frame) && isTRUE(s$pred(frame))
}

# One execution of a fixture. `wrap`: target -> sites to count (S1
# pass-through); `corrupt`: list(target, sites, fn) whose calls at those
# sites get fn(args); `stack`: sites whose refusals are recorded. A refusal
# is recorded where it is raised: the site's own pass-through (a ledgr
# target, or rlang::abort for an abort or sprintf site) records an error
# signaled inside a call it attributed to the site, before any handler of
# the fold sees it; an owner-only site wraps the owner itself; a stop() site
# (preparation, outside the fold's handlers) is found on the stack at the
# signal. Returns the calls, the signals, the final error and the value.
pw_exec <- function(fx, wrap = list(), corrupt = NULL, stack = list()) {
  log <- new.env(parent = emptyenv())
  log$calls <- list()
  log$signals <- list()
  log$corrupted <- 0L
  env <- environment()
  record <- function(e, keys) {
    log$signals[[length(log$signals) + 1L]] <- list(class = class(e), message = conditionMessage(e), hits = keys)
  }
  # Per target: count sites, refusal sites, corrupt sites.
  plan <- list()
  add <- function(tg, what, s) { plan[[tg]][[what]] <<- c(plan[[tg]][[what]], list(s)) }
  for (tg in names(wrap)) for (s in wrap[[tg]]) add(tg, "count", s)
  if (!is.null(corrupt)) for (s in corrupt$sites) add(corrupt$target, "corrupt", s)
  scan <- list()
  for (s in stack) {
    if (is.null(s$template)) add(paste0("owner:", s$owner), "owner", s)
    else if (s$target %in% c("rlang::abort", "sprintf")) add("rlang::abort", "refuse", s)
    else if (s$target %in% c("stop", "scan")) scan <- c(scan, list(s))
    else add(s$target, "refuse", s)
  }
  mocks <- list()
  rlang_mock <- NULL
  for (tg in names(plan)) {
    pl <- plan[[tg]]
    is_abort <- identical(tg, "rlang::abort")
    name <- if (is_abort) "abort" else sub("^owner:", "", tg)
    w <- local({
      tname <- name
      orig <- get(name, envir = if (is_abort) asNamespace("rlang") else ns, inherits = FALSE)
      sites <- c(pl$count, pl$refuse, pl$corrupt)
      ckeys <- vapply(pl$corrupt, function(s) s$key, "")
      rkeys <- c(vapply(pl$refuse, function(s) s$key, ""), vapply(pl$corrupt, function(s) s$key, ""))
      okeys <- vapply(pl$owner, function(s) s$key, "")
      cfn <- corrupt$fn
      attribute <- function(call, fn, frame) {
        hits <- character()
        for (s in sites) if (pw_site_hit(s, call, fn, frame)) hits <- c(hits, s$key)
        unique(c(hits, okeys))
      }
      guard <- function(expr_value, keys) {
        if (length(keys) == 0L) return(expr_value())
        withCallingHandlers(expr_value(), error = function(e) record(e, keys))
      }
      w <- if (is_abort) {
        function(message = NULL, class = NULL, ..., call, .frame) {
          frame <- parent.frame()
          if (missing(call)) call <- frame
          if (missing(.frame)) .frame <- frame
          fn <- tryCatch(sys.function(sys.parent()), error = function(e) NULL)
          hits <- attribute(strip(sys.call()), fn, frame)
          if (length(hits)) log$calls[[length(log$calls) + 1L]] <- list(target = "rlang::abort", hits = hits)
          guard(function() orig(message = message, class = class, ..., call = call, .frame = .frame), intersect(hits, rkeys))
        }
      } else {
        function(...) {
          frame <- parent.frame()
          fn <- tryCatch(sys.function(sys.parent()), error = function(e) NULL)
          hits <- attribute(strip(sys.call()), fn, frame)
          log$calls[[length(log$calls) + 1L]] <- list(target = tname, hits = hits)
          keys <- c(intersect(hits, rkeys), okeys)
          if (length(intersect(hits, ckeys))) {
            log$corrupted <- log$corrupted + 1L
            args <- cfn(list(...))
            return(guard(function() do.call(orig, args), keys))
          }
          if (length(keys) == 0L) return(orig(...))
          guard(function() orig(...), keys)
        }
      }
      attr(w, "pw_orig") <- orig
      w
    })
    if (is_abort) rlang_mock <- w else mocks[[name]] <- w
  }
  if (length(mocks)) do.call(testthat::local_mocked_bindings, c(mocks, list(.package = "ledgr", .env = env)))
  if (!is.null(rlang_mock)) testthat::local_mocked_bindings(abort = rlang_mock, .package = "rlang", .env = env)
  handler <- function(e) {
    if (length(scan) == 0L) return(invisible())
    sc <- sys.calls()
    sp <- sys.parents()
    hits <- character()
    for (s in scan) {
      for (k in seq_along(sc)) {
        cl <- sc[[k]]
        if (!is.call(cl) || !identical(cl[[1L]], s$template[[1L]])) next
        if (!identical(strip(cl), s$template)) next
        p <- sp[[k]]
        fn <- if (p > 0L) sys.function(p) else NULL
        fr <- if (p > 0L) sys.frame(p) else globalenv()
        if (pw_owner_match(s$owner, fn, fr) && isTRUE(s$pred(fr))) { hits <- c(hits, s$key); break }
      }
    }
    if (length(hits)) record(e, hits)
  }
  value <- NULL
  err <- tryCatch(withCallingHandlers({
    value <- fx()
    NULL
  }, error = handler), error = function(e) e)
  list(calls = log$calls, signals = log$signals, corrupted = log$corrupted, err = err, value = value)
}
pw_count <- function(res, key) sum(vapply(res$calls, function(cl) key %in% cl$hits, logical(1)))
pw_signals <- function(res, key) sum(vapply(res$signals, function(g) key %in% g$hits, logical(1)))
pw_total <- function(res, target) sum(vapply(res$calls, function(cl) identical(cl$target, target), logical(1)))
# The refusal of site `key`: a signal with the site on its stack, of the
# expected classes and message, and the run's final error the same refusal.
pw_refusal <- function(res, key, classes, message = NULL, need_stack = TRUE) {
  e <- res$err
  if (is.null(e)) return(list(ok = FALSE, detail = "no refusal"))
  msg_ok <- function(m) is.null(message) || identical(m, message) || (startsWith(message, "^") && grepl(message, m))
  final <- all(classes %in% class(e)) && msg_ok(conditionMessage(e))
  sig <- if (need_stack) Filter(function(s) key %in% s$hits && all(classes %in% s$class) && msg_ok(s$message), res$signals) else list(TRUE)
  detail <- sprintf("%s: %s", paste(class(e), collapse = "/"), substr(conditionMessage(e), 1L, 120L))
  if (!final) return(list(ok = FALSE, detail = paste("unrelated error:", detail)))
  if (length(sig) == 0L) return(list(ok = FALSE, detail = paste("refusal not at the site:", detail)))
  list(ok = TRUE, detail = detail)
}
pw_err_text <- function(e) if (is.null(e)) "" else sprintf("%s: %s", paste(class(e), collapse = "/"), substr(conditionMessage(e), 1L, 120L))

# --- reach marks ----------------------------------------------------------------------

pw_probe_scope <- function(owner) {
  parts <- strsplit(owner, "/", fixed = TRUE)[[1L]]
  if (identical(parts[[1L]], "ledgr_fold_envelope_plain")) {
    return(list(kind = "fold", fn = parts[[1L]], where = if (length(parts) == 1L) "<envelope>" else parts[[2L]]))
  }
  list(kind = "fn", fn = parts[[1L]], where = parts[[1L]])
}
pw_anchor_count <- function(ps, stmt) {
  b <- strip(body(get(ps$fn, envir = ns, inherits = FALSE)))
  edit <- function(m, last) m
  if (identical(ps$kind, "fn")) return(ledgr_test_probe_edit(b, list(stmt), edit, TRUE)$count)
  if (identical(ps$where, "<envelope>")) return(ledgr_test_probe_edit(b, list(stmt), edit, FALSE)$count)
  j <- ledgr_test_probe_scope_index(b, ps$where)
  ledgr_test_probe_edit(b[[j]][[3L]], list(stmt), edit, TRUE)$count
}
mark_table <- list()   # id -> list(kind, fn, where, stmt)
pw_mark_id <- function(ps, stmt) {
  for (id in names(mark_table)) {
    m <- mark_table[[id]]
    if (identical(m$kind, ps$kind) && identical(m$where, ps$where) && identical(m$fn, ps$fn) && identical(m$stmt, stmt)) return(id)
  }
  if (pw_anchor_count(ps, stmt) != 1L) return(NA_character_)
  id <- sprintf("m%03d", length(mark_table) + 1L)
  mark_table[[id]] <<- c(ps, list(stmt = stmt))
  id
}
# Marks after the site's outermost and innermost enclosing block elements
# and after the statement before each.
pw_site_marks <- function(owner, occ) {
  ps <- pw_probe_scope(owner)
  bl <- occ$blocks
  if (length(bl) == 0L) return(character())
  picks <- list(bl[[1L]], bl[[length(bl)]])
  tags <- character()
  for (tag in c("outer", "inner")) {
    b <- if (identical(tag, "outer")) bl[[1L]] else bl[[length(bl)]]
    stmts <- list(post = b$block[[b$idx]], pre = if (b$idx > 2L) b$block[[b$idx - 1L]])
    for (w in names(stmts)) {
      if (is.null(stmts[[w]])) next
      id <- pw_mark_id(ps, stmts[[w]])
      if (!is.na(id)) tags[[paste(tag, w, sep = "_")]] <- id
    }
  }
  tags[!duplicated(tags)]
}
pw_reach_exec <- function(fx, ids) {
  env <- environment()
  ids <- unique(ids)
  fold <- Filter(function(id) identical(mark_table[[id]]$kind, "fold"), ids)
  fnm <- Filter(function(id) identical(mark_table[[id]]$kind, "fn"), ids)
  rec_fold <- rec_fn <- NULL
  if (length(fold)) {
    rec_fold <- ledgr_test_fold_probe(mark = lapply(fold, function(id) list(where = mark_table[[id]]$where,
      after = mark_table[[id]]$stmt, id = id)), .env = env)
  }
  if (length(fnm)) {
    fns <- unique(vapply(fnm, function(id) mark_table[[id]]$fn, ""))
    rec_fn <- ledgr_test_fn_probe(fns, mark = lapply(fnm, function(id) list(where = mark_table[[id]]$fn,
      after = mark_table[[id]]$stmt, id = id)), .env = env)
  }
  err <- tryCatch({ fx(); NULL }, error = function(e) e)
  n <- stats::setNames(integer(length(ids)), ids)
  for (id in fold) n[[id]] <- ledgr_test_probe_site_count(rec_fold, id)
  for (id in fnm) n[[id]] <- ledgr_test_probe_site_count(rec_fn, id)
  list(n = n, err = err)
}

# --- fixtures -----------------------------------------------------------------------

run_seq <- 0L
pw_id <- function() { run_seq <<- run_seq + 1L; sprintf("pw-%03d", run_seq) }
pw_close <- function(x) { if (inherits(x, "ledgr_backtest")) close(x); invisible(TRUE) }
pw_days <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * (0:7)
pw_bars <- do.call(rbind, lapply(c("AAA", "BBB"), function(id) {
  cl <- if (id == "AAA") 10 + 0:7 else 20 - 0:7 / 2
  data.frame(ts_utc = pw_days, instrument_id = id, open = cl, high = cl + 1, low = cl - 1, close = cl, volume = 1000)
}))
snap_plain <- ledgr_snapshot_from_df(pw_bars, db_path = file.path(work, "plain.duckdb"))
# Opens holding 4 BBB; buys 5 AAA, adds 3 (the general lot kernel), closes
# the opening BBB lot exactly (the simple lot path), then sells 6 AAA and
# buys 3 BBB.
strat_plain <- function(ctx, params) {
  t <- ctx$hold()
  if (ctx$ts_utc == "2020-01-02T16:00:00Z") t[["AAA"]] <- 5
  if (ctx$ts_utc == "2020-01-03T16:00:00Z") t[["AAA"]] <- 8
  if (ctx$ts_utc == "2020-01-04T16:00:00Z") t[["BBB"]] <- 0
  if (ctx$ts_utc == "2020-01-05T16:00:00Z") { t[["AAA"]] <- 2; t[["BBB"]] <- 3 }
  t
}
pw_opening <- function() ledgr_opening(cash = 1000, positions = c(BBB = 4), cost_basis = c(BBB = 20))
exp_plain <- ledgr_experiment(snap_plain, strat_plain, opening = pw_opening(), cost_model = ledgr_cost_zero())
exp_risk <- ledgr_experiment(snap_plain, strat_plain, opening = pw_opening(), cost_model = ledgr_cost_zero(),
                             risk_chain = ledgr_risk_chain(ledgr_risk_max_weight(0.5)))
grid <- ledgr_grid_named(a = list(strategy = list(k = 1L)))
pw_div <- function(cash) ledgr_facts_equity_corporate_actions(data.frame(fact_id = "d1", subtype = "ordinary_cash_dividend",
  parent_instrument_id = "AAA", entitlement_time = terminal_outcome_day(2L), effective_time = terminal_outcome_day(3L),
  knowledge_time = terminal_outcome_day(1L) - 3600, complete = TRUE, provenance_tier = "snapshot_bound",
  gross_cash_per_parent_unit = cash, gross_cash_validated = TRUE, recipient_identity_validated = FALSE,
  recipient_quantity_validated = FALSE, source = "placement_witness", stringsAsFactors = FALSE))
strat_div <- function(ctx, params) {
  t <- ctx$hold()
  if (ctx$ts_utc == "2020-01-02T16:00:00Z") t[["BBB"]] <- 3
  if (ctx$ts_utc == "2020-01-03T16:00:00Z") t[["AAA"]] <- 4
  if (ctx$ts_utc == "2020-01-04T16:00:00Z") t[["BBB"]] <- 1
  t
}
snap_div <- terminal_outcome_snapshot(list(AAA = 100 + 0:5, BBB = 50 + 0:5), corporate = pw_div(0.5))
snap_ovf <- terminal_outcome_snapshot(list(AAA = 100 + 0:5, BBB = 50 + 0:5), corporate = pw_div(1e308))
snap_term <- terminal_outcome_snapshot(list(AAA = c(100, 102, 103)), lifetime = terminal_outcome_lifetime("AAA", 2L, "bankruptcy"))
snap_acq <- terminal_outcome_snapshot(list(AAA = c(100, 90, 91)), lifetime = terminal_outcome_lifetime("AAA", 2L, "acquired"),
                                      corporate = terminal_outcome_acquisition("AAA", 2L))
pol_acq <- ledgr_corporate_actions(held_terminal_position = c(acquired = "write_off", default = "write_off"))

pw_fill <- list(side = 1L, qty = 2, price = 10, fee = 0, cash_delta = -20, position_delta = 2,
                exec_ts = as.numeric(as.POSIXct("2020-01-02 09:30:00", tz = "UTC")))
pw_writer_handler <- list(write_run_diagnostics = function(d) invisible(TRUE), diagnostic_keep = NULL)
pw_exec_provider <- function(member_names = NULL, reasons = c("", "")) list(execution_view = function(ts, ids) {
  nm <- member_names %||% ids
  list(member = stats::setNames(rep(TRUE, length(ids)), nm), restricted = stats::setNames(nzchar(reasons), ids),
       reasons = stats::setNames(reasons, ids))
})
# The provider adapter's arguments on a marked run, captured once.
captured <- new.env()
local({
  orig <- ns$ledgr_carrier_provider_view
  testthat::local_mocked_bindings(ledgr_carrier_provider_view = function(view, valuation) {
    if (is.null(captured$view)) { captured$view <- view; captured$valuation <- valuation }
    orig(view, valuation)
  }, .package = "ledgr")
  pw_close(ledgr_run(terminal_outcome_experiment(snap_div, strategy = strat_div, positions = c(AAA = 2)), run_id = pw_id()))
})
if (is.null(captured$view) || length(captured$view$axis) < 2L) stop("no provider view captured", call. = FALSE)

FX <- list(
  plain = function() pw_close(ledgr_run(exp_plain, run_id = pw_id())),
  risk = function() pw_close(ledgr_run(exp_risk, run_id = pw_id())),
  sweep = function() ledgr_sweep(exp_plain, grid, seed = 1L, workers = 1L, stop_on_error = TRUE,
                                 retain = ledgr_sweep_retention(returns = "completed", trades = "closed")),
  spot = function() ledgr_sweep(exp_plain, grid, seed = 1L, workers = 1L, stop_on_error = TRUE, compiled_accounting_model = "spot_fifo"),
  div = function() pw_close(ledgr_run(terminal_outcome_experiment(snap_div, strategy = strat_div, positions = c(AAA = 2)), run_id = pw_id())),
  ovf = function() pw_close(ledgr_run(terminal_outcome_experiment(snap_ovf, strategy = strat_div, positions = c(AAA = 10)), run_id = pw_id())),
  term = function() pw_close(ledgr_run(terminal_outcome_experiment(snap_term), run_id = pw_id())),
  acq = function() pw_close(ledgr_run(terminal_outcome_experiment(snap_acq, policy = pol_acq), run_id = pw_id())),
  # Direct fixtures on the owner (named violating inputs).
  payload_seq0 = function() ns$ledgr_fill_event_payload("pw", pw_fill, 1L, "AAA", 0L),
  payload_both = function() list(ns$ledgr_fill_event_payload("pw", pw_fill, integer(), character(), 1L),
                                 ns$ledgr_fill_event_payload("pw", pw_fill, 1L, "AAA", 1L)),
  install_int = function() {
    fs <- list2env(list(positions = c(1, 2), position_facts = NULL), parent = emptyenv())
    ns$ledgr_carrier_settlement_install(fs, list(cash = 100, positions = c(1L, 2L), lot_state = NULL), NULL)
    fs$positions
  },
  install_dbl = function() {
    fs <- list2env(list(positions = c(1, 2), position_facts = NULL), parent = emptyenv())
    ns$ledgr_carrier_settlement_install(fs, list(cash = 100, positions = c(1, 3), lot_state = NULL), NULL)
    fs$positions
  },
  provider_renamed = function() {
    v <- captured$view
    names(v$member) <- paste0(names(v$member), "_renamed")
    ns$ledgr_carrier_provider_view(v, captured$valuation)
  },
  provider_ok = function() ns$ledgr_carrier_provider_view(captured$view, captured$valuation),
  writer_permuted = function() {
    w <- ns$ledgr_columnar_diagnostic_writer("pw", pw_writer_handler, chunk_rows = 4L)
    f <- ns$ledgr_availability_diagnostic_columns(1L)
    w$append_block(f[rev(names(f))])
    w$drain()
  },
  writer_implicit = function() {
    w <- ns$ledgr_columnar_diagnostic_writer("pw", pw_writer_handler, chunk_rows = 4L)
    # No drain: draining implicit rows without a codec writer fails later,
    # outside the assertion this fixture witnesses.
    w$append_implicit(list(n = 1L))
  },
  writer_chunk0 = function() ns$ledgr_columnar_diagnostic_writer("pw", pw_writer_handler, chunk_rows = 0L),
  exec_view_renamed = function() ns$ledgr_carrier_execution_view(pw_exec_provider(member_names = c("BBB", "AAA")),
                                                                 as.numeric(pw_days[[2L]]), c("AAA", "BBB")),
  exec_view_token = function() ns$ledgr_carrier_execution_view(pw_exec_provider(reasons = c("pw_not_a_plan_reason", "")),
                                                               as.numeric(pw_days[[2L]]), c("AAA", "BBB")),
  # On complete planes no sizing helper can skip (every close is finite and
  # positive), and the strategy preflight refuses a strategy that writes the
  # pulse notes: the state fixture writes the skip note a helper writes for
  # an unsized instrument into P2's notes on pulse 3, from a pass-through of
  # the evidence check P2 calls just before the assertion; the targets and
  # every retained rule are unchanged.
  sizing_skip = function() {
    orig <- ns$ledgr_validate_sizing_evidence
    testthat::local_mocked_bindings(ledgr_validate_sizing_evidence = function(...) {
      if (identical(get0("i", envir = parent.frame(), inherits = FALSE), 3L)) {
        notes <- get("pulse_notes", envir = parent.frame())
        notes$sizing_skipped <- "AAA"
      }
      orig(...)
    }, .package = "ledgr")
    pw_close(ledgr_run(exp_plain, run_id = pw_id()))
  },
  # The simple lot path's result differs from the general kernel's (an
  # attribute only): no input reaches it, the kernels agree by design.
  lot_paths_differ = function() {
    orig <- ns$ledgr_lot_simple
    testthat::local_mocked_bindings(ledgr_lot_simple = function(book, input) {
      out <- orig(book, input)
      if (!is.null(out)) attr(out, "pw_marked") <- TRUE
      out
    }, .package = "ledgr")
    pw_close(ledgr_run(exp_plain, run_id = pw_id()))
  },
  # A fetched row outside the universe at a time off the axis (dropped by
  # the column match, so nothing else refuses).
  fetch_outside = function() {
    orig <- ns$ledgr_precompute_fetch_bars_frame
    testthat::local_mocked_bindings(ledgr_precompute_fetch_bars_frame = function(snapshot, universe, start, end) {
      rows <- orig(snapshot, universe, start, end)
      if (NROW(rows) == 0L) return(rows)
      extra <- rows[1L, , drop = FALSE]
      extra$instrument_id <- "PW_OUTSIDE"
      extra$ts_utc <- extra$ts_utc + 3600
      rbind(rows, extra)
    }, .package = "ledgr")
    pw_close(ledgr_run(exp_plain, run_id = pw_id()))
  },
  # Disjoint chunk columns make a second write unreachable by input: the
  # state fixture marks cell 1 (always written by this fixture's first
  # chunk) as already written, on a mutated copy of the installed owner.
  hydrate_rewrite = function() {
    ledgr_test_mutate("ledgr_hydrate", list(list(where = "ledgr_hydrate", old = quote(v <- planes$observed),
      new = list(quote(v <- planes$observed), quote(v[1L] <- TRUE)))))
    pw_close(ledgr_run(exp_plain, run_id = pw_id()))
  },
  bars_unclassed = function() ns$ledgr_history_substrate_bar_matrices(list(planes = list(close = matrix(1)), duplicate = FALSE,
                                                                             fetched = 1L), "AAA", pw_days[1L]),
  cost_two_fees = function() ns$ledgr_cost_model_resolve(1, 1, 10, list(list(kind = 2L, amount = c(1, 2))))
)

# --- the row specifications (call_placements.csv order) --------------------------------

S <- function(fx = NULL, viol = NULL, pred = NULL, effect = NULL) list(fx = fx, viol = viol, pred = pred %||% function(f) TRUE, effect = effect)
add_field <- function(a) { a[[1L]]$pw_extra <- 1; a }
SPEC <- list(
  list(kind = "dbg_call", sites = list(S("plain")), cclass = "ledgr_invalid_fill_intent",
       corrupt = function(a) { a[[1L]]$side <- as.double(a[[1L]]$side); a }),
  list(kind = "dbg_assert", sites = list(S("plain", "payload_seq0"))),
  list(kind = "dbg_call", sites = list(S("plain")), cclass = "ledgr_invalid_fill_intent",
       corrupt = function(a) { a[[1L]] <- a[[1L]] + 0.5; a }),
  list(kind = "dbg_call", sites = list(S("payload_both", pred = function(f) identical(get0("n", f, inherits = FALSE), 0L)),
                                       S("plain", pred = function(f) isTRUE(get0("n", f, inherits = FALSE) > 0L))),
       cclass = "ledgr_internal_error", corrupt = add_field),
  list(kind = "dbg_call", sites = list(S("plain")), cclass = "ledgr_internal_error", corrupt = add_field),
  list(kind = "prod_call", sites = list(S("div"))),
  list(kind = "dbg_assert", sites = list(S("div", "install_int"))),
  list(kind = "prod_effect", sites = list(S("div", effect = list(fx = "install_int", ok = function(v) is.double(v))))),
  list(kind = "prod_call", sites = list(S("term"))),
  list(kind = "prod_call", sites = list(S("plain")), cclass = "ledgr_config_non_finite",
       corrupt = function(a) { a[[1L]] <- Inf; a }),
  list(kind = "prod_call", sites = list(S("plain")), cclass = "ledgr_lot_state_invariant",
       corrupt = function(a) { a[[1L]]$lot_state <- list(pw_not_a_book = TRUE); a }),
  list(kind = "prod_call", sites = list(S("term")), cclass = "ledgr_lot_state_invariant",
       corrupt = function(a) { a$state_value$positions[] <- 0; a }),
  list(kind = "dbg_call", sites = list(S("plain")), cclass = "ledgr_lot_state_invariant",
       corrupt = function(a) { a$close_qty[[1L]] <- -1; a }),
  list(kind = "dbg_call", sites = list(S("plain")), cclass = "ledgr_lot_state_invariant",
       corrupt = function(a) { a[[1L]]$net_by_inst[[1L]] <- NA_real_; a }),
  list(kind = "dbg_call", sites = list(S("plain")), cclass = "ledgr_invalid_accounting_event",
       corrupt = function(a) { a[[1L]]$event_type[[1L]] <- "PW_BOGUS"; a }),
  list(kind = "dbg_call", sites = list(S("div")), cclass = "ledgr_invalid_accounting_event",
       corrupt = function(a) { a[[1L]]$event_type[[1L]] <- "PW_BOGUS"; a }),
  list(kind = "prod_refuse", sites = list(S("div", "ovf")), classes = c("ledgr_invalid_accounting_event", "ledgr_invalid_ledger_meta"),
       on_owner_only = TRUE),
  list(kind = "dbg_call", sites = list(S("sweep")), cclass = "ledgr_internal_error", corrupt = add_field),
  list(kind = "dbg_assert", sites = list(S("div", "provider_renamed"))),
  list(kind = "prod_effect", sites = list(S("div", effect = list(fx = "provider_ok", ok = function(v)
    is.null(names(v$member)) && !is.null(names(captured$view$member)))))),
  list(kind = "dbg_assert", sites = list(S("plain", "writer_permuted"))),
  list(kind = "dbg_assert", sites = list(S("plain", "writer_implicit"))),
  list(kind = "prod_refuse", sites = list(S("plain", "writer_chunk0"))),
  list(kind = "dbg_assert", sites = list(S("div", "exec_view_renamed"))),
  list(kind = "dbg_call", sites = list(S("div")), cclass = "ledgr_invalid_pulse_plan", corrupt = add_field),
  list(kind = "prod_refuse", sites = list(S("div", "exec_view_token"))),
  list(kind = "dbg_call", sites = list(S("plain")), cclass = "ledgr_invalid_pulse_plan",
       corrupt = function(a) { a[[1L]]$economic_event_kinds <- "FILL"; a }),
  list(kind = "dbg_call", sites = list(S("risk")), cclass = "ledgr_invalid_post_risk_targets",
       corrupt = function(a) { a[[1L]][[1L]] <- NA_real_; a }),
  list(kind = "dbg_assert", sites = list(S("plain", "sizing_skip"))),
  list(kind = "dbg_call", sites = list(S("div")), cclass = "ledgr_internal_error",
       corrupt = function(a) { a[[3L]] <- a[[3L]] + 1; a }),
  list(kind = "dbg_call", sites = list(S("acq"), S("term")), cclass = "ledgr_internal_error", in_target = FALSE,
       corrupt = function(a) { a[[2L]]$cash <- a[[2L]]$cash + 1; a }),
  list(kind = "dbg_call", sites = list(S("acq", pred = function(f) !exists("inactive", envir = f, inherits = FALSE)),
                                       S("term", pred = function(f) exists("inactive", envir = f, inherits = FALSE))),
       cclass = "ledgr_internal_error", corrupt = function(a) { a[[3L]] <- a[[3L]] + 1; a }),
  list(kind = "dbg_assert", sites = list(S("plain", "lot_paths_differ"))),
  list(kind = "dbg_assert", sites = list(S("plain", "fetch_outside"), S("plain", "hydrate_rewrite"))),
  list(kind = "dbg_assert", sites = list(S("plain", "bars_unclassed"))),
  list(kind = "dbg_call", sites = list(S("plain")), cclass = "ledgr_invalid_pulse_plan",
       corrupt = function(a) { a[[1L]]$economic_event_kinds <- integer(); a }),
  list(kind = "dbg_call", sites = list(S("spot")), cclass = "ledgr_compiled_spot_fifo_unavailable",
       corrupt = function(a) { a[[1L]] <- c(a[[1L]], "DIVIDEND"); a }),
  list(kind = "dbg_assert", sites = list(S("plain", "cost_two_fees")))
)
if (length(SPEC) != nrow(placements)) stop(sprintf("%d specifications for %d placement rows", length(SPEC), nrow(placements)), call. = FALSE)
# The reach run of a violating fixture would conflict with its own mutation.
no_reach_viol <- c("hydrate_rewrite")

# Sites with their templates, frame predicates and marks.
SITES <- list()
setup_problems <- character()
for (r in seq_len(nrow(placements))) {
  p <- placements[r, ]
  sp <- SPEC[[r]]
  scope <- pw_scope(p$owner)
  occ <- if (is.null(scope)) list() else pw_occurrences(scope, p$target, p$literal)
  want <- as.integer(p$expected_sites)
  if (length(occ) != want || length(sp$sites) != want) {
    setup_problems <- c(setup_problems, sprintf("row %d: %d site(s) in the installed owner, %d specified, %d expected",
                                                r, length(occ), length(sp$sites), want))
  }
  for (k in seq_len(min(length(occ), length(sp$sites)))) {
    s <- sp$sites[[k]]
    SITES[[length(SITES) + 1L]] <- c(s, list(row = r, site = k, key = sprintf("r%02d.s%d", r, k), owner = p$owner,
      target = p$target, literal = p$literal, branch = p$branch, kind = sp$kind, template = strip(occ[[k]]$call),
      marks = pw_site_marks(p$owner, occ[[k]]), classes = sp$classes %||% pw_class_of(occ[[k]]$call, p$target),
      message = if (sp$kind %in% c("dbg_assert", "prod_refuse")) pw_message_of(occ[[k]]$call, p$target, p$literal),
      corrupt = sp$corrupt, cclass = sp$cclass, in_target = sp$in_target %||% TRUE, on_owner_only = isTRUE(sp$on_owner_only)))
  }
}
names(SITES) <- vapply(SITES, function(s) s$key, "")
fn_target <- function(s) !(s$target %in% c("rlang::abort", "stop", "sprintf", "as.numeric", "unname"))

# --- running the witnesses ------------------------------------------------------------

# Count runs: one per fixture, every function-target site using it wrapped.
pw_count_runs <- function(sites) {
  fxs <- unique(c(unlist(lapply(sites, function(s) if (fn_target(s)) s$fx)),
                  unlist(lapply(sites, function(s) if (fn_target(s) && identical(s$kind, "prod_refuse")) s$viol))))
  out <- list()
  for (f in fxs) {
    use <- Filter(function(s) fn_target(s) && (identical(s$fx, f) || (identical(s$kind, "prod_refuse") && identical(s$viol, f))), sites)
    wrap <- list()
    for (s in use) wrap[[s$target]] <- c(wrap[[s$target]], list(s))
    stack <- Filter(function(s) identical(s$kind, "prod_refuse") && identical(s$viol, f), sites)
    out[[f]] <- pw_exec(FX[[f]], wrap = wrap, stack = stack)
  }
  out
}
pw_reach_runs <- function(sites) {
  fxs <- unique(c(unlist(lapply(sites, function(s) s$fx)), unlist(lapply(sites, function(s) s$viol)),
                  unlist(lapply(sites, function(s) s$effect$fx))))
  fxs <- setdiff(fxs, no_reach_viol)
  out <- list()
  for (f in fxs) {
    ids <- unlist(lapply(Filter(function(s) f %in% c(s$fx, s$viol, s$effect$fx), sites), function(s) unname(s$marks)))
    out[[f]] <- pw_reach_exec(FX[[f]], ids)
  }
  out
}
pw_reached <- function(rr, s, f) {
  if (is.null(f) || is.null(rr[[f]]) || length(s$marks) == 0L) return(list(ok = FALSE, text = "no marks"))
  n <- rr[[f]]$n[unname(s$marks)]
  list(ok = any(n > 0L), text = paste(sprintf("%s=%d", names(s$marks), n), collapse = ";"),
       err = rr[[f]]$err)
}

# One site's verdict in this mode. `cr`: count runs; `rr`: reach runs (NULL
# for a control, which judges behaviour only); `extra`: the site's own
# corrupt or violating run.
pw_verdict <- function(s, cr, rr, extra) {
  reasons <- character()
  reach <- if (is.null(rr)) list(ok = NA, text = "not run (control)") else pw_reached(rr, s, s$fx)
  if (!is.null(rr) && !isTRUE(reach$ok)) reasons <- c(reasons, "site not reached")
  if (!is.null(rr) && !is.null(reach$err) && !identical(s$kind, "prod_refuse")) reasons <- c(reasons, paste("reach run error:", pw_err_text(reach$err)))
  count <- NA_integer_
  total <- NA_integer_
  refusal <- ""
  if (fn_target(s) && !is.null(cr[[s$fx]])) {
    run <- cr[[s$fx]]
    count <- pw_count(run, s$key)
    total <- pw_total(run, s$target)
    if (!is.null(run$err)) reasons <- c(reasons, paste("unrelated error:", pw_err_text(run$err)))
  }
  if (identical(s$kind, "dbg_call")) {
    if (!DBG && !identical(count, 0L)) reasons <- c(reasons, sprintf("debug off: %s call(s) at the site", count))
    if (DBG && !isTRUE(count > 0L)) reasons <- c(reasons, "debug on: no call at the site")
    x <- extra
    if (!DBG) {
      refusal <- if (is.null(x$err)) "none" else pw_err_text(x$err)
      if (!is.null(x$err)) reasons <- c(reasons, paste("debug off: corrupted run refused:", refusal))
      if (x$corrupted > 0L) reasons <- c(reasons, "debug off: a site call was corrupted")
    } else {
      ref <- pw_refusal(x, s$key, s$cclass, need_stack = s$in_target)
      refusal <- sprintf("corrupted %d; %s", x$corrupted, ref$detail)
      if (x$corrupted == 0L) reasons <- c(reasons, "debug on: no site call to corrupt")
      if (!ref$ok) reasons <- c(reasons, paste("debug on:", ref$detail))
    }
  } else if (identical(s$kind, "dbg_assert")) {
    x <- extra
    # The count: the assertion's refusal calls attributed to the site in the
    # violating run (abort sites through the rlang::abort pass-through, stop
    # sites by their signal).
    count <- pw_count(x, s$key) + if (identical(s$target, "stop")) pw_signals(x, s$key) else 0L
    if (DBG) {
      ref <- pw_refusal(x, s$key, s$classes, s$message)
      refusal <- ref$detail
      if (!ref$ok) reasons <- c(reasons, paste("debug on:", ref$detail))
      if (count == 0L) reasons <- c(reasons, "debug on: the assertion did not run at the site")
    } else {
      refusal <- if (is.null(x$err)) "none" else pw_err_text(x$err)
      if (!is.null(x$err)) reasons <- c(reasons, paste("debug off: the violating fixture refused:", refusal))
      if (count > 0L || pw_signals(x, s$key) > 0L) reasons <- c(reasons, "debug off: refused at the assertion")
    }
  } else if (identical(s$kind, "prod_call")) {
    if (!isTRUE(count > 0L)) reasons <- c(reasons, "no call at the site")
    if (!is.null(s$corrupt)) {
      ref <- pw_refusal(extra, s$key, s$cclass, need_stack = s$in_target)
      refusal <- sprintf("corrupted %d; %s", extra$corrupted, ref$detail)
      if (extra$corrupted == 0L || !ref$ok) reasons <- c(reasons, paste("conditional refusal:", ref$detail))
    }
  } else if (identical(s$kind, "prod_refuse")) {
    x <- extra
    owner_only <- DBG && s$on_owner_only
    ref <- if (owner_only) pw_refusal(x, paste0(s$key, ".owner"), s$classes, s$message) else pw_refusal(x, s$key, s$classes, s$message)
    refusal <- ref$detail
    if (!ref$ok) reasons <- c(reasons, ref$detail)
    if (fn_target(s)) {
      vc <- pw_count(cr[[s$viol]], s$key)
      count <- vc
      total <- pw_total(cr[[s$viol]], s$target)
      if (!DBG && !isTRUE(vc > 0L)) reasons <- c(reasons, "debug off: the refusal did not run at the site")
    } else {
      count <- pw_count(x, s$key)
      if (count == 0L) reasons <- c(reasons, "the refusal did not run at the site")
    }
  } else if (identical(s$kind, "prod_effect")) {
    eff <- extra
    refusal <- if (is.null(eff$err)) sprintf("effect %s", eff$ok) else pw_err_text(eff$err)
    if (!DBG) {
      er <- if (is.null(rr)) list(ok = NA) else pw_reached(rr, s, s$effect$fx)
      if (!is.null(rr) && !isTRUE(er$ok)) reasons <- c(reasons, "debug off: the effect fixture did not reach the site")
      if (!isTRUE(eff$ok)) reasons <- c(reasons, "debug off: effect not observed")
    }
  }
  list(reached = reach$ok, reach_marks = reach$text, count = count, count_total = total, refusal = refusal,
       verdict = if (length(reasons)) "fail" else "pass", reason = paste(reasons, collapse = " | "))
}
# The site's own extra run.
pw_extra <- function(s) {
  if (identical(s$kind, "dbg_call") || (identical(s$kind, "prod_call") && !is.null(s$corrupt))) {
    return(pw_exec(FX[[s$fx]], corrupt = list(target = s$target, sites = list(s), fn = s$corrupt), stack = list(s)))
  }
  if (identical(s$kind, "dbg_assert")) return(pw_exec(FX[[s$viol]], stack = list(s)))
  if (identical(s$kind, "prod_refuse")) {
    st <- list(s)
    if (s$on_owner_only) {
      # The owner frame anywhere on the stack (debug on: the validator raises
      # the same refusal from inside the owner).
      o <- s
      o$key <- paste0(s$key, ".owner")
      o$template <- NULL
      st <- c(st, list(o))
    }
    return(pw_exec(FX[[s$viol]], stack = st))
  }
  if (identical(s$kind, "prod_effect")) {
    v <- tryCatch(list(value = FX[[s$effect$fx]](), err = NULL), error = function(e) list(value = NULL, err = e))
    return(list(ok = if (is.null(v$err)) isTRUE(s$effect$ok(v$value)) else FALSE, err = v$err))
  }
  NULL
}
pw_site_row <- function(s, v, fixture_text) {
  data.frame(mode = mode_label, observed_debug = DBG, row = s$row, owner = s$owner, target = s$target, literal = s$literal,
    branch = s$branch, kind = s$kind, site = s$site, fixture = fixture_text, reached = v$reached, reach_marks = v$reach_marks,
    count = v$count, count_total = v$count_total, refusal = v$refusal, verdict = v$verdict, reason = v$reason,
    stringsAsFactors = FALSE)
}
pw_fixture_text <- function(s) paste(c(s$fx, s$viol, s$effect$fx), collapse = "+")

t0 <- Sys.time()
cat("count runs\n")
CR <- pw_count_runs(SITES)
cat("reach runs\n")
RR <- pw_reach_runs(SITES)
cat("site runs\n")
rows <- list()
for (s in SITES) {
  v <- pw_verdict(s, CR, RR, pw_extra(s))
  rows[[length(rows) + 1L]] <- pw_site_row(s, v, pw_fixture_text(s))
}
for (p in setup_problems) {
  rows[[length(rows) + 1L]] <- data.frame(mode = mode_label, observed_debug = DBG, row = NA_integer_, owner = "", target = "",
    literal = "", branch = "", kind = "setup", site = NA_integer_, fixture = "", reached = NA, reach_marks = "", count = NA_integer_,
    count_total = NA_integer_, refusal = "", verdict = "fail", reason = p, stringsAsFactors = FALSE)
}

# --- the merged lot-input family (behaviour_witnessed.csv) -------------------------------

# Shape/type/distinct-position cases satisfy the economic rules; economic
# cases break one. Both refuse with one message; the refusing call tells
# the debug block (its local invalid()) from the production rule
# (ledgr_invalid_input()), each called from ledgr_lot_input's own frame.
lot_fill <- ns$.ledgr_lot_fill
lot_cases <- list(
  shape_duplicate_position = list(pos = c(1L, 1L), side = c(1L, 1L), qty = c(1, 1), price = c(10, 10), fee = 0, family = "shape"),
  type_integer_quantity = list(pos = 1L, side = 1L, qty = 1L, price = 10, fee = 0, family = "shape"),
  shape_side_length = list(pos = c(1L, 2L), side = 1L, qty = c(1, 1), price = c(10, 10), fee = 0, family = "shape"),
  economic_zero_quantity = list(pos = 1L, side = 1L, qty = 0, price = 10, fee = 0, family = "economic"),
  economic_negative_fee = list(pos = 1L, side = 1L, qty = 1, price = 10, fee = -1, family = "economic"),
  economic_zero_price = list(pos = 1L, side = 1L, qty = 1, price = 0, fee = 0, family = "economic"),
  valid = list(pos = 1L, side = 1L, qty = 1, price = 10, fee = 0, family = "valid")
)
lot_sites <- list(
  list(key = "debug_block", owner = "ledgr_lot_input", target = "scan", template = quote(invalid()), pred = function(f) TRUE),
  list(key = "production", owner = "ledgr_lot_input", target = "scan", template = quote(ledgr_invalid_input()), pred = function(f) TRUE))
lot_msg <- "Invalid fill input for lot accounting."
for (nm in names(lot_cases)) {
  cs <- lot_cases[[nm]]
  x <- pw_exec(function() ns$ledgr_lot_input(lot_fill, cs$pos, cs$side, cs$qty, cs$price, cs$fee), stack = lot_sites)
  by <- unique(unlist(lapply(x$signals, function(g) g$hits)))
  refused <- !is.null(x$err) && inherits(x$err, "ledgr_invalid_lot_fill") && identical(conditionMessage(x$err), lot_msg)
  want <- switch(cs$family,
    shape = if (DBG) "debug_block" else "none",
    economic = if (DBG) "debug_block" else "production",
    valid = "none")
  got <- if (is.null(x$err)) "none" else if (refused && length(by) == 1L) by else paste("other:", pw_err_text(x$err), paste(by, collapse = ","))
  rows[[length(rows) + 1L]] <- data.frame(mode = mode_label, observed_debug = DBG, row = NA_integer_, owner = "ledgr_lot_input",
    target = "(merged lot input)", literal = lot_msg, branch = paste0("family:", cs$family), kind = "lot_input_family", site = NA_integer_,
    fixture = nm, reached = TRUE, reach_marks = "direct call", count = NA_integer_, count_total = NA_integer_,
    refusal = got, verdict = if (identical(got, want)) "pass" else "fail",
    reason = if (identical(got, want)) "" else sprintf("expected %s", want), stringsAsFactors = FALSE)
}
fam_missing <- setdiff(families$site_id, "R/lot-accounting.R::ledgr_lot_input#1")
for (f in fam_missing) {
  rows[[length(rows) + 1L]] <- data.frame(mode = mode_label, observed_debug = DBG, row = NA_integer_, owner = f, target = "",
    literal = "", branch = "", kind = "family_missing", site = NA_integer_, fixture = "", reached = NA, reach_marks = "",
    count = NA_integer_, count_total = NA_integer_, refusal = "", verdict = "fail", reason = "assertion family without a witness",
    stringsAsFactors = FALSE)
}
witness <- do.call(rbind, rows)
utils::write.csv(witness, file.path(out, sprintf("witness_%s.csv", mode_label)), row.names = FALSE)
cat(sprintf("witness: %d rows, %d pass, %d fail (%.0f s)\n", nrow(witness), sum(witness$verdict == "pass"),
            sum(witness$verdict != "pass"), as.numeric(difftime(Sys.time(), t0, units = "secs"))))

# --- controls --------------------------------------------------------------------------

# Each control mutates or mocks installed bindings for one block and reruns
# the named sites' behaviour witness (counts and refusals; reach is not
# rerun). `expect`: the modes in which the witness must reject it.
mut <- function(name, where, old, new) function(env) ledgr_test_mutate(name, list(list(where = where, old = old, new = new)), .env = env)
mock <- function(...) { m <- list(...); function(env) do.call(testthat::local_mocked_bindings, c(m, list(.package = "ledgr", .env = env))) }
payload_check <- quote(if (.ledgr_debug && n > 0L) ledgr_fill_input_check(fill, i))
recon_call <- quote(ledgr_fold_reconciliation_check(recon[[2L]], recon[[6L]], recon[[5L]], recon[[3L]], recon[[4L]], recon[[1L]]))
CONTROLS <- list(
  list(id = "K1_unused_nested_owner", shape = "nested/unused owner (re-review 2 P2)", key = "r01.s1", expect = TRUE,
       apply = mut("ledgr_fill_event_payload", "ledgr_fill_event_payload", payload_check,
                   bquote(unused <- function() .(payload_check)))),
  list(id = "K2_nested_owner_settle", shape = "nested owner: the installer called from another closure named settle (re-review 2 P2)",
       key = "r06.s1", expect = c(FALSE, TRUE),
       apply = mut("ledgr_fold_envelope_plain", "settle", quote(ledgr_carrier_settlement_install(fs, value, projection_idx[[i]])),
                   list(quote(other <- function() { settle <- function(fs, value, b) ledgr_carrier_settlement_install(fs, value, b); settle }),
                        quote(other()(fs, value, projection_idx[[i]]))))),
  list(id = "K3_negated_branch_production", shape = "negated branch on a production row (re-review 2 P2)", key = "r10.s1", expect = FALSE,
       apply = mut("ledgr_fold_envelope_plain", "p5_commit", recon_call, bquote(if (!.ledgr_debug) NULL else .(recon_call)))),
  list(id = "K4_negated_branch_debug", shape = "negated branch on a debug row (re-review 2 P2)", key = "r01.s1", expect = c(FALSE, TRUE),
       apply = mut("ledgr_fill_event_payload", "ledgr_fill_event_payload", payload_check,
                   quote(if (!.ledgr_debug && n > 0L) ledgr_fill_input_check(fill, i)))),
  list(id = "K5a_reassigned_alias_applied", shape = "reassigned alias (re-review 2 P2)", key = "r13.s1", expect = FALSE,
       apply = mut("ledgr_lot_general", "ledgr_lot_general", quote(debug <- .ledgr_debug),
                   list(quote(debug <- .ledgr_debug), quote(debug <- TRUE)))),
  list(id = "K5b_reassigned_alias_book", shape = "reassigned alias (re-review 2 P2)", key = "r14.s1", expect = FALSE,
       apply = mut("ledgr_lot_general", "ledgr_lot_general", quote(debug <- .ledgr_debug),
                   list(quote(debug <- .ledgr_debug), quote(debug <- TRUE)))),
  list(id = "K6a_shadowed_flag_validator", shape = "locally shadowed flag (re-review 2 P2)", key = "r16.s1", expect = FALSE,
       apply = mut("ledgr_facts_accept", "ledgr_facts_accept", quote(if (is.null(rows) || nrow(rows) == 0L) return(invisible(TRUE))),
                   list(quote(if (is.null(rows) || nrow(rows) == 0L) return(invisible(TRUE))), quote(.ledgr_debug <- TRUE)))),
  list(id = "K6b_shadowed_flag_production_refusal", shape = "locally shadowed flag (re-review 2 P2)", key = "r17.s1", expect = FALSE,
       apply = mut("ledgr_facts_accept", "ledgr_facts_accept", quote(if (is.null(rows) || nrow(rows) == 0L) return(invisible(TRUE))),
                   list(quote(if (is.null(rows) || nrow(rows) == 0L) return(invisible(TRUE))), quote(.ledgr_debug <- TRUE)))),
  list(id = "K7_missing_site", shape = "missing site coverage: the epoch assertion removed", key = "r03.s1", expect = TRUE,
       apply = mut("ledgr_fill_event_payload", "ledgr_fill_event_payload",
                   quote(if (.ledgr_debug) {
                     ledgr_assert_whole_second_utc(.POSIXct(fill$exec_ts[i], tz = "UTC"),
                       label = "`fill_intent$ts_exec_utc`", class = "ledgr_invalid_fill_intent")
                   }), quote(NULL))),
  list(id = "K8a_unrelated_error_count", shape = "unrelated error in a count fixture", key = "r05.s1", expect = c(FALSE, TRUE),
       apply = mock(ledgr_fold_reconciliation_check = function(...) rlang::abort("placement witness: unrelated", class = "pw_unrelated_error"))),
  list(id = "K8b_unrelated_error_refusal", shape = "unrelated error in a refusal fixture (same message, other class)", key = "r17.s1",
       expect = c(FALSE, TRUE),
       apply = mock(ledgr_accounting_event_error = function(message, class = "x") rlang::abort(message, class = "pw_unrelated_error"))),
  list(id = "K9a_call_from_another_owner", shape = "the validator called from another closure of the owner", key = "r01.s1", expect = TRUE,
       apply = function(env) ledgr_test_mutate("ledgr_fill_event_payload", list(list(where = "ledgr_fill_event_payload", old = payload_check,
         new = list(quote(chk <- function() ledgr_fill_input_check(fill, i)), quote(if (.ledgr_debug && n > 0L) chk())))), .env = env)),
  list(id = "K9b_call_at_another_site", shape = "the empty-block publication check removed; the written block's remains", key = "r04.s1",
       expect = TRUE,
       apply = mut("ledgr_fill_event_payload", "ledgr_fill_event_payload",
                   quote(return(if (.ledgr_debug) ledgr_carrier_new(x, "publication", NA_integer_) else x)), quote(return(x))))
)
# The same control path on the unmutated bindings, for every site a control
# names: each must pass in both modes, so a rejection above is the
# mutation's.
for (key in unique(vapply(CONTROLS, function(ctl) ctl$key, ""))) {
  CONTROLS[[length(CONTROLS) + 1L]] <- list(id = paste0("K0_pristine_", key), shape = "none (the unmutated installed bindings)",
    key = key, expect = logical(), pristine = TRUE, apply = function(env) invisible(NULL))
}
crows <- list()
for (ctl in CONTROLS) {
  s <- SITES[[ctl$key]]
  res <- local({
    env <- environment()
    ctl$apply(env)
    cr <- pw_count_runs(list(s))
    pw_verdict(s, cr, NULL, pw_extra(s))
  })
  expect <- DBG %in% ctl$expect
  rejected <- identical(res$verdict, "fail")
  result <- if (isTRUE(ctl$pristine)) {
    if (rejected) "PRISTINE REJECTED" else "ok"
  } else if (!expect || rejected) "ok" else "NOT REJECTED"
  crows[[length(crows) + 1L]] <- data.frame(control = ctl$id, shape = ctl$shape, mode = mode_label, observed_debug = DBG,
    row = s$row, owner = s$owner, target = s$target, site = s$site, expected_reject = expect, rejected = rejected,
    count = res$count, count_total = res$count_total, refusal = res$refusal, witness_reason = res$reason,
    result = result, stringsAsFactors = FALSE)
}
controls <- do.call(rbind, crows)
utils::write.csv(controls, file.path(out, sprintf("controls_%s.csv", mode_label)), row.names = FALSE)
cat(sprintf("controls: %d, informative %d, rejected %d, not rejected %d\n", nrow(controls), sum(controls$expected_reject),
            sum(controls$expected_reject & controls$rejected), sum(controls$result != "ok")))
ok <- all(witness$verdict == "pass") && all(controls$result == "ok")
quit(status = if (ok) 0L else 1L)
