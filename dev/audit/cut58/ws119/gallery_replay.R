# Cut 58 WS119 (LDG-3439) acceptance 6: Round 3 gallery replay.
#
#   Rscript gallery_replay.R <base lib> <candidate lib> <out dir> <work dir> [--shim-ldg3436]
#
# Runs dev/audit/ws11a/round3/capture.R unchanged, `make` with each library
# (TTR installed) and `read` on the copied store with a library that holds
# ledgr and its imports but not TTR: 80 and 120 columns, live, reopened and
# copied, before (base) and after (candidate). A supplement adds the
# candidate comparison (wf$candidate_comparison, LDG-3430), which capture.R
# predates: live, reopened and copied. Writes, per case and width, whether
# the masked display changed and its proposed owner (gallery-dispositions.csv),
# the changed displays side by side (gallery-changed.txt), and the 20-line
# first-screen gate at 80 columns (gallery-first-screen.csv). Round 3's own
# probes/first_screen.R runs on both captures for the record.
helpers <- file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE),
                                                                       value = TRUE)[[1L]]), winslash = "/")), "helpers.R")
source(helpers)
args <- commandArgs(TRUE)
round3 <- file.path(ws119_repo(), "dev", "audit", "ws11a", "round3")

# Run an R script with --vanilla and the given library environment.
ws119_vanilla <- function(script, script_args, env, tmp) {
  dir.create(tmp, recursive = TRUE, showWarnings = FALSE)
  keys <- c(names(env), "TMPDIR", "TMP", "TEMP", "LEDGR_INTERNAL_DEBUG")
  old <- Sys.getenv(keys, unset = NA)
  on.exit(for (k in names(old)) if (is.na(old[[k]])) Sys.unsetenv(k) else do.call(Sys.setenv, as.list(old[k])), add = TRUE)
  do.call(Sys.setenv, as.list(c(env, TMPDIR = tmp, TMP = tmp, TEMP = tmp)))
  Sys.unsetenv("LEDGR_INTERNAL_DEBUG")
  system2(ws119_rscript, shQuote(c("--vanilla", script, script_args), type = "cmd"))
}

# Supplement: the candidate comparison in the capture.R format.
ws119_supplement <- function(lib, scratch, mode, out_rds, deps = NULL) {
  if (identical(mode, "copied")) {
    .libPaths(c(lib, deps), include.site = FALSE)
    stopifnot(!length(find.package("TTR", quiet = TRUE)))
    ws119_use_lib(lib, floor = FALSE, extra = deps)
  } else {
    ws119_use_lib(lib)
  }
  captures <- list()
  show <- function(id, value, call) {
    views <- lapply(stats::setNames(nm = c("80", "120")), function(w) {
      old <- options(width = as.integer(w), pillar.width = as.integer(w))
      on.exit(options(old))
      list(text = utils::capture.output(print(value)), notes = character(), class = paste(class(value), collapse = "/"),
           visible = TRUE, print_return = "-")
    })
    captures[[id]] <<- list(group = "Supplement: candidate comparison", call = call, views = views)
  }
  session <- readRDS(file.path(scratch, "session.rds"))
  if (identical(mode, "live")) {
    # capture.R's "walk" inputs, rebuilt in a fresh store.
    bars <- function(day, price) data.frame(ts_utc = as.POSIXct(day, tz = "UTC"), instrument_id = "AAA",
                                            open = price, high = price, low = price, close = price, volume = 1000)
    day <- as.Date("2025-01-06") + c(0:4, 7:11)
    s <- ledgr_snapshot_from_df(bars(day, c(100,100,102,104,106,106,106,104,102,100)),
                                db_path = file.path(scratch, "supplement.duckdb"), snapshot_id = "weeks",
                                price_basis = "split_adjusted")
    ex <- ledgr_experiment(s, function(ctx, params) {
      target <- ctx$flat()
      target[] <- params$qty
      target
    }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)))
    folds <- ledgr_folds_rolling(day[1], day[10] + 1L, train_window = "7 days", test_window = "5 days")
    wf <- ledgr_walk_forward(ex, grid = grid, folds = folds, selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L)
    stopifnot(identical(wf$session_id, session))
    show("comparison-live", wf$candidate_comparison, "wf$candidate_comparison")
    invisible(lapply(wf$test_runs, close))
    ledgr_snapshot_close(s)
  } else {
    path <- file.path(scratch, if (identical(mode, "copied")) "recipient.duckdb" else "moved.duckdb")
    s <- ledgr_snapshot_open(path, verify = TRUE)
    show(paste0("comparison-", mode), ledgr_walk_forward_open(s, session)$candidate_comparison,
         "ledgr_walk_forward_open(s, session_id)$candidate_comparison")
    ledgr_snapshot_close(s)
  }
  saveRDS(captures, out_rds)
}

