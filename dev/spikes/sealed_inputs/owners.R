# Two ownership edges where using the first row could silently discard evidence.
library(ledgr)
out <- commandArgs(TRUE)[1]
edges <- function() {
  con <- ledgr_db_init(":memory:")
  on.exit(DBI::dbDisconnect(con,shutdown=TRUE))
  id <- ledgr_snapshot_create(con,"probe",meta=list(study=list(tags=c("a","b"),version=1L)))
  info <- ledgr_snapshot_info(con,id)
  record <- ledgr:::ledgr_json_read_nested(info$meta_json[[1]])
  at <- as.POSIXct("2024-01-02",tz="UTC")
  d <- data.frame(instrument_id=c("AAA","BBB"),effective_from=at,knowledge_time=at,
    source="data",provenance=I(list(list(text="a"),list(text="b"))))
  family <- function(x) ledgr_facts_membership_snapshots(x,"univ")
  ab <- family(d)
  ba <- family(d[2:1,])
  equal <- d
  equal$provenance[2] <- equal$provenance[1]
  history <- ledgr_facts_history(ab,"membership","univ")
  resolved <- ledgr_facts_resolve(ab,"membership","univ",at=at-1)
  data.frame(envelope=info$status,nested_tags=length(record$study$tags),
    member_sources=length(unique(ab$rows$provenance_json)),
    header_changed=!identical(ab$headers$provenance_json,ba$headers$provenance_json),
    hash_changed=ab$fact_hash!=ba$fact_hash,
    uniform_changed=family(equal)$fact_hash!=family(equal[2:1,])$fact_hash,
    history=nrow(history$evidence),before=nrow(resolved$evidence))
}
write.csv(edges(),file.path(out,"owners.csv"),row.names=FALSE)
