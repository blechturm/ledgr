testthat::test_that("[LTB-0084] retired context names stay absent and rule hashes stay stable", {
  universe <- c("AAA", "BBB")
  bars <- data.frame(
    instrument_id = universe,
    ts_utc = as.POSIXct(rep("2026-01-02 21:00:00", 2L), tz = "UTC"),
    open = c(10, 20),
    high = c(11, 21),
    low = c(9, 19),
    close = c(10.5, 20.5),
    volume = c(100, 200),
    stringsAsFactors = FALSE
  )
  ctx <- ledgr:::ledgr_pulse_context(
    run_id = "surface",
    ts_utc = bars$ts_utc[[1L]],
    universe = universe,
    bars = bars,
    positions = c(AAA = 0, BBB = 3),
    cash = 100,
    equity = 161.5
  )

  testthat::expect_error(ctx$positions, class = "ledgr_unknown_context_field")
  testthat::expect_error(ctx$targets, class = "ledgr_unknown_context_field")
  testthat::expect_error(ctx$current_targets, class = "ledgr_unknown_context_field")
  testthat::expect_error(ctx$safety_state, class = "ledgr_unknown_context_field")
  testthat::expect_identical(ctx$position, c(AAA = 0, BBB = 3))
  intent <- ctx$hold()
  intent[["BBB"]] <- 0
  testthat::expect_identical(ctx$position[["BBB"]], 3)
  testthat::expect_identical(ctx$position[[2L]], 3)

  exports <- getNamespaceExports("ledgr")
  testthat::expect_true(all(c("ledgr_rule_argmax", "ledgr_rule_argmin") %in% exports))
  testthat::expect_false(any(c("ledgr_select_argmax", "ledgr_select_argmin") %in% exports))
  rule <- ledgr_rule_argmax("sharpe_ratio")
  testthat::expect_identical(
    ledgr:::ledgr_selection_rule_payload(rule),
    list(
      type_id = "argmax",
      schema_version = "v1",
      metric = "sharpe_ratio",
      direction = "max"
    )
  )
  testthat::expect_identical(
    rule$selection_rule_hash,
    "cc82a9145ed03d08af24c05dbca0dadc824af9772131386868e335a2e28bbd57"
  )
})

strategy_context_surface_capture <- function(ctx, params) {
  classify <- function(value, name, scope) {
    if (is.null(value)) {
      return("NULL")
    }
    if (is.function(value)) {
      return("function")
    }
    if (is.data.frame(value)) {
      return("data_frame")
    }
    if (is.list(value)) {
      return("list")
    }
    prefix <- if (is.character(value)) {
      "character"
    } else if (is.logical(value)) {
      "logical"
    } else if (is.integer(value)) {
      "integer"
    } else if (is.numeric(value)) {
      "numeric"
    } else {
      typeof(value)
    }
    vector_shape <- identical(scope, "plane") ||
      name %in% c("universe", "members")
    paste0(prefix, if (vector_shape || length(value) != 1L) {
      "_vector"
    } else {
      "_scalar"
    })
  }
  plane <- intersect(
    c("open", "high", "low", "close", "volume", "position", "held",
      "member", "buyable", "holding_value", "entry_price", "entry_at",
      "exit_at", "bars_since_entry", "bars_since_exit", "signal"),
    names(ctx)
  )
  plane_labels <- ifelse(plane == "signal", "declared_feature", plane)
  public <- setdiff(names(ctx)[!startsWith(names(ctx), ".")], plane)
  encode <- function(names, values, scope) {
    paste(
      paste(names, vapply(
        seq_along(values),
        function(index) classify(values[[index]], names[[index]], scope),
        character(1)
      ),
      sep = "="
      ),
      collapse = ";"
    )
  }
  entry <- list(
    top = encode(public, lapply(public, function(name) ctx[[name]]), "top"),
    plane = encode(plane_labels, lapply(plane, function(name) ctx[[name]]), "plane"),
    plane_lengths = paste(vapply(
      lapply(plane, function(name) ctx[[name]]),
      function(value) if (is.function(value)) -1L else length(value),
      integer(1)
    ), collapse = ","),
    plane_named = paste(vapply(
      lapply(plane, function(name) ctx[[name]]),
      function(value) is.function(value) || is.null(names(value)),
      logical(1)
    ), collapse = ","),
    universe = paste(ctx$universe, collapse = ","),
    members = paste(
      if (is.null(ctx$members)) ctx$universe else ctx$members,
      collapse = ","
    )
  )
  target <- ctx$hold()
  step <- ctx$state$step + 1L
  if (step == 1L && "AAA" %in% names(target)) target[["AAA"]] <- 1
  if (step == 2L && "AAA" %in% names(target)) target[["AAA"]] <- 0
  do.call(ledgr_strategy_result, c(list(targets = target, step = step), entry))
}

