# Stage 4. Run in a fresh Rscript --vanilla with paused ledgr on R_LIBS.
# No replacement analyser, composer or preflight. Use only synthetic inputs.
args <- commandArgs(TRUE)
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
study <- dirname(script)
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
stages <- c("scope", "corpus", "author", "reader")
if (!args[1] %in% stages) {
  check <- args[1] == "--check"
  out <- if (check) tempfile("stage4-") else args[1]
  stopifnot(!file.exists(out), dir.create(out))
  root <- normalizePath(file.path(study, "../../.."), winslash = "/")
  scope <- function() {
    paths <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
    changes <- system2("git", c("-C", shQuote(root), "diff", "--no-ext-diff", "HEAD", "--", paths),
                       stdout = TRUE, stderr = FALSE)
    extra <- system2("git", c("-C", shQuote(root), "ls-files", "--others", "--exclude-standard",
                               "--", paths), stdout = TRUE)
    stopifnot(is.null(attr(changes, "status")), is.null(attr(extra, "status")))
    list(changes, lapply(file.path(root, extra), readLines, warn = FALSE))
  }
  before <- scope()
  db <- tempfile(fileext = ".duckdb")
  for (stage in stages) {
    status <- system2(file.path(R.home("bin"), "Rscript"),
      c("--vanilla", shQuote(script), stage, shQuote(normalizePath(out)), shQuote(db), args[-1]))
    stopifnot(status == 0L)
  }
  stopifnot(identical(before, scope()))
  if (check) {
    expected <- file.path(study, "response_evidence")
    stopifnot(length(list.files(out)) > 0L, identical(list.files(out), list.files(expected)))
    changes <- character()
    for (f in list.files(out)) {
      old <- readLines(file.path(expected, f))
      new <- readLines(file.path(out, f))
      if (identical(old, new)) next
      changes <- c(changes, f)
      message(f, "\n- ", paste(setdiff(old, new), collapse = "\n- "),
              "\n+ ", paste(setdiff(new, old), collapse = "\n+ "))
    }
    if (length(changes)) stop("Changed: ", paste(changes, collapse = ", "))
    stopifnot(!"--gut" %in% args)
    message("Reproduced the stage 4 record.")
  }
  quit(save = "no")
}
library(ledgr)
save_rows <- function(name, x) write.csv(x, file.path(args[2], paste0(name, ".csv")), row.names = FALSE)
prepare <- ledgr:::ledgr_strategy_prepare_definition
call_one <- function(f) tryCatch(paste(unname(f(NULL, list())), collapse = "/"),
                                error = function(e) class(e)[1])
