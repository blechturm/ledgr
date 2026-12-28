# Launch site_parts.R in a child R whose temp directory is on the same drive
# as the staged tree (Quarto joins the two paths). Usage:
#   Rscript site_parts_launch.R <staged package dir>
stage <- commandArgs(TRUE)[[1]]
tmp <- file.path(dirname(stage), "parts-tmp")
dir.create(tmp, showWarnings = FALSE)
rs <- file.path(R.home("bin"), "Rscript.exe")
# system2(env =) does not reach a Windows child; set the variables here so the
# child inherits them when it starts.
Sys.setenv(TMPDIR = tmp, TMP = tmp, TEMP = tmp)
status <- system2(rs, c(shQuote("E:/ledgr-tmp/c58/tools/site_parts.R", type = "cmd"), shQuote(stage, type = "cmd")))
cat("child exit=", status, "\n", sep = "")