strategy_context_surface_table <- function() {
  root <- ledgr_test_source_root()
  lines <- trimws(readLines(
    file.path(root, "man", "ledgr_strategy_context.Rd"),
    warn = FALSE
  ))
  rows <- lines[grepl("^(top|plane) \\|", lines)]
  fields <- strsplit(rows, "|", fixed = TRUE)
  out <- as.data.frame(do.call(rbind, lapply(fields, trimws)),
    stringsAsFactors = FALSE
  )
  names(out) <- c(
    "scope", "member", "applies", "shape", "axis", "units",
    "missingness", "counterpart"
  )
  out
}

strategy_context_surface_shape_matches <- function(observed, documented) {
  if (documented == "nullable_scalar") {
    return(observed %in% c("NULL", "integer_scalar", "numeric_scalar"))
  }
  if (documented == "nullable_list") {
    return(observed %in% c("NULL", "list"))
  }
  identical(observed, documented)
}

strategy_context_run_capture_updates <- function(experiment, seen) {
  # Seam seed v3 Section 7.2 (LDG-3286 rows R107-R109): an S2 wrap of the
  # envelope's p2_decide keeps, at each decided exit (not a skip or stop), a
  # copy of the returned state update.
  rec <- ledgr_test_fold_probe(wrap = list(p2_decide = list(exit = function(ev, value) {
    if (!isTRUE(value$skip) && !isTRUE(value$stop)) {
      seen$state <- append(seen$state, list(unclass(value$result$state_update)))
    }
    value
  })))
  out <- ledgr_run(experiment)
  ledgr_test_probe_check(rec, fired = "p2_decide")
  out
}

