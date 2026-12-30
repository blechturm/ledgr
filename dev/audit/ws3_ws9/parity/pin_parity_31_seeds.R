# Usage: Rscript --vanilla dev/audit/ws3_ws9/parity/pin_parity_31_seeds.R <pin|integrated> <library> <fresh prep31/2 directory>
# Regenerate only for verification. The gated record remains the sole pin source.
a <- commandArgs(TRUE)
arm <- a[1]; out <- a[3]; root <- "E:/ledgr-tmp/pin-port-all"
stopifnot(arm %in% c("pin","integrated"),startsWith(out,paste0(root,"/prep31/2/")),!dir.exists(out))
# Reuse comparison 3's installed-build checks, canonical keys and recipe loader.
src3 <- parse("dev/audit/ws3_ws9/parity/pin_direct_3_selection.R")
for (e in src3) {
  if(is.call(e) && identical(e[[1]],as.name("stopifnot")) && grepl("prep23/3",paste(deparse(e),collapse=" "))) next
  eval(e)
  if (exists("workload",inherits=FALSE)) break
}
stopifnot(startsWith(readLines(file.path(lib,if(arm=="pin") "LEDGR_INSTALLED_FROM_COMMIT" else "SOURCE_COMMIT.txt"))[1],sha[[arm]]))
ref <- file.path(root,"prep23/3",paste0(arm,"-full"))
scores <- read.csv(file.path(ref,"scores.csv"),colClasses="character",na.strings="<missing>")
if(arm=="pin") {
  data <- readRDS("../pin-outcomes-7f65733f/gate/s5_walk_forward_costs.rds")$walk_forward
  load_defs("dev/audit/ws3_ws9/parity/pin_capture_probe.R","table_digest")
  dig <- read.csv(file.path(ref,"recorded_digests.csv"))
  stopifnot(setequal(names(data),dig$table))
  dig$checked <- vapply(dig$table,function(t) table_digest(data[[t]],t),"")
  write(dig,"digest")
  stopifnot(all(dig$digest==dig$checked))
  scores <- data$wf_scores
}
work <- out
for (f in c("loop_parity","loop_workloads","loop_workloads_slice2","loop_workloads_slice5"))
  load_defs(file.path(src,"lean_core/parity",paste0(f,".R")),
    c("build","lw_witness_db","lw_snapshot","lw_bars","s2_chain","s5_walk_forward_costs"))
# Use the original public walk-forward call and permitted fold-list constructor.
# Drop collection of stores and all other outcomes. Check the original score keys.
b <- as.list(body(s5_walk_forward_costs))
at <- which(vapply(b,function(x) is.call(x) && identical(x[[2]],as.name("ids")),TRUE))
stopifnot(length(at)==1L)
body(s5_walk_forward_costs) <- as.call(c(b[seq_len(at-1L)],list(quote({
  on.exit(lapply(wf$test_runs,close),add=TRUE,after=FALSE)
  a0_canon(as.data.frame(wf$scores),"wf_scores",keys$wf_scores)
}))))
actual <- s5_walk_forward_costs()

key <- function(x) do.call(paste,c(unname(as.list(x[keys$wf_scores])),sep=";"))
stopifnot(nrow(scores)==54L,nrow(actual)==54L,!anyDuplicated(key(scores)),!anyDuplicated(key(actual)))
j <- match(key(scores),key(actual))
cols <- c("fold_seq","window","candidate_label","candidate_key","params_hash","feature_params_hash")
z <- data.frame(scores[cols],master_seed=3L,recorded=scores$execution_seed,regenerated=actual$execution_seed[j])
z$state <- ifelse(!is.na(j) & z$recorded==z$regenerated,"reproduced","not reproduced")
write(data.frame(z,metric=scores$metric_name),"fields")
if(any(z$state!="reproduced")) stop("Possible behavioural difference in ",arm," seeds")
if(arm=="pin") stopifnot(identical(table_digest(actual,"wf_scores"),table_digest(scores,"wf_scores")))
stopifnot(all(vapply(cols,function(k) all(scores[[k]]==actual[[k]][j]),TRUE)))
draws <- unique(z)
stopifnot(nrow(draws)==6, all(table(paste(z$fold_seq,z$window,z$candidate_key))==9))
write(draws,"draws")
write(data.frame(probe="seed + 1",detected=z$recorded[1]!=as.character(as.integer(z$regenerated[1])+1L)),"guard")
cat(arm,nrow(draws),"seeds,",nrow(z),"fields reproduced\n")
