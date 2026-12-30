# Usage: Rscript --vanilla pin_parity_34b_retained.R <typed|payload> <fresh prep34/second directory>
# Recover canonical strings from retained RDS exports only; no package execution.
a <- commandArgs(TRUE);mode <- a[1];out <- a[2]
base <- "E:/ledgr-tmp/pin-port-all"
stopifnot(mode %in% c("typed","payload"),startsWith(out,paste0(base,"/prep34/second/")),!dir.exists(out))
dir.create(out,recursive=TRUE)
d <- read.csv(file.path(base,"prep34/columns/verified/unresolved.csv"),colClasses="character")
d <- d[d$kind %in% if(mode=="typed") c("K79","K82") else "K83",]
rows <- list()
for(i in seq_len(nrow(d))) {
 c <- d[i,];parts <- strsplit(c$case,"/",fixed=TRUE)[[1]]
 f <- sub("[.]json$",".rds",c$source)
 capture <- readRDS(file.path(base,f))
 for(arm in c("pin","integrated")) {
  tab <- capture[[if(arm=="pin") "oracle" else "now"]][[parts[2]]][[c$table]]
  key <- if(c$table=="sweep") "candidate_row" else "attribute"
  stopifnot(is.data.frame(tab),!anyDuplicated(tab[[key]]))
  for(j in seq_len(nrow(tab))) {
   x <- tab[[c$column]][j]
   if(is.list(x)) stop("Expected canonical retained text")
   stopifnot(is.character(x),!any(grepl("[a-zA-Z]:[/\\\\]+[Uu]sers[/\\\\]+",x)))
   rows[[length(rows)+1L]] <- data.frame(id=c$id,kind=c$kind,case=c$case,arm,key=tab[[key]][j],
    value=x,sha256=digest::digest(x,algo="sha256"),source=f)
  }
 }
}
write.csv(do.call(rbind,rows),file.path(out,"retained.csv"),row.names=FALSE,na="<missing>")
stopifnot(!"ledgr" %in% loadedNamespaces())
cat(mode,nrow(d),"columns,",length(rows),"retained cells\n")
