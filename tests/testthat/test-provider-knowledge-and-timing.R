# contracts.md#contract-availability-provider-and-timing
# contracts.md#contract-persistence-fold-evidence (entitlement boundaries)
# References: literal decision/member axes, next-session opens and fact cutoffs.

# LDG-2993: rebuilding a past entitlement uses the prior close, excluding
# entitlement-session opening fills; the first pulse uses opening quantities.
test_that("rebuilt entitlements bind prior-pulse holdings and first-pulse openings", {
  axis <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:4
  opening <- ledgr:::ledgr_opening_position_event_rows("entitlement", axis[[1L]], c(AAA = 5), c(AAA = 10), 1L)
  fills <- ledgr:::ledgr_accounting_rows(event_id = c("buy", "sell"), run_id = "entitlement",
    ts_utc = axis[c(3, 4)] - 6.5 * 3600, event_type = "FILL", instrument_id = "AAA",
    side = c("BUY", "SELL"), qty = c(3, 2), price = 10, fee = 0, event_seq = 2:3,
    cash_delta = c(-30, 20), position_delta = c(3, -2))
  facts <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = c("first", "third", "fourth"),
    subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", entitlement_time = axis[c(1, 3, 4)],
    effective_time = axis[[5L]], knowledge_time = axis[[1L]] - 86400, complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1, gross_cash_validated = TRUE))$rows
  facts$snapshot_id <- "entitlement-snapshot"
  plan <- ledgr:::ledgr_corporate_action_plan(rows = facts,
    policy_identity = ledgr:::ledgr_corporate_action_policy_identity(ledgr::ledgr_corporate_actions()),
    pulses_posix = axis, instrument_ids = "AAA", existing_events = rbind(opening, fills), start_idx = 5L)
  order <- order(facts$entitlement_time)
  expect_identical(plan$state$bound[order], rep(TRUE, 3))
  expect_identical(plan$state$quantity[order], c(5, 5, 8))
})

test_that("members sort by stable ID before held nonmembers and provider reads are independent of query order", {
  membership <- availability_membership(list(c("z", "B"), "a"), days = c(1, 3), known_days = c(1, 4))
  snapshot <- availability_snapshot(list(z = rep(10, 4), B = rep(10, 4), a = rep(10, 4), Zheld = rep(10, 4)),
    families = list(membership))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  config <- list(data = list(snapshot_id = snapshot$snapshot_id), universe = list(instrument_ids = c("z", "B", "a", "Zheld")),
    availability = list(active = TRUE, universe_rule = unclass(ledgr::ledgr_universe_members("U")), execution_timing_version = 2L))
  provider <- ledgr:::ledgr_availability_provider(ledgr:::get_connection(snapshot), config,
    ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1]])
  positions <- c(z = 0, B = 0, a = 0, Zheld = 2)
  early <- as.POSIXct("2020-01-03 16:00:00", tz = "UTC")
  late <- as.POSIXct("2020-01-04 16:00:00", tz = "UTC")
  after <- provider$decision_view(late, positions)
  before <- provider$decision_view(early, positions)
  expect_identical(before$members, c("B", "z"))
  expect_identical(before$axis, c("B", "z", "Zheld"))
  expect_identical(unname(before$member), c(TRUE, TRUE, FALSE))
  expect_identical(unname(before$held), c(FALSE, FALSE, TRUE))
  expect_identical(after$axis, c("a", "Zheld"))
  expect_identical(provider$decision_view(late, positions), after)
  expect_identical(provider$decision_view(early, positions), before)
  # A character basket's declared order is preserved even with membership facts.
  fixed_config <- config
  fixed_config$availability$universe_rule <- NULL
  fixed <- ledgr:::ledgr_availability_provider(ledgr:::get_connection(snapshot), fixed_config,
    ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1]])
  expect_identical(fixed$decision_view(late, positions)$axis, c("z", "B", "a", "Zheld"))
})

