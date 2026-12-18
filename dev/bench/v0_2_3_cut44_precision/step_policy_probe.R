# Cut 44, LDG-3349: the quantity-step declaration, its stored form, the
# identities it binds, its carriers and its refusals.
#
#   Rscript step_policy_probe.R <library> <out csv> [installed]
#
# One row per check: section, check, ok, detail. Exit status 1 when a check
# fails. Without the third argument the build is the declaration-only build
# of LDG-3349, where a fractional policy refuses before execution and the
# carriers are checked on constructed and edited records. With `installed`
# (LDG-3350 and later) the same checks run, the refusal section expects
# execution instead, and the carriers are also checked on executed records.
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 2:3)
installed <- length(a) == 3L && identical(a[[3L]], "installed")
.libPaths(c(a[[1L]], .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(
  tolower(normalizePath(dirname(getNamespaceInfo(asNamespace("ledgr"), "path")), winslash = "/")),
  tolower(normalizePath(a[[1L]], winslash = "/"))))
ns <- asNamespace("ledgr")
options(warn = 1)
sha <- function(x) digest::digest(x, algo = "sha256")
rows <- new.env()
rows$x <- list()
check <- function(section, name, ok, detail = "") {
  rows$x[[length(rows$x) + 1L]] <- data.frame(section = section, check = name, ok = isTRUE(ok),
    detail = as.character(detail)[[1L]], stringsAsFactors = FALSE)
}
refuses <- function(section, name, code, class, mentions = NULL) {
  cnd <- tryCatch({ force(code); NULL }, error = function(e) e)
  cls <- if (is.null(cnd)) character() else class(cnd)
  ok <- all(class %in% cls)
  detail <- if (length(cls)) paste(cls[seq_len(min(3L, length(cls)))], collapse = "/") else "no condition"
  if (ok && !is.null(mentions)) {
    msg <- conditionMessage(cnd)
    ok <- grepl(mentions, msg, fixed = TRUE)
    if (!ok) detail <- paste("message lacks", mentions, ":", msg)
  }
  check(section, name, ok, detail)
}

ids <- c("BTC", "ETH", "SHIB")
ts <- as.POSIXct("2024-01-01", tz = "UTC") + 86400 * 0:11
bars <- do.call(rbind, lapply(seq_along(ids), function(j) {
  step <- seq_along(ts)
  # SHIB at about 0.001: a 30,000 budget is about 3e14 steps of 1e-7, within
  # the 2^52 - 2 range; at 0.00001 it would be 3e16 steps and refuse.
  px <- c(42000, 2300, 0.001)[[j]] * (1 + ((step * 7 + j * 3) %% 11 - 5) / 97)
  data.frame(instrument_id = ids[[j]], ts_utc = ts, open = px, high = px * 1.001, low = px * 0.999, close = px,
    volume = 1000, stringsAsFactors = FALSE)
}))
store <- tempfile(fileext = ".duckdb")
snapshot <- ledgr_snapshot_from_df(bars, snapshot_id = "probe", db_path = store)
strategy <- function(ctx, params) {
  ledgr_target_rebalance(ctx, weights = c(BTC = 0.3, ETH = 0.3, SHIB = 0.3))
}
experiment <- function(...) {
  ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 100000), cost_model = ledgr_cost_zero(), ...)
}
base_config <- function(exp) ns$ledgr_walk_forward_base_config(exp, ns$ledgr_precompute_snapshot_meta(exp$snapshot))
config_json <- function(exp) as.character(ns$canonical_json(ns$config_hash_payload(base_config(exp))))

