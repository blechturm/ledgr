# DRAFT protocol ws3-integrated-1 (WS3 campaign B): the retained v0.3.0
# product against the v0.2.2 release. Not registered and not yet under
# dev/bench/timing/protocols/; it moves there unchanged when the maintainer
# accepts it. measure.R sources this file after loading the arm's ledgr.
#
# No candidate overlay. The fixture and both strategy bodies are in this
# file, so both arms read the same definitions from the frozen protocol, a
# self-against-self window is an A/A record in the harness's own terms, and
# the comparison's two arms differ in their ledgr alone. The arm is
# recognised by what its ledgr exports, as cut28-switch-1 did: v0.2.2 has no
# ledgr_strategy_result().
#
# One rule on both arms: SMA 5 and 10 on closes through the TTR adapter;
# enter on a fresh fast-above-slow crossing, exit on the reverse, both only
# when the previous pulse was usable; one share; cash 1e7; zero costs. The
# v0.2.2 body is cut28-switch-1's, unchanged. The current body and the bars
# are dev/spikes/r_floor/fixture.R's (r_floor_transition, r_floor_fixture),
# copied so the protocol stands alone; the fixture rounds bars to eight
# decimals, which keeps Cut 44's exact prices from separating the arms.
#
# Clocks, as.numeric(Sys.time()) differences. A unit is one durable book or
# one sweep call.
#   cold   from just before the snapshot is created to the end of the first
#          unit: creation, sealing, verified open, experiment, the unit and
#          its result reads
#   first  the first unit alone, from just after the verified open
#   warm   units 2..n on the same verified snapshot, each a new experiment
#          (and a new run ID for a book); n - 1 units. Not returned by the
#          grid kind, which has one unit.
# A book's unit ends after its fills/equity reads and close (with checkpoint).
# The harness records the cell's clock. WS3_SIDECAR must name an existing
# directory; every clock,
# the unit counts, the peak working set and the store size go to one CSV row
# per slot there as well.
#
# Economic work is checked after the clocks and before the slot reports:
#   - every durable book of the slot, not a sample: fill count, final equity
#     at 17 digits and a digest of the economic fill columns must be one
#     value across all n books;
#   - the complete economic series in pulse order, every value finite,
#     with a lossless digest of timestamp, equity, cash and positions_value;
#   - every submitted row of every sweep: nonmissing DONE, final equity and
#     closed-trade count equal to a durable book run after the clocks;
#   - exact submitted parameter rows and one row per separate sweep call;
#   - a book that was meant to trade and filled nothing stops the slot;
#   - a result that lacks a required column stops the slot.
# The work string carries those values and must be equal on both arms.
#
# `fault=<i>` exists for the positive control of that check and for nothing
# else: it adds 1 to the final equity read for book or sweep row i, and the
# slot must stop. No matrix cell sets it.

ws3_fill_columns <- c("ts_utc", "instrument_id", "side", "qty", "price", "realized_pnl")
ws3_sweep_columns <- c("status", "final_equity", "n_trades", "params")
`%||%` <- function(x, y) if (is.null(x)) y else x
ws3_require <- function(frame, columns, what) {
  missing <- setdiff(columns, names(frame))
  if (length(missing)) stop(sprintf("ws3-integrated-1: %s lacks column(s) %s", what, paste(missing, collapse = ", ")))
  frame[columns]
}

