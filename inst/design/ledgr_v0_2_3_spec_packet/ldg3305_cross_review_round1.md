CHANGES_REQUIRED

Type 1, LDG-3305, 501a9cac..8342059c. Worktree and installed product left unchanged. Four independently exercised faults survive in both debug modes.

1. tests/testthat/test-config-policies.R:22,79: the identity test replaces the policy inside an already-built config and hashes it. It never proves that an experiment/run retains a supplied corporate-action policy. Probe A discards every supplied policy after experiment construction; all 8 tests / 120 expectations pass in each mode. Fix: run a nondefault ordered map and compare its stored policy fields with independent literals, then check persisted config-hash sensitivity through that boundary. Check the actual default there too; inspecting formals at line 65 cannot establish runtime behavior. contract-config-policies.

2. tests/testthat/test-snapshot-point-in-time-facts.R:271,312: the refusal assertions check the fact's clock fields, not when execution refuses. Probe B delays both clock-missing and entitlement-missing refusals by one pulse: 9 schedules changed, all 20 tests / 219 expectations pass in each mode, including the carried chain. Fix: establish success through the preceding pulse and refusal in a window ending exactly at the due pulse, for the run and carried chain. Reuse/shorten existing windows rather than adding another full chain. contract-snapshot-point-in-time-facts.

3. tests/testthat/test-snapshot-identity-and-verification.R:103,196 and tickets.yml:11143: only eight distinct literal roots remain, not the claimed eleven. Neither civil root contains trading status, lifetime, corporate actions or quarantine. Sensitivity checks cannot establish those families' contracted bytes. Probe C adds one JSON space when trading-status rows exist: it changes 26 hash payloads, yet both identity and PIT files pass (32 tests / 385 expectations per mode). Fix: retain independent frozen conformance coverage for real all-family inputs, written afresh as data, and correct the evidence count. The rejected mocked payload need not return, but rejecting real matrix/scale coverage merely because its inputs were in old builders does not discharge it; preserve the behavior or obtain the particular maintainer disposition required by Cut 30 decision 1. contract-snapshot-identity-and-verification and contract-verification-terminal-and-snapshot-gates.

4. tests/testthat/test-snapshot-bar-validation.R:365: the extra-column cases only check that a key appears. Probe D replaces all three returned `extra` values with "lost"; all 15 tests / 344 expectations pass in each mode. Fix: decode the saved JSON and assert the actual supplied values, including "0001" and literal "NA". Similarly compare decoded close/score/note values at test-snapshot-off-session-bars.R:38,106 instead of incidental `999.0` / `1.0` spelling. The contracted literal root/JSON tests should retain their byte assertions.

5. inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:11148: "no dependency boundary reaches the hash" is false. I built an unsealed two-bar snapshot and used the DBI mock below. The healthy product refused with LEDGR_SNAPSHOT_SEAL_FAILED and persisted FAILED, missing root/time, an error message and no verified entry. Fix: keep this useful failure case using that existing boundary. The Yahoo download gap at line 11152 also needs a receiving owner and explicit maintainer disposition before acceptance; "reported gap" alone is not the disposition required by decision 1.

6. tests/testthat/test-snapshot-identity-and-verification.R:241,262; test-snapshot-point-in-time-facts.R:348,690; test-snapshot-open-and-trust.R:94: these handles are closed only on the success path. Unexpected errors can leave DuckDB resources open and contaminate later tests. Fix: register cleanup immediately after acquisition, using a local function per loop iteration where needed so cleanup captures that iteration's handle. Apply the same rule to the serialized-object setup at identity:431. tests/README.md, "Helpers stay small".

Accept as-is: the rule-group/file split; the eight retained literal roots; the direct-seal refusals; independent arithmetic; the two CSV regressions; fixture-table parsing; the small data/resource helpers and entitlement workload; and the debug-comparison addition. No new reference engine, cache framework, source census, unjustified skip or tolerance was found. The checked cases are reshaped rather than wholesale archived test bodies. Header coverage alone was not counted.

On the two author questions: do not restore a test expecting the local fall-back collision. I reproduced the two equal helper keys, but public ingest preserves both UTC instants (1636263000 and 1636266600). A public-ingest regression for that input is useful; the private helper's non-UTC behavior need not become a new contract. Yes, test DONE reopening with a bad marker as an allowed durable-result read, ideally beside the INCOMPLETE refusal in the owning reader/persistence bundle. I reproduced successful DONE reopening and unchanged durable equity after setting marker 99 and clearing verification. Do not assert that DONE must refuse. Record the receiving owner if routed.

Exact fault probes follow. Copy tests/ to a temporary root `scratch`. In a fresh R process for each probe and debug mode, set LEDGR_INTERNAL_DEBUG before loading the installed package:

```r
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0", NOT_CRAN = "true") # repeat with "1"
.libPaths(c("C:/Users/maxth/ledgr-wt/cut30-shared/lib", .libPaths()))
library(ledgr)
ns <- asNamespace("ledgr")
# Insert exactly one probe below, then:
r <- testthat::test_dir(file.path(scratch, "tests/testthat"), filter = filter,
  package = "ledgr", load_package = "installed", reporter = "summary")
```

