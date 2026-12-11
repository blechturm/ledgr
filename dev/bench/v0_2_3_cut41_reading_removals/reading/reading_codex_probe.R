Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
suppressPackageStartupMessages(library(ledgr, lib.loc = "C:/Users/maxth/ledgr-wt/quiet-shared/lib-cand40-5811b926"))
options(ledgr.debug = FALSE)
invisible(compiler::enableJIT(0))
ns <- asNamespace("ledgr")
root <- "C:/Users/maxth/ledgr-wt/reading-pass"
outdir <- "C:/Users/maxth/ledgr-wt/quiet-shared/reviews"
getf <- function(n) get(n, ns)
source(file.path(root, "dev/spikes/r_floor/fixture.R"))
.reading_counts <- new.env(parent = emptyenv())
count <- function(key, n = 1) .reading_counts[[key]] <- (.reading_counts[[key]] %||% 0) + n
`%||%` <- function(a,b) if (is.null(a)) b else a
# Instrument local closures in the installed envelope's body, in this process only.
hooks <- list(
 tick = quote(.GlobalEnv$count("tick")),
 loop_expand = quote({.GlobalEnv$count("expand"); .GlobalEnv$count("expand_pulses", b-a+1L)}),
 loop_explicit_block = quote({.GlobalEnv$count("explicit_blocks"); if (!length(parts)) .GlobalEnv$count("empty_explicit_blocks")}),
 loop_keep = quote({.GlobalEnv$count("keep_blocks"); .GlobalEnv$count("keep_input_rows",length(block$diagnostic_seq))}),
 loop_add_decisions = quote(.GlobalEnv$count("decision_rows", length(k))),
 loop_add_sizing = quote(.GlobalEnv$count("sizing_rows", m)))
rewrite <- function(x) {
 if (!is.call(x)) return(x)
 if (identical(x[[1]], as.name("<-")) && is.symbol(x[[2]]) &&
     is.call(x[[3]]) && identical(x[[3]][[1]], as.name("function"))) {
   key <- as.character(x[[2]])
   if (key %in% names(hooks)) {
     old <- x[[3]][[3]]
     x[[3]][[3]] <- as.call(c(list(as.name("{"), hooks[[key]]), as.list(old)[-1]))
   }
 }
 if (length(x)>1L) for (j in seq.int(2L,length(x))) {
   if (!identical(x[[j]], quote(expr=))) x[j] <- list(rewrite(x[[j]]))
 }
 x
}
if (!("--alloc-only" %in% commandArgs(TRUE))) {
newcode <- getf("ledgr_fold_envelope_compile")(rewrite(body(getf("ledgr_fold_envelope_plain"))))
unlockBinding("ledgr_fold_envelope_code", ns)
assign("ledgr_fold_envelope_code", newcode, ns)
lockBinding("ledgr_fold_envelope_code", ns)
trace("ledgr_lot_general", where=ns, print=FALSE, tracer=quote({
 .GlobalEnv$count("lot_general"); .GlobalEnv$count("lot_general_rows", length(input$pos))
}))
trace("ledgr_cash_scan", where=ns, print=FALSE, tracer=quote({
 .GlobalEnv$count("cash_scan"); .GlobalEnv$count("cash_scan_rows", length(effects))
}))
trace("ledgr_target_size", where=ns, print=FALSE, tracer=quote(.GlobalEnv$count("target_size")))
trace("ledgr_facts_moves", where=ns, print=FALSE, tracer=quote({
 .GlobalEnv$count("facts_moves"); .GlobalEnv$count("facts_moves_rows", length(fr)+length(t))
}))
fx <- r_floor_fixture(10L, 40L)
db <- file.path(outdir, "reading_codex_fixture2.duckdb")
snap <- ledgr_snapshot_from_df(fx$bars, db_path=db, snapshot_id="reading_codex", price_basis="split_adjusted")
strategy <- function(ctx, params) ledgr_target_rebalance(ctx, weights=stats::setNames(rep(0.05,length(ctx$universe)),ctx$universe))
environment(strategy) <- ns
ex <- ledgr_experiment(snap, strategy, opening=ledgr_opening(1e6), cost_model=ledgr_cost_zero())
for (kind in c("run", "sweep")) {
 rm(list=ls(.reading_counts), envir=.reading_counts)
 if(kind=="run") { bt<-ledgr_run(ex, run_id="reading_codex_run", seed=42L); close(bt) }
 else z<-ledgr_sweep(ex, data.frame(unused=1), workers=1L, stop_on_error=TRUE, seed=42L)
 cat("FIXTURE", kind, paste(names(as.list(.reading_counts)),unlist(as.list(.reading_counts)),sep="=",collapse=" "),"\n")
}
ledgr_snapshot_close(snap)
# Local function clones and expression probes. No package file or installed file is changed.
for (name in c("ledgr_lot_general","ledgr_cash_scan","ledgr_target_size","ledgr_facts_moves")) untrace(name, where=ns)
}
measure_alloc <- function(label, f) {
 for (i in 1:5) invisible(f())
 invisible(gc())
 path <- file.path(outdir, "reading_codex_alloc.tmp")
 Rprofmem(path, threshold=0)
 ans <- f()
 Rprofmem(NULL)
 ln <- readLines(path, warn=FALSE)
 bytes <- suppressWarnings(as.numeric(sub(" .*", "", ln)))
 cat("ALLOC",label,"events",sum(!is.na(bytes)),"bytes",sum(bytes,na.rm=TRUE),"\n")
 invisible(ans)
}
ids <- sprintf("P%02d",1:10)
pos <- rep(1,10)
ctx <- list(universe=ids, equity=1e6, member=rep(TRUE,10), buyable=rep(TRUE,10),
 position=stats::setNames(pos,ids), holding_value=stats::setNames(pos*100,ids), close=stats::setNames(rep(100,10),ids))
