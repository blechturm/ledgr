# R2 documentation-roles probe. Read-only against the repository.
#
# Usage, one mode per fresh process:
#   Rscript probe.R <mode> <repo> <lib> <scratch> <evidence>
# mode     articles | discovery | handoff | verify
# repo     worktree root (sources only; nothing is loaded from it)
# lib      library holding an installed ledgr (archive with or without vignettes)
# scratch  fresh empty directory for stores and child scripts
# evidence directory for the CSV this mode writes
#
# Dependencies come from the user library after `lib`. No pkgload, no
# load_all and no working directory inside the checkout.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 5L)
mode <- args[[1]]; repo <- args[[2]]; lib <- args[[3]]
scratch <- args[[4]]; evidence <- args[[5]]
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
dir.create(evidence, recursive = TRUE, showWarnings = FALSE)
userlib <- "C:/Users/maxth/AppData/Local/R/win-library/4.6"
.libPaths(c(lib, userlib))
rscript <- file.path(R.home("bin"), "Rscript.exe")
write_csv <- function(x, name) utils::write.csv(x, file.path(evidence, name), row.names = FALSE)

# ---- chunk parser: ```{r} blocks with #| options -------------------------
chunks <- function(path) {
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  open <- grep("^```\\{r", lines); out <- list()
  for (s in open) {
    e <- s + which(lines[(s + 1):length(lines)] == "```")[1]
    body <- lines[(s + 1):(e - 1)]
    opt <- function(key) any(grepl(sprintf("^#\\|\\s*%s:\\s*false", key), body))
    out[[length(out) + 1]] <- list(
      label = sub("^#\\|\\s*label:\\s*", "", c(grep("^#\\|\\s*label:", body, value = TRUE), NA)[1]),
      hidden = opt("include") || opt("echo"), eval = !opt("eval"),
      code = body[!grepl("^#\\|", body)])
  }
  out
}

# A child script evaluates chunks in order in an empty directory and reports
# the first failure. It never sees the repository.
child <- function(chs, wd, result) {
  body <- vapply(chs, function(ch) paste(deparse(paste(ch$code, collapse = "\n")), collapse = ""), "")
  labels <- vapply(chs, function(ch) if (is.na(ch$label)) "" else ch$label, "")
  c(sprintf(".libPaths(c(%s, %s))", deparse(lib), deparse(userlib)),
    sprintf("setwd(%s)", deparse(wd)),
    "options(warn = 1, width = 80)",
    sprintf("codes <- c(%s)", paste(body, collapse = ",\n")),
    sprintf("labels <- c(%s)", paste(deparse(labels), collapse = "")),
    "for (i in seq_along(codes)) {",
    "  ok <- tryCatch({ eval(parse(text = codes[[i]]), envir = globalenv()); TRUE },",
    "    error = function(e) { writeLines(c(i, labels[[i]], gsub('[\\r\\n]+', ' ', conditionMessage(e))),",
    sprintf("      %s); FALSE })", deparse(result)),
    "  if (!ok) quit(status = 1)",
    "}",
    sprintf("writeLines(c(0, '', ''), %s)", deparse(result)))
}

if (mode == "articles") {
  files <- c(list.files(file.path(repo, "vignettes"), pattern = "[.]qmd$", full.names = TRUE),
             file.path(repo, "README.Rmd"))
  rows <- list()
  run_one <- function(name, chs, variant) {
    wd <- file.path(scratch, paste0(name, "-", variant)); dir.create(wd, showWarnings = FALSE)
    res <- file.path(scratch, paste0(name, "-", variant, ".txt"))
    script <- file.path(scratch, paste0(name, "-", variant, ".R"))
    writeLines(child(chs, wd, res), script, useBytes = TRUE)
    t0 <- Sys.time()
    status <- system2(rscript, c("--vanilla", shQuote(script, type = "cmd")),
                      stdout = file.path(scratch, paste0(name, "-", variant, ".log")),
                      stderr = file.path(scratch, paste0(name, "-", variant, ".log")), timeout = 900)
    r <- if (file.exists(res)) readLines(res) else c(NA, "", "no result (timeout or crash)")
    data.frame(article = name, variant = variant, chunks = length(chs), exit = status,
               failed_chunk = as.integer(r[1]), failed_label = r[2], error = substr(r[3], 1, 240),
               seconds = round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1))
  }
  for (f in files) {
    name <- sub("[.](qmd|Rmd)$", "", basename(f))
    all <- Filter(function(ch) ch$eval, chunks(f))
    visible <- Filter(function(ch) !ch$hidden, all)
    v <- run_one(name, visible, "visible")
    rows[[length(rows) + 1]] <- v
    if (v$exit != 0) rows[[length(rows) + 1]] <- run_one(name, all, "all")
    message(name, " visible exit ", v$exit, " ", v$seconds, " s")
  }
  write_csv(do.call(rbind, rows), "articles.csv")
}

if (mode == "discovery") {
  library(ledgr)
  v <- utils::vignette(package = "ledgr", lib.loc = lib)$results
  docs <- list.files(system.file("doc", package = "ledgr", lib.loc = lib))
  rd <- tools::Rd_db("ledgr", lib.loc = lib)
  text <- vapply(rd, function(x) paste(as.character(x), collapse = ""), "")
  refs <- unique(unlist(regmatches(text, gregexpr('system.file\\("doc", "[^"]+"|vignette\\("[^"]+"', text))))
  target <- sub('.*"([^"]+)"$', "\\1", refs)
  target <- sub("[.]html$", "", target)
  out <- data.frame(kind = c(rep("vignette", nrow(v)), rep("doc_file", length(docs)), rep("help_ref", length(refs))),
    name = c(v[, "Item"], docs, refs),
    title = c(v[, "Title"], rep("", length(docs)), rep("", length(refs))),
    resolves = c(rep(TRUE, nrow(v) + length(docs)),
                 target %in% v[, "Item"] | paste0(target, ".html") %in% docs))
  pkg_help <- paste(as.character(rd[["ledgr-package.Rd"]]), collapse = "")
  out <- rbind(out, data.frame(kind = "package_help_mentions_build_vignettes",
    name = "build_vignettes|vignettes", title = "",
    resolves = grepl("build_vignettes|dependencies = TRUE|--build-vignettes", pkg_help)))
  write_csv(out, "discovery.csv")
}

