# Private callers, public conditions and typed source-census boundaries
# contracts.md#contract-verification-store-and-codebase-gates
#
# Reference: the declared schema census and literal public condition aliases. Invariant: executable callers
# and empty census summaries. Negative: altered mode-branch records refuse.
#
# Not tested here: connection and format trust (test-store-gate-contracts.R); snapshot integrity
# (test-snapshot-verification-reuse.R).

ledgr_test_structure_inventory <- local({
  cached <- NULL
  function() {
    if (!is.null(cached)) return(cached)
    root <- ledgr_test_source_root()
    scanner <- new.env(parent = globalenv())
    sys.source(file.path(root, "tools", "codebase-structure.R"), envir = scanner)
    parsed <- list()
    scanner$parse <- function(text, ...) {
      value <- base::parse(text = text, ...)
      parsed[[length(parsed) + 1L]] <<- value
      value
    }
    scan <- scanner$ledgr_structure_scan(root)
    r_files <- list.files(file.path(root, "R"), pattern = "[.]R$", full.names = TRUE)
    cached <<- list(root = root, scan = scan, r_files = r_files,
      r_parsed = parsed[seq_along(r_files)], bind_rows = scanner$ledgr_census_bind_rows,
      schemas = scanner$ledgr_census_schemas(), summarize = scanner$ledgr_census_summary)
    cached
  }
})

testthat::test_that("Private helpers have callers and schema literals keep their declared persistence boundary", {
  ledgr_test_claim("LCL-0268", block = "LTB-0270",
    rule = "contract-verification-store-and-codebase-gates", kind = "invariant")
  inventory <- ledgr_test_structure_inventory()
  testthat::expect_gt(length(inventory$scan$helpers), 0L)
  testthat::expect_gt(length(inventory$scan$private_helpers), 0L)
  testthat::expect_identical(inventory$scan$orphan_helpers, character())

  literal_pattern <- paste0(
    "schema_version\\s*=\\s*1L\\b|",
    "snapshot\\$snapshot_schema_version\\),\\s*1L\\b|",
    "schema_version[^\\n]*%\\|\\|%\\s*1L\\b|",
    "schema_version\\s*=\\s*ledgr_universe_rule_schema_version\\b"
  )
  observed <- unlist(lapply(seq_along(inventory$r_files), function(i) {
    expressions <- inventory$r_parsed[[i]]
    unlist(lapply(expressions, function(expr) {
      if (!is.call(expr) || !identical(expr[[1L]], as.name("<-"))) return(character())
      text <- deparse(expr, width.cutoff = 500L)
      count <- sum(lengths(regmatches(text, gregexpr(literal_pattern, text, perl = TRUE))))
      rep(paste0("R/", basename(inventory$r_files[[i]]), ":", as.character(expr[[2L]])), count)
    }), use.names = FALSE)
  }), use.names = FALSE)
  census_path <- testthat::test_path(
    "fixtures", "schema-version-literal-census.csv"
  )
  census <- utils::read.csv(
    census_path,
    stringsAsFactors = FALSE,
    na.strings = character()
  )
  expected_locations <- paste(census$source_file, census$enclosing_function, sep = ":")
  testthat::expect_identical(sort(observed), sort(expected_locations))
  testthat::expect_false(anyDuplicated(paste(census$source_file, census$enclosing_object, census$field)) > 0L)
  testthat::expect_setequal(
    unique(census$classification),
    c("config_persisted", "memory_only")
  )
  testthat::expect_true(all(nzchar(census$enclosing_object)))
  testthat::expect_true(all(nzchar(census$field)))
  testthat::expect_true(all(nzchar(census$persistence_path)))
  testthat::expect_true(all(nzchar(census$disposition)))

  persisted <- census[census$classification == "config_persisted", , drop = FALSE]
  testthat::expect_identical(nrow(persisted), 1L)
  testthat::expect_identical(
    persisted$disposition,
    "fingerprinted_constant:ledgr_universe_rule_schema_version"
  )
  testthat::expect_identical(
    unname(ledgr:::ledgr_store_format_bindings()[[
      "ledgr_universe_rule_schema_version"
    ]]),
    1L
  )
})

