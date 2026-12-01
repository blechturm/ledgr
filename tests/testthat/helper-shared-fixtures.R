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

# A master is keyed by its fixture's name and input (snapshot ID and bars),
# so a changed definition builds a new master.
ledgr_test_fixture_master <- function(name) {
  state <- ledgr_test_fixture_state
  def <- ledgr_test_fixtures[[name]]
  if (is.null(def)) stop(sprintf("Unknown test fixture: %s.", name), call. = FALSE)
  dir <- ledgr_test_fixture_dir()
  bars <- def$bars()
  key <- paste0(name, "-", substr(rlang::hash(list(def$snapshot_id, bars)), 1L, 12L))
  if (!is.na(state$masters[key])) return(state$masters[[key]])
  master <- file.path(dir, paste0(key, "-master.duckdb"))
  # The helper sourced again in this process (testthat::test_file() run
  # twice) finds this process's master already published and write-protected.
  if (file.exists(master) && file.access(master, 2L) != 0L) {
    state$masters[[key]] <- master
    return(master)
  }
  # Built under a staging name and published only once its handle is closed
  # and its write protection holds.
  staging <- tempfile(paste0(name, "-building-"), tmpdir = dir, fileext = ".duckdb")
  on.exit(unlink(c(staging, paste0(staging, ".wal"))), add = TRUE)
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, db_path = staging, snapshot_id = def$snapshot_id))
  if (file.exists(paste0(staging, ".wal")) || !file.rename(staging, master)) {
    stop(sprintf("Fixture %s could not be published closed.", name), call. = FALSE)
  }
  if (!isTRUE(Sys.chmod(master, "0444")) || file.access(master, 2L) == 0L) {
    Sys.chmod(master, "0644")
    unlink(master)
    stop(sprintf("Fixture %s could not be write-protected.", name), call. = FALSE)
  }
  state$masters[[key]] <- master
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