# Cut 69 LDG-3456 (investigation A). Of the sets tied on both clocks only one
# was cited, chosen by set name under the session collation, and the interval
# tie-break followed the collation too. Close review round 1: two empty tied
# lists broke provider preparation, and a wrong fact ID could pass.
test_that("a membership state cites every declaration of its clock group that asserts it, in byte order, in both resolvers", {
  at <- as.POSIXct("2024-01-02", tz = "UTC")
  cutoff <- as.POSIXct("2024-02-01", tz = "UTC")
  key <- c("AAA", "BBB", "CCC")
  declare <- function(lists, complete, ids, known = rep(at, length(lists)), reversed = FALSE) {
    input <- data.frame(effective_from = rep(at, length(lists)), knowledge_time = known,
                        source = paste0("vendor_", seq_along(lists)), set_id = ids, stringsAsFactors = FALSE)
    input$members <- I(lists)
    if (reversed) {
      input <- input[rev(seq_len(nrow(input))), , drop = FALSE]
      complete <- rev(complete)
    }
    ledgr::ledgr_facts_membership_snapshots(input, "U", complete = complete)
  }
  # The reading resolver, through the public call, and the fold's prepared
  # one, through provider preparation.
  read <- function(family) {
    rows <- ledgr::ledgr_facts_resolve(family, "membership", "U", cutoff, key)$rows
    stats::setNames(rows$evidence_ids, rows$instrument_id)[key]
  }
  inspection <- function(family) ledgr:::ledgr_facts_inspection_data(ledgr::ledgr_facts(family))
  prepared <- function(data) {
    config <- list(universe = list(instrument_ids = key),
      availability = list(active = TRUE, universe_rule = unclass(ledgr::ledgr_universe_members("U"))))
    plan <- ledgr:::ledgr_availability_provider_prepare(data, config)
    resolve <- attr(ledgr:::ledgr_availability_prepared_membership_from_plan(plan$membership), "resolve")
    stats::setNames(resolve(as.numeric(cutoff))$winner, plan$key)[key]
  }
  expect_cited <- function(family, expected) {
    expect_identical(read(family), expected)
    expect_identical(prepared(inspection(family)), expected)
  }
  # The expected text, from the fixture: the instrument's rows in the named
  # sets, then those sets. `sets` is written in byte order.
  cites <- function(family, instrument, sets) {
    rows <- family$rows[family$rows$instrument_id == instrument & family$rows$set_id %in% sets, ]
    paste(c(paste0("fact:", sort(rows$fact_id, method = "radix")), paste0("set:", sets)), collapse = "|")
  }

  # "Q" sorts before "p" in bytes and after it in a language collation.
  original <- Sys.getlocale("LC_COLLATE")
  on.exit(suppressWarnings(Sys.setlocale("LC_COLLATE", original)), add = TRUE)
  orders <- character()
  for (locale in c("C", "en_US.UTF-8", "English_United States.utf8")) {
    active <- suppressWarnings(Sys.setlocale("LC_COLLATE", locale))
    if (is.na(active) || !nzchar(active)) next
    orders <- c(orders, paste(sort(c("p", "Q")), collapse = ","))
    for (reversed in c(FALSE, TRUE)) {
      # A complete list "b" with a contained partial list "a": AAA is asserted
      # by both, BBB by "b" alone, and CCC, never asserted, is omitted by "b".
      contained <- declare(list("AAA", c("AAA", "BBB")), c(FALSE, TRUE), c("a", "b"), reversed = reversed)
      expect_cited(contained, c(AAA = cites(contained, "AAA", c("a", "b")),
                                BBB = cites(contained, "BBB", "b"), CCC = "set:b"))
      # Two equal complete lists: the member and the omission cite both.
      equal <- declare(list("AAA", "AAA"), c(TRUE, TRUE), c("p", "Q"), reversed = reversed)
      expect_cited(equal, c(AAA = cites(equal, "AAA", c("Q", "p")), BBB = "set:Q|set:p", CCC = "set:Q|set:p"))
      # Two empty complete lists are a valid tie and omit every instrument.
      empty <- declare(list(character(), character()), c(TRUE, TRUE), c("p", "Q"), reversed = reversed)
      expect_cited(empty, c(AAA = "set:Q|set:p", BBB = "set:Q|set:p", CCC = "set:Q|set:p"))
    }
    # A tied pair known later wins: it omits AAA, which "z" asserted before,
    # and CCC, which no list ever asserted. Nothing cites "z" any more.
    later <- declare(list("AAA", "BBB", "BBB"), c(TRUE, TRUE, TRUE), c("z", "p", "Q"),
                     known = c(at, at + 86400, at + 86400))
    expect_cited(later, c(AAA = "set:Q|set:p", BBB = cites(later, "BBB", c("Q", "p")), CCC = "set:Q|set:p"))
    # A list known later than a tied pair wins alone.
    alone <- declare(list("AAA", "AAA", "BBB"), c(TRUE, TRUE, TRUE), c("p", "Q", "z"),
                     known = c(at, at, at + 86400))
    expect_cited(alone, c(AAA = "set:z", BBB = cites(alone, "BBB", "z"), CCC = "set:z"))
    # Interval assertions tied on both clocks: the byte-greater fact ID wins.
    intervals <- ledgr::ledgr_facts_membership_intervals(data.frame(instrument_id = "AAA", member = TRUE,
      effective_from = at, knowledge_time = at, source = c("one", "two")), "U")
    greater <- sort(intervals$rows$fact_id, method = "radix")[[2L]]
    expect_cited(intervals, c(AAA = paste0("fact:", greater), BBB = "", CCC = ""))
    # Generated fact IDs are lowercase hex, which every collation ranks alike.
    # Stored rows are not bound to that form, so the resolvers also read the
    # same two rows under IDs the collations rank differently.
    renamed <- inspection(intervals)
    renamed$membership$fact_id <- c("p", "Q")
    stored <- ledgr:::ledgr_membership_resolve_at(renamed, "U", cutoff, key)$rows
    expect_identical(stats::setNames(stored$evidence_ids, stored$instrument_id)[key], c(AAA = "fact:p", BBB = "", CCC = ""))
    expect_identical(prepared(renamed), c(AAA = "fact:p", BBB = "", CCC = ""))
  }
  expect_gte(length(unique(orders)), 2L)
})