# ---- 1. Declarations that refuse -------------------------------------------
bad <- list(
  "unnamed scalar" = list(0.01, "named by instrument ID"),
  "unnamed vector" = list(c(0.1, 0.01), "named by instrument ID"),
  "character value" = list(c(BTC = "0.1"), NULL),
  "list" = list(list(BTC = 0.1), NULL),
  "logical" = list(c(BTC = TRUE), NULL),
  "factor" = list(stats::setNames(factor("0.1"), "BTC"), NULL),
  "matrix" = list(matrix(0.1, 1L, 1L, dimnames = list("BTC", NULL)), NULL),
  "ledgr_param" = list(ledgr_param("step"), "ledgr_param()"),
  "empty named vector" = list(stats::setNames(numeric(), character()), NULL),
  "blank name" = list(stats::setNames(c(0.1, 0.01), c("BTC", "")), "entry 2"),
  "missing name" = list(stats::setNames(c(0.1, 0.01), c(NA, "ETH")), "entry 1"),
  "repeated name" = list(c(BTC = 0.1, BTC = 0.01), "BTC"),
  "not in the snapshot" = list(c(BTC = 0.1, XRP = 0.01), "XRP"),
  "value 0.5" = list(c(BTC = 0.5), "BTC"),
  "value 0.05" = list(c(ETH = 0.05), "ETH"),
  "value 2" = list(c(BTC = 2), "BTC"),
  "value 10" = list(c(BTC = 10), "BTC"),
  "value 0" = list(c(BTC = 0), "BTC"),
  "negative step" = list(c(BTC = -0.1), "BTC"),
  "value 1e-8" = list(c(SHIB = 1e-8), "SHIB"),
  "NA step" = list(c(BTC = NA_real_), "BTC"),
  "infinite step" = list(c(BTC = Inf), "BTC"),
  "one ulp above 0.1" = list(c(BTC = 0.1 * (1 + .Machine$double.eps)), "BTC"),
  "0.3 - 0.2" = list(c(BTC = 0.3 - 0.2), "BTC"),
  "second entry bad" = list(c(BTC = 0.1, ETH = 0.3), "ETH")
)
for (name in names(bad)) {
  refuses("declaration", paste("refuses:", name), experiment(quantity_step = bad[[name]][[1L]]),
    c("ledgr_invalid_quantity_step", "ledgr_invalid_experiment"), bad[[name]][[2L]])
}
refuses("declaration", "ledgr_pulse_snapshot() has no quantity_step argument",
  ledgr_pulse_snapshot(snapshot, universe = ids, ts_utc = ts[[3L]], quantity_step = c(BTC = 0.1)), "ledgr_invalid_args")
refuses("declaration", "ledgr_run() has no quantity_step argument",
  ledgr_run(experiment(), quantity_step = c(BTC = 0.1)), "error")

# ---- 2. Normalization and the stored form ----------------------------------
whole <- list(omitted = experiment(), null = experiment(quantity_step = NULL),
  ones = experiment(quantity_step = stats::setNames(rep(1, 3L), ids)),
  one_listed = experiment(quantity_step = c(ETH = 1)),
  integer_ones = experiment(quantity_step = c(BTC = 1L, SHIB = 1L)))
whole_json <- vapply(whole, config_json, character(1))
check("normalization", "whole-unit spellings carry no step field",
  !any(vapply(whole, function(exp) "quantity_step" %in% names(exp), logical(1))))
check("normalization", "whole-unit spellings give byte-equal config JSON",
  length(unique(whole_json)) == 1L, sha(whole_json[[1L]]))
check("normalization", "whole-unit config JSON has no sizing member", !grepl("sizing", whole_json[[1L]], fixed = TRUE))
check("normalization", "whole-unit spellings give one config_hash",
  length(unique(vapply(whole, function(exp) ns$config_hash(base_config(exp)), character(1)))) == 1L,
  ns$config_hash(base_config(whole$omitted)))

narrow <- function(...) ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = c("BTC", "ETH"),
  opening = ledgr_opening(cash = 100000), cost_model = ledgr_cost_zero(), ...)
check("normalization", "a step for an instrument outside the universe is dropped",
  is.null(narrow(quantity_step = c(SHIB = 1e-7))$quantity_step) &&
    identical(narrow(quantity_step = c(SHIB = 1e-7, BTC = 0.1))$quantity_step, narrow(quantity_step = c(BTC = 0.1))$quantity_step) &&
    identical(config_json(narrow(quantity_step = c(SHIB = 1e-7))), config_json(narrow())))
f1 <- experiment(quantity_step = c(BTC = 1e-5, SHIB = 1e-7))
f1_spellings <- list(f1, experiment(quantity_step = c(SHIB = 1e-7, BTC = 1e-5)),
  experiment(quantity_step = c(SHIB = 1e-7, ETH = 1, BTC = 1e-5)),
  experiment(quantity_step = c(BTC = 0.00001, SHIB = 0.0000001)))