# The plain tables of one run: fills, the ledger, the equity curve and the
# decision diagnostics.
ledgr_test_run_tables <- function(path, def, snapshot_id) {
  snapshot <- ledgr::ledgr_snapshot_open(path, snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(def$experiment(snapshot), run_id = def$run_id, seed = def$seed)
  on.exit(close(bt), add = TRUE, after = FALSE)
  list(
    fills = as.data.frame(ledgr::ledgr_results(bt, "fills")),
    ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
    equity = as.data.frame(ledgr::ledgr_results(bt, "equity")),
    diagnostics = as.data.frame(ledgr::ledgr_results(bt, "diagnostics"))
  )
}

# A scenario's snapshot input. A scenario names a fixture, or carries its own
# input: `bars` (a function returning the bars), `facts` (a function
# returning ledgr_facts(), optional), `snapshot_id` and `snapshot_args`
# (further ledgr_snapshot_from_df() arguments, such as instruments_df or
# price_basis). A scenario with facts runs on its own snapshot, never a
# fixture, so the at-most-eight fixtures stay bars-only.
ledgr_test_scenario_input <- function(def) {
  if (!is.null(def$fixture)) {
    fixture <- ledgr_test_fixtures[[def$fixture]]
    return(list(label = def$fixture, snapshot_id = fixture$snapshot_id, bars = fixture$bars, facts = NULL, args = list()))
  }
  list(label = def$snapshot_id, snapshot_id = def$snapshot_id, bars = def$bars, facts = def$facts,
       args = if (is.null(def$snapshot_args)) list() else def$snapshot_args)
}

# One run of a scenario on a fresh copy of its fixture or of its own input,
# or, with `halve_after`, on a snapshot of the same input with every bar after
# that time halved (facts unchanged). Never cached. A scenario whose run is
# not one ledgr_run() (a restart after a failed attempt, a carried
# walk-forward test run) carries `execute = function(path, snapshot_id)`
# returning the same four tables as ledgr_test_run_tables(); the lookahead
# checker then replays that execution on the halved snapshot.
ledgr_test_scenario_run <- function(def, halve_after = NULL) {
  input <- ledgr_test_scenario_input(def)
  if (is.null(halve_after) && !is.null(def$fixture)) {
    path <- ledgr_test_fixture_copy(def$fixture)
  } else {
    bars <- input$bars()
    if (!is.null(halve_after)) {
      later <- bars$ts_utc > halve_after
      bars[later, c("open", "high", "low", "close")] <- bars[later, c("open", "high", "low", "close")] * 0.5
    }
    path <- ledgr_test_fresh_path(paste0(input$label, if (is.null(halve_after)) "-own" else "-halved"))
    facts <- if (is.null(input$facts)) NULL else input$facts()
    ledgr::ledgr_snapshot_close(do.call(ledgr::ledgr_snapshot_from_df,
      c(list(bars, facts = facts, db_path = path, snapshot_id = input$snapshot_id), input$args)))
  }
  if (is.function(def$execute)) return(def$execute(path, input$snapshot_id))
  ledgr_test_run_tables(path, def, input$snapshot_id)
}

# A reference scenario is self-contained: every name its experiment and its
# own input functions use, in them and in the functions they define,
# resolves to base R or a package, so its source is its whole configuration.
# A scenario configured any other way (a captured value, a closure, an
# environment) is refused here and runs uncached through
# ledgr_test_scenario_run().
ledgr_test_self_contained <- function(name, def) {
  outside <- unlist(lapply(Filter(is.function, def[c("experiment", "bars", "facts", "execute")]), function(f) {
    Filter(function(global) {
      where <- environment(f)
      while (!identical(where, emptyenv()) && !exists(global, envir = where, inherits = FALSE)) where <- parent.env(where)
      attached <- attr(where, "name")
      !(identical(where, baseenv()) || isNamespace(where) || (!is.null(attached) && startsWith(attached, "package:")))
    }, codetools::findGlobals(f, merge = TRUE))
  }))
  if (length(outside)) {
    stop(sprintf("Reference scenario %s is not self-contained (it uses %s); run it with ledgr_test_scenario_run().",
                 name, paste(unique(outside), collapse = ", ")), call. = FALSE)
  }
  invisible(TRUE)
}

# What a reference run's frames depend on: the scenario (its self-contained
# experiment's source, run ID, seed), its snapshot input (fixture or own
# bars, facts and arguments), the debug mode and the code of every ledgr
# function (a fault binds over one).
ledgr_test_scenario_key <- function(def) {
  input <- ledgr_test_scenario_input(def)
  ns <- asNamespace("ledgr")
  code <- lapply(mget(sort(ls(ns, all.names = TRUE)), envir = ns), function(x) if (is.function(x)) body(x))
  rlang::hash(list(deparse(def$experiment), deparse(def$execute), def$run_id, def$seed, input$snapshot_id, input$bars(),
                   if (is.null(input$facts)) NULL else input$facts(), input$args,
                   Sys.getenv("LEDGR_INTERNAL_DEBUG"), get0(".ledgr_debug", ns), code))
}

# A named reference run, computed once per process and key; the frames are
# reused only while the scenario and its execution context are unchanged.
ledgr_test_reference <- function(name) {
  state <- ledgr_test_fixture_state
  ledgr_test_fixture_dir()
  def <- ledgr_test_references[[name]]
  ledgr_test_self_contained(name, def)
  key <- ledgr_test_scenario_key(def)
  if (!identical(state$frames[[name]]$key, key)) {
    state$frames[[name]] <- list(key = key, tables = ledgr_test_scenario_run(def))
  }
  state$frames[[name]]$tables
}

# A frozen reference table (every cell text) and the same canonical text
# for a current table: doubles as %.17g, times as ISO 8601 UTC.
ledgr_test_frozen <- function(dir, file) {
  utils::read.csv(testthat::test_path("fixtures", dir, file), colClasses = "character", na.strings = "NA",
                  fileEncoding = "UTF-8")
}

# One workload's rows of an owner topic's multi-workload frozen table (its
# `workload` column, and its `path` column's run rows where it has one),
# projected to `columns` (default: all but workload and path). Another topic
# reads a table this way instead of extracting it a second time.
ledgr_test_frozen_rows <- function(dir, file, workload, columns = NULL) {
  x <- ledgr_test_frozen(dir, file)
  x <- x[x$workload == workload & (if (is.null(x$path)) TRUE else x$path %in% "run"), , drop = FALSE]
  x <- x[, if (is.null(columns)) setdiff(names(x), c("workload", "path")) else columns, drop = FALSE]
  rownames(x) <- NULL
  x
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

# A refusal as canonical text: the condition's class chain joined by "/" and
# its message with this session's temporary directory written <tmp>, or
# "none" when the expression returns. The pin's recorded refusals
# (dev/test_cut/pin_refusals/capture.R) are made by this same function, so a
# test compares class and message exactly with fixtures/<topic>/refusals.csv.
ledgr_test_condition <- function(expr) {
  e <- tryCatch({ force(expr); NULL }, error = identity)
  if (is.null(e)) return(c(class = "none", message = NA_character_))
  tmp <- unique(c(normalizePath(tempdir(), winslash = "/"), normalizePath(tempdir(), winslash = "\\"), tempdir()))
  msg <- conditionMessage(e)
  for (t in tmp) msg <- gsub(t, "<tmp>", msg, fixed = TRUE)
  c(class = paste(class(e), collapse = "/"), message = msg)
}

# Expects the refusal recorded as `id` in fixtures/<dir>/refusals.csv.
ledgr_test_expect_refusal <- function(dir, id, expr) {
  frozen <- ledgr_test_frozen(dir, "refusals.csv")
  row <- frozen[frozen$id == id, , drop = FALSE]
  if (nrow(row) != 1L) stop(sprintf("No single recorded refusal %s in fixtures/%s/refusals.csv.", id, dir), call. = FALSE)
  testthat::expect_identical(ledgr_test_condition(expr), c(class = row$class, message = row$message), label = id)
}

# The invariants every reference run keeps, one named rule each. A rule's
# check gets the run's tables in event order and returns TRUE when it holds.
ledgr_test_near <- function(a, b) length(a) == length(b) && all(abs(a - b) <= 1e-9 * pmax(1, abs(a), abs(b)))

ledgr_test_invariant_rules <- list(
  fee_cash = list(
    rule = "fee reconciliation: a fill's cash delta is minus its signed notional minus its fee",
    check = function(r) {
      f <- r$ev$event_type == "FILL"
      ledgr_test_near(r$ev$cash_delta[f], -r$ev_sign[f] * r$ev$qty[f] * r$ev$price[f] - r$ev$fee[f])
    }),
  fee_legs = list(
    rule = "fee reconciliation: a fill's legs add up to its quantity and fee",
    check = function(r) {
      f <- r$ev$event_type == "FILL"
      seqs <- as.character(r$ev$event_seq[f])
      qty <- tapply(r$fl$qty, r$fl$event_seq, sum)
      fee <- tapply(r$fl$fee, r$fl$event_seq, sum)
      setequal(names(qty), seqs) && ledgr_test_near(unname(qty[seqs]), r$ev$qty[f]) &&
        ledgr_test_near(unname(fee[seqs]), r$ev$fee[f])
    }),
  cash = list(
    rule = "cash conservation: equity cash is the opening cash plus the cash deltas so far",
    check = function(r) {
      ledgr_test_near(r$eq$cash, r$opening_cash + c(0, cumsum(r$ev$cash_delta))[findInterval(r$eq$ts_utc, r$ev$ts_utc) + 1L])
    }),
  lots_close = list(
    rule = "positions equal their lots: a closing leg never exceeds or opposes the open lots",
    check = function(r) {
      before <- r$fl_lots - r$fl_signed
      !any(r$fl$action == "CLOSE" & (abs(before) < r$fl$qty * (1 - 1e-12) | sign(before) != -sign(r$fl_signed)))
    }),
  lots_position = list(
    rule = "positions equal their lots: after every event each instrument's position is its lots' sum",
    check = function(r) {
      # A fill's lot change is its legs' signed sum; a fill without legs
      # fails. An opening position opens, and a disposition closes, lots of
      # its position delta. Any other event moves no lot, so a position
      # change on it breaks the rule.
      leg <- tapply(r$fl_signed, r$fl$event_seq, sum)
      moved <- unname(leg[as.character(r$ev$event_seq)])
      moved[r$ev_lot_event] <- r$ev$position_delta[r$ev_lot_event]
      moved[is.na(moved) & r$ev$event_type != "FILL"] <- 0
      ledgr_test_near(stats::ave(r$ev$position_delta, r$ev$instrument_id, FUN = cumsum),
                      stats::ave(moved, r$ev$instrument_id, FUN = cumsum))
    })
)

# Returns the broken rules, named by rule ID (none when the run is sound).
# A closing leg's open lots are counted over fill legs, opening positions and
# dispositions in event order.
ledgr_test_invariant_violations <- function(tables, opening_cash, rules = ledgr_test_invariant_rules) {
  ev <- tables$ledger[order(tables$ledger$event_seq), ]
  fl <- tables$fills[order(tables$fills$event_seq, tables$fills$action, method = "radix"), ]
  signed <- ifelse(fl$side == "BUY", 1, -1) * fl$qty
  source <- if (is.null(ev$source)) rep(NA_character_, nrow(ev)) else ev$source
  lot_event <- ev$event_type == "DISPOSITION" | (ev$event_type == "CASHFLOW" & !is.na(source) & source == "opening_position")
  stream_seq <- c(fl$event_seq, ev$event_seq[lot_event])
  stream_inst <- c(fl$instrument_id, ev$instrument_id[lot_event])
  stream_signed <- c(signed, ev$position_delta[lot_event])
  o <- order(stream_seq, method = "radix")
  lots <- numeric(length(o))
  lots[o] <- stats::ave(stream_signed[o], stream_inst[o], FUN = cumsum)
  r <- list(ev = ev, fl = fl, eq = tables$equity, opening_cash = opening_cash, ev_sign = ifelse(ev$side == "BUY", 1, -1),
            fl_signed = signed, fl_lots = lots[seq_len(nrow(fl))], ev_lot_event = lot_event)
  held <- vapply(rules, function(rule) isTRUE(rule$check(r)), logical(1))
  if (all(held)) return(character())
  stats::setNames(vapply(rules[!held], `[[`, character(1), "rule"), names(rules)[!held])
}

# No lookahead: the scenario run again with every bar after `cutoff` halved
# keeps every decision made up to the cutoff (its execution fields aside, as
# in dev/lean_core/parity/o7_lookahead.R) and every fill, ledger row and
# equity row up to it. The halved bars must reach the run, or the comparison
# proves nothing. `def` replaces the named scenario (checker validation
# only); both runs are then fresh. Returns the broken rules by ID.
ledgr_test_lookahead_violations <- function(name, cutoff, def = NULL) {
  run <- if (is.null(def)) ledgr_test_reference(name) else ledgr_test_scenario_run(def)
  if (is.null(def)) def <- ledgr_test_references[[name]]
  halved <- ledgr_test_scenario_run(def, halve_after = cutoff)
  upto <- function(x, column = "ts_utc", drop = character()) {
    x <- x[!is.na(x[[column]]) & x[[column]] <= cutoff, setdiff(names(x), drop), drop = FALSE]
    rownames(x) <- NULL
    x
  }
  execution <- c("price", "detail_json", "execution_ts_utc", "event_seq", "position_after")
  broken <- c(
    lookahead_decisions = !identical(upto(halved$diagnostics, "decision_ts_utc", execution),
                                     upto(run$diagnostics, "decision_ts_utc", execution)),
    lookahead_fills = !identical(upto(halved$fills), upto(run$fills)),
    lookahead_ledger = !identical(upto(halved$ledger), upto(run$ledger)),
    lookahead_equity = !identical(upto(halved$equity), upto(run$equity)),
    lookahead_reach = identical(halved$equity, run$equity)
  )
  if (!any(broken)) return(character())
  rules <- c(
    lookahead_decisions = "no lookahead: halving the bars after the cutoff changed a decision made up to it",
    lookahead_fills = "no lookahead: halving the bars after the cutoff changed the fills up to it",
    lookahead_ledger = "no lookahead: halving the bars after the cutoff changed the ledger up to it",
    lookahead_equity = "no lookahead: halving the bars after the cutoff changed the equity up to it",
    lookahead_reach = "no lookahead: the halved bars never reached the run"
  )
  rules[names(broken)[broken]]
}

# --- Fourteen-bar witness input ---------------------------------------------

# Three instruments A, B, C on 14 daily bars from 2021-01-04, the same price
# rule as three_daily: the input of the pin's Section 19.2 witnesses
# (lw_witness_db() in dev/lean_core/parity/loop_workloads.R), shared by the
# entry, pulse-seed, sweep and finalisation topics.
ledgr_test_fixtures$witness_daily <- list(snapshot_id = "lw_witness", bars = function() {
  ledgr_test_wave_bars(c(A = 30, B = 45, C = 12), 14L, drift = 0.05)
})

# The pin's surface witness (lw_surface_strategy() and lw_surface_exp() in
# loop_workloads.R) on witness_daily: every public context read written as one
# string into the intent reason of every pulse whose number is 2 or 3 modulo
# 6, with the pulse seed and a first draw; a second draw sets C's target; the
# return form and state rule change with the pulse. Two SMA features (TTR),
# 5,000 cash, zero cost. The pin ran it with seed 5 (witness_surface_seeded),
# unseeded (witness_surface_unseeded) and as a two-candidate sweep with k = 1
# and k = 2 (witness_sweep); test-fold-pulse-seeds.R and
# test-fold-sweeps-and-walk-forward.R run it as the pin did, around the
# caller's own seeding. Its invariant and lookahead blocks are in
# test-fold-pulse-seeds.R.
ledgr_test_references$surface_seeded <- list(fixture = "witness_daily", run_id = "lw-surface-seeded", seed = 5L,
  opening_cash = 5000, experiment = function(snapshot) {
  kept <- new.env(parent = emptyenv())
  strategy <- function(ctx, params) {
    lw_digest <- function(...) {
      parts <- vapply(list(...), function(x) {
        if (inherits(x, "POSIXct")) x <- as.numeric(x)
        v <- if (is.double(x)) sprintf("%.17g", x) else as.character(x)
        paste(names(x), v, sep = "=", collapse = ",")
      }, character(1L))
      paste(parts, collapse = ";")
    }
    i <- as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2021-01-04")) + 1L
    if (i == 1L) kept$first <- ctx
    reads <- lw_digest(
      ctx$open, ctx$high, ctx$low, ctx$close, ctx$volume, ctx$position, ctx$held, ctx$member, ctx$buyable,
      ctx$holding_value, ctx$entry_price, ctx$entry_at, ctx$exit_at, ctx$bars_since_entry, ctx$bars_since_exit,
      ctx$fast, ctx[["sma_5"]], ctx$cash, ctx$equity, ctx$flat(), ctx$flat(2), ctx$state$n, ctx$state$tag,
      draw = stats::runif(1L), seed = if (is.null(ctx$pulse_seed)) NA_real_ else ctx$pulse_seed)
    reads <- paste(reads, paste(names(ctx), collapse = ","), paste(ctx$universe, collapse = ","),
                   paste(utils::capture.output(str(ctx)), collapse = "|"), sep = "#")
    if (i >= 6L) reads <- paste(reads, lw_digest(kept$first$close, kept$first$slow, kept$first$entry_at), sep = "#")
    targets <- ctx$hold()
    targets[["A"]] <- (i %% 3L) + (params$k %||% 1)
    targets[["B"]] <- if (i %% 4L == 0L) 0 else 2
    targets[["C"]] <- floor(10 * stats::runif(1L))
    tag <- if (i %% 5L == 0L) NA_character_ else paste0("t", i)
    switch(as.character(i %% 6L),
      "0" = targets,
      "1" = ledgr::ledgr_target(targets),
      "2" = list(targets = targets, state_update = list(n = i, tag = tag), intent_reason = reads),
      "3" = ledgr::ledgr_strategy_result(targets, n = i, tag = tag, intent_reason = reads),
      "4" = ledgr::ledgr_strategy_result(targets, n = i, intent_reason = "patch n only"),
      "5" = if (i == 11L) ledgr::ledgr_strategy_result(targets, reset_state = TRUE) else
        ledgr::ledgr_strategy_result(targets, n = i, tag = NA_character_))
  }
  ledgr::ledgr_experiment(snapshot, strategy,
    features = ledgr::ledgr_feature_map(
      fast = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "sma_3", n = 3L),
      slow = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "sma_5", n = 5L)),
    opening = ledgr::ledgr_opening(cash = 5000), cost_model = ledgr::ledgr_cost_zero(),
    portfolio_state = list(n = 0L, tag = "start"))
  })

