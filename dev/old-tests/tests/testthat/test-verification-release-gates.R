# Test selection, claims, coverage and release evidence
# contracts.md#contract-verification-release-gates
#
# Reference: synthetic registry and source-layout inputs. Negative: malformed metadata, missing evidence
# and runner mutations refuse.
#
# Not tested here: product source-census gates (test-verification-store-and-codebase-gates.R); execution
# behavior (test-fold-entry.R).

ledgr_test_coverage_script <- function() {
  candidates <- c(
    file.path("tools", "check-coverage.R"),
    file.path(Sys.getenv("GITHUB_WORKSPACE", ""), "tools", "check-coverage.R"),
    file.path("..", "..", "tools", "check-coverage.R")
  )
  for (candidate in candidates) {
    if (nzchar(candidate) && file.exists(candidate)) {
      return(candidate)
    }
  }
  testthat::skip("coverage helper source unavailable in installed-package test context")
}

# Starts a child R process under coverage.
# ledgr-test-profile: review
testthat::test_that("coverage gives a child R process its own trace directory and removes it afterwards", {
  ledgr_test_claim("LCL-0504", block = "LTB-0513",
    rule = "contract-verification-release-gates", kind = "reference")
  testthat::skip_if_not_installed("covr")
  withr::local_envvar(c(R_COVR = "true", COVERAGE_DIR = NA_character_))
  output <- ledgr_test_system2(
    file.path(R.home("bin"), "Rscript"),
    c("--vanilla", "-e", shQuote("cat(Sys.getenv('COVERAGE_DIR'))")),
    stdout = TRUE,
    stderr = TRUE
  )
  child_coverage <- paste(output, collapse = "")
  testthat::expect_true(nzchar(child_coverage))
  testthat::expect_match(
    basename(child_coverage),
    "^ledgr-covr-child-",
    perl = TRUE
  )
  testthat::expect_false(dir.exists(child_coverage))
})

testthat::test_that("the coverage helper honours its retry budget and restores a CRAN-profile caller environment", {
  ledgr_test_claim("LCL-2003", block = "LTB-2003",
    rule = "contract-verification-release-gates", kind = "reference")
  local({
    local({
      source(ledgr_test_coverage_script())

      attempts <- 0L
      coverage <- ledgr_collect_coverage(
        package_coverage = function() {
          attempts <<- attempts + 1L
          if (attempts < 3L) stop("temporary coverage shard failure")
          list(ok = TRUE)
        },
        attempts = 3L
      )

      testthat::expect_equal(attempts, 3L)
      testthat::expect_equal(coverage, list(ok = TRUE))
    })

    # Also covers: coverage helper defaults to one collection attempt
    local({
      source(ledgr_test_coverage_script())

      old <- Sys.getenv("LEDGR_COVERAGE_ATTEMPTS", unset = NA_character_)
      on.exit(
        {
          if (is.na(old)) {
            Sys.unsetenv("LEDGR_COVERAGE_ATTEMPTS")
          } else {
            Sys.setenv(LEDGR_COVERAGE_ATTEMPTS = old)
          }
        },
        add = TRUE
      )

      Sys.unsetenv("LEDGR_COVERAGE_ATTEMPTS")

      testthat::expect_identical(ledgr_coverage_attempts(), 1L)
    })
  })

  local({
    source(ledgr_test_coverage_script())

    testthat::expect_error(
      ledgr_collect_coverage(
        package_coverage = function() stop("permanent coverage failure"),
        attempts = 2L
      ),
      "permanent coverage failure"
    )
  })

  local({
    source(ledgr_test_coverage_script())

    vars <- c(
      "LEDGR_CRAN_LIBRARY",
      "LEDGR_CRAN_LIBRARY_MANIFEST",
      "LEDGR_CRAN_WORKDIR"
    )
    old <- Sys.getenv(vars, unset = NA_character_)
    old_warning_length <- getOption("warning.length")
    on.exit(
      {
        Sys.unsetenv(vars)
        present <- !is.na(old)
        if (any(present)) do.call(Sys.setenv, as.list(old[present]))
        options(warning.length = old_warning_length)
      },
      add = TRUE
    )
    do.call(Sys.setenv, as.list(stats::setNames(rep("cran-only", 3L), vars)))

    observed <- ledgr_with_ordinary_coverage_env(list(
      values = Sys.getenv(vars, unset = "missing"),
      warning_length = getOption("warning.length")
    ))

    testthat::expect_identical(unname(observed$values), rep("missing", 3L))
    testthat::expect_identical(observed$warning_length, 8170L)
    testthat::expect_identical(unname(Sys.getenv(vars)), rep("cran-only", 3L))
  })
})