f1_json <- vapply(f1_spellings, config_json, character(1))
expected_member <- "\"sizing\":{\"quantity_step\":{\"digits\":[5,7],\"instrument_ids\":[\"BTC\",\"SHIB\"],\"rule_version\":1}}"
check("normalization", "order, a listed step of 1 and the decimal spelling give one config JSON", length(unique(f1_json)) == 1L)
check("normalization", "the stored member is the cut's canonical JSON", grepl(expected_member, f1_json[[1L]], fixed = TRUE),
  regmatches(f1_json[[1L]], regexpr("\"sizing\":\\{[^}]*\\}\\}", f1_json[[1L]])))
check("normalization", "the experiment carries the normalized policy",
  identical(f1$quantity_step, list(rule_version = 1L, instrument_ids = c("BTC", "SHIB"), digits = c(5L, 7L))))
all_steps <- experiment(quantity_step = c(BTC = 0.1, ETH = 0.01, SHIB = 0.001))
check("normalization", "each admitted step maps to its digit count", identical(
  vapply(c(0.1, 0.01, 0.001, 1e-4, 1e-5, 1e-6, 1e-7), function(step) experiment(quantity_step = c(BTC = step))$quantity_step$digits,
    integer(1)), 1:7))
f2 <- experiment(quantity_step = c(BTC = 1e-4, SHIB = 1e-7))
f3 <- experiment(quantity_step = c(BTC = 1e-5))
variants <- list(whole = whole$omitted, f1 = f1, f2 = f2, f3 = f3)

# ---- 3. Identities, from constructed payloads -------------------------------
hashes <- vapply(variants, function(exp) ns$config_hash(base_config(exp)), character(1))
check("identity", "config_hash differs for each effective policy", !anyDuplicated(hashes), paste(substr(hashes, 1, 8), collapse = " "))
exp_hashes <- vapply(variants, function(exp) ns$ledgr_walk_forward_experiment_hash(base_config(exp)), character(1))
check("identity", "walk-forward experiment hash differs for each effective policy", !anyDuplicated(exp_hashes))
folds <- ledgr_folds_rolling("2024-01-01", "2024-01-13", train_window = "5 days", test_window = "3 days")
grid <- ns$ledgr_executable_grid_normalize(data.frame(row.names = 1))
session_ids <- vapply(variants, function(exp) ns$ledgr_walk_forward_session_identity(exp, grid, folds,
  ledgr_rule_argmax("annualized_return"), seed = 12L, opening_state_policy = "carry_test_state")$session_id, character(1))
check("identity", "walk-forward session_id differs for each effective policy", !anyDuplicated(session_ids))
h <- strrep("a", 64L)
candidate_key <- function(window, ...) ns$ledgr_walk_forward_candidate_identity(params_hash = h, feature_params_hash = h,
  strategy_hash = h, feature_set_hash = h, alias_map_hash = h, metric_context_hash = h, cost_model_hash = h,
  risk_chain_hash = h, master_seed = 12L, fold_seq = 1L, window = window, ...)
for (window in c("train", "test")) {
  keys <- vapply(variants, function(exp) candidate_key(window, quantity_step = exp$quantity_step)$candidate_key, character(1))
  check("identity", sprintf("walk-forward %s candidate_key differs for each effective policy", window), !anyDuplicated(keys))
  check("identity", sprintf("a whole-unit %s candidate_key is the key without the argument", window),
    identical(keys[["whole"]], candidate_key(window)$candidate_key))
  seeds <- vapply(variants, function(exp) candidate_key(window, quantity_step = exp$quantity_step)$execution_seed, integer(1))
  check("identity", sprintf("the %s execution seed follows the policy", window), !anyDuplicated(seeds))
}
payload <- function(...) ns$ledgr_walk_forward_candidate_payload(h, h, h, h, h, h, h, h, ...)
check("identity", "a whole-unit candidate payload has no sizing member", !"sizing" %in% names(payload()))
check("identity", "a fractional candidate payload binds the policy by name",
  identical(payload(quantity_step = f1$quantity_step)$sizing, list(quantity_step = f1$quantity_step)))

