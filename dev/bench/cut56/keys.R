# Read only the preserved private supplement and the separate fixed-W1 control.
# Export comparison digests, never keys, paths, stores or market data.
args <- commandArgs(TRUE)
root <- args[1]
reg <- jsonlite::read_json(file.path(root,"registration.json"))
control <- function(arm, name) readRDS(file.path(root,"key-control",arm,paste0(name,".rds")))
exact <- function(a,b) identical(a,b,num.eq = FALSE)
stopifnot(reg$id == "h1-rev3-56-ed259ed0",
          reg$base$input$snapshot_id != reg$candidate$input$snapshot_id,
          identical(reg$base$root,reg$candidate$root),
          exact(control("base","keys"),control("candidate","keys")))
hash <- function(x) digest::digest(x,algo = "sha256")
rows <- list()
for (arm in c("base","candidate")) {
  k <- control(arm,"keys")
  v <- control(arm,"sequential")
  fixed <- vapply(k,hash,"")
  stopifnot(exact(v,control("base","sequential")), exact(fixed,v$reproduction_key_hash),
    identical(v$candidate_id,c("strategy_e667f2a8c254","strategy_332b12b41ab1")),
    identical(v$execution_seed,c("873540420","110837657")), all(v$status == "DONE"))
  v$reproduction_key_hash <- vapply(k,function(x) {
    stopifnot(identical(x$snapshot$snapshot_id,reg$base$input$snapshot_id),
              identical(x$snapshot$snapshot_hash,reg[[arm]]$root))
    x$snapshot$snapshot_id <- reg[[arm]]$input$snapshot_id
    hash(x)
  },"")
  for (mode in c("sequential","staged","current")) {
    actual <- readRDS(file.path(root,"supplement",paste0(arm,"-sweep"),paste0(mode,".rds")))
    stopifnot(exact(v,actual))
    rows[[length(rows)+1L]] <- data.frame(arm, mode, setting = 1:2, fixed,
      original = actual$reproduction_key_hash, reconstructed = v$reproduction_key_hash)
  }
}
counts <- function(arm) read.csv(file.path(root,"supplement",paste0(arm,"-read"),"windows.csv"),
                                  header = FALSE)[,c(1,4)]
stopifnot(identical(counts("base"),counts("candidate")))
write.csv(do.call(rbind,rows),args[2],row.names = FALSE)
