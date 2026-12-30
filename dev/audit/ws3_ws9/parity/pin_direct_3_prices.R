# Usage: Rscript --vanilla pin_direct_3_prices.R <fresh review-1 output directory>
# Price roots only. No package load, new pin execution or downstream replay.
base <- "E:/ledgr-tmp/pin-port-all/prep23"
out <- commandArgs(TRUE)[[1]]
stopifnot(startsWith(out,paste0(base,"/review-1/")), !dir.exists(out))
dir.create(out,recursive=TRUE)
src <- "../pin-src-7f65733f/dev/lean_core/parity/loop_workloads.R"
for (e in parse(src)) if (is.call(e) && identical(e[[1]],as.name("<-")) &&
    as.character(e[[2]])[1] %in% c("lw_bars","lw_witness_db")) eval(e)
# Evaluate only the recorded bars argument, without making a store.
bars <- eval(body(lw_witness_db)[[3]])
bars$ts <- format(bars$ts_utc,"%Y-%m-%dT%H:%M:%SZ",tz="UTC")
stopifnot(nrow(bars)==42L,!anyDuplicated(bars[c("instrument_id","ts")]))
read_arm <- function(arm) {
  d <- read.csv(file.path(base,"3",paste0(arm,"-full"),"endpoints.csv"),colClasses="character",na.strings=NULL)
  stopifnot(!anyDuplicated(d[c("table","key","field")]))
  d
}
pin <- read_arm("pin"); integrated <- read_arm("integrated")
join <- function(d) paste(d$table,d$key,d$field,sep="/")
i <- match(join(pin),join(integrated))
take <- which(!is.na(i) & pin$field %in% c("price","decision_price","fill_price") &
              pin$table %in% c("ledger_events","run_diagnostics","run_diagnostic_implicit") &
              pin$missing=="FALSE" & integrated$missing[i]=="FALSE")
stopifnot(length(take)==40L)
fmt <- function(x) sprintf("%.17g",x)
lookup <- function(table,key,field) {
  v <- paste(table,key,field,sep="/")
  a <- pin$value[match(v,join(pin))]; b <- integrated$value[match(v,join(integrated))]
  stopifnot(!is.na(a),identical(a,b))
  a
}
proof <- list()
for (n in take) {
  r <- pin[n,]
  getrow <- function(field) lookup(r$table,r$key,field)
  id <- getrow("instrument_id")
  carry <- r$table=="ledger_events" && getrow("event_type")=="CASHFLOW"
  execution <- r$field=="fill_price" || r$table=="ledger_events" ||
    (r$table=="run_diagnostics" && getrow("stage")=="execution")
  if (execution) {
    # Two buys in fold 1. Each is the sole lot of its instrument carried into fold 2.
    k <- paste0("1;",if(carry) sub("^2;","",r$key) else getrow("event_seq"))
    led <- function(field) lookup("ledger_events",k,field)
    stopifnot(led("instrument_id")==id, led("event_type")=="FILL",led("side")=="BUY")
    ts <- led("ts_utc")
    if (carry) stopifnot(getrow("source")=="opening_position",getrow("qty")==led("qty"))
    else if (r$table!="ledger_events") stopifnot(getrow("execution_ts_utc")==ts)
  } else ts <- getrow("ts_utc")
  column <- if(execution) "open" else "close"
  raw <- bars[[column]][bars$instrument_id==id & bars$ts==ts]
  stopifnot(length(raw)==1L)
  # Pin snapshot_adapters.R:123-126, cost-model.R:416-431. Current cost-model.R:357.
  # Only the historical rule rounds its inputs. Neither endpoint is adjusted.
  old <- round(raw,8L); new <- raw
  if (execution) {
    old <- round(old*(1+10/20000),8L)
    new <- new*(1+10/20000)
  }
  if (carry) {
    # Per-unit basis, pin walk-forward.R:1229-1232, integrated walk-forward.R:1453.
    qty <- as.numeric(led("qty"))
    old <- (qty*old)/qty; new <- (qty*new)/qty
  }
  z <- data.frame(r[c("workload","path","table","key","field")],instrument=id,
    source_time=ts,bar_field=column,input=fmt(raw),carry=carry,pin=r$value,
    pin_rule=fmt(old),integrated=integrated$value[i[n]],integrated_rule=fmt(new),
    pin_exact=old==as.numeric(r$value),integrated_exact=new==as.numeric(integrated$value[i[n]]),
    simple_round=round(as.numeric(integrated$value[i[n]]),8L)==as.numeric(r$value))
  proof[[length(proof)+1L]] <- z
  if (!isTRUE(z$pin_exact && z$integrated_exact)) {
    write.csv(do.call(rbind,proof),file.path(out,"stop.csv"),row.names=FALSE)
    stop("Possible behavioural difference at ",join(r))
  }
}
z <- do.call(rbind,proof)
write.csv(z,file.path(out,"prices.csv"),row.names=FALSE)
print(aggregate(cbind(pin_exact,integrated_exact,simple_round)~table+field,z,sum))