# shape "NxM": N instruments, M daily pulses.
ws3_pin_rng <- function() {
  set.seed(20260530L, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
}
ws3_bars <- function(shape) {
  d <- as.integer(strsplit(shape, "x", fixed = TRUE)[[1L]])
  stopifnot(length(d) == 2L, !anyNA(d))
  ws3_pin_rng()
  if (!identical(RNGkind(), c("Mersenne-Twister", "Inversion", "Rejection")))
    stop("ws3-integrated-1: simulator RNG kind differs")
  bars <- ledgr::ledgr_sim_bars(d[[1L]], d[[2L]], seed = 20260530L, start = "2020-01-01", instrument_prefix = "P")
  bars$ts_utc <- bars$ts_utc + 21 * 3600
  for (name in c("open", "high", "low", "close", "volume")) bars[[name]] <- round(bars[[name]], 8L)
  bars <- bars[order(bars$instrument_id, bars$ts_utc, method = "radix"), ]
  rownames(bars) <- NULL
  bars
}

# Canonical primitives, with numeric values serialized losslessly. No
# package-specific frame classes, row names or timestamp attributes enter.
ws3_input_digest <- function(bars) {
  canonical <- list(ts_utc = as.double(bars$ts_utc), instrument_id = as.character(bars$instrument_id))
  for (name in c("open", "high", "low", "close", "volume")) canonical[[name]] <- as.double(bars[[name]])
  digest::digest(list(bars = canonical, universe = sort(unique(canonical$instrument_id), method = "radix")),
    algo = "sha256", serializeVersion = 2L)
}

ws3_thread_vars <- c("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS",
  "VECLIB_MAXIMUM_THREADS", "BLIS_NUM_THREADS")
ws3_environment <- function(snapshot = NULL) {
  ns <- asNamespace("ledgr")
  debug <- if (exists(".ledgr_debug", envir = ns, inherits = FALSE)) get(".ledgr_debug", envir = ns) else FALSE
  if (!identical(debug, FALSE) || isTRUE(getOption("ledgr.debug", FALSE)) ||
      !Sys.getenv("LEDGR_INTERNAL_DEBUG") %in% c("", "0")) stop("ws3-integrated-1: debug must be off")
  if (!identical(as.character(getNamespaceVersion("duckdb")), "2.0.0") ||
      !identical(as.character(utils::packageVersion("TTR")), "0.24.4"))
    stop("ws3-integrated-1: dependency version differs")
  if (any(Sys.getenv(ws3_thread_vars) != "1")) stop("ws3-integrated-1: thread environment differs")
  if (is.null(snapshot)) return(invisible(NULL))
  # Read the actual verified snapshot connection only after the clocks.
  con <- get("ledgr_snapshot_connection", envir = ns)(snapshot)$con
  threads <- DBI::dbGetQuery(con, "SELECT current_setting('threads') n")$n[[1L]]
  if (threads != 16L) stop("ws3-integrated-1: DuckDB threads differ from the default under the registered affinity, 16")
  if (!identical(as.character(getNamespaceVersion("TTR")), "0.24.4"))
    stop("ws3-integrated-1: loaded TTR version differs")
  data.frame(duckdb = as.character(getNamespaceVersion("duckdb")), TTR = as.character(getNamespaceVersion("TTR")),
    duckdb_threads = threads, debug = debug, LEDGR_INTERNAL_DEBUG = Sys.getenv("LEDGR_INTERNAL_DEBUG"),
    as.list(Sys.getenv(ws3_thread_vars)), check.names = FALSE)
}

ws3_transition <- function(ctx, params) {
  fast <- ctx$fast
  slow <- ctx$slow
  usable <- is.finite(fast) & is.finite(slow)
  above <- usable & fast > slow
  targets <- ctx$hold()
  enter <- ctx$state$usable & usable & above & !ctx$state$above
  exit <- ctx$state$usable & usable & !above & ctx$state$above
  targets[enter] <- 1
  targets[exit] <- 0
  ledgr_strategy_result(targets, above = above, usable = usable)
}

ws3_v022_transition <- function(ctx, params) {
  fast <- ctx$vec$feature("fast")
  slow <- ctx$vec$feature("slow")
  usable <- is.finite(fast) & is.finite(slow)
  above <- usable & fast > slow
  n <- length(usable)
  prev_above <- if (is.null(ctx$state_prev$above)) rep(FALSE, n) else as.logical(ctx$state_prev$above)
  prev_usable <- if (is.null(ctx$state_prev$usable)) rep(FALSE, n) else as.logical(ctx$state_prev$usable)
  targets <- ctx$hold()
  targets[prev_usable & usable & above & !prev_above] <- 1
  targets[prev_usable & usable & !above & prev_above] <- 0
  list(targets = targets, state_update = list(above = above, usable = usable))
}

ws3_setup <- function(args, work_dir) {
  ws3_environment()
  if (!nzchar(Sys.getenv("WS3_SIDECAR")) || !dir.exists(Sys.getenv("WS3_SIDECAR")))
    stop("ws3-integrated-1: an existing sidecar directory is required")
  ns <- asNamespace("ledgr")
  current <- exists("ledgr_strategy_result", envir = ns, inherits = FALSE)
  features <- function() ledgr::ledgr_feature_map(
    fast = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
    slow = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L))
  strategy <- if (current) { f <- ws3_transition; environment(f) <- ns; f } else ws3_v022_transition
  experiment <- function(snapshot) {
    if (current) {
      ledgr::ledgr_experiment(snapshot, strategy, features = features(), opening = ledgr::ledgr_opening(cash = 1e7),
        cost_model = ledgr::ledgr_cost_zero(), risk_chain = ledgr::ledgr_risk_none(),
        asset_state = list(above = FALSE, usable = FALSE))
    } else {
      ledgr::ledgr_experiment(snapshot, strategy, features = features(), opening = ledgr::ledgr_opening(cash = 1e7),
        cost_model = ledgr::ledgr_cost_zero(), risk_chain = ledgr::ledgr_risk_none())
    }
  }
  bars <- ws3_bars(args$shape)
  list(bars = bars, input_digest = ws3_input_digest(bars), axis = sort(unique(as.double(bars$ts_utc))),
    experiment = experiment, store = file.path(work_dir, "store.duckdb"),
    fault = if (is.null(args$fault)) NA_integer_ else as.integer(args$fault))
}