test_that("status coverage is all or nothing and a future-known winner cannot shadow a current conflict", {
  status <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", source = c("one", "two", "correction"),
    status = c("active", "halted", "active"), precedence = c(1L, 1L, 2L),
    effective_from = as.POSIXct("2020-01-01", tz = "UTC"),
    knowledge_time = as.POSIXct(c("2019-12-31", "2019-12-31", "2020-01-03"), tz = "UTC")))
  snapshot <- availability_snapshot(list(AAA = rep(10, 4), BBB = rep(10, 4)), families = list(status))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  config <- list(data = list(snapshot_id = snapshot$snapshot_id), universe = list(instrument_ids = c("BBB", "AAA")),
    availability = list(active = TRUE, execution_timing_version = 2L))
  provider <- ledgr:::ledgr_availability_provider(ledgr:::get_connection(snapshot), config,
    ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1]])
  first <- provider$decision_view(as.POSIXct("2020-01-02 16:00:00", tz = "UTC"), c(BBB = 0, AAA = 0))
  expect_identical(unname(first$target_restricted), c(TRUE, TRUE))
  expect_identical(unname(first$target_restriction_reason), c("status_unknown", "status_unknown_or_conflicting"))
  later <- provider$decision_view(as.POSIXct("2020-01-03", tz = "UTC"), c(BBB = 0, AAA = 0))
  expect_identical(unname(later$target_restricted), c(TRUE, FALSE))
  expect_identical(provider$decision_view(as.POSIXct("2020-01-02 16:00:00", tz = "UTC"), c(BBB = 0, AAA = 0)), first)
})

test_that("next-open eligibility uses both execution clocks and a rejected order does not stand over", {
  for (known in c("2020-01-02 09:30:00", "2020-01-02 09:30:01")) {
    status <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", status = c("active", "halted"),
      source = c("baseline", "exchange"), precedence = c(1L, 2L),
      effective_from = as.POSIXct(c("2019-12-31 00:00:00", "2020-01-02 09:30:00"), format = "%Y-%m-%d %H:%M:%S", tz = "UTC"),
      effective_to = as.POSIXct(c(NA, "2020-01-02 12:00:00"), format = "%Y-%m-%d %H:%M:%S", tz = "UTC"),
      knowledge_time = as.POSIXct(c("2019-12-31 00:00:00", known), format = "%Y-%m-%d %H:%M:%S", tz = "UTC")))
    snapshot <- availability_snapshot(list(AAA = c(10, 12, 14, 16)), families = list(status))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      if (ctx$ts_utc == "2020-01-01T16:00:00Z") c(AAA = 2) else ctx$hold()
    }, opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    fills <- ledgr::ledgr_results(bt, "fills")
    diagnostics <- ledgr::ledgr_results(bt, "diagnostics")
    execution <- diagnostics[diagnostics$stage == "execution" & diagnostics$ts_utc == as.POSIXct("2020-01-01 16:00:00", tz = "UTC"), ]
    if (known == "2020-01-02 09:30:00") {
      expect_equal(nrow(fills), 0L)
      expect_identical(execution$reason_code, "trading_halted")
    } else {
      expect_equal(fills$qty, 2, tolerance = 0)
      expect_equal(fills$price, 12, tolerance = 0)
      expect_identical(fills$ts_utc, as.POSIXct("2020-01-02 09:30:00", tz = "UTC"))
      expect_identical(execution$reason_code, "")
    }
    close(bt)
    ledgr::ledgr_snapshot_close(snapshot)
  }
})

