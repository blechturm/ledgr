# contracts.md#contract-json-durable-bytes
# Compare native config identity in fresh processes with different collations.
encode_in_locale <- function(locale) {
  path <- getNamespaceInfo("ledgr", "path")
  # The installed package (R CMD check) has Meta/package.rds; under load_all
  # the namespace path is the source tree.
  load <- if (file.exists(file.path(path, "Meta", "package.rds"))) {
    sprintf("library(ledgr, lib.loc = %s)", deparse(dirname(path)))
  } else {
    sprintf("pkgload::load_all(%s, quiet = TRUE)", deparse(path))
  }
  script <- tempfile(fileext = ".R")
  on.exit(unlink(script), add = TRUE)
  writeLines(c(
    # The child sees this process's libraries, where ledgr's dependencies are.
    sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
    load,
    sprintf("active <- suppressWarnings(Sys.setlocale('LC_COLLATE', %s))", deparse(locale)),
    "if (!nzchar(active)) {",
    "  cat('LOCALE_UNAVAILABLE\\n')",
    "  quit(save = 'no')",
    "}",
    "params <- list(a_key = 1L, B_key = 2L, `_key` = 3L, weights = c(a_w = 1, B_w = 2, `_w` = 3))",
    "config <- list(identity_rule_version = 9L, data = list(snapshot_id = 'local', snapshot_hash = 'hash'),",
    "  risk_chain = list(risk_chain_hash = 'risk', risk_plan = list()),",
    "  history = ledgr:::ledgr_history_policy_identity(ledgr::ledgr_history_policy()), strategy = list(params = params))",
    "cat('ORDER=', paste(sort(c('a_key', 'B_key', '_key')), collapse = ','), '\\n', sep = '')",
    "cat('HASH=', ledgr:::config_hash(config), '\\n', sep = '')"
  ), script)
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  out <- suppressWarnings(system2(rscript, c("--vanilla", shQuote(script)), stdout = TRUE, stderr = TRUE))
  status <- attr(out, "status")
  if (!is.null(status) && status != 0L) {
    stop(sprintf("the %s process failed (status %s): %s", locale, status, paste(utils::tail(out, 5L), collapse = " | ")))
  }
  if (any(out == "LOCALE_UNAVAILABLE")) return(NULL)
  field <- function(prefix) {
    hit <- out[startsWith(out, prefix)]
    if (length(hit) != 1L) stop(sprintf("the %s process reported %d %s lines", locale, length(hit), prefix))
    substring(hit, nchar(prefix) + 1L)
  }
  result <- list(order = field("ORDER="), hash = field("HASH="))
  if (!grepl("^[0-9a-f]{64}$", result$hash)) stop(sprintf("the %s process reported no SHA-256 hash", locale))
  result
}

test_that("keys of lists and vectors sort by radix order whatever the collation locale", {
  # Radix order is byte order: "B" (0x42) < "_" (0x5F) < "a" (0x61). A locale
  # such as en_US orders "_key" first and "a_key" before "B_key".
  c_locale <- encode_in_locale("C")
  expect_false(is.null(c_locale))
  # The first available locale that sorts differently from C; CI provisions
  # en_US.UTF-8 on Linux, and Windows has it.
  other <- NULL
  for (locale in c("en_US.UTF-8", "en-US", "English_United States.utf8")) {
    other <- encode_in_locale(locale)
    if (!is.null(other) && !identical(other$order, c_locale$order)) break
    other <- NULL
  }
  expect_false(is.null(other), label = "a locale that orders differently from C")
  expect_identical(other$hash, c_locale$hash)
})

test_that("a config's hash does not depend on the order its fields were written in", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12), BBB = c(20, 21, 22))),
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
                                 opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, params = list(z = 1, a = 2), run_id = "order")
  cfg <- unclass(bt$config)
  close(bt)

  # The same config with its top-level fields and its strategy parameters
  # written in reverse order.
  shuffled <- cfg[rev(names(cfg))]
  shuffled$params <- rev(cfg$params)
  expect_false(identical(names(shuffled$params), names(cfg$params)))
  expect_identical(ledgr:::config_hash(shuffled), ledgr:::config_hash(cfg))

  # Instrument order is content, not field order: reversing it changes its hash.
  reordered <- cfg
  reordered$universe$instrument_ids <- rev(cfg$universe$instrument_ids)
  expect_false(identical(ledgr:::config_hash(reordered), ledgr:::config_hash(cfg)))
})
