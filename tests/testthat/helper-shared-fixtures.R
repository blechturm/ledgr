# Shared fixtures, reference runs and the invariant checker (Cut 29 decisions
# 5 and 6). A fixture is a small sealed snapshot, built at most once per R
# process as a write-protected master in that process's session temp
# directory. A test never opens a master: ledgr_test_fixture_copy() gives it
# a fresh writable copy at a path no earlier request used, and deletes the
# copy when the test (or the calling function) exits. A reference run runs
# once per process on its own copy; tests see only the plain data frames it
# read, and only the identical named scenario reuses them. Tests of snapshot
# creation and tests built around one odd input build their own data.

# The fixtures, at most eight; each is described where it is built.
ledgr_test_fixtures <- list(
  # Three instruments A, B, C on 30 daily bars from 2021-01-04, prices
  # swinging 5 percent around 30, 45 and 12 (open on a cosine, close on a
  # sine), volume 1000: the input of the pin's gate workload s2_sizing_combo
  # (dev/lean_core/parity/loop_workloads_slice2.R).
  three_daily = list(snapshot_id = "s2_sizing_combo", bars = function() {
    ledgr_test_wave_bars(c(A = 30, B = 45, C = 12), 30L, drift = 0.05)
  })
)

ledgr_test_wave_bars <- function(px, n_days, drift) {
  dates <- as.POSIXct("2021-01-04", tz = "UTC") + 86400 * (seq_len(n_days) - 1L)
  rows <- lapply(names(px), function(id) {
    step <- seq_len(n_days)
    close <- px[[id]] * (1 + drift * sin(step + match(id, names(px))))
    open <- px[[id]] * (1 + drift * cos(step + match(id, names(px))))
    data.frame(instrument_id = id, ts_utc = dates, open = open, high = pmax(open, close) * 1.001,
               low = pmin(open, close) * 0.999, close = close, volume = 1000, stringsAsFactors = FALSE)
  })
  do.call(rbind, rows)
}

# The named reference scenarios: a fixture, an experiment and the run's
# identity, exactly as the recorded pin workload ran them.
ledgr_test_references <- list(
  # s2_sizing_combo: every third pulse rebalance to 30/30/20 percent of 90
  # percent of equity, under the cost chain (10 bps spread, a fixed fee of 1,
  # 5 bps of notional) and a 25 percent weight cap; 5000 opening cash.
  costed_run = list(fixture = "three_daily", run_id = "s2-s2_sizing_combo", seed = 11L, opening_cash = 5000,
    experiment = function(snapshot) {
      strategy <- function(ctx, params) {
        k <- ctx$state$k + 1L
        targets <- if (k %% 3L == 0L) {
          ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.3, B = 0.3, C = 0.2), invest_fraction = 0.9)
        } else {
          ctx$hold()
        }
        ledgr::ledgr_strategy_result(targets, k = k)
      }
      ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 5000),
        cost_model = ledgr::ledgr_cost_chain(ledgr::ledgr_cost_spread_bps(10), ledgr::ledgr_cost_fixed_fee(1),
                                             ledgr::ledgr_cost_notional_bps_fee(5)),
        risk_chain = ledgr::ledgr_risk_max_weight(0.25), portfolio_state = list(k = 0L))
    })
)

# The process's registry: the fixture directory, published masters, every
# path handed out, and the reference frames by scenario name.
ledgr_test_fixture_state <- new.env(parent = emptyenv())

ledgr_test_fixture_dir <- function() {
  state <- ledgr_test_fixture_state
  if (is.null(state$dir)) {
    dir <- file.path(tempdir(), sprintf("ledgr-fixtures-%d", Sys.getpid()))
    dir.create(dir, showWarnings = FALSE)
    state$dir <- normalizePath(dir, winslash = "/")
    state$masters <- character()
    state$issued <- character()
    state$frames <- list()
    # Masters are write-protected: give the permission back before removing them.
    reg.finalizer(state, function(s) {
      Sys.chmod(s$masters, "0644")
      unlink(s$dir, recursive = TRUE)
    }, onexit = TRUE)
  }
  state$dir
}