testthat::test_that("[LTB-0091] authored surface table matches real callback contexts", {
  table <- strategy_context_surface_table()
  testthat::expect_identical(anyDuplicated(table[, c("scope", "member")]), 0L)
  testthat::expect_true(all(table$applies %in% c("all", "availability")))

  dates <- as.Date("2026-02-01") + 0:3
  bars <- data.frame(
    ts_utc = as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"),
    instrument_id = "AAA",
    open = 10:13, high = 10:13, low = 10:13, close = 10:13,
    volume = 1000,
    stringsAsFactors = FALSE
  )
  dense_snapshot <- ledgr_snapshot_from_df(bars)
  membership_input <- data.frame(
    effective_from = as.POSIXct(paste(dates[1:2], "16:00:00"), tz = "UTC"),
    knowledge_time = as.POSIXct(paste(dates[1:2], "16:00:00"), tz = "UTC") - 1,
    source = "surface",
    stringsAsFactors = FALSE
  )
  membership_input$members <- list("AAA", character())
  membership <- ledgr_facts_membership_snapshots(
    membership_input,
    universe_id = "surface",
    complete = TRUE
  )
  availability_snapshot <- availability_runtime_fixture(
    days = 4L,
    membership = membership
  )
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(availability_snapshot), add = TRUE)
  features <- ledgr_feature_map(signal = ledgr_ind_sma(2))
  dense_seen <- new.env(parent = emptyenv())
  dense_seen$state <- list()
  availability_seen <- new.env(parent = emptyenv())
  availability_seen$state <- list()
  dense_run <- strategy_context_run_capture_updates(ledgr_experiment(opening = ledgr_opening(cash = 100000),
    dense_snapshot,
    strategy_context_surface_capture,
    features = features,
    cost_model = ledgr_cost_zero(),
    portfolio_state = list(
      step = 0L, top = "", plane = "", plane_lengths = "",
      plane_named = "", universe = "", members = ""
    )
  ), dense_seen)
  availability_run <- strategy_context_run_capture_updates(ledgr_experiment(
    availability_snapshot,
    strategy_context_surface_capture,
    universe = ledgr_universe_members("surface"),
    features = features,
    opening = ledgr_opening(
      cash = 1e5,
      positions = c(AAA = 1),
      cost_basis = c(AAA = 10)
    ),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero(),
    portfolio_state = list(
      step = 0L, top = "", plane = "", plane_lengths = "",
      plane_named = "", universe = "", members = ""
    )
  ), availability_seen)
  on.exit(close(dense_run), add = TRUE)
  on.exit(close(availability_run), add = TRUE)
  dense <- utils::tail(dense_seen$state, 1L)[[1L]]
  availability_history <- availability_seen$state
  held <- availability_history[[2L]]
  empty <- availability_history[[3L]]
  testthat::expect_identical(held$members, "")
  testthat::expect_identical(held$universe, "AAA")
  testthat::expect_identical(empty$members, "")
  testthat::expect_identical(empty$universe, "")

  decode <- function(value) {
    pieces <- strsplit(value, ";", fixed = TRUE)[[1L]]
    stats::setNames(
      sub("^[^=]*=", "", pieces),
      sub("=.*$", "", pieces)
    )
  }
  assert_surface <- function(observed, mode) {
    expected <- table[table$applies == "all" |
      (mode == "availability" & table$applies == "availability"), ]
    for (scope in c("top", "plane")) {
      actual <- decode(observed[[scope]])
      wanted <- expected[expected$scope == scope, ]
      testthat::expect_identical(names(actual), wanted$member)
      shape_matches <- vapply(
        seq_len(nrow(wanted)),
        function(index) {
          strategy_context_surface_shape_matches(
            actual[[wanted$member[[index]]]], wanted$shape[[index]]
          )
        },
        logical(1)
      )
      testthat::expect_true(
        all(shape_matches),
        info = paste(
          paste0(wanted$member[!shape_matches], "=", actual[wanted$member[!shape_matches]],
                 " (documented ", wanted$shape[!shape_matches], ")"),
          collapse = "; "
        )
      )
    }
    plane <- expected[expected$scope == "plane", ]
    lengths <- as.integer(strsplit(observed$plane_lengths, ",", fixed = TRUE)[[1L]])
    unnamed <- as.logical(strsplit(observed$plane_named, ",", fixed = TRUE)[[1L]])
    vector <- plane$shape != "function"
    axis_length <- if (identical(observed$universe, "")) {
      0L
    } else {
      length(strsplit(observed$universe, ",", fixed = TRUE)[[1L]])
    }
    testthat::expect_true(all(lengths[vector] == axis_length))
    testthat::expect_true(all(!unnamed[vector]))
  }
  assert_surface(dense, "dense")
  assert_surface(held, "availability")
  assert_surface(empty, "availability")
})

eligibility_plane_capture <- function(ctx, params) {
  masked <- ctx$flat()
  masked[ctx$buyable & ctx$close > 0] <- 1
  ledgr_strategy_result(
    ctx$hold(),
    members_text = paste(ctx$members, collapse = ","),
    member_text = paste(ctx$member, collapse = ","),
    buyable_text = paste(ctx$buyable, collapse = ","),
    masked_text = paste(unname(masked), collapse = ",")
  )
}

