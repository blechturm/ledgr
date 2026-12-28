# Cut 58 WS119 (LDG-3439) shared harness helpers. Sourced by the harnesses in
# this folder; no harness logic lives here. Nothing here changes a ledgr
# result: the tracers count and record calls and return to the original code.

ws119_floor_lib <- "C:/Users/maxth/AppData/Local/R/win-library/4.6"
ws119_rscript <- file.path(R.home("bin"), "Rscript.exe")

# The script's own path, folder and the repository root (four levels up).
ws119_self <- function() {
  normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]),
                winslash = "/")
}
ws119_here <- function() dirname(ws119_self())
ws119_repo <- function() normalizePath(file.path(ws119_here(), "..", "..", "..", ".."), winslash = "/")

# Put one installed ledgr library first, then the dependency floor, and attach
# ledgr. `floor = FALSE` keeps the floor away (copies without TTR).
ws119_use_lib <- function(lib, floor = TRUE, extra = character()) {
  paths <- c(lib, extra, if (floor) ws119_floor_lib)
  .libPaths(paths, include.site = floor)
  suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
  options(crayon.enabled = FALSE, cli.num_colors = 1, pillar.sigfig = 3)
  Sys.setenv(TZ = "UTC")
  invisible(find.package("ledgr"))
}

# Run this script again in a child process with TMPDIR, TMP and TEMP set to
# `tmp` (so the child's tempdir() is on E:) and the debug switch off. Returns
# the child's exit status; the parent then quits with it.
ws119_child <- function(args, tmp, script = ws119_self(), extra_env = character()) {
  dir.create(tmp, recursive = TRUE, showWarnings = FALSE)
  old <- Sys.getenv(c("TMPDIR", "TMP", "TEMP", "LEDGR_INTERNAL_DEBUG", "WS119_CHILD", names(extra_env)),
                    unset = NA)
  on.exit({
    for (k in names(old)) if (is.na(old[[k]])) Sys.unsetenv(k) else do.call(Sys.setenv, as.list(old[k]))
  }, add = TRUE)
  Sys.setenv(TMPDIR = tmp, TMP = tmp, TEMP = tmp, WS119_CHILD = "1")
  Sys.unsetenv("LEDGR_INTERNAL_DEBUG")
  if (length(extra_env)) do.call(Sys.setenv, as.list(extra_env))
  system2(ws119_rscript, shQuote(c(script, args), type = "cmd"))
}
ws119_is_child <- function() identical(Sys.getenv("WS119_CHILD"), "1")

# A dependency library without TTR: every package ledgr imports or links,
# recursively, copied from the floor. ledgr itself comes from the build's own
# library, which holds only ledgr.
ws119_nottr_deps <- function(dir) {
  marker <- file.path(dir, "ws119-deps.txt")
  if (file.exists(marker)) return(dir)
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  db <- utils::installed.packages(lib.loc = c(ws119_floor_lib, .Library))
  roots <- c("collapse", "codetools", "DBI", "digest", "duckdb", "rlang", "tibble", "cpp11")
  deps <- tools::package_dependencies(roots, db = db, which = c("Depends", "Imports", "LinkingTo"),
                                      recursive = TRUE)
  need <- setdiff(unique(c(roots, unlist(deps, use.names = FALSE))), c("R", "TTR"))
  need <- need[!need %in% rownames(utils::installed.packages(lib.loc = .Library))]
  stopifnot(!"TTR" %in% need)
  src <- vapply(need, function(p) find.package(p, lib.loc = ws119_floor_lib), "")
  stopifnot(all(file.copy(src, dir, recursive = TRUE)))
  writeLines(sort(need), marker)
  dir
}

# DBI boundary tracer: counts connection opens and closes and every DBI call
# that sends SQL or touches tables, with the statement text. Installed with
# trace() on the DBI generics and duckdb::duckdb_register.
ws119_dbi <- new.env(parent = emptyenv())
ws119_dbi$log <- data.frame(fn = character(), sql = character(), stringsAsFactors = FALSE)
ws119_dbi_generics <- c("dbConnect", "dbDisconnect", "dbGetQuery", "dbSendQuery", "dbExecute",
                        "dbSendStatement", "dbAppendTable", "dbWriteTable", "dbReadTable",
                        "dbListTables", "dbExistsTable", "dbListFields")