# A whole-unit sweep, executed, gives a candidate record to edit.
sweep <- ledgr_sweep(whole$omitted, ledgr_grid_named(one = list(strategy = list())), seed = 4L)
candidate <- ledgr_candidate(sweep, "one")
with_policy <- function(candidate, policy, parent = policy) {
  candidate$provenance$quantity_step <- policy
  candidate$sweep_meta$execution_assumptions$quantity_step <- parent
  candidate
}
key0 <- ledgr_candidate_reproduction_key(candidate)
key1 <- ledgr_candidate_reproduction_key(with_policy(candidate, f1$quantity_step))
key2 <- ledgr_candidate_reproduction_key(with_policy(candidate, f2$quantity_step))
check("identity", "a whole-unit reproduction key has no sizing member", !"sizing" %in% names(key0))
check("identity", "a fractional reproduction key binds the policy by name",
  identical(key1$sizing, list(quantity_step = f1$quantity_step)))
check("identity", "the reproduction key differs for each effective policy", !anyDuplicated(c(sha(key0), sha(key1), sha(key2))))
no_sizing <- function(key) { key$sizing <- NULL; key$execution_assumptions$quantity_step <- NULL; key }
check("identity", "the policy is the only part of the reproduction key that moved", identical(sha(no_sizing(key1)), sha(key0)))
check("identity", "the cost identity of the key is unchanged", identical(key1$cost, key0$cost))

# ---- 4. The strict reader ---------------------------------------------------
policy_class <- c("ledgr_invalid_quantity_step_policy", "ledgr_invalid_config")
good <- f1$quantity_step
malformed <- list(
  "another member" = c(good, list(note = "x")),
  "a missing member" = good[c("rule_version", "instrument_ids")],
  "unnamed" = unname(good),
  "an empty list" = list(),
  "no instruments" = list(rule_version = 1L, instrument_ids = character(), digits = integer()),
  "unequal lengths" = list(rule_version = 1L, instrument_ids = c("BTC", "SHIB"), digits = 5L),
  "digit 0" = list(rule_version = 1L, instrument_ids = "BTC", digits = 0L),
  "digit 8" = list(rule_version = 1L, instrument_ids = "BTC", digits = 8L),
  "digit NA" = list(rule_version = 1L, instrument_ids = "BTC", digits = NA_integer_),
  "fractional digit" = list(rule_version = 1L, instrument_ids = "BTC", digits = 1.5),
  "double digits" = list(rule_version = 1L, instrument_ids = c("BTC", "SHIB"), digits = c(5, 7)),
  "character digits" = list(rule_version = 1L, instrument_ids = "BTC", digits = "5"),
  "repeated instrument" = list(rule_version = 1L, instrument_ids = c("BTC", "BTC"), digits = c(5L, 7L)),
  "unsorted instruments" = list(rule_version = 1L, instrument_ids = c("SHIB", "BTC"), digits = c(7L, 5L)),
  "blank instrument" = list(rule_version = 1L, instrument_ids = "", digits = 5L),
  "rule version 2" = list(rule_version = 2L, instrument_ids = "BTC", digits = 5L),
  "rule version 0" = list(rule_version = 0L, instrument_ids = "BTC", digits = 5L),
  "rule version as double" = list(rule_version = 1, instrument_ids = "BTC", digits = 5L),
  "rule version as text" = list(rule_version = "1", instrument_ids = "BTC", digits = 5L),
  "a step vector" = c(BTC = 1e-5),
  "a string" = "BTC:5"
)
cfg <- base_config(f1)
tampered_config <- function(policy) { out <- cfg; out$sizing <- list(quantity_step = policy); out }
for (name in names(malformed)) {
  policy <- malformed[[name]]
  refuses("reader", paste("policy reader refuses:", name), ns$ledgr_quantity_step_policy(policy), policy_class)
  refuses("reader", paste("config validation refuses:", name), ns$validate_ledgr_config(tampered_config(policy)), policy_class)
  refuses("reader", paste("candidate reader refuses:", name),
    ledgr_candidate_reproduction_key(with_policy(candidate, policy)), policy_class)
  refuses("reader", paste("promotion refuses before a run:", name),
    ledgr_promote(whole$omitted, with_policy(candidate, policy), run_id = paste0("bad-", make.names(name))), policy_class)
  refuses("reader", paste("walk-forward candidate payload refuses:", name), payload(quantity_step = policy), policy_class)
}
check("reader", "no refused promotion left a run", nrow(ledgr_run_list(snapshot)) == 0L)
refuses("reader", "config validation refuses an empty sizing member",
  ns$validate_ledgr_config({ out <- cfg; out$sizing <- list(); out }), policy_class)
refuses("reader", "config validation refuses another sizing member",
  ns$validate_ledgr_config({ out <- cfg; out$sizing <- list(quantity_step = good, basis = "x"); out }), policy_class)
