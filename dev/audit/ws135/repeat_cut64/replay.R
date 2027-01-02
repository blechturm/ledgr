Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
args <- commandArgs(TRUE)
stopifnot(length(args) %in% c(5L, 6L))
lib <- args[[1L]]
role <- args[[2L]]
mode <- args[[3L]]
scratch <- args[[4L]]
out <- args[[5L]]
.libPaths(c(lib, if (mode == "read") args[[6L]] else .libPaths()), include.site = mode != "read")
stopifnot((mode == "read") == !length(find.package("TTR", quiet = TRUE)))
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)

replay <- "dev/audit/cut58/ws119/gallery_replay.R"
source(file.path(dirname(replay), "helpers.R"))
definitions <- Filter(function(e) is.call(e) && identical(e[[1L]], quote(`<-`)) &&
  startsWith(as.character(e[[2L]]), "ws119_"), as.list(parse(replay, encoding = "UTF-8")))
for (expr in definitions) eval(expr)

capture <- "dev/audit/ws11a/round3/capture.R"
env <- new.env(parent = globalenv())
env$commandArgs <- function(trailingOnly = FALSE) if (trailingOnly) c(scratch, mode) else base::commandArgs()
results <- list()
keep <- function(id) grepl("^LDG-346[56] ", ws119_owner(id))
same <- function(before, after) identical(lapply(before, ws119_mask), lapply(after, ws119_mask))

wrap <- function(original) {
  force(original)
  function(id, expr, section = group, expected_error = FALSE) {
    if (!keep(id)) return(invisible(NULL))
    caller <- parent.frame()
    if (missing(section)) section <- get("group", envir = caller)
    code <- substitute(expr)
    call <- as.call(list(original, id, code, section = section, expected_error = expected_error))
    eval(call, caller)
    first <- env$captures[[id]]$views
    env$captures[[id]] <- NULL
    eval(call, caller)
    views <- env$captures[[id]]$views
    stopifnot(all(vapply(names(views), function(w) same(first[[w]][c("text", "notes")],
                                                        views[[w]][c("text", "notes")]), TRUE)))
    kind <- ws119_gate_kind(id)
    row <- data.frame(role = role, case = id, owner = ws119_owner(id),
                      reproduced = TRUE, gate = "", evidence_ends = NA_integer_)
    if (!is.na(kind)) {
      invisible(utils::capture.output(value <- eval(code, caller)))
      gate <- ws119_first_screen(views[["80"]]$text, ws119_expect_case(kind, value, caller), role = role)
      row$gate <- gate$gate
      lines <- unlist(gate[c("status_line", "outcome_line", "warning_line")])
      if (any(!is.na(lines))) row$evidence_ends <- max(lines, na.rm = TRUE)
    }
    results[[id]] <<- row
    invisible(NULL)
  }
}

code <- as.list(parse(capture, encoding = "UTF-8"))
branches <- which(vapply(code, function(e) is.call(e) && identical(e[[1L]], quote(`if`)) &&
  identical(e[[2L]], quote(args[2] == "read")), TRUE))
stopifnot(length(branches) == 1L)
for (expr in code[seq_len(branches - 1L)]) {
  eval(expr, env)
  if (is.call(expr) && identical(expr[[1L]], quote(`<-`)) && identical(expr[[2L]], quote(show_case))) {
    env$show_case <- wrap(env$show_case)
  }
}

# Use the original groups that build and print WS135 cases. The read block
# still checks the copied explanation against the author value and checksum.
body <- as.list(code[[branches]][[if (mode == "read") 3L else 4L]])[-1L]
if (mode == "make") {
  groups <- vapply(body, function(e) {
    if (is.call(e) && identical(e[[1L]], quote(`<-`)) && identical(e[[2L]], quote(group))) e[[3L]] else ""
  }, "")
  starts <- which(nzchar(groups))
  sections <- split(seq_along(body), findInterval(seq_along(body), starts))
  key <- groups[starts]
  for (group in c("Three bars and three outcomes", "Data and strategy", "Runs and readers")) {
    for (expr in body[sections[[as.character(match(group, key))]]]) eval(expr, env)
  }
  eval(quote({
    ledgr_snapshot_close(s)
    stopifnot(file.copy(db, copy), file.rename(db, file.path(out, "moved.duckdb")))
  }), env)
  quick <- body[sections[[as.character(match("Native results at scale", key))]]]
  stop_at <- which(vapply(quick, function(e) is.call(e) && identical(e[[1L]], quote(close)) &&
    identical(e[[2L]], quote(bt)), TRUE))
  stopifnot(length(stop_at) == 1L)
  for (expr in quick[seq_len(stop_at)]) eval(expr, env)
  eval(quote(ledgr_snapshot_close(s)), env)
} else {
  for (expr in body) {
    if (is.call(expr) && identical(expr[[1L]], quote(`<-`)) && identical(expr[[2L]], quote(session_id))) next
    eval(expr, env)
  }
}
stopifnot(length(results) == if (mode == "make") 14L else 1L, !length(env$errors))
rows <- do.call(rbind, results)
ws119_write_csv(rows, file.path(out, paste0("replay-", role, "-", mode, ".csv")))
print(rows[c("case", "reproduced", "gate", "evidence_ends")], row.names = FALSE)
stopifnot(all(rows$gate %in% c("", "PASS")))
