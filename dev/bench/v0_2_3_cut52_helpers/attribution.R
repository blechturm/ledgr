# WS90. Attribution on fresh installed arms, separate from the timing gate.
# Rscript --vanilla attribution.R cell profile|counts output.csv
argv <- commandArgs(TRUE)
stopifnot(length(argv) == 3L, argv[2] %in% c("profile", "counts"), !file.exists(argv[3]))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
lib <- dirname(getNamespaceInfo(ns, "path"))
pin <- readLines(file.path(lib, "timing_arm.txt"))[1]
stopifnot(is.null(ledgr:::ledgr_parallel_ledgr_source_path()), nchar(pin) == 40L, Sys.getenv("LEDGR_INTERNAL_DEBUG") == "0")
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])))
protocol <- file.path(here, "../timing/protocols/cut52-helpers-1")
matrix <- read.csv(file.path(protocol, "matrix.csv"))
i <- match(argv[1], matrix$cell)
stopifnot(i %in% seq_len(nrow(matrix)))
parts <- strsplit(matrix$args[i], ";", fixed = TRUE)[[1]]
args <- as.list(setNames(sub(".*=", "", parts), sub("=.*", "", parts)))
w <- new.env()
sys.source(file.path(protocol, "workloads.R"), envir = w)
wd <- tempfile()
stopifnot(dir.create(wd))