measure_alloc("dead_helper_initializers_10",function() {explicit_keep<-character();logical_keep<-rep(FALSE,10);exits<-rep(FALSE,10);NULL})
measure_alloc("duplicate_anyDuplicated_10",function(){anyDuplicated(ids);anyDuplicated(character());NULL})
measure_alloc("overwritten_origin_10",function(){paste0("ledgr_target_","rebalance");getf("ledgr_strategy_type_origin")("ledgr_target_rebalance");NULL})
sourcefacts <- list(context_pos=1:10,position=pos,entry_bar=rep(1L,10),exit_bar=rep(NA_integer_,10),
 unknown_basis=rep(FALSE,10),cost_basis=rep(100,10),bar_axis=.POSIXct((1:40)*86400,tz="UTC"),current_bar=40L)
measure_alloc("unused_entry_price_anchors_10",function(){entry_bar<-sourcefacts$entry_bar[1:10];exit_bar<-sourcefacts$exit_bar[1:10];known_entry<-rep(TRUE,10)&!is.na(entry_bar);known_exit<-!is.na(exit_bar);NULL})
field <- getf("ledgr_position_fact_field")
stopifnot(length(field(sourcefacts,"entry_price"))==10L)
axis <- ids
source_position <- c(NA_integer_, rep(1L,9))
age <- stats::setNames(as.integer(2L-source_position),axis)
measure_alloc("redundant_age_NA_write_10",function(){v<-age;v[is.na(source_position)]<-NA_integer_;v})
measure_alloc("empty_schema_names",function() names(getf("ledgr_availability_diagnostic_columns")(0L)))
measure_alloc("implicit_full_subset_100",function(){x<-getf("ledgr_diagnostic_implicit_columns")(100L);invisible(lapply(x,`[`,seq_len(100L)))})
measure_alloc("implicit_no_subset_100",function() getf("ledgr_diagnostic_implicit_columns")(100L))
# Build a valid one-row corporate-action source with only synthetic IDs.
spec <- formals(getf("ledgr_corporate_action_plan"))
# The subset cost scales with columns; use the actual prepared source schema read from code.
fact_names <- c("fact_id","parent_instrument_id","subtype","complete","knowledge_time","entitlement_time","effective_time",
 "gross_cash_validated","gross_cash_per_parent_unit","recipient_instrument_id","recipient_quantity_per_parent_unit")
