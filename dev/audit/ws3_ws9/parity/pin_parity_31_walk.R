# Usage: Rscript --vanilla dev/audit/ws3_ws9/parity/pin_parity_31_walk.R <fresh directory below prep31/1>
root <- "E:/ledgr-tmp/pin-port-all"
out <- commandArgs(TRUE)[1]
stopifnot(startsWith(out,paste0(root,"/prep31/1/")), !dir.exists(out))
dir.create(out,recursive=TRUE)
take <- function(file, names) {
  for (e in parse(file)) if (is.call(e) && identical(e[[1]],as.name("<-")) &&
      is.symbol(e[[2]]) && as.character(e[[2]]) %in% names) eval(e,globalenv())
}
take("dev/audit/ws3_ws9/parity/pin_exact_replay.R",
     c("audit_refuse","num","norm","same","checked_match","numeric_frame","metrics","replay"))
take("../pin-src-7f65733f/dev/lean_core/parity/loop_workloads.R",c("lw_bars","lw_witness_db"))
bars <- eval(body(lw_witness_db)[[3]])
bars$ts_utc <- norm(bars$ts_utc)
read <- function(name) read.csv(file.path(root,"prep23",name),colClasses="character",na.strings="<missing>")
target <- read("review-2/walk/downstream.csv")
folds <- read("3/integrated-full/folds.csv")
ep <- read("3/integrated-full/endpoints.csv")
stopifnot(nrow(target)==139, all(target$pin!=target$integrated), all(folds$opening_state_policy=="carry_test_state"),
          all(ep$value[ep$table=="winner"]=="large"),!anyDuplicated(target[c("table","key","field")]))
