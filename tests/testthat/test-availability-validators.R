# Availability validation: contracts.md#contract-snapshot-point-in-time-facts.
# Reference: literal interval outcomes. Negative: original class/regexp
# oracles for kept validators and recorded domain refusals for merged cases.
# Not tested here: provider resolution and fold execution (test-fold-availability.R).

availability_validator_capture <- function(fn, rows) {
  tryCatch( {
      fn(rows)
      list(ok = TRUE, classes = character(), message = "") }, error = function(error) {
      list( ok = FALSE, classes = class(error), message = conditionMessage(error) ) } ) }
availability_validator_intervals <- function(n) {
  if (n == 0L) {
    empty <- as.POSIXct(character(), tz = "UTC")
    return(list(from = empty, to = empty)) }
  from <- availability_frozen_at(sample.int(13L, n, replace = TRUE) - 1L)
  to <- from + sample.int(8L, n, replace = TRUE) * 86400
  if (n > 0L) {
    to[stats::runif(n) < 0.25] <- availability_frozen_na_time() }
  list(from = from, to = to) }
availability_validator_membership_rows <- function(n) {
  interval <- availability_validator_intervals(n)
  rows <- data.frame( fact_id = sprintf("membership-%03d", seq_len(n)),
    instrument_id = sample(c("AAA", "BBB", "CCC"), n, replace = TRUE),
    universe_id = sample(c("U1", "U2"), n, replace = TRUE), member = sample(c(TRUE, FALSE), n, replace = TRUE),
    effective_from = interval$from, effective_to = interval$to, stringsAsFactors = FALSE )
  if (n > 1L) rows <- rows[sample.int(n), , drop = FALSE]
  rows }
availability_validator_lifetime_rows <- function(n) {
  interval <- availability_validator_intervals(n)
  rows <- data.frame( fact_id = sprintf("lifetime-%03d", seq_len(n)),
    instrument_id = sample(c("AAA", "BBB", "CCC"), n, replace = TRUE), assertion = sample(
      c("known_active", "known_inactive", "unknown"), n, replace = TRUE ), effective_from = interval$from,
    effective_to = interval$to, stringsAsFactors = FALSE )
  if (n > 1L) rows <- rows[sample.int(n), , drop = FALSE]
  rows }
availability_validator_status_rows <- function(n) {
  interval <- availability_validator_intervals(n)
  fact_id <- sprintf("status-%03d", seq_len(n))
  supersedes <- rep(NA_character_, n)
  rows <- data.frame( fact_id = fact_id, instrument_id = sample(c("AAA", "BBB", "CCC"), n, replace = TRUE),
    source = sample(c("venue", "vendor"), n, replace = TRUE), precedence = sample(0:2, n, replace = TRUE),
    status = sample( c("active", "halted", "quotation_only"), n, replace = TRUE ), effective_from = interval$from,
    effective_to = interval$to, supersedes_fact_id = supersedes, stringsAsFactors = FALSE )
  if (n > 1L) rows <- rows[sample.int(n), , drop = FALSE]
  rows }

availability_validator_status_shape <- function( ids, statuses, starts, ends,
  supersedes = rep(NA_character_, length(ids)), sources = rep("venue", length(ids)), precedence = rep(5L, length(ids))
) {
  data.frame( fact_id = ids, instrument_id = "AAA", source = sources, precedence = precedence, status = statuses,
    effective_from = availability_frozen_at(starts), effective_to = ends, supersedes_fact_id = supersedes,
    stringsAsFactors = FALSE ) }
availability_validator_set_fixture <- function() {
  header <- data.frame( universe_id = "U", set_id = "S1", effective_from = availability_frozen_at(1L),
    knowledge_time = availability_frozen_at(0L), complete = TRUE, provenance_json = '{"source":"vendor"}',
    stringsAsFactors = FALSE )
  rows <- data.frame( fact_id = c("set-a", "set-b"), instrument_id = c("AAA", "BBB"), universe_id = "U",
    set_id = "S1", effective_from = availability_frozen_at(c(1L, 1L)), effective_to = availability_frozen_na_time(2L),
    knowledge_time = availability_frozen_at(c(0L, 0L)), member = TRUE, provenance_json = '{"source":"vendor"}',
    stringsAsFactors = FALSE )
  list(rows = rows, headers = header) }