# --- Tight-cash input --------------------------------------------------------

# Three instruments A, B, C on 10 daily bars from 2021-01-04, prices
# swinging 1 percent around 10, 20 and 30, volume 1000: the input of the
# pin's gate workload tight_cash (dev/lean_core/parity/loop_workloads.R),
# whose buys outgrow its 100 of cash.
ledgr_test_fixtures$tight_cash <- list(snapshot_id = "lw_tight_cash", bars = function() {
  ledgr_test_wave_bars(c(A = 10, B = 20, C = 30), 10L, drift = 0.01)
})

# tight_cash: buys 3/2/2 on the second pulse, sells A and buys C on the
# fourth, buys 5/4/4 on the sixth and sells B on the eighth, from 100 of cash
# at zero cost, so cash limits the buys (insufficient-cash rejections).
ledgr_test_references$tight_cash_run <- list(fixture = "tight_cash", run_id = "lw-lw_tight_cash", seed = 11L,
  opening_cash = 100, experiment = function(snapshot) {
    strategy <- function(ctx, params) {
      targets <- ctx$hold()
      want <- switch(substr(ctx$ts_utc, 1L, 10L), "2021-01-05" = c(A = 3, B = 2, C = 2), "2021-01-07" = c(A = 0, C = 3),
                     "2021-01-09" = c(A = 5, B = 4, C = 4), "2021-01-11" = c(B = 0), NULL)
      if (!is.null(want)) targets[names(want)] <- want
      targets
    }
    ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100),
                            cost_model = ledgr::ledgr_cost_zero())
  })

