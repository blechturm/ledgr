# Cut 28 (LDG-3292 item 9; amendment_ws49e (3), amendment_ws49f (2)): the
# switch's timing record. Records, not a gate (macro plan rule 16).
# cut26-loop-1's workload with three changes (protocol.md states each):
# - the arm decides the strategy formulation: the v0.2.3 arms (pin, lean,
#   switched) run the shared descriptors unchanged; the v0.2.2 arm runs the
#   same SMA 5/10 transition through v0.2.2's state API and refuses the
#   slice2 and facts shapes, which have no v0.2.2 public-API equivalent;
# - the candidate installs the lean loop only when the overlay holds
#   dev/lean_core (the lean-switched record), and only over the lean core's
#   pinned build;
# - the fills digest covers the economic fill columns except the leg fee
#   (protocol.md, "Work string"; the exact final equity pins every fee's cash).
#
# One slot builds a sealed store in its work directory, outside both clocks,
# opens it with verification and runs one committed run:
#   run   wall time of the ledgr_run() call
#   fold  wall time inside ledgr_fold_envelope (the arm's binding, or the
#         lean binding installed over the pin)

# The lean execution sources, as in cut26-loop-1: every dev/lean_core/*.R
# except load.R (the loader) and prepare.R. An unlisted file refuses the slot.
cut28_lean_sources <- c("checks.R", "fifo.R", "plan.R", "loop.R", "loop_harness.R", "marks.R", "facts.R", "loop_workers.R")

# The economic fill columns the digest covers (protocol.md, "Work string").
cut28_fill_columns <- c("ts_utc", "instrument_id", "side", "qty", "price", "realized_pnl")

