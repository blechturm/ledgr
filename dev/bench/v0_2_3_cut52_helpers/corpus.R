# Cross-section at the pre-activation pin. Do not execute example bodies.
# Rscript --vanilla corpus.R <base checkout> <report.csv> <base|internal|public>
args <- commandArgs(TRUE)
root <- args[1]
mode <- match.arg(args[3], c("base","internal","public"))
library(ledgr)
paths <- c(list.files(file.path(root,"vignettes"),"[.]qmd$",full.names=TRUE),
           list.files(file.path(root,"tests/testthat"),"[.]R$",recursive=TRUE,full.names=TRUE),
           list.files(file.path(root,"dev/spikes/research_ux"),"[.]R$",recursive=TRUE,full.names=TRUE))
# Preserve line addresses. A closure outside the running example cannot
# prove the state of a factory or conditional attachment. Use the source's
# dplyr mask and explicit captured-value examples. Exercise live environments
# separately in the topic suite and the author / recipient probes.
scan_file <- function(file) {
  lines <- readLines(file,warn=FALSE,encoding="UTF-8")
  if (endsWith(file,".qmd")) {
    inside <- FALSE
    for (i in seq_along(lines)) {
      if (grepl("^ *```",lines[i])) {
        inside <- grepl("^ *```(\\{r([, }]|$)|r *$)",lines[i])
        lines[i] <- ""
      } else if (!inside || startsWith(lines[i],"{{< include ")) lines[i] <- ""
    }
  }
  top <- tryCatch(parse(text=lines,keep.source=TRUE),error=function(e) stop(file," ",conditionMessage(e)))
  tokens <- utils::getParseData(top)
  if (is.null(tokens)) return()
  starts <- tokens[tokens$token=="FUNCTION",]
  if (!nrow(starts)) return()
  local_env <- new.env(parent=globalenv())
  if (any(grepl("library[(]dplyr[)]",lines))) {
    masks <- new.env(parent=globalenv())
    for (name in getNamespaceExports("dplyr")) assign(name,getExportedValue("dplyr",name),masks)
    parent.env(local_env) <- masks
  }
  if (basename(file)=="reproducibility.qmd") local_env$captured_threshold <- 100
  rows <- lapply(seq_len(nrow(starts)),function(i) {
    token <- tokens[match(starts$parent[i],tokens$id),]
    src <- lines[token$line1:token$line2]
    src[length(src)] <- substr(src[length(src)],1,token$col2)
    src[1] <- substring(src[1],token$col1)
    parsed <- parse(text=src,keep.source=FALSE)
    stopifnot(length(parsed)==1L,identical(parsed[[1]][[1]],as.name("function")))
    fp <- names(parsed[[1]][[2]])
    if (!identical(fp,c("ctx","params")) && !identical(fp,"ctx")) return()
    fn <- eval(parsed[[1]],envir=local_env)
    if (length(fp)==1L) fn <- ledgr_signal_strategy(fn)
    report <- tryCatch({
      if (mode=="internal") {
        if (length(fp)==1L) fn <- eval(parsed[[1]],envir=local_env)
        ledgr:::ledgr_strategy_prepare_definition(fn)$preflight
      } else ledgr_strategy_preflight(fn)
    },error=function(e) list(tier=class(e)[1],reason=conditionMessage(e)))
    data.frame(file=substring(file,nchar(root)+2L),line=token$line1,column=token$col1,
               arity=length(fp),tier=report$tier,reason=report$reason)
  })
  do.call(rbind,rows)
}
results <- do.call(rbind,lapply(paths,scan_file))
stopifnot(is.data.frame(results),nrow(results)>500L)
print(table(sub("/.*","",results$file),results$tier))
write.csv(results,args[2],row.names=FALSE)
