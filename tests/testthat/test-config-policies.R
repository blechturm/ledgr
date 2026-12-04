# Config policies: corporate-action, valuation and history policies and the
# identity they carry.
# contracts.md#contract-config-policies
#
# Independent reference: the documented defaults, choices, policy IDs and
# refusal classes, as literals.

# A flat run on constant bars; its stored config is the base the identity
# checks vary.
policy_base_config <- function() {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))),
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
                                 opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "policy-base")
  on.exit(close(bt), add = TRUE)
  unclass(bt$config)
}

# Runs one flat experiment per entry of `policies` on one snapshot (NULL: the
# argument omitted) and returns, for each, the corporate-action block of the
# reopened run's stored config and the run's stored config hash.
policy_runs <- function(policies) {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))),
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  lapply(seq_along(policies), function(i) {
    args <- list(snapshot, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 1000),
                 cost_model = ledgr::ledgr_cost_zero(), corporate_action_policy = policies[[i]])
    run_id <- paste0("policy-", i)
    close(ledgr::ledgr_run(do.call(ledgr::ledgr_experiment, args[!vapply(args, is.null, logical(1))]), run_id = run_id))
    reopened <- ledgr::ledgr_run_open(snapshot, run_id)
    on.exit(close(reopened), add = TRUE)
    stored <- reopened$config$corporate_actions
    list(stored = stored[order(names(stored))], hash = ledgr::ledgr_run_info(snapshot, run_id)$config_hash)
  })
}

# A list with its names in sorted order, as the stored config reads back.
sorted <- function(x) x[order(names(x))]

terminal_map <- c(bankruptcy = "write_off", acquired = "haircut", default = "last_permissible")

test_that("a held-terminal map keeps its labels in order with v002 policy IDs and its haircut fraction", {
  policy <- ledgr::ledgr_corporate_actions(held_terminal_position = terminal_map, haircut = 0.25)
  expect_identical(policy$policy_schema_version, 2L)
  expect_identical(policy$held_terminal_position, terminal_map)
  expect_identical(policy$haircut, 0.25)
  expect_identical(policy$identity$held_terminal_position, list(
    labels = c("bankruptcy", "acquired", "default"),
    policy_ids = c("ledgr.corporate_action.held_terminal_position.write_off.v002",
                   "ledgr.corporate_action.held_terminal_position.haircut.v002",
                   "ledgr.corporate_action.held_terminal_position.last_permissible.v002")
  ))
  expect_identical(policy$identity$haircut_fraction, 0.25)
  expect_identical(ledgr::ledgr_corporate_actions(held_terminal_position = terminal_map, haircut = 0.25), policy)
  # One choice is the map holding only its default entry.
  expect_identical(ledgr::ledgr_corporate_actions(held_terminal_position = "write_off"),
                   ledgr::ledgr_corporate_actions(held_terminal_position = c(default = "write_off")))
  # Only an exact sealed label selects its entry; anything else takes the default.
  resolved <- ledgr:::ledgr_corporate_action_resolve_terminal(
    terminal_map, c("bankruptcy", "Bankruptcy", " bankruptcy", "acquired", "merger", NA, ""))
  expect_identical(unname(resolved), c("write_off", "last_permissible", "last_permissible", "haircut",
                                       "last_permissible", "last_permissible", "last_permissible"))
  # The boundary fractions are accepted.
  expect_identical(ledgr::ledgr_corporate_actions(held_terminal_position = "haircut", haircut = 0)$haircut, 0)
  expect_identical(ledgr::ledgr_corporate_actions(held_terminal_position = "haircut", haircut = 1)$haircut, 1)
})