testthat::test_that("[LTB-0119] every context exposes the common eligibility planes", {
  dates <- as.Date("2026-02-01") + 0:3
  bars <- data.frame(
    ts_utc = rep(as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"), each = 2L),
    instrument_id = rep(c("AAA", "BBB"), times = 4L),
    open = 10, high = 10, low = 10, close = 10, volume = 1000,
    stringsAsFactors = FALSE
  )
  dense_snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)

  dense_expected <- list(
    members = list("AAA", "BBB"),
    member = list(TRUE, TRUE),
    buyable = list(TRUE, TRUE),
    masked = list(1, 1)
  )

  dense_seen <- new.env(parent = emptyenv())
  dense_seen$state <- list()
  dense_run <- strategy_context_run_capture_updates(ledgr_experiment(opening = ledgr_opening(cash = 100000),
    dense_snapshot,
    eligibility_plane_capture,
    cost_model = ledgr_cost_zero(),
    portfolio_state = list(
      members_text = "", member_text = "", buyable_text = "", masked_text = ""
    )
  ), dense_seen)
  on.exit(close(dense_run), add = TRUE)
  plain <- function(entry) {
    out <- lapply(entry, function(value) as.vector(unlist(value)))
    out[order(names(out))]
  }
  dense_last <- utils::tail(dense_seen$state, 1L)[[1L]]
  testthat::expect_identical(dense_last$members_text, "AAA,BBB")
  testthat::expect_identical(dense_last$member_text, "TRUE,TRUE")
  testthat::expect_identical(dense_last$buyable_text, "TRUE,TRUE")
  testthat::expect_identical(dense_last$masked_text, "1,1")

  pulse <- ledgr_pulse_snapshot(
    dense_snapshot,
    universe = c("AAA", "BBB"),
    ts_utc = as.POSIXct(paste(dates[[2L]], "16:00:00"), tz = "UTC")
  )
  on.exit(close(pulse), add = TRUE)
  testthat::expect_identical(pulse$members, c("AAA", "BBB"))
  testthat::expect_identical(pulse$member, c(AAA = TRUE, BBB = TRUE))
  testthat::expect_identical(pulse$buyable, c(AAA = TRUE, BBB = TRUE))
  pulse_masked <- pulse$flat()
  pulse_masked[pulse$buyable & pulse$close > 0] <- 1
  testthat::expect_identical(pulse_masked, c(AAA = 1, BBB = 1))

  membership_input <- data.frame(
    effective_from = as.POSIXct(paste(as.Date("2020-01-01") + 0:1, "16:00:00"), tz = "UTC"),
    knowledge_time = as.POSIXct(paste(as.Date("2020-01-01") + 0:1, "16:00:00"), tz = "UTC") - 1,
    source = "eligibility",
    stringsAsFactors = FALSE
  )
  membership_input$members <- list("AAA", character())
  availability_snapshot <- availability_runtime_fixture(
    days = 3L,
    membership = ledgr_facts_membership_snapshots(
      membership_input,
      universe_id = "eligibility",
      complete = TRUE
    )
  )
  on.exit(ledgr_snapshot_close(availability_snapshot), add = TRUE)
  availability_seen <- new.env(parent = emptyenv())
  availability_seen$state <- list()
  availability_run <- strategy_context_run_capture_updates(ledgr_experiment(
    availability_snapshot,
    eligibility_plane_capture,
    universe = ledgr_universe_members("eligibility"),
    opening = ledgr_opening(cash = 1e5, positions = c(AAA = 1), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero(),
    portfolio_state = list(
      members_text = "", member_text = "", buyable_text = "", masked_text = ""
    )
  ), availability_seen)
  on.exit(close(availability_run), add = TRUE)
  ragged_seen <- availability_seen$state
  testthat::expect_identical(ragged_seen[[1L]]$buyable_text, "TRUE")
  testthat::expect_identical(ragged_seen[[1L]]$masked_text, "1")
  testthat::expect_identical(ragged_seen[[2L]]$members_text, "")
  testthat::expect_identical(ragged_seen[[2L]]$member_text, "FALSE")
  testthat::expect_identical(ragged_seen[[2L]]$buyable_text, "FALSE")
  testthat::expect_identical(ragged_seen[[2L]]$masked_text, "0")
})