ws119_dbi_note <- function(fn, sql) {
  # A tracer must never fail the traced call: any text problem records "?".
  text <- tryCatch({
    if (is.null(sql) || !length(sql)) NA_character_ else {
      if (isS4(sql) && methods::is(sql, "Id")) sql <- paste(unlist(sql@name), collapse = ".")
      else if (isS4(sql)) sql <- methods::as(sql, "character")
      substr(gsub("[[:space:]]+", " ", paste(as.character(sql), collapse = " ")), 1L, 400L)
    }
  }, error = function(e) "?")
  ws119_dbi$log[nrow(ws119_dbi$log) + 1L, ] <- list(fn, text)
}
ws119_install_dbi_trace <- function() {
  for (g in ws119_dbi_generics) {
    arg <- switch(g, dbGetQuery = , dbSendQuery = , dbExecute = , dbSendStatement = "statement",
                  dbAppendTable = , dbWriteTable = , dbReadTable = , dbExistsTable = , dbListFields = "name",
                  NULL)
    tracer <- if (is.null(arg)) bquote(.(ws119_dbi_note)(.(g), NA_character_)) else
      bquote(.(ws119_dbi_note)(.(g), tryCatch(get(.(arg), inherits = FALSE), error = function(e) NA_character_)))
    suppressMessages(trace(g, tracer = tracer, where = asNamespace("DBI"), print = FALSE))
  }
  suppressMessages(trace("duckdb_register", tracer = bquote(.(ws119_dbi_note)("duckdb_register", NA_character_)),
                         where = asNamespace("duckdb"), print = FALSE))
  # Self-test: one connection, one query, one close on a scratch database.
  ws119_dbi_reset()
  con <- DBI::dbConnect(duckdb::duckdb())
  DBI::dbGetQuery(con, "SELECT 1 AS one")
  DBI::dbDisconnect(con, shutdown = TRUE)
  seen <- ws119_dbi$log$fn
  stopifnot(sum(seen == "dbConnect") >= 1L, sum(seen == "dbGetQuery") >= 1L, sum(seen == "dbDisconnect") >= 1L)
  ws119_dbi_reset()
  invisible(TRUE)
}
ws119_dbi_reset <- function() ws119_dbi$log <- ws119_dbi$log[0, ]
ws119_dbi_counts <- function() {
  f <- ws119_dbi$log$fn
  c(db_connect = sum(f == "dbConnect"), db_disconnect = sum(f == "dbDisconnect"),
    db_query = sum(f %in% c("dbGetQuery", "dbSendQuery", "dbExecute", "dbSendStatement")),
    db_table = sum(f %in% c("dbAppendTable", "dbWriteTable", "dbReadTable", "dbListTables", "dbExistsTable",
                            "dbListFields", "duckdb_register")))
}
# Tables named in the recorded SQL (FROM / JOIN / INTO / UPDATE targets).
ws119_sql_tables <- function(sql) {
  sql <- sql[!is.na(sql)]
  # Qualified names (db."main".table) keep their last part.
  ident <- "\"?[A-Za-z_][A-Za-z0-9_]*\"?"
  hits <- regmatches(sql, gregexpr(sprintf("(?i)\\b(from|join|into|update)\\s+%s(\\.%s)*", ident, ident), sql, perl = TRUE))
  tabs <- unlist(lapply(hits, function(h) {
    name <- sub("(?i)^(from|join|into|update)\\s+", "", h, perl = TRUE)
    gsub("\"", "", sub("^.*\\.", "", name))
  }))
  sort(unique(tolower(tabs)))
}

# Rename the store away and back: succeeds only when no handle holds it.
ws119_released <- function(path) {
  moved <- paste0(path, ".ws119-moved")
  ok <- isTRUE(file.rename(path, moved))
  if (ok) stopifnot(file.rename(moved, path))
  ok
}

# Mask generated identifiers, times and local paths in printed text.
ws119_mask <- function(x) {
  x <- gsub("sweep_[0-9a-f]{4,16}(…|\\.\\.\\.)?", "sweep_<id>", x)
  x <- gsub("[0-9]{4}-[0-9]{2}-[0-9]{2}[ T][0-9]{2}:[0-9]{2}:[0-9]{2}(\\.[0-9]+)?( UTC|Z)?", "<time>", x)
  x <- gsub("[A-Za-z]:[\\\\/][^ \"']*", "<path>", x)
  x <- gsub("[0-9]+(\\.[0-9]+)? (secs|seconds|s elapsed)", "<elapsed>", x)
  sub("[ \t]+$", "", x)
}

ws119_write_csv <- function(x, path) {
  utils::write.csv(x, path, row.names = FALSE, fileEncoding = "UTF-8")
  invisible(path)
}