test_that("the research and strict presets are closed", {
  research <- ledgr::ledgr_corporate_actions_research()
  strict <- ledgr::ledgr_corporate_actions_strict()
  axes <- c("cash_amount", "cash_posting", "held_terminal_position", "unsupported_quantity", "frozen_terminal_position")
  expect_identical(unname(unlist(research[axes])),
                   c("gross", "effective_close", "last_permissible", "report_only", "write_off"))
  expect_identical(research$held_terminal_position, c(default = "last_permissible"))
  expect_null(research$haircut)
  expect_identical(unname(unlist(strict[axes])), rep("refuse", 5L))
  expect_identical(strict$held_terminal_position, c(default = "refuse"))

  # Cash and frozen-position IDs keep v001; the held-terminal and
  # unsupported-quantity triggers widened, so their IDs are v002.
  expect_identical(research$identity$cash_amount, "ledgr.corporate_action.cash_amount.gross.v001")
  expect_identical(research$identity$cash_posting, "ledgr.corporate_action.cash_posting.effective_close.v001")
  expect_identical(research$identity$frozen_terminal_position,
                   "ledgr.corporate_action.frozen_terminal_position.write_off.v001")
  expect_identical(research$identity$unsupported_quantity,
                   "ledgr.corporate_action.unsupported_quantity.report_only.v002")
  expect_identical(research$identity$held_terminal_position$policy_ids,
                   "ledgr.corporate_action.held_terminal_position.last_permissible.v002")
})

test_that("a run stores the supplied policy, research by default, and labels, order, choices and fraction move its hash", {
  ids <- function(axis, choices, version) sprintf("ledgr.corporate_action.%s.%s.%s", axis, choices, version)
  research_block <- list(
    cash_amount = ids("cash_amount", "gross", "v001"), cash_posting = ids("cash_posting", "effective_close", "v001"),
    frozen_terminal_position = ids("frozen_terminal_position", "write_off", "v001"),
    held_terminal_position = list(labels = "default",
                                  policy_ids = ids("held_terminal_position", "last_permissible", "v002")),
    policy_schema_version = 2L, unsupported_quantity = ids("unsupported_quantity", "report_only", "v002"))
  map_block <- research_block
  map_block$held_terminal_position <- list(labels = c("bankruptcy", "acquired", "default"),
                                           policy_ids = ids("held_terminal_position",
                                                            c("write_off", "haircut", "last_permissible"), "v002"))
  map_block$haircut_fraction <- 0.25

  variants <- list(
    label_text = ledgr::ledgr_corporate_actions(
      held_terminal_position = c(Bankruptcy = "write_off", acquired = "haircut", default = "last_permissible"),
      haircut = 0.25),
    label_order = ledgr::ledgr_corporate_actions(held_terminal_position = terminal_map[c(2L, 1L, 3L)], haircut = 0.25),
    default_first = ledgr::ledgr_corporate_actions(held_terminal_position = terminal_map[c(3L, 1L, 2L)], haircut = 0.25),
    choice = ledgr::ledgr_corporate_actions(
      held_terminal_position = c(bankruptcy = "last_mark", acquired = "haircut", default = "last_permissible"),
      haircut = 0.25),
    fraction = ledgr::ledgr_corporate_actions(held_terminal_position = terminal_map, haircut = 0.5),
    frozen = ledgr::ledgr_corporate_actions(held_terminal_position = terminal_map, haircut = 0.25,
                                            frozen_terminal_position = "last_mark")
  )
  one_axis <- list(ledgr::ledgr_corporate_actions(cash_amount = "refuse"),
                   ledgr::ledgr_corporate_actions(cash_posting = "next_open"),
                   ledgr::ledgr_corporate_actions(held_terminal_position = "last_mark"),
                   ledgr::ledgr_corporate_actions(unsupported_quantity = "refuse"),
                   ledgr::ledgr_corporate_actions(frozen_terminal_position = "refuse"))
  runs <- policy_runs(c(
    list(ledgr::ledgr_corporate_actions(held_terminal_position = terminal_map, haircut = 0.25), NULL), variants, one_axis,
    list(ledgr::ledgr_corporate_actions(held_terminal_position = "haircut", haircut = 1L),
         ledgr::ledgr_corporate_actions(held_terminal_position = "haircut", haircut = 1))))
  hashes <- vapply(runs, `[[`, character(1), "hash")
  expect_identical(runs[[1L]]$stored, sorted(map_block))
  # Without a policy argument the run carries the research preset.
  expect_identical(runs[[2L]]$stored, sorted(research_block))

  # Each variant of the map, and each one-axis change from research, has its own hash.
  expect_identical(anyDuplicated(hashes[1:13]), 0L)
  # The fraction is a number: 1L and 1 are one identity.
  expect_identical(hashes[[14L]], hashes[[15L]])
  expect_identical(runs[[15L]]$stored$haircut_fraction, 1)
})