if (mode %in% c("handoff", "verify")) library(ledgr)
bars <- function(id, day, open, close) data.frame(ts_utc = as.POSIXct(day, tz = "UTC"),
  instrument_id = id, open = open, high = pmax(open, close), low = pmin(open, close),
  close = close, volume = 1000)
# Two instruments. Decision Jan 6 close: sell all AAA, buy 9 BBB. BBB gaps up
# at the Jan 7 open, so the sale fills and the purchase is refused.
two <- function() rbind(
  bars("AAA", as.Date("2025-01-06") + 0:2, c(10, 10, 10), c(10, 10, 10)),
  bars("BBB", as.Date("2025-01-06") + 0:2, c(10.9, 12, 12), c(10.9, 12, 12)))
rotate <- function(ctx, params) {
  # Rotate while AAA is held; hold afterwards. The first decision sells AAA.
  if (ctx$position[["AAA"]] == 0) return(ctx$hold())
  target <- ctx$flat(); target[["BBB"]] <- 9; target
}
make_run <- function(path, run_id = "rotation") {
  s <- ledgr_snapshot_from_df(two(), snapshot_id = "two", db_path = path, price_basis = "split_adjusted")
  ex <- ledgr_experiment(s, rotate, opening = ledgr_opening(cash = 1, positions = c(AAA = 10),
    cost_basis = c(AAA = 10)), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(ex, params = list(), run_id = run_id)
  list(s = s, bt = bt)
}

if (mode == "handoff") {
  author <- file.path(scratch, "author.duckdb")
  r <- make_run(author); close(r$bt); ledgr_snapshot_close(r$s)
  moved <- file.path(scratch, "moved", "received.duckdb")
  dir.create(dirname(moved)); file.copy(author, moved); unlink(author)
  Sys.chmod(moved, "0444")
  try_read <- function(label, expr) tryCatch({ force(expr); data.frame(step = label, ok = TRUE, detail = "") },
    error = function(e) data.frame(step = label, ok = FALSE, detail = paste(class(e)[1], substr(conditionMessage(e), 1, 160))))
  out <- list(data.frame(step = "closed_store_bytes", ok = TRUE, detail = file.size(moved)),
    data.frame(step = "file_read_only", ok = file.access(moved, 2) != 0, detail = ""))
  s <- NULL; bt <- NULL
  out[[3]] <- try_read("open_verify_read_only", s <- ledgr_snapshot_open(moved, verify = TRUE))
  if (!is.null(s)) {
    out[[4]] <- try_read("run_open", bt <- ledgr_run_open(s, "rotation"))
    if (!is.null(bt)) {
      why <- NULL
      out[[5]] <- try_read("explain_BBB", why <- ledgr_run_explain(bt, "BBB"))
      if (!is.null(why)) out[[6]] <- data.frame(step = "explained_reason",
        ok = identical(why$execution_reason[1], "insufficient_cash"), detail = why$execution_reason[1])
      close(bt)
    }
    ledgr_snapshot_close(s)
  }
  Sys.chmod(moved, "0666")
  write_csv(do.call(rbind, out), "handoff.csv")
}

if (mode == "verify") {
  r <- make_run(file.path(scratch, "verify.duckdb"))
  fills <- ledgr_results(r$bt, "fills"); why <- ledgr_run_explain(r$bt, "BBB")
  # A documented explanation, expressed as an assertion on returned values.
  claim <- function(instrument, reason) {
    w <- ledgr_run_explain(r$bt, instrument)
    identical(w$execution_reason[1], reason) && !instrument %in% fills$instrument_id[fills$side == "BUY"]
  }
  printed <- function(width) { old <- options(width = width); on.exit(options(old))
    paste(utils::capture.output(print(r$bt)), collapse = "\n") }
  diag80 <- { old <- options(width = 80)
    x <- paste(utils::capture.output(print(ledgr_results(r$bt, "diagnostics"))), collapse = "\n")
    options(old); x }
  run80 <- printed(80)
  # A text pin cannot say which instrument it is about: the same search
  # supports the true BBB claim and the planted AAA claim alike.
  pin <- function(instrument) grepl("insufficient_cash", run80, fixed = TRUE)
  out <- data.frame(check = c(
      "value: BBB refused for insufficient_cash (true claim)",
      "value: BBB refused for no_price (planted wrong reason)",
      "value: AAA refused for insufficient_cash (planted wrong instrument)",
      "text pin on print(bt): supports the true BBB claim",
      "text pin on print(bt): also supports the planted AAA claim",
      "text pin on diagnostics print at width 80 finds the reason",
      "print snapshot: print(bt) identical at width 80 and 120",
      "value: sale of AAA filled before refused purchase"),
    result = c(claim("BBB", "insufficient_cash"), claim("BBB", "no_price"), claim("AAA", "insufficient_cash"),
      pin("BBB"), pin("AAA"), grepl("insufficient_cash", diag80, fixed = TRUE),
      identical(printed(80), printed(120)),
      identical(fills$instrument_id, "AAA") && identical(fills$side, "SELL")))
  write_csv(out, "verify.csv")
  close(r$bt); ledgr_snapshot_close(r$s)
}
