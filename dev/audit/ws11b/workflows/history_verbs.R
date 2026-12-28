# Supplement to tasks 1 and 2: what ordinary data-frame verbs do to a history frame.
# For each layout and verb, record whether print(), ledgr_history_info(),
# ledgr_passed_warmup() and ledgr_history_matrix() succeed, refuse, or answer from
# metadata that no longer describes the rows (stale).
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)))), "common.R"))
wf_open_log("history_verbs")

bars <- ledgr_demo_bars |>
  filter(instrument_id %in% c("DEMO_01", "DEMO_02"),
         between(ts_utc, ledgr_utc("2019-01-01"), ledgr_utc("2019-02-28")))
snap <- ledgr_snapshot_from_df(bars, snapshot_id = "verbs", db_path = wf_store("history_verbs"))
exp <- ledgr_experiment(snap, function(ctx, params) ctx$flat(),
                        features = ledgr_feature_map(sma = ledgr_ind_sma(5L)),
                        opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
pulse <- ledgr_pulse_snapshot(exp, ts_utc = ledgr_utc("2019-02-28"))
frames <- list(
  wide = ledgr_history_frame(pulse, bar = "close", lookback = 10L),
  long = ledgr_history_frame(pulse, bar = "close", lookback = 10L, layout = "long")
)
other_long <- ledgr_history_frame(pulse, feature = "sma", lookback = 10L, layout = "long")
other_wide <- ledgr_history_frame(pulse, feature = "sma", lookback = 10L)
verbs <- list(
  identity    = function(x, layout) x,
  head        = function(x, layout) head(x, 3),
  filter_rows = function(x, layout) if (layout == "long") filter(x, instrument_id == "DEMO_01") else filter(x, ts_utc > min(ts_utc)),
  arrange     = function(x, layout) arrange(x, desc(ts_utc)),
  select      = function(x, layout) if (layout == "long") select(x, ts_utc, instrument_id, value) else select(x, ts_utc, DEMO_01),
  rename      = function(x, layout) if (layout == "long") rename(x, close = value) else rename(x, first = DEMO_01),
  mutate      = function(x, layout) if (layout == "long") mutate(x, pct = value / 100) else mutate(x, spread = DEMO_01 - DEMO_02),
  left_join   = function(x, layout) if (layout == "long") left_join(x, select(as.data.frame(other_long), ts_utc, instrument_id, sma = value), by = c("ts_utc", "instrument_id")) else left_join(x, as.data.frame(other_wide), by = "ts_utc", suffix = c("", "_sma")),
  bind_rows   = function(x, layout) bind_rows(x, if (layout == "long") other_long else other_wide),
  base_subset = function(x, layout) x[x$ts_utc > min(x$ts_utc), ]
)
outcome <- function(f) {
  r <- tryCatch({ v <- f(); list(ok = TRUE, v = v) }, error = function(e) list(ok = FALSE, v = class(e)[1]))
  if (r$ok) "ok" else paste0("error:", r$v)
}
rows <- list()
for (layout in names(frames)) for (vn in names(verbs)) {
  x <- verbs[[vn]](frames[[layout]], layout)
  info <- tryCatch(ledgr_history_info(x), error = function(e) e)
  inc <- if (inherits(info, "error")) NA_character_ else paste(info$included, collapse = "+")
  rows_inst <- if (layout == "long" && "instrument_id" %in% names(x)) paste(sort(unique(x$instrument_id)), collapse = "+") else
    paste(intersect(c("DEMO_01", "DEMO_02"), names(x)), collapse = "+")
  rows[[length(rows) + 1L]] <- tibble(
    layout = layout, verb = vn, class_kept = inherits(x, "ledgr_history"), nrow = nrow(x),
    print = outcome(function() utils::capture.output(print(x))),
    history_info = if (inherits(info, "error")) paste0("error:", class(info)[1]) else "ok",
    info_included = inc, instruments_in_rows = rows_inst,
    passed_warmup = outcome(function() ledgr_passed_warmup(x)),
    as_matrix = outcome(function() ledgr_history_matrix(x)),
    as_tibble = outcome(function() tibble::as_tibble(x)))
}
res <- bind_rows(rows)
res$metadata_matches_rows <- ifelse(is.na(res$info_included), NA, res$info_included == res$instruments_in_rows)
show("verb x operation outcomes", as.data.frame(res), width = 220L)
utils::write.csv(res, file.path(wf_evidence, "history_verbs.csv"), row.names = FALSE)
# Where the long-layout helpers accept a modified frame, is the adapted matrix still right?
m0 <- ledgr_history_matrix(frames$long)
m_arr <- ledgr_history_matrix(verbs$arrange(frames$long, "long"))
check("long arrange(desc(ts_utc)) -> ledgr_history_matrix: same values and dimnames as unmodified",
      identical(dimnames(m_arr), dimnames(m0)) && isTRUE(all.equal(as.vector(m_arr), as.vector(m0))))
show("rownames of the matrix adapted from the arranged long frame (first 3)", head(rownames(m_arr), 3))
show("first rows: unmodified vs arranged-long matrix", list(unmodified = head(unclass(m0), 2), arranged = head(unclass(m_arr), 2)))
check("long left_join -> ledgr_history_matrix equals the unmodified matrix",
      isTRUE(all.equal(unclass(ledgr_history_matrix(verbs$left_join(frames$long, "long"))) + 0, unclass(m0) + 0)))
attempt("long rename(value -> close) then ledgr_history_matrix: error text", ledgr_history_matrix(verbs$rename(frames$long, "long")))
show("print header of wide bind_rows (20 rows)", utils::head(utils::capture.output(print(verbs$bind_rows(frames$wide, "wide"))), 8))
close(pulse)
ledgr_snapshot_close(snap)
note("done")
close(wf_log)