# The SMA 5/10 transition of dev/spikes/r_floor/fixture.R (r_floor_transition)
# through v0.2.2's strategy API: features through ctx$vec$feature(), state
# through ctx$state_prev and state_update. The rule is the same: enter on a
# fresh fast-above-slow crossing, exit on the reverse, both only when the
# previous pulse was usable; no state before the first pulse reads as
# above = FALSE, usable = FALSE (the declared asset_state's initial values).
cut28_v022_transition <- function(ctx, params) {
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

cut28_switch <- function(args, work_dir) {
  ns <- asNamespace("ledgr")
  if (!is.character(args$.overlay)) stop("cut28-switch-1: run with --candidate-overlay (the shared descriptors)")
  arm <- args$.arm
  if (!isTRUE(arm %in% c("base", "candidate"))) stop("cut28-switch-1: unknown arm ", arm)
  # v0.2.3 arms export ledgr_strategy_result() (declared strategy state);
  # v0.2.2 does not.
  v023 <- exists("ledgr_strategy_result", envir = ns, inherits = FALSE)
  shape <- args$shape
  facts <- identical(shape, "facts_10x7200")
  if (!v023 && shape %in% c("slice2_10x7200", "facts_10x7200")) {
    stop("cut28-switch-1: ", shape, " has no v0.2.2 public-API equivalent (protocol.md, work-string exceptions)")
  }
  defs <- new.env(parent = ns)
  sys.source(file.path(args$.overlay, "dev", "spikes", "r_floor", "fixture.R"), envir = defs, keep.source = FALSE)
  sys.source(file.path(args$.overlay, "dev", "bench", "v0_2_3_lean_tuning_profile", "descriptors.R"), envir = defs,
             keep.source = FALSE)
  desc <- defs$bench_descriptor(if (facts) "10x7200" else shape)
  store <- file.path(work_dir, "store.duckdb")
  id <- "cut28_switch"
  if (facts) {
    bars <- desc$bars()
    ids <- sort(unique(bars$instrument_id))
    pulses <- sort(unique(bars$ts_utc))
    # Every civil date in the window is declared: the bar dates open, the
    # rest (the weekends) closed.
    open_days <- unique(as.Date(pulses))
    days <- seq(min(open_days), max(open_days), by = "day")
    open <- days %in% open_days
    sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = days, status = ifelse(open, "open", "closed"),
      session_open = ifelse(open, "14:30:00", NA_character_), session_close = ifelse(open, "21:00:00", NA_character_),
      knowledge_time = as.POSIXct(days, tz = "UTC") - 1, stringsAsFactors = FALSE), venue_id = "XNYS")
    # Membership set k, from session 600 k + 1 (its date, known a second
    # before), leaves out instruments 2k + 1 and 2k + 2 (modulo 10).
    k <- seq.int(0L, (length(pulses) - 1L) %/% 600L)
    eff <- as.POSIXct(as.Date(pulses[k * 600L + 1L]), tz = "UTC")
    members <- lapply(k, function(j) ids[-((c(2L * j, 2L * j + 1L) %% length(ids)) + 1L)])
    universe <- ledgr::ledgr_facts_membership_snapshots(data.frame(effective_from = eff, knowledge_time = eff - 1,
      set_id = paste0("S", k), members = I(members), source = "cut28", stringsAsFactors = FALSE), "U")
    ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = ids),
      facts = ledgr::ledgr_facts(sessions, universe), db_path = store, snapshot_id = id, price_basis = "split_adjusted"))
  } else {
    ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(desc$bars(), db_path = store, snapshot_id = id,
      price_basis = "split_adjusted"))
  }
  snapshot <- ledgr::ledgr_snapshot_open(store, id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  features <- function() ledgr::ledgr_feature_map(
    fast = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
    slow = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L))
  exp <- if (!v023) {
    ledgr::ledgr_experiment(snapshot, cut28_v022_transition, features = features(),
      opening = ledgr::ledgr_opening(cash = 1e7), cost_model = ledgr::ledgr_cost_zero(),
      risk_chain = ledgr::ledgr_risk_none())
  } else if (!facts) {
    desc$experiment(snapshot)
  } else {
    strategy <- defs$r_floor_transition
    environment(strategy) <- ns
    ledgr::ledgr_experiment(snapshot, strategy, features = features(),
      opening = ledgr::ledgr_opening(cash = 1e7), cost_model = ledgr::ledgr_cost_zero(),
      risk_chain = ledgr::ledgr_risk_none(), asset_state = list(above = FALSE, usable = FALSE),
      universe = ledgr::ledgr_universe_members("U"))
  }

  # The lean-switched record's candidate sources the lean core from the
  # exported overlay, byte-compiled like the installed pin, and installs the
  # lean loop. Only over the lean core's pinned build (load.R's
  # lean_core_pin), which is that record's candidate commit.
  restore_lean <- function() NULL
  lean <- NULL
  lean_dir <- file.path(args$.overlay, "dev", "lean_core")
  if (identical(arm, "candidate") && dir.exists(lean_dir)) {
    present <- setdiff(list.files(lean_dir, pattern = "[.]R$"), c("load.R", "prepare.R"))
    if (!setequal(present, cut28_lean_sources)) {
      stop("cut28-switch-1: lean execution sources changed: ", paste(sort(present), collapse = ", "))
    }
    pin_line <- grep("^lean_core_pin <- \"[0-9a-f]+\"$", readLines(file.path(lean_dir, "load.R"), warn = FALSE), value = TRUE)
    stamp <- readLines(file.path(dirname(getNamespaceInfo("ledgr", "path")), "timing_arm.txt"), warn = FALSE)[[1L]]
    if (length(pin_line) != 1L || !startsWith(stamp, sub("^lean_core_pin <- \"([0-9a-f]+)\"$", "\\1", pin_line))) {
      stop("cut28-switch-1: the lean core runs only over its pinned build; this arm is ", stamp)
    }
    lean <- new.env(parent = ns)
    lean$.lean_debug <- FALSE
    # As lean_core_load() records them: the worker channel (loop_workers.R)
    # reads the pinned library and the lean home at restore, workers or not.
    lean$.lean_lib <- normalizePath(dirname(getNamespaceInfo("ledgr", "path")), winslash = "/")
    lean$.lean_home <- normalizePath(lean_dir, winslash = "/")
    for (f in cut28_lean_sources) {
      sys.source(file.path(lean_dir, f), envir = lean, keep.source = FALSE)
    }
    for (f in ls(lean, all.names = TRUE)) {
      if (is.function(lean[[f]])) assign(f, compiler::cmpfun(lean[[f]]), envir = lean)
    }
    restore_lean <- lean$lean_loop_install()
  }
  on.exit(restore_lean(), add = TRUE)

  now <- function() as.numeric(Sys.time())
  clk <- new.env()
  clk$fold <- 0
  clk$calls <- 0L
  name <- "ledgr_fold_envelope"
  inner <- get(name, envir = ns)
  unlockBinding(name, ns)
  assign(name, function(execution, output_handler) {
    t0 <- now()
    clk$calls <- clk$calls + 1L
    on.exit(clk$fold <- clk$fold + (now() - t0))
    inner(execution, output_handler)
  }, envir = ns)
  lockBinding(name, ns)
  # Runs before restore_lean (on.exit order), so the lean binding is
  # restored to the pin last.
  on.exit({
    unlockBinding(name, ns)
    assign(name, inner, envir = ns)
    lockBinding(name, ns)
  }, add = TRUE, after = FALSE)

  t0 <- now()
  bt <- suppressWarnings(ledgr::ledgr_run(exp, run_id = "cut28-switch", seed = 20260530L))
  run_s <- now() - t0
  fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
  eq <- ledgr::ledgr_results(bt, "equity")
  close(bt)
  if (clk$calls != 1L) stop("cut28-switch-1: the run entered ledgr_fold_envelope ", clk$calls, " times, not once")
  if (!is.null(lean) && lean$lean_entry$lean_folds != 1L) stop("cut28-switch-1: the lean loop did not run")
  missing_cols <- setdiff(cut28_fill_columns, names(fills))
  if (length(missing_cols)) stop("cut28-switch-1: fills lack ", paste(missing_cols, collapse = ", "))
  # Plain vectors, so class and time-zone attributes cannot move the digest.
  econ <- list(ts_utc = as.numeric(fills$ts_utc), instrument_id = as.character(fills$instrument_id),
    side = as.character(fills$side), qty = as.numeric(fills$qty), price = as.numeric(fills$price),
    realized_pnl = as.numeric(fills$realized_pnl))
  sha <- function(x) digest::digest(serialize(x, NULL, version = 2L), algo = "sha256", serialize = FALSE)
  work <- paste(shape, nrow(fills), format(eq$equity[nrow(eq)], digits = 17), substr(sha(econ), 1L, 12L), sep = "|")
  list(seconds = c(run = run_s, fold = clk$fold), work = work, overlay_arm = arm)
}
