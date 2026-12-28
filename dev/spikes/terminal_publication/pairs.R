# Windows diagnostic only, never a certification clock.
dir <- "dev/spikes/terminal_publication"
worker <- file.path(dir,"measure.R")
rows <- list()
for (pair in c("aa1","ab1","ba1","aa2","ab2","ba2","allocAB","allocBA")) {
  for (side in strsplit(toupper(sub("alloc","",sub("[12]","",pair))),"")[[1]]) {
    out <- tempfile(fileext = ".csv")
    cat(pair,side,format(Sys.time()),"\n")
    code <- system2(file.path(R.home("bin"), "Rscript.exe"),
                    c("--vanilla",worker,side,pair,shQuote(out)))
    stopifnot(code == 0)
    rows[[length(rows)+1L]] <- read.csv(out)
    write.csv(do.call(rbind,rows),commandArgs(TRUE)[1],row.names=FALSE)
  }
}