test_that("a malformed corporate-action policy refuses with the policy class", {
  invalid <- list(
    list(held_terminal_position = c(a = "write_off", a = "last_mark", default = "refuse")),
    list(held_terminal_position = c(bankruptcy = "write_off")),
    list(held_terminal_position = c(bankruptcy = "write_off", Default = "last_mark")),
    list(held_terminal_position = c(default = "zero")),
    list(held_terminal_position = "writeoff"),
    list(held_terminal_position = c(default = "write-off")),
    list(held_terminal_position = "Write_off"),
    list(held_terminal_position = c("write_off", "last_mark")),
    list(held_terminal_position = c("write_off", default = "last_mark")),
    list(held_terminal_position = stats::setNames(c("write_off", "last_mark"), c(NA, "default"))),
    list(held_terminal_position = list(default = "write_off")),
    list(held_terminal_position = character()),
    list(held_terminal_position = NA_character_),
    list(held_terminal_position = "haircut"),
    list(held_terminal_position = "haircut", haircut = NA_real_),
    list(held_terminal_position = "haircut", haircut = Inf),
    list(held_terminal_position = "haircut", haircut = -0.01),
    list(held_terminal_position = "haircut", haircut = 1.01),
    list(held_terminal_position = "haircut", haircut = c(0.1, 0.2)),
    list(held_terminal_position = "haircut", haircut = "0.1"),
    list(held_terminal_position = "write_off", haircut = 0.1),
    list(frozen_terminal_position = "haircut"),
    list(frozen_terminal_position = "last_permissible"),
    list(frozen_terminal_position = c(default = "write_off")),
    list(cash_amount = "gr"),
    list(cash_posting = function() NULL)
  )
  for (i in seq_along(invalid)) {
    expect_error(do.call(ledgr::ledgr_corporate_actions, invalid[[i]]),
                 class = "ledgr_invalid_corporate_action_policy", label = paste("case", i))
  }

  # A policy edited after construction no longer matches its identity.
  edited_fraction <- ledgr::ledgr_corporate_actions(held_terminal_position = terminal_map, haircut = 0.25)
  edited_fraction$haircut <- 0.3
  edited_identity <- ledgr::ledgr_corporate_actions_research()
  edited_identity$identity$cash_amount <- "gross"
  for (edited in list(edited_fraction, edited_identity)) {
    expect_error(ledgr:::ledgr_validate_corporate_action_policy(edited), class = "ledgr_invalid_corporate_action_policy")
  }
})

test_that("stale valuation freezes exhausted marks by default, refuses on request and both move run identity", {
  freeze <- ledgr::ledgr_valuation_stale(2)
  expect_identical(unclass(freeze), list(schema_version = 2L, type_id = "stale_sessions", max_sessions = 2L,
                                         exhausted = "freeze"))
  expect_identical(ledgr::ledgr_valuation_stale(2, exhausted = "freeze"), freeze)
  expect_identical(ledgr::ledgr_valuation_stale(2, exhausted = "refuse")$exhausted, "refuse")
  expect_identical(ledgr::ledgr_valuation_stale()$max_sessions, 5L)
  expect_identical(ledgr::ledgr_valuation_stale(0)$max_sessions, 0L)
  expect_output(print(ledgr::ledgr_valuation_stale(2, exhausted = "refuse")), "Exhausted marks: refuse", fixed = TRUE)
  for (bad in list(-1, 1.5, NA_real_, Inf, "2", c(1, 2), NULL)) {
    expect_error(ledgr::ledgr_valuation_stale(bad), class = "ledgr_invalid_valuation_policy")
  }
  for (bad in list("Freeze", "f", "frozen", "stop", NA_character_, NULL, c("freeze", "refuse"), 1, TRUE, c(x = "freeze"))) {
    expect_error(ledgr::ledgr_valuation_stale(2, exhausted = bad), class = "ledgr_invalid_valuation_policy")
  }

  # Two runs on a snapshot with declared sessions, one per exhaustion choice.
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open",
    session_open = "09:30:00", session_close = "16:00:00", knowledge_time = pulses - 86400), venue_id = "XNYS")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 4)), start = "2024-01-01 16:00:00"),
                                            facts = ledgr::ledgr_facts(sessions), price_basis = "split_adjusted",
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  run_config <- function(policy, run_id) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), opening = ledgr::ledgr_opening(cash = 1000),
                                   cost_model = ledgr::ledgr_cost_zero(), valuation_policy = policy)
    bt <- ledgr::ledgr_run(exp, run_id = run_id)
    on.exit(close(bt), add = TRUE)
    unclass(bt$config)
  }
  frozen <- run_config(freeze, "freeze")
  refused <- run_config(ledgr::ledgr_valuation_stale(2, exhausted = "refuse"), "refuse")
  expect_identical(frozen$availability$valuation_policy, unclass(freeze))
  expect_identical(refused$availability$valuation_policy$exhausted, "refuse")
  expect_false(identical(ledgr:::config_hash(frozen), ledgr:::config_hash(refused)))

  # A schema-1 record is invalid, not migrated: as a policy object, and in a
  # stored config.
  for (old in list(list(schema_version = 1L, type_id = "stale_sessions", max_sessions = 2L),
                   list(schema_version = 1L, type_id = "stale_sessions", max_sessions = 2L, exhausted = "freeze"))) {
    expect_error(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
                                         opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero(),
                                         valuation_policy = structure(old, class = c("ledgr_valuation_policy", "list"))),
                 class = "ledgr_invalid_valuation_policy")
  }
  stored <- frozen
  stored$availability$valuation_policy <- list(schema_version = 1L, type_id = "stale_sessions", max_sessions = 2L)
  expect_error(ledgr:::ledgr_validate_config(stored), "valuation policy schema 2", class = "ledgr_policy_schema_mismatch")
})

