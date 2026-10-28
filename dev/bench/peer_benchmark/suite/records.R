# Keyed native evidence only: no fill, funding or accounting simulator.
suite_stamp <- function(x) {
  x <- sub("T"," ",sub("(Z|\\+00:00)$","",as.character(x)))
  format(as.POSIXct(x,tz="UTC"),"%Y-%m-%dT%H:%M:%SZ",tz="UTC")
}
suite_read <- function(path,arm="cold") {
  files <- list.files(path,pattern=paste0("^",arm,"_.*[.]csv$"),full.names=TRUE)
  out <- lapply(files,function(file) {
    x <- read.csv(file,check.names=FALSE,na.strings=c("NA","NaN",""))
    if("ts_utc" %in% names(x)) x$ts_utc <- suite_stamp(x$ts_utc)
    if(grepl("_fills[.]csv$",file)) x <- x[order(x$ts_utc,seq_len(nrow(x))),,drop=FALSE]
    rownames(x) <- NULL
    x
  })
  names(out) <- sub(paste0("^",arm,"_"),"",sub("[.]csv$","",basename(files)))
  out
}
suite_scores <- function(native) {
  if(!is.null(native$scores)) return(native$scores)
  states <- lapply(native$state$state_json,jsonlite::fromJSON,simplifyVector=FALSE)
  do.call(rbind,lapply(seq_along(states),function(i) {
    x <- states[[i]]
    ids <- names(x$above)
    number <- function(v) vapply(ids,function(id) if(is.null(v[[id]])) NA_real_ else as.numeric(v[[id]]),numeric(1L))
    data.frame(ts_utc=native$state$ts_utc[i],instrument_id=ids,fast=number(x$fast),slow=number(x$slow),target=number(x$targets))
  }))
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
suite_validate <- function(record,id) {
  stopifnot(identical(record$id,id),!is.null(record$assignments),!anyDuplicated(record$assignments$key))
  peers <- c("ledgr","quantstrat","pmwr","backtrader","bt","zipline","pybroker")
  stopifnot(setequal(record$assignments$engine[record$assignments$lane=="dense_native"],peers))
  stopifnot(setequal(record$coverage$engine,peers),all(record$coverage$required==
    as.integer(table(record$assignments$engine)[record$coverage$engine])))
  if(nrow(record$timings)) stopifnot(all(record$timings$clock_sec>0),all(is.finite(record$timings$clock_sec)))
  if(nrow(record$comparisons)) {
    flags <- c("intent_agreement","score_agreement","discrete_above_agreement","fill_order_agreement",
      "quantity_agreement","price_agreement","holdings_agreement","balance_agreement")
    eligible <- record$comparisons$ratio_eligible
    stopifnot(!any(eligible & record$comparisons$agreement!="same trades and balances"),
      !any(eligible) || (nrow(record$timings)>0L && all(as.matrix(record$comparisons[eligible,flags]))))
  }
  invisible(TRUE)
}

suite_collect <- function(raw,out,id,base,inputs) {
  attempts <- jsonlite::fromJSON(file.path(raw,"attempts.json"))
  stopifnot(all(attempts$status=="complete"),all(attempts$mode=="qualify"))
  native <- lapply(attempts$directory,suite_read)
  names(native) <- attempts$engine
  reset <- vapply(seq_along(native),function(i) {
    warm <- suite_read(attempts$directory[i],"warm")
    fields <- c("fills","equity","holdings")
    all(vapply(fields,function(field) identical(native[[i]][[field]],warm[[field]]),logical(1L)))
  },logical(1L))
  stopifnot(all(reset))
  bars <- read.csv(file.path(inputs,"12x90.csv"))
  peers <- setdiff(names(native),"ledgr")
  comparisons <- do.call(rbind,lapply(peers,function(peer) {
    data.frame(engine=peer,suite_compare(native$ledgr,native[[peer]],bars,peer),ratio_eligible=FALSE)
  }))
  assignments <- read.csv(file.path(base,"suite/assignments.csv"))
  coverage <- do.call(rbind,lapply(unique(assignments$engine),function(engine) {
    data.frame(engine=engine,required=sum(assignments$engine==engine),executed=1L,
      trade_balance_agreement=sum(comparisons$engine==engine & comparisons$agreement=="same trades and balances"),
      decision_only_agreement=sum(comparisons$engine==engine & comparisons$agreement=="same decisions only"),
      classified_residual=sum(comparisons$engine==engine & comparisons$agreement=="classified residual"),not_run=sum(assignments$engine==engine)-1L)
  }))
  record <- list(id=id,date="2026-10-28",product="891c23c8",assignments=assignments,
    comparisons=comparisons,coverage=coverage,timings=data.frame(),memory=data.frame(),
    provenance=data.frame(engine=attempts$engine,native_directory=attempts$directory,
      reset_identical=reset,qualification_only=TRUE),native=native)
  suite_validate(record,id)
  dir.create(out,recursive=TRUE,showWarnings=FALSE)
  saveRDS(record,file.path(out,"suite.rds"),version=3L)
  write.csv(comparisons,file.path(out,"comparisons.csv"),row.names=FALSE)
  write.csv(coverage,file.path(out,"coverage.csv"),row.names=FALSE)
  record
}
