availability_v201_scenarios <- list(
  direct = list(),
  direct_chunk4096 = list(chunk_rows = 4096L),
  interrupt_resume = list(interrupt_day = 6L),
  exception_rollback = list(fail_day = 7L),
  nonmember_increase_rollback = list(increase_day = 6L),
  resume_exception = list(interrupt_day = 5L, resume_fail_day = 8L),
  early_exit = list(exit_day = 7L),
  interrupt_resume_early_exit = list(interrupt_day = 6L, exit_day = 7L)
)

availability_v201_run_scenarios <- function() {
  out <- list()
  for (scenario in names(availability_v201_scenarios)) {
    args <- availability_v201_scenarios[[scenario]]
    chunk_rows <- args$chunk_rows %||% 7L
    args$chunk_rows <- NULL
    out[[scenario]] <- do.call(
      availability_v201_run_case,
      c(list(arm = "production", scenario = scenario, chunk_rows = chunk_rows), args)
    )
  }
  out
}

# ledgr-test-profile: heavy_protocol
testthat::test_that("ported fold witnesses preserve every persisted surface", {
  results <- availability_v201_run_scenarios()

  direct <- results[["direct"]]$final
  direct_large <- results[["direct_chunk4096"]]$final
  testthat::expect_identical(
    availability_v201_strip_run_id(direct$diagnostics),
    availability_v201_strip_run_id(direct_large$diagnostics)
  )

  summaries <- do.call(rbind, lapply(
    names(results),
    function(scenario) {
      chunk_rows <- availability_v201_scenarios[[scenario]]$chunk_rows %||%
        7L
      availability_v201_case_summary(
        results[[scenario]],
        scenario,
        "production",
        chunk_rows
      )
    }
  ))
  rownames(summaries) <- NULL
  sizing_counts <- vapply(results, function(x) {
    sum(x$final$diagnostics$stage == "sizing")
  }, integer(1L))
  testthat::expect_true(all(sizing_counts %in% 0:1))
  testthat::expect_identical(unname(sizing_counts[["direct"]]), 1L)
  summaries$diagnostics <- summaries$diagnostics - unname(
    sizing_counts[match(summaries$scenario, names(results))]
  )
  summaries <- summaries[order(summaries$scenario, summaries$arm), ]
  rownames(summaries) <- NULL
  expected <- utils::read.csv(
    testthat::test_path(
      "fixtures",
      "availability-v0-2-0-1",
      "scenario-summary.csv"
    ),
    stringsAsFactors = FALSE,
    check.names = FALSE
  )
  expected <- expected[expected$arm == "block", , drop = FALSE]
  expected$arm <- "production"
  rownames(expected) <- NULL
  availability_v201_expect_frozen(summaries, expected)

  perturbed <- expected
  perturbed$diagnostics[[1L]] <- perturbed$diagnostics[[1L]] + 1L
  testthat::expect_error(
    availability_v201_assert_frozen(summaries, perturbed),
    "frozen witness mismatch"
  )
})