test_that("a current config carries the schema-2 corporate-action policy, never a missing or older one", {
  base <- policy_base_config()
  expect_identical(base$corporate_actions$policy_schema_version, 2L)
  expect_error(ledgr:::ledgr_validate_config(base), NA)
  older <- base
  older$corporate_actions$policy_schema_version <- 1L
  expect_error(ledgr:::ledgr_validate_config(older), "corporate-action policy schema 2",
               class = "ledgr_policy_schema_mismatch")
  missing <- base
  missing$corporate_actions <- NULL
  expect_error(ledgr:::ledgr_validate_config(missing), "corporate_actions", class = "ledgr_invalid_config")
})

test_that("the history policy defaults to a five-session price carry and validates each stage", {
  default <- ledgr::ledgr_history_policy()
  expect_s3_class(default, "ledgr_history_policy")
  expect_identical(default$price_carry, 5L)
  expect_null(default$output_carry)
  expect_null(default$segment_limit)
  # NULL disables a stage; a whole number is stored as an integer.
  expect_null(ledgr::ledgr_history_policy(price_carry = NULL)$price_carry)
  both <- ledgr::ledgr_history_policy(price_carry = 3, output_carry = 2, segment_limit = 100)
  expect_identical(c(both$price_carry, both$output_carry, both$segment_limit), c(3L, 2L, 100L))
  for (bad in list(0, -1, 1.5, NA, Inf, 2^31, "3", c(1, 2))) {
    expect_error(ledgr::ledgr_history_policy(price_carry = bad), class = "ledgr_invalid_history_policy")
    expect_error(ledgr::ledgr_history_policy(output_carry = bad), class = "ledgr_invalid_history_policy")
    expect_error(ledgr::ledgr_history_policy(segment_limit = bad), class = "ledgr_invalid_history_policy")
  }
})

test_that("an omitted history policy and the explicit default give one run identity, a changed policy another", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))),
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  run_hash <- function(run_id, ...) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 1000),
                                   cost_model = ledgr::ledgr_cost_zero(), ...)
    close(ledgr::ledgr_run(exp, run_id = run_id))
    ledgr::ledgr_run_info(snapshot, run_id)$config_hash
  }
  omitted <- run_hash("omitted")
  expect_identical(run_hash("explicit", history_policy = ledgr::ledgr_history_policy()), omitted)
  changed <- c(run_hash("no_carry", history_policy = ledgr::ledgr_history_policy(price_carry = NULL)),
               run_hash("output", history_policy = ledgr::ledgr_history_policy(output_carry = 2L)),
               run_hash("limit", history_policy = ledgr::ledgr_history_policy(segment_limit = 100L)))
  expect_false(any(changed == omitted))
  expect_identical(anyDuplicated(changed), 0L)
})
