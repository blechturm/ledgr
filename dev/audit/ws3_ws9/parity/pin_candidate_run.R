# Usage: Rscript --vanilla pin_candidate_run.R <pin_script_basename> <lib-ebc9cb24> <original remaining arguments...>
# Keep the original argument list and recipes. Redirect fixed scratch locations
# in the sourced port setup and retain the two stores used by direct reads.
params22 <- commandArgs(TRUE)
dir22 <- "E:/ledgr-tmp/pin-port-all/prep41"
support22 <- "dev/audit/ws3_ws9/parity"
stopifnot(startsWith(readLines(file.path(params22[2],"SOURCE_COMMIT.txt"))[1],"ebc9cb24"))
# Preserve worker arguments. Refuse an arm only when it would spawn workers.
if (!exists("single_process_hook", inherits = FALSE)) {
  single_process_hook <- function(...) {
    suppressMessages(trace("ledgr_parallel_mirai_start", where = asNamespace("ledgr"),
      tracer = quote({
        case <- if (exists("id", envir = globalenv(), inherits = FALSE))
          get("id", envir = globalenv(), inherits = FALSE) else "<unbound>"
        message("pin_audit_worker_limit [", case,
                "]: Worker launch skipped under the one-R-process audit limit.")
        stop(structure(
          list(message = "Worker launch skipped under the one-R-process audit limit.", call = NULL),
          class = c("pin_audit_worker_limit", "error", "condition")))
      }), print = FALSE))
  }
  setHook(packageEvent("ledgr", "onLoad"), single_process_hook)
}
commandArgs <- function(trailingOnly = FALSE) if (trailingOnly) params22[-1] else base::commandArgs()
parse <- function(file = NULL, ...) {
  if (is.null(file)) return(base::parse(...))
  if (basename(file) != "pin_port_all.R") return(base::parse(file, ...))
  src <- readLines(file)
  src <- sub('tmpdir = "E:/ledgr-tmp/pin-port-all"', 'tmpdir = "E:/ledgr-tmp/pin-port-all/prep41"', src, fixed = TRUE)
  src <- sub("<USER_HOME>", "<home>", src, fixed = TRUE)
  src[grep("[Uu]sers", src, fixed = TRUE)] <- '  gsub(pattern22, "<home>", x, perl = TRUE)'
  if (params22[1] == "pin_port_all")
    src <- append(src, "  check22(id, runs[[length(runs)]])", after=grep("^  write_outputs\\(\\)",src))
  base::parse(text = src, ...)
}
file22 <- file.path(support22, paste0(params22[1], ".R"))
pattern22 <- local({
  for (x in base::parse(file.path(support22,"pin_port_redact.R")))
    if (is.call(x) && identical(x[[1]],as.name("<-")) &&
        as.character(x[[2]]) %in% c("bs","sep","segment","pattern")) eval(x)
  pattern
})
saveRDS <- function(object, ...) {
  inspect <- function(x) {
    if (is.character(x)) stopifnot(!any(grepl(pattern22,x,perl=TRUE)))
    if (is.list(x)) invisible(lapply(x,inspect))
  }
  inspect(object)
  base::saveRDS(object,...)
}
src22 <- readLines(file22)
if (params22[1] == "pin_port_capture") {
  before22 <- grep("for (db in list.files(work",src22,fixed=TRUE)
  src22 <- append(src22, '  if (id %in% c("s2_cost_chain","failures")) stopifnot(file.copy(file.path(work,paste0(id,".duckdb")),out_dir))',after=before22-1L)
}
if (params22[1] == "pin_port_all") {
  prior22 <- read.csv("E:/ledgr-tmp/pin-port-all/prep22/port-joined/integrated_runs.csv",
                      colClasses = "character")
  check22 <- function(id, row) {
    fields <- c("outcome", "stage", "condition_class", "detail")
    ref <- prior22[prior22$case == id, fields, drop = FALSE]
    current <- setNames(lapply(fields, function(n) gsub("\r", "", safe_text(row[[n]]))), fields)
    if (nrow(ref) == 1L && identical(lapply(ref, function(x) gsub("\r", "", x)), current))
      return(invisible(NULL))
    differences <- data.frame(case = id, field = fields,
                              recorded = if (nrow(ref) == 1L) unlist(ref) else NA_character_,
                              candidate = unlist(current))
    log <- file.path(dir22, "condition_changes.csv")
    append <- file.exists(log)
    write.table(differences, log, sep = ",", row.names = FALSE,
                col.names = !append, append = append, fileEncoding = "UTF-8")
  }
  eval(parse(file22), globalenv())
  quit()
}
if (params22[1] == "pin_direct_1_stored") {
  src22 <- gsub('file.path("E:/ledgr-tmp/pin-port-all", caps,', 'file.path(dir22, c("capture","fact-endpoints","opened"),', src22, fixed=TRUE)
  src22 <- sub('session_14ff8296f22a2/stores_14ff8a344ae','prep41/capture',src22,fixed=TRUE)
  src22 <- sub('session_7f7472884e6c/stores_7f7415554c90','prep41/capture',src22,fixed=TRUE)
  src22 <- sub('session_e25866f27eff/stores_e25860bb7f51','prep41/second-cost',src22,fixed=TRUE)
  src22 <- gsub("prep13/restart","prep41/restart",src22,fixed=TRUE)
  src22 <- gsub("prep17/replay","prep41/replay",src22,fixed=TRUE)
}
if (params22[1] == "pin_owed_surfaces" && length(params22) == 5L && params22[3] == "--unions")
  params22 <- params22[c(1,3,2,4,5)]
if (params22[1] == "pin_direct_2_recovery")
  params22 <- append(params22, "current", after=1L)
if (params22[1] == "pin_integrated_opened")
  src22 <- sub("pin_integrated_run.R", "pin_candidate_run.R", src22, fixed = TRUE)
src22 <- gsub('"40343f75"', '"ebc9cb24"', src22, fixed = TRUE)
src22 <- gsub("prep20/review-1/", "prep41/", src22, fixed = TRUE)
src22 <- gsub("prep20/2/", "prep41/", src22, fixed = TRUE)
eval(base::parse(text = src22), globalenv())