refuses("reader", "a candidate whose policy differs from its sweep's refuses",
  ledgr_candidate_reproduction_key(with_policy(candidate, f1$quantity_step, f2$quantity_step)), policy_class)
refuses("reader", "a fractional candidate under a whole-unit sweep refuses",
  ledgr_candidate_reproduction_key(with_policy(candidate, f1$quantity_step, NULL)), policy_class)
for (policy in list(f1$quantity_step, f3$quantity_step, all_steps$quantity_step)) {
  json <- as.character(ns$canonical_json(list(sizing = list(quantity_step = policy))))
  for (reader in c("ledgr_json_read_config", "ledgr_json_read_nested")) {
    back <- tryCatch(ns$ledgr_quantity_step_policy(ns[[reader]](json)$sizing$quantity_step), error = function(e) e)
    check("reader", sprintf("the canonical JSON of %d instrument(s) reads back equal through %s", length(policy$digits), reader),
      identical(back, policy), json)
  }
}

# ---- 5. A saved sweep's two JSON columns ------------------------------------
ledgr_sweep_save(sweep, snapshot, sweep_id = "probe-sweep")
opened <- ledgr_sweep_open(snapshot, "probe-sweep")
check("saved sweep", "a whole-unit saved sweep records no policy",
  is.null(attr(opened, "execution_assumptions")$quantity_step) && is.null(opened$provenance[[1L]]$quantity_step))
ledgr_snapshot_close(snapshot)
# `null_in` writes a present JSON null into "parent", "candidate" or "both"
# instead of the policy.
edit_saved <- function(parent_policy, candidate_policy, null_in = "none") {
  path <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(store, path))
  con <- DBI::dbConnect(duckdb::duckdb(), path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  parent <- ns$ledgr_json_read_nested(DBI::dbGetQuery(con, "SELECT execution_assumptions_json AS j FROM sweeps")$j)
  record <- ns$ledgr_json_read_nested(DBI::dbGetQuery(con, "SELECT provenance_json AS j FROM sweep_candidates")$j)
  parent$quantity_step <- parent_policy
  record$quantity_step <- candidate_policy
  if (null_in %in% c("parent", "both")) parent["quantity_step"] <- list(NULL)
  if (null_in %in% c("candidate", "both")) record["quantity_step"] <- list(NULL)
  DBI::dbExecute(con, "UPDATE sweeps SET execution_assumptions_json = ?", params = list(as.character(ns$canonical_json(parent))))
  DBI::dbExecute(con, "UPDATE sweep_candidates SET provenance_json = ?", params = list(as.character(ns$canonical_json(record))))
  path
}
open_saved <- function(path) {
  snap <- ledgr_snapshot_open(path, "probe")
  on.exit(ledgr_snapshot_close(snap))
  ledgr_sweep_open(snap, "probe-sweep")
}
saved_ok <- tryCatch(open_saved(edit_saved(good, good)), error = function(e) e)
check("saved sweep", "a saved sweep with one current policy in both columns opens",
  !inherits(saved_ok, "error") && identical(ns$ledgr_candidate_quantity_step(ledgr_candidate(saved_ok, "one")), good),
  if (inherits(saved_ok, "error")) conditionMessage(saved_ok) else "")