# Runs scenario `def` on a fresh copy of its fixture or a snapshot of its own
# input (both deleted when `envir` exits) and reads the store's rows of the
# run from `tables` (table name -> ORDER BY column). Returns those tables, the
# run's condition if it failed, and otherwise `checked`: the fills, ledger and
# equity the shared checker reads. test-fold-carrier.R and
# test-fold-publication.R compare such store rows with the pin's.
ledgr_test_store_run <- function(def, tables, envir = parent.frame()) {
  input <- ledgr_test_scenario_input(def)
  if (!is.null(def$fixture)) {
    path <- ledgr_test_fixture_copy(def$fixture, envir = envir)
  } else {
    path <- ledgr_test_fresh_path(input$label, envir = envir)
    facts <- if (is.null(input$facts)) NULL else input$facts()
    ledgr::ledgr_snapshot_close(do.call(ledgr::ledgr_snapshot_from_df,
      c(list(input$bars(), facts = facts, db_path = path, snapshot_id = input$snapshot_id), input$args)))
  }
  snapshot <- ledgr::ledgr_snapshot_open(path, input$snapshot_id)
  out <- tryCatch(ledgr::ledgr_run(def$experiment(snapshot), run_id = def$run_id, seed = def$seed), error = identity)
  checked <- NULL
  if (!inherits(out, "error")) {
    checked <- lapply(c(fills = "fills", ledger = "ledger", equity = "equity"),
                      function(what) as.data.frame(ledgr::ledgr_results(out, what)))
    close(out)
  }
  ledgr::ledgr_snapshot_close(snapshot)
  opened <- ledgr_test_open_duckdb(path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  # run_diagnostics is the logical trace, as the pin's record holds it
  # (dev/bench/v0_2_3_output_freeze/lib.R reads it through the decoder).
  read <- lapply(names(tables), function(t) {
    if (identical(t, "run_diagnostics")) return(as.data.frame(ledgr:::ledgr_diagnostic_decode(opened$con, def$run_id)))
    DBI::dbGetQuery(opened$con, sprintf("SELECT * FROM %s WHERE run_id = ? ORDER BY %s", t, tables[[t]]),
                    params = list(def$run_id))
  })
  c(stats::setNames(read, names(tables)), list(condition = if (inherits(out, "error")) out, checked = checked))
}

# witness_retained_context: contexts from pulses 1 and 4 are read after later
# fills/state changes, including columns left unforced at their own pulse.
ledgr_test_references$context_retained <- list(fixture = "witness_daily", run_id = "lw-retained",
  seed = 12L, opening_cash = 5000, experiment = function(snapshot) {
    kept <- new.env(parent = emptyenv())
    strategy <- function(ctx, params) {
      dig <- function(...) paste(vapply(list(...), function(x) {
        if (inherits(x, "POSIXct")) x <- as.numeric(x)
        v <- if (is.double(x)) sprintf("%.17g", x) else as.character(x)
        paste(names(x), v, sep = "=", collapse = ",")
      }, character(1L)), collapse = ";")
      i <- as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2021-01-04")) + 1L
      if (i == 1L) {
        kept$a <- ctx
        invisible(list(ctx$fast, ctx$close, ctx$hold()))
      }
      if (i == 4L) {
        kept$b <- ctx
        invisible(list(ctx$slow, ctx$entry_at, ctx$position))
      }
      reads <- "first"
      for (nm in c("a", "b")) {
        k <- kept[[nm]]
        if (is.null(k) || identical(k, ctx)) next
        reads <- paste(reads, nm, dig(k$cash, k$equity, k$position, k$held, k$state$n,
          k$state$flag, k$hold(), k$flat(), k$flat(3), k$fast, k$slow, k$close, k$open,
          k$volume, k$entry_at, k$entry_price, k$bars_since_entry, k$holding_value), sep = "|")
      }
      targets <- ctx$hold()
      targets[["A"]] <- (i %% 3L) + 1
      targets[["B"]] <- if (i %% 2L == 0L) 2 else 0
      flag <- ctx$state$flag
      flag[] <- (seq_along(flag) + i) %% 2L == 0L
      ledgr::ledgr_strategy_result(targets, n = i, flag = flag, intent_reason = reads)
    }
    ledgr::ledgr_experiment(snapshot, strategy,
      features = ledgr::ledgr_feature_map(
        fast = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "sma_3", n = 3L),
        slow = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "sma_5", n = 5L)),
      opening = ledgr::ledgr_opening(cash = 5000), cost_model = ledgr::ledgr_cost_zero(),
      portfolio_state = list(n = 0L), asset_state = list(flag = FALSE))
  })

