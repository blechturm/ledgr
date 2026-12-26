library(ledgr)
folder <- commandArgs(TRUE)[1]
v1 <- readRDS(file.path(folder,"v1.rds"))
fails <- function(expr,cls="ledgr_invalid_facts") {
 got <- tryCatch(force(expr),error=identity)
 if (!inherits(got,cls)) stop("Expected ",cls,", got ",paste(class(got),collapse="/"))
}
fails(ledgr_facts(v1$family))
fails(ledgr_facts_history(v1$family,"membership","u"))
fails(ledgr_facts_validate(v1$bundle,NULL))
fails(ledgr_facts_validate(v1$resolved,NULL))
old <- tempfile(fileext=".duckdb")
stopifnot(file.copy(file.path(folder,"bad.duckdb"),old))
hash <- tools::md5sum(old)
fails(ledgr_snapshot_open(old,verify=TRUE),"ledgr_store_rebuild_required")
stopifnot(identical(hash,tools::md5sum(old)))
message("Genuine schema 134 and v1 refused, old bytes unchanged")
x=readRDS(commandArgs(TRUE)[2])
make=function(d,src=x$owners) ledgr_facts_membership_snapshots(d,"U",source_metadata=src)
a=make(x$rows)
stopifnot(identical(make(x$members),a),identical(make(x$rows[2:1,]),a),
 identical(a$headers$source_text,"bulletin"),identical(a$rows$source_text,c("a","b")),
 is.na(make(x$absent)$headers$source_text), nrow(make(x$empty,x$owners[1,])$rows)==0L)
message("Frozen client declarations agree")