if (!inherits(saved_ok, "error")) {
  shown <- utils::capture.output(print(saved_ok))
  check("saved sweep", "the reopened sweep discloses its steps",
    any(shown == "# i Quantity steps: BTC 0.00001, SHIB 0.0000001.") && any(shown == "# i Unlisted instruments: whole units."))
  kept <- saved_ok[1L, ]
  check("saved sweep", "row selection keeps the recorded policy",
    identical(ns$ledgr_candidate_quantity_step(ledgr_candidate(kept, "one")), good))
}
for (name in c("another member", "unsorted instruments", "digit 8", "rule version 2", "double digits")) {
  refuses("saved sweep", paste("open refuses a parent policy with:", name), open_saved(edit_saved(malformed[[name]], good)), policy_class)
  refuses("saved sweep", paste("open refuses a candidate policy with:", name), open_saved(edit_saved(good, malformed[[name]])), policy_class)
}
refuses("saved sweep", "open refuses a candidate policy that differs from the parent's",
  open_saved(edit_saved(good, f2$quantity_step)), c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
refuses("saved sweep", "open refuses a policy on the candidate only",
  open_saved(edit_saved(NULL, good)), c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
refuses("saved sweep", "open refuses a policy on the parent only",
  open_saved(edit_saved(good, NULL)), c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
for (where in c("parent", "candidate", "both")) {
  refuses("saved sweep", paste("open refuses a present null policy in", where),
    open_saved(edit_saved(NULL, NULL, null_in = where)), policy_class)
}
present_null <- cfg
present_null$sizing <- list(quantity_step = NULL)
refuses("reader", "config validation refuses a present null policy", ns$validate_ledgr_config(present_null), policy_class)
for (where in c("provenance", "sweep metadata")) {
  edited <- candidate
  if (identical(where, "provenance")) edited$provenance["quantity_step"] <- list(NULL) else
    edited$sweep_meta$execution_assumptions["quantity_step"] <- list(NULL)
  refuses("reader", paste("the candidate reader refuses a present null policy in its", where),
    ledgr_candidate_reproduction_key(edited), policy_class)
}
snapshot <- ledgr_snapshot_open(store, "probe")
for (name in names(variants)) variants[[name]]$snapshot <- snapshot

# ---- 6. Execution of a fractional policy ------------------------------------
entries <- list(
  "ledgr_run()" = function(exp) close(ledgr_run(exp, run_id = "fractional-run")),
  "ledgr_sweep()" = function(exp) ledgr_sweep(exp, ledgr_grid_named(one = list(strategy = list()))),
  "ledgr_walk_forward()" = function(exp) ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr_rule_argmax("annualized_return"), seed = 12L),
  "ledgr_pulse_snapshot()" = function(exp) close(ledgr_pulse_snapshot(exp, ts_utc = ts[[3L]]))
)
if (!installed) {
  runs_before <- nrow(ledgr_run_list(snapshot))
  for (name in names(entries)) {
    # Experiment-derived inspection needs declared sessions; its refusal is
    # raised before that check, so the bar-native experiment reaches it.
    refuses("execution", paste(name, "refuses a fractional policy before executing"), entries[[name]](variants$f1),
      c("ledgr_quantity_step_not_executable", "ledgr_invalid_experiment"))
  }
  check("execution", "the refusals wrote no run", nrow(ledgr_run_list(snapshot)) == runs_before)
  refuses("execution", "promotion of a fractional candidate refuses before a run",
    ledgr_promote(variants$whole, with_policy(candidate, good), run_id = "promoted-fractional"),
    c("ledgr_quantity_step_not_executable", "ledgr_invalid_experiment"))
  bt <- ledgr_promote(variants$f1, candidate, run_id = "promoted-whole")
  check("execution", "a whole-unit candidate promotes in whole units into a fractional experiment",
    is.null(bt$config$sizing), paste(names(bt$config), collapse = " "))
  close(bt)
}
if (installed) {
  executes <- function(name, code) {
    out <- tryCatch({ force(code); NULL }, error = function(e) e)
    check("execution", name, is.null(out), if (is.null(out)) "" else paste(class(out)[[1L]], conditionMessage(out)))
  }
  # Experiment-derived inspection needs declared sessions; LDG-3350's
  # lifecycle evidence covers it.
  for (name in setdiff(names(entries), "ledgr_pulse_snapshot()")) {
    executes(paste(name, "executes a fractional policy"), entries[[name]](variants$f1))
  }
  bt <- ledgr_promote(variants$whole, with_policy(candidate, good), run_id = "promoted-fractional")
  check("execution", "a fractional candidate promotes with its own policy into a whole-unit experiment",
    identical(ns$ledgr_quantity_step_policy(bt$config$sizing$quantity_step), good))
  close(bt)
  tiny <- ledgr_experiment(snapshot, function(ctx, params) {
    ledgr_target_rebalance(ctx, weights = c(SHIB = 0.3))
  }, opening = ledgr_opening(cash = 1e9), cost_model = ledgr_cost_zero(), quantity_step = c(SHIB = 1e-7))
  refuses("execution", "a request beyond 2^52 - 2 steps refuses the sizing call",
    close(ledgr_run(tiny, run_id = "out-of-range")), "ledgr_quantity_step_out_of_range")
  bt <- ledgr_promote(variants$f1, candidate, run_id = "promoted-whole")
  check("execution", "a whole-unit candidate promotes in whole units into a fractional experiment",
    is.null(bt$config$sizing))
  close(bt)
}
for (bad_exp in list("a malformed carried policy" = { e <- variants$whole; e$quantity_step <- malformed[["digit 8"]]; e })) {
  for (name in names(entries)) {
    refuses("execution", paste(name, "refuses a malformed policy on the experiment"), entries[[name]](bad_exp), policy_class)
  }
}

# ---- 7. Disclosure and the context ------------------------------------------
whole_line <- "Quantity steps: whole units (default)."
f1_lines <- c("Quantity steps: BTC 0.00001, SHIB 0.0000001.", "Unlisted instruments: whole units.")
shown <- function(x) utils::capture.output(print(x))
check("disclosure", "the experiment print states whole units", sum(shown(variants$whole) == whole_line) == 1L)
check("disclosure", "the plan print states whole units", sum(shown(ledgr_experiment_plan(variants$whole)) == whole_line) == 1L)
check("disclosure", "the experiment print lists the fractional steps", all(f1_lines %in% shown(variants$f1)))
check("disclosure", "the plan print lists the fractional steps", all(f1_lines %in% shown(ledgr_experiment_plan(variants$f1))))
check("disclosure", "the plan carries the same lines", identical(ledgr_experiment_plan(variants$f1)$quantity_step, f1_lines))
check("disclosure", "all seven fractional steps print as decimals", identical(
  vapply(c(0.1, 0.01, 0.001, 1e-4, 1e-5, 1e-6, 1e-7), function(step) {
    ns$ledgr_quantity_step_describe(experiment(quantity_step = c(BTC = step))$quantity_step)[[1L]]
  }, character(1)),
  sprintf("Quantity steps: BTC %s.", c("0.1", "0.01", "0.001", "0.0001", "0.00001", "0.000001", "0.0000001"))))
check("disclosure", "the sweep print states whole units", sum(shown(sweep) == paste("# i", whole_line)) == 1L)
check("disclosure", "the candidate print states whole units", sum(shown(candidate) == whole_line) == 1L)
check("disclosure", "the candidate print lists the fractional steps", all(f1_lines %in% shown(with_policy(candidate, good))))
bt <- ledgr_run(variants$whole, run_id = "whole-run")
check("disclosure", "the run summary states whole units",
  sum(utils::capture.output(summary(bt)) == paste0("  ", whole_line)) == 1L)
close(bt)
seen <- new.env()
peek <- function(ctx, params) {
  seen$names <- names(unclass(ctx))
  ctx$hold()
}
exp_peek <- ledgr_experiment(snapshot, peek, opening = ledgr_opening(cash = 100000), cost_model = ledgr_cost_zero())
close(ledgr_run(exp_peek, run_id = "peek-run"))
check("context", "a whole-unit pulse context has no quantity-step field", !any(grepl("quantity", seen$names, fixed = TRUE)),
  paste(seen$names, collapse = " "))
check("context", "the private slot is a refused private field",
  !isTRUE(ns$ledgr_strategy_preflight(function(ctx, params) { x <- ctx$.quantity_digits; ctx$hold() })$allowed))
pulse <- ledgr_pulse_snapshot(snapshot, universe = ids, ts_utc = ts[[3L]])
check("context", "snapshot-form inspection builds a whole-unit context", !".quantity_digits" %in% names(unclass(pulse)))
close(pulse)

# ---- 8. The store-format binding --------------------------------------------
bindings <- ns$ledgr_store_format_bindings()
check("store", "the quantity-step rule is a store-format binding of value 1",
  identical(bindings[["ledgr_quantity_step_rule_version"]], 1L))
check("store", "the identity rule is still 7", identical(ns$ledgr_identity_rule_version, 7L))
check("store", "the fingerprint names the binding",
  grepl("ledgr_quantity_step_rule_version", as.character(ns$ledgr_store_current_fingerprint()), fixed = TRUE))
ledgr_snapshot_close(snapshot)

out <- do.call(rbind, rows$x)
utils::write.csv(out, a[[2L]], row.names = FALSE, fileEncoding = "UTF-8")
failed <- out[!out$ok, , drop = FALSE]
cat("STEP POLICY checks", nrow(out), "failed", nrow(failed), "\n")
if (nrow(failed) > 0L) {
  print(failed, row.names = FALSE)
  quit(status = 1L)
}
