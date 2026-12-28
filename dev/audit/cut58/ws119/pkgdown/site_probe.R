# Full site build of an already staged tree with downlit::highlight wrapped
# to print the text it fails on. Usage: site_probe.R <staged package dir>
stage <- commandArgs(TRUE)[[1]]
tmp <- file.path(dirname(stage), "probe-tmp")
dir.create(tmp, showWarnings = FALSE)
Sys.setenv(TMPDIR = tmp, TMP = tmp, TEMP = tmp)
fn <- downlit::highlight
wrapped <- function(text, ...) {
  tryCatch(fn(text, ...), error = function(e) {
    cat("FAILED TEXT >>>\n", text, "\n<<< ", conditionMessage(e), "\n", sep = "")
    stop(e)
  })
}
utils::assignInNamespace("highlight", wrapped, "downlit")
setwd(stage)
res <- tryCatch({
  sys.source(file.path(stage, "dev", "build-site.R"), envir = new.env(parent = globalenv()))
  "ok"
}, error = function(e) paste("error:", conditionMessage(e)))
cat("site status=", res, "\n", sep = "")
