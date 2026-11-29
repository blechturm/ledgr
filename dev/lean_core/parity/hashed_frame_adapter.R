# Test-only adapter on the installed package (interface 19.12, "Proof of the
# hashed form with assertions on"; rehosted at the switch by LDG-3292). It
# replaces the installed seat, for this process only, by one that evaluates
# the installed compiled body (ledgr_fold_envelope_code, compiled when the
# package was installed; not recompiled here) in the same hashed child of
# its frame as the production seat, whatever the debug flag, and replaces
# ledgr_fold_envelope_plain by a refusal, so a run that reached the plain
# function instead of the compiled body fails. Run with debug on, the
# retained debug assertions execute inside the compiled hashed body.
#
#   Rscript hashed_frame_adapter.R --lib=<installed switched library> --mode=<mode>
#     --workloads=<id,...> --out=<dir>
#
# Modes (each a fresh process):
#   pass             debug on: the workloads run twice in this process, first
#                    with production dispatch (debug on: the plain function),
#                    then through the adapter; every table must be identical,
#                    the adapter must enter once per fold and the plain
#                    function never.
#   fault            debug on: the adapter evaluates a compiled copy of the
#                    installed plain body with one fault, the fold's equity
#                    record claiming one row more than it holds (n = n_eq +
#                    1L); its retained debug assertion (ledgr_carrier_new,
#                    LR-17) must refuse each workload with its own message.
#   fault_production debug off: the production seat evaluates the same faulty
#                    compiled body; the debug-only assertion must not fire
#                    (the control: detection is the assertion's; the run then
#                    fails later on a production refusal of the corrupt record).
# The workloads are oracle_candidate.R's (sourced, with its arguments set
# here); each run's tables are its gate/<workload>_lean.rds.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
argv <- commandArgs(TRUE)
arg <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), argv, value = TRUE)[[1L]])
adapter_lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
adapter_mode <- arg("mode")
stopifnot(adapter_mode %in% c("pass", "fault", "fault_production"))
adapter_out <- normalizePath(arg("out"), winslash = "/", mustWork = FALSE)
dir.create(adapter_out, recursive = TRUE, showWarnings = FALSE)
adapter_workloads <- arg("workloads")
Sys.setenv(LEDGR_INTERNAL_DEBUG = if (adapter_mode == "fault_production") "0" else "1")
.libPaths(c(adapter_lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
stopifnot(identical(normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"), normalizePath(file.path(adapter_lib, "ledgr"), winslash = "/")))
debug <- get(".ledgr_debug", envir = ns)
stopifnot(identical(debug, adapter_mode != "fault_production"), identical(typeof(ns$ledgr_fold_envelope_code), "bytecode"))
base_args <- commandArgs(FALSE)
run_candidate <- function(dir) {
  # oracle_candidate.R reads its arguments through commandArgs(): a global
  # stand-in gives it this run's, for the duration of the source.
  args <- c(paste0("--lib=", adapter_lib), paste0("--out=", dir), paste0("--workloads=", adapter_workloads))
  keep <- base_args[!grepl("^--args$|^--(lib|mode|workloads|out)=", base_args)]
  keep[startsWith(keep, "--file=")] <- paste0("--file=", file.path(here, "hashed_frame_adapter.R"))
  wd <- getwd()
  on.exit(setwd(wd), add = TRUE)
  assign("commandArgs", function(trailingOnly = FALSE) if (trailingOnly) args else c(keep, "--args", args), envir = globalenv())
  on.exit(rm("commandArgs", envir = globalenv()), add = TRUE)
  source(file.path(here, "oracle_candidate.R"), local = globalenv())
  ids <- strsplit(adapter_workloads, ",")[[1L]]
  stats::setNames(lapply(ids, function(id) readRDS(file.path(dir, "gate", paste0(id, "_lean.rds")))), ids)
}
swap <- function(name, value) {
  unlockBinding(name, ns)
  assign(name, value, envir = ns)
  lockBinding(name, ns)
}
.hfw <- new.env()
.hfw$adapter <- 0L
install_adapter <- function() {
  seat <- function(execution, output_handler) {
    .hfw$adapter <- .hfw$adapter + 1L
    eval(ledgr_fold_envelope_code, new.env(hash = TRUE, parent = environment()))
  }
  environment(seat) <- ns
  swap("ledgr_fold_envelope", seat)
  stub <- function(execution, output_handler) stop("hashed-frame adapter: the plain envelope was called", call. = FALSE)
  environment(stub) <- ns
  swap("ledgr_fold_envelope_plain", stub)
}
# The fault (hashed_frame_adapter_fault.R): the equity record one row past
# its rows, in a compiled copy of the installed plain body.
source(file.path(here, "hashed_frame_adapter_fault.R"))
signal <- adapter_fault_signal
# A run refusal is recorded in the run_conditions table (collect_open); an
# escaped error, as oracle_candidate.R records it.
escaped_message <- function(v) {
  if (!is.null(v$escaped)) return(v$escaped$error$message)
  rc <- v$run$run_conditions
  if (NROW(rc) && any(rc$kind == "error")) rc$message[rc$kind == "error"][[1L]] else NA_character_
}
adapter_rows <- list()
if (adapter_mode == "pass") {
  plain <- run_candidate(file.path(adapter_out, "plain"))
  install_adapter()
  hashed <- run_candidate(file.path(adapter_out, "adapter"))
  for (id in names(plain)) {
    a <- plain[[id]]; b <- hashed[[id]]
    tabs <- union(unlist(lapply(names(a), function(p) paste(p, names(a[[p]]), sep = "/"))),
                  unlist(lapply(names(b), function(p) paste(p, names(b[[p]]), sep = "/"))))
    same <- vapply(tabs, function(t) { s <- strsplit(t, "/", fixed = TRUE)[[1L]]; identical(a[[s[[1L]]]][[s[[2L]]]], b[[s[[1L]]]][[s[[2L]]]]) },
                   logical(1))
    adapter_rows[[id]] <- data.frame(mode = adapter_mode, workload = id, tables = length(tabs), different = sum(!same),
                             escaped = !is.null(b$escaped) || !is.null(a$escaped), message = c(escaped_message(b), escaped_message(a))[[1L]],
                             stringsAsFactors = FALSE)
  }
} else {
  faulty <- adapter_faulty_code(ns)   # from the installed plain body, before the adapter replaces it
  if (adapter_mode == "fault") install_adapter()
  swap("ledgr_fold_envelope_code", faulty)
  got <- run_candidate(file.path(adapter_out, adapter_mode))
  for (id in names(got)) {
    adapter_rows[[id]] <- data.frame(mode = adapter_mode, workload = id, tables = length(got[[id]]), different = NA_integer_,
                             escaped = !is.null(got[[id]]$escaped), message = escaped_message(got[[id]]), stringsAsFactors = FALSE)
  }
}
adapter_res <- do.call(rbind, adapter_rows)
adapter_res$adapter_entries <- .hfw$adapter
adapter_res$as_expected <- switch(adapter_mode,
  pass = adapter_res$different == 0L & !adapter_res$escaped & is.na(adapter_res$message) & .hfw$adapter == nrow(adapter_res),
  fault = adapter_res$message %in% signal & .hfw$adapter == nrow(adapter_res),
  fault_production = !is.na(adapter_res$message) & !(adapter_res$message %in% signal) & .hfw$adapter == 0L)
utils::write.csv(adapter_res, file.path(adapter_out, paste0("adapter_", adapter_mode, ".csv")), row.names = FALSE)
print(adapter_res, row.names = FALSE)
quit(save = "no", status = if (all(adapter_res$as_expected)) 0L else 1L)