# The recorded s2_sizing_notice workload uses three_daily's exact
# 30-bar shape. Only the snapshot label differs; it affects none of the
# selected economic or diagnostic columns. No additional fixture is needed.
ledgr_test_references$sizing_notice <- list(fixture = "three_daily",
  run_id = "s2-s2_sizing_notice", seed = 11L, opening_cash = 5000,
  experiment = function(snapshot) {
    strategy <- function(ctx, params) {
      k <- ctx$state$k + 1L
      targets <- switch(as.character(k),
        "1" = ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.3), invest_fraction = 0.9),
        "2" = ledgr::ledgr_target_rebalance(ctx, weights = c(B = 0.3), invest_fraction = 0.9),
        "3" = ledgr::ledgr_target_adjust(ctx), ctx$hold())
      ledgr::ledgr_strategy_result(targets, k = k, intent_reason = if (k == 1L) "first rebalance" else NULL)
    }
    ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 5000),
      cost_model = ledgr::ledgr_cost_zero(), portfolio_state = list(k = 0L))
  })

# --- Hand-built config identity --------------------------------------------

# The identity fields of a hand-built current config, which
# test-config-construction.R and test-execution-identity.R build as literals
# without a store. ledgr_test_cost_config() is a cost model's hash and plan,
# ledgr_test_timing_model() the next-open timing record, and
# ledgr_test_current_config() adds identity rule 6 and the default history,
# risk, corporate-action and strategy-state records to `config`.
ledgr_test_cost_config <- function(cost_model = ledgr::ledgr_cost_zero()) {
  list(
    cost_model_hash = ledgr:::ledgr_cost_model_hash(cost_model),
    cost_plan_json = ledgr:::ledgr_cost_plan_json(cost_model)
  )
}

ledgr_test_timing_model <- function() {
  timing <- ledgr::ledgr_timing_next_open()
  list(
    timing_schema_version = timing$timing_schema_version,
    type_id = timing$type_id,
    version = timing$version,
    args = timing$args
  )
}

ledgr_test_current_config <- function(config) {
  config$identity_rule_version <- 6L
  config$history <- ledgr:::ledgr_history_policy_identity(ledgr::ledgr_history_policy())
  config$risk_chain <- ledgr:::ledgr_config_risk_identity()
  config$corporate_actions <- ledgr:::ledgr_corporate_action_policy_identity(
    ledgr::ledgr_corporate_actions_research()
  )
  config$strategy_state <- ledgr:::ledgr_strategy_state_identity(
    ledgr:::ledgr_strategy_state_normalize(list(), list())
  )
  config
}

# --- Snapshot verification input ------------------------------------------

# One instrument on twelve daily sessions from 2020-01-01. OHLC rises
# by one per session around 100; volume is 1000. Verification witnesses use
# fresh copies of this input, including before any raw store mutation.
ledgr_test_fixtures$twelve_daily <- list(snapshot_id = "twelve-daily", bars = function() {
  data.frame(instrument_id = "AAA",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:11,
    open = 100 + 1:12, high = 101 + 1:12, low = 99 + 1:12,
    close = 100 + 1:12, volume = 1000, stringsAsFactors = FALSE)
})