testthat::test_that("control-plane metadata fails closed", {
  ledgr_test_claim("LCL-1624", block = "LTB-1624",
    rule = "contract-verification-release-gates", kind = "negative")
  test_dir <- tempfile("ledgr-profile-")
  dir.create(test_dir)
  writeLines(
    c(
      "# ledgr-test-profile: unknown",
      "testthat::test_that(\"unknown\", { testthat::succeed() })"
    ),
    file.path(test_dir, "test-unknown.R")
  )
  testthat::expect_error(
    ledgr_test_preflight(test_dir),
    class = "ledgr_test_profile_unknown"
  )

  writeLines(
    c(
      "# ledgr-test-file-profile: review",
      "# ledgr-test-profile: review",
      "testthat::test_that(\"contradictory\", { testthat::succeed() })"
    ),
    file.path(test_dir, "test-contradictory.R")
  )
  unlink(file.path(test_dir, "test-unknown.R"))
  testthat::expect_error(
    ledgr_test_preflight(test_dir),
    class = "ledgr_test_profile_contradictory"
  )

  writeLines(
    c(
      "# ledgr-test-file-profile: review",
      "testthat::test_that('duplicate', { testthat::succeed() })",
      "testthat::test_that('duplicate', { testthat::succeed() })"
    ),
    file.path(test_dir, "test-contradictory.R")
  )
  expanded <- ledgr_test_preflight(test_dir)
  testthat::expect_identical(expanded$profile, c("review", "review"))
  testthat::expect_identical(expanded$occurrence, c(1L, 2L))
  testthat::expect_length(unique(expanded$key), 2L)

  writeLines(
    c(
      "title <- 'dynamic'",
      "testthat::test_that(title, { testthat::succeed() })"
    ),
    file.path(test_dir, "test-contradictory.R")
  )
  testthat::expect_error(
    ledgr_test_preflight(test_dir),
    class = "ledgr_test_profile_unclassified"
  )

  writeLines(
    c(
      "testthat::test_that('[LTB-9999] first', { testthat::succeed() })",
      "testthat::test_that('[LTB-9999] second', { testthat::succeed() })"
    ),
    file.path(test_dir, "test-contradictory.R")
  )
  testthat::expect_error(
    ledgr_test_preflight(test_dir),
    class = "ledgr_test_block_id_duplicate"
  )

  local({
    expected <- data.frame(
      file = c("test-a.R", "test-a.R"),
      line = c(1L, 2L),
      title = c("one", "two"),
      block_id = c(NA_character_, NA_character_),
      key = c("test-a.R::one", "test-a.R::two"),
      profile = c("fast", "fast"),
      stringsAsFactors = FALSE
    )
    gutted <- expected[1L, , drop = FALSE]
    testthat::expect_error(
      ledgr_test_reconcile_selection(expected, gutted),
      class = "ledgr_test_profile_selection_mismatch"
    )
    reported <- data.frame(
      file = "test-a.R", title = "one", key = "test-a.R::one",
      status = "passed", stringsAsFactors = FALSE
    )
    testthat::expect_error(
      ledgr_test_reconcile_execution(expected, reported),
      class = "ledgr_test_profile_execution_mismatch"
    )
    testthat::expect_error(
      ledgr_test_select(expected, "typo"),
      class = "ledgr_test_profile_unknown"
    )

    # Exercise the real runner hooks as well as their pure reconciliation
    # helpers: removing either runner call must make this block fail.
    root <- tempfile("ledgr-runner-wiring-")
    test_dir <- file.path(root, "tests", "testthat")
    dir.create(test_dir, recursive = TRUE)
    on.exit(unlink(root, recursive = TRUE), add = TRUE)
    writeLines(
      "testthat::test_that('[LTB-9000] runner detector', { testthat::succeed() })",
      file.path(test_dir, "test-runner-detector.R")
    )
    claims_path <- file.path(root, "claims.yml")
    yaml::write_yaml(list(claims = list(list(
      id = "LCL-runner",
      source = "defect:runner-wiring",
      scope = "runner selection and execution reconciliation",
      oracle_class = "negative witness",
      detecting_blocks = list("LTB-9000"),
      promised_profile = "fast",
      owner = "maintainer"
    ))), claims_path)
    run <- function(selector = identity, actual_filter = identity) {
      ledgr_test_run_profile(
        root,
        reporter = "silent",
        claims_path = claims_path,
        selector = selector,
        actual_filter = actual_filter
      )
    }

    testthat::expect_error(
      run(selector = function(selected) selected[0L, , drop = FALSE]),
      class = "ledgr_test_profile_selection_mismatch"
    )
    testthat::expect_error(
      run(actual_filter = function(actual) actual[0L, , drop = FALSE]),
      class = "ledgr_test_profile_execution_mismatch"
    )
    testthat::expect_error(
      run(actual_filter = function(actual) {
        extra <- actual[1L, , drop = FALSE]
        extra$title <- "injected"
        extra$key <- "test-runner-detector.R::injected::1"
        rbind(actual, extra)
      }),
      class = "ledgr_test_profile_execution_mismatch"
    )
  })

  local({
    registry <- tempfile(fileext = ".yml")
    writeLines(c(
      "protocols:",
      "  - id: full-heavy",
      "    owner: maintainer",
      "    profile: heavy_protocol",
      "    invocation: run",
      "    checker: check",
      "    purpose: bounded heavy evidence"
    ), registry)
    protocols <- ledgr_test_heavy_protocols_read(registry)
    testthat::expect_identical(protocols[[1L]]$owner, "maintainer")
    writeLines(c(
      "protocols:",
      "  - id: broken",
      "    owner: ''",
      "    profile: heavy_protocol",
      "    invocation: run",
      "    checker: check",
      "    purpose: broken"
    ), registry)
    testthat::expect_error(
      ledgr_test_heavy_protocols_read(registry),
      class = "ledgr_test_heavy_registry_invalid"
    )
  })
})

