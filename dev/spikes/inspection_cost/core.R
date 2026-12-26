# Research projections only. All queries below are over the synthetic fixture.
library(DBI)
library(ledgr)
stopifnot(!ledgr:::.ledgr_debug, ledgr:::ledgr_experiment_store_schema_version == 133L)

cash <- c("cash_before", "virtual_final_cash", "recorded_final_cash",
          "intended_gross_exposure", "post_risk_gross_exposure", "actual_gross_exposure")
reconcile <- function(d, gut = FALSE) {
  take <- which(d$stage == "reconciliation")
  stopifnot(all(d$detail_json[-take] == "{}"), all(is.na(d$feature_identity_json)))
  z <- as.data.frame(d[take, c("run_id", "diagnostic_seq")])
  texts <- d$detail_json[take]
  # Bridge only for the existing stored fixture. A native writer already has these values.
  u <- unique(texts)
  decoded <- lapply(u, ledgr:::ledgr_json_read_nested)
  for (field in c(cash, "exposure_basis")) {
    z[[field]] <- vapply(decoded, "[[", if (field == "exposure_basis") "" else 0, field)[match(texts, u)]
  }
  if (gut) z$diagnostic_seq <- rev(z$diagnostic_seq)
  z
}
project <- function(d, rec, wide) {
  if (wide) {
    idx <- match(d$diagnostic_seq, rec$diagnostic_seq)
    stopifnot(!anyDuplicated(rec$diagnostic_seq), all(rec$run_id == d$run_id[1L]))
  }
  d <- tibble::as_tibble(d)
  d$detail_json <- d$feature_identity_json <- NULL
  d$feature_identity <- vector("list", nrow(d))
  if (wide) for (key in c(cash, "exposure_basis")) d[[key]] <- rec[[key]][idx]
  d$detail <- rep(list(list()), nrow(d))
  d$detail[d$stage == "reconciliation"] <- list(NULL)
  d
}
# Try a session role on a disposable DB. Reuse sweep key validation only,
# keeping the actual session tag in owner, binding and payload queries.
allow_session <- function() {
  check <- ledgr:::ledgr_parameter_keys
  assignInNamespace("ledgr_parameter_keys", function(kind, ...) {
    check(if (identical(kind, "session")) "sweep" else kind, ...)
  }, ns = "ledgr")
}
publish <- function(con, session, m) {
  stopifnot(identical(ledgr:::ledgr_walk_forward_param_grid_hash(m), session$param_grid_hash))
  id <- session$session_id
  parent <- data.frame(session_id = id, member = m$candidate_row, candidate_label = m$candidate_label,
                       params_hash = m$params_hash, feature_params_hash = m$feature_params_hash)
  dbWithTransaction(con, {
    dbExecute(con, "CREATE TABLE proto_members(session_id VARCHAR,member INTEGER,candidate_label VARCHAR,
      params_hash VARCHAR,feature_params_hash VARCHAR,PRIMARY KEY(session_id,member),
      UNIQUE(session_id,params_hash,feature_params_hash))")
    dbAppendTable(con, "proto_members", parent)
    ledgr:::ledgr_parameter_write(con, "session", id, rep(parent$member, 2L),
      rep(c("strategy", "feature"), each = nrow(m)), c(m$params_hash, m$feature_params_hash),
      c(m$params, m$feature_params))
  })
}
read_grid <- function(con, id) {
  h <- dbGetQuery(con, "SELECT param_grid_hash FROM walk_forward_sessions WHERE session_id=?", params = list(id))
  m <- dbGetQuery(con, "SELECT * FROM proto_members WHERE session_id=? ORDER BY member", params = list(id))
  stopifnot(nrow(h) == 1L, identical(ledgr:::ledgr_walk_forward_param_grid_hash(m), h$param_grid_hash))
  orphans <- dbGetQuery(con, "SELECT COUNT(*) AS n FROM walk_forward_scores s ANTI JOIN proto_members m
    USING(session_id, params_hash, feature_params_hash) WHERE s.session_id=? AND s.\"window\"='train'", params = list(id))
  stopifnot(orphans$n == 0)
  n <- nrow(m)
  values <- ledgr:::ledgr_parameter_read(con, "session", id, rep(m$member, 2L),
    rep(c("strategy", "feature"), each = n), c(m$params_hash, m$feature_params_hash))
  m$member <- NULL
  m$params <- values[seq_len(n)]
  m$feature_params <- values[n + seq_len(n)]
  tibble::as_tibble(m)
}
compare <- function(wf, metric) {
  # Only the two intact DONE windows here. Do not infer withheld vs absent.
  f <- wf$folds
  z <- wf$scores
  z <- z[z$metric_name == metric, ]
  a <- z[z$window == "train", ]
  b <- z[z$window == "test", ]
  j <- match(a$fold_seq, f$fold_seq)
  pick <- a$candidate_key == f$selected_candidate_key[j]
  k <- match(a$fold_seq, b$fold_seq)
  k[!pick] <- NA_integer_
  stopifnot(all(z$status == "DONE"), all(f$status == "DONE"),
    !anyDuplicated(b$fold_seq), sum(pick) == nrow(f), !anyNA(k[pick]),
    all(a$params_hash[pick] == b$params_hash[k[pick]]),
    all(a$feature_params_hash[pick] == b$feature_params_hash[k[pick]]))
  cols <- c("session_id", "fold_seq", "fold_id", "train_start_utc", "train_end_utc",
            "test_start_utc", "test_end_utc", "opening_state_policy", "selection_source")
  out <- f[j, cols]
  out$selection_metric <- metric
  out$candidate_label <- a$candidate_label
  out$params_hash <- a$params_hash
  out$feature_params_hash <- a$feature_params_hash
  out$selected <- pick
  out$selection_source_fold_seq <- cummax(ifelse(f$selection_source == "train", f$fold_seq, 0L))[j]
  out$selection_score <- ifelse(pick & out$selection_source == "train", a$metric_value, NA_real_)
  out$selection_score_state <- ifelse(!pick, "not_selected",
    ifelse(out$selection_source == "previous", "previous", "observed"))
  out$test_run_id <- f$test_run_id[j]
  out$test_run_id[!pick] <- NA_character_
  flags <- c("valuation_state", "frozen_instrument_sessions", "max_frozen_equity_weight",
             "frozen_at_end_value", "assumed_terminal_outcomes")
  for (role in c("train", "test")) {
    v <- if (role == "train") a else b[k, ]
    for (nm in c("candidate_key", "status", flags)) out[[paste0(role, "_", nm)]] <- v[[nm]]
    out[[paste0(role, "_score")]] <- v$metric_value
    out[[paste0(role, "_score_state")]] <- ifelse(is.na(v$status), "no_test",
      ifelse(is.na(v$metric_value), "undefined", "observed"))
  }
  out
}
# Keep a self-contained detail record on reconciliation rows only.
nested <- function(d, rec) {
  out <- project(d, NULL, FALSE)
  i <- match(rec$diagnostic_seq, out$diagnostic_seq)
  stopifnot(!anyNA(i), !anyDuplicated(i), all(out$stage[i] == "reconciliation"),
            all(rec$run_id == out$run_id[i]))
  out$detail[i] <- do.call(Map, c(list(f = function(...) list(...)), unclass(rec[c(cash, "exposure_basis")])))
  out
}