ledgr_test_fixture_master <- function(name) {
  state <- ledgr_test_fixture_state
  def <- ledgr_test_fixtures[[name]]
  if (is.null(def)) stop(sprintf("Unknown test fixture: %s.", name), call. = FALSE)
  dir <- ledgr_test_fixture_dir()
  if (!is.na(state$masters[name])) return(state$masters[[name]])
  # Built under a staging name and published only once its handle is closed.
  staging <- tempfile(paste0(name, "-building-"), tmpdir = dir, fileext = ".duckdb")
  on.exit(unlink(c(staging, paste0(staging, ".wal"))), add = TRUE)
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(def$bars(), db_path = staging, snapshot_id = def$snapshot_id))
  master <- file.path(dir, paste0(name, "-master.duckdb"))
  if (file.exists(paste0(staging, ".wal")) || !file.rename(staging, master)) {
    stop(sprintf("Fixture %s could not be published closed.", name), call. = FALSE)
  }
  Sys.chmod(master, "0444")
  state$masters[[name]] <- master
  master
}

# A store path no earlier request used, deleted (with its write-ahead log)
# when `envir` exits; the deletion is registered before anything is written.
ledgr_test_fresh_path <- function(prefix, envir = parent.frame()) {
  path <- tempfile(paste0(prefix, "-"), tmpdir = ledgr_test_fixture_dir(), fileext = ".duckdb")
  ledgr_test_issue_path(path, envir)
}

# Refuses a path that exists or was handed out before in this process: a
# path verified once stays verified for the process, so a later tampered file
# there would not be rehashed.
ledgr_test_issue_path <- function(path, envir) {
  state <- ledgr_test_fixture_state
  path <- normalizePath(path, winslash = "/", mustWork = FALSE)
  if (file.exists(path) || path %in% state$issued) {
    stop(sprintf("Fixture path %s was used before.", path), call. = FALSE)
  }
  state$issued <- c(state$issued, path)
  withr::defer(unlink(c(path, paste0(path, ".wal"))), envir = envir)
  path
}

# A fresh writable copy of a fixture, deleted when `envir` exits. A tamper
# test tampers with it before any other use of the copy.
ledgr_test_fixture_copy <- function(name, envir = parent.frame()) {
  master <- ledgr_test_fixture_master(name)
  path <- ledgr_test_fresh_path(name, envir = envir)
  if (!isTRUE(file.copy(master, path, copy.mode = FALSE))) {
    stop(sprintf("Fixture %s could not be copied.", name), call. = FALSE)
  }
  path
}

# The plain tables of one run: fills, the ledger and the equity curve.
ledgr_test_run_tables <- function(path, def, snapshot_id) {
  snapshot <- ledgr::ledgr_snapshot_open(path, snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(def$experiment(snapshot), run_id = def$run_id, seed = def$seed)
  on.exit(close(bt), add = TRUE, after = FALSE)
  list(
    fills = as.data.frame(ledgr::ledgr_results(bt, "fills")),
    ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
    equity = as.data.frame(ledgr::ledgr_results(bt, "equity"))
  )
}

# One run of a scenario on a fresh copy of its fixture, or, with
# `halve_after`, on its own snapshot of the fixture's bars with every bar
# after that time halved. Never cached.
ledgr_test_scenario_run <- function(def, halve_after = NULL) {
  fixture <- ledgr_test_fixtures[[def$fixture]]
  if (is.null(halve_after)) {
    path <- ledgr_test_fixture_copy(def$fixture)
  } else {
    bars <- fixture$bars()
    later <- bars$ts_utc > halve_after
    bars[later, c("open", "high", "low", "close")] <- bars[later, c("open", "high", "low", "close")] * 0.5
    path <- ledgr_test_fresh_path(paste0(def$fixture, "-halved"))
    ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = fixture$snapshot_id))
  }
  ledgr_test_run_tables(path, def, fixture$snapshot_id)
}

# A named reference run, computed once per process; only that identical
# scenario reuses its frames.
ledgr_test_reference <- function(name) {
  state <- ledgr_test_fixture_state
  ledgr_test_fixture_dir()
  if (is.null(state$frames[[name]])) state$frames[[name]] <- ledgr_test_scenario_run(ledgr_test_references[[name]])
  state$frames[[name]]
}

# A frozen reference table (every cell text) and the same canonical text
# for a current table: doubles as %.17g, times as ISO 8601 UTC.
ledgr_test_frozen <- function(dir, file) {
  utils::read.csv(testthat::test_path("fixtures", dir, file), colClasses = "character", na.strings = "NA")
}

