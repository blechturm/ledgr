# Isolated installed count query on a private read-only connection.
# Hold query and values constant. No verified opens, settings changed only
# at creation of these disposable probe connections.
library(ledgr)
library(DBI)
ns <- asNamespace("ledgr")
a <- commandArgs(TRUE)
input <- read.csv(a[1])
x <- input[input$schema == 134L & input$fixture == "tiny_bars", ]
stopifnot(ns$ledgr_experiment_store_schema_version == 134L, nrow(x)==1L)
invisible(gc.time(TRUE))
sample_counts <- function(round, threads) {
  con <- dbConnect(duckdb::duckdb(shared_home=FALSE),x$path, read_only=TRUE,
                   config=list(threads=as.character(threads)))
  on.exit(dbDisconnect(con,shutdown=TRUE))
  src <- ns$ledgr_r5_store(con,NULL)
  keys <- ns$ledgr_r5_catalogue(con,src)
  ref <- ns$ledgr_r5_counts(con,src,x$id,keys)
  actual <- dbGetQuery(con, "SELECT current_setting('threads') n")$n
  stopifnot(actual == threads)
  local <- new.env(parent=ns)
  fn <- ns$ledgr_r5_counts
  environment(fn) <- local
  local$ledgr_r5_query <- function(con, sql, params) {
    force(sql)
    force(params)
    t <- Sys.time()
    value <- ns$ledgr_r5_query(con,sql,params)
    local$query <- as.numeric(difftime(Sys.time(),t,units="secs"))*1000
    value
  }
  do.call(rbind, lapply(1:24, function(i) {
    idle <- if ((i+round) %% 4L %in% c(0L,1L)) 0.05 else 0
    if (idle) Sys.sleep(idle)
    g <- gc.time()
    t <- Sys.time()
    result <- fn(con,src,x$id,keys)
    ms <- as.numeric(difftime(Sys.time(),t,units="secs"))*1000
    gc_ms <- (gc.time()[3] - g[3])*1000
    stopifnot(identical(result,ref))
    data.frame(round, threads, i, idle, ms, query = local$query, gc_ms)
  }))
}
z <- do.call(rbind,lapply(1:2, function(i)
  do.call(rbind,lapply(if (i==1) c(16,1) else c(1,16), function(t) sample_counts(i,t)))))
write.csv(z,file.path(a[2],"jitter.csv"),row.names=FALSE)
print(aggregate(cbind(ms,query,gc_ms)~threads+idle+round,z,median))
print(aggregate(query~threads+idle,z,function(x)quantile(x,c(0,.1,.5,.9,1))))