ledgr_test_pit_days <- function() as.Date("2021-01-04") + c(0:4, 7:11, 14:18)

ledgr_test_pit_stored <- function(con, run_id) {
  list(
    equity = DBI::dbGetQuery(
      con,
      "SELECT ts_utc, cash, positions_value, equity FROM equity_curve WHERE run_id = ? ORDER BY ts_utc",
      params = list(run_id)
    ),
    completion = DBI::dbGetQuery(
      con,
      paste(
        "SELECT intended_terminal_status, achieved_start_utc, achieved_end_utc,",
        "last_fully_valued_ts_utc, last_executed_ts_utc, stop_reason FROM run_completion WHERE run_id = ?"
      ),
      params = list(run_id)
    ),
    ledger = DBI::dbGetQuery(
      con,
      paste(
        "SELECT * EXCLUDE (event_id, run_id)",
        "FROM ledger_events WHERE run_id = ? ORDER BY event_seq"
      ),
      params = list(run_id)
    ),
    diagnostics = DBI::dbGetQuery(
      con,
      paste(
        "SELECT diagnostic_seq, ts_utc, instrument_id, stage, outcome, reason_code, reasons,",
        "quantity, price, position_before, position_after, detail_json",
        "FROM run_diagnostics WHERE run_id = ? ORDER BY diagnostic_seq"
      ),
      params = list(run_id)
    )
  )
}

make_snapshot_with_data_seal <- function(con, snapshot_id) {
  ledgr_create_schema(con)
  ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = list())

  instruments <- data.frame(
    instrument_id = c("AAA", "BBB"),
    symbol = c("AAA", "BBB"),
    currency = "USD",
    asset_class = "EQUITY",
    multiplier = 1,
    tick_size = 0.01,
    stringsAsFactors = FALSE
  )

  bars <- data.frame(
    instrument_id = c("BBB", "AAA"),
    ts_utc = "2020-01-01T00:00:00Z",
    open = c(10, 1),
    high = c(11, 1.1),
    low = c(9, 0.9),
    close = c(10.5, 1.05),
    volume = c(100, 200),
    stringsAsFactors = FALSE
  )

  ledgr_test_fill_snapshot(con, snapshot_id, bars, instruments)

  invisible(TRUE)
}

make_manual_csv_bars <- function() {
  data.frame(
    instrument_id = rep(c("AAA", "BBB"), each = 4L),
    ts_utc = rep(
      c(
        "2020-04-01T00:00:00Z",
        "2020-04-02T00:00:00Z",
        "2020-04-03T00:00:00Z",
        "2020-04-04T00:00:00Z"
      ),
      2L
    ),
    open = c(100, 101, 102, 103, 50, 49, 48, 47),
    high = c(101, 102, 103, 104, 51, 50, 49, 48),
    low = c(99, 100, 101, 102, 49, 48, 47, 46),
    close = c(100, 102, 101, 104, 50, 48, 49, 47),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

seal_manual_snapshot <- function(bars, meta = list(), snapshot_id = "manual_snapshot") {
  db_path <- tempfile(fileext = ".duckdb")
  con <- ledgr_db_init(db_path)
  on.exit(if (DBI::dbIsValid(con)) DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)

  ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = meta)
  ledgr_test_fill_snapshot(con, snapshot_id, bars)
  hash <- ledgr_snapshot_seal(con, snapshot_id)
  info <- ledgr_snapshot_info(con, snapshot_id)

  list(db_path = db_path, snapshot_id = snapshot_id, hash = hash, info = info)
}

# Existing independent fact oracles are shared without changing their inputs.
ledgr_test_fact_bundle <- function(...) ws10_fact_bundle(...)
ledgr_test_fact_shapes <- function(...) ws10_fact_shapes(...)
ledgr_test_fact_snapshot <- function(...) ws10_fact_snapshot(...)
ledgr_test_read_oracle_bytes <- function(...) ws10_read_oracle_bytes(...)
ledgr_test_read_oracle_manifest <- function(...) ws10_read_oracle_manifest(...)
ledgr_test_fact_matrix <- function(...) ws14_fact_matrix(...)
ledgr_test_matrix_experiment <- function(...) ws14_matrix_experiment(...)
ledgr_test_matrix_snapshot <- function(...) ws14_matrix_snapshot(...)
ledgr_test_scale_bars <- function(...) ws14_scale_bars(...)
ledgr_test_scale_facts <- function(...) ws14_scale_facts(...)
ledgr_test_scale_instruments <- function(...) ws14_scale_instruments(...)
ledgr_test_utc <- function(...) ws14_utc(...)

ledgr_test_scale_action_rows <- function(...) ws14_scale_action_rows(...)

# --- Three-bar sweep input --------------------------------------------------

# One instrument on three daily bars, with opens and closes 100, 101, 102,
# a one-unit high/low spread and volume 1000. Constructor, retention and
# promotion witnesses use the same sealed input and separate writable copies.
ledgr_test_fixtures$sweep_three <- list(snapshot_id = "sweep_three", bars = function() {
  data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
    instrument_id = "AAA", open = 100:102, high = 101:103, low = 99:101,
    close = 100:102, volume = 1000, stringsAsFactors = FALSE)
})