# One durable book through its required results: its fills and last equity.
ws3_book <- function(setup, snapshot, run_id) {
  bt <- ledgr::ledgr_run(setup$experiment(snapshot), run_id = run_id)
  on.exit(close(bt), add = TRUE)
  fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
  equity <- as.data.frame(ledgr::ledgr_results(bt, "equity"))
  list(fills = fills, equity = equity,
    n_trades = if (run_id == "reference_book") nrow(ledgr::ledgr_results(bt, "trades")) else NA_integer_,
    final_equity = ws3_require(equity, "equity", "equity")$equity[[nrow(equity)]])
}

ws3_digest_types <- function(frame, numeric_columns, character_columns = character(), what) {
  plain_numeric <- function(x) typeof(x) %in% c("integer", "double") && is.null(attributes(x))
  refuse <- function(column, expected) {
    stop(structure(list(message = sprintf("ws3-integrated-1: %s.%s must be %s", what, column, expected),
      call = NULL, column = paste(what, column, sep = ".")),
      class = c("ws3_invalid_digest_column", "error", "condition")))
  }
  timestamp <- frame$ts_utc
  if (!(plain_numeric(timestamp) || inherits(timestamp, "POSIXct") || inherits(timestamp, "POSIXlt")) ||
      !is.null(dim(timestamp))) refuse("ts_utc", "a date-time or plain numeric vector")
  for (column in numeric_columns) {
    if (!plain_numeric(frame[[column]])) refuse(column, "a plain numeric vector")
  }
  for (column in character_columns) {
    if (!is.character(frame[[column]]) || !is.null(attributes(frame[[column]])))
      refuse(column, "a plain character vector")
  }
  invisible(NULL)
}

ws3_equity_digest <- function(book, axis) {
  equity <- ws3_require(book$equity, c("ts_utc", "equity", "cash", "positions_value"), "equity")
  ws3_digest_types(equity, c("equity", "cash", "positions_value"), what = "equity")
  if (!identical(as.double(equity$ts_utc), axis)) stop("ws3-integrated-1: incomplete or unordered equity axis")
  canonical <- lapply(equity, as.double)
  if (!all(vapply(canonical, function(x) all(is.finite(x)), TRUE)))
    stop("ws3-integrated-1: every economic pulse value must be finite")
  digest::digest(canonical, algo = "sha256", serializeVersion = 2L)
}