testthat::test_that("claims use stable prefixes and fail when every detector skips", {
  ledgr_test_claim("LCL-1625", block = "LTB-1625",
    rule = "contract-verification-release-gates", kind = "reference")
  preflight <- data.frame(
    file = "test-a.R",
    line = 1L,
    title = "[LTB-9999] detector",
    block_id = "LTB-9999",
    key = "test-a.R::[LTB-9999] detector",
    profile = "fast",
    stringsAsFactors = FALSE
  )
  claims <- list(list(
    id = "LCL-test",
    source = "defect:test",
    scope = "checker mutation",
    oracle_class = "negative witness",
    detecting_blocks = list("LTB-9999"),
    promised_profile = "fast",
    owner = "maintainer"
  ))
  actual <- data.frame(
    file = "test-a.R",
    title = "[LTB-9999] detector",
    key = preflight$key,
    status = "skipped",
    stringsAsFactors = FALSE
  )
  testthat::expect_error(
    ledgr_test_claims_check(claims, preflight, actual, "fast"),
    class = "ledgr_test_claims_all_skipped"
  )
  renamed <- preflight
  renamed$title <- "[LTB-9999] renamed detector"
  renamed$key <- "test-a.R::[LTB-9999] renamed detector"
  testthat::expect_identical(renamed$block_id, preflight$block_id)
  renamed_actual <- actual
  renamed_actual$title <- renamed$title
  renamed_actual$key <- renamed$key
  renamed_actual$status <- "passed"
  testthat::expect_true(
    ledgr_test_claims_check(claims, renamed, renamed_actual, "fast")
  )

  registry <- tempfile(fileext = ".yml")
  yaml::write_yaml(list(claims = claims), registry)
  testthat::expect_length(ledgr_test_claims_read(registry, renamed), 1L)
  removed <- renamed
  removed$block_id <- NA_character_
  testthat::expect_error(
    ledgr_test_claims_read(registry, removed),
    class = "ledgr_test_claims_unresolved_block"
  )

  yaml::write_yaml(list(claims = c(claims, claims)), registry)
  testthat::expect_error(
    ledgr_test_claims_read(registry, renamed),
    class = "ledgr_test_claims_duplicate"
  )
  ownerless <- claims
  ownerless[[1L]]$owner <- ""
  yaml::write_yaml(list(claims = ownerless), registry)
  testthat::expect_error(
    ledgr_test_claims_read(registry, renamed),
    class = "ledgr_test_claims_missing_owner"
  )
  unknown <- claims
  unknown[[1L]]$promised_profile <- "unknown"
  yaml::write_yaml(list(claims = unknown), registry)
  testthat::expect_error(
    ledgr_test_claims_read(registry, renamed),
    class = "ledgr_test_claims_unknown_profile"
  )
  mismatched <- claims
  mismatched[[1L]]$promised_profile <- "review"
  yaml::write_yaml(list(claims = mismatched), registry)
  testthat::expect_error(
    ledgr_test_claims_read(registry, renamed),
    class = "ledgr_test_claims_profile_mismatch"
  )
})