testthat::test_that("validator adversaries preserve interval and scope semantics", {
  ledgr_test_claim("LCL-1201", block = "LTB-1200", rule = "contract-snapshot-point-in-time-facts",
    kind = "reference")
  at <- availability_frozen_at
  na_time <- availability_frozen_na_time
  membership <- list( empty = data.frame( fact_id = character(), instrument_id = character(),
      universe_id = character(), member = logical(), effective_from = as.POSIXct(character(), tz = "UTC"),
      effective_to = as.POSIXct(character(), tz = "UTC") ), one = data.frame(
      fact_id = "one", instrument_id = "AAA", universe_id = "U",
      member = TRUE, effective_from = at(0L), effective_to = na_time() ), same_state = data.frame(
      fact_id = c("a", "b"), instrument_id = "AAA", universe_id = "U", member = TRUE, effective_from = at(c(0L, 2L)),
      effective_to = c(at(10L), na_time()) ), opposing = data.frame(
      fact_id = c("a", "b"), instrument_id = "AAA", universe_id = "U",
      member = c(TRUE, FALSE), effective_from = at(c(0L, 2L)), effective_to = c(at(10L), na_time()) ),
    touching = data.frame( fact_id = c("a", "b"), instrument_id = "AAA", universe_id = "U",
      member = c(TRUE, FALSE), effective_from = at(c(0L, 10L)), effective_to = c(at(10L), na_time()) ),
    nested = data.frame( fact_id = c("a", "b"), instrument_id = "AAA", universe_id = "U",
      member = c(TRUE, FALSE), effective_from = at(c(0L, 2L)), effective_to = at(c(10L, 8L)) ), equal = data.frame(
      fact_id = c("a", "b"), instrument_id = "AAA", universe_id = "U",
      member = c(TRUE, FALSE), effective_from = at(c(0L, 0L)), effective_to = at(c(10L, 10L)) ),
    separated_scope = data.frame( fact_id = c("a", "b", "c"), instrument_id = c("AAA", "AAA", "BBB"),
      universe_id = c("U1", "U2", "U1"), member = c(TRUE, FALSE, FALSE), effective_from = at(c(0L, 0L, 0L)),
      effective_to = na_time(3L) ) )
  outcomes <- c(empty = TRUE, one = TRUE, same_state = TRUE, opposing = FALSE,
    touching = TRUE, nested = FALSE, equal = FALSE, separated_scope = TRUE)
  for (name in names(membership)) {
    rows <- membership[[name]][rev(seq_len(nrow(membership[[name]]))), , drop = FALSE]
    testthat::expect_identical(availability_validator_capture(
      ledgr:::ledgr_fact_validate_membership_conflicts, rows)$ok, outcomes[[name]],
      info = paste("contract-snapshot-point-in-time-facts", name)) }
  lifetime <- data.frame( fact_id = c("a", "b", "c"), instrument_id = "AAA",
    assertion = c("known_active", "known_inactive", "unknown"), effective_from = at(c(0L, 10L, 20L)),
    effective_to = c(at(10L), at(20L), na_time()) )
  testthat::expect_identical(availability_validator_capture(ledgr:::ledgr_fact_validate_lifetime_conflicts, lifetime[c(3L, 1L, 2L), , drop = FALSE])$ok, TRUE)
  lifetime$effective_from[[3L]] <- at(5L)
  testthat::expect_identical(availability_validator_capture(ledgr:::ledgr_fact_validate_lifetime_conflicts, lifetime[c(2L, 3L, 1L), , drop = FALSE])$ok, FALSE)
  local({
  at <- availability_frozen_at
  na_time <- availability_frozen_na_time
  membership <- data.frame( fact_id = c("a", "b"), instrument_id = c("A\rB", "A"), universe_id = c("C", "B\rC"),
    member = c(TRUE, FALSE), effective_from = at(c(0L, 0L)), effective_to = na_time(2L), stringsAsFactors = FALSE )
  testthat::expect_true(availability_validator_capture(ledgr:::ledgr_fact_validate_membership_conflicts, membership)$ok)
  status <- data.frame( fact_id = c("a", "b"), instrument_id = c("A\rB", "A"), source = c("C", "B\rC"),
    precedence = 5L, status = c("active", "halted"), effective_from = at(c(0L, 0L)), effective_to = na_time(2L),
    supersedes_fact_id = NA_character_, stringsAsFactors = FALSE )
  testthat::expect_true(availability_validator_capture(ledgr:::ledgr_fact_validate_source_conflicts, status)$ok) })
  local({
  at <- availability_frozen_at
  na_time <- availability_frozen_na_time
  shapes <- list( direct = availability_validator_status_shape( c("Y", "J"), c("active", "halted"), c(0L, 5L),
      c(at(20L), na_time()), c(NA_character_, "Y") ), source_separated = availability_validator_status_shape(
      c("Y", "Z"), c("active", "halted"), c(0L, 5L), c(at(20L), na_time()), sources = c("venue", "vendor") ),
    precedence_separated = availability_validator_status_shape( c("Y", "Z"), c("active", "halted"), c(0L, 5L),
      c(at(20L), na_time()), precedence = c(5L, 6L) ), xyj = availability_validator_status_shape(
      c("X", "Y", "J"), c("active", "active", "halted"), c(0L, 0L, 15L), c(at(10L), at(20L), na_time()),
      c(NA_character_, NA_character_, "Y") ), yz = availability_validator_status_shape(
      c("Y", "J", "Z"), c("active", "halted", "halted"), c(0L, 20L, 5L), c(at(20L), na_time(), at(10L)),
      c(NA_character_, "Y", NA_character_) ) )
  outcomes <- c(direct = TRUE, source_separated = TRUE, precedence_separated = TRUE, xyj = TRUE, yz = FALSE)
  for (name in names(shapes)) {
    rows <- shapes[[name]][rev(seq_len(nrow(shapes[[name]]))), , drop = FALSE]
    testthat::expect_identical(availability_validator_capture(
      ledgr:::ledgr_fact_validate_source_conflicts, rows)$ok, outcomes[[name]], info = name) }
  testthat::expect_true(availability_validator_capture( ledgr:::ledgr_fact_validate_source_conflicts, shapes$xyj
  )$ok)
  testthat::expect_false(availability_validator_capture( ledgr:::ledgr_fact_validate_source_conflicts, shapes$yz
  )$ok) })
  local({
  at <- availability_frozen_at
  na_time <- availability_frozen_na_time
  membership <- data.frame( instrument_id = c("AAA", "AAA"), universe_id = c("U", "U"), member = c(TRUE, FALSE),
    effective_from = at(c(1L, 2L)), effective_to = c(at(4L), na_time()), stringsAsFactors = FALSE )
  lifetime <- data.frame( instrument_id = c("AAA", "AAA"), assertion = c("known_active", "known_inactive"),
    effective_from = at(c(1L, 4L)), effective_to = c(at(4L), na_time()), stringsAsFactors = FALSE )
  status <- data.frame( instrument_id = c("AAA", "AAA", "AAA"), source = "venue", precedence = 5L,
    status = c("halted", "active", "quotation_only"), effective_from = at(c(1L, 2L, 3L)), effective_to = na_time(3L),
    fact_id = c("old", "new", "other"), supersedes_fact_id = c(NA_character_, "old", NA_character_),
    stringsAsFactors = FALSE )
  cases <- list( list( production = ledgr:::ledgr_fact_validate_membership_conflicts, rows = membership ), list(
      production = ledgr:::ledgr_fact_validate_membership_conflicts,
      rows = transform(membership, effective_from = at(c(1L, 4L))) ), list(
      production = ledgr:::ledgr_fact_validate_lifetime_conflicts, rows = lifetime ), list(
      production = ledgr:::ledgr_fact_validate_source_conflicts, rows = status[1:2, ] ), list(
      production = ledgr:::ledgr_fact_validate_source_conflicts, rows = status ) )
  outcomes <- c(FALSE, TRUE, TRUE, TRUE, FALSE)
  for (i in seq_along(cases)) testthat::expect_identical(
    availability_validator_capture(cases[[i]]$production, cases[[i]]$rows)$ok, outcomes[[i]]) })
})

