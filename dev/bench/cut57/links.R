# Actual W1 byte widths. Only synthetic strings. Compare the same declarations.
library(ledgr)
library(DBI)
out <- commandArgs(TRUE)[1]
stopifnot(dir.create(out))
clock <- function(expr) unname(system.time(force(expr))["elapsed"])
probe <- function(case) {
  n <- 50000L
  k <- seq_len(n)
  link <- if(case=="distinct") k else rep(1:if(case=="long")2L else 1L,length.out=n)
  dataset <- data.frame(id=sprintf("build-%043d",unique(link)),policy=strrep("p",36))
  note <- if(case=="long") paste0(strrep("t",1024),k) else rep(NA_character_,n)
  fields <- data.frame(k,source=strrep("s",36),revision=k%%3L,known=100000L+k)
  build <- dataset$id[link]
  arm <- function(typed) {
    construct <- clock({
      if(typed) rows <- data.frame(fields,link=build,knowledge="evidenced",note)
      else {
        df <- fields
        df$provenance <- lapply(k,function(i)list(canonical_build_id=build[i],
          adapter_policy_version=dataset$policy[1],note=note[i]))
        rows <- data.frame(fields,p=ledgr:::ledgr_fact_provenance(df,df$source,"evidenced"))
      }
    })
    path <- tempfile(fileext=".duckdb")
    con <- dbConnect(duckdb::duckdb(shared_home=FALSE),path,config=list(threads="4"))
    on.exit(if(dbIsValid(con))dbDisconnect(con,shutdown=TRUE))
    create <- clock({
      if(typed)dbWriteTable(con,"owners",dataset)
      dbWriteTable(con,"facts",rows)
      dbExecute(con,"CHECKPOINT")
    })
    # Physical hashing-cost proxy only. Actual seal measured separately on old inputs.
    hash <- clock({
      for(t in if(typed)c("facts","owners")else "facts") {
        key <- if(t=="owners")"id" else "k"
        q <- sprintf("SELECT sha256(create_sort_key(list(x ORDER BY %s),'ASC NULLS LAST')) h
          FROM (SELECT *, (row_number() OVER (ORDER BY %s)-1)//10000 b FROM %s) x GROUP BY b ORDER BY b",key,key,t)
        stopifnot(all(nchar(dbGetQuery(con,q)$h)==64))
      }
    })
    read <- clock({
      z <- dbGetQuery(con,if(typed) "SELECT k,id,policy,note FROM facts JOIN owners ON link=id WHERE k<=100 ORDER BY k"
        else "SELECT k,p FROM facts WHERE k<=100 ORDER BY k")
      if(!typed) {
        payload <- lapply(z$p,function(p) ledgr:::ledgr_json_read_nested(p)$payload)
        z$id <- vapply(payload,function(v)v$canonical_build_id,"")
        z$policy <- vapply(payload,function(v)v$adapter_policy_version,"")
        z$note <- vapply(payload,function(v)if(is.null(v$note))NA_character_ else v$note,"")
      }
    })
    stopifnot(identical(z$k,1:100),identical(z$id,build[1:100]),all(z$policy==dataset$policy[1]),
      identical(z$note,note[1:100]))
    join <- clock(if(typed)stopifnot(dbGetQuery(con,"SELECT count(*) n FROM facts JOIN owners ON link=id")$n==n))
    dbDisconnect(con,shutdown=TRUE)
    data.frame(case,typed,n,owners=nrow(dataset),bytes=file.size(path),construct,create,hash,read,join=if(typed)join else NA_real_)
  }
  # Compare against a real rule-5 seal with the same widths and note lengths.
  i <- seq_len(1000L)
  d <- data.frame(instrument_id=sprintf("T%04d",i),source=fields$source[i],status="active",
    effective_from=as.POSIXct("2024-01-02",tz="UTC"),knowledge_time=as.POSIXct("2024-01-01",tz="UTC"))
  d$provenance <- lapply(i,function(j) list(canonical_build_id=build[j],
    adapter_policy_version=dataset$policy[1],note=note[j]))
  f <- ledgr_facts_trading_status(d)
  bars <- data.frame(instrument_id=d$instrument_id,ts_utc=d$effective_from,open=10,high=10,low=10,close=10,volume=100)
  path <- tempfile(fileext=".duckdb")
  seal <- clock(s <- ledgr_snapshot_from_df(bars,db_path=path,snapshot_id="width",facts=ledgr_facts(f)))
  ledgr_snapshot_close(s)
  data.frame(rbind(arm(FALSE),arm(TRUE)),base1000seal=c(seal,NA_real_))
}
results <- do.call(rbind,lapply(c("shared","distinct","long"),probe))
write.csv(results,file.path(out,"links.csv"),row.names=FALSE)