test_that("membership stays frozen from the decision and the final close has no execution opportunity", {
  membership <- availability_membership(list("AAA", character()), days = c(1, 2))
  snapshot <- availability_snapshot(list(AAA = c(10, 12, 14, 16)), families = list(membership))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") c(AAA = 2) else ctx$hold()
  }, universe = ledgr::ledgr_universe_members("U"), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  expect_equal(ledgr::ledgr_results(bt, "fills")$qty, 2, tolerance = 0)
  expect_identical(bt$config$availability$execution_timing_version, 2L)
  info <- ledgr::ledgr_run_info(snapshot, bt$run_id)
  expect_output(print(info), "availability_open_v2", fixed = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  expect_true(any(d$reasons == "membership_changed_before_execution", na.rm = TRUE))
  # Pilot route: validate a real membership config with an old rule marker.
  config <- unclass(bt$config)
  if (length(config$alias_map_order) == 0L) config$alias_map_order <- character()
  config$availability$universe_rule$schema_version <- 0L
  expect_error(ledgr:::ledgr_validate_config(config), "availability.universe_rule", fixed = TRUE,
    class = "ledgr_invalid_config")
  for (version in list(NULL, 1L, 3L)) {
    config <- unclass(bt$config)
    if (length(config$alias_map_order) == 0L) config$alias_map_order <- character()
    config$availability$execution_timing_version <- version
    expect_error(ledgr:::ledgr_execution_timing_require_current(config), "timing version 2", fixed = TRUE,
      class = "ledgr_invalid_config")
  }
})

test_that("missing fact knowledge refuses every preparation entry before persistent work", {
  at <- as.POSIXct("2020-01-01", tz = "UTC")
  unknown <- list(
    ledgr::ledgr_facts_membership_intervals(data.frame(instrument_id = "AAA", effective_from = at, member = TRUE), "U"),
    ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", effective_from = at, status = "active", source = "venue")),
    ledgr::ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = at, assertion = "known_active")))
  for (family in unknown) {
    snapshot <- availability_snapshot(families = list(family))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    grid <- ledgr::ledgr_grid_named(one = list(strategy = list(qty = 1)))
    expect_error(ledgr::ledgr_run(exp), class = "ledgr_fact_knowledge_missing")
    expect_error(ledgr::ledgr_sweep(exp, grid), class = "ledgr_fact_knowledge_missing")
    expect_error(ledgr::ledgr_precompute_features(exp, grid), class = "ledgr_fact_knowledge_missing")
    expect_error(ledgr::ledgr_pulse_snapshot(exp, ts_utc = as.POSIXct("2020-01-02 16:00:00", tz = "UTC")),
      class = "ledgr_fact_knowledge_missing")
    folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold(as.Date("2020-01-01"), as.Date("2020-01-02"),
      as.Date("2020-01-03"), as.Date("2020-01-04"), fold_seq = 1L)), constructor = list(type_id = "explicit"))
    expect_error(ledgr::ledgr_walk_forward(exp, grid, folds, selection_rule = ledgr::ledgr_rule_argmax("total_return")),
      class = "ledgr_fact_knowledge_missing")
    con <- ledgr:::get_connection(snapshot)
    for (table in c("runs", "sweeps", "walk_forward_sessions", "ledger_events")) {
      expect_equal(DBI::dbGetQuery(con, paste0("SELECT COUNT(*) AS n FROM ", table))$n, 0)
    }
    ledgr::ledgr_snapshot_close(snapshot)
  }
})