testthat::test_that("public condition classes remain documented", {
  ledgr_test_claim("LCL-0269", block = "LTB-0271",
    rule = "contract-verification-store-and-codebase-gates", kind = "reference")
  inventory <- ledgr_test_structure_inventory()
  reference <- readLines(
    file.path(inventory$root, "R", "condition-reference.R"),
    warn = FALSE
  )
  alias_lines <- grep("^#' @aliases ", reference, value = TRUE)
  aliases <- unique(unlist(strsplit(
    sub("^#' @aliases ", "", alias_lines),
    "[[:space:]]+"
  )))
  descriptions <- unique(gsub(
    "`", "",
    unlist(regmatches(
      reference,
      gregexpr("`ledgr_[A-Za-z0-9_]+`", reference, perl = TRUE)
    ))
  ))
  public <- inventory$scan$condition_classes[
    !grepl("^ledgr_internal_", inventory$scan$condition_classes)
  ]
  testthat::expect_gt(length(public), 0L)
  testthat::expect_true("ledgr_strategy_error" %in% public)
  testthat::expect_setequal(setdiff(public, aliases), character())
  testthat::expect_setequal(setdiff(public, descriptions), character())
})

testthat::test_that("an empty census family remains a valid table", {
  ledgr_test_claim("LCL-0270", block = "LTB-0272",
    rule = "contract-verification-store-and-codebase-gates", kind = "reference")
  inventory <- ledgr_test_structure_inventory()
  empty <- lapply(inventory$schemas, function(schema) {
    inventory$bind_rows(list(), schema)
  })
  summary <- inventory$summarize(empty)

  testthat::expect_true(all(vapply(empty, inherits, logical(1), "data.frame")))
  testthat::expect_true(all(vapply(empty, nrow, integer(1)) == 0L))
  testthat::expect_identical(summary$rows, rep(0L, 6L))
  testthat::expect_identical(summary$findings, rep(0L, 6L))

  checker <- readLines(
    file.path(inventory$root, "tools", "check-codebase-contracts.R"),
    warn = FALSE
  )
  testthat::expect_match(
    paste(checker, collapse = "\n"),
    "version_rows <- ledgr_census_bind_rows\\(",
    perl = TRUE
  )
  testthat::expect_match(
    paste(checker, collapse = "\n"),
    "summary <- ledgr_census_summary\\(list\\(",
    perl = TRUE
  )
})

