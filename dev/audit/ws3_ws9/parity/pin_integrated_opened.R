# Usage: Rscript --vanilla pin_integrated_opened.R <lib-5bec69a3> <root> <records> <fresh-out> <four-workloads>
# Reuse the port and capture scripts. Read the other three exported projections
# while the newly available handle is open, including the typed reconciliation.
here22 <- file.path(commandArgs(TRUE)[2],"dev/audit/ws3_ws9/parity")
launcher <- readLines(file.path(here22,"pin_integrated_run.R"))
launcher <- sub("params22 <- commandArgs(TRUE)",
                'params22 <- c("pin_port_capture",commandArgs(TRUE))',launcher,fixed=TRUE)
eval(base::parse(text=launcher[seq_len(which(launcher=="src22 <- readLines(file22)"))]))
stopifnot(!dir.exists(params22[5]),startsWith(params22[5],paste0(dir22,"/")))
src22 <- sub("list(run_id = rid, completion = unclass(summary(bt, what = \"completion\")))",
  'list(run_id = rid, completion = unclass(summary(bt, what = "completion")),
    reconciliation = as.data.frame(ledgr_results(bt,"reconciliation")),
    returns = as.data.frame(ledgr_results(bt,"returns")),
    availability = as.data.frame(ledgr_results(bt,"availability")))',src22,fixed=TRUE)
eval(base::parse(text=src22),globalenv())
