# Keyed native evidence only: no fill, funding or accounting simulator.
suite_assignment_path <- normalizePath("assignments.csv",winslash="/")
suite_stamp <- function(x) {
  keys <- as.character(x)
  unique_keys <- unique(keys)
  values <- sub("T"," ",sub("(Z|\\+00:00)$","",unique_keys))
  stamps <- format(as.POSIXct(values,tz="UTC"),"%Y-%m-%dT%H:%M:%SZ",tz="UTC")
  stamps[match(keys,unique_keys)]
}
suite_read <- function(path,arm="cold",engine="ledgr") {
  if(engine %in% c("ledgr","pmwr","quantstrat")) {
    out <- readRDS(file.path(path,paste0(arm,"_native.rds")))
  } else {
    files <- list.files(path,pattern=paste0("^",arm,"_.*[.]csv$"),full.names=TRUE)
    out <- lapply(files,read.csv,check.names=FALSE,na.strings=c("NA","NaN",""))
    names(out) <- sub(paste0("^",arm,"_"),"",sub("[.]csv$","",basename(files)))
  }
  for(name in names(out)) if(!is.null(out[[name]])) {
    x <- out[[name]]
    if("ts_utc" %in% names(x)) x$ts_utc <- suite_stamp(x$ts_utc)
    if(name=="fills") x <- x[order(x$ts_utc,seq_len(nrow(x))),,drop=FALSE]
    rownames(x) <- NULL
    out[[name]] <- x
  }
  out
}
suite_scores <- function(native) {
  if(!is.null(native$scores)) return(native$scores)
  con <- textConnection(paste(native$state$state_json,collapse="\n"))
  on.exit(close(con),add=TRUE)
  state <- jsonlite::stream_in(con,verbose=FALSE)
  ids <- names(state$above)
  data.frame(ts_utc=rep(native$state$ts_utc,length(ids)),instrument_id=rep(ids,each=nrow(state)),
    fast=as.numeric(as.matrix(state$fast)),slow=as.numeric(as.matrix(state$slow)),
    target=as.numeric(as.matrix(state$targets)))
}
suite_positions <- function(native,bars,sparse=FALSE) {
  x <- native$holdings
  if(!"instrument_id" %in% names(x)) {
    ids <- setdiff(names(x),"ts_utc")
    x <- data.frame(ts_utc=rep(x$ts_utc,length(ids)),instrument_id=rep(ids,each=nrow(x)),
      qty=as.numeric(as.matrix(x[ids])))
  } else if("Pos.Qty" %in% names(x)) x$qty <- x$Pos.Qty
  key <- paste(x$ts_utc,x$instrument_id)
  i <- match(paste(suite_stamp(bars$ts_utc),bars$instrument_id),key)
  stopifnot(!anyDuplicated(key),sparse || !anyNA(i))
  value <- as.numeric(x$qty[i])
  if(sparse) value[is.na(i)] <- 0
  stopifnot(all(is.finite(value)))
  value
}
suite_compare <- function(expected,actual,bars,engine="") {
  a <- suite_scores(expected)
  b <- suite_scores(actual)
  keys <- function(x) paste(x$ts_utc,x$instrument_id)
  align <- function(x,y) {
    stopifnot(!anyDuplicated(keys(x)),!anyDuplicated(keys(y)),setequal(keys(x),keys(y)))
    y[match(keys(x),keys(y)),,drop=FALSE]
  }
  b <- align(a,b)
  u <- 2^-53
  gamma <- function(k) k*u/(1-k*u)
  bound <- gamma(8*length(unique(bars$ts_utc))+64)*max(1,abs(bars$close))
  mask <- identical(unname(is.na(as.matrix(a[c("fast","slow")]))),unname(is.na(as.matrix(b[c("fast","slow")]))))
  delta <- max(abs(as.matrix(a[c("fast","slow")])-as.matrix(b[c("fast","slow")])),na.rm=TRUE)
  numeric <- mask && all(abs(as.matrix(a[c("fast","slow")])-as.matrix(b[c("fast","slow")])) <= bound+8*u*pmax(abs(as.matrix(a[c("fast","slow")])),abs(as.matrix(b[c("fast","slow")]))),na.rm=TRUE)
  stopifnot(!any(is.infinite(as.matrix(a[c("fast","slow")]))),!any(is.infinite(as.matrix(b[c("fast","slow")]))))
  observed <- actual$intent
  if(is.null(observed) && all(c("enter","exit") %in% names(b))) {
    observed <- b[b$enter==1 | b$exit==1,c("ts_utc","instrument_id","enter")]
    names(observed)[3L] <- "target"
  }
  stopifnot(!is.null(observed))
  times <- sort(unique(a$ts_utc))
  ids <- sort(unique(a$instrument_id),method="radix")
  # Expand native desired quantities only; this does not create fills or account balances.
  events <- rbind(data.frame(ts_utc=times[1L],instrument_id=ids,target=0),observed)
  key <- function(x) match(x$instrument_id,ids)*(length(times)+1L)+match(x$ts_utc,times)
  events <- events[order(key(events)),]
  target <- as.numeric(events$target[findInterval(key(a),key(events))])
  intent_ok <- identical(as.numeric(a$target[a$ts_utc<tail(times,1L)]),target[a$ts_utc<tail(times,1L)])
  above <- function(x) is.finite(x$fast) & is.finite(x$slow) & x$fast>x$slow
  discrete <- mask && identical(above(a),above(b))
  fa <- expected$fills
  fb <- actual$fills
  fill_keys <- identical(keys(fa),keys(fb))
  if(setequal(keys(fa),keys(fb)) && !anyDuplicated(keys(fb))) fb <- fb[match(keys(fa),keys(fb)),,drop=FALSE]
  quantity <- identical(keys(fa),keys(fb)) && identical(as.numeric(fa$qty),as.numeric(fb$qty))
  price <- if(quantity) max(abs(fa$price-fb$price)) else NA_real_
  price_ok <- quantity && all(abs(fa$price-fb$price)<=8*u+8*u*pmax(abs(fa$price),abs(fb$price)))
  positions <- identical(suite_positions(expected,bars),suite_positions(actual,bars,engine=="zipline"))
  ea <- expected$equity
  eb <- actual$equity[match(ea$ts_utc,actual$equity$ts_utc),,drop=FALSE]
  stopifnot(!anyDuplicated(actual$equity$ts_utc),!anyNA(eb$ts_utc))
  H <- max(rowsum(as.numeric(suite_positions(expected,bars)>0),bars$ts_utc))
  k <- 8*nrow(fa)+8*H+64
  magnitude <- 1e7+sum(abs(fa$qty*fa$price))+sum(abs(fa$fee))+max(abs(ea$equity-ea$cash))
  balance_bound <- gamma(k)*magnitude
  balance_difference <- max(abs(as.matrix(ea[c("cash","equity")])-as.matrix(eb[c("cash","equity")])))
  balances <- all(abs(as.matrix(ea[c("cash","equity")])-as.matrix(eb[c("cash","equity")])) <= balance_bound+8*u*pmax(abs(as.matrix(ea[c("cash","equity")])),abs(as.matrix(eb[c("cash","equity")]))))
  full <- numeric && discrete && intent_ok && fill_keys && price_ok && positions && balances && all(fa$fee==0) && all(fb$fee==0)
  data.frame(intent_agreement=intent_ok,score_mask=mask,score_bound=bound,max_score_difference=delta,score_agreement=numeric,
    discrete_above_agreement=discrete,fill_order_agreement=fill_keys,quantity_agreement=quantity,
    max_price_difference=price,price_agreement=price_ok,holdings_agreement=positions,
    balance_bound=balance_bound,max_balance_difference=balance_difference,balance_agreement=balances,
    agreement=if(full) "same trades and balances" else if(!numeric || !discrete || !intent_ok) "classified residual" else "same decisions only",
    reason=if(full) "Scores, native fill order/quantities/prices/fees, full holdings and balances qualify" else if(!numeric) "Native score precision exceeds the fixed bound" else if(!intent_ok) "Native target-intent timelines differ" else if(!quantity) "Native execution sessions differ" else if(!price_ok) "Native reported execution prices differ" else if(!fill_keys) "Native within-pulse fill order differs" else "Native holdings or balances differ")
}
suite_coverage <- function(assignments,comparisons,executed) {
  do.call(rbind,lapply(names(executed),function(engine) {
    x <- comparisons[comparisons$engine==engine,]
    required <- sum(assignments$engine==engine)
    data.frame(engine=engine,required=required,executed=executed[[engine]],
      trade_balance_agreement=sum(x$agreement=="same trades and balances"),
      decision_only_agreement=sum(x$agreement=="same decisions only"),
      classified_residual=sum(x$agreement=="classified residual"),not_run=required-executed[[engine]])
  }))
}
suite_validate <- function(record,id) {
  stopifnot(identical(record$id,id),!is.null(record$assignments),!anyDuplicated(record$assignments$key),
    setequal(record$assignments$key,read.csv(suite_assignment_path)$key))
  peers <- c("ledgr","quantstrat","pmwr","backtrader","bt","zipline","pybroker")
  stopifnot(setequal(record$assignments$engine[record$assignments$lane=="dense_native"],peers))
  stopifnot(setequal(record$coverage$engine,peers),all(record$coverage$required==
    as.integer(table(record$assignments$engine)[record$coverage$engine])))
  if(!is.null(record$native)) {
    observed <- vapply(names(record$native),function(engine) suite_control(record$native[[engine]],record$bars,engine),"")
    stopifnot(identical(observed,record$qualification_controls),setequal(names(record$workflows),c("ephemeral","spot_fifo")))
  }
  if(nrow(record$timings)) stopifnot(all(record$timings$clock_sec>0),all(is.finite(record$timings$clock_sec)))
  if(!is.null(record$attempts)) {
    a <- record$attempts
    stopifnot(!anyDuplicated(a$id),all(a$mode=="measure"),all(a$harness_revision!=""))
    complete <- a$status=="complete"
    stopifnot(setequal(names(record$lifecycle),a$id[complete & a$engine=="ledgr"]),all(vapply(record$lifecycle,function(book) identical(c(book$cold$run_id,book$warm$run_id),c("suite_cold","suite_warm")),logical(1L))))
    stopifnot(all(a$affinity[complete]==65535),all(a$background_before[complete]<=1),all(a$background_after[complete]<=1))
    pairs <- tapply(record$timings$arm,record$timings$id,function(x) identical(x,c("cold","warm")))
    stopifnot(setequal(names(pairs),a$id[complete]),all(pairs))
    controls <- record$controls$control[match(record$timings$key,record$controls$key)]
    stopifnot(!anyNA(controls),identical(controls,record$timings$native_control),
      all(record$timings$outputs==ifelse(record$timings$workflow=="durable","fills;equity;cash;asset_holdings","equity;closed_trade_pnl")))
  }
  if(nrow(record$comparisons)) {
    flags <- c("intent_agreement","score_agreement","discrete_above_agreement","fill_order_agreement",
      "quantity_agreement","price_agreement","holdings_agreement","balance_agreement")
    eligible <- record$comparisons$ratio_eligible
    paired <- function(peer,shape) sum(a$engine==peer & a$shape==shape & a$workflow=="durable" & a$status=="complete")==5L
    stopifnot(!any(eligible & record$comparisons$agreement!="same trades and balances"),
      !any(eligible) || (!is.null(record$attempts) && all(as.matrix(record$comparisons[eligible,flags])) &&
        all(vapply(which(eligible),function(i) paired(record$comparisons$engine[i],record$comparisons$shape[i]) &&
          paired("ledgr",record$comparisons$shape[i]),logical(1L)))))
  }
  invisible(TRUE)
}