# ledgr-test-profile: review
testthat::test_that("direct persisted rows match the reviewed baseline", {
  result <- availability_v201_run_case("production", "direct", 7L)$final
  fixture_dir <- testthat::test_path(
    "fixtures",
    "availability-v0-2-0-1"
  )
  surfaces <- c(
    "diagnostics", "events", "equity", "completion", "identity"
  )
  # LDG-2403 registered 1e-10 for harmless accounting-order noise. Keep exact
  # identity for every frozen field except the one derived value whose summation
  # order changed with delta-maintained basis.
  accounting_tolerance <- 1e-10
  for (surface in surfaces) {
    expected <- utils::read.csv(
      file.path(fixture_dir, paste0(surface, ".csv")),
      colClasses = "character",
      na.strings = NULL,
      stringsAsFactors = FALSE,
      check.names = FALSE
    )
    actual <- availability_v201_freeze_frame(result[[surface]])
    if (identical(surface, "diagnostics")) {
      testthat::expect_identical(
        as.integer(actual$diagnostic_seq),
        seq_len(nrow(actual))
      )
      actual <- actual[actual$stage != "sizing", , drop = FALSE]
      rownames(actual) <- NULL
      actual$diagnostic_seq <- expected$diagnostic_seq
    }
    if (identical(surface, "identity")) {
      expected_metric <- ledgr:::ledgr_json_read_nested(
        expected$metric_context_json[[1L]]
      )
      actual_metric <- ledgr:::ledgr_json_read_nested(
        actual$metric_context_json[[1L]]
      )
      testthat::expect_identical(
        expected_metric$calendar$label,
        "US equity daily"
      )
      testthat::expect_identical(
        actual_metric$calendar$label,
        "US equity daily (default)"
      )
      actual_metric$calendar$label <- expected_metric$calendar$label
      testthat::expect_identical(actual_metric, expected_metric)
      actual$metric_context_json <- expected$metric_context_json
      testthat::expect_identical(expected$engine_version, "0.2.0.1")
      actual$engine_version <- NULL
      expected$engine_version <- NULL
      # Cut 16 deliberately replaces schema 118 with the current-only schema
      # 123 (LDG-3064 retired the stored hydration column; Cut 17 LDG-3085
      # changed corporate-action knowledge provenance). The frozen evidence remains unchanged; all other persisted
      # identity fields stay under exact comparison below.
      # Cut 28 (pulse plumbing Section 5 Q4 and R8, LR-12; LDG-3286 row R011)
      # advances the current-only schema to 126 and removes the runs
      # execution_mode column with the retired modes: the frozen run records
      # audit_log there, the current run has no such column.
      testthat::expect_identical(expected$schema_version, "118")
      testthat::expect_identical(actual$schema_version, "126")
      actual$schema_version <- NULL
      expected$schema_version <- NULL
      testthat::expect_identical(expected$execution_mode, "audit_log")
      testthat::expect_false("execution_mode" %in% names(actual))
      expected$execution_mode <- NULL
      # LDG-2851 renamed `ctx$positions` to `ctx$position` after the
      # freeze, so the witness strategy's source differs by exactly that
      # rename, and so do the values derived from it: the source hash, the
      # strategy key and the config hash. The frozen evidence stays as
      # recorded; every other identity value must still match exactly.
      expected_config <- ledgr:::ledgr_json_read_nested(expected$config_json)
      actual_config <- ledgr:::ledgr_json_read_nested(actual$config_json)
      current_source <- actual_config$strategy$provenance$strategy_source
      testthat::expect_match(current_source, "ctx$member", fixed = TRUE)
      testthat::expect_match(current_source, "ctx$buyable", fixed = TRUE)
      testthat::expect_match(current_source, "ctx$position", fixed = TRUE)
      testthat::expect_no_match(current_source, "ctx$vec", fixed = TRUE)
      for (derived in c("strategy_source", "strategy_source_hash")) {
        expected_config$strategy$provenance[[derived]] <- NULL
        actual_config$strategy$provenance[[derived]] <- NULL
      }
      expected_config$strategy$params$strategy_key <- NULL
      actual_config$strategy$params$strategy_key <- NULL
      # The frozen helper used the retired soft-stop option and qualified as
      # Tier 1. Its current replacement raises a real interrupt through a
      # captured package function, which preflight correctly classifies as
      # Tier 2. This is provenance only; the exact persisted run surfaces are
      # compared below after acknowledging that intentional retirement.
      testthat::expect_identical(
        expected_config$strategy$provenance$reproducibility_level,
        "tier_1"
      )
      testthat::expect_identical(
        actual_config$strategy$provenance$reproducibility_level,
        "tier_2"
      )
      actual_config$strategy$provenance$reproducibility_level <-
        expected_config$strategy$provenance$reproducibility_level
      testthat::expect_identical(
        actual_config$strategy_state,
        ledgr:::ledgr_json_read_nested(canonical_json(list(
          rule_version = 1L,
          fields = list()
        )))
      )
      actual_config$strategy_state <- NULL
      # LDG-2953 and LDG-2954 advanced both policy identities to schema 2.
      # The frozen run keeps its schema-1 record. The current run declares the
      # refusing terminal and exhaustion choices that reproduce the recorded
      # stops under schema 2 (see availability_v201_run_case()).
      testthat::expect_identical(expected_config$corporate_actions$policy_schema_version, 1L)
      testthat::expect_identical(
        actual_config$corporate_actions,
        ledgr:::ledgr_json_read_nested(canonical_json(
          ledgr:::ledgr_corporate_action_policy_identity(
            ledgr_corporate_actions(held_terminal_position = "refuse")
          )
        ))
      )
      frozen_valuation <- expected_config$availability$valuation_policy
      testthat::expect_identical(frozen_valuation$schema_version, 1L)
      testthat::expect_identical(
        actual_config$availability$valuation_policy,
        ledgr:::ledgr_json_read_nested(canonical_json(unclass(
          ledgr_valuation_stale(frozen_valuation$max_sessions, exhausted = "refuse")
        )))
      )
      expected_config$corporate_actions <- actual_config$corporate_actions <- NULL
      expected_config$availability$valuation_policy <- NULL
      actual_config$availability$valuation_policy <- NULL
      # The frozen run was sealed without a price basis; the current fixture
      # declares split_adjusted (LDG-3012), which enters only the data section.
      testthat::expect_null(expected_config$data$price_basis)
      testthat::expect_identical(actual_config$data$price_basis, "split_adjusted")
      actual_config$data["price_basis"] <- list(NULL)
      # Identity rule 4 records the causal-history policy in addition to the
      # retention identity, binds function captures, and retains the sealed hash;
      # the frozen rule-1 run has neither.
      testthat::expect_null(expected_config$identity_rule_version)
      testthat::expect_identical(as.integer(actual_config$identity_rule_version), 6L)
      # Identity rule 6 (Cut 28; LR-12, LR-20) carries no mode or checkpoint
      # field: the frozen run's engine.execution_mode and
      # engine.checkpoint_every are absent from the current config.
      testthat::expect_identical(expected_config$engine$execution_mode, "audit_log")
      testthat::expect_identical(as.integer(expected_config$engine$checkpoint_every), 10000L)
      testthat::expect_false(any(c("execution_mode", "checkpoint_every") %in% names(actual_config$engine)))
      expected_config$engine$execution_mode <- NULL
      expected_config$engine$checkpoint_every <- NULL
      testthat::expect_null(expected_config$history)
      testthat::expect_identical(
        actual_config$history,
        ledgr:::ledgr_json_read_nested(canonical_json(
          ledgr:::ledgr_history_policy_identity(ledgr_history_policy())
        ))
      )
      testthat::expect_null(expected_config$data$snapshot_hash)
      testthat::expect_true(is.character(actual_config$data$snapshot_hash) && nzchar(actual_config$data$snapshot_hash))
      # Rule 4 retains the rule-3 removal of the feature-retention switch.
      testthat::expect_true(isTRUE(expected_config$features$persist))
      expected_config$features$persist <- NULL
      actual_config$identity_rule_version <- NULL
      actual_config$history <- NULL
      actual_config$data <- actual_config$data[names(expected_config$data)]
      testthat::expect_identical(actual_config, expected_config)
      actual$config_json <- expected$config_json <- NULL
      actual$config_hash <- expected$config_hash <- NULL
    }
    if (identical(surface, "equity")) {
      tolerant_column <- "unrealized_pnl"
      testthat::expect_identical(
        actual[, setdiff(names(actual), tolerant_column), drop = FALSE],
        expected[, setdiff(names(expected), tolerant_column), drop = FALSE],
        info = surface
      )
      actual_value <- suppressWarnings(as.numeric(actual[[tolerant_column]]))
      expected_value <- suppressWarnings(as.numeric(expected[[tolerant_column]]))
      actual_value[actual[[tolerant_column]] == "<NA>"] <- NA_real_
      expected_value[expected[[tolerant_column]] == "<NA>"] <- NA_real_
      testthat::expect_equal(
        actual_value,
        expected_value,
        tolerance = accounting_tolerance,
        info = paste(surface, tolerant_column)
      )
    } else {
      testthat::expect_identical(actual, expected, info = surface)
    }
    perturbed <- expected
    perturbed[[1L]][[1L]] <- paste0(perturbed[[1L]][[1L]], "-perturbed")
    testthat::expect_error(
      availability_v201_assert_frozen(actual, perturbed),
      "frozen witness mismatch",
      info = surface
    )
  }

  token <- with(
    result$diagnostics,
    stage == "execution" &
      outcome == "no_fill" &
      reason_code == "execution_bar_missing"
  )
  testthat::expect_true(any(token))
})

