# Rscript --vanilla check.R <base-output> <posting-output> <worker.csv> <edges-dir> <ties-dir> [clock|source|credits|tie|extra|envelope]
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 5:6)
fault <- if(length(a)==6L) a[6] else "none"
stopifnot(fault %in% c("none","clock","source","credits","tie","extra","envelope"))
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
expected <- file.path(here,"evidence")
read <- function(path) read.csv(path,colClasses="character",na.strings=character(),check.names=FALSE,fileEncoding="UTF-8")
compare <- function(x,y) {
  if(!identical(names(x),names(y)) || nrow(x)!=nrow(y)) stop("shape mismatch: ",file)
  unequal <- which((is.na(x)!=is.na(y))|x!=y,arr.ind=TRUE)
  if(!identical(x,y)) {
    print(unequal)
    stop("mismatch: ",paste(names(x)[unique(unequal[,2])],collapse=","))
  }
}
for(n in c("bounds","cutoffs","records","sets","threads","versions","postings","workers","ties","extras","envelope")) {
  file <- paste0(n,".csv")
  dir <- switch(n,postings=a[2],extras=,envelope=a[4],ties=a[5],a[1])
  x <- read(if(n=="workers") a[3] else file.path(dir,file))
  y <- read(file.path(expected,file))
  if(n=="workers") {
    stopifnot(nrow(x)==4L,all(as.integer(x$pid)>0),all(tapply(x$pid,x$parent_threads,function(v) length(unique(v)))==2))
    x$pid <- y$pid <- NULL
  }
  if(n=="records"&&fault=="clock")x$clock <- NA_character_
  if(n=="sets"&&fault=="source")x$header[1] <- sub('"source":"data"','"source":null',x$header[1],fixed=TRUE)
  if(n=="postings"&&fault=="credits")x[1,c("delta1","delta2")] <- x[1,c("delta2","delta1")]
  if(n=="ties"&&fault=="tie")x$facts[x$case=="tie2"] <- x$facts[x$case=="tie1"]
  if(n=="extras"&&fault=="extra")x$invalid[x$n=="raw"] <- "NULL"
  if(n=="envelope"&&fault=="envelope")x$bounded[x$n=="date"] <- x$old[x$n=="date"]
  compare(x,y)
  if(n=="ties") {
    pair <- x[x$case %in% c("tie1","tie2"),]
    stopifnot(nrow(pair)==2L,length(unique(pair$facts))==2L,
      length(unique(pair$cash))==1L,length(unique(pair$positions))==1L)
  }
  if(n=="threads")stopifnot(all(x$caller=="2"&x$sibling=="2"))
  if(n=="cutoffs")stopifnot(sum(as.integer(x$future))==12L,all(x$member[x$id=="AAA"]=="TRUE"),
    all(x$member[x$id=="CCC"&x$full=="TRUE"&x$interval=="FALSE"]=="FALSE"))
  if(n=="records")stopifnot(x$clock=="1704187800",x$venue=="1704182400",x$early=="1720026000",
    x$reason=="ohlc_invalid",x$linked%in%strsplit(x$ids,";",fixed=TRUE)[[1]])
  if(n=="postings") {
    reverse <- x$case=="reverse"; disp <- x$case=="dispositions"
    stopifnot(all(x$first==ifelse(reverse,"BBB","AAA")),
      all(x$second==ifelse(reverse|x$case=="same","AAA","BBB")),
      all(as.numeric(x$cash)==ifelse(disp,21,ifelse(reverse,(1+.12)+.01,(1+.01)+.12))),
      all(as.numeric(x$positions)==ifelse(disp|reverse,0,20)),
      all(as.numeric(x$posting)==1578067200+86400*(x$case=="late")))
  }
}
v <- readRDS(file.path(a[1],"v1.rds"))
stopifnot(all(vapply(v,function(x)identical(x$schema_version,1L),TRUE)),
          length(list.files(a[1],pattern="[.]duckdb$"))==5L,
          length(list.files(a[2],pattern="[.]rds$"))==9L,fault=="none")
message("Base answers, defects, refusals and controls reproduced")