# The rising daily sweep input is shared without changing its bar count or values.
ledgr_test_sweep_bars <- function(n_pulses = 6L) {
  offsets <- seq_len(n_pulses) - 1L
  data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * offsets,
    instrument_id = "AAA",
    open = 100 + offsets,
    high = 101 + offsets,
    low = 99 + offsets,
    close = 100 + offsets,
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

ledgr_test_sweep_artifact_counts <- function(snapshot) {
  con <- ledgr:::get_connection(snapshot)
  tables <- c("runs", "ledger_events", "equity_curve", "run_telemetry")
  stats::setNames(vapply(tables, function(table) {
    if (!DBI::dbExistsTable(con, table)) {
      return(0L)
    }
    as.integer(DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s", table))$n[[1]])
  }, integer(1)), tables)
}

# --- Strategy-context inputs -------------------------------------------------

strategy_context_entrance_fixture <- function(availability = FALSE, members = NULL, positions = NULL, restricted = NULL,
    priced = NULL, equity = 300) {
    ids <- if (isTRUE(availability))
        c("AAA", "OLD")
    else c("AAA", "BBB")
    ts <- as.POSIXct("2026-01-02 21:00:00", tz = "UTC")
    bars <- data.frame(instrument_id = ids, ts_utc = rep(ts, length(ids)), open = c(10, 20), high = c(10, 20),
        low = c(10, 20), close = c(10, 20), volume = c(100, 100), stringsAsFactors = FALSE)
    features <- data.frame(instrument_id = ids, ts_utc = rep(ts, length(ids)), feature_name = rep("return_5", length(ids)),
        feature_value = c(0.2, 0.9), stringsAsFactors = FALSE)
    if (is.null(positions))
        positions <- stats::setNames(numeric(), character())
    ctx <- ledgr:::ledgr_pulse_context(run_id = "entrance", ts_utc = ts, universe = ids, bars = bars, features = features,
        positions = positions, cash = equity, equity = equity)
    if (!isTRUE(availability))
        return(ctx)
    if (is.null(members))
        members <- "AAA"
    if (is.null(restricted))
        restricted <- c(FALSE, TRUE)
    if (is.null(priced))
        priced <- c(TRUE, TRUE)
    availability_view <- list(member = stats::setNames(ids %in% members, ids), held = stats::setNames(ctx$position !=
        0, ids), target_restricted = stats::setNames(restricted, ids), target_restriction_reason = stats::setNames(c("",
        "nonmember"), ids), priced = stats::setNames(priced, ids), mark_age = stats::setNames(c(0L, 0L), ids),
        risk_mark = stats::setNames(c(10, 20), ids), mark_source = stats::setNames(c("current_close", "current_close"),
            ids))
    ctx <- ledgr_test_context_build(ctx, bars = bars, features = features, positions = ctx$.positions, universe = ids,
        availability = availability_view)
    ctx$members <- members
    ctx
}

history_foundation_sessions <- function(timezone = "America/New_York", venue_id = "XNYS") {
    dates <- as.Date("2020-01-02") + 0:5
    ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00", session_close = "16:00:00",
        knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"), stringsAsFactors = FALSE), venue_id = venue_id,
        timezone = timezone)
}

history_foundation_snapshot <- function(history_policy = ledgr_history_policy()) {
    sessions <- history_foundation_sessions()
    membership <- ledgr_facts_membership_intervals(data.frame(instrument_id = "AAA", effective_from = as.POSIXct("2020-01-02 14:30:00",
        tz = "UTC"), knowledge_time = as.POSIXct("2020-01-02 14:30:00", tz = "UTC"), member = TRUE, source = "fixture",
        stringsAsFactors = FALSE), universe_id = "research")
    facts <- ledgr_facts(sessions, membership)
    pulses <- sessions$rows$session_close
    bars <- data.frame(instrument_id = "AAA", ts_utc = pulses, open = 100 + seq_along(pulses), high = 101 + seq_along(pulses),
        low = 99 + seq_along(pulses), close = 100 + seq_along(pulses), volume = 1000, stringsAsFactors = FALSE)
    snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "AAA"), facts = facts,
        price_basis = "split_adjusted")
    strategy <- function(ctx, params) ctx$hold()
    experiment <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, universe = ledgr_universe_members("research"),
        cost_model = ledgr_cost_zero(), history_policy = history_policy)
    list(snapshot = snapshot, experiment = experiment, sessions = sessions)
}

# Existing eight-session history and literal-vector feature inputs.
history_history_fixture <- function(strategy = function(ctx, params) ctx$hold(),
                                 policy = ledgr_history_policy(),
                                 opening = ledgr_opening(cash = 1000),
                                 features = ledgr_feature_map(fast = ledgr_ind_sma(2)),
                                 schedule = NULL,
                                 availability = TRUE,
                                 dividend = NULL,
                                 ccc_known = 7L,
                                 bbb_gaps = c(3L, 4L),
                                 valuation_policy = ledgr_valuation_stale(3),
                                 corporate_action_policy = ledgr_corporate_actions_research(),
                                 asset_state = list(),
                                 portfolio_state = list()) {
  days <- as.Date("2021-01-04") + c(0:4, 7:9)
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  k <- seq_along(days)
  bars <- rbind(
    data.frame(instrument_id = "AAA", ts_utc = utc(days), close = 10 + k),
    data.frame(instrument_id = "BBB", ts_utc = utc(days[-bbb_gaps]), close = 20 + k[-bbb_gaps]),
    data.frame(instrument_id = "CCC", ts_utc = utc(days[1:5]), close = 30 + k[1:5])
  )
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 100 + seq_len(nrow(bars))
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- data.frame(
    session_date = calendar, status = ifelse(open, "open", "closed"),
    session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA)
  )
  membership <- data.frame(
    effective_from = utc(days[[1]] - 1), knowledge_time = utc(days[[1]] - 1), source = "t"
  )
  membership$members <- I(list(c("AAA", "BBB", "CCC")))
  # `dividend` names AAA's entitlement and effective sessions; the gross
  # amount is 0.5 per share and it is known from the first session's open.
  actions <- if (is.null(dividend)) {
    NULL
  } else {
    ledgr_facts_equity_corporate_actions(data.frame(
      fact_id = "dividend-1",
      subtype = "ordinary_cash_dividend",
      parent_instrument_id = "AAA",
      entitlement_time = utc(days[[dividend[[1L]]]]),
      effective_time = utc(days[[dividend[[2L]]]]),
      knowledge_time = utc(days[[1L]]) - 6.5 * 3600,
      complete = TRUE,
      provenance_tier = "snapshot_bound",
      gross_cash_per_parent_unit = 0.5,
      gross_cash_validated = TRUE,
      recipient_identity_validated = FALSE,
      recipient_quantity_validated = FALSE,
      source = "history",
      stringsAsFactors = FALSE
    ))
  }
  facts <- do.call(ledgr_facts, Filter(Negate(is.null), list(
    actions,
    ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"),
    ledgr_facts_membership_snapshots(
      membership, universe_id = "u", complete = TRUE, knowledge = "assume_effective"
    ),
    ledgr_facts_lifetime(data.frame(
      instrument_id = "CCC",
      effective_from = utc(days[[6]]) - 6.5 * 3600,
      knowledge_time = utc(days[[ccc_known]]) - 6.5 * 3600,
      assertion = "known_inactive",
      terminal_event = NA_character_
    ))
  )))
  snapshot <- ledgr_snapshot_from_df(
    bars, data.frame(instrument_id = c("AAA", "BBB", "CCC")),
    db_path = tempfile(fileext = ".duckdb"), facts = facts, price_basis = "split_adjusted"
  )
  exp <- if (isTRUE(availability)) {
    ledgr_experiment(
      snapshot, strategy, universe = ledgr_universe_members("u"),
      features = features, valuation_policy = valuation_policy,
      cost_model = ledgr_cost_zero(), opening = opening, history_policy = policy,
      schedule = schedule,
      corporate_action_policy = corporate_action_policy,
      asset_state = asset_state,
      portfolio_state = portfolio_state
    )
  } else {
    NULL
  }
  list(snapshot = snapshot, exp = exp, days = days, axis = utc(days))
}

