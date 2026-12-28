x <- read.csv(commandArgs(TRUE)[1])
for (d in split(x, list(x$mode,x$warm))) {
  cat(d$mode[1],if (d$warm[1]) "warm" else "cold","\n")
  for (k in c("pub_ms","total_ms","peak","vector_peak","allocated","publish_alloc")) {
    pairs <- split(d,d$pair)
    delta <- sapply(pairs,function(z) diff(z[[k]][order(z$side)]))
    perf <- grep("^(ab|ba)",names(delta))
    aa <- grep("^aa",names(delta))
    prof <- grep("^alloc",names(delta))
    if (k %in% c("allocated","publish_alloc")) {
      cat(k,"B-A",delta[prof],"\n")
    } else {
      m <- subset(d,grepl("^(ab|ba)",pair))
      cat(k,"A",median(m[[k]][m$side=="A"]),"B",median(m[[k]][m$side=="B"]),
          "paired median",median(delta[perf]),"range",range(delta[perf]),"controls",delta[aa],"\n")
    }
  }
}