testthat::test_that("deliberately slow timing and missing release evidence fail gates", {
  ledgr_test_claim("LCL-1626", block = "LTB-1626",
    rule = "contract-verification-release-gates", kind = "negative")
  testthat::expect_identical(
    ledgr_test_gate_decide(89, 90, 2L),
    89
  )
  testthat::expect_error(
    ledgr_test_gate_decide(c(91, 92), 90, 2L),
    class = "ledgr_test_timing_protocol_incomplete"
  )
  # An over-bound first run without its confirmations is incomplete; a full
  # record set is judged by its median even when run 1 was within the bound.
  testthat::expect_error(
    ledgr_test_gate_decide(91, 90, 2L),
    class = "ledgr_test_timing_protocol_incomplete"
  )
  testthat::expect_error(
    ledgr_test_gate_decide(c(89, 88), 90, 2L),
    class = "ledgr_test_timing_protocol_incomplete"
  )
  testthat::expect_identical(ledgr_test_gate_decide(c(89, 91, 88), 90, 2L), 89)
  testthat::expect_identical(ledgr_test_gate_decide(c(91, 89, 88), 90, 2L), 89)
  testthat::expect_error(
    ledgr_test_gate_decide(c(89, 91, 92), 90, 2L),
    class = "ledgr_test_timing_gate_failed"
  )
  slow_seconds <- unname(system.time(Sys.sleep(0.02))[["elapsed"]])
  testthat::expect_error(
    ledgr_test_gate_decide(rep(slow_seconds, 3L), 0.001, 2L),
    class = "ledgr_test_timing_gate_failed"
  )
  testthat::expect_error(
    ledgr_test_release_gate(data.frame(profile = "fast", passed = TRUE)),
    class = "ledgr_test_release_profile_missing"
  )
  testthat::expect_true(ledgr_test_release_gate(data.frame(
    profile = c("fast", "review"),
    passed = c(TRUE, TRUE)
  )))
})