suite_collect <- function(raw,id,base,inputs) {
  attempts <- jsonlite::fromJSON(file.path(raw,"attempts.json"))
  stopifnot(nrow(attempts)==9L,setequal(attempts$engine,c("ledgr","quantstrat","pmwr","backtrader","bt","zipline","pybroker")),all(attempts$status=="complete"),all(attempts$mode=="qualify"))
  all_attempts <- attempts
  attempts <- attempts[attempts$workflow=="durable",]
  native <- Map(function(path,engine) suite_read(path,engine=engine),attempts$directory,attempts$engine)
  names(native) <- attempts$engine
  reset <- vapply(seq_along(native),function(i) {
    warm <- suite_read(attempts$directory[i],"warm",attempts$engine[i])
    fields <- c("fills","equity","holdings")
    all(vapply(fields,function(field) identical(native[[i]][[field]],warm[[field]]),logical(1L)))
  },logical(1L))
  stopifnot(all(reset))
  bars <- read.csv(file.path(inputs,"12x90.csv"))
  flow_attempts <- all_attempts[all_attempts$workflow!="durable",]
  workflows <- stats::setNames(lapply(flow_attempts$directory,suite_read),flow_attempts$workflow)
  for(i in seq_len(nrow(flow_attempts))) for(arm in c("cold","warm")) {
    x <- suite_read(flow_attempts$directory[i],arm)
    stopifnot(identical(x$identity$run_id,paste0("suite_",arm)),x$identity$returned_pulses==length(unique(bars$ts_utc)),x$identity$t_engine>0,
      identical(suite_control(x,bars,"ledgr",flow_attempts$workflow[i]),suite_control(native$ledgr,bars,"ledgr",flow_attempts$workflow[i])))
  }
  peers <- setdiff(names(native),"ledgr")
  comparisons <- do.call(rbind,lapply(peers,function(peer) {
    data.frame(engine=peer,shape="12x90",suite_compare(native$ledgr,native[[peer]],bars,peer),ratio_eligible=FALSE)
  }))
  assignments <- read.csv(file.path(base,"suite/assignments.csv"))
  executed <- stats::setNames(rep(1L,length(native)),names(native))
  executed[["ledgr"]] <- 3L
  coverage <- suite_coverage(assignments,comparisons,executed)
  record <- list(id=id,date=as.character(Sys.Date()),product="891c23c8",assignments=assignments,
    comparisons=comparisons,coverage=coverage,timings=data.frame(),memory=data.frame(),bars=bars,workflows=workflows,
    qualification_controls=vapply(names(native),function(engine) suite_control(native[[engine]],bars,engine),""),
    workflow_provenance=flow_attempts,provenance=data.frame(engine=attempts$engine,native_directory=attempts$directory,
      reset_identical=reset,qualification_only=TRUE),native=native)
  suite_validate(record,id)
  record
}