# Full terminal economics are carried by the series digest, keeping all
# three SHA-256 digests inside the existing exercise driver's work field.
ws3_work <- function(book, axis, equity_digest = ws3_equity_digest(book, axis)) {
  equity_digest <- force(equity_digest)
  if (length(book$final_equity) != 1L || !is.finite(book$final_equity))
    stop("ws3-integrated-1: final equity must be finite")
  if (book$final_equity != tail(book$equity$equity, 1L))
    stop("ws3-integrated-1: final equity differs from economic series")
  if (nrow(book$fills) == 0L) stop("ws3-integrated-1: a book that was meant to trade filled nothing")
  economic <- ws3_require(book$fills, ws3_fill_columns, "fills")
  ws3_digest_types(economic, c("qty", "price", "realized_pnl"), c("instrument_id", "side"), "fills")
  economic$ts_utc <- as.double(economic$ts_utc)
  economic$instrument_id <- as.character(economic$instrument_id)
  economic$side <- as.character(economic$side)
  for (name in c("qty", "price", "realized_pnl")) economic[[name]] <- as.double(economic[[name]])
  paste(nrow(book$fills), digest::digest(as.list(economic), algo = "sha256", serializeVersion = 2L), equity_digest)
}

# The process peak and the store size, taken at the end of the last clock,
# before the economic checks do any work of their own.
ws3_observe <- function(store) {
  list(peak = if (requireNamespace("ps", quietly = TRUE)) unname(ps::ps_memory_info()[["peak_wset"]]) else NA_real_,
    store_bytes = file.size(store))
}
ws3_sidecar <- function(args, seconds, units, observed, environment, input_digest) {
  dir <- Sys.getenv("WS3_SIDECAR")
  if (!nzchar(dir) || !dir.exists(dir)) return(invisible(NULL))
  warm <- if ("warm" %in% names(seconds)) seconds[["warm"]] else NA_real_
  row <- data.frame(pid = Sys.getpid(), shape = args$shape, kind = args$kind %||% "book", units = units,
    cold = seconds[["cold"]], first = seconds[["first"]], warm = warm, warm_units = units - 1L,
    warm_per_unit = if (units > 1L) warm / (units - 1L) else NA_real_,
    peak_working_set_bytes = observed$peak, store_bytes = observed$store_bytes,
    ledgr = as.character(utils::packageVersion("ledgr")), input_digest = input_digest,
    rng_kind = paste(RNGkind(), collapse = "/"), stringsAsFactors = FALSE)
  row <- cbind(row, environment)
  # One file per harness slot number; process ids repeat within a window. An
  # untimed exercise has no slot number and uses its process id. Never overwrite.
  slot <- sub("^--slot=", "", grep("^--slot=[0-9]+$", commandArgs(TRUE), value = TRUE))
  path <- file.path(dir, sprintf("slot_%s.csv", if (length(slot) == 1L) slot else Sys.getpid()))
  if (file.exists(path)) stop("ws3-integrated-1: sidecar already exists: ", basename(path))
  utils::write.csv(row, path, row.names = FALSE, fileEncoding = "UTF-8")
}

ws3_open <- function(setup) {
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(setup$bars, db_path = setup$store, snapshot_id = "ws3",
    price_basis = "split_adjusted"))
  ledgr::ledgr_snapshot_open(setup$store, "ws3", verify = TRUE)
}

# Durable books. args: shape; n (books, at least 2). The 100-book cell is
# shape=12x90;n=100: its warm clock covers 99 books.
ws3_books <- function(args, work_dir) {
  setup <- ws3_setup(args, work_dir)
  n <- as.integer(args$n %||% "2")
  stopifnot(n >= 2L)
  books <- vector("list", n)
  t0 <- as.numeric(Sys.time())
  snapshot <- ws3_open(setup)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  t_open <- as.numeric(Sys.time())
  books[[1L]] <- ws3_book(setup, snapshot, "book_001")
  t1 <- as.numeric(Sys.time())
  for (i in seq.int(2L, n)) books[[i]] <- ws3_book(setup, snapshot, sprintf("book_%03d", i))
  t2 <- as.numeric(Sys.time())
  observed <- ws3_observe(setup$store)
  if (!is.na(setup$fault)) books[[setup$fault]]$final_equity <- books[[setup$fault]]$final_equity + 1
  work <- vapply(books, ws3_work, "", axis = setup$axis)
  if (length(unique(work)) != 1L) {
    stop(sprintf("ws3-integrated-1: book %d differs from book 1", which(work != work[[1L]])[[1L]]))
  }
  seconds <- c(cold = t1 - t0, first = t1 - t_open, warm = t2 - t1)
  environment <- ws3_environment(snapshot)
  ws3_sidecar(args, seconds, n, observed, environment, setup$input_digest)
  list(seconds = seconds, work = paste("books", n, work[[1L]], setup$input_digest))
}