rows <- as.data.frame(stats::setNames(rep(list(rep(1,10)),length(fact_names)),fact_names))
measure_alloc("corporate_source_frame_11_columns_1_row",function() rows[1L,,drop=FALSE])
measure_alloc("corporate_source_needed_3_columns_1_row",function() list(rows$fact_id[1L],rows$parent_instrument_id[1L],rows$gross_cash_per_parent_unit[1L]))
measure_alloc("accounting_defaults_10",function() getf("ledgr_accounting_empty_columns")(10L))
measure_alloc("writer_final_reset_100",function(){getf("ledgr_availability_diagnostic_columns")(100L);getf("ledgr_diagnostic_implicit_columns")(100L)})
# Debug-only tail witness currently retains an otherwise unnecessary reference.
general <- getf("ledgr_lot_general")
lean <- general
bb <- as.list(body(lean)); at <- which(vapply(bb,function(z) identical(z,quote(tail_before_append <- tail)),logical(1)))
stopifnot(length(at)==1L)
bb[[at]] <- quote(if (debug) tail_before_append <- tail)
body(lean) <- as.call(bb)
lean <- compiler::cmpfun(lean)
book <- getf("ledgr_lot_book")(100L)
input <- getf("ledgr_lot_input")(1L,1:100,rep(1L,100),rep(1,100),rep(100,100))
stopifnot(identical(general(book,input),lean(book,input)))
measure_alloc("general_tail_witness_100",function() general(book,input))
measure_alloc("general_without_production_tail_witness_100",function() lean(book,input))
# Cash order is identical; only the unused prefix is omitted in this expression probe.
cash_last <- function(cash,effects){cash<-as.numeric(cash);for(i in seq_along(effects))cash<-cash+effects[[i]];cash}
effects <- rep(-1.25,100)
stopifnot(identical(tail(getf("ledgr_cash_scan")(1e6,effects),1L)[[1]],cash_last(1e6,effects)))
measure_alloc("cash_prefix_100",function() getf("ledgr_cash_scan")(1e6,effects))
measure_alloc("cash_last_100",function() cash_last(1e6,effects))
# Larger expression fixtures expose vector payload allocations Rprofmem does not
# report for pool-sized vectors. These are counts, not timing gates.
ids100 <- sprintf("P%03d",1:100)
measure_alloc("dead_helper_initializers_100",function(){explicit_keep<-character();logical_keep<-rep(FALSE,100);exits<-rep(FALSE,100);NULL})
sourcefacts100 <- list(entry_bar=rep(1L,100),exit_bar=rep(NA_integer_,100))
measure_alloc("unused_entry_price_anchors_100",function(){entry_bar<-sourcefacts100$entry_bar[1:100];exit_bar<-sourcefacts100$exit_bar[1:100];known_entry<-rep(TRUE,100)&!is.na(entry_bar);known_exit<-!is.na(exit_bar);NULL})
exitfacts100 <- list(context_pos=1:100,position=rep(1,100),entry_bar=rep(1L,100),exit_bar=rep(NA_integer_,100),
 unknown_basis=rep(FALSE,100),cost_basis=rep(100,100),bar_axis=.POSIXct((1:40)*86400,tz="UTC"),current_bar=40L)