# The architectural branch census is owned by source review.
# ledgr-test-profile: review
testthat::test_that("execution-mode branches match the committed census record", {
  ledgr_test_claim("LCL-1600", block = "LTB-0331",
    rule = "contract-verification-store-and-codebase-gates", kind = "reference")
  root <- ledgr_test_source_root()
  scanner <- new.env(parent = globalenv())
  sys.source(file.path(root, "tools", "codebase-structure.R"), envir = scanner)
  sites <- scanner$ledgr_mode_branch_scan(root)
  testthat::expect_gt(sum(sites$kind == "branch"), 0L)
  testthat::expect_gt(sum(sites$kind == "flow"), 0L)
  testthat::expect_true(all(
    c("R/backtest-runner.R", "R/sweep.R", "R/walk-forward.R") %in% sites$file
  ))
  fold_files <- file.path("R", list.files(file.path(root, "R"), "^fold-.*[.]R$"))
  testthat::expect_true(all(c("R/fold-engine.R", "R/fold-loop.R", "R/fold-plan.R") %in% fold_files))
  testthat::expect_length(intersect(fold_files, sites$file), 0L)

  if (ledgr_test_checkout_context(root)) {
    record <- utils::read.csv(
      file.path(
        root, "dev", "bench", "v0_2_2_pre_cran_removal", "census",
        "mode_branches.csv"
      ),
      colClasses = "character",
      na.strings = character(),
      encoding = "UTF-8"
    )
    record$occurrence <- as.integer(record$occurrence)
    testthat::expect_true(scanner$ledgr_mode_branch_check(sites, record))
  } else {
    testthat::expect_false(dir.exists(file.path(root, "dev")))
  }

  # A synthetic source tree: each switch form is found, a matching record
  # passes, and one added branch or one removed site fails the check.
  probe <- withr::local_tempdir("ledgr-mode-branch-")
  dir.create(file.path(probe, "R"))
  probe_file <- file.path(probe, "R", "probe.R")
  base_source <- c(
    "probe_runner <- function(exp, services, history_substrate = NULL) {",
    "  use_dense <- !isTRUE(exp$availability$active)",
    "  if (use_dense) return(1)",
    "  if (services$availability_active && is.null(history_substrate)) 2",
    "  run(dispositions_active = ledgr_availability_config_active(exp))",
    "}"
  )
  writeLines(base_source, probe_file)
  recorded <- scanner$ledgr_mode_branch_scan(probe)
  testthat::expect_identical(
    recorded[, c("kind", "switch", "context")],
    data.frame(
      kind = c("branch", "branch", "flow", "flow", "flow"),
      switch = c(
        "$availability_active+is.null(history_substrate)", "alias:use_dense",
        "alias:use_dense", "availability$active",
        "ledgr_availability_config_active()"
      ),
      context = c(
        "if: services$availability_active && is.null(history_substrate)",
        "if: use_dense", "assign_target", "assign:use_dense",
        "arg:run:dispositions_active"
      ),
      stringsAsFactors = FALSE
    )
  )
  testthat::expect_true(scanner$ledgr_mode_branch_check(recorded, recorded))

  # A result reader may branch on the prepared execution-clock kind without
  # retaining any old execution mode. The prefilter must still walk it.
  clock_probe <- c(
    "probe_result <- function(cfg, history_substrate) {",
    "  clock_kind <- ledgr_execution_clock_kind_from_config(cfg)",
    "  if (identical(clock_kind, 'declared_sessions')) 1 else 2",
    "  local_kind <- history_substrate$clock_kind",
    "  if (identical(local_kind, 'bar_native')) 3 else 4",
    "}"
  )
  writeLines(clock_probe, probe_file)
  clock_sites <- scanner$ledgr_mode_branch_scan(probe)
  testthat::expect_true(nrow(clock_sites) > 0L)
  testthat::expect_true(all(clock_sites$owner == "probe_result"))
  testthat::expect_true(any(clock_sites$kind == "branch"))
  testthat::expect_true("clock_kind" %in% clock_sites$switch)
  testthat::expect_true("$clock_kind" %in% clock_sites$switch)
  testthat::expect_true("alias:local_kind" %in% clock_sites$switch)

  writeLines(base_source, probe_file)

  writeLines(
    c(base_source[1:5], "  if (!availability_active) 3", base_source[[6L]]),
    probe_file
  )
  added <- scanner$ledgr_mode_branch_scan(probe)
  testthat::expect_error(
    scanner$ledgr_mode_branch_check(added, recorded),
    "LEDGR_MODE_BRANCH_CENSUS_FAILED unrecorded=1 stale=0",
    fixed = TRUE
  )
  difference <- scanner$ledgr_mode_branch_compare(added, recorded)
  testthat::expect_identical(
    unlist(difference$unrecorded[1L, c("owner", "kind", "switch", "context")]),
    c(
      owner = "probe_runner", kind = "branch", switch = "availability_active",
      context = "if: !availability_active"
    )
  )
  writeLines(base_source[-4L], probe_file)
  testthat::expect_error(
    scanner$ledgr_mode_branch_check(scanner$ledgr_mode_branch_scan(probe), recorded),
    "LEDGR_MODE_BRANCH_CENSUS_FAILED unrecorded=0 stale=1",
    fixed = TRUE
  )

  # Check mode compares before it writes any record.
  checker <- paste(readLines(
    file.path(root, "tools", "check-codebase-contracts.R"),
    warn = FALSE
  ), collapse = "\n")
  check_at <- regexpr(
    "ledgr_mode_branch_check(mode_branch_sites, mode_branch_record)",
    checker, fixed = TRUE
  )
  write_at <- regexpr("dir.create(output, recursive = TRUE", checker, fixed = TRUE)
  testthat::expect_gt(check_at, 0L)
  testthat::expect_lt(check_at, write_at)
})
