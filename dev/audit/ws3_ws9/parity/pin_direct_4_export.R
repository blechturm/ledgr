# Usage: Rscript --vanilla pin_direct_4_export.R <integrated-or-prior-folder> <fresh-output>  (checkout root)
a <- commandArgs(TRUE)
stopifnot(length(a)==2L,!dir.exists(a[2]),all(startsWith(a,"E:/ledgr-tmp/pin-port-all/prep23/4/")))
dir.create(a[2])
for(e in parse("dev/bench/v0_2_3_output_freeze/lib.R"))
  if(is.call(e)&&identical(e[[1]],as.name("<-"))&&is.symbol(e[[2]])&&
     as.character(e[[2]]) %in% c("a0_fmt_col","a0_fmt_atomic","a0_flat","a0_str")) eval(e)
inventory <- list()
for(file in list.files(a[1],pattern="^candidate-[0-9]+[.]rds$",full.names=TRUE,recursive=TRUE)) {
  x <- readRDS(file)
  base <- dirname(file)
  path <- basename(base); workload <- basename(dirname(base))
  worker <- read.csv(file.path(base,"workers.csv"))
  candidates <- read.csv(file.path(base,"diagnostics.csv"),colClasses="character")
  stopifnot(nrow(worker)==2L,x$pid %in% worker$pid,!x$pid %in% worker$parent,
    candidates$candidate_id[match(x$candidate_row,candidates$candidate_row)]==x$candidate_id)
  dest <- file.path(a[2],workload,path,as.character(x$candidate_row))
  dir.create(dest,recursive=TRUE)
  dump <- function(name,d,k) {
    if(is.null(d) || !nrow(d)) return()
    stopifnot(!anyDuplicated(d[k]))
    v <- as.data.frame(lapply(d,a0_fmt_col),stringsAsFactors=FALSE)
    stopifnot(!any(grepl("[a-zA-Z]:[/\\\\]+[Uu]sers[/\\\\]+",unlist(v))))
    write.csv(v,file.path(dest,paste0(name,".csv")),row.names=FALSE,na="<missing>")
    inventory[[length(inventory)+1L]] <<- data.frame(workload,path,candidate_row=x$candidate_row,
      pid=x$pid,kind=name,rows=nrow(d),field=names(d),type=vapply(d,function(z)paste(class(z),collapse="/"),""))
  }
  ev <- as.data.frame(x$events)
  explicit <- do.call(rbind,lapply(x$blocks,as.data.frame))
  stopifnot(all(x$fills$event_seq %in% ev$event_seq),all(x$fills$action %in% c("OPEN","CLOSE")),
    setequal(seq_len(nrow(x$equity)),x$balances$pulse),setequal(seq_len(nrow(x$equity)),x$decisions$pulse))
  dump("ledger",ev,"event_seq")
  dump("fills",x$fills,c("event_seq","action"))
  dump("equity",x$equity[c("ts_utc","cash","positions_value")],"ts_utc")
  dump("balances",x$balances,c("pulse","instrument_id"))
  dump("lots",x$lots,c("pulse","instrument_id","fifo"))
  dump("decisions",x$decisions,c("pulse","instrument_id"))
  dump("diagnostics",explicit,"diagnostic_seq")
}
z <- do.call(rbind,inventory)
stopifnot(all(vapply(split(z$pid,paste(z$workload,z$path)),function(p)length(unique(p)),1L)==2L))
write.csv(z,file.path(a[2],"inventory.csv"),row.names=FALSE)