# Five fresh R processes exercise the profile-tool failure paths.
# ledgr-test-profile: review
testthat::test_that("profile tools identify the exact failing condition", {
  ledgr_test_claim("LCL-1627", block = "LTB-0082",
    rule = "contract-verification-release-gates", kind = "reference")
  root <- normalizePath(testthat::test_path("..", ".."), winslash = "/")
  rscript <- file.path(R.home("bin"), "Rscript")
  run_tool <- function(script, args) {
    suppressWarnings(ledgr_test_system2(
      rscript,
      c("--vanilla", shQuote(script), args),
      stdout = TRUE,
      stderr = TRUE
    ))
  }

  probe <- tempfile("ledgr-runner-failure-")
  dir.create(file.path(probe, "R"), recursive = TRUE)
  dir.create(file.path(probe, "tests", "testthat"), recursive = TRUE)
  on.exit(unlink(probe, recursive = TRUE), add = TRUE)
  file.copy(
    file.path(root, "tests", "test-control-plane.R"),
    file.path(probe, "tests", "test-control-plane.R")
  )
  writeLines(c(
    "Package: ledgr",
    "Title: Test Profile Probe",
    "Version: 0.0.0.1",
    "Authors@R: person('Test', 'Probe', role = c('aut', 'cre'), email = 'test@example.com')",
    "Description: A minimal package used to execute the profile runner.",
    "License: MIT",
    "Encoding: UTF-8"
  ), file.path(probe, "DESCRIPTION"))
  writeLines(character(), file.path(probe, "NAMESPACE"))
  writeLines(
    "testthat::test_that('[LTB-9001] injected warning', { warning('injected warning'); testthat::succeed() })",
    file.path(probe, "tests", "testthat", "test-warning.R")
  )
  yaml::write_yaml(list(claims = list(list(
    id = "LCL-probe",
    source = "defect:runner-reporting",
    scope = "injected warning",
    oracle_class = "negative witness",
    detecting_blocks = list("LTB-9001"),
    promised_profile = "fast",
    owner = "maintainer"
  ))), file.path(probe, "tests", "claims.yml"))
  # The runner refuses a missing or stale claims index before reporting blocks.
  ledgr_test_claims_index_write(probe)
  yaml::write_yaml(list(
    ordinary_fast_max_seconds = 100,
    cran_fast_max_seconds = 100,
    confirmation_runs_above_bound = 2L
  ), file.path(probe, "tests", "test-gates.yml"))
  runner_records <- file.path(probe, "records")
  runner_output <- run_tool(
    file.path(root, "tools", "run-test-profile.R"),
    c(
      shQuote(paste0("--root=", probe)),
      "--profile=fast", "--mode=ordinary",
      shQuote(paste0("--records=", runner_records)),
      "--run-index=1", "--reporter=silent"
    )
  )
  testthat::expect_false(is.null(attr(runner_output, "status")))
  testthat::expect_match(paste(runner_output, collapse = "\n"), "LTB-9001", fixed = TRUE)
  testthat::expect_no_match(
    paste(runner_output, collapse = "\n"),
    "LEDGR_TEST_PROFILE_OK",
    fixed = TRUE
  )

  write_gate_case <- function(profile = "fast", mode = "ordinary",
                              statuses = "passed", expected = length(statuses),
                              executed = sum(!is.na(statuses))) {
    records <- tempfile("ledgr-gate-case-")
    dir.create(records)
    keys <- sprintf("test-probe.R::block-%d::1", seq_along(statuses))
    census <- data.frame(
      profile = rep(profile, length(statuses)),
      key = keys,
      status = statuses,
      stringsAsFactors = FALSE
    )
    summary <- data.frame(
      profile = profile,
      mode = mode,
      elapsed_seconds = 1,
      expected_blocks = expected,
      executed_blocks = executed,
      skipped_blocks = sum(statuses == "skipped", na.rm = TRUE),
      failed_blocks = sum(statuses %in% c("failed", "error", "warning"), na.rm = TRUE),
      stringsAsFactors = FALSE
    )
    utils::write.csv(census, file.path(records, "run-1-census.csv"), row.names = FALSE)
    utils::write.csv(summary, file.path(records, "run-1-summary.csv"), row.names = FALSE)
    on.exit(unlink(records, recursive = TRUE), add = TRUE)
    run_tool(
      file.path(root, "tools", "check-test-gate.R"),
      c("--profile=fast", "--mode=ordinary", shQuote(paste0("--records=", records)))
    )
  }

  warning_output <- write_gate_case(statuses = "warning")
  testthat::expect_false(is.null(attr(warning_output, "status")))
  testthat::expect_no_match(
    paste(warning_output, collapse = "\n"),
    "LEDGR_TEST_GATE_OK",
    fixed = TRUE
  )
  testthat::expect_match(paste(warning_output, collapse = "\n"), "non-passing", fixed = TRUE)
  testthat::expect_match(paste(warning_output, collapse = "\n"), "test-probe.R::block-1::1", fixed = TRUE)

  profile_output <- write_gate_case(profile = "review")
  testthat::expect_false(is.null(attr(profile_output, "status")))
  testthat::expect_no_match(
    paste(profile_output, collapse = "\n"),
    "LEDGR_TEST_GATE_OK",
    fixed = TRUE
  )
  testthat::expect_match(paste(profile_output, collapse = "\n"), "profile mismatch", fixed = TRUE)
  testthat::expect_match(paste(profile_output, collapse = "\n"), "test-probe.R::block-1::1", fixed = TRUE)

  mode_output <- write_gate_case(mode = "cran")
  testthat::expect_false(is.null(attr(mode_output, "status")))
  testthat::expect_no_match(
    paste(mode_output, collapse = "\n"),
    "LEDGR_TEST_GATE_OK",
    fixed = TRUE
  )
  testthat::expect_match(paste(mode_output, collapse = "\n"), "mode mismatch", fixed = TRUE)
  testthat::expect_match(paste(mode_output, collapse = "\n"), "test-probe.R::block-1::1", fixed = TRUE)

  execution_output <- write_gate_case(
    statuses = c("passed", NA_character_), expected = 2L, executed = 1L
  )
  testthat::expect_false(is.null(attr(execution_output, "status")))
  testthat::expect_no_match(
    paste(execution_output, collapse = "\n"),
    "LEDGR_TEST_GATE_OK",
    fixed = TRUE
  )
  testthat::expect_match(
    paste(execution_output, collapse = "\n"),
    "executed/expected mismatch",
    fixed = TRUE
  )
  testthat::expect_match(
    paste(execution_output, collapse = "\n"),
    "test-probe.R::block-2::1",
    fixed = TRUE
  )
})