test_that("membership segment limits count complete partial and lagged sets without truncation", {
  axis <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  sets <- ledgr::ledgr_facts_membership_snapshots(data.frame(set_id = c("p", "c", "next"),
    effective_from = c(axis[1], axis[2] - 3600, axis[2]), knowledge_time = c(axis[1], axis[2] - 3600, axis[2]),
    members = I(list("AAA", "AAA", "BBB"))), "U", complete = c(FALSE, TRUE, TRUE))
  data <- list(membership_sets = sets$headers, membership = sets$rows)
  counts <- ledgr:::ledgr_history_membership_segment_counts(data, "U", c("AAA", "BBB"), axis, NULL)
  expect_identical(counts$fact_count, c(5L, 4L))
  expect_identical(counts$segment_count, c(4L, 3L))
  e <- expect_error(ledgr:::ledgr_history_membership_segment_counts(data, "U", c("AAA", "BBB"), axis, 3L),
    class = "ledgr_history_segment_limit_exceeded")
  expect_identical(conditionMessage(e),
    "History segment limit exceeded for instrument `AAA`, family `membership`: 4 segments for 5 facts (ratio 0.800; limit 3).")
  expect_identical(e$instrument_id, "AAA")
  expect_identical(e$family, "membership")
  expect_identical(e$segment_limit, 3L)
  expect_identical(ledgr:::ledgr_history_membership_segment_counts(data, "U", c("AAA", "BBB"), axis, 4L)$segment_count,
    c(4L, 3L))
})

test_that("the default segment limit is four per fact and at least sixteen", {
  ids <- c("A", "B")
  passes <- ledgr:::ledgr_history_segment_limit_check(c(2L, 10L), c(16L, 40L), ids, "lifetime", NULL)
  expect_identical(passes$limit, c(16L, 40L))
  # 17 segments for 2 facts pass max(8, 16) = 16; 41 for 10 facts pass 40.
  e <- expect_error(ledgr:::ledgr_history_segment_limit_check(c(2L, 10L), c(17L, 40L), ids, "lifetime", NULL),
    class = "ledgr_history_segment_limit_exceeded")
  expect_identical(list(e$instrument_id, e$segment_limit), list("A", 16L))
  e <- expect_error(ledgr:::ledgr_history_segment_limit_check(c(2L, 10L), c(16L, 41L), ids, "lifetime", NULL),
    class = "ledgr_history_segment_limit_exceeded")
  expect_identical(list(e$instrument_id, e$segment_limit), list("B", 40L))
  # A declared limit replaces the formula for every instrument.
  expect_identical(ledgr:::ledgr_history_segment_limit_check(c(2L, 10L), c(16L, 41L), ids, "lifetime", 50L)$limit,
    c(50L, 50L))
})

test_that("a declared experiment segment limit refuses each fact family at run preparation and enters config identity", {
  at <- function(day) as.POSIXct(paste0("2020-01-0", day, " 16:00:00"), tz = "UTC")
  status <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", status = "halted", source = "venue",
    effective_from = at(2), effective_to = at(3), knowledge_time = as.POSIXct("2019-12-31", tz = "UTC")))
  # Each one-fact family holds two segments for AAA (before and from the
  # fact); the two complete membership sets hold three for four facts.
  families <- list(lifetime = list(availability_terminal(day = 3), "AAA", 2L, 1L),
    trading_status = list(status, "AAA", 2L, 1L),
    membership = list(availability_membership(list("AAA", "AAA")), ledgr::ledgr_universe_members("U"), 3L, 4L))
  for (family in names(families)) {
    case <- families[[family]]
    snapshot <- availability_snapshot(list(AAA = rep(10, 4)), families = list(case[[1L]]))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    experiment <- function(limit) {
      ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = case[[2L]],
        opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero(),
        history_policy = ledgr::ledgr_history_policy(segment_limit = limit))
    }
    segments <- case[[3L]]
    e <- expect_error(ledgr::ledgr_run(experiment(segments - 1L), run_id = "below"),
      class = "ledgr_history_segment_limit_exceeded", label = family)
    expect_identical(e[c("instrument_id", "family", "fact_count", "segment_count", "segment_limit")],
      list(instrument_id = "AAA", family = family, fact_count = case[[4L]], segment_count = segments,
        segment_limit = segments - 1L), label = family)
    hashes <- vapply(list(NULL, segments), function(limit) {
      bt <- ledgr::ledgr_run(experiment(limit), run_id = paste0("limit-", format(limit)))
      on.exit(close(bt), add = TRUE)
      ledgr:::config_hash(bt$config)
    }, character(1))
    expect_false(identical(hashes[[1L]], hashes[[2L]]), label = family)
  }
})