if (args[1] == "scope") {
  # Measure namespace loads before any deliberately unresolved symbol.
  print(c(R = as.character(getRversion()), locale = Sys.getlocale("LC_COLLATE"),
          vapply(c("ledgr", "duckdb", "dplyr", "rlang"), function(n)
            as.character(packageVersion(n)), "")))
  ns <- function(f) {
    before <- loadedNamespaces()
    a <- prepare(f)
    data.frame(tier = a$preflight$tier, providers = paste(names(a$providers), unlist(a$providers),
      collapse = " "), added = paste(sort(setdiff(loadedNamespaces(), before), method = "radix"), collapse = " "))
  }
  save_rows("providers", rbind(
    cbind(case = "standard", ns(function(ctx, params) c(AAA = median(head(1:3))))),
    cbind(case = "qualified", ns(function(ctx, params) c(AAA = dplyr::lag(1:2)[2]))),
    cbind(case = "unknown", ns(function(ctx, params) stage4_missing()))))
  summary.lot <- function(object, ...) 2
  # Inspect external call targets with the existing lookup, separate from
  # admission. Do not invoke active or delayed user bindings.
  reads <- 0L
  hit <- function() { reads <<- reads + 1L; base::max }
  lookup <- function(env, name) {
    x <- ledgr:::ledgr_strategy_lookup(env, name, name, character())
    if (length(x$problems)) return(x$problems[[1]])
    if (!length(x$found)) return("absent")
    pkg <- x$found[[1]]$package
    if (nzchar(pkg)) pkg else "user"
  }
  fallbacks <- lapply(c("same", "private", "missing", "stats", "active", "lazy"), function(id) {
    box <- new.env(parent = globalenv())
    if (id == "private") box$min <- function(...) 9
    if (id == "active") makeActiveBinding("min", hit, box)
    if (id == "lazy") delayedAssign("min", hit(), assign.env = box)
    name <- switch(id, missing = "missing_fun", stats = "median", "min")
    recorded <- if (id == "stats") list(median = "stats") else list()
    bindings <- ledgr:::ledgr_strategy_verify_providers(recorded)
    closed <- ledgr:::ledgr_strategy_build(quote(function(ctx, params) NULL), bindings)
    original <- lookup(box, name)
    rebuilt <- lookup(environment(closed), name)
    same_target <- if (original %in% c("active binding", "unforced promise", "absent")) NA else
      identical(get(name, box, mode = "function"), get(name, environment(closed), mode = "function"))
    data.frame(id, name, original, rebuilt, same_target, reads)
  })
  save_rows("fallback", do.call(rbind, fallbacks))
  # Apply the existing exact definition comparator to an edited helper
  # and a same-text wrapper whose leaf lives in another environment.
  maker <- function(q) {
    force(q)
    if (q == 2) leaf <- function() 2 else leaf <- function() 7
    wrapper <- function() leaf()
    list(wrapper = wrapper, leaf = leaf)
  }
  old <- maker(2)
  live <- maker(7)
  same <- function(a, b) {
    def <- ledgr:::ledgr_strategy_definition
    ledgr:::ledgr_strategy_same_definition(def(a), def(b))
  }
  # The root sees only the replacement wrapper. Its changed leaf is
  # private to that replacement, outside every listed enclosure.
  root <- local({ wrapper <- live$wrapper; function(ctx, params) wrapper() })
  candidates <- c(list(root), old)
  save_rows("helpers", do.call(rbind, lapply(names(old), function(name) {
    visible <- vapply(candidates, function(f) {
      where <- environment(f)
      exists(name, where, inherits = FALSE) &&
        !same(get(name, where, inherits = FALSE), old[[name]])
    }, logical(1))
    data.frame(name, same_definition = same(live[[name]], old[[name]]),
      listed = old[[name]](), current = live[[name]](), direct_conflict = any(visible),
      root_call = root(NULL, NULL))
  })))
  probe_qty <- 2
  options(ledgr.probe.qty = 2)
  cases <- list(
    dispatch = function(ctx, params) c(AAA = summary(structure(1, class = "lot"))[[1]]),
    local_method = function(ctx, params) {
      summary.lot <- function(object, ...) 2
      (function(ctx, params) c(AAA = summary(structure(1, class = "lot"))[[1]]))(ctx, params)
    },
    same = function(ctx, params) { g <- function(min) min(2, 1); g(0) },
    different = local({ min <- function(...) 9; function(ctx, params) {
      g <- function(min) min(2, 1); g(0) } }),
    absent = function(ctx, params) { g <- function(missing_fun) missing_fun(1); g(0) },
    provider = function(ctx, params) { g <- function(median) median(1:3); g(0) },
    rebound = function(ctx, params) { min <- 1; min(2, 1) },
    conditional = function(ctx, params) { if (isTRUE(params$v)) min <- function(...) 9; min(2, 1) },
    handled = local({ pick_qty <- function(...) 2; function(ctx, params) {
      g <- function(pick_qty) pick_qty(2, 1)
      tryCatch(g(0), error = function(e) 1) } }),
    proven = function(ctx, params) { g <- function(min) min(2, 1); g(base::max) },
    data = local({ x <- 9; function(ctx, params) {
      d <- data.frame(x = 1:3); stats::model.frame(~x, data = d)[[1]] } }),
    missing = local({ x <- 9; function(ctx, params) stats::model.frame(~x, data = list())[[1]] }),
    column_pi = local({ pi <- 9; function(ctx, params) {
      d <- data.frame(pi = 1:3); stats::model.frame(~pi, data = d)[[1]] } }),
    explicit_global = function(ctx, params) stats::model.frame(~.GlobalEnv$probe_qty, data = list())[[1]],
    constant = local({ pi <- 9; function(ctx, params) stats::model.frame(~pi, data = list())[[1]] }),
    scale = local({ pi <- 9; function(ctx, params) {
      d <- data.frame(x = 1:3)
      stats::model.frame(~I(x * pi), data = d)[[1]] } }),
    transform = function(ctx, params) {
      d <- data.frame(x = 1:3); stats::model.frame(~median(x), data = d)[[1]] },
    quoted = function(ctx, params) as.character(quote(no_column)),
    splice = function(ctx, params) bquote(.(probe_qty)),
    dots = function(ctx, params) bquote(c(..(list(probe_qty))), splice = TRUE)[[2]],
    substitute = function(ctx, params) { x <- 3; substitute(x) },
    private = function(ctx, params) quote(.history),
    global = function(ctx, params) .GlobalEnv$probe_qty,
    global_fn = function(ctx, params) globalenv()[["probe_qty"]],
    position = function(ctx, params) pos.to.env(1)[["probe_qty"]],
    option = function(ctx, params) getOption("ledgr.probe.qty"),
    format = function(ctx, params) nchar(format(1.23456789)),
    explicit = function(ctx, params) nchar(format(1.23456789, digits = 3)),
    model = function(ctx, params) {
      d <- data.frame(x = c(1, NA, 3), y = 1:3)
      length(stats::residuals(stats::lm(y ~ x, data = d)))
    },
    contrasts = function(ctx, params) {
      d <- data.frame(y = c(1, 1, 3, 3), x = factor(c("a", "a", "b", "b")))
      round(stats::coef(stats::lm(y ~ x, data = d))[[1]])
    },
    collation = function(ctx, params) order(c("a", "B"))[1],
    radix = function(ctx, params) order(c("a", "B"), method = "radix")[1],
    options = function(ctx, params) options()[["ledgr.probe.qty"]],
    dot_options = function(ctx, params) .Options[["ledgr.probe.qty"]])
  observe <- function(id) {
    f <- cases[[id]]
    probe_qty <<- 2
    locale <- Sys.getlocale("LC_COLLATE")
    on.exit(Sys.setlocale("LC_COLLATE", locale))
    options(ledgr.probe.qty = 2, digits = 3, na.action = "na.omit",
            contrasts = c("contr.treatment", "contr.poly"))
    a <- prepare(f)
    # Hand-fed inputs to the existing builder isolate R lookup even on
    # refusals. These controls are NOT admissions. Never run private syntax.
    raw <- function(map) ledgr:::ledgr_strategy_build(
      ledgr:::ledgr_strategy_definition(f), ledgr:::ledgr_strategy_verify_providers(map))
    control <- if (id %in% c("provider", "transform")) list(median = "stats") else list()
    run <- function(fn) if (is.function(fn) && id != "private") call_one(fn) else NA_character_
    supplied <- raw(control)
    row <- data.frame(case = id, public = ledgr_strategy_preflight(f)$tier, ws85 = a$preflight$tier,
      direct = run(f), prepared = run(a$fn), base = run(raw(list())), supplied = run(supplied))
    if (id %in% c("global", "global_fn", "position", "explicit_global")) probe_qty <<- 7
    if (id %in% c("collation", "radix")) stopifnot(Sys.setlocale("LC_COLLATE", "C") == "C")
    if (id %in% c("option", "options", "dot_options")) options(ledgr.probe.qty = 7)
    if (id %in% c("format", "explicit")) options(digits = 7)
    if (id == "model") options(na.action = "na.exclude")
    if (id == "contrasts") options(contrasts = c("contr.sum", "contr.poly"))
    row$prepared_again <- run(a$fn)
    row$supplied_again <- run(supplied)
    row
  }
  save_rows("scope", do.call(rbind, lapply(names(cases), observe)))
  # Change only a formula-column binding. Compare the public tiers.
  column <- function(ctx, params) stats::model.frame(~qty_column, data = params$d)[[1]]
  tier <- function(f) c(public = ledgr_strategy_preflight(f)$tier, ws85 = prepare(f)$preflight$tier)
  before <- tier(column)
  qty_column <- 17
  save_rows("column", data.frame(path = names(before), absent = before, present = tier(column)))
  built <- prepare(cases$dispatch)$fn
  original <- call_one(built)
  registerS3method("summary", "lot", function(object, ...) 7, envir = baseenv())
  save_rows("registered", data.frame(before = original, after = call_one(built)))
  quit(save = "no")
}
if (args[1] == "corpus") {
  # Reuse the accepted WS85 fixtures as-is. No source body from the corpus runs.
  tools <- file.path(study, "../../../dev/bench/v0_2_3_cut52_helpers")
  corpus <- parse(file = file.path(tools, "corpus.R"), keep.source = FALSE)
  root <- normalizePath(file.path(study, "../../.."), winslash = "/")
  mode <- "internal"
  audit <- new.env(parent = globalenv())
  audit$root <- root
  audit$mode <- mode
  # Capture the scanner's literal functions in its own evaluation environment.
  # The scanner evaluates some once for the wrapper and again for the inner fn.
  for (x in corpus) {
    if (is.call(x) && identical(x[[1]], quote(`<-`)) &&
        as.character(x[[2]]) %in% c("paths", "scan_file")) eval(x, audit)
  }
  audit$eval <- function(expr, envir) {
    f <- base::eval(expr, envir)
    i <- parent.frame()$i
    audit$maps[[i]] <- list(f)
    f
  }
  by_file <- lapply(audit$paths, function(path) {
    audit$maps <- list()
    rows <- audit$scan_file(path)
    if (is.null(rows)) return()
    captured <- Filter(Negate(is.null), audit$maps)
    stopifnot(length(captured) == nrow(rows))
    use <- vapply(seq_along(captured), function(i) {
      if (!rows$tier[i] %in% c("tier_1", "tier_2")) return("")
      map <- prepare(captured[[i]][[1]])$providers
      map <- map[unlist(map) != "ledgr"]
      if (!length(map)) return("")
      paste(paste(names(map), unlist(map), sep = "@"), collapse = " ")
    }, "")
    data.frame(rows[c("file", "line", "column", "tier")], use)
  })
  rows <- do.call(rbind, by_file)
  print(table(sub("/.*", "", rows$file), rows$tier))
  save_rows("sizes", as.data.frame(table(group = sub("/.*", "", rows$file), tier = rows$tier)))
  save_rows("corpus", rows[rows$tier %in% c("tier_1", "tier_2") & nzchar(rows$use), ])
  quit(save = "no")
}

