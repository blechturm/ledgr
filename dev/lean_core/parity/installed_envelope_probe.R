# Interface 19.12 on the installed package (Cut 28, LDG-3287's last
# acceptance item; LDG-3292 owns the proof): one fresh process, one debug
# mode, one registered fault, observed on the installed build only.
#
#   Rscript installed_envelope_probe.R --lib=<installed switched library> --debug=0|1
#     --fault=<name> --out=<rds>
#
# Observations:
# - compilation: compiler::compile() and compiler::cmpfun() are traced before
#   ledgr loads; every call is recorded with its phase (load, setup, proof,
#   fault, build, fold). No compile() call and no cmpfun() of the envelope
#   (seat, plain function or a function with its body) may happen at
#   namespace load or during the fold (JIT compilation of other closures is
#   counted and reported, not a failure);
# - bytecode: ledgr_fold_envelope_code is bytecode, its constant pool's first
#   entry (the compiled expression) is identical() to
#   body(ledgr_fold_envelope_plain), and its disassembly equals a fresh
#   compile of that body in the package's compile form
#   (ledgr_fold_envelope_compile() when the build has it, else compile(env =
#   the namespace)); a fresh compile of an edited body must differ (control);
# - dispatch and frame, on one ledgr_run() of crossover_3x40: trace()
#   pass-through counters on the seat (ledgr_fold_envelope) and on
#   ledgr_fold_envelope_plain, and the caller frame of the body's first
#   top-level call (ledgr_validate_execution_spec). Debug off: no plain
#   entry, and the body runs in a hashed environment whose parent is the
#   seat's frame. Debug on: one plain entry per fold, and the body runs in
#   the plain function's own (unhashed) frame;
# - scan: no mention of missing, sys.call, sys.function, match.call, nargs or
#   parent.frame at the plain body's top level (hashed_frame_witness.R's
#   rule, scan_body());
# - the development topLevelEnvironment workaround is gone: no namespace
#   function mentions topLevelEnvironment.
# Faults are applied to the installed bindings after load (the namespace
# bindings are replaced; the compiled body is kept coherent where the fault
# edits the plain body).

here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)[[1L]])
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
mode <- arg("debug")
fault <- arg("fault")
stopifnot(mode %in% c("0", "1"))
repo <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
source(file.path(here, "installed_envelope_scan.R"))

W <- new.env()
W$phase <- "start"
W$events <- list()
traced <- suppressMessages({
  trace("compile", quote(W$events[[length(W$events) + 1L]] <- list(phase = W$phase, what = "compile", e = e)),
        where = asNamespace("compiler"), print = FALSE)
  trace("cmpfun", quote(W$events[[length(W$events) + 1L]] <- list(phase = W$phase, what = "cmpfun", f = f)),
        where = asNamespace("compiler"), print = FALSE)
})