test_that("quotation-only and lifetime-inactive instruments are decision restrictions that allow only hold or exit", {
  status <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = c("AAA", "BBB"),
    status = c("quotation_only", "active"), source = "venue", effective_from = as.POSIXct("2020-01-01", tz = "UTC"),
    knowledge_time = as.POSIXct("2019-12-31", tz = "UTC")))
  # BBB is known inactive, without a terminal label, from the second close.
  inactive <- ledgr::ledgr_facts_lifetime(data.frame(instrument_id = "BBB", assertion = "known_inactive",
    effective_from = as.POSIXct("2020-01-02 16:00:00", tz = "UTC"),
    knowledge_time = as.POSIXct("2020-01-02 15:00:00", tz = "UTC")))
  snapshot <- availability_snapshot(list(AAA = rep(10, 4), BBB = rep(20, 4)), families = list(status, inactive))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- function() {
    ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      target <- ctx$hold()
      if (!is.null(params$buy) && ctx$ts_utc == "2020-01-03T16:00:00Z") target[[params$buy]] <- 1
      target
    }, opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  }
  bt <- ledgr::ledgr_run(experiment(), run_id = "restricted")
  on.exit(close(bt), add = TRUE)
  available <- ledgr::ledgr_results(bt, "availability")
  expect_identical(available$target_restriction_reason[available$instrument_id == "AAA"], rep("quotation_only", 4L))
  expect_identical(available$target_restriction_reason[available$instrument_id == "BBB"],
    c("", rep("lifetime_inactive", 3L)))
  expect_identical(available$target_restricted[available$instrument_id == "BBB"], c(FALSE, TRUE, TRUE, TRUE))
  d <- ledgr::ledgr_results(bt, "diagnostics")
  decisions <- d[d$stage == "decision" & d$instrument_id == "BBB", ]
  expect_identical(decisions$reason_code, c("decision_recorded", rep("lifetime_inactive", 3L)))
  for (id in c("AAA", "BBB")) {
    expect_error(ledgr::ledgr_run(experiment(), params = list(buy = id), run_id = paste0("buy-", id)), paste0("current quantity or be zero: ", id),
      class = "ledgr_restricted_target")
  }
})

test_that("future-only membership changes identity but cannot rewrite earlier decisions or economic results", {
  current <- availability_membership(list("AAA"))
  future <- availability_membership(list("AAA", character()), days = c(1, 10))
  snapshots <- list(availability_snapshot(families = list(current)), availability_snapshot(families = list(future)))
  on.exit(lapply(snapshots, ledgr::ledgr_snapshot_close), add = TRUE)
  runs <- lapply(snapshots, function(snapshot) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      target <- ctx$hold()
      target[ctx$members] <- 1
      target
    }, universe = ledgr::ledgr_universe_members("U"), opening = ledgr::ledgr_opening(cash = 100),
      cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "future-invariance")
    on.exit(close(bt), add = TRUE)
    list(config_hash = ledgr:::config_hash(bt$config), tables = run_tables(bt))
  })
  expect_false(identical(ledgr::ledgr_snapshot_info(snapshots[[1]])$snapshot_hash,
    ledgr::ledgr_snapshot_info(snapshots[[2]])$snapshot_hash))
  expect_false(identical(runs[[1]]$config_hash, runs[[2]]$config_hash))
  expect_identical(runs[[1]]$tables, runs[[2]]$tables)
  expect_equal(runs[[1]]$tables$fills$qty, 1, tolerance = 0)
})

test_that("assume-effective knowledge fills missing values without replacing supplied evidence", {
  from <- as.POSIXct("2020-01-01", tz = "UTC")
  supplied <- as.POSIXct("2020-01-03", tz = "UTC")
  families <- list(
    ledgr::ledgr_facts_membership_intervals(data.frame(instrument_id = c("A", "B"), member = TRUE,
      effective_from = from, knowledge_time = c(supplied, as.POSIXct(NA, tz = "UTC"))), "U", knowledge = "assume_effective"),
    ledgr::ledgr_facts_trading_status(data.frame(instrument_id = c("A", "B"), status = "active", source = "venue",
      effective_from = from, knowledge_time = c(supplied, as.POSIXct(NA, tz = "UTC"))), knowledge = "assume_effective"),
    ledgr::ledgr_facts_lifetime(data.frame(instrument_id = c("A", "B"), assertion = "known_active",
      effective_from = from, knowledge_time = c(supplied, as.POSIXct(NA, tz = "UTC"))), knowledge = "assume_effective"))
  for (family in families) {
    expect_identical(family$rows$knowledge_time[match(c("A", "B"), family$rows$instrument_id)], c(supplied, from))
  }
})

