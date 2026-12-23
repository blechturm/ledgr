# Aggregate-only description of private, unscored traces. No gate collector or scores.
root <- normalizePath(commandArgs(TRUE)[1L], mustWork=TRUE)
analyze <- function(id) {
  path <- file.path(root, id)
  stopifnot("Matched reference summary." %in% readLines(paste0(path,".log")))
  sweep <- grepl("-sweep-", id)
  files <- sort(list.files(path, "[.]events$", full.names=TRUE), decreasing=TRUE)
  pids <- as.integer(gsub("[^0-9]", "", basename(files)))
  stopifnot(startsWith(basename(files[1]), "parent-"), length(pids)==if (sweep) 3L else 1L)
  events <- lapply(files, read.csv, header=FALSE, col.names=c("at","tag"))
  at <- function(tag, i=1L) {
    e <- events[[i]]
    e$at[e$tag==tag]
  }
  a <- read.csv(file.path(path, "fast.csv"))
  t <- unique(a$time)
  stopifnot(all(diff(t)>0), setequal(pids, a$pid))
  m <- vapply(pids, function(pid) {
    z <- a[a$pid==pid,]
    z$commit[match(t,z$time)] / 2^20
  }, numeric(length(t)))
  x <- rowSums(m,na.rm=TRUE)
  dt <- c(diff(t),0)*1000
  peak <- function(lo, hi) max(x[t>=lo & t<hi])
  k <- which.max(x)
  # Hold each observed value to the next reading. Shift only the clock.
  sensitivity <- function(ms) {
    peaks <- vapply(0:(ms-1L), function(i) {
      clock <- seq(t[1]+i/1000, tail(t,1), by=ms/1000)
      max(x[findInterval(clock,t)])
    }, 0)
    c(step=ms,low=min(peaks),high=max(peaks),pct4g=if (sweep) mean(peaks>=4096)*100 else NA)
  }
  info <- c(tick=median(dt), gap=max(dt), span=max(a$span)*1000,
            sampled=x[k], parent_high=max(a$high[a$pid==pids[1]])/2^20)
  if (sweep) {
    child <- function(tag) vapply(2:3,function(i) at(tag, i), 0)
    lo <- at("+ledgr_parallel_mirai_stage_history")
    receive <- child("+ledgr_history_worker_stage")
    hi <- max(child("-ledgr_history_worker_stage"))
    send <- at("-do_mirai")
    send <- send[send>=lo & send<=at("-ledgr_parallel_mirai_stage_history")]
    pre <- t>=lo & t<hi
    both <- t>=max(child("+ledgr_fold_envelope")) & t<min(child("-ledgr_fold_envelope"))
    stopifnot(length(send)==2L, any(both), !anyNA(m[pre|both,]))
    sumry <- read.csv(file.path(path,"summary.csv"), colClasses="character")
    z <- c(bytes=as.numeric(sumry$value[sumry$key=="staged_invariant_bytes"]),
           transfer=max(x[pre]), p=m[k,1], larger=max(m[k,2:3]), smaller=min(m[k,2:3]),
           over4_ms=sum(dt[x>=4096]), before_first_ms=sum(dt[x>=4096 & t<min(receive)]),
           after_send_ms=1000*(t[k]-send[2]), until_first_ms=1000*(min(receive)-t[k]),
           fold_max=max(x[both]), fold_median=median(x[both]), parent_median=median(m[both,1]))
  } else {
    lo <- at("+ledgr_diagnostic_validate_run")
    hi <- at("-ledgr_diagnostic_validate_run")
    query <- function(sign) {
      r <- at(paste0(sign,"ledgr_diagnostic_db_get_query"))
      r <- r[r>=lo & r<=hi]
      stopifnot(length(r)==6L)
      r[6]
    }
    start <- query("+")
    end <- query("-")
    profile <- file.path(path, "validation.alloc")
    size <- if (file.exists(profile)) {
      lines <- readLines(profile)
      sum(as.numeric(sub(" .*", "", grep("^[0-9]",lines,value=TRUE))))/2^20
    } else NA_real_
    heap <- file.path(path,"run.prof")
    used <- NA_real_
    if (file.exists(heap)) {
      stack <- readLines(heap)[-1L]
      values <- summaryRprof(heap,memory="tseries",diff=FALSE)
      use <- grepl("ledgr_diagnostic_validate_run",stack,fixed=TRUE)
      stopifnot(nrow(values)==length(stack),any(use))
      used <- rowSums(values[use,c("vsize.small","vsize.large","nodes")])/2^20
    }
    stopifnot(!endsWith(id,"-heap") || all(is.finite(used)),
              !endsWith(id,"-detail") || is.finite(size))
    z <- c(open=peak(at("+ledgr_snapshot_open"),at("-ledgr_snapshot_open")),
           run=peak(at("+ledgr_run"),at("-ledgr_run")),
           fold_before_check=peak(at("+ledgr_fold_envelope"),lo),
           entering=x[findInterval(lo,t)], validate=peak(lo,hi), axis=peak(start,end),
           axis_ms=1000*(end-start), finalise=peak(at("+ledgr_run_finalize"),at("-ledgr_run_finalize")),
           r_alloc=size,heap_min=min(used),heap_max=max(used),
           late1400_ms=sum(dt[t>=lo & t<at("-ledgr_run") & x>=1400]))
  }
  if (endsWith(id,"-native")) {
    profile <- readLines(file.path(path, "axis.json"),warn=FALSE)
    metric <- function(field) {
      line <- grep(paste0('"',field,'":'),profile,value=TRUE,fixed=TRUE)
      stopifnot(length(line)==1L)
      as.numeric(sub(",$","",sub("^.*: ","",line)))
    }
    memory <- function(name) sum(read.csv(file.path(path,name))$memory_usage_bytes)/2^20
    z <- c(pre=memory("before.csv"), buffer_peak=metric("peak_buffer_memory")/2^20,
           post=memory("after.csv"), spill=metric("total_bytes_spilled")/2^20,
           rows=metric("total_rows_scanned"), process_entry=x[findInterval(start,t)],
           process_axis=peak(start,end))
    stopifnot(all(is.finite(z)))
  }
  list(info=info, detail=z, sensitivity=do.call(rbind,lapply(c(301,320,345),sensitivity)))
}
options(width=210)
for (stage in c("run","sweep")) {
  ids <- c(paste(c("base","final","final","base","current"),stage,c("a","a","b","b","follow"),sep="-"),
           if (stage=="run") c("base-run-detail","final-run-detail","final-run-heap","base-run-heap","current-run-heap"))
  rows <- lapply(setNames(ids,ids),analyze)
  for (key in c("info","detail","sensitivity")) {
    out <- do.call(rbind,lapply(rows, "[[", key))
    rownames(out) <- rep(ids, each=nrow(out)/length(ids))
    print(round(out,3))
  }
}
native <- paste0(c("base","final","current"),"-run-native")
print(round(do.call(rbind,lapply(setNames(native,native),function(id) analyze(id)$detail)),3))
