# Rscript --vanilla dev/spikes/strategy_bytecode/run.R <new-output-directory>
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]),
                              winslash = "/"))
root <- normalizePath(file.path(here, "../../.."), winslash = "/")
source(file.path(here, "build.R"))
shapes <- c("script", "plain", "large", "signal", "transition")
child <- function(file, arm, folder, dir, ...) {
  Sys.setenv(R_LIBS = file.path(dir, arm, "lib"), LEDGR_INTERNAL_DEBUG = "0")
  exe <- file.path(R.home("bin"), "Rscript")
  args <- c("--vanilla", file.path(here, file), arm, folder, dir, ...)
  rc <- system2(exe, shQuote(args))
  if (rc != 0L) stop(file, " failed for ", arm)
}
read_case <- function(box, id, type = "csv") {
  files <- file.path(box, paste0(shapes, "-", id, ".", type))
  if (type == "csv") do.call(rbind, lapply(files, read.csv)) else lapply(files, readRDS)
}
collect <- function(out, boxes, dir) {
  cases <- workers <- list()
  for (arm in names(boxes)) {
    box <- boxes[[arm]]
    for (id in c("sender","recipient")) {
      data <- read_case(box, id, "rds")
      if (!length(cases)) reference <- data
      stopifnot(identical(reference, data))
      cases[[length(cases)+1L]] <- read_case(box, id)
    }
    workers[[arm]] <- read.csv(file.path(box, "workers.csv"))
  }
  write <- function(rows, file) write.csv(do.call(rbind, rows), file.path(out, file), row.names = FALSE)
  stopifnot(identical(workers$ws90[c("identity","work")], workers$fork[c("identity","work")]))
  write(cases,"cases.csv")
  write(workers,"workers.csv")
  for (file in c("work.csv", "clocks.csv", "direct.csv", "profiles.csv")) {
    rows <- list()
    for (pair in c("ws90","base")) for (i in 1:2) for (arm in c(pair,"fork")) {
      x <- read.csv(file.path(dir, paste(pair,i,arm,sep="-"), file))
      if (file == "work.csv") {
        if (arm == pair) ref <- x else stopifnot(identical(ref, x))
      }
      rows[[length(rows)+1L]] <- data.frame(pair, i, arm, x)
    }
    write(rows, file)
  }
}
run <- function(out, gut = FALSE) {
  stopifnot(!file.exists(out), dir.create(out))
  out <- normalizePath(out, winslash = "/")
  dir <- tempfile("bc")
  stopifnot(dir.create(dir))
  old <- setwd(dir)
  on.exit(setwd(old))
  for (arm in if (gut) "fork" else names(pins)) build(arm, root, here, dir, gut)
  if (gut) {
    child("cases.R", "fork", dir, dir, "write")
    return(read_case(dir, "sender"))
  }
  boxes <- list()
  for (arm in c("ws90","fork")) {
    box <- file.path(dir, paste0(arm,"-cases"))
    stopifnot(dir.create(box))
    boxes[[arm]] <- box
    child("cases.R", arm, box, dir, "write")
    child("cases.R", arm, box, dir, "read")
    child("workers.R", arm, box, dir)
  }
  for (file in c("cost.R","profile.R")) {
    for (pair in c("ws90","base")) for (i in 1:2) for (arm in c(pair,"fork")) {
      box <- file.path(dir,paste(pair,i,arm,sep="-"))
      if (file == "cost.R") stopifnot(dir.create(box))
      message(file, " ", pair, " ", i, " ", arm)
      child(file, arm, box, dir)
    }
  }
  collect(out, boxes, dir)
}
if (sys.nframe() == 0L) {
  args <- commandArgs(TRUE)
  stopifnot(length(args) == 1L)
  run(args[1])
}