ledgr_test_canonical <- function(df, columns) {
  text <- function(x) {
    out <- if (inherits(x, "POSIXct")) {
      format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    } else if (is.double(x)) {
      sprintf("%.17g", x)
    } else if (is.logical(x)) {
      ifelse(x, "TRUE", "FALSE")
    } else {
      as.character(x)
    }
    out[is.na(x)] <- NA_character_
    out
  }
  out <- as.data.frame(lapply(df[columns], text), stringsAsFactors = FALSE)
  rownames(out) <- NULL
  out
}

# The invariants every reference run keeps, as the rules they break:
# cash conservation, fee reconciliation and positions equal to their lots.
# Returns the broken rules (none when the run is sound).
ledgr_test_invariant_violations <- function(tables, opening_cash) {
  near <- function(a, b) abs(a - b) <= 1e-9 * pmax(1, abs(a), abs(b))
  ev <- tables$ledger[order(tables$ledger$event_seq), ]
  fl <- tables$fills[order(tables$fills$event_seq), ]
  eq <- tables$equity
  broken <- character()
  fill <- ev$event_type == "FILL"
  sign <- ifelse(ev$side == "BUY", 1, -1)
  if (!all(near(ev$cash_delta[fill], -sign[fill] * ev$qty[fill] * ev$price[fill] - ev$fee[fill]))) {
    broken <- c(broken, "fee reconciliation: a fill's cash delta is not minus its signed notional minus its fee")
  }
  leg_qty <- tapply(fl$qty, fl$event_seq, sum)
  leg_fee <- tapply(fl$fee, fl$event_seq, sum)
  seqs <- as.character(ev$event_seq[fill])
  if (!setequal(names(leg_qty), seqs) || !all(near(leg_qty[seqs], ev$qty[fill])) || !all(near(leg_fee[seqs], ev$fee[fill]))) {
    broken <- c(broken, "fee reconciliation: a fill's legs do not add up to its quantity and fee")
  }
  cash <- opening_cash + c(0, cumsum(ev$cash_delta))[findInterval(eq$ts_utc, ev$ts_utc) + 1L]
  if (!all(near(eq$cash, cash))) {
    broken <- c(broken, "cash conservation: equity cash is not the opening cash plus the cash deltas so far")
  }
  signed <- ifelse(fl$side == "BUY", 1, -1) * fl$qty
  lots <- stats::ave(signed, fl$instrument_id, FUN = cumsum)
  before <- lots - signed
  close <- fl$action == "CLOSE"
  if (any(close & (abs(before) < fl$qty * (1 - 1e-12) | sign(before) != -sign(signed)))) {
    broken <- c(broken, "positions equal their lots: a closing leg exceeds or opposes the open lots")
  }
  position <- tapply(ev$position_delta, ev$instrument_id, sum)
  held <- tapply(signed, fl$instrument_id, sum)
  if (!setequal(names(position), names(held)) || !all(near(position, held[names(position)]))) {
    broken <- c(broken, "positions equal their lots: an instrument's position is not the sum of its lot legs")
  }
  broken
}

# No lookahead: the scenario run again with every bar after `cutoff` halved
# keeps every fill, ledger row and equity row up to the cutoff. The halved
# bars must reach the run, or the comparison proves nothing. `def` replaces
# the named scenario (checker validation only); both runs are then fresh.
ledgr_test_lookahead_violations <- function(name, cutoff, def = NULL) {
  run <- if (is.null(def)) ledgr_test_reference(name) else ledgr_test_scenario_run(def)
  if (is.null(def)) def <- ledgr_test_references[[name]]
  halved <- ledgr_test_scenario_run(def, halve_after = cutoff)
  upto <- function(x) {
    x <- x[x$ts_utc <= cutoff, , drop = FALSE]
    rownames(x) <- NULL
    x
  }
  broken <- character()
  for (table in c("fills", "ledger", "equity")) {
    if (!identical(upto(halved[[table]]), upto(run[[table]]))) {
      broken <- c(broken, sprintf("no lookahead: halving the bars after the cutoff changed the %s up to it", table))
    }
  }
  if (identical(halved$equity, run$equity)) {
    broken <- c(broken, "no lookahead: the halved bars never reached the run")
  }
  broken
}
