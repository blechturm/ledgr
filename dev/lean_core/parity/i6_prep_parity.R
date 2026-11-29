# LDG-3292 item 6, preparation family: prep_parity.R (LDG-3216) rehosted on
# the installed switched package. One capture, one hydration chunk width,
# one debug mode (LEDGR_INTERNAL_DEBUG, observed in the namespace and
# recorded), optionally one registered hydration mutation.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript i6_prep_parity.R --lib=<candidate library>
#     --capture=<capture.rds> --pinlive=<capture>_pinlive.rds --snapshots=<dir>
#     --source=<R/history-prepare.R of the installed build> --chunk=<n|run>
#     --out=<csv> [--mutation=<name>] [--private]
#
# What moved (name map, evidence/ldg3287/name_map.csv): the lean preparation
# is the package's (lean_prepare_bars -> ledgr_prepare_bars, lean_hydrate ->
# ledgr_hydrate, lean_prep -> .ledgr_prep, the lean ledgr_history_substrate
# override deleted: the package constructor takes the hydrated planes). The
# candidate is the installed package itself; the pin side is the recorded
# capture (pin 7f65733f) and, for the two live checks, the pin's own process
# (i6_prep_pin.R). The capture's snapshot store is the candidate's rebuild
# (i6_prep_snapshots.R; same snapshot_hash), copied for this process.
#
# Checks as prep_parity.R: axis, hydrate_rows, substrate (without
# history_memo and feature_projection), duplicate_refused, features,
# projection, reader_columns, reader_views, history_read, history_frame,
# history_matrix. Two checks are not run: packet and reader_packets read the
# per-pulse bar packet (ledgr_history_substrate_bar_packet and the fold
# reader's bars() closure), which holistic A H5 deleted (Cut 28 decision 9,
# LDG-3290); they are reported with status `retired_mechanism` and their
# record counts (no disposition row in ldg3285/dispositions.csv covers them).
#
# Mutations (prep_parity.R's, the same lines, now in R/history-prepare.R):
# the installed build's source file is parsed, each of its functions shown
# identical (body and formals) to the installed binding, the one line
# replaced, and the changed function assigned into the namespace.
local({
  argv <- commandArgs(TRUE)
  a <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  assign("pa", list(lib = normalizePath(a("lib"), winslash = "/", mustWork = TRUE), capture = a("capture"),
                    pinlive = a("pinlive"), snapshots = a("snapshots"), source = a("source"), chunk = a("chunk", "run"),
                    out = a("out"), mutation = a("mutation", "none"), private = "--private" %in% argv), globalenv())
})
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
.libPaths(c(pa$lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(pa$lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
debug <- isTRUE(get(".ledgr_debug", envir = ns))
cat(sprintf("candidate %s, observed debug %s, capture %s, chunk %s, mutation %s\n", origin, debug,
            basename(pa$capture), pa$chunk, pa$mutation))
for (f in c("capture.R", "compare.R", "replay.R")) sys.source(file.path(here, "..", "recorder", f), envir = globalenv())
`%||%` <- function(a, b) if (is.null(a)) b else a

rebind <- function(name, value) {
  old <- get(name, envir = ns)
  unlockBinding(name, ns); assign(name, value, envir = ns); lockBinding(name, ns)
  function() { unlockBinding(name, ns); assign(name, old, envir = ns); lockBinding(name, ns) }
}
# The installed source, shown to be the installed functions.
src <- readLines(pa$source, warn = FALSE)
src_fns <- function(lines) {
  e <- new.env(parent = ns)
  eval(parse(text = lines, keep.source = FALSE), envir = e)
  nms <- Filter(function(n) is.function(e[[n]]), ls(e, all.names = TRUE))
  # Each function's environment is the namespace, as installed (so it reads
  # the namespace's .ledgr_prep, not the parsed file's copy).
  stats::setNames(lapply(nms, function(n) { f <- e[[n]]; environment(f) <- ns; f }), nms)
}
same_fn <- function(f, g) identical(body(f), body(g)) && identical(formals(f), formals(g))
installed_src <- src_fns(src)
src_ok <- all(vapply(names(installed_src), function(n) same_fn(installed_src[[n]], get(n, envir = ns)), logical(1L)))
if (!src_ok) stop("the --source file does not parse to the installed functions", call. = FALSE)
mutations <- list(
  chunk_edge_bar_dropped = c("    keep <- !is.na(c)", "    keep <- !is.na(c) & !(c == 1L & c0 > 1L)"),
  chunk_edge_bar_fetched_twice = c("    to <- if (c1 == t) end else axis[[c1 + 1L]] - 1", "    to <- if (c1 == t) end else axis[[c1 + 1L]]"),
  duplicate_within_chunk_not_refused = c("    if (anyDuplicated(lin)) duplicate <- TRUE", "    if (FALSE) duplicate <- TRUE"),
  axis_last_session_dropped = c("  as.POSIXct(rows$ts_utc, tz = \"UTC\")", "  utils::head(as.POSIXct(rows$ts_utc, tz = \"UTC\"), -1L)"))
mutated <- character()
if (!identical(pa$mutation, "none")) {
  mu <- mutations[[pa$mutation]] %||% stop("unknown mutation ", pa$mutation, call. = FALSE)
  hit <- which(src == mu[[1L]])
  if (length(hit) != 1L) stop("mutation ", pa$mutation, " matches ", length(hit), " lines", call. = FALSE)
  msrc <- src; msrc[hit] <- mu[[2L]]
  changed <- src_fns(msrc)
  for (n in names(changed)) if (!same_fn(changed[[n]], installed_src[[n]])) { rebind(n, changed[[n]]); mutated <- c(mutated, n) }
  if (length(mutated) != 1L) stop("mutation ", pa$mutation, " changed ", length(mutated), " functions", call. = FALSE)
}
assign("chunk", if (identical(pa$chunk, "run")) NULL else as.integer(pa$chunk), envir = get(".ledgr_prep", envir = ns))
fn <- function(name) get(name, envir = ns, mode = "function")

cap <- lc_read_capture(pa$capture)
live <- readRDS(pa$pinlive)
recs <- split(seq_along(cap$records), vapply(cap$records, `[[`, "", "boundary"))
input <- function(i) lc_part(lc_thaw(cap$records[[i]]$input, cap$store), "arg:")
output <- function(i) lc_thaw(cap$records[[i]]$output, cap$store)$value
cmp <- function(x, y) lc_compare(x, y, character())
rows <- list()
note <- function(check, n, diffs, status = "checked") {
  bad <- Filter(Negate(is.null), diffs)
  rows[[length(rows) + 1L]] <<- data.frame(check = check, status = status, n = n,
    pass = if (identical(status, "checked")) n - length(bad) else NA_integer_,
    first_difference = if (length(bad) && !pa$private) bad[[1L]] else "", stringsAsFactors = FALSE)
}
refusal <- function(expr) tryCatch({ expr; "no refusal" }, error = function(e) list(class = class(e), message = conditionMessage(e)))
t0 <- proc.time()[["elapsed"]]
finish <- function() {
  res <- do.call(rbind, rows)
  res <- cbind(workload = sub("[.]rds$", "", basename(pa$capture)), chunk = pa$chunk, debug = as.integer(debug),
               mutation = pa$mutation, mutated = paste(mutated, collapse = ";"), res,
               seconds = round(proc.time()[["elapsed"]] - t0, 1), stringsAsFactors = FALSE)
  utils::write.csv(res, pa$out, row.names = FALSE)
  print(res[, c("check", "status", "n", "pass", "first_difference")], right = FALSE)
  checked <- res$status == "checked"
  quit(save = "no", status = if (any(res$pass[checked] < res$n[checked])) 1L else 0L)
}

h <- input(recs$hydrate[[1L]])
s <- input(recs$substrate[[1L]])
pin_frame <- output(recs$hydrate[[1L]])
# The candidate's rebuild of the captured snapshot, a private copy.
db <- tempfile(fileext = ".duckdb")
if (!file.copy(file.path(pa$snapshots, paste0(sub("[.]rds$", "", basename(pa$capture)), ".duckdb")), db)) stop("snapshot copy failed", call. = FALSE)
snapshot <- ledgr::ledgr_snapshot_open(db, h$snapshot$snapshot_id, verify = TRUE)
if (!identical(fn("ledgr_precompute_snapshot_meta")(snapshot)$snapshot_hash, s$snapshot_hash)) stop("rebuilt snapshot hash differs", call. = FALSE)
prepare <- function() fn("ledgr_prepare_bars")(snapshot, h$universe, h$start, h$end, s$clock_kind, function() s$axis)
prepared <- prepare()
bars <- prepared$bars
note("axis", 1L, list(cmp(prepared$axis, s$axis)))
if (rows[[1L]]$pass < 1L) finish()
note("hydrate_rows", 1L, list(if (bars$fetched != nrow(pin_frame)) sprintf("fetched %d rows, pin %d", bars$fetched, nrow(pin_frame))))
s_lean <- s
s_lean$axis <- prepared$axis
build <- function(b) do.call(fn("ledgr_history_substrate"), c(list(bars = b), s_lean[setdiff(names(s_lean), "bars")]))
sub <- build(bars)
strip <- function(x) x[setdiff(names(x), c("history_memo", "feature_projection"))]
note("substrate", 1L, list(cmp(strip(sub), strip(output(recs$substrate[[1L]])))))

# Duplicate bars: every chunk's rows fetched twice refuse with the pin's
# class and message (the pin's refusal of its long frame with every row
# twice, taken in the pin's process).
local({
  restore <- rebind("ledgr_precompute_fetch_bars_frame", local({
    inner <- get("ledgr_precompute_fetch_bars_frame", envir = ns)
    function(...) { x <- inner(...); rbind(x, x) }
  }))
  on.exit(restore())
  got <- refusal(build(prepare()$bars))
  note("duplicate_refused", 1L, list(if (identical(live$duplicate, "no refusal")) "pin did not refuse duplicate bars" else cmp(got, live$duplicate)))
})

note("packet", length(recs$packet), list(), status = "retired_mechanism")

series <- list()
for (i in recs$features) {
  a <- input(i)
  series <- fn("ledgr_history_compute_feature_series")(sub, a$definitions, a$calculation_start, a$calculation_end)
  note("features", 1L, list(cmp(series, output(i))))
}
projection <- NULL
for (i in recs$reader) {
  pin_projection <- input(i)$substrate$feature_projection
  projection <- fn("ledgr_projection_from_feature_matrix")(series, s$instrument_ids, s$axis, pin_projection$feature_engine_version, NULL)
  note("projection", 1L, list(cmp(projection, pin_projection)))
}
for (i in recs$reader) {
  a <- input(i)
  bound <- fn("ledgr_history_substrate_bind_features")(sub, projection)
  cand <- fn("ledgr_history_substrate_fold_reader")(bound, a$pulses_posix, a$feature_defs, a$active_alias_map)
  pin_reader <- output(i)
  pulses <- seq_along(pin_reader$pulse_columns)
  note("reader_columns", 1L, list(cmp(cand$pulse_columns, pin_reader$pulse_columns)))
  note("reader_packets", length(pulses), list(), status = "retired_mechanism")
  pin_views <- live$views[[as.character(i)]]
  note("reader_views", length(pulses), lapply(pulses, function(p) {
    if (length(pin_views) != length(pulses)) return("pin view count differs")
    cmp(cand$view(p)$cutoff_col, pin_views[[p]])
  }))
}

if (length(recs$history_read)) {
  lean_sub <- fn("ledgr_history_substrate_bind_features")(sub, projection)
  services <- list()
  service_for <- function(pin) {
    key <- digest::digest(list(names(pin$feature_defs), pin$feature_names))
    if (is.null(services[[key]])) {
      e <- new.env(parent = emptyenv())
      e$substrate <- lean_sub
      e$feature_defs <- pin$feature_defs
      e$feature_names <- pin$feature_names
      class(e) <- "ledgr_history_read_service"
      lockEnvironment(e, bindings = TRUE)
      services[[key]] <<- e
    }
    services[[key]]
  }
  plan <- NULL
  diffs <- list(history_read = list(), history_frame = list(), history_matrix = list())
  for (i in sort(unlist(recs[c("history_read", "history_frame", "history_matrix")]))) {
    b <- cap$records[[i]]$boundary
    a <- input(i)
    got <- tryCatch({
      if (b == "history_read") {
        a$view <- fn("ledgr_history_view")(service_for(a$view$service), a$view$cutoff_col)
        plan <- do.call(fn("ledgr_history_read_plan"), a)
      } else if (b == "history_frame") {
        fn("ledgr_history_plan_frame")(plan, a$layout)
      } else {
        fn("ledgr_history_matrix_from_plan")(plan)
      }
    }, error = function(e) structure(list(conditionMessage(e)), class = "lean_error"))
    want <- tryCatch(output(i), error = function(e) NULL)
    diffs[[b]][length(diffs[[b]]) + 1L] <- list(if (inherits(got, "lean_error")) paste("candidate refused:", got[[1L]]) else cmp(got, want))
  }
  for (b in names(diffs)) note(b, length(diffs[[b]]), diffs[[b]])
}
ledgr::ledgr_snapshot_close(snapshot)
finish()
