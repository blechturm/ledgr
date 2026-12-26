# Rebind the storage layer deliberately so tests can challenge an
# independent authority (execution hash, source, schedule or context).
stored_record <- function(con, id, role = "config", value) {
  table <- if (role %in% c("config", "context")) "runs" else "run_provenance"
  key <- paste0(role, "_binding")
  if (missing(value)) {
    hash <- DBI::dbGetQuery(con, paste("SELECT", key, "FROM", table, "WHERE run_id = ?"),
                            params = list(id))[[1L]]
    return(ledgr:::ledgr_run_record_read(con, id, role, hash))
  }
  record <- ledgr:::ledgr_run_record(value)
  hash <- ledgr:::ledgr_run_record_hash(record, role)
  DBI::dbWithTransaction(con, {
    for (name in c("parameter_nodes", "parameter_owners")) {
      DBI::dbExecute(con, paste("DELETE FROM", name,
        "WHERE owner_kind = 'run_record' AND parent_id = ? AND role = ?"), params = list(id, role))
    }
    ledgr:::ledgr_parameter_write(con, "run_record", id, 1L, role, hash, list(record))
    DBI::dbExecute(con, paste("UPDATE", table, "SET", key, "= ? WHERE run_id = ?"), params = list(hash, id))
  })
}