# Mark just the measured expression in a disposable copy. The fold clock
# measures inner(), whereas every other clock measures the operation switch.
fold <- args$op == "fold"
markers <- 0L
mark <- function(e) {
  if (!is.call(e)) return(e)
  if (if (fold) identical(e, quote(inner(execution, output_handler))) else
      identical(e[[1]], quote(switch)) && identical(e[[2]], quote(op)) &&
      "preflight" %in% names(e) && identical(e$preflight, quote(ledgr_strategy_preflight(cut52_plain)))) {
    markers <<- markers + 1L
    return(substitute(ws90_measured(expr), list(expr = e)))
  }
  # Missing switch alternatives and function formals are left intact.
  if (!identical(e[[1]], quote(switch)))
    for (j in seq_along(e)[-1L]) if (is.call(e[[j]])) e[[j]] <- mark(e[[j]])
  e
}
body(w$cut52) <- mark(body(w$cut52))
stopifnot(markers == 1L)
n <- 0L
inside <- FALSE
w$ws90_measured <- function(expr) {
  n <<- n + 1L
  inside <<- TRUE
  on.exit(inside <<- FALSE)
  force(expr)
}
# For two-worker cells, sample each daemon from submission to collection.
# Keep startup and staging visible in the parent and out of worker totals.
workers <- argv[2] == "profile" && args$op == "sweep2"
if (workers) {
  send <- get("ledgr_parallel_mirai_everywhere_expr", ns)
  observe <- function(expr) {
    replies <- send(expr, workers = 2L)[]
    stopifnot(length(replies) == 2L, all(vapply(replies, identical, TRUE, TRUE)))
  }
  begin <- substitute({
    stopifnot(identical(getNamespaceInfo("ledgr", "path"), package_path))
    utils::Rprof(file.path(folder, paste0("daemon-", Sys.getpid())), interval = .01,
                 gc.profiling = TRUE, append = TRUE)
    TRUE
  }, list(folder = wd, package_path = getNamespaceInfo(ns, "path")))
  invisible(trace("ledgr_sweep_eval_candidate_tasks_parallel", where = ns, print = FALSE,
    tracer = function() observe(begin), exit = function() observe(quote({utils::Rprof(NULL); TRUE}))))
}
if (argv[2] == "counts") {
  targets <- c("call_strategy_fn","strategy_preflight","strategy_source_info","strategy_register","register_strategy_fn",
    "function_fingerprint","strategy_spec","strategy_prepare_definition","strategy_tier1_package",
    "strategy_admit","strategy_check","strategy_requirements","strategy_verify_providers",
    "strategy_parse_definition","strategy_identity","strategy_recover","strategy_evidence",
    "strategy_build","strategy_digest","strategy_prepare_signal","signal_settings","strategy_definition",
    "strategy_extract_fetch","strategy_signature","strategy_schedule_inner","candidate_strategy_check",
    "snapshot_info","snapshot_ensure_verified","snapshot_hash","snapshot_connection",
    "strategy_provenance","store_assert_current","store_read_markers","run_store_open",
    "sweep_storage_candidate_rows","sweep_storage_json","sweep_storage_validate_candidate_identity",
    "sweep_storage_validate_risk_identity","sweep_reconstruct","sweep_reconstruct_risk_identity",
    "sweep_provenance","sweep_candidate_execution","parallel_worker_setup",
    "walk_forward_candidate_key","candidate_reproduction_key","promotion_identity_check",
    "candidate_summary_record","run_completion_validate","bar_axis","availability_session_source",
    "deparse_one","json_read_nested","json_read_config","snapshot_ensure_sealed","recovery_input","prove_source","run_completion_read","store_append",
    "run_equity_prefix_read","recover_run","replay_valued_prefix","repair_equity","rebuild_derived_state",
    "check_publication_config","publish_status","strategy_run_evidence","run_source_row",
    "strategy_schedule_from_record","derived_state_dense_close_map","derived_state_availability_marks",
    "run_equity_prefix_expected","reconstructed_state")
  targets <- intersect(paste0("ledgr_", targets), ls(ns, all.names = TRUE))
  counts <- setNames(integer(length(targets)), targets)
  for (name in targets) {
    hook <- substitute(if (inside) counts[label] <<- counts[label] + 1L, list(label = name))
    invisible(trace(name, hook, where = ns, print = FALSE))
  }
} else {
  raw <- tempfile()
  Rprof(raw, interval = .01, gc.profiling = TRUE)
}
result <- w$cut52(args, wd)
if (argv[2] == "profile") Rprof(NULL)
stopifnot(n == as.integer(args$n), identical(result$work, readLines(file.path(here, "work.txt"))[i]))
if (argv[2] == "counts") {
  data <- data.frame(stage = "measured", fn = c("batches", names(counts)), value = c(n, counts))
} else {
  lines <- readLines(raw)
  stopifnot(grepl("sample.interval=10000", lines[1], fixed = TRUE))
  lines <- lines[grepl('"ws90_measured"', lines, fixed = TRUE)]
  stopifnot(length(lines) > 0L)
  stacks <- strsplit(gsub('"', '', trimws(lines), fixed = TRUE), " ", fixed = TRUE)
  classify <- function(s, daemon = FALSE) {
    if (!daemon) s <- head(s, match("ws90_measured", s) - 1L)
    s <- sub("^ledgr:::{0,1}", "", s)
    if (fold) s[s == "inner"] <- "ledgr_fold_envelope"
    # The lean envelope has local p1_value through p5_commit functions.
    k <- grep("^p[1-5]_|^e_advance$|^loop_(expand|validate|layout|publish)$|^ledgr_fold_stage_|^ledgr_fold_envelope", s)[1L]
    stage <- if (is.na(k)) "outside_fold" else s[k]
    if (daemon) stage <- paste0("worker/", stage)
    if (!is.na(k)) s <- head(s, k)
    fn <- unique(grep("^ledgr_|^(fit_blocks|conditional|solve.default|cov|solve|dbGetQuery|dbExecute|dbAppendTable|dbFetch|fn|pulse_context|feature_fn|schedule_fn|settle|<GC>)$", s, value = TRUE))
    data.frame(stage = stage, fn = c("samples", fn))
  }
  d <- do.call(rbind, lapply(stacks, classify))
  if (workers) {
    paths <- list.files(wd, "^daemon-", full.names = TRUE)
    stopifnot(length(paths) >= 2L)
    samples <- unlist(lapply(paths, readLines), use.names = FALSE)
    samples <- samples[startsWith(samples, '"')]
    stopifnot(length(samples) > 0L)
    stacks <- strsplit(gsub('"', '', trimws(samples), fixed = TRUE), " ", fixed = TRUE)
    d <- rbind(d, do.call(rbind, lapply(stacks, classify, daemon = TRUE)))
  }
  data <- aggregate(list(value = rep(1L, nrow(d))), d, sum)
}
write.csv(data.frame(cell = argv[1], pin = pin, mode = argv[2], data), argv[3], row.names = FALSE)
cat("MATCH", argv[1], argv[2], n, result$work, "\n")
