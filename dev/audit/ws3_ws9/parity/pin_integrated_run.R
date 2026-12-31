# Usage: Rscript --vanilla pin_integrated_run.R <pin_script_basename> <lib-5bec69a3> <original remaining arguments...>
# Keep the original argument list and recipes. Redirect fixed scratch locations
# in the sourced port setup and retain the two stores used by direct reads.
params22 <- commandArgs(TRUE)
dir22 <- "E:/ledgr-tmp/pin-port-all/prep22"
support22 <- "dev/audit/ws3_ws9/parity"
stopifnot(startsWith(readLines(file.path(params22[2],"SOURCE_COMMIT.txt"))[1],"5bec69a3e"))
commandArgs <- function(trailingOnly = FALSE) if (trailingOnly) params22[-1] else base::commandArgs()
parse <- function(file = NULL, ...) {
  if (is.null(file)) return(base::parse(...))
  if (basename(file) != "pin_port_all.R") return(base::parse(file, ...))
  src <- readLines(file)
  src <- sub('tmpdir = "E:/ledgr-tmp/pin-port-all"', 'tmpdir = "E:/ledgr-tmp/pin-port-all/prep22"', src, fixed = TRUE)
  src <- sub("<USER_HOME>", "<home>", src, fixed = TRUE)
  src[grep("[Uu]sers",src,fixed=TRUE)] <- '  gsub(pattern22, "<home>", x, perl = TRUE)'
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
  prior22 <- read.csv(file.path(support22,"pin_port_all_40343f75_runs.csv"),colClasses="character")
  restart22 <- read.csv("E:/ledgr-tmp/pin-port-all/prep13/restart-full-port/pin_port_all_40343f75_runs.csv",colClasses="character")
  prior22 <- rbind(prior22[!prior22$case %in% restart22$case,],restart22)
  allowed22 <- read.csv(file.path(dir22,"opened/refusals.csv"))
  check22 <- function(id, row) {
    ref <- prior22[prior22$case == id,]
    stopifnot(nrow(ref) == 1L)
    if (id %in% allowed22$workload) {
      if (row$outcome == "ran" && row$stage == "done" && !nzchar(row$condition_class)) return()
    } else if (all(vapply(c("outcome","stage","condition_class","detail"), function(n)
      identical(gsub("\r","",ref[[n]]),gsub("\r","",safe_text(row[[n]]))), TRUE))) return()
    stop("Check changed condition for ", id)
  }
  eval(parse(file22), globalenv())
  quit()
}
if (params22[1] == "pin_direct_1_stored") {
  src22 <- gsub('file.path("E:/ledgr-tmp/pin-port-all", caps,', 'file.path(dir22, c("capture","fact-endpoints","opened"),', src22, fixed=TRUE)
  src22 <- sub('session_14ff8296f22a2/stores_14ff8a344ae','prep22/capture',src22,fixed=TRUE)
  src22 <- sub('session_7f7472884e6c/stores_7f7415554c90','prep22/capture',src22,fixed=TRUE)
  src22 <- sub('session_e25866f27eff/stores_e25860bb7f51','prep22/second-cost',src22,fixed=TRUE)
  src22 <- gsub("prep13/restart","prep22/restart",src22,fixed=TRUE)
  src22 <- gsub("prep17/replay","prep22/replay",src22,fixed=TRUE)
}
if (params22[1] == "pin_owed_surfaces" && length(params22) == 5L && params22[3] == "--unions")
  params22 <- params22[c(1,3,2,4,5)]
if (params22[1] == "pin_direct_2_recovery")
  params22 <- append(params22, "current", after=1L)
src22 <- gsub('"40343f75"', '"5bec69a3"', src22, fixed = TRUE)
src22 <- gsub("prep20/review-1/", "prep22/", src22, fixed = TRUE)
src22 <- gsub("prep20/2/", "prep22/", src22, fixed = TRUE)
eval(base::parse(text = src22), globalenv())