W$phase <- "load"
Sys.setenv(LEDGR_INTERNAL_DEBUG = mode)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
W$phase <- "setup"
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
stopifnot(identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/")))
debug <- get(".ledgr_debug", envir = ns)
stopifnot(identical(debug, mode == "1"))
fixture <- new.env()
sys.source(file.path(repo, "dev/spikes/r_floor/fixture.R"), envir = fixture)

swap <- function(name, value) {
  unlockBinding(name, ns)
  assign(name, value, envir = ns)
  lockBinding(name, ns)
}
compile_form <- if (exists("ledgr_fold_envelope_compile", envir = ns, inherits = FALSE)) "ledgr_fold_envelope_compile" else "compile(env = namespace)"
pkg_compile <- function(b) {
  if (exists("ledgr_fold_envelope_compile", envir = ns, inherits = FALSE)) ns$ledgr_fold_envelope_compile(b)
  else compiler::compile(b, env = environment(ns$ledgr_fold_envelope_plain))
}
# The plain body with `lines` inserted after its first statement.
edited_body <- function(lines) {
  b <- body(ns$ledgr_fold_envelope_plain)
  if (!identical(b[[2L]], quote(execution <- ledgr_validate_execution_spec(execution)))) {
    stop("edited_body: the plain body's first statement is ", paste(deparse(b[[2L]]), collapse = " "), call. = FALSE)
  }
  as.call(c(as.list(b)[1:2], lapply(lines, str2lang), as.list(b)[-(1:2)]))
}
with_plain_body <- function(b) {
  f <- ns$ledgr_fold_envelope_plain
  body(f) <- b
  swap("ledgr_fold_envelope_plain", f)
  swap("ledgr_fold_envelope_code", pkg_compile(b))
}
seat <- function(expr) {
  f <- function(execution, output_handler) NULL
  body(f) <- expr
  environment(f) <- ns
  f
}

# compiler::disassemble() dput()s its value; keep it quiet
disasm <- function(code) { d <- NULL; utils::capture.output(d <- compiler::disassemble(code)); d }
# --- the bytecode proof, on the installed bindings (before any fault) -------
W$phase <- "proof"
code0 <- ns$ledgr_fold_envelope_code
bytecode_of <- function(code) {
  plain_body <- body(ns$ledgr_fold_envelope_plain)
  d <- disasm(code)
  fresh <- disasm(pkg_compile(plain_body))
  control <- disasm(pkg_compile(edited_body("witness_control <- TRUE")))
  c(is_bytecode = identical(typeof(code), "bytecode"),
    source_is_plain_body = identical(d[[3L]][[1L]], plain_body),
    disassembly_equals_fresh_compile = identical(d, fresh),
    control_differs = !identical(d, control))
}
installed_bytecode <- bytecode_of(code0)
tle <- Filter(function(f) is.function(get(f, envir = ns)) && any(grepl("topLevelEnvironment", deparse(get(f, envir = ns)), fixed = TRUE)),
              ls(ns, all.names = TRUE))

# --- the fault ---------------------------------------------------------------
W$phase <- "fault"
scan_insert <- c(syscall = "sys.call()", syscall_qualified = "base::sys.call()", syscall_parens = "(base::sys.call)()",
                 syscall_function_head = "({ sys.call(); `function` })(NULL, 1)",
                 syscall_paren_operator = "(base::`(`)(sys.call)()",
                 nested_control = "witness_nested <- function() base::sys.call()")
if (identical(fault, "none")) {
} else if (identical(fault, "flag")) {
  swap("ledgr_fold_envelope", seat(quote(eval(ledgr_fold_envelope_code, new.env(hash = TRUE, parent = environment())))))
} else if (identical(fault, "unhashed")) {
  swap("ledgr_fold_envelope", seat(quote({
    if (.ledgr_debug) return(ledgr_fold_envelope_plain(execution, output_handler))
    eval(ledgr_fold_envelope_code, new.env(hash = FALSE, parent = environment()))
  })))
} else if (identical(fault, "stale_code")) {
  swap("ledgr_fold_envelope_code", pkg_compile(edited_body("witness_stale <- TRUE")))
} else if (identical(fault, "compile_at_entry")) {
  # the plain body as a constant (the observers trace the plain function below)
  swap("ledgr_fold_envelope", seat(bquote({
    if (.ledgr_debug) return(ledgr_fold_envelope_plain(execution, output_handler))
    eval(compiler::compile(quote(.(body(ns$ledgr_fold_envelope_plain))), env = new.env(parent = environment(ledgr_fold_envelope_plain))),
         new.env(hash = TRUE, parent = environment()))
  })))
} else if (fault %in% names(scan_insert)) {
  with_plain_body(edited_body(scan_insert[[fault]]))
} else stop("unknown fault: ", fault)

# --- observers (trace() pass-throughs) and one fold -------------------------
O <- new.env()
O$seat <- O$plain <- 0L
O$seat_frames <- O$plain_frames <- O$spec_callers <- list()
caller_of <- quote({
  fr <- environment()
  fs <- sys.frames()
  at <- which(vapply(fs, identical, NA, fr))[[1L]]
  O$spec_callers[[length(O$spec_callers) + 1L]] <- fs[[sys.parents()[[at]]]]
})
traced_ns <- suppressMessages({
  trace("ledgr_fold_envelope", quote({ O$seat <- O$seat + 1L; O$seat_frames[[length(O$seat_frames) + 1L]] <- environment() }),
        where = ns, print = FALSE)
  trace("ledgr_validate_execution_spec", caller_of, where = ns, print = FALSE)
})
# The plain function behind a pass-through counter (an S1-style mock): the
# installed plain function itself runs, unmodified, so its compiled stage
# closures stay compiled (a trace() would edit its body).
orig_plain <- ns$ledgr_fold_envelope_plain
pass_plain <- function(execution, output_handler) {
  O$plain <- O$plain + 1L
  orig_plain(execution, output_handler)
}
environment(pass_plain) <- list2env(list(O = O, orig_plain = orig_plain), parent = ns)
swap("ledgr_fold_envelope_plain", pass_plain)
W$phase <- "build"
db <- tempfile(fileext = ".duckdb")
ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(fixture$r_floor_fixture(3L, 40L)$bars, db_path = db,
  snapshot_id = "crossover_3x40", price_basis = "split_adjusted"))