db <- args[3]
if (args[1] == "author") {
  px <- as.numeric(10:18)
  time <- ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8
  bars <- data.frame(instrument_id = "AAA", ts_utc = time, open = px, high = px,
                     low = px, close = px, volume = 10000)
  s <- ledgr_snapshot_from_df(bars, price_basis = "split_adjusted", snapshot_id = "study", db_path = db)
  summary.lot <- function(object, ...) 2
  strategies <- list(
    method = function(ctx, params) c(AAA = summary(structure(1, class = "lot"))[[1]]),
    option = function(ctx, params) c(AAA = getOption("ledgr.probe.qty")),
    qualified = function(ctx, params) c(AAA = dplyr::lag(c(2, 1))[[2]]),
    indirect = function(ctx, params) c(AAA = nchar(format(1.23456789))),
    contrast = function(ctx, params) {
      d <- data.frame(y = c(1, 1, 3, 3), x = factor(c("a", "a", "b", "b")))
      c(AAA = round(stats::coef(stats::lm(y ~ x, data = d))[[1]]))
    },
    fixed_contrast = function(ctx, params) {
      d <- data.frame(y = c(1, 1, 3, 3), x = factor(c("a", "a", "b", "b")))
      fit <- stats::lm(y ~ x, data = d, contrasts = list(x = "contr.treatment"))
      c(AAA = round(stats::coef(fit)[[1]]))
    },
    explicit = function(ctx, params) c(AAA = nchar(format(1.23456789, digits = 3))),
    control = function(ctx, params) c(AAA = params$qty))
} else {
  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(db, copy))
  s <- ledgr_snapshot_open(copy, "study", verify = TRUE)
  loaded <- function() "dplyr" %in% loadedNamespaces()
  before <- loaded()
  passive <- ledgr_run_strategy(s, "qualified")
  save_rows("inspection", data.frame(before, after = loaded(), verified = passive$hash_verified,
    no_closure = is.null(passive$strategy_function),
    label = trimws(grep("^Reproducibility", capture.output(print(passive)), value = TRUE))))
}
make <- function(f) ledgr_experiment(s, f, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
params <- list(qty = 2)
run <- function(ex, id) {
  bt <- ledgr_run(ex, params = params, seed = 42, run_id = id)
  on.exit(close(bt))
  data.frame(qty = ledgr_results(bt, "fills")$qty, final = tail(ledgr_results(bt, "equity")$equity, 1))
}
if (args[1] == "author") {
  options(ledgr.probe.qty = 2, digits = 3, contrasts = c("contr.treatment", "contr.poly"))
  pulse <- ledgr_pulse_snapshot(s, "AAA", time[1], cash = 1000)
  make_row <- function(id) {
    f <- strategies[[id]]
    ex <- make(f)
    a <- prepare(f)
    data.frame(id, field = unname(ex$strategy(pulse, params)), ws85 = a$preflight$tier,
      prepared = if (is.function(a$fn)) unname(a$fn(pulse, params)) else NA_real_, run(ex, id))
  }
  save_rows("author", do.call(rbind, lapply(names(strategies), make_row)))
} else {
  options(ledgr.probe.qty = if ("--gut" %in% args) 2 else 7, digits = 7,
          contrasts = c("contr.sum", "contr.poly"))
  read_row <- function(id) {
    old <- ledgr_run_info(s, id)
    text <- ledgr_run_strategy(s, id)
    stopifnot(isTRUE(text$hash_verified), is.null(text$strategy_function))
    f <- ledgr_run_strategy(s, id, trust = TRUE)$strategy_function
    fresh <- paste0("new-", id)
    result <- run(make(f), fresh)
    new <- ledgr_run_info(s, fresh)
    stopifnot(nzchar(old$strategy_source_hash), nzchar(old$config_hash),
              is.character(old$strategy_source_hash), is.character(old$config_hash))
    data.frame(id, tier = text$reproducibility_level, result,
      same_source = identical(old$strategy_source_hash, new$strategy_source_hash),
      same_config = identical(old$config_hash, new$config_hash))
  }
  ids <- sort(ledgr_run_list(s)$run_id, method = "radix")
  save_rows("reader", do.call(rbind, lapply(ids, read_row)))
}
ledgr_snapshot_close(s)
