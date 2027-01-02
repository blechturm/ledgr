# Entry for the night sheet. The sheet runner starts only the fixed Rscript
# executable with an existing script, so the Python tool is called from here.
#   Rscript observe.R mkdir <new folder> [...]
#   Rscript observe.R run|check|aggregate <arguments of observe.py>
# The tool's exit status is passed through unchanged; its one console line
# goes to this process's console. Nothing else is done here.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) >= 2L)
if (identical(args[[1L]], "mkdir")) {
  for (p in args[-1L]) {
    if (file.exists(p)) stop("Folder exists")
    if (!dir.create(p, recursive = TRUE)) stop("Folder not created")
  }
  quit(save = "no", status = 0L)
}
tool <- "dev/audit/ws3_ws9/night/observe/observe.py"
stopifnot(args[[1L]] %in% c("run", "check", "aggregate"), file.exists(tool))
python <- Sys.which("python")
if (!nzchar(python)) stop("python does not resolve")
res <- processx::run(python, c("-B", tool, args), error_on_status = FALSE, stdout = "", stderr = "")
quit(save = "no", status = res$status)