history_iso <- function(x) format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

history_capture_run <- function(fixture_args = list(), reader, run_id = "history") {
  seen <- new.env()
  # The strategy preflight refuses free function symbols, so the reader's body
  # is spliced into the spy rather than called through a captured closure.
  spy <- function(ctx, params) {
    seen[[ctx$ts_utc]] <- NULL
    ctx$hold()
  }
  body(spy)[[2L]][[3L]] <- body(reader)
  fixture <- do.call(history_history_fixture, c(list(strategy = spy), fixture_args))
  bt <- ledgr_run(fixture$exp, run_id = run_id)
  list(fixture = fixture, bt = bt, seen = seen)
}

history_spy <- function(seen, reader) {
  spy <- function(ctx, params) {
    seen[[paste(params$tag, ctx$ts_utc)]] <- NULL
    ctx$hold()
  }
  body(spy)[[2L]][[3L]] <- body(reader)
  spy
}

history_dense_snapshot <- function() {
  ts <- as.POSIXct("2021-01-04 21:00:00", tz = "UTC") + 86400 * 0:5
  bars <- data.frame(
    ts_utc = rep(ts, 2L), instrument_id = rep(c("AAA", "BBB"), each = 6L),
    close = c(11:16, 21:26)
  )
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 100
  ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
}

strict_history_axis <- function(n) {
  as.POSIXct("2020-01-01 21:00:00", tz = "UTC") + (seq_len(n) - 1L) * 86400
}

strict_history_substrate <- function(close,
                                   fields = list(),
                                   lifetime = NULL,
                                   policy = ledgr_history_policy(),
                                   instrument_id = "AAA") {
  n <- length(close)
  axis <- strict_history_axis(n)
  values <- list(
    open = close,
    high = close + 1,
    low = close - 1,
    close = close,
    volume = rep(1000, n)
  )
  values[names(fields)] <- fields
  observed <- Reduce(`|`, lapply(values[c("open", "high", "low", "close")], is.finite))
  bars <- data.frame(
    instrument_id = instrument_id,
    ts_utc = axis,
    open = values$open,
    high = values$high,
    low = values$low,
    close = values$close,
    volume = values$volume,
    stringsAsFactors = FALSE
  )[observed, , drop = FALSE]
  families <- "sessions"
  if (!is.null(lifetime)) families <- c(families, "lifetime")
  data <- list(
    families = data.frame(family = families, stringsAsFactors = FALSE),
    lifetime = if (is.null(lifetime)) NULL else lifetime$rows,
    sessions = data.frame(
      venue_id = "V",
      session_date = as.Date(axis),
      status = "open",
      session_open = axis - 6 * 3600,
      session_close = axis,
      knowledge_time = axis - 6 * 3600,
      stringsAsFactors = FALSE
    )
  )
  config <- list(
    universe = list(instrument_ids = instrument_id),
    availability = list(
      universe_rule = NULL,
      valuation_policy = unclass(ledgr_valuation_stale())
    ),
    history_policy = policy
  )
  ledgr:::ledgr_history_substrate(
    bars = ledgr_test_hydrated_bars(bars, instrument_id, axis),
    instrument_ids = instrument_id,
    axis = axis,
    availability_data = data,
    availability_config = config,
    snapshot_hash = "strict"
  )
}

strict_feature_values <- function(substrate, definition, ...) {
  out <- ledgr:::ledgr_history_compute_feature_series(
    substrate,
    list(definition),
    ...
  )
  as.numeric(out[[1L]][1L, ])
}

strict_bars_feature_values <- function(bars, definition, from = NULL, to = NULL) {
  fields <- as.list(bars)[intersect(names(bars), c("open", "high", "low", "volume"))]
  substrate <- strict_history_substrate(as.numeric(bars$close), fields = fields)
  strict_feature_values(
    substrate,
    definition,
    calculation_start = if (is.null(from)) NULL else substrate$axis[[from]],
    calculation_end = if (is.null(to)) NULL else substrate$axis[[to]]
  )
}

# --- Two-instrument six-day feature input -------------------------------------

# AAA and BBB on six daily bars from 2020-01-01 (midnight UTC), every price
# field 110 + k for AAA and 120 + k for BBB on day k, volume 1: the
# ledgr_test_make_bars() input of the feature-map, resolution and inspection
# blocks, whose rules do not depend on the bar values.
ledgr_test_fixtures$pair_six_daily <- list(snapshot_id = "pair_six_daily", bars = function() {
  ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:5)
})
