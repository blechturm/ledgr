# Installed ledgr. Adapt the synthetic producers ONLY in private environments.
# Argument is the parent of the three companion source directories.
library(ledgr)
library(ledgr.sharadar)
library(testthat)
pkg <- commandArgs(TRUE)[1]
st <- file.path(pkg, "ledgr.sharadar/tests/testthat")
e <- new.env(parent = asNamespace("ledgr.sharadar"))
for (file in list.files(st, "^helper.*[.]R$", full.names = TRUE)) sys.source(file, e)
life <- parse(file.path(st, "test-lifetime-facts-v002.R"))[[1]]
stopifnot(identical(life[[2]], quote(local_terminal_only_translation)))
eval(life, e)

# Substitute only the four constructor calls. Assert every omitted field
# is redundant and every retained field reaches the resulting dictionary.
project <- function(ctor, sets = FALSE) function(df, ...) {
  notes <- df$provenance
  if (!is.null(notes[[1]]$boundary_utc)) {
    stopifnot(identical(unname(vapply(notes, "[[", "", "boundary_utc")),
                        format(df$effective_from, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")))
    notes <- lapply(notes, function(x) { x$boundary_utc <- NULL; x })
  }
  stopifnot(length(unique(notes)) == 1L)
  fields <- notes[[1]]
  id <- if (is.null(fields$canonical_build_id)) fields$translation_policy_version else fields$canonical_build_id
  dict <- data.frame(source_metadata_id = id, as.data.frame(fields))
  df$provenance <- NULL
  df[[if (sets) "set_source_metadata_id" else "source_metadata_id"]] <- id
  fam <- ctor(df, ..., source_metadata = dict)
  actual <- if (sets) fam$headers else fam$rows
  stopifnot(all(actual$source_metadata_id == id), all(actual$source %in% df$source))
  for (k in names(dict)) stopifnot(identical(fam$metadata$source_metadata[[k]], dict[[k]]))
  fam
}
e$bridge_membership_snapshots <- project(ledgr_facts_membership_snapshots, TRUE)
e$bridge_lifetime <- project(ledgr_facts_lifetime)
e$bridge_equity_corporate_actions <- project(ledgr_facts_equity_corporate_actions)
e$bridge_sessions_qlcal <- function(..., provenance) {
  key <- provenance$canonical_build_id
  ledgr_facts_sessions_qlcal(..., source = "qlcal", source_metadata_id = key,
    source_metadata = data.frame(source_metadata_id = key, as.data.frame(provenance)))
}
for (file in list.files(file.path(pkg, "ledgr.sharadar/R"), "[.]R$", full.names = TRUE)) {
  code <- readLines(file)
  eval(parse(text = sub("ledgr::ledgr_facts_(membership_snapshots|lifetime|equity_corporate_actions|sessions_qlcal)\\(",
                        "bridge_\\1(", code)), e)
}
# Use the fixture's namespace-local synthetic dictionary pin, as its tests do.
rm("sharadar_ledgr_adapter_dividend_policy", envir = e)
fmp <- new.env()
for (file in list.files(file.path(pkg, "ledgr.fmp/R"), "[.]R$", full.names = TRUE)) {
  code <- readLines(file)
  if (basename(file) == "ledgr-smoke.R") {
    at <- grep("^    meta_json = vapply", code)
    end <- min(which(seq_along(code) > at & grepl("^    stringsAsFactors", code)))
    keys <- c("provider", "exchange_short_name", "instrument_id_policy", "source_priority")
    code <- c(head(code, at - 1L), sprintf("%s = as.character(instruments$%s),", keys, keys), tail(code, 1L - end))
  }
  eval(parse(text = code), fmp)
}
uni <- new.env()
for (file in list.files(file.path(pkg, "ledgr.universe/R"), "[.]R$", full.names = TRUE)) sys.source(file, uni)
sys.source(file.path(pkg, "ledgr.universe/tests/testthat/helper-fixtures.R"), uni)

exercise <- function() {
  fixture <- e$local_post_exit_export_fixture()
  br <- e$sharadar_ledgr_membership_facts(fixture$lake_con, fixture$build_id,
    as.Date("2020-06-01"), as.Date("2020-06-02"), "post_exit_fixture")
  lt <- e$local_terminal_only_translation()$translated
  stopifnot(all(br$family$headers$knowledge == "assume_effective"),
    setequal(as.numeric(br$family$headers$effective_from), as.numeric(br$source_snapshots$effective_from)),
    identical(as.numeric(br$family$headers$knowledge_time), as.numeric(br$family$headers$effective_from)),
    all(lt$family$rows$knowledge == "assume_effective"),
    setequal(as.numeric(lt$family$rows$knowledge_time), as.numeric(lt$rows$effective_from)))
  ld <- e$local_ledgr_adapter_fixture(with_terminal = TRUE)
  sn <- e$local_ledgr_adapter_snapshot(ld)
  on.exit(ledgr_snapshot_close(sn), add = TRUE)
  query <- function(s, sql) DBI::dbGetQuery(ledgr:::get_connection(s), sql)
  meta <- query(sn, "SELECT * FROM snapshot_source_metadata")
  sessions <- query(sn, "SELECT * FROM snapshot_sessions")
  stopifnot(nrow(meta) == 3L, all(meta$source_metadata_id == ld$build_id),
    all(meta$adapter_policy_version == e$sharadar_ledgr_adapter_policy_version()),
    all(sessions$source_metadata_id == ld$build_id), all(sessions$source == "qlcal"),
    all(sessions$knowledge == "assume_effective"), all(sessions$knowledge_time == sessions$effective_from))
  div <- e$local_dividend_adapter_fixture()
  pp <- e$local_dividend_projection(div)
  ds <- ledgr_snapshot_from_df(pp$bars, pp$instruments, db_path = tempfile(fileext = ".duckdb"),
    facts = pp$facts, price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(ds), add = TRUE)
  ca <- query(ds, "SELECT contract, upstream_vintage_bound, snapshot_bound FROM snapshot_fact_families
                    WHERE family = 'equity_corporate_actions'")
  d <- query(ds, "SELECT * FROM snapshot_equity_corporate_actions")
  submitted <- pp$dividends$rows
  native_ids <- pp$dividends$family$rows$fact_id
  stopifnot(!anyDuplicated(native_ids), !anyDuplicated(submitted$fact_id))
  i <- match(native_ids, d$fact_id)
  stopifnot(nrow(ca) == 1L, ca$upstream_vintage_bound, nrow(d) == nrow(submitted), !anyNA(i),
            any(!d$complete), any(d$complete), all(d$source_metadata_id == div$build_id),
            all(d$knowledge == "assumed"), all(d$knowledge_reason == "knowledge_assume_effective"),
            all(d$knowledge_time < d$effective_time),
            all(d$knowledge_time %in% query(ds, "SELECT session_open FROM snapshot_sessions")$session_open),
            all(d$effective_time %in% query(ds, "SELECT session_close FROM snapshot_sessions")$session_close),
            identical(as.Date(d$entitlement_time[i], tz = "UTC"), submitted$entitlement_time))
  for (key in c("source", "complete", "refusal_reason", "provenance_tier", "upstream_build_id",
                "bar_vintage_id", "gross_cash_per_parent_unit", "gross_cash_validated")) {
    stopifnot(identical(d[[key]][i], submitted[[key]]))
  }
  selection <- uni$universe_test_snapshot()
  m <- uni$universe_derive_daily_membership(selection, as.Date("2020-01-01"))
  sets <- ledgr_facts_membership_snapshots(data.frame(effective_from = selection$effective_from,
    knowledge_time = selection$selection_ts_utc, instrument_id = m$instrument_id), "synthetic_us")
  stopifnot(identical(sort(sets$rows$instrument_id), sort(selection$instrument_id)))
  core <- fmp$fmp_build_smoke_instruments()[1L, , drop = FALSE]
  ins <- fmp$fmp_ledgr_instruments(core)
  bars <- data.frame(instrument_id = ins$instrument_id, ts_utc = as.POSIXct("2024-01-01", tz = "UTC") + 86400 * 0:2,
    open = 10, high = 10, low = 10, close = 10, volume = 100)
  sm <- fmp$fmp_run_snapshot_ready_flat_smoke(bars, ins, tempfile(fileext = ".duckdb"),
    "fixture", "flat", 10000, 1L, fmp$fmp_ledgr_smoke_metadata())
  on.exit(ledgr_snapshot_close(sm$snapshot), add = TRUE)
  stored <- query(sm$snapshot, "SELECT * FROM snapshot_instruments")
  for (k in keys) stopifnot(identical(stored[[k]], as.character(core[[k]])))
  stopifnot(all(sm$equity$equity == 10000), nrow(sm$equity) > 0L)
  cat(nrow(meta), "build dictionaries,", nrow(d), "dividends,", sum(!d$complete), "refusals,",
      nrow(m), "selected IDs,", nrow(sm$equity), "flat equity rows. Passed.\n")
}
exercise()
