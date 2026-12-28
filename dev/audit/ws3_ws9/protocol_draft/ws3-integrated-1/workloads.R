# DRAFT protocol ws3-integrated-1 (WS3 campaign B): the retained v0.3.0
# product against the v0.2.2 release. Not registered and not yet under
# dev/bench/timing/protocols/; it moves there unchanged when the maintainer
# accepts it. measure.R sources this file after loading the arm's ledgr.
#
# Run with --candidate-overlay=dev/bench/v0_2_3_lean_tuning_profile/descriptors.R,dev/spikes/r_floor/fixture.R
# so both arms read the same fixture definitions (args$.overlay). The arm is
# recognised by what its ledgr exports, as cut28-switch-1 did: v0.2.2 has no
# ledgr_strategy_result().
#
# One rule on both arms: SMA 5 and 10 on closes through the TTR adapter;
# enter on a fresh fast-above-slow crossing, exit on the reverse, both only
# when the previous pulse was usable; one share; cash 1e7; zero costs. The
# v0.2.2 body is cut28-switch-1's, unchanged.
#
# Every workload returns two clocks, as.numeric(Sys.time()) differences:
#   cold  from just before the snapshot is created to the end of the first
#         book's result reads: creation, sealing, verified open, experiment,
#         run, fills and equity
#   warm  the later books on the same verified snapshot, each a new
#         experiment and a new run ID, through fills and equity
# The harness records the cell's clock. When WS3_SIDECAR names a directory,
# both clocks, the per-book mean, the peak working set and the store size go
# to one CSV row there as well.
#
# Economic work is checked before a clock counts: a book that was meant to
# trade and filled nothing stops the slot. The work string is the fill
# count, the final equity at 17 digits and a digest of the economic fill
# columns of the last book; it must be equal on both arms.

ws3_fill_columns <- c("ts_utc", "instrument_id", "side", "qty", "price", "realized_pnl")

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
  ns <- asNamespace("ledgr")
  if (!is.character(args$.overlay)) stop("ws3-integrated-1: run with --candidate-overlay (the shared fixture definitions)")
  defs <- new.env(parent = ns)
  sys.source(file.path(args$.overlay, "dev", "spikes", "r_floor", "fixture.R"), envir = defs, keep.source = FALSE)
  sys.source(file.path(args$.overlay, "dev", "bench", "v0_2_3_lean_tuning_profile", "descriptors.R"), envir = defs,
    keep.source = FALSE)
  current <- exists("ledgr_strategy_result", envir = ns, inherits = FALSE)
  features <- function() ledgr::ledgr_feature_map(
    fast = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
    slow = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L))
  strategy <- if (current) { f <- defs$r_floor_transition; environment(f) <- ns; f } else ws3_v022_transition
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
  list(bars = defs$bench_descriptor(args$shape)$bars(), experiment = experiment, current = current,
    store = file.path(work_dir, "store.duckdb"))
}

# One durable book through its required results. Returns its fills and last equity.
ws3_book <- function(setup, snapshot, run_id) {
  bt <- ledgr::ledgr_run(setup$experiment(snapshot), run_id = run_id)
  on.exit(close(bt), add = TRUE)
  fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
  equity <- as.data.frame(ledgr::ledgr_results(bt, "equity"))
  list(fills = fills, final_equity = equity$equity[[nrow(equity)]])
}

