# Usage: Rscript --vanilla dev/audit/ws3_ws9/parity/pin_parity_31_readers.R <pin|integrated> <library> <fresh prep31/4 directory>
a <- commandArgs(TRUE)
arm <- a[1]; out <- a[3]; root <- "E:/ledgr-tmp/pin-port-all"
pin <- arm=="pin"
lib <- normalizePath(a[2],winslash="/")
stopifnot(arm %in% c("pin","integrated"),!dir.exists(out),
  startsWith(readLines(file.path(lib,if(pin) "LEDGR_INSTALLED_FROM_COMMIT" else "SOURCE_COMMIT.txt"))[1],
             if(pin) "7f65733f" else "5bec69a3e"))
.libPaths(c(lib,.libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(normalizePath(getNamespaceInfo("ledgr","path"),winslash="/")==paste0(lib,"/ledgr"))
write <- function(d,name) {
  stopifnot(!any(grepl("[a-zA-Z]:[/\\\\]+[Uu]sers[/\\\\]+",unlist(d))))
  write.csv(d,file.path(out,paste0(name,".csv")),row.names=FALSE,na="<missing>")
}

stopifnot(startsWith(out,paste0(root,"/prep31/4/")))
dir.create(out,recursive=TRUE)
getrows <- function(name) read.csv(file.path(root,"prep22/stored",paste0(name,".csv")),
                                   colClasses="character",na.strings="<missing>")
d <- getrows("keyed_values")
d <- d[d$field=="equity" & (d$kind=="K3_input" | (d$kind=="K13" & !startsWith(d$workload,"s5_restart"))),]
dg <- getrows("recorded_digests")
src <- getrows("current_sources")
stopifnot(nrow(d)==5027,!anyDuplicated(d[c("workload","key")]))
# Run the three projection expressions of each installed reader on ordered
# equity. Do not construct fake handles or invoke private functions.
code <- as.list(body(asNamespace("ledgr")$ledgr_compute_equity_curve_impl))
proj <- Filter(function(e) is.call(e) && identical(e[[1]],as.name("<-")) &&
               is.call(e[[2]]) && identical(e[[2]][[2]],as.name("equity")),code)
stopifnot(length(proj)==3L)
write(data.frame(expression=vapply(proj,deparse1,"")),"reader")
project <- function(values) {
  equity <- data.frame(equity=values)
  for(e in proj) eval(e)
  equity
}
fmt <- function(x) ifelse(is.na(x),NA_character_,sprintf("%.17g",x))
d$run <- sub(";.*","",d$key)
d <- d[order(d$workload,d$run,d$key),]
stopifnot(all(grepl("^[A-Za-z0-9_.-]+$",d$workload)))
res <- list()
for(w in unique(d$workload)) {
  z <- d[d$workload==w,]
  if(pin) {
    raw <- readRDS(file.path("../pin-outcomes-7f65733f/gate",paste0(w,".rds")))$run$equity_curve
    expected <- dg$sha256[dg$workload==w & dg$kind==z$kind[1]]
    stopifnot(identical(digest::digest(raw,algo="sha256"),expected))
    keys <- paste(raw$run_id,raw$ts_utc,sep=";")
    stopifnot(!anyDuplicated(keys),setequal(z$key,keys),all(z$recorded==raw$equity[match(z$key,keys)]))
  } else if (any(!is.na(z$current))) {
    path <- sub("[ ;].*$","",src$source[match(w,src$workload)])
    stopifnot(grepl("^prep22/(capture|fact-endpoints|opened|restart)/[A-Za-z0-9_.-]+[.]rds$",path))
    raw <- readRDS(file.path(root,path))
    if(!startsWith(w,"s5_restart")) raw <- raw$now
    eq <- raw$run$equity_curve
    ts <- if(inherits(eq$ts_utc,"POSIXt")) format(eq$ts_utc,"%Y-%m-%dT%H:%M:%SZ",tz="UTC") else sub("[.]000000Z$","Z",eq$ts_utc)
    keys <- paste(eq$run_id,ts,sep=";")
    stopifnot(!anyDuplicated(keys),setequal(z$key,keys))
    eq <- eq[match(z$key,keys),]
    stopifnot(all(as.numeric(eq$equity)==as.numeric(z$current)))
  }
  for(id in unique(z$run)) {
    idx <- z$run==id
    g <- z[idx,]
    common <- project(g$recorded)
    available <- all(!is.na(g$current))
    stopifnot(available || all(is.na(g$current)))
    if(!pin && available) own <- project(g$current)
    for (field in c("running_max","drawdown")) {
      x <- g[c("workload","path","key","kind","recorded","current","state")]
      x$field <- field
      x$on_recorded <- fmt(common[[field]])
      if(!pin) {
        x$on_current <- x$returned <- NA_character_
        if(available) {
          x$on_current <- fmt(own[[field]])
          x$returned <- fmt(as.numeric(eq[[field]][idx]))
          if(!all(x$on_current==x$returned)) {write(x,"stop");stop("Possible behavioural difference")}
        }
      }
      res[[length(res)+1L]] <- x
    }
  }
}
write(do.call(rbind,res),"projection")
cat(arm,length(unique(d$workload)),nrow(d),"equity rows\n")