testthat::test_that("run identity excludes exactly the three registered fields", {
  raw <- data.frame(
    run_id = "witness",
    created_at_utc = "2021-01-01T00:00:00Z",
    archived_at_utc = NA_character_,
    config_hash = "hash",
    config_json = yyjsonr::write_json_str(
      list(
        db_path = "store.duckdb",
        data = list(
          snapshot_db_path = "snapshot.duckdb",
          snapshot_id = "witness"
        ),
        strategy = list(kind = "functional")
      ),
      auto_unbox = TRUE
    ),
    stringsAsFactors = FALSE
  )
  normalized <- availability_v201_normalize_identity(raw)
  testthat::expect_identical(
    setdiff(names(raw), names(normalized)),
    "created_at_utc"
  )
  config <- yyjsonr::read_json_str(normalized$config_json)
  testthat::expect_false("db_path" %in% names(config))
  testthat::expect_false("snapshot_db_path" %in% names(config$data))
  testthat::expect_identical(config$data$snapshot_id, "witness")
  testthat::expect_identical(config$strategy$kind, "functional")
  testthat::expect_true(all(c(
    "run_id", "archived_at_utc", "config_hash", "config_json"
  ) %in% names(normalized)))
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("ported failures roll back and nonterminal attempts restart fresh", {
  exception <- availability_v201_run_case(
    "production",
    "exception_rollback",
    7L,
    fail_day = 7L
  )
  nonmember <- availability_v201_run_case(
    "production",
    "nonmember_increase_rollback",
    7L,
    increase_day = 6L
  )
  resumed <- availability_v201_run_case(
    "production",
    "resume_exception",
    7L,
    interrupt_day = 5L,
    resume_fail_day = 8L
  )

  testthat::expect_s3_class(exception$first_error, "ledgr_strategy_error")
  testthat::expect_s3_class(
    nonmember$first_error,
    "ledgr_nonmember_exposure_increase"
  )
  testthat::expect_s3_class(resumed$resume_error, "ledgr_strategy_error")
  expected_reasons <- c("fold_exception", "nonmember_exposure_increase")
  for (i in seq_along(expected_reasons)) {
    result <- list(exception, nonmember)[[i]]
    testthat::expect_identical(result$final$identity$status, "FAILED")
    testthat::expect_equal(nrow(result$final$diagnostics), 1L)
    testthat::expect_identical(
      result$final$diagnostics$reason_code,
      expected_reasons[[i]]
    )
    testthat::expect_equal(nrow(result$final$events), 0L)
  }
  testthat::expect_identical(resumed$first$identity$status, "FAILED")
  testthat::expect_identical(resumed$final$identity$status, "FAILED")
  testthat::expect_false(identical(resumed$final$diagnostics, resumed$first$diagnostics))
  testthat::expect_identical(
    resumed$final$diagnostics$reason_code[[nrow(resumed$final$diagnostics)]],
    "fold_exception"
  )
  testthat::expect_equal(nrow(resumed$first$equity), 0L)
  testthat::expect_equal(nrow(resumed$final$equity), 0L)
})
