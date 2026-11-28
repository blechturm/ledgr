# Hashed-frame witness on the installed package (interface 19.12; Cut 20
# decision 5, LDG-3241; rehosted at the switch by LDG-3292 for LDG-3287's
# last acceptance item). Every part observes an installed build in fresh
# processes; nothing here loads a source tree.
#
# A. The installed-package proof (installed_envelope_probe.R, one process per
#    fault and debug mode, crossover_3x40): the compiled body is bytecode
#    compiled from body(ledgr_fold_envelope_plain) (constant pool and
#    disassembly against a fresh compile; an edited body differs); no
#    compile() and no envelope cmpfun() at namespace load or during the fold;
#    debug off: no plain entry and a hashed body frame below the seat's;
#    debug on: one plain entry per fold in an unhashed frame; the six-call
#    scan of the plain body's top level is empty; no topLevelEnvironment
#    workaround. Discriminating faults on the installed bindings: the seat
#    ignoring the flag (debug on), an unhashed frame (debug off), stale
#    compiled code (both), a compile at fold entry (debug off), top-level
#    sys.call() in five spellings (both), and a control (base::sys.call()
#    inside a function the body defines) that fails nothing. The scan's own
#    cases (scan_cases.csv) are checked first, as before.
# B. The adapter (hashed_frame_adapter.R): the installed compiled body in its
#    hashed frame with the debug assertions on, on crossover_3x40,
#    s2_sizing_rebalance and s3_freeze_exit: identical tables to the plain
#    function's in the same process (pass); its fault (an equity record one
#    row past its rows, in the compiled code only) refused by the retained
#    equity-carrier assertion on each workload (fault), and not by it with
#    debug off (fault_production).
# C. Semantics probe (cut review R4): a plain function against the same body
#    compiled in the package's form (a local frame below the function's
#    environment) and evaluated in a hashed child of a seat's frame, on
#    on.exit() (several, conditional, during unwinding), early and normal
#    returns, <<- from stage closures, stop() and rlang::abort() at the top
#    level and in a called function under calling and exiting handlers.
#    Return values, cleanup and signalling order and semantic condition
#    fields must be equal; top-level condition calls and caller inspection
#    are the expected differences (the call/frame-inspection exclusions).
#
#   Rscript hashed_frame_witness.R --lib=<installed switched library> --out=<dir>
#
# Writes scan_cases.csv, frame_checks.csv, adapter.csv and semantics.csv to
# <dir>; exits 1 unless every expectation holds.

here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(name) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (!length(hit)) stop("--", name, "= is required", call. = FALSE)
  sub(paste0("^--", name, "="), "", hit[[1L]])
}
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
out <- normalizePath(arg("out"), winslash = "/", mustWork = FALSE)
dir.create(out, recursive = TRUE, showWarnings = FALSE)
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
source(file.path(here, "installed_envelope_scan.R"))
`%||%` <- function(a, b) if (is.null(a)) b else a

# --- A. scan cases, then the installed-package proof per fault and mode ------
scan_spellings <- c(direct = "F()", qualified = "base::F()", internal = "base:::F()",
  parens = "(F)()", parens_qualified = "(base::F)()", double_parens = "((base:::F))()",
  braces = "{F}()", braces_last = "{1; F}()", string_head = "\"F\"()", string_qualified = "base::\"F\"()",
  in_assignment = "x <- F()", in_condition = "if (F()) 1", in_argument = "g(F())", in_head = "g(F())(1)",
  in_function_head = "({ F(); `function` })(NULL, 1)", in_function_head_qualified = "({ F(); base::`function` })(NULL, 1)",
  paren_operator = "(`(`)(F)()", paren_operator_qualified = "(base::`(`)(F)()", brace_operator_qualified = "(base::`{`)(1, F)()",
  selected_in_head = "(if (TRUE) F else identity)()", alias = "f <- F", as_value = "lapply(1, F)")
scan_controls <- c(nested = "g <- function() F()", nested_parens = "g <- function() (base::F)()",
  nested_called = "(function() F())()", in_formals = "g <- function(a = F()) a",
  nested_qualified_constructor = "base::`function`(as.pairlist(alist(a = )), quote(F()))",
  by_string_do_call = "do.call(\"F\", list())", by_string_get = "get(\"F\")()")
scan_cases <- do.call(rbind, lapply(forbidden, function(f) {
  run <- function(set, expected) do.call(rbind, lapply(names(set), function(k) {
    hits <- scan_body(str2lang(paste0("{", gsub("F", f, set[[k]], fixed = TRUE), "}")))
    data.frame(name = f, spelling = k, code = gsub("F", f, set[[k]], fixed = TRUE), hits = length(hits),
               expected = expected, stringsAsFactors = FALSE)
  }))
  rbind(run(scan_spellings, 1L), run(scan_controls, 0L))
}))
scan_cases$as_expected <- scan_cases$hits == scan_cases$expected
utils::write.csv(scan_cases, file.path(out, "scan_cases.csv"), row.names = FALSE)
cat(sprintf("A scan cases: %d names x %d spellings found, %d controls not found; %d of %d as expected -> %s\n",
            length(forbidden), length(scan_spellings), length(scan_controls), sum(scan_cases$as_expected), nrow(scan_cases),
            if (all(scan_cases$as_expected)) "as expected" else "NOT AS EXPECTED"))