stopifnot(length(field(exitfacts100,"exit_at"))==100L,length(field(exitfacts100,"bars_since_exit"))==100L)
measure_alloc("unused_exit_fact_preparation_100",function(){position<-exitfacts100$position[1:100];held<-abs(position)>1e-12;entry_bar<-exitfacts100$entry_bar[1:100];known_entry<-held&!is.na(entry_bar);NULL})
source_position100 <- c(NA_integer_,rep(1L,99)); age100<-stats::setNames(as.integer(2L-source_position100),ids100)
measure_alloc("redundant_age_NA_write_100",function(){v<-age100;v[is.na(source_position100)]<-NA_integer_;v})
rows100 <- as.data.frame(stats::setNames(rep(list(rep(1,100)),length(fact_names)),fact_names))
measure_alloc("corporate_source_frame_11_columns_100_rows",function() rows100[1:100,,drop=FALSE])
measure_alloc("corporate_source_needed_3_columns_100_rows",function() list(rows100$fact_id[1:100],rows100$parent_instrument_id[1:100],rows100$gross_cash_per_parent_unit[1:100]))
measure_alloc("unused_accounting_fill_defaults_100",function(){ x<-getf("ledgr_accounting_empty_columns")(100L); x[c("event_id","run_id","ts_utc","event_type","instrument_id","side","qty","price","fee","event_seq","cash_delta","position_delta")] })
measure_alloc("unused_lot_position_before_100",function() rep_len(NA_real_,100L))
measure_alloc("diagnostic_reorder_list_22",function(){x<-getf("ledgr_availability_diagnostic_columns")(100L);x[names(x)]})
measure_alloc("diagnostic_without_reorder_22",function() getf("ledgr_availability_diagnostic_columns")(100L))
measure_alloc("durable_keep_all_100",function(){x<-getf("ledgr_availability_diagnostic_columns")(100L);k<-rep(TRUE,100L);lapply(x,function(v)v[k])})
# Compare only default allocation, keeping the original expressions and types.
defaults <- getf("ledgr_accounting_empty_columns")
skipped <- defaults
dfbody <- body(skipped)
last <- length(dfbody)
lv <- dfbody[[last]]
overwrite <- c("event_id","run_id","ts_utc","event_type","instrument_id","side","qty","price","fee","event_seq","cash_delta","position_delta")
lv <- as.call(c(list(lv[[1L]]),as.list(lv)[-1L][!names(as.list(lv)[-1L]) %in% overwrite]))
dfbody[[last]] <- lv
body(skipped) <- dfbody
skipped <- compiler::cmpfun(skipped)
measure_alloc("all_accounting_defaults_100",function() defaults(100L))
measure_alloc("only_unsupplied_fill_defaults_100",function() skipped(100L))
implicit100 <- getf("ledgr_diagnostic_implicit_columns")(100L)
measure_alloc("implicit_subset_only_100",function(){x<-implicit100;invisible(lapply(x,`[`,seq_len(100L)))})
explicit100 <- getf("ledgr_availability_diagnostic_columns")(100L)
measure_alloc("durable_keep_subset_only_100",function(){k<-rep(TRUE,100L);lapply(explicit100,function(v)v[k])})
measure_alloc("reorder_only_22",function() explicit100[names(explicit100)])
fs<-new.env(parent=emptyenv());fs$mv<-list(pulse=integer(),pos=integer(),net=numeric())
fl<-list(pulse=rep(1:40,length.out=369L),pos=rep(1:10,length.out=369L),net_after=rep(1,369L))
measure_alloc("memory_position_moves_369",function() getf("ledgr_facts_moves")(fs,fl,seq_len(369L),integer(),1L))
stopifnot(identical(rep_len(defaults(0L)$ts_utc,100L),defaults(100L)$ts_utc))
# Exact public boundary checks remain; only the internal repeated checks are priced.
steps<-rep(list(list(long_only=FALSE,max_weight=0.1)),3)
stopifnot(length(getf("ledgr_apply_risk_plan")(rep(1,100),steps,1e6,rep(100,100),ids100))==100)
bench <- function(label, f, reps=5000L) {
 for(i in 1:5) invisible(f())
 start<-proc.time()[[3L]]
 for(i in seq_len(reps)) invisible(f())
 cat("EXPR",label,"reps",reps,"elapsed_ms",1000*(proc.time()[[3L]]-start),"\n")
}
bench("rank_argument_list_vapply",function() sum(!vapply(list(10L,NULL),is.null,logical(1)))!=1L)
bench("rank_argument_direct",function() identical(is.null(10L),is.null(NULL)))
bench("duplicate_anyDuplicated_100",function(){anyDuplicated(ids100);anyDuplicated(character());NULL})
bench("origin_created_then_replaced",function(){paste0("ledgr_target_","rebalance");getf("ledgr_strategy_type_origin")("ledgr_target_rebalance");NULL})
bench("cash_prefix_100",function() getf("ledgr_cash_scan")(1e6,effects),1000L)
bench("cash_last_100",function() cash_last(1e6,effects),1000L)