# Preserve call boundaries: separate calls must each return their one
# submitted row; the batch must return the submitted parameter sequence.
ws3_sweep_rows <- function(calls, kind, n) {
  expected <- if (kind == "grid") list(seq_len(n)) else as.list(seq_len(n))
  if (length(calls) != length(expected)) stop("ws3-integrated-1: sweep call count differs")
  for (i in seq_along(calls)) {
    rows <- ws3_require(calls[[i]], ws3_sweep_columns, "the sweep result")
    if (nrow(rows) != length(expected[[i]])) stop("ws3-integrated-1: sweep call row count differs")
    submitted <- lapply(expected[[i]], function(candidate) list(candidate = candidate))
    if (!identical(rows$params, submitted)) stop("ws3-integrated-1: submitted parameter rows differ")
  }
  do.call(rbind, lapply(calls, ws3_require, columns = ws3_sweep_columns, what = "the sweep result"))
}

ws3_check_sweeps <- function(rows, book, n) {
  bad <- which(is.na(rows$status) | rows$status != "DONE" | !is.finite(rows$final_equity) |
    rows$final_equity != book$final_equity | is.na(rows$n_trades) | rows$n_trades != book$n_trades |
    rows$n_trades <= 0L)
  if (nrow(rows) != n || length(bad)) {
    stop(sprintf("ws3-integrated-1: %d sweep rows for %d submissions; first row that fails qualification: %s",
      nrow(rows), n, if (length(bad)) bad[[1L]] else "none"))
  }
}

# Sweeps on the same input. args: shape; n; kind = "separate" (n sweep calls
# of one candidate each; warm covers n - 1 calls) or "grid" (one sweep call
# of n candidates; clocks cold and first only). A sweep stores nothing.
ws3_sweeps <- function(args, work_dir) {
  setup <- ws3_setup(args, work_dir)
  n <- as.integer(args$n %||% "100")
  kind <- args$kind %||% "grid"
  stopifnot(kind %in% c("separate", "grid"), n >= 2L)
  one <- function(candidates) as.data.frame(ledgr::ledgr_sweep(setup$experiment(snapshot),
    ledgr::ledgr_strategy_grid(candidate = candidates), seed = 20260530L))
  t0 <- as.numeric(Sys.time())
  snapshot <- ws3_open(setup)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  t_open <- as.numeric(Sys.time())
  first <- one(if (kind == "grid") seq_len(n) else 1L)
  t1 <- as.numeric(Sys.time())
  rest <- if (kind == "separate") lapply(seq.int(2L, n), one) else list()
  t2 <- as.numeric(Sys.time())
  observed <- ws3_observe(setup$store)
  # After the clocks: every candidate, against a durable book of the slot.
  rows <- ws3_sweep_rows(c(list(first), rest), kind, n)
  if (!is.na(setup$fault)) rows$final_equity[[setup$fault]] <- rows$final_equity[[setup$fault]] + 1
  book <- ws3_book(setup, snapshot, "reference_book")
  equity_digest <- ws3_equity_digest(book, setup$axis)
  ws3_work(book, setup$axis, equity_digest)
  ws3_check_sweeps(rows, book, n)
  seconds <- c(cold = t1 - t0, first = t1 - t_open, if (kind == "separate") c(warm = t2 - t1))
  environment <- ws3_environment(snapshot)
  ws3_sidecar(args, seconds, if (kind == "separate") n else 1L, observed, environment, setup$input_digest)
  list(seconds = seconds, work = paste("sweeps", kind, n, sprintf("%.17g", rows$final_equity[[1L]]),
    rows$n_trades[[1L]], equity_digest, setup$input_digest))
}
