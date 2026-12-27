# Hand-declared successor inputs. No processor or successor normalization.
args <- commandArgs(TRUE)
at <- as.POSIXct("2024-01-02 16:00:00",tz="UTC")
d <- data.frame(set_id="full",source="data",effective_from=at,knowledge_time=at,
  set_source_text="bulletin",set_source_metadata_id="x")
members <- d
members$members <- list(c("AAA","BBB"))
members$source_text <- list(c("a","b"))
members$source_metadata_id <- list(c("x","y"))
rows <- data.frame(d,instrument_id=c("AAA","BBB"),source_text=c("a","b"),source_metadata_id=c("x","y"))
absent <- rows[,setdiff(names(rows),c("set_source_text","set_source_metadata_id"))]
empty <- d
empty$members <- list(character())
empty$source_text <- empty$source_metadata_id <- list(character())
orig <- list(rows=rows,members=members,owners=data.frame(source_metadata_id=c("x","y"),
  canonical_build_id=c("build1","build2")),absent=absent,empty=empty)
stopifnot(length(args)==1L,!file.exists(args[1]))
saveRDS(orig,args[1])
# Base ignores these new columns. Retain the risk separately from old nested notes.
library(ledgr)
as_old <- function(x) ledgr_facts_membership_snapshots(x,"U")
a <- as_old(rows)
b <- as_old(members)
stopifnot(identical(a,b),identical(as_old(absent),a),
          !grepl("bulletin",a$headers$provenance_json),nrow(as_old(empty)$rows)==0L)
message("Saved exact matched declarations. Old constructors silently ignore native notes.")