testthat::test_that("persisted missing states raise the domain condition", {
  ledgr_test_claim("LCL-1203", block = "LTB-1202", rule = "contract-snapshot-point-in-time-facts",
    kind = "negative")
  membership <- availability_validator_membership_rows(1L)
  membership$member[[1L]] <- NA
  lifetime <- availability_validator_lifetime_rows(1L)
  lifetime$assertion[[1L]] <- NA_character_
  status <- availability_validator_status_rows(1L)
  status$status[[1L]] <- NA_character_
  status$supersedes_fact_id[[1L]] <- "prior-fact"
  cases <- list( membership = list( fn = ledgr:::ledgr_fact_validate_membership_conflicts, rows = membership ),
    lifetime = list( fn = ledgr:::ledgr_fact_validate_lifetime_conflicts, rows = lifetime ), status = list(
      fn = ledgr:::ledgr_fact_validate_source_conflicts, rows = status ) )
  for (name in names(cases)) {
    case <- cases[[name]]
    testthat::expect_error(case$fn(case$rows), regexp = "requires non-missing",
      class = "ledgr_fact_structural_conflict", info = name) }
})

testthat::test_that("setwise membership bypass validates every persisted invariant", {
  ledgr_test_claim("LCL-1205", block = "LTB-1204", rule = "contract-snapshot-point-in-time-facts",
    kind = "negative")
  fixture <- availability_validator_set_fixture()
  testthat::expect_equal( nrow(ledgr:::ledgr_snapshot_membership_sweep_rows( fixture$rows, fixture$headers )), 0L )
  mutations <- list( member = function(x) {
      x$rows$member[[1L]] <- FALSE
      x }, missing_header = function(x) {
      x$headers <- x$headers[0, ]
      x }, header_complete = function(x) {
      x$headers$complete[[1L]] <- NA
      x }, duplicate_header = function(x) {
      x$headers <- rbind(x$headers, x$headers)
      x }, scope = function(x) {
      x$rows$universe_id[[1L]] <- "OTHER"
      x }, set_identity = function(x) {
      x$rows$set_id[[1L]] <- ""
      x }, effective_from = function(x) {
      x$rows$effective_from[[1L]] <- availability_frozen_at(2L)
      x }, effective_to = function(x) {
      x$rows$effective_to[[1L]] <- availability_frozen_at(3L)
      x }, knowledge_time = function(x) {
      x$rows$knowledge_time[[1L]] <- availability_frozen_at(2L)
      x }, provenance = function(x) {
      x$rows$provenance_json[[1L]] <- '{"source":"other"}'
      x }, duplicate = function(x) {
      x$rows$instrument_id[[2L]] <- x$rows$instrument_id[[1L]]
      x }, combined = function(x) {
      x$rows$member[[1L]] <- FALSE
      x$rows$effective_to[[1L]] <- availability_frozen_at(3L)
      x } )
  for (name in names(mutations)) {
    changed <- mutations[[name]](availability_validator_set_fixture())
    testthat::expect_error(ledgr:::ledgr_snapshot_membership_sweep_rows(
      changed$rows, changed$headers), class = "ledgr_invalid_state", info = name) }
  local({
  fixture <- availability_validator_set_fixture()
  fixture$headers$universe_id <- "U\rS"
  fixture$headers$set_id <- "T"
  fixture$rows <- fixture$rows[1L, , drop = FALSE]
  fixture$rows$universe_id <- "U"
  fixture$rows$set_id <- "S\rT"
  ledgr_test_expect_refusal("availability", "set_scope_boundary", ledgr:::ledgr_snapshot_membership_sweep_rows(
      fixture$rows, fixture$headers )) })
  local({
  fixture <- availability_validator_set_fixture()
  interval <- fixture$rows[1L, , drop = FALSE]
  interval$fact_id <- "interval-a"
  interval$set_id <- NA_character_
  interval$member <- FALSE
  interval$effective_from <- availability_frozen_at(2L)
  rows <- rbind(fixture$rows, interval)
  swept <- ledgr:::ledgr_snapshot_membership_sweep_rows(rows, fixture$headers)
  testthat::expect_setequal(swept$fact_id, c("set-a", "interval-a"))
  ledgr_test_expect_refusal("availability", "mixed_membership_conflict",
    ledgr:::ledgr_fact_validate_membership_conflicts(swept))
  interval$instrument_id <- "CCC"
  unrelated <- rbind(fixture$rows, interval)
  swept <- ledgr:::ledgr_snapshot_membership_sweep_rows( unrelated, fixture$headers )
  testthat::expect_identical(swept$fact_id, "interval-a") })
})