snapshot <- ledgr::ledgr_snapshot_open(db, "crossover_3x40", verify = TRUE)
strategy <- fixture$r_floor_transition
environment(strategy) <- ns
exp <- ledgr::ledgr_experiment(snapshot, strategy,
  features = ledgr::ledgr_feature_map(
    fast = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
    slow = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L)),
  opening = ledgr::ledgr_opening(cash = 1e7), cost_model = ledgr::ledgr_cost_zero(),
  risk_chain = ledgr::ledgr_risk_none(), asset_state = list(above = FALSE, usable = FALSE))
W$phase <- "fold"
bt <- suppressWarnings(ledgr::ledgr_run(exp, run_id = "witness", seed = 20260530L))
W$phase <- "after"
fills <- nrow(ledgr::ledgr_results(bt, what = "fills"))
close(bt)
ledgr::ledgr_snapshot_close(snapshot)
for (f in c("ledgr_fold_envelope", "ledgr_validate_execution_spec")) suppressMessages(untrace(f, where = ns))
swap("ledgr_fold_envelope_plain", orig_plain)
# The compiler observation ends here (the checks below would JIT-compile
# their own closures into it).
invisible(suppressMessages({
  untrace("compile", where = asNamespace("compiler"))
  untrace("cmpfun", where = asNamespace("compiler"))
}))
events <- W$events

# --- checks ------------------------------------------------------------------
seat_frame <- if (length(O$seat_frames)) O$seat_frames[[1L]]
# The body's frame: the caller of its first top-level call. Debug off: a
# child of the seat's frame. Debug on: the installed plain function's own
# call frame (a closure frame whose enclosure is the plain function's
# environment, binding the two formals itself).
plain_call_frame <- function(fr) identical(parent.env(fr), environment(orig_plain)) &&
  exists("output_handler", envir = fr, inherits = FALSE) && exists("execution", envir = fr, inherits = FALSE)
body_frames <- Filter(function(fr) (!is.null(seat_frame) && identical(parent.env(fr), seat_frame)) || plain_call_frame(fr),
                      O$spec_callers)
body_frame <- if (length(body_frames) == 1L) body_frames[[1L]]
frame_ok <- !is.null(body_frame) && if (debug) {
  plain_call_frame(body_frame) && is.null(env.profile(body_frame))
} else {
  identical(parent.env(body_frame), seat_frame) && !is.null(env.profile(body_frame))
}
plain_body <- body(get("ledgr_fold_envelope_plain", envir = ns))
is_envelope <- function(ev) {
  if (identical(ev$what, "compile")) return(TRUE)   # any explicit compile() counts
  f <- ev$f
  is.function(f) && (identical(body(f), plain_body) || identical(body(f), body(ns$ledgr_fold_envelope)) ||
                       identical(f, ns$ledgr_fold_envelope_plain))
}
phases <- vapply(events, `[[`, "", "phase")
whats <- vapply(events, `[[`, "", "what")
in_scope <- phases %in% c("load", "fold")
env_hits <- vapply(events, is_envelope, logical(1))
fault_bytecode <- bytecode_of(ns$ledgr_fold_envelope_code)
checks <- c(fold_entered = O$seat == 1L && fills > 0L,
            plain_entries = O$plain == if (debug) 1L else 0L,
            frame_hashed = frame_ok,
            bytecode = all(fault_bytecode),
            no_compile_at_load_or_fold = !any(in_scope & env_hits),
            scan = length(scan_body(body(ns$ledgr_fold_envelope_plain))) == 0L,
            no_toplevel_workaround = length(tle) == 0L)
res <- list(fault = fault, debug = debug, origin = origin, compile_form = compile_form,
            installed_bytecode = installed_bytecode, fault_bytecode = fault_bytecode, checks = checks,
            seat_entries = O$seat, plain_entries = O$plain, fills = fills,
            body_frame_hashed = if (!is.null(body_frame)) !is.null(env.profile(body_frame)) else NA,
            compile_events = data.frame(phase = phases, what = whats, envelope = env_hits,
              target = vapply(events, function(ev) substr(paste(deparse(if (identical(ev$what, "compile")) ev$e else ev$f)[1:2],
                                                                  collapse = " "), 1L, 90L), ""), stringsAsFactors = FALSE),
            toplevel_workaround_functions = tle)
saveRDS(res, arg("out"))
cat(sprintf("fault %s, debug %s (%s): %s; compile events load %d / fold %d (envelope %d), JIT cmpfun in fold %d\n", fault, mode,
            compile_form, paste(names(checks), ifelse(checks, "ok", "FAIL"), sep = "=", collapse = " "),
            sum(phases == "load"), sum(phases == "fold"), sum(in_scope & env_hits), sum(phases == "fold" & whats == "cmpfun")))
