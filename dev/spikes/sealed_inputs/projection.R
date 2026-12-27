# Disposable projections, no successor schema, hash or package reader.
library(ledgr)
library(DBI)
out <- commandArgs(TRUE)[1]
gut <- "--gut" %in% commandArgs(TRUE)
clock <- function(expr) unname(system.time(force(expr))["elapsed"])
measure <- function(vary,n=50000L) {
  key <- seq_len(n)
  dataset <- data.frame(link=1:2,build=c(strrep("a",64),strrep("b",64)),policy="v1")
  link <- if(vary) 1L+(key%%2L) else rep.int(1L,n)
  text <- if(vary) sprintf("record-%08d",key) else rep.int(NA_character_,n)
  fields <- data.frame(k=key,known=100000L+key,source="fixture",revision=key%%3L)
  work <- clock({
    df <- data.frame(k=key)
    df$provenance <- lapply(key,function(i) list(build=dataset$build[link[i]],policy="v1",note=text[i]))
  })
  build <- clock(p <- ledgr:::ledgr_fact_provenance(df,fields$source,"evidenced"))
  # Same supplied keys in both arms. No R materialization of the old text on typed reads.
  cat("vary",vary,"inputs",work,"product builder",build,"expanded",sum(nchar(p,type="bytes")),"\n")
  arm <- function(typed) {
    path <- tempfile(fileext=".duckdb")
    open <- function() {
      con <- dbConnect(duckdb::duckdb(shared_home=FALSE),path)
      dbExecute(con,"SET threads=4")
      con
    }
    con <- open()
    on.exit(if(dbIsValid(con)) dbDisconnect(con,shutdown=TRUE))
    elapsed <- clock({
      if(typed) {
        dbWriteTable(con,"datasets",dataset[unique(link),])
        ids <- link
        if(gut && vary) ids[1] <- ids[2]
        dbWriteTable(con,"facts",data.frame(fields,link=ids,knowledge="evidenced",note=text))
      } else dbWriteTable(con,"facts",data.frame(fields,provenance_json=p))
      dbExecute(con,"CHECKPOINT")
      dbDisconnect(con,shutdown=TRUE)
    })
    bytes <- file.size(path)
    sql <- if(typed) "SELECT k,known,source,revision,knowledge,note,build,policy
        FROM facts JOIN datasets USING(link) ORDER BY k" else "SELECT * FROM facts ORDER BY k"
    reopen <- clock({con <- open(); rows <- dbGetQuery(con,sql)})
    warm <- clock(for(i in 1:5) invisible(dbGetQuery(con,sql)))/5
    dbDisconnect(con,shutdown=TRUE)
    cat("typed",typed,"bytes",bytes,"write",elapsed,"open+read",reopen,"warm",warm,"\n")
    same <- identical(rows[names(fields)],fields)
    evidence <- if(typed) identical(rows$build,dataset$build[link]) && identical(rows$note,text) &&
      all(rows$policy=="v1" & rows$knowledge=="evidenced") else identical(rows$provenance_json,p)
    data.frame(vary,typed,n=nrow(rows),variants=length(unique(p)),same,evidence)
  }
  rbind(arm(FALSE),arm(TRUE))
}
result <- rbind(measure(FALSE),measure(TRUE))
write.csv(result,file.path(out,"projection.csv"),row.names=FALSE)