test_that("the penultimate close fills at the final open and a target change at the terminal close records no fill", {
  snapshot <- availability_snapshot(list(AAA = c(10, 12, 14, 16)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-03T16:00:00Z") target[] <- 2
    if (ctx$ts_utc == "2020-01-04T16:00:00Z") target[] <- 3
    target
  }, opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_equal(fills$qty, 2, tolerance = 0)
  expect_equal(fills$price, 16, tolerance = 0)
  expect_identical(fills$ts_utc, as.POSIXct("2020-01-04 09:30:00", tz = "UTC"))
  d <- ledgr::ledgr_results(bt, "diagnostics")
  terminal <- d[d$reason_code == "final_pulse_no_execution", ]
  expect_identical(terminal$outcome, "no_fill")
  expect_equal(terminal$target, 3, tolerance = 0)
  expect_true(is.na(terminal$event_seq))
  expect_true(is.na(terminal$execution_ts_utc))
  expect_true(is.na(terminal$price))
})

# LDG-3368. Before source binding the knowledge check read the run store
# even when the fold consumed a separate file.
test_that("a private split run checks knowledge in the proved source before any attempt writes", {
  at <- as.POSIXct("2020-01-01", tz = "UTC")
  family <- ledgr::ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = at,
    assertion = "known_active"))
  clean <- availability_snapshot()
  unknown <- availability_snapshot(families = list(family))
  on.exit(ledgr::ledgr_snapshot_close(clean), add = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(unknown), add = TRUE)
  exp <- ledgr::ledgr_experiment(clean, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "control")
  cfg <- bt$config
  close(bt)
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  unknown_root <- ledgr::ledgr_snapshot_info(unknown)$snapshot_hash
  ledgr::ledgr_snapshot_close(clean)
  ledgr::ledgr_snapshot_close(unknown)
  cfg$db_path <- tempfile(fileext = ".duckdb")
  cfg$data$snapshot_db_path <- unknown$db_path
  cfg$data$snapshot_id <- unknown$snapshot_id
  cfg$data$snapshot_hash <- unknown_root
  invoke <- function(id) {
    ledgr:::ledgr_run_config(cfg, run_id = id, history_substrate = substrate,
      snapshot_source = cfg$data$snapshot_db_path)
  }
  expect_error(invoke("new"), class = "ledgr_fact_knowledge_missing")
  expect_equal(store_rows(cfg$db_path, "SELECT count(*) n FROM runs")$n, 0)
  # A conflicting same-ID fact in the destination must not veto a valid source.
  cfg$data <- bt$config$data
  cfg$data$snapshot_db_path <- clean$db_path
  with_store(cfg$db_path, function(con) {
    DBI::dbExecute(con, paste("INSERT INTO snapshot_lifetime",
      "(snapshot_id, fact_id, instrument_id, effective_from, knowledge_time, assertion, source, knowledge)",
      "VALUES (?, 'f', 'AAA', CURRENT_TIMESTAMP, NULL, 'known_active', 'test', 'evidenced')"),
      params = list(clean$snapshot_id))
  })
  invoke("live")
  expect_identical(store_rows(cfg$db_path, "SELECT status FROM runs")$status, "DONE")
  with_store(cfg$db_path, function(con) {
    DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING'")
  })
  # Warm proof is deliberately retained. The fact guard still runs, even
  # for a matching unfinished request with committed completion evidence.
  with_store(clean$db_path, function(con) {
    DBI::dbExecute(con, paste("INSERT INTO snapshot_lifetime",
      "(snapshot_id, fact_id, instrument_id, effective_from, knowledge_time, assertion, source, knowledge)",
      "VALUES (?, 'f', 'AAA', CURRENT_TIMESTAMP, NULL, 'known_active', 'test', 'evidenced')"),
      params = list(clean$snapshot_id))
  })
  evidence <- function() {
    lapply(c("runs", "run_provenance", "ledger_events", "run_telemetry",
      "run_completion", "run_diagnostics", "run_diagnostic_summary", "equity_curve"),
      function(table) store_rows(cfg$db_path, paste("SELECT * FROM", table)))
  }
  before <- evidence()
  expect_error(invoke("live"), class = "ledgr_fact_knowledge_missing")
  expect_identical(evidence(), before)
})