ws119_owner <- function(id) {
  rules <- list(
    "LDG-3428 print(bt) status line, headline order, one cash count and point hint" =
      "^(flat|held|refused|quick|incomplete|run|original|reopened)$",
    "LDG-3428 summary(bt) value and lead block" = "-summary$|^quick-summary$",
    "LDG-3429 focused reads through summary(bt, what = )" = "completion$|-valuation$|^valuation-summary$|^corporate-actions$",
    "LDG-3434 explanation print" = "-why(-all)?$|^one-decision$|^copied-explanation$|-focused$",
    "LDG-3436 run_id first on run result tables" = "fills|trades$|equity$|^returns-run$|availability$",
    "LDG-3434/3435 sweep and review prints" = "^(sweep|mixed|truncated|many-candidates|failed-only|successful-only|subset|filtered|review)$",
    "LDG-3435 renderer and quantity-step wording" = "^(candidate|failure|winner|experiment|plan|saved|sweep-info)$",
    "LDG-3434 promotion print" = "^(promotion|by-id)$",
    "LDG-3434 walk-forward print" = "^(walk|many-folds|copied-session)$",
    "LDG-3434/3435 grid print" = "grid$",
    "LDG-3433 versions groups in run information and strategy" = "^(run-info|metadata|strategy|copied-source|sweep-source)$",
    "LDG-3430 candidate comparison (new)" = "^comparison-(live|reopened|copied)$")
  hit <- names(rules)[vapply(rules, function(p) grepl(p, id), logical(1))]
  if (length(hit)) hit[[1L]] else ""
}

