# Usage: Rscript --vanilla pin_parity_34b_numeric.R <K19|K26|K20|K28|K32|K34|K38|K40|K46> <fresh directory below prep34/second>
# Recorded inputs only. No ledgr namespace, execution engine or tolerance.
a <- commandArgs(TRUE);kind <- a[1];out <- a[2]
base <- "E:/ledgr-tmp/pin-port-all"
stopifnot(kind %in% c("K19","K26","K20","K28","K32","K34","K38","K40","K46"),
 startsWith(out,paste0(base,"/prep34/second/")),!dir.exists(out))
dir.create(out,recursive=TRUE)
read <- function(file) read.csv(file.path(base,file),colClasses="character",na.strings=character())
columns <- read("prep34/columns/verified/unresolved.csv")
columns <- columns[columns$kind==kind,]
stopifnot(nrow(columns)>0)
n <- function(x) if(is.null(x)) NA_real_ else as.numeric(x)
norm <- function(x) sub("[.]000000Z$","Z",x)
fmt <- function(x) if(is.na(x)) "<missing>" else sprintf("%.17g",x)
same <- function(x,y) (is.na(x) && is.na(y)) || (!is.na(x) && !is.na(y) && x==y)
cells <- summary <- guards <- list()
price <- function(e,bars,w,pin,decision=FALSE) {
 id <- e$instrument_id
 ts <- if(decision) e$decision_ts_utc else e$ts_utc
 if(is.null(ts)) ts <- e$ts_utc
 input <- Filter(function(b) identical(b$instrument_id,id) && !is.null(b[[if(decision) "close" else "open"]]) &&
   if(decision) norm(b$ts_utc)<=norm(ts) else substr(b$ts_utc,1,10)==substr(ts,1,10),bars)
 if(!length(input)) return(list(value=NA_real_,rule="no source bar",source="",raw=NA_real_))
 input <- input[order(vapply(input,function(b) norm(b$ts_utc),""))]
 b <- tail(input,1)[[1]]
 raw <- n(b[[if(decision) "close" else "open"]])
 x <- if(pin) round(raw,8L) else raw
 spread <- if(w %in% c("s2_cost_chain","s2_cost_spread","s2_sizing_batch","s2_sizing_combo","s5_workers_sizing","dense_risk_features")) 10 else if(w=="dense_cost") 5 else 0
 if(!decision) {
  x <- x * if(identical(e$side,"BUY")) 1+spread/20000 else 1-spread/20000
  if(pin) x <- round(x,8L)
 }
 list(value=x,rule=if(decision) "last nonmissing close; pin import rounded" else "session open; import, spread, booking",
      source=b$ts_utc,raw=raw)
}
compute <- function(row,bars,w,pin) {
 if(kind=="K46") {
  if(row$event_type=="DISPOSITION")
   return(price(list(instrument_id=row$instrument_id,ts_utc=row$mark_source_ts_utc),bars,w,pin,TRUE))
  if(row$event_type=="FILL") return(price(row,bars,w,pin))
  return(list(value=NA_real_,rule="opening basis price rule not found",source="",raw=NA_real_))
 }
 if(kind %in% c("K32","K34","K38","K40")) {
  missing <- function(reason) list(value=NA_real_,rule=reason,source="",raw=NA_real_)
  mark <- price(row,bars,w,pin,TRUE)
  E <- n(row$own_equity)
  if(!is.finite(E) || !is.finite(mark$value)) return(missing("own equity or price unavailable"))
  P <- mark$value
  day <- as.integer(as.Date(substr(row$ts_utc,1,10))-as.Date(if(startsWith(w,"s3_")) "2020-01-01" else "2021-01-04"))+1L
  held <- n(row$position_before)
  id <- row$instrument_id
  result <- function(x,rule) list(value=x,rule=rule,source=mark$source,raw=mark$raw)
  # K32's risk and execution target is the risk transform of the recorded raw input.
  if(kind %in% c("K32","K38") && row$stage %in% c("risk","execution")) {
   raw <- n(row$target_before_risk)
   cap <- if(w=="s2_risk_chain" || w=="s3_stale_reduction") .3 else
    if(w %in% c("s2_sizing_batch","s2_sizing_combo","s2_sizing_risk")) .25 else
    if(w=="dense_risk_features") if(grepl("tight$",row$run_id)) .3 else .6 else Inf
   return(result(min(max(raw,0),cap*E/P),"risk target = min(max(recorded raw quantity,0),cap*own equity/own mark)"))
  }
  if(w=="dense_risk_features") return(missing("raw target depends on authored seed and feature branch; rule not rebuilt"))
  fraction <- .9
  weights <- c(A=.3,B=.3,C=.2)
  active <- FALSE
  add <- 0
  if(startsWith(w,"s2_sizing_")) {
   active <- switch(w,s2_sizing_batch=day %in% seq(2,30,4),
     s2_sizing_adjust=day==3,s2_sizing_notice=day %in% 1:2,
     s2_sizing_reasons=day %in% c(1,3),day %in% seq(3,30,3))
   if(w=="s2_sizing_notice") weights <- if(day==1) c(A=.3,B=0,C=0) else c(A=0,B=.3,C=0)
   if(w=="s2_sizing_reasons") weights <- if(day==1) c(A=.3,B=.3,C=0) else c(A=.001,B=0,C=.0001)
   if(w=="s2_sizing_adjust" && day==6 && id=="A") return(result(0,"authored exit A on pulse 6"))
   if(w=="s2_sizing_adjust" && day==9) add <- if(id=="B") 300 else if(id=="C") 150 else 0
  } else if(w=="s3_sizing_unpriced") {
   active <- day>=3;weights <- c(A=.3,B=.3,C=.3);fraction <- 1
   if(row$reason_code=="sizing_unavailable") return(missing("unpriced sizing input unavailable"))
  } else if(w=="s2_risk_chain") {
   actions <- list("2"=c(A=3,B=-2),"5"=c(B=60,C=-5),"9"=c(A=0,C=6),"13"=c(A=-1,B=0))
   plan <- actions[[as.character(day)]]
   raw <- if(!is.null(plan) && id %in% names(plan)) plan[[id]] else held
   return(result(raw,"authored schedule or recorded holding"))
  } else if(w=="s3_stale_reduction") {
   raw <- if(day==2 && id %in% c("A","B")) 10 else if(day==8 && id=="B") 200 else held
   return(result(raw,"authored reduce schedule or recorded holding"))
  } else return(missing("authored target recipe not rebuilt"))
  raw <- held
  if(active) {
   raw <- weights[[id]]*fraction*E/P
   if(row$stage!="sizing") raw <- floor(raw)
  }
  if(add!=0) raw <- if(row$stage=="sizing") held+add/P else held+floor(add/P)
  return(result(raw,if(row$stage=="sizing") "requested helper quantity from own equity and mark" else "authored helper floor or recorded holding"))
 }
 if(kind %in% c("K19","K26")) {
  if(row$event_type=="FILL") {
   p <- price(row,bars,w,pin)
   if(is.na(p$value)) return(p)
   p$value <- if(row$side=="BUY") -(n(row$qty)*p$value+n(row$fee)) else n(row$qty)*p$value-n(row$fee)
   p$rule <- paste(p$rule,"; qty and fee as recorded")
   return(p)
  }
  if(row$event_type=="DISPOSITION") {
   p <- price(list(instrument_id=row$instrument_id,ts_utc=row$mark_source_ts_utc),bars,w,pin,TRUE)
   p$value <- n(row$qty)*p$value-n(row$fee)
   p$rule <- paste(p$rule,"; disposition qty * price - recorded fee")
   return(p)
  }
  if(!is.null(row$entitled_quantity) && !is.null(row$gross_cash_per_parent_unit))
   return(list(value=n(row$entitled_quantity)*n(row$gross_cash_per_parent_unit),
               rule="recorded entitled quantity * recorded gross amount",source=row$source_fact_id,raw=n(row$gross_cash_per_parent_unit)))
  return(list(value=NA_real_,rule="cashflow rule not found",source="",raw=NA_real_))
 }
 if(kind %in% c("K20","K28")) {
  if(identical(row$stage,"execution") && !is.null(row$linked_event))
   return(price(row$linked_event,bars,w,pin))
  if(row$stage %in% c("decision","valuation","sizing","risk") ||
     row$mark_source %in% c("current_close","stale_close","frozen_close"))
   return(price(row,bars,w,pin,TRUE))
  return(list(value=NA_real_,rule="diagnostic stage price rule not found",source="",raw=NA_real_))
 }
 stop("This invocation has no implemented rule for ",kind)
}
for(i in seq_len(nrow(columns))) {
 c <- columns[i,];w <- sub("/.*","",c$case);parts <- strsplit(c$case,"/",fixed=TRUE)[[1]]
 path <- parts[2];rid <- if(length(parts)>2) paste(parts[-c(1,2)],collapse="/") else NULL
 d <- jsonlite::fromJSON(file.path(base,c$source),simplifyVector=FALSE)
 table <- sub(",.*","",c$table)
 left <- d$oracle[[path]][[table]];right <- d$now[[path]][[table]]
 if(!is.null(rid)) {
  left <- Filter(function(x) identical(x$run_id,rid),left)
  right <- Filter(function(x) identical(x$run_id,rid),right)
 }
 stopifnot(length(left)>0,length(right)>0)
 if(kind %in% c("K20","K28","K32","K34","K38","K40")) {
  attach <- function(rows,ledger) lapply(rows,function(e) {
   if(identical(e$stage,"execution") && !is.null(e$event_seq)) {
    found <- Filter(function(x) identical(x$run_id,e$run_id) && identical(x$event_seq,e$event_seq),ledger)
    stopifnot(length(found)==1L)
    e$linked_event <- found[[1]]
   }
   e
  })
  left <- attach(left,d$oracle[[path]]$ledger_events)
  right <- attach(right,d$now[[path]]$ledger_events)
  attach_equity <- function(rows,eq) lapply(rows,function(e) {
   found <- Filter(function(q) identical(q$run_id,e$run_id) && norm(q$ts_utc)==norm(e$ts_utc),eq)
   if(length(found)==1) e$own_equity <- found[[1]]$equity
   e
  })
  left <- attach_equity(left,d$oracle[[path]]$equity_curve)
  right <- attach_equity(right,d$now[[path]]$equity_curve)
  if(kind %in% c("K28","K38","K40")) {
   left <- Filter(function(x) identical(x$stage,"decision"),left)
   right <- Filter(function(x) identical(x$stage,"decision"),right)
  }
 }
 key <- function(e) if(kind %in% c("K28","K38","K40")) paste(e$run_id,norm(e$decision_ts_utc),e$instrument_id,sep=";") else
  paste(e$run_id,if(table=="run_diagnostics") e$diagnostic_seq else e$event_seq,sep=";")
 kl <- vapply(left,key,"");kr <- vapply(right,key,"")
 stopifnot(!anyDuplicated(kl),!anyDuplicated(kr),setequal(kl,kr))
 statuses <- character()
 count <- 0L
 for(k in kl) {
  x <- left[[match(k,kl)]];y <- right[[match(k,kr)]]
  if(same(n(x[[c$column]]),n(y[[c$column]]))) next
  count <- count+1L
  for(arm in c("pin","integrated")) {
   e <- if(arm=="pin") x else y
   z <- compute(e,d$bars[[1]],w,arm=="pin")
   expected <- n(e[[c$column]])
   state <- if(is.na(z$value)) "no rule found" else if(same(z$value,expected)) "reproduced" else "replay failed"
   statuses <- c(statuses,state)
   cells[[length(cells)+1]] <- data.frame(id=c$id,kind,case=c$case,key=k,field=c$column,arm,
      instrument=e$instrument_id,event_type=if(is.null(e$event_type)) e$stage else e$event_type,source=z$source,raw=fmt(z$raw),
      quantity=fmt(n(e$qty)),fee=fmt(n(e$fee)),recorded_price=fmt(n(e$price)),
      expected=fmt(expected),replayed=fmt(z$value),state,rule=z$rule)
   if(state=="reproduced" && !length(guards)) {
    changed <- z$value+1
    guards[[1]] <- data.frame(kind,case=c$case,key=k,arm,probe="changed booked cash delta",
      expected=fmt(expected),changed=fmt(changed),detected=!same(expected,changed))
   }
  }
 }
 stopifnot(count==as.integer(c$historical_differing))
 failed <- "replay failed" %in% statuses
 ordering <- any(vapply(seq_along(left),function(j) {
  k <- kl[j];x <- left[[j]];y <- right[[match(k,kr)]]
  !identical(x$instrument_id,y$instrument_id) || !identical(x$event_type,y$event_type)
 },TRUE))
 state <- if(failed || "no rule found" %in% statuses || ordering) "unresolved observed difference" else "confirmed attribution"
 summary[[length(summary)+1]] <- data.frame(id=c$id,kind,case=c$case,table=c$table,column=c$column,
   differing_keys=count,state,pin_failed=sum(vapply(tail(cells,2*count),function(x) x$arm=="pin" && x$state=="replay failed",TRUE)),
   integrated_failed=sum(vapply(tail(cells,2*count),function(x) x$arm=="integrated" && x$state=="replay failed",TRUE)),
   ordering_owner_open=ordering,owner=if(state=="confirmed attribution") "Cut 44 LDG-3346/3347 tickets.yml:22926-22936,23011-23022" else "")
}
save <- function(rows,name) write.csv(do.call(rbind,rows),file.path(out,paste0(name,".csv")),row.names=FALSE)
save(cells,"cells");save(summary,"columns");save(guards,"guards")
stopifnot(!"ledgr" %in% loadedNamespaces(),all(vapply(guards,function(x) x$detected,TRUE)))
cat(kind,nrow(columns),"columns,",sum(vapply(summary,function(x) x$pin_failed+x$integrated_failed,0L)),"failed side checks\n")