A:

```r
original <- get("ledgr_experiment", ns)
wrapped <- function() {
  provided <- as.list(match.call())[-1L]
  provided <- lapply(provided, eval, envir = parent.frame())
  out <- do.call(original, provided)
  out$corporate_action_policy <- ledgr::ledgr_corporate_actions_research()
  out
}
formals(wrapped) <- formals(original)
assignInNamespace("ledgr_experiment", wrapped, ns = "ledgr")
filter <- "^config-policies$"
```

B:

```r
original <- get("ledgr_corporate_action_plan", ns)
assignInNamespace("ledgr_corporate_action_plan", function(...) {
  plan <- original(...)
  if (!is.null(plan)) for (key in c("clock_missing_by_pulse", "entitlement_missing_by_pulse")) {
    due <- plan$state[[key]]
    if (length(due)) {
      names(due) <- as.character(as.integer(names(due)) + 1L)
      plan$state[[key]] <- due
    }
  }
  plan
}, ns = "ledgr")
filter <- "^snapshot-point-in-time-facts$"
```

C:

```r
original <- get("ledgr_snapshot_availability_hash_payload", ns)
assignInNamespace("ledgr_snapshot_availability_hash_payload", function(con, snapshot_id, has_rows = NULL) {
  out <- original(con, snapshot_id, has_rows)
  n <- DBI::dbGetQuery(con,
    "SELECT COUNT(*) AS n FROM snapshot_trading_status WHERE snapshot_id = ?",
    params = list(snapshot_id))$n
  if (n > 0) {
    altered <- sub('"snapshot_trading_status":[', '"snapshot_trading_status": [', out, fixed = TRUE)
    stopifnot(!identical(as.character(altered), as.character(out)))
    attributes(altered) <- attributes(out)
    out <- altered
  }
  out
}, ns = "ledgr")
filter <- "^(snapshot-identity-and-verification|snapshot-point-in-time-facts)$"
```

D:

```r
original <- get("ledgr_snapshot_quarantine", ns)
assignInNamespace("ledgr_snapshot_quarantine", function(...) {
  out <- original(...)
  out$original_row_json <- gsub('"extra":("[^"]*"|[^,}]+)',
    '"extra":"lost"', out$original_row_json)
  out
}, ns = "ledgr")
filter <- "^snapshot-bar-validation$"
```

Existing DBI failure boundary for finding 5 (inside `with_store()` over an unsealed `direct_snapshot()`):

```r
query <- DBI::dbGetQuery
refusal <- tryCatch(testthat::with_mocked_bindings(
  dbGetQuery = function(conn, statement, ...) {
    if (startsWith(statement, "SELECT instrument_id, symbol, currency, asset_class,"))
      stop("injected hash read failure")
    query(conn, statement, ...)
  },
  ledgr::ledgr_snapshot_seal(con, built$snapshot_id), .package = "DBI"),
  error = identity)
```

Elapsed seconds per file, measured with the supplied runner against the shared installed product. These are observations, not gates; other bundles were active.

| File (test- prefix and .R suffix omitted) | Debug 0 | Debug 1 |
| --- | ---: | ---: |
| config-policies | 8.8 | 8.1 |
| json-feature-map-objects | 2.5 | 2.3 |
| json-session-local-keys | 0.2 | 0.2 |
| snapshot-bar-validation | 15.0 | 14.6 |
| snapshot-identity-and-verification | 19.9 | 18.4 |
| snapshot-off-session-bars | 3.9 | 3.9 |
| snapshot-open-and-trust | 3.9 | 4.0 |
| snapshot-point-in-time-facts | 24.3 | 25.2 |

All 68 tests / 938 expectations pass in both modes after resolving the shell's unsupported Windows locale setting. Initially LC_ALL/LC_CTYPE/LANG=C.UTF-8 made R fall back to C and the off-session Unicode assertion failed in both modes. Rerunning that unchanged file with all three set to English_United States.utf8 passed. Debug comparison also passes: 4 workloads, 17 compared outputs. I did not rerun the author's 95-test whole-suite timing or Linux CI.

Cost/duplication: no absolute-time objection. Useful economies remain: identity:169 rebuilds six nearly identical stores for mutations that can be applied/restored on one; PIT:312 rebuilds the same per-subtype entitlement snapshot for run, prefix and chain checks; config:252 repeats an explicit-default run after already testing that default at line 251. Quarantine setup overlaps bar-validation and PIT, but the distinct projection/readback/trust assertions justify retaining those behaviors. Coalesce setup without adding caching or another harness.

Checked:

- Binding rules, relevant contract clauses, mined evidence, archived source cases and the pilot; no archive was executed.
- Git chronology: 44168270 contains evidence only and precedes 8342059c. Topic counts, 2,210 lines and helper growth agree. All three moved CSV blobs are byte-identical in Git; provenance relocation changes are limited as reported. The new UTC provenance matches the Cut 25 recorder.
- Eight topic files in both debug modes, debug comparison, four surviving faults, the DBI hash-failure boundary, public local-DST ingest and DONE durable reopening. The evidence's eleven-root claim and missing-boundary claim need correction as above.