ws119_gallery_compare <- function(work, out) {
  read_cases <- function(role) {
    dir <- file.path(work, role, "capture")
    x <- c(readRDS(file.path(dir, "make.rds")), readRDS(file.path(dir, "read.rds")))
    supp <- list.files(dir, "^supplement-.*\\.rds$", full.names = TRUE)
    for (f in supp) x <- c(x, readRDS(f))
    x
  }
  base <- read_cases("base")
  cand <- read_cases("candidate")
  ids <- union(names(base), names(cand))
  text_of <- function(z) if (is.null(z)) NULL else ws119_mask(c(z$text, z$notes))
  rows <- list()
  changed_text <- character()
  for (id in ids) for (w in c("80", "120")) {
    b <- text_of(base[[id]]$views[[w]])
    c <- text_of(cand[[id]]$views[[w]])
    changed <- !identical(b, c)
    owner <- if (changed) ws119_owner(id) else ""
    first_diff <- if (changed && !is.null(b) && !is.null(c)) {
      i <- which(vapply(seq_len(max(length(b), length(c))), function(k) !identical(b[k], c[k]), logical(1)))[1L]
      paste0("line ", i, ": '", substr(b[i], 1, 70), "' -> '", substr(c[i], 1, 70), "'")
    } else if (is.null(b)) "candidate only" else if (is.null(c)) "base only" else ""
    rows[[length(rows) + 1L]] <- data.frame(case = id, group = (cand[[id]] %||% base[[id]])$group, width = w,
      base_lines = length(b), cand_lines = length(c),
      base_widest = if (length(b)) max(nchar(b, type = "width")) else NA,
      cand_widest = if (length(c)) max(nchar(c, type = "width")) else NA,
      changed = changed, proposed_owner = owner,
      disposition = if (!changed) "unchanged" else if (nzchar(owner)) "intended (proposed owner; confirm)" else "UNEXPLAINED: review",
      first_difference = first_diff, stringsAsFactors = FALSE)
    if (changed) {
      clip <- function(x) if (length(x) > 60L) c(utils::head(x, 50L), sprintf("[... %d lines omitted ...]", length(x) - 55L),
                                               utils::tail(x, 5L)) else x
      changed_text <- c(changed_text, sprintf("######## %s @ %s (%s)", id, w, owner), "---- base", clip(b),
                        "---- candidate", clip(c), "")
    }
  }
  disp <- do.call(rbind, rows)
  ws119_write_csv(disp, file.path(out, "gallery-dispositions.csv"))
  writeLines(changed_text, file.path(out, "gallery-changed.txt"), useBytes = TRUE)

  # First-screen gate at 80 columns: status, outcome and material warnings
  # within 20 lines.
  kinds <- list(
    "print(bt)" = c("refused", "held", "flat", "incomplete", "quick", "run", "original", "reopened"),
    "summary(bt)" = c("refused-summary", "held-summary", "flat-summary", "incomplete-summary", "quick-summary"),
    explanation = c("refused-why", "quick-why-all", "quick-why", "one-decision", "copied-explanation"),
    sweep = c("sweep", "mixed", "truncated", "many-candidates"),
    review = c("review"),
    "walk-forward" = c("walk", "many-folds", "copied-session"),
    comparison = c("comparison-live", "comparison-reopened", "comparison-copied"))
  status_p <- c("print(bt)" = "^Status:|Status: ", "summary(bt)" = "^Status:", explanation = "decisions? \\|",
                sweep = "attempted:", review = "attempted:", "walk-forward" = "^Status:", comparison = "[Ss]tatus|attempted|selected")
  outcome_p <- c("print(bt)" = "Total Return", "summary(bt)" = "Total Return", explanation = "outcome",
                 sweep = "[0-9]+ done", review = "[0-9]+ done", "walk-forward" = "Fold selections:",
                 comparison = "[Cc]riterion|selection metric|Selection metric")
  # A material warning line (a hidden-column list naming `warnings` is not one).
  warn_p <- "[Ww]arnings?:|WARNING|NOT SUPPLIED|STOPPED|INCOMPLETE|[1-9][0-9]* failed|Cash refusals|refusal"
  first_at <- function(x, p) { i <- grep(p, x); if (length(i)) i[[1L]] else NA_integer_ }
  gate <- list()
  for (role in c("base", "candidate")) {
    cases <- if (role == "base") base else cand
    for (k in names(kinds)) for (id in kinds[[k]]) {
      z <- cases[[id]]
      if (is.null(z)) {
        gate[[length(gate) + 1L]] <- data.frame(role = role, kind = k, case = id, lines = NA, status_line = NA,
          outcome_line = NA, warning_line = NA, gate = if (role == "base") "absent" else "FAIL: missing", stringsAsFactors = FALSE)
        next
      }
      x <- z$views[["80"]]$text
      st <- first_at(x, status_p[[k]])
      oc <- first_at(x, outcome_p[[k]])
      wn <- first_at(x, warn_p)
      ok <- !is.na(st) && st <= 20L && !is.na(oc) && oc <= 20L && (is.na(wn) || wn <= 20L)
      gate[[length(gate) + 1L]] <- data.frame(role = role, kind = k, case = id, lines = length(x), status_line = st,
        outcome_line = oc, warning_line = wn, gate = if (ok) "PASS" else "FAIL", stringsAsFactors = FALSE)
    }
  }
  gate <- do.call(rbind, gate)
  ws119_write_csv(gate, file.path(out, "gallery-first-screen.csv"))
  cand_gate <- gate[gate$role == "candidate", ]
  cat(sprintf("gallery: %d case-widths, %d changed, %d unexplained; first screen (candidate): %d of %d PASS\n",
              nrow(disp), sum(disp$changed), sum(grepl("UNEXPLAINED", disp$disposition)),
              sum(cand_gate$gate == "PASS"), nrow(cand_gate)))
}
`%||%` <- function(a, b) if (is.null(a)) b else a

