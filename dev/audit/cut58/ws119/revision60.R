# Cut 58 WS119 (LDG-3439) acceptance 5: revision 60 checks on the candidate.
#
#   Rscript revision60.R <candidate lib> <out dir> <work dir>
#
# Units, alignment, precision and terms in the prints LDG-3428, LDG-3434 and
# LDG-3435 change; the sweep and walk-forward first screens; and the four
# navigation routes, each verified against the returned values. Every
# displayed number is parsed from the print and compared with the value it
# stands for, within half a unit of its last displayed digit. The checklist
# in revision60_checklist.md names each check. Printers are traced with the
# Round 3 counters and the DBI boundary tracer: a value printer must make no
# store entry.
helpers <- file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE),
                                                                       value = TRUE)[[1L]]), winslash = "/")), "helpers.R")
source(helpers)
args <- commandArgs(TRUE)

ws119_r60 <- function(lib, out, work) {
  ws119_use_lib(lib)
  source(file.path(ws119_repo(), "dev", "audit", "ws11a", "round3", "probes", "common.R"), local = globalenv())
  install_counters()
  ws119_install_dbi_trace()
  unlink(work, recursive = TRUE)
  dir.create(work, recursive = TRUE)
  rows <- list()
  check <- function(id, ticket, what, ok, observed = "", expected = "") {
    rows[[length(rows) + 1L]] <<- data.frame(id = id, ticket = ticket, check = what,
      status = if (is.na(ok)) "INFO" else if (isTRUE(ok)) "PASS" else "FAIL",
      observed = substr(paste(observed, collapse = " | "), 1L, 300L),
      expected = substr(paste(expected, collapse = " | "), 1L, 200L), stringsAsFactors = FALSE)
  }
  texts <- character()
  at <- function(id, value, width = 80L) {
    old <- options(width = width)
    on.exit(options(old))
    x <- utils::capture.output(print(value))
    texts <<- c(texts, sprintf("==== %s @ %d", id, width), ws119_mask(x), "")
    x
  }
  # A displayed number against its value: within half a unit of the last
  # displayed digit; percentages are read as percent.
  near <- function(token, value) {
    token <- trimws(token)
    if (is.na(value)) return(token %in% c("-", "NA", "<NA>", "N/A"))
    pct <- grepl("%$", token)
    core <- gsub("[+%$,]", "", token)
    x <- suppressWarnings(as.numeric(core))
    if (is.na(x)) return(FALSE)
    dec <- if (grepl(".", core, fixed = TRUE)) nchar(sub("^.*\\.", "", core)) else 0L
    tol <- 0.5 * 10^(-dec) + 1e-9
    if (pct) abs(x - 100 * value) <= tol else abs(x - value) <= tol
  }
  decimals <- function(token) { core <- gsub("[+%$,-]", "", token); if (grepl(".", core, fixed = TRUE)) nchar(sub("^.*\\.", "", core)) else 0L }
  value_after <- function(lines, label) {
    hit <- grep(label, lines, value = TRUE)
    if (!length(hit)) return(NA_character_)
    sub(paste0("^.*", label, "[^-+0-9$]*([-+]?[$]?[0-9.,]+%?).*$"), "\\1", hit[[1L]])
  }
  # Tibble body cells by header position (cells hold no spaces here).
  tibble_cells <- function(lines) {
    head_i <- grep("^ +[a-z_]+( +[a-z_]+)+ *$", lines)[1L]
    header <- strsplit(trimws(lines[head_i]), " +")[[1]]
    body <- lines[grepl("^ *[0-9]+ ", lines) & seq_along(lines) > head_i]
    body <- body[!grepl("more variable", body)]
    cells <- lapply(strsplit(trimws(body), " +"), function(x) x[-1L])
    list(header = header, row = as.integer(sub("^ *([0-9]+) .*$", "\\1", body)),
         cell = function(col) vapply(cells, function(x) x[match(col, header)], ""))
  }
  printer_reads <- function(id, value) {
    reset_counts()
    ws119_dbi_reset()
    utils::capture.output(print(value))
    n <- sum(snapshot_counts()[c("open", "read", "bind", "proof", "decode")]) + sum(ws119_dbi_counts())
    check(paste0("N5-", id), "LDG-3428/3434/3435", sprintf("printing %s makes no store entry", id), n == 0, n, 0)
  }

  # ---- Fixtures ---------------------------------------------------------------
  s1 <- ledgr_snapshot_from_df(ledgr_demo_bars, db_path = file.path(work, "demo.duckdb"), snapshot_id = "demo")
  quick <- ledgr_experiment(s1, above_trend, features = list(ledgr_ind_sma(20)),
                            opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
  q <- ledgr_run(quick, params = list(qty = 10, buffer = 0), run_id = "quickstart")
  qs <- summary(q)
  m <- qs$metrics

  # U1-U2 summary(bt) and print(bt) units and the summary alignment.
  sl <- at("summary-quickstart", qs)
  pl <- at("print-quickstart", q)
  for (k in list(c("Total Return:", "total_return"), c("Annualized Return:", "annualized_return"),
                 c("Max Drawdown:", "max_drawdown"), c("Volatility \\(annual\\):", "volatility"),
                 c("Win Rate:", "win_rate"), c("Time in Market:", "time_in_market"))) {
    tok <- value_after(sl[grepl("^  ", sl)], k[[1]])
    check(paste0("U1-", k[[2]]), "LDG-3428", sprintf("summary print %s is a percentage of the returned value", k[[2]]),
          grepl("%$", tok) && near(tok, m[[k[[2]]]]), tok, m[[k[[2]]]])
  }
  tok <- value_after(sl, "Sharpe Ratio:")
  check("U1-sharpe_ratio", "LDG-3428", "summary print Sharpe ratio in its own units", !grepl("%", tok) && near(tok, m$sharpe_ratio),
        tok, m$sharpe_ratio)
  tok <- value_after(sl[1:8], "Total Return:")
  check("U1-lead-return", "LDG-3428", "summary lead return equals the returned value", near(tok, m$total_return), tok, m$total_return)
  for (k in list(c("Total Return", "total_return"), c("Max Drawdown", "max_drawdown"))) {
    tok <- value_after(pl, paste0(k[[1]], "[^:]*:"))
    check(paste0("U2-", k[[2]]), "LDG-3428", sprintf("print(bt) %s is a percentage of the returned value", k[[2]]),
          grepl("%$", tok) && near(tok, m[[k[[2]]]]), tok, m[[k[[2]]]])
  }
  # Sections by heading; values start in one column within a section.
  heads <- cumsum(!grepl("^  ", sl))
  sections <- split(sl, heads)
  names(sections) <- vapply(sections, function(b) sub(":.*$", "", b[[1L]]), "")
  aligned <- vapply(sections, function(block) {
    kv <- grepl("^  [A-Z][A-Za-z() -]+: +\\S", block)
    if (sum(kv) < 2L) return(NA)
    length(unique(regexpr(":\\s+\\K\\S", block[kv], perl = TRUE))) == 1L
  }, logical(1))
  metric_sections <- c("Performance Metrics", "Risk Metrics", "Trade Statistics", "Exposure")
  m_al <- aligned[names(aligned) %in% metric_sections]
  check("AL1", "LDG-3428", "summary metric sections (performance, risk, trades, exposure) align their values in one column",
        length(m_al) == 4L && all(m_al, na.rm = TRUE), paste(names(m_al), m_al))
  other <- aligned[!names(aligned) %in% metric_sections & !is.na(aligned)]
  check("AL1-evidence", "LDG-3428", "summary evidence sections that do not align their values (sections the cut did not change; recorded)",
        NA, if (any(!other)) paste(names(other)[!other], collapse = ", ") else "all aligned")
  # Terms: one cash-refusal wording in both prints.
  cash_s <- grep("Cash refusals", sl, value = TRUE)
  cash_p <- grep("Cash refusals", pl, value = TRUE)
  check("T3", "LDG-3428", "print(bt) and summary(bt) state cash refusals once each, in the same words",
        length(cash_s) == 1L && length(cash_p) == 1L &&
          identical(sub(":.*", "", trimws(cash_s)), sub(":.*", "", trimws(cash_p))), c(cash_s, cash_p))

  # N1 refused purchase -> printed ledgr_run_explain() hint.
  for (src in list(list("print(bt)", pl), list("summary(bt)", sl))) {
    call_text <- regmatches(src[[2]], regexpr("ledgr_run_explain\\(bt, [^)]*\\)", src[[2]]))
    ok <- FALSE
    obs <- if (length(call_text)) call_text[[1]] else "no hint printed"
    if (length(call_text)) {
      bt <- q
      why <- eval(parse(text = call_text[[1]]))
      ok <- nrow(why) == 1L && identical(why$execution_outcome, "no_fill") &&
        identical(why$execution_reason, "insufficient_cash") &&
        identical(why$instrument_id, qs$completion$first_insufficient_cash_instrument_id) &&
        identical(as.Date(why$ts_utc), as.Date(qs$completion$first_insufficient_cash_decision_ts_utc))
      obs <- paste(obs, "->", nrow(why), "row", why$instrument_id, why$execution_outcome, why$execution_reason)
      texts <- c(texts, "==== N1 evaluated hint", ws119_mask(utils::capture.output(print(why))), "")
    }
    check(paste0("N1-", src[[1]]), "LDG-3428", sprintf("%s hint evaluates to the first counted refusal", src[[1]]), ok, obs)
  }
  # Explanation print: outcome and reason visible, labelled times, alignment.
  refusals <- ledgr_results(q, "diagnostics")
  refusals <- refusals[refusals$reason_code %in% "insufficient_cash", ]
  first <- refusals[order(refusals$decision_ts_utc), ][1, ]
  why <- ledgr_run_explain(q, first$instrument_id, first$decision_ts_utc)
  el <- at("explanation-one", why)
  head_i <- grep("decision time", el)[1L]
  row_i <- head_i + 1L
  check("U8-times", "LDG-3434", "explanation labels decision time and attempt time and shows both returned dates",
        !is.na(head_i) && grepl("attempt time", el[head_i]) &&
          grepl(format(as.Date(why$ts_utc)), el[row_i], fixed = TRUE) &&
          grepl(format(as.Date(why$execution_ts_utc)), el[row_i], fixed = TRUE), el[c(head_i, row_i)])
  cols <- c("outcome", "reason", "target", "position")
  pos_h <- vapply(cols, function(k) regexpr(k, el[head_i], fixed = TRUE)[[1]], 1L)
  check("AL3", "LDG-3434", "explanation outcome and reason start under their headers",
        substr(el[row_i], pos_h[["outcome"]], pos_h[["outcome"]] + 6L) == "no_fill" &&
          substr(el[row_i], pos_h[["reason"]], pos_h[["reason"]] + 16L) == "insufficient_cash", el[c(head_i, row_i)])
  printer_reads("explanation", why)
  printer_reads("summary value", qs)
  close(q)

  # ---- Sweeps -------------------------------------------------------------------
  stress <- ledgr_experiment(s1, function(ctx, params) {
    if (params$qty == 16) stop("Illustrative candidate failure")
    ctx$hold()
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  many_grid <- do.call(ledgr_grid_named, stats::setNames(lapply(1:16, function(i) list(strategy = list(qty = i))),
                                                         sprintf("case%02d", 1:16)))
  batch <- ledgr_sweep(stress, many_grid, seed = 1L, stop_on_error = FALSE)
  many <- ledgr_sweep(quick, ledgr_strategy_grid(qty = c(5, 10), buffer = seq(0, 0.045, by = 0.005)), seed = 3L)
  for (w in c(80L, 120L)) {
    x <- at(sprintf("sweep-many-w%d", w), many, w)
    tc <- tibble_cells(x)
    ok <- c(total_return = all(mapply(near, tc$cell("total_return"), many$total_return[tc$row])),
            max_drawdown = all(mapply(near, tc$cell("max_drawdown"), many$max_drawdown[tc$row])),
            sharpe_ratio = all(mapply(near, tc$cell("sharpe_ratio"), many$sharpe_ratio[tc$row])))
    check(sprintf("U3-w%d", w), "LDG-3434/3435", sprintf("sweep print at %d: returns and drawdowns as percentages, Sharpe in its units, each equal to its row", w),
          all(ok) && all(grepl("%$", tc$cell("total_return"))) && !any(grepl("%", tc$cell("sharpe_ratio"))),
          paste(names(ok), ok, collapse = ", "))
    if (w == 80L) {
      first20 <- x[seq_len(min(20L, length(x)))]
      head_line <- first20[grep("^ +[a-z_]+( +[a-z_]+)+ *$", first20)[1L]]
      check("F1-sweep", "LDG-3434/3435", "sweep first screen shows a setting, the metrics and what determines row order",
            any(c("buffer", "qty") %in% strsplit(trimws(head_line), " +")[[1]]) && grepl("sharpe_ratio", head_line) &&
              grepl("total_return", head_line) && any(grepl("table order", first20)), head_line)
      sweep_dec <- c(total_return = decimals(tc$cell("total_return")[1]))
    }
  }
  rv <- ledgr_sweep_review(many, rank_by = desc(sharpe_ratio), n = 5)
  x <- at("review-many", rv)
  tc <- tibble_cells(x)
  top <- rv$top
  check("U4", "LDG-3434/3435", "review top table: returns as percentages, Sharpe in its units, each equal to its row",
        all(mapply(near, tc$cell("total_return"), top$total_return[tc$row])) &&
          all(mapply(near, tc$cell("sharpe_ratio"), top$sharpe_ratio[tc$row])),
        paste(tc$cell("total_return"), collapse = " "))
  check("F1-review", "LDG-3434/3435", "review first screen names what determines row order",
        any(grepl("rank_by: desc\\(sharpe_ratio\\)", x[1:20])), grep("rank_by", x, value = TRUE))
  printer_reads("sweep", many)
  printer_reads("review", rv)
  # N3 truncated sweep -> review$issues.
  tl <- utils::capture.output(print(batch, n = 4))
  texts <- c(texts, "==== sweep-truncated @ 80", ws119_mask(tl), "")
  issues <- ledgr_sweep_review(batch, rank_by = desc(sharpe_ratio))$issues
  check("N3", "LDG-3434", "truncated sweep names $issues, and review$issues holds the failed row with its cause",
        any(grepl("$issues", tl, fixed = TRUE)) && "case16" %in% issues$candidate_id &&
          identical(issues$error_class[issues$candidate_id == "case16"], "ledgr_strategy_error"),
        c(grep("issues", tl, value = TRUE, fixed = TRUE), paste(issues$candidate_id, issues$status, issues$error_class)))

  # ---- Promotion -----------------------------------------------------------------
  picked <- ledgr_candidate(many, which = 1)
  pr <- ledgr_promote(quick, picked, run_id = "chosen", note = "Smallest position for the demonstration.")
  pc <- ledgr_promotion_context(pr)
  close(pr)
  pl2 <- at("promotion-sweep", pc)
  score_line <- grep("^Scores:", pl2, value = TRUE)
  sh <- sub(".*sharpe_ratio ([-0-9.]+).*", "\\1", score_line)
  tr <- sub(".*total_return ([-+0-9.]+%).*", "\\1", score_line)
  check("U6-sweep", "LDG-3434", "promotion scores equal the selected row (Sharpe in its units, return as a percentage)",
        near(sh, many$sharpe_ratio[1]) && near(tr, many$total_return[1]), score_line)
  check("P1", "LDG-3434/3435", "sweep and promotion show total_return with the same precision",
        decimals(tr) == sweep_dec[["total_return"]], c(tr, sweep_dec))
  lab <- regexpr("^[A-Za-z]+: +\\K", pl2[grepl("^[A-Z][a-z]+: ", pl2)], perl = TRUE)
  check("AL4", "LDG-3434", "promotion print aligns its values in one column", length(unique(lab)) == 1L,
        paste(unique(lab), collapse = ","))
  printer_reads("promotion", pc)
  check("T1", "LDG-3434/3435", "sweep, review and promotion name metrics by the same identifiers",
        grepl("sharpe_ratio", score_line) && "sharpe_ratio" %in% tibble_cells(at("sweep-many-terms", many))$header &&
          "sharpe_ratio" %in% tc$header, score_line)

  # ---- Walk-forward ----------------------------------------------------------------
  bars2 <- ledgr_demo_bars[ledgr_demo_bars$instrument_id %in% c("DEMO_01", "DEMO_02") &
                             ledgr_demo_bars$ts_utc < ledgr_utc("2020-01-01"), ]
  s2 <- ledgr_snapshot_from_df(bars2, db_path = file.path(work, "two.duckdb"), snapshot_id = "two_years")
  crossing <- ledgr_experiment(s2, function(ctx, params) {
    t <- ctx$flat()
    ok <- is.finite(ctx$fast) & is.finite(ctx$slow)
    t[ok & ctx$fast > ctx$slow] <- params$qty
    t
  }, features = ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), slow = ledgr_ind_sma(20)),
  opening = ledgr_opening(10000), cost_model = ledgr_cost_zero())
  crossed <- ledgr_grid_cross(features = ledgr_feature_grid(fast_n = c(5L, 10L)), strategy = data.frame(qty = c(0, 10)))
  monthly <- ledgr_folds_rolling("2018-01-01", "2019-12-31", train_window = "6 months", test_window = "2 months",
                                 step = "2 months")
  fold_rows <- function(x) {
    h <- grep("^  fold +status +source", x)[1L]
    body <- x[(h + 1L):length(x)]
    body <- body[grepl("^ +[0-9]+ ", body)]
    list(header = x[h], body = body, at = h)
  }
  for (metric in c("sharpe_ratio", "annualized_return")) {
    wf <- ledgr_walk_forward(crossing, crossed, monthly, ledgr_rule_argmax(metric), seed = 5L)
    invisible(lapply(wf$test_runs, close))
    x <- at(paste0("walk-forward-", metric), wf)
    fr <- fold_rows(x)
    tok <- strsplit(trimws(fr$body), " +")
    dg <- wf$degradation
    ok_vals <- all(vapply(seq_along(tok), function(i) near(tok[[i]][4], dg$train_metric_value[i]) &&
                            near(tok[[i]][5], dg$test_metric_value[i]), logical(1)))
    pct <- metric %in% c("annualized_return")
    check(paste0("U5-", metric), "LDG-3434", sprintf("walk-forward fold values (%s) equal training and test values, %s", metric,
                                                    if (pct) "as percentages" else "in their own units"),
          ok_vals && all(grepl("%$", unlist(lapply(tok, `[`, 4:5)))) == pct, fr$body[1:2])
    ends <- unique(unlist(lapply(fr$body, function(l) {
      g <- gregexpr("\\S+", l)[[1]]
      c(train = g[4] + attr(g, "match.length")[4], test = g[5] + attr(g, "match.length")[5])
    })))
    check(paste0("AL2-", metric), "LDG-3434", "walk-forward training and test values are right-aligned", length(ends) == 2L,
          paste(ends, collapse = ","))
    if (metric == "sharpe_ratio") {
      first20 <- x[1:20]
      shown <- tok
      together <- all(vapply(seq_along(shown), function(i) {
        sel <- dg$selected_candidate[i]
        cell <- shown[[i]][6]
        shown[[i]][3] == dg$selection_source[i] && near(shown[[i]][5], dg$test_metric_value[i]) &&
          (identical(cell, sel) || (grepl("...", cell, fixed = TRUE) &&
                                      startsWith(sel, sub("\\.\\.\\..*$", "", cell)) && endsWith(sel, sub("^.*\\.\\.\\.", "", cell))))
      }, logical(1)))
      check("F2-criterion", "LDG-3434", "walk-forward first screen names its criterion",
            any(grepl("^Selection metric: sharpe_ratio", first20)), grep("Selection metric", x, value = TRUE))
      visible <- sum(fr$at + seq_along(fr$body) <= 20L)
      check("F2-folds", "LDG-3434", "each fold on the first screen shows selection source, held-out outcome and selected candidate on one line, equal to the values (every printed fold checked)",
            together && visible >= 1L, paste(length(shown), "folds printed and checked;", visible, "within the first 20 lines"))
      printer_reads("walk-forward", wf)
      printer_reads("comparison", wf$candidate_comparison)
      wpick <- ledgr_candidate(wf, fold_seq = 3L)
      wprom <- ledgr_promote(crossing, wpick, run_id = "wf-chosen", note = "Fold three winner.")
      wpc <- ledgr_promotion_context(wprom)
      close(wprom)
      wl <- at("promotion-walk-forward", wpc)
      line <- grep("^Scores:", wl, value = TRUE)
      check("U6-walk-forward", "LDG-3434", "walk-forward promotion train and test scores equal fold 3's values",
            near(sub(".*train ([-0-9.]+).*", "\\1", line), dg$train_metric_value[3]) &&
              near(sub(".*test ([-0-9.]+).*", "\\1", line), dg$test_metric_value[3]), line)
    } else {
      dgl <- at("degradation-annualized_return", dg)
      diff_shown <- grep("diff|difference|pp\\b", c(x, pl2), value = TRUE)
      check("U7", "LDG-3434/3435", "return differences in percentage points in the changed prints",
            NA, if (length(diff_shown)) diff_shown else
              "no changed print displays a return difference; x$degradation (plain tibble, unchanged) shows metric_diff_abs as a fraction",
            "record for the qualification")
    }
  }
  # N4 reused selection -> wf$candidate_comparison.
  reuse_s <- ledgr_snapshot_from_df(data.frame(instrument_id = "A001",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 16 * 3600 + 86400 * (0:11),
    open = c(10:13, rep(14, 4), 15, 14.75, 16, 17), high = c(10:13, rep(14, 4), 15, 14.75, 16, 17),
    low = c(10:13, rep(14, 4), 15, 14.75, 16, 17), close = c(10:13, rep(14, 4), 15, 14.75, 16, 17), volume = 100),
    data.frame(instrument_id = "A001"), snapshot_id = "case", db_path = file.path(work, "reuse.duckdb"),
    price_basis = "split_adjusted")
  rex <- ledgr_experiment(reuse_s, function(ctx, params) {
    t <- ctx$flat()
    if (isTRUE(ctx$close[["A001"]] > ctx$average[["A001"]])) t[] <- 1
    t
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))), opening = ledgr_opening(1000),
  cost_model = ledgr_cost_zero())
  rwf <- ledgr_walk_forward(rex, ledgr_grid_cross(strategy = data.frame(k = 1:2), features = ledgr_feature_grid(n = 3:2)),
                            ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z", train_window = "4 days",
                                                test_window = "4 days"), ledgr_rule_argmax("sharpe_ratio"), seed = 42L)
  invisible(lapply(rwf$test_runs, close))
  rl <- at("walk-forward-reused", rwf)
  cmp <- rwf$candidate_comparison
  prev <- cmp[cmp$selection_source %in% "previous" & cmp$selected, ]
  cl <- at("comparison-reused", cmp)
  check("N4-state", "LDG-3430", "the reused fold exists and the comparison names its origin fold",
        identical(rwf$folds$selection_source, c("train", "previous")) && nrow(prev) > 0 && all(prev$source_fold_seq == 1L),
        paste(rwf$folds$selection_source, collapse = ","))
  check("N4-pointer", "LDG-3430", "the walk-forward print of a reused selection points to wf$candidate_comparison",
        any(grepl("candidate_comparison", rl, fixed = TRUE)), grep("x\\$|wf\\$", rl, value = TRUE))
  # The footer's routes, read from the printed text (joined across wrapped
  # lines), evaluated with x bound to the printed object: each is an existing
  # field, and x$candidate_comparison is the comparison read above with the
  # reused fold's row.
  routes <- unique(regmatches(paste(rl, collapse = " "), gregexpr("x\\$[A-Za-z_]+", paste(rl, collapse = " ")))[[1L]])
  footer <- grep("x\\$", rl, value = TRUE)
  values <- lapply(stats::setNames(nm = routes), function(r) eval(parse(text = r)[[1L]], list(x = rwf)))
  via <- values[["x$candidate_comparison"]]
  via_prev <- if (is.null(via)) via else via[via$selection_source %in% "previous" & via$selected, ]
  check("N4-route", "LDG-3430", "the printed footer is the last text block, and every x$ route it names evaluates on the printed object; x$candidate_comparison equals wf$candidate_comparison with the reused fold from fold 1",
        length(footer) > 0L && max(grep("x\\$", rl)) >= length(rl) - 2L &&
          all(c("x$degradation", "x$folds", "x$candidate_comparison") %in% routes) &&
          !any(vapply(values, is.null, logical(1))) && identical(via, cmp) &&
          identical(values[["x$degradation"]], rwf$degradation) && identical(values[["x$folds"]], rwf$folds) &&
          nrow(via_prev) > 0L && all(via_prev$source_fold_seq == 1L),
        c(footer, sprintf("routes: %s; reused rows via the route: %d, source fold %s", paste(routes, collapse = ", "),
                          if (is.null(via_prev)) 0L else nrow(via_prev), paste(unique(via_prev$source_fold_seq), collapse = ","))))
  # N2 incomplete run -> summary(bt, what = "completion").
  stop_fx <- incomplete_run(file.path(work, "stopped.duckdb"))
  ledgr_snapshot_close(stop_fx$snapshot)
  ss <- ledgr_snapshot_open(file.path(work, "stopped.duckdb"), "stopped")
  bt <- ledgr_run_open(ss, "interrupted")
  il <- at("print-incomplete", bt)
  isl <- at("summary-incomplete", summary(bt))
  comp <- summary(bt, what = "completion")
  check("N2-value", "LDG-3428", "the incomplete run's completion value carries the printed status and stop",
        identical(comp$completion_status, "INCOMPLETE") && any(grepl(comp$stop_reason, il, fixed = TRUE)),
        paste(comp$completion_status, comp$stop_reason))
  check("N2-pointer", "LDG-3428", "print(bt) or the summary print of an incomplete run names summary(bt, what = \"completion\")",
        any(grepl('what = "completion"', c(il, isl), fixed = TRUE)),
        c(grep("summary\\(", il, value = TRUE), grep("summary\\(", isl, value = TRUE)))
  # The route printed under the status line of print(bt), parsed from the
  # printed text and evaluated with bt bound to the printed object, returns
  # the completion value; a DONE run prints no such line.
  st_line <- grep("^Status:", il)
  route_line <- if (length(st_line)) il[st_line[[1L]] + 1L] else NA_character_
  route_text <- regmatches(route_line, regexpr("summary\\(bt, what = \"completion\"\\)", route_line))
  routed <- if (length(route_text)) eval(parse(text = route_text)[[1L]], list(bt = bt, summary = summary)) else NULL
  check("N2-route", "LDG-3428", "print(bt) of the INCOMPLETE run names summary(bt, what = \"completion\") on the line under its status line, and that call evaluates to the completion value; the DONE Quickstart print names no such route",
        length(st_line) == 1L && length(route_text) == 1L && identical(routed, comp) &&
          identical(routed$completion_status, "INCOMPLETE") && grepl("INCOMPLETE", il[st_line[[1L]]], fixed = TRUE) &&
          !any(grepl('what = "completion"', pl, fixed = TRUE)),
        c(if (length(st_line)) il[st_line[[1L]]] else "no status line", route_line,
          sprintf("evaluated: %s, stop %s", routed$completion_status, routed$stop_reason)))
  close(bt)
  ledgr_snapshot_close(ss)
  ledgr_snapshot_close(reuse_s)
  ledgr_snapshot_close(s2)
  ledgr_snapshot_close(s1)

  res <- do.call(rbind, rows)
  ws119_write_csv(res, file.path(out, "revision60.csv"))
  writeLines(texts, file.path(out, "revision60-prints.txt"), useBytes = TRUE)
  cat(sprintf("revision 60: %d checks, %d FAIL, %d INFO\n", nrow(res), sum(res$status == "FAIL"), sum(res$status == "INFO")))
  print(res[c("status", "id", "check")], right = FALSE)
}

if (length(args) == 4L && identical(args[[1L]], "run")) {
  ws119_r60(args[[2L]], args[[3L]], args[[4L]])
} else {
  if (length(args) < 3L) stop("usage: revision60.R <candidate lib> <out dir> <work dir>")
  lib <- normalizePath(args[[1L]], winslash = "/", mustWork = TRUE)
  dir.create(args[[2L]], recursive = TRUE, showWarnings = FALSE)
  dir.create(args[[3L]], recursive = TRUE, showWarnings = FALSE)
  quit(status = ws119_child(c("run", lib, args[[2L]], file.path(args[[3L]], "r60")), file.path(args[[3L]], "tmp")))
}
