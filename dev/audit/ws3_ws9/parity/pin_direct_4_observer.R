# Usage: sourced by pin_direct_4_workers.R on the two mirai daemons only.
# Read local values when the product itself reaches each seat. No ledgr helper
# is invoked here. Do not change the sink's keep predicate or its buffers.
install_observer <- function(dest, marker) {
  ns <- asNamespace("ledgr")
  stopifnot(startsWith(readLines(file.path(dirname(getNamespaceInfo(ns,"path")),"SOURCE_COMMIT.txt"))[1],marker))
  obs <- new.env(parent=emptyenv())
  obs$start <- function() {
    obs$blocks <- list()
    obs$decisions <- list()
    obs$lots <- list()
    obs$balances <- list()
  }
  obs$pulse <- function(frames) {
    for (f in rev(frames)) {
      if (!exists("recon",f,inherits=FALSE) || !exists("v2",f,inherits=FALSE)) next
      i <- f$i
      b <- get("book",f)
      ids <- get("ids",f)
      # Copy live FIFO slots in their stored order (R/lot-accounting.R).
      count <- pmax(0L,b$tail-b$head+1L)
      owner <- rep.int(seq_along(ids),count)
      slots <- b$offset[owner]+b$head[owner]+sequence(count)-1L
      obs$balances[[i]] <- data.frame(pulse=i,instrument_id=ids,position=b$net_by_inst,
        cost_basis=b$cost_basis_by_inst,live_lots=count)
      if(length(slots)) obs$lots[[length(obs$lots)+1L]] <- data.frame(pulse=i,
        instrument_id=ids[owner],fifo=sequence(count),qty=b$lot_qty[slots],price=b$lot_price[slots])
      if (length(f$decision_ids)) {
        marks <- f$v2$fields
        if (is.null(marks)) marks <- get("ledgr_marks_current", f)
        obs$decisions[[i]] <- data.frame(pulse=i,ts_utc=get("live",f)$cur_ts,
          instrument_id=f$decision_ids,mark=f$close,position_before=f$v2$pos_start,
          position_after=f$decision_pos,target_before_risk=f$sq,target_after_risk=f$tq,
          mark_source=marks$source,
          mark_age=marks$age)
      }
      break
    }
    invisible(NULL)
  }
  obs$block <- function(x) {
    if (!is.data.frame(x) && length(x$diagnostic_seq))
      obs$blocks[[length(obs$blocks)+1L]] <- x
    invisible(NULL)
  }
  obs$end <- function(f) {
    if(!exists("fold_result",f,inherits=FALSE) || !exists("summary",f,inherits=FALSE)) return(invisible(NULL))
    buf <- environment(f$output_handler$events)$state
    events <- lapply(as.list(buf$event_cols),function(v) v[seq_len(buf$event_count)])
    item <- list(pid=Sys.getpid(),candidate_row=f$candidate_row,candidate_id=f$candidate_id,
      events=events, fills=as.data.frame(f$summary$fills),equity=as.data.frame(f$summary$equity),
      balances=do.call(rbind,obs$balances),lots=do.call(rbind,obs$lots),
      decisions=do.call(rbind,obs$decisions),blocks=obs$blocks)
    file <- file.path(dest,paste0("candidate-",f$candidate_row,".rds"))
    stopifnot(!file.exists(file))
    saveRDS(item,file)
    invisible(NULL)
  }
  options(ws.worker.observe=obs)
  trace("ledgr_sweep_run_candidate",where=ns,print=FALSE,
    tracer=quote(getOption("ws.worker.observe")$start()),
    exit=quote(getOption("ws.worker.observe")$end(environment())))
  trace("ledgr_fold_reconciliation_check",where=ns,print=FALSE,
    tracer=quote(getOption("ws.worker.observe")$pulse(sys.frames())))
  trace("ledgr_memory_diagnostic_keep",where=ns,print=FALSE,
    tracer=quote(getOption("ws.worker.observe")$block(diagnostics)))
  Sys.getpid()
}