# Lossless financial projection: capture container/type differences do not change values.
suite_financial <- function(native,bars,engine) {
  fills <- native$fills[c("ts_utc","instrument_id","qty","price","fee")]
  fills$instrument_id <- as.character(fills$instrument_id)
  for(name in c("qty","price","fee")) fills[[name]] <- as.numeric(fills[[name]])
  stamps <- sort(unique(suite_stamp(bars$ts_utc)))
  equity <- native$equity[match(stamps,native$equity$ts_utc),c("ts_utc","cash","equity")]
  stopifnot(!anyNA(equity),all(fills$fee==0),all(equity$cash>=0))
  for(name in c("cash","equity")) equity[[name]] <- as.numeric(equity[[name]])
  rownames(fills) <- rownames(equity) <- NULL
  list(fills=fills,equity=equity,holdings=suite_positions(native,bars,engine=="zipline"))
}
suite_control <- function(native,bars,engine,workflow="durable") {
  if(workflow=="durable") return(digest::digest(suite_financial(native,bars,engine),algo="sha256"))
  equity <- native$equity[c("ts_utc","equity")]
  equity$ts_utc <- suite_stamp(equity$ts_utc)
  trades <- native$closed_trades[c("close_ts_utc","realized_pnl")]
  trades$close_ts_utc <- suite_stamp(trades$close_ts_utc)
  rownames(equity) <- rownames(trades) <- NULL
  digest::digest(list(equity=equity,closed_trades=trades),algo="sha256")
}
suite_measure <- function(record,raw,controls,inputs,lane="headline") {
  attempts <- jsonlite::fromJSON(file.path(raw,"attempts.json"))
  stopifnot(!anyDuplicated(attempts$id),all(attempts$mode=="measure"))
  timings <- memory <- equities <- lifecycle <- list()
  shapes <- unique(attempts$shape)
  bar_inputs <- stats::setNames(lapply(shapes,function(shape) read.csv(file.path(inputs,paste0(shape,".csv")))),shapes)
  for(i in seq_len(nrow(attempts))) {
    a <- attempts[i,]
    key <- paste(lane,a$shape,a$engine,a$workflow,sep=":")
    ref <- controls[controls$key==key,]
    stopifnot(nrow(ref)==1L)
    if(a$status!="complete") next
    stopifnot(grepl("8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c",a$power_plan),
      a$affinity==65535,a$background_before<=1,a$background_after<=1)
    bars <- bar_inputs[[a$shape]]
    clocks <- jsonlite::fromJSON(file.path(a$directory,"timing.json"))
    stopifnot(identical(clocks$arm,c("cold","warm")),all(clocks$clock_sec>0))
    for(j in seq_len(nrow(clocks))) {
      clock <- clocks[j,]
      native <- suite_read(a$directory,clock$arm,a$engine)
      if(a$engine=="ledgr") {
        lifecycle[[a$id]][[clock$arm]] <- native$identity
        stopifnot(identical(native$identity$run_id,paste0("suite_",clock$arm)))
        if(a$workflow=="durable") stopifnot(native$identity$state_rows==length(unique(bars$ts_utc))) else
          stopifnot(native$identity$returned_pulses==length(unique(bars$ts_utc)),native$identity$t_engine>0)
      }
      if(a$repetition==1L && j==1L && a$workflow=="durable") equities[[a$engine]] <- native$equity
      actual <- suite_control(native,bars,a$engine,a$workflow)
      stopifnot(identical(actual,ref$control[[1L]]))
      timings[[length(timings)+1L]] <- data.frame(key=key,id=a$id,engine=a$engine,workflow=a$workflow,
        shape=a$shape,repetition=a$repetition,arm=clock$arm,clock_sec=clock$clock_sec,
        iteration_sec=clock$iteration_sec,outputs=clock$outputs,native_control=actual)
    }
    phases <- read.csv(file.path(raw,paste0(a$id,".phases.csv")))
    phases$key <- key
    phases$id <- a$id
    phases$engine <- a$engine
    phases$workflow <- a$workflow
    phases$shape <- a$shape
    memory[[length(memory)+1L]] <- phases
  }
  slots <- table(paste(attempts$shape,attempts$engine,attempts$workflow))
  stopifnot(all(slots==5L),setequal(attempts$engine,c("ledgr","quantstrat","pmwr","backtrader","bt","zipline","pybroker")))
  record$attempts <- attempts
  record$controls <- controls
  record$lifecycle <- lifecycle
  record$timings <- do.call(rbind,timings)
  record$memory <- do.call(rbind,memory)
  record$comparisons <- rbind(record$comparisons,attr(controls,"comparisons"))
  c <- record$comparisons
  counts <- table(paste(attempts$shape,attempts$engine,attempts$workflow)[attempts$status=="complete"])
  eligible <- names(counts)[counts==5L]
  c$ratio_eligible <- c$agreement=="same trades and balances" &
    paste(c$shape,c$engine,"durable") %in% eligible & paste(c$shape,"ledgr","durable") %in% eligible
  record$comparisons <- c
  measured <- attempts[attempts$status=="complete",]
  executed <- 1L+vapply(names(record$native),function(engine)
    nrow(unique(measured[measured$engine==engine,c("shape","workflow")])),integer(1L))
  executed[["ledgr"]] <- executed[["ledgr"]]+2L
  record$coverage <- suite_coverage(record$assignments,c,executed)
  reference <- equities$ledgr
  record$financial <- do.call(rbind,lapply(names(equities),function(engine) {
    x <- equities[[engine]][match(reference$ts_utc,equities[[engine]]$ts_utc),]
    data.frame(engine=engine,final_equity=tail(x$equity,1L),profit=tail(x$equity,1L)-1e7,
      final_equity_difference=tail(x$equity-reference$equity,1L),
      max_equity_difference=max(abs(x$equity-reference$equity)),max_cash_difference=max(abs(x$cash-reference$cash)))
  }))
  record$measurement_directory <- raw
  record$date <- as.character(Sys.Date())
  suite_validate(record,record$id)
  record
}