wide <- function(table,i) {
  d <- ep[ep$table==table & startsWith(ep$key,paste0(i,";")),]
  ks <- unique(d$key)
  z <- as.data.frame(lapply(split(d,d$field),function(x) x$value[checked_match(ks,x$key,table)]))
  z$key <- ks
  z
}
# Extend only the fixture inputs of the existing arithmetic in memory.
# slice5:291-306 and slice2:38-39. Keep the existing fee, booking, mark and metric rules.
window <- replay
b <- as.list(body(window))
for (nm in c("cash","spread","fixed","bps")) {
  at <- which(vapply(b,function(x) is.call(x) && identical(x[[1]],as.name("<-")) &&
    identical(x[[2]],as.name(nm)),TRUE))
  stopifnot(length(at)==1)
  b[[at]][[3]] <- switch(nm,cash=quote(now$opening),spread=10,fixed=1,bps=5)
}
body(window) <- as.call(b)
# A single planted fee error, after the cost chain and before booking.
fee_guard <- window
inject <- function(e) {
  if (!is.call(e)) return(e)
  if (identical(e[[1]],as.name("<-")) && identical(e[[2]],as.name("fee")) &&
      "fixed" %in% all.names(e[[3]])) {
    e[[3]] <- substitute(original + as.numeric(j==1L),list(original=e[[3]]))
    return(e)
  }
  as.call(lapply(as.list(e),inject))
}
body(fee_guard) <- inject(body(window))
fmt <- function(x) sprintf("%.17g",x)
save_rows <- function(x,name) write.csv(x,file.path(out,paste0(name,".csv")),row.names=FALSE)
derive <- function(pin,probe="none") {
  data <- bars
  if (probe=="price") {
    j <- which(data$instrument_id=="A" & data$ts_utc=="2021-01-09T00:00:00Z")
    stopifnot(length(j)==1)
    data$open[j] <- data$open[j]+1
  }
  rows <- list()
  add <- function(table,key,field,value) {
    rows[[length(rows)+1L]] <<- data.frame(table,key,field,value)
  }
  for (i in 1:2) {
    events <- numeric_frame(wide("ledger_events",i))
    events <- events[order(events$event_seq),]
    stopifnot(identical(events$instrument_id,c("A","B")),all(events$qty==c(6,3)))
    if (i==1) {
      stopifnot(all(events$event_type=="FILL"),all(events$side=="BUY"))
      template <- events
      if (probe=="quantity") events$qty[1] <- events$qty[1]+1
    } else {
      stopifnot(all(events$source=="opening_position"),all(events$cash_delta==0))
      events$qty <- previous$ledger_events$qty
      events$price <- (events$qty*previous$ledger_events$price)/events$qty
    }
    for (label in c("small","large","test_run")) {
      test <- label=="test_run"
      phase <- if(test) "test" else "train"
      times <- sort(unique(data$ts_utc))
      times <- times[times>=folds[[paste0(phase,"_start_utc")]][i] &
                     times<=folds[[paste0(phase,"_end_utc")]][i]]
      ev <- events
      if (!test) {
        # No training ledger was saved. Fixed targets have a single two-buy batch.
        ev <- template
        ev$qty <- if(label=="small") c(2,1) else c(6,3)
        ev$ts_utc <- times[2]
      }
      opening <- if(test && i==2) tail(previous$equity_curve$cash,1) else 5000
      eq <- data.frame(ts_utc=times,cash=0,equity=0,positions_value=0)
      now <- list(equity_curve=eq,ledger_events=ev,opening=opening)
      arithmetic <- if(probe=="fee" && test && i==1) fee_guard else window
      z <- arithmetic(now,data,"s5_walk_forward_costs",pin,label,!test)
      eq <- z$equity_curve
      fills <- z$ledger_events
      add("wf_scores",paste(i,phase,label,names(z$metrics),sep=";"),"metric_value",z$metrics)
      # No target crosses the weight cap. Check this on each scoring pulse.
      marks <- sapply(c("A","B"),function(id) {
        d <- data[data$instrument_id==id,]
        x <- d$close[checked_match(times,d$ts_utc,id)]
        if(pin) round(x,8L) else x
      })
      exposure <- sweep(marks,2,ev$qty,"*")
      stopifnot(all(exposure < .4*eq$equity))
      if (!test) next
      previous <- z
      for (f in c("fee","cash_delta")) add("ledger_events",ev$key,f,fills[[f]])
      for (f in setdiff(names(eq),"ts_utc")) add("equity_curve",paste(i,times,sep=";"),f,eq[[f]])
      diag <- wide("run_diagnostics",i)
      recon <- diag[diag$stage=="reconciliation",]
      keys <- recon$key[checked_match(times,recon$ts_utc,"reconciliation")]
      # fold-engine.R:1571-1582. The batch is booked at the following open.
      for (k in seq_along(times)) {
        use <- if(i==1 && k==1) 1:2 else integer()
        delta <- fills$cash_delta[use]
        cash <- eq$cash[k+as.integer(length(use)>0)]
        virtual <- Reduce(`+`,delta,init=eq$cash[k])
        add("reconciliation",keys[k],c("cash_before","recorded_final_cash","virtual_final_cash"),
            c(cash-sum(delta),cash,virtual))
        dec <- diag[diag$stage=="decision" & diag$ts_utc==times[k],]
        dec <- dec[checked_match(c("A","B","C"),dec$instrument_id,"decisions"),]
        if(probe=="none") stopifnot(all(num(dec$target_before_risk)==c(ev$qty,0)),
                                      all(num(dec$target_after_risk)==c(ev$qty,0)))
        gross <- sum(abs(exposure[k,]))
        add("reconciliation",keys[k],c("intended_gross_exposure","post_risk_gross_exposure",
            "actual_gross_exposure"),rep(gross,3))
      }
    }
  }
  d <- do.call(rbind,rows)
  key <- function(x) paste(x$table,x$key,x$field,sep="/")
  d$value[checked_match(key(target),key(d),"walk-forward")]
}
check <- function(arm,probe="none") {
  x <- derive(arm=="pin",probe)
  ok <- is.finite(x) & x==num(target[[arm]])
  data.frame(target[c("table","key","field")],arm,probe,expected=target[[arm]],derived=fmt(x),
             state=ifelse(ok,"reproduced","not reproduced"))
}
proof <- list()
for (arm in c("pin","integrated")) {
  proof[[arm]] <- check(arm)
  save_rows(do.call(rbind,proof),"endpoints")
  bad <- subset(proof[[arm]],state=="not reproduced")
  if (nrow(bad)) {save_rows(bad,"stop");stop("Possible behavioural difference on ",arm)}
}
save_rows(data.frame(target[c("table","key","field","pin","integrated")],
    pin_rule=proof$pin$derived,integrated_rule=proof$integrated$derived,state="attributed difference",
    owner="Cut 44 LDG-3346/3347 tickets.yml:22926-22936,23011-23022"),"keyed_values")
for (p in c("price","quantity","fee")) {
  z <- check("integrated",p)
  save_rows(z,p)
  stopifnot(any(z$state=="not reproduced"))
  if(p=="fee") stopifnot(sum(z$field=="fee" & z$state=="not reproduced")==1L)
  cat(p,sum(z$state=="not reproduced"),"flagged\n")
}
stopifnot(!"ledgr" %in% loadedNamespaces())