testthat::test_that("installed checks resolve the source package", {
  ledgr_test_claim("LCL-0083", block = "LTB-0083",
    rule = "contract-verification-release-gates", kind = "reference")
  # This block tests discovery, which a coverage run's declared root bypasses.
  declared <- Sys.getenv("LEDGR_TEST_SOURCE_ROOT", unset = NA)
  Sys.unsetenv("LEDGR_TEST_SOURCE_ROOT")
  on.exit(if (!is.na(declared)) Sys.setenv(LEDGR_TEST_SOURCE_ROOT = declared), add = TRUE)
  root <- normalizePath(testthat::test_path("..", ".."), winslash = "/")
  testthat::expect_identical(
    ledgr_test_source_root(file.path(root, "tests", "testthat")),
    root
  )

  sandbox <- tempfile("ledgr-check-layout-")
  checkout <- file.path(sandbox, "checkout")
  source_root <- file.path(
    checkout,
    "check",
    "ledgr.Rcheck",
    "00_pkg_src",
    "ledgr"
  )
  check_test_dir <- file.path(
    checkout,
    "check",
    "ledgr.Rcheck",
    "tests",
    "testthat"
  )
  dir.create(file.path(checkout, "tests", "testthat"), recursive = TRUE)
  dir.create(file.path(source_root, "tests", "testthat"), recursive = TRUE)
  dir.create(check_test_dir, recursive = TRUE)
  on.exit(unlink(sandbox, recursive = TRUE), add = TRUE)
  writeLines(
    c("Package: ledgr", "Version: 9.9.9"),
    file.path(checkout, "DESCRIPTION")
  )
  writeLines(
    c("Package: ledgr", "Version: 0.0.0.1"),
    file.path(source_root, "DESCRIPTION")
  )
  testthat::expect_identical(
    ledgr_test_source_root(check_test_dir),
    normalizePath(source_root, winslash = "/")
  )

  entry <- paste(
    readLines(file.path(root, "tests", "testthat.R"), warn = FALSE),
    collapse = "\n"
  )
  testthat::expect_match(entry, "root = ledgr_test_source_root(", fixed = TRUE)
  testthat::expect_no_match(
    entry,
    "root = normalizePath(\"..\", winslash = \"/\")",
    fixed = TRUE
  )
})