ws3_work <- function(fills, final_equity, trades = TRUE) {
  if (trades && nrow(fills) == 0L) stop("ws3-integrated-1: a book that was meant to trade filled nothing")
  economic <- fills[intersect(ws3_fill_columns, names(fills))]
  economic$ts_utc <- format(economic$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  paste(nrow(fills), sprintf("%.17g", final_equity),
    digest::digest(lapply(economic, as.character), algo = "sha256", serializeVersion = 2L))
}

ws3_sidecar <- function(args, seconds, books, store) {
  dir <- Sys.getenv("WS3_SIDECAR")
  if (!nzchar(dir) || !dir.exists(dir)) return(invisible(NULL))
  row <- data.frame(pid = Sys.getpid(), shape = args$shape, kind = args$kind %||% "book", books = books,
    cold = seconds[["cold"]], warm = seconds[["warm"]], warm_per_book = seconds[["warm"]] / max(1L, books - 1L),
    peak_working_set_bytes = if (requireNamespace("ps", quietly = TRUE)) unname(ps::ps_memory_info()[["peak_wset"]]) else NA,
    store_bytes = file.size(store), ledgr = as.character(utils::packageVersion("ledgr")),
    duckdb = as.character(utils::packageVersion("duckdb")), stringsAsFactors = FALSE)
  utils::write.csv(row, file.path(dir, sprintf("slot_%d.csv", Sys.getpid())), row.names = FALSE, fileEncoding = "UTF-8")
}
`%||%` <- function(x, y) if (is.null(x)) y else x

# Durable books. args: shape; n (books, default 2). The 100-book cell is
# shape=12x90;n=100. Clocks as documented above.
ws3_books <- function(args, work_dir) {
  setup <- ws3_setup(args, work_dir)
  n <- as.integer(args$n %||% "2")
  stopifnot(n >= 2L)
  t0 <- as.numeric(Sys.time())
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(setup$bars, db_path = setup$store, snapshot_id = "ws3",
    price_basis = "split_adjusted"))
  snapshot <- ledgr::ledgr_snapshot_open(setup$store, "ws3", verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  first <- ws3_book(setup, snapshot, "book_001")
  t1 <- as.numeric(Sys.time())
  last <- first
  for (i in seq.int(2L, n)) last <- ws3_book(setup, snapshot, sprintf("book_%03d", i))
  t2 <- as.numeric(Sys.time())
  work <- ws3_work(last$fills, last$final_equity)
  stopifnot(identical(work, ws3_work(first$fills, first$final_equity)))
  seconds <- c(cold = t1 - t0, warm = t2 - t1)
  ws3_sidecar(args, seconds, n, setup$store)
  list(seconds = seconds, work = paste("books", n, work), overlay_arm = args$.arm)
}

# Sweeps on the same input. args: shape; kind = "separate" (n one-candidate
# sweeps) or "grid" (one sweep of n candidates); n. Nothing is stored; the
# work string is the candidate count and a digest of final equities.
ws3_sweeps <- function(args, work_dir) {
  setup <- ws3_setup(args, work_dir)
  n <- as.integer(args$n %||% "100")
  kind <- args$kind %||% "grid"
  t0 <- as.numeric(Sys.time())
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(setup$bars, db_path = setup$store, snapshot_id = "ws3",
    price_basis = "split_adjusted"))
  snapshot <- ledgr::ledgr_snapshot_open(setup$store, "ws3", verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  one <- function(candidates) as.data.frame(ledgr::ledgr_sweep(setup$experiment(snapshot),
    ledgr::ledgr_strategy_grid(candidate = candidates), seed = 20260530L))
  first <- one(if (kind == "grid") seq_len(n) else 1L)
  t1 <- as.numeric(Sys.time())
  rest <- if (kind == "separate") lapply(seq.int(2L, n), one) else list()
  t2 <- as.numeric(Sys.time())
  rows <- do.call(rbind, c(list(first), rest))
  stopifnot(nrow(rows) == n, all(rows$status == "DONE"), length(unique(rows$final_equity)) == 1L, all(rows$n_trades > 0L))
  seconds <- c(cold = t1 - t0, warm = if (kind == "separate") t2 - t1 else t1 - t0)
  ws3_sidecar(args, seconds, if (kind == "separate") n else 1L, setup$store)
  list(seconds = seconds, work = paste("sweeps", kind, n, sprintf("%.17g", rows$final_equity[[1L]]), rows$n_trades[[1L]]),
    overlay_arm = args$.arm)
}