# capture.R:258-262 asserts ledgr_run_fills(bt) and ledgr_results(bt, "fills")
# hold the same columns. LDG-3436 put run_id first on the second only, so the
# candidate stops there (see README, Findings). With --shim-ldg3436 the
# candidate's `make` runs capture.R by source() with only that one assertion
# recorded instead of enforced; every other stopifnot() is unchanged. The
# shim and its outcome are written to capture-shim.txt. Drop the flag once
# the finding is disposed.
ws119_capture_shim <- function(scratch, mode) {
  known <- "identical(lapply(direct, identity), lapply(wrapped, identity))"
  log <- character()
  env <- new.env(parent = globalenv())
  env$commandArgs <- function(trailingOnly = FALSE) if (trailingOnly) c(scratch, mode) else base::commandArgs()
  env$stopifnot <- function(...) {
    calls <- as.list(substitute(list(...)))[-1L]
    text <- vapply(calls, function(x) paste(deparse(x, width.cutoff = 500L), collapse = ""), "")
    hit <- text == known
    for (i in which(hit)) log <<- c(log, sprintf("%s -> %s", known, isTRUE(eval(calls[[i]], parent.frame()))))
    if (any(!hit)) eval(as.call(c(quote(base::stopifnot), calls[!hit])), parent.frame())
    invisible(TRUE)
  }
  on.exit(writeLines(c("capture.R run with the LDG-3436 shim (gallery_replay.R --shim-ldg3436).",
                       "Recorded instead of enforced:", if (length(log)) log else "assertion not reached"),
                     file.path(scratch, "capture-shim.txt")), add = TRUE)
  sys.source(file.path(round3, "capture.R"), envir = env, keep.source = FALSE)
}

mode <- args[[1L]]
if (identical(mode, "capture-shim")) {
  ws119_capture_shim(args[[2L]], args[[3L]])
} else if (identical(mode, "supplement")) {
  ws119_supplement(args[[2L]], args[[3L]], args[[4L]], args[[5L]], if (length(args) >= 6L) args[[6L]])
} else if (identical(mode, "compare")) {
  ws119_gallery_compare(args[[2L]], args[[3L]])
} else {
  if (length(args) < 4L) stop("usage: gallery_replay.R <base lib> <candidate lib> <out dir> <work dir>")
  libs <- c(base = normalizePath(args[[1L]], winslash = "/", mustWork = TRUE),
            candidate = normalizePath(args[[2L]], winslash = "/", mustWork = TRUE))
  out <- args[[3L]]
  work <- normalizePath(args[[4L]], winslash = "/", mustWork = FALSE)
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  deps <- ws119_nottr_deps(file.path(dirname(work), "nottr-deps"))
  empty <- file.path(work, "no-user-lib")
  dir.create(empty, recursive = TRUE, showWarnings = FALSE)
  for (role in names(libs)) {
    scratch <- file.path(work, role, "capture")
    unlink(scratch, recursive = TRUE)
    dir.create(scratch, recursive = TRUE)
    shim <- role == "candidate" && "--shim-ldg3436" %in% args
    st <- if (shim) {
      ws119_vanilla(ws119_self(), c("capture-shim", scratch, "make"),
                    c(R_LIBS = paste(libs[[role]], ws119_floor_lib, sep = ";")), file.path(work, role, "tmp-make"))
    } else {
      ws119_vanilla(file.path(round3, "capture.R"), c(scratch, "make"),
                    c(R_LIBS = paste(libs[[role]], ws119_floor_lib, sep = ";")), file.path(work, role, "tmp-make"))
    }
    if (shim) file.copy(file.path(scratch, "capture-shim.txt"), file.path(out, "gallery-capture-shim.txt"), overwrite = TRUE)
    if (st != 0L) stop("capture make failed for ", role)
    st <- ws119_vanilla(file.path(round3, "capture.R"), c(scratch, "read"),
                        c(R_LIBS = paste(libs[[role]], deps, sep = ";"), R_LIBS_USER = empty, R_LIBS_SITE = empty),
                        file.path(work, role, "tmp-read"))
    if (st != 0L) stop("capture read failed for ", role)
    if (role == "candidate") {
      for (m in c("live", "reopened")) {
        st <- ws119_child(c("supplement", libs[[role]], scratch, m, file.path(scratch, paste0("supplement-", m, ".rds"))),
                          file.path(work, role, paste0("tmp-", m)))
        if (st != 0L) stop("supplement failed: ", m)
      }
      st <- ws119_child(c("supplement", libs[[role]], scratch, "copied", file.path(scratch, "supplement-copied.rds"), deps),
                        file.path(work, role, "tmp-copied"), extra_env = c(R_LIBS_USER = empty, R_LIBS_SITE = empty))
      if (st != 0L) stop("supplement failed: copied")
    }
    ws119_vanilla(file.path(round3, "probes", "first_screen.R"), c(scratch, file.path(out, paste0("round3-first-screen-", role, ".csv"))),
                  c(R_LIBS = paste(libs[[role]], ws119_floor_lib, sep = ";")), file.path(work, role, "tmp-fs"))
  }
  quit(status = ws119_child(c("compare", work, out), file.path(work, "tmp-compare")))
}