testthat::test_that("the claims view joins declarations with the registry and refuses every inconsistency", {
  ledgr_test_claim("LCL-1639", block = "LTB-1639",
    rule = "contract-verification-release-gates", kind = "negative")
  root <- tempfile("ledgr-claims-view-")
  test_dir <- file.path(root, "tests", "testthat")
  dir.create(test_dir, recursive = TRUE)
  dir.create(file.path(root, "inst", "design"), recursive = TRUE)
  on.exit(unlink(root, recursive = TRUE), add = TRUE)
  writeLines('<a id="contract-x"></a>', file.path(root, "inst", "design", "contracts.md"))
  # The probe's blocks call ledgr_test_claim(), so its helper loads the real control plane.
  writeLines(sprintf("source('%s', local = TRUE)", normalizePath(testthat::test_path("..", "test-control-plane.R"), winslash = "/")),
             file.path(test_dir, "helper-control-plane.R"))
  claims_path <- file.path(root, "tests", "claims.yml")
  claim <- function(id = "LCL-9001", blocks = list(), profile = "fast", source = "contracts.md#contract-x") {
    list(id = id, source = source, scope = "probe", oracle_class = "probe", detecting_blocks = blocks,
         promised_profile = profile, owner = "maintainer")
  }
  registry <- function(...) yaml::write_yaml(list(claims = list(...)), claims_path)
  declared <- function(title, block = "LTB-9101", claim = "LCL-9001", rule = "contract-x", body = "testthat::succeed()") {
    sprintf("testthat::test_that(\"%s\", {\n  ledgr_test_claim(\"%s\", block = \"%s\", rule = \"%s\", kind = \"reference\")\n  %s\n})",
            title, claim, block, rule, body)
  }
  put <- function(file, ...) writeLines(c(...), file.path(test_dir, file))
  view <- function() ledgr_test_claims_read(claims_path, ledgr_test_preflight(test_dir), file.path(root, "inst", "design", "contracts.md"))
  run <- function() ledgr_test_run_profile(root, reporter = "silent", claims_path = claims_path)
  refuses <- function(class) testthat::expect_error(view(), class = class)

  # A valid mixed claim: one untouched block (title prefix) and one converted block (declaration).
  put("test-old.R", "testthat::test_that(\"[LTB-9100] an untouched detector\", testthat::succeed())")
  put("test-topic.R", declared("a converted detector"))
  registry(claim(blocks = list("LTB-9100")))
  mixed <- view()[[1L]]
  testthat::expect_identical(mixed$detecting_blocks, c("LTB-9100", "LTB-9101"))
  testthat::expect_identical(mixed$declared_blocks, "LTB-9101")
  ledgr_test_claims_index_write(root)
  testthat::expect_identical(sort(run()$actual$key), c("test-old.R::[LTB-9100] an untouched detector::1",
                                                       "test-topic.R::a converted detector::1"))

  # A move: the block's ID follows it to another file; the stale index refuses
  # until it is regenerated, then the reporter reconciles the moved block.
  file.rename(file.path(test_dir, "test-topic.R"), file.path(test_dir, "test-moved.R"))
  testthat::expect_error(run(), class = "ledgr_test_claims_index_stale")
  ledgr_test_claims_index_write(root)
  moved <- run()
  testthat::expect_true("test-moved.R::a converted detector::1" %in% moved$actual$key)
  testthat::expect_identical(moved$expected$block_id[moved$expected$file == "test-moved.R"], "LTB-9101")
  file.rename(file.path(test_dir, "test-moved.R"), file.path(test_dir, "test-topic.R"))

  # A claim whose only detector is skipped.
  registry(claim())
  put("test-old.R", "testthat::test_that(\"untouched and unclaimed\", testthat::succeed())")
  put("test-topic.R", declared("a skipped detector", body = "testthat::skip('probe')"))
  ledgr_test_claims_index_write(root)
  # Under covr the control plane does not enforce executed detectors (some
  # blocks skip there), so the same run passes.
  if (requireNamespace("covr", quietly = TRUE) && covr::in_covr()) {
    testthat::expect_no_error(run())
  } else {
    testthat::expect_error(run(), class = "ledgr_test_claims_all_skipped")
  }
  put("test-topic.R", declared("a converted detector"))

  # Duplicate and conflicting definitions.
  registry(claim(), claim())
  refuses("ledgr_test_claims_duplicate")
  registry(claim(blocks = list("LTB-9101")))
  refuses("ledgr_test_claims_conflict")
  registry(claim(source = "contracts.md#contract-y"))
  refuses("ledgr_test_claims_conflict")
  registry(claim())
  put("test-topic.R", declared("a converted detector"), declared("a second block with the same ID"))
  testthat::expect_error(ledgr_test_preflight(test_dir), class = "ledgr_test_block_id_duplicate")
  put("test-topic.R", declared("[LTB-9102] a converted detector with a title prefix"))
  testthat::expect_error(ledgr_test_preflight(test_dir), class = "ledgr_test_claims_conflict")

  # Missing declarations, claims and detectors; malformed and misplaced declarations.
  put("test-topic.R", declared("a converted detector"), "testthat::test_that(\"an undeclared block\", testthat::succeed())")
  testthat::expect_error(ledgr_test_preflight(test_dir), class = "ledgr_test_claims_declaration_missing")
  put("test-topic.R", declared("a converted detector", claim = "LCL-9002"))
  refuses("ledgr_test_claims_undefined")
  put("test-topic.R", declared("a converted detector", rule = "contract-z"))
  registry(claim(source = "contracts.md: a section"))
  refuses("ledgr_test_claims_unknown_rule")
  put("test-topic.R", declared("a converted detector"))
  registry(claim(), claim(id = "LCL-9003"))
  refuses("ledgr_test_claims_no_detector")
  put("test-topic.R", "rule <- 'contract-x'",
      "testthat::test_that(\"a computed rule\", {\n  ledgr_test_claim(\"LCL-9001\", block = \"LTB-9101\", rule = rule, kind = \"reference\")\n})")
  testthat::expect_error(ledgr_test_preflight(test_dir), class = "ledgr_test_claims_declaration_malformed")
  put("test-topic.R", "testthat::test_that(\"a late declaration\", {\n  testthat::succeed()\n  ledgr_test_claim(\"LCL-9001\", block = \"LTB-9101\", rule = \"contract-x\", kind = \"reference\")\n})")
  testthat::expect_error(ledgr_test_preflight(test_dir), class = "ledgr_test_claims_declaration_malformed")

  # A profile mismatch: the converted block runs in review under a fast claim.
  registry(claim())
  put("test-topic.R", "# ledgr-test-profile: review", declared("a converted detector"))
  refuses("ledgr_test_claims_profile_mismatch")
})