# Which checks each fault must break, by debug setting (none: no check).
scan_fail <- list(off = "scan", on = "scan")
expect_fail <- list(none = list(off = character(), on = character()),
                    flag = list(off = character(), on = c("plain_entries", "frame_hashed")),
                    unhashed = list(off = "frame_hashed", on = character()),
                    stale_code = list(off = "bytecode", on = "bytecode"),
                    compile_at_entry = list(off = "no_compile_at_load_or_fold", on = character()),
                    syscall = scan_fail, syscall_qualified = scan_fail, syscall_parens = scan_fail,
                    syscall_function_head = scan_fail, syscall_paren_operator = scan_fail,
                    nested_control = list(off = character(), on = character()))
probe <- function(fault, mode) {
  rds <- file.path(out, sprintf("probe_%s_debug%s.rds", fault, mode))
  log <- file.path(out, sprintf("probe_%s_debug%s.log", fault, mode))
  status <- system2(rscript, c(file.path(here, "installed_envelope_probe.R"), paste0("--lib=", lib), paste0("--debug=", mode),
                               paste0("--fault=", fault), paste0("--out=", rds)), stdout = log, stderr = log)
  if (!identical(status, 0L) || !file.exists(rds)) {
    return(data.frame(fault = fault, debug = as.integer(mode), check = "probe_ran", ok = FALSE, expect_ok = TRUE,
                      plain_entries = NA_integer_, compile_form = NA_character_, stringsAsFactors = FALSE))
  }
  r <- readRDS(rds)
  data.frame(fault = fault, debug = as.integer(mode), check = names(r$checks), ok = unname(r$checks),
             expect_ok = !names(r$checks) %in% expect_fail[[fault]][[if (mode == "1") "on" else "off"]],
             plain_entries = r$plain_entries, compile_form = r$compile_form, stringsAsFactors = FALSE)
}
frame <- do.call(rbind, lapply(names(expect_fail), function(f) rbind(probe(f, "0"), probe(f, "1"))))
frame$as_expected <- frame$ok == frame$expect_ok
utils::write.csv(frame, file.path(out, "frame_checks.csv"), row.names = FALSE)
for (f in names(expect_fail)) for (d in 0:1) {
  r <- frame[frame$fault == f & frame$debug == d, ]
  failed <- r$check[!r$ok]
  cat(sprintf("A %-22s debug %d: %s -> %s\n", f, d,
              if (length(failed)) paste("fails", paste(failed, collapse = ",")) else "all checks pass",
              if (all(r$as_expected)) "as expected" else "NOT AS EXPECTED"))
}

# --- B. the adapter -----------------------------------------------------------
adapter_workloads <- "crossover_3x40,s2_sizing_rebalance,s3_freeze_exit"
adapter_run <- function(mode) {
  log <- file.path(out, paste0("adapter_", mode, ".log"))
  status <- system2(rscript, c(file.path(here, "hashed_frame_adapter.R"), paste0("--lib=", lib), paste0("--mode=", mode),
                               paste0("--workloads=", adapter_workloads), paste0("--out=", file.path(out, "adapter"))),
                    stdout = log, stderr = log)
  csv <- file.path(out, "adapter", paste0("adapter_", mode, ".csv"))
  r <- if (file.exists(csv)) utils::read.csv(csv, stringsAsFactors = FALSE) else
    data.frame(mode = mode, workload = NA, tables = NA, different = NA, escaped = NA, message = NA, adapter_entries = NA, as_expected = FALSE)
  r$exit <- status
  r$as_expected <- r$as_expected & identical(status, 0L)
  r
}
adapter <- do.call(rbind, lapply(c("pass", "fault", "fault_production"), adapter_run))
utils::write.csv(adapter, file.path(out, "adapter.csv"), row.names = FALSE)
for (i in seq_len(nrow(adapter))) cat(sprintf("B %-16s %-20s %s tables, %s different, adapter entries %s, %s -> %s\n",
  adapter$mode[[i]], adapter$workload[[i]], adapter$tables[[i]], adapter$different[[i]], adapter$adapter_entries[[i]],
  if (is.na(adapter$message[[i]])) "no refusal" else adapter$message[[i]], if (adapter$as_expected[[i]]) "as expected" else "NOT AS EXPECTED"))

# --- C. semantics probe ------------------------------------------------------
# The installed pattern on a toy body: compiled once for a local frame below
# the function's environment (the package's compile form), evaluated in a
# hashed child of the seat's frame.
hashed_of <- function(plain) {
  code <- compiler::compile(body(plain), env = new.env(parent = environment(plain)))
  f <- function(x, log) eval(code, new.env(hash = TRUE, parent = environment()))
  environment(f) <- list2env(list(code = code), parent = environment(plain))
  f
}
helper_stop <- function(msg) stop(msg)
helper_abort <- function(msg) rlang::abort(msg, class = "witness_error", detail = 7L)
helper_caller <- function() deparse(sys.call(-1L))[[1L]]
toy <- function(x, log) {
  push <- function(s) log$v <- c(log$v, s)
  on.exit(push("exit1"), add = TRUE)
  if (x$early) return("early")
  if (x$cond) on.exit(push("exit_cond"), add = TRUE)
  n <- 0L
  bump <- function() n <<- n + 1L          # a stage closure updating envelope state
  for (i in 1:3) bump()
  push(paste0("n=", n))
  if (identical(x$raise, "top_stop")) stop("top-level stop")
  if (identical(x$raise, "top_abort")) rlang::abort("top-level abort", class = "witness_error", detail = 7L)
  if (identical(x$raise, "helper_stop")) helper_stop("helper stop")
  if (identical(x$raise, "helper_abort")) helper_abort("helper abort")
  if (identical(x$raise, "caller")) return(helper_caller())
  on.exit(push("exit_last"), add = TRUE)
  paste0("done:", n)
}
toy_hashed <- hashed_of(toy)
call_text <- function(cnd) if (is.null(conditionCall(cnd))) "<none>" else deparse(conditionCall(cnd))[[1L]]
observe <- function(f, x, handler) {
  log <- new.env()
  log$v <- character()
  res <- switch(handler,
    none = tryCatch(list(value = f(x, log)), error = function(e) list(error = e)),
    exiting = tryCatch(list(value = f(x, log)), error = function(e) { log$v <- c(log$v, "exiting_handler"); list(error = e) }),
    calling = tryCatch(withCallingHandlers(list(value = f(x, log)),
                                            error = function(e) log$v <- c(log$v, "calling_handler")),
                       error = function(e) list(error = e)))
  e <- res$error
  list(value = if (is.null(e)) as.character(res$value) else "<error>",
       order = paste(log$v, collapse = ","),
       class = if (is.null(e)) "<none>" else paste(class(e), collapse = "/"),
       message = if (is.null(e)) "<none>" else conditionMessage(e),
       fields = if (is.null(e)) "<none>" else paste0("detail=", format(e$detail %||% NA)),
       call = if (is.null(e)) "<none>" else call_text(e))
}
cases <- list(
  normal = list(x = list(early = FALSE, cond = FALSE, raise = ""), handler = "none"),
  conditional_exit = list(x = list(early = FALSE, cond = TRUE, raise = ""), handler = "none"),
  early_after_on_exit = list(x = list(early = TRUE, cond = FALSE, raise = ""), handler = "none"),
  top_stop_exiting = list(x = list(early = FALSE, cond = TRUE, raise = "top_stop"), handler = "exiting"),
  top_stop_calling = list(x = list(early = FALSE, cond = TRUE, raise = "top_stop"), handler = "calling"),
  top_abort_exiting = list(x = list(early = FALSE, cond = TRUE, raise = "top_abort"), handler = "exiting"),
  top_abort_calling = list(x = list(early = FALSE, cond = TRUE, raise = "top_abort"), handler = "calling"),
  helper_stop_calling = list(x = list(early = FALSE, cond = TRUE, raise = "helper_stop"), handler = "calling"),
  helper_abort_exiting = list(x = list(early = FALSE, cond = TRUE, raise = "helper_abort"), handler = "exiting"),
  caller_inspection = list(x = list(early = FALSE, cond = FALSE, raise = "caller"), handler = "none")
)
expected_diff <- function(case, field) {
  (field == "call" && case %in% c("top_stop_exiting", "top_stop_calling", "top_abort_exiting", "top_abort_calling")) ||
    (field == "value" && case == "caller_inspection")
}
sem <- do.call(rbind, lapply(names(cases), function(k) {
  p <- observe(toy, cases[[k]]$x, cases[[k]]$handler)
  h <- observe(toy_hashed, cases[[k]]$x, cases[[k]]$handler)
  do.call(rbind, lapply(names(p), function(fld) data.frame(case = k, field = fld, plain = p[[fld]], hashed = h[[fld]],
    equal = identical(p[[fld]], h[[fld]]), expected_equal = !expected_diff(k, fld), stringsAsFactors = FALSE)))
}))
sem$as_expected <- sem$equal == sem$expected_equal
utils::write.csv(sem, file.path(out, "semantics.csv"), row.names = FALSE)
cat(sprintf("C %d cases, %d fields: %d equal, %d expected differences (%s); %s\n", length(cases), nrow(sem), sum(sem$equal),
            sum(!sem$expected_equal), paste(unique(sem$case[!sem$expected_equal]), collapse = ", "),
            if (all(sem$as_expected)) "as expected" else "NOT AS EXPECTED"))

ok <- all(scan_cases$as_expected) && all(frame$as_expected) && all(adapter$as_expected) && all(sem$as_expected)
cat(if (ok) "hashed-frame witness: PASS\n" else "hashed-frame witness: FAIL\n")
quit(status = if (ok) 0L else 1L)
