# M4: run ledgr's floor checks against the minimum-environment library.
#
# Usage:
#   Rscript --vanilla dev/bench/v0_2_3_install_floor/run_floor_checks.R \
#     --lib=<restored library> \
#     --tarball=<ledgr_<version>.tar.gz built from the recorded checkout> \
#     --out=<fresh directory for this run's logs> [--root=<ledgr checkout>]
#
# Every child process sees only `lib` and the R base library: R_LIBS is the
# library, R_LIBS_USER and R_LIBS_SITE point at a directory that does not
# exist (R drops non-existent entries). Step 0 records the library paths a
# child actually resolves and fails if they differ from c(lib, .Library).
# Install and README steps run from the checkout root; R CMD check runs the
# whole suite on the tarball from `out`, so its .Rcheck stays there. Writes
# floor_checks.csv, floor_checks.log and one <step>.log per step into `out`;
# the historical records beside this script keep their original provenance.
# LDG-3462 replaced the retired fast-profile step with R CMD check.

args <- commandArgs(trailingOnly = TRUE)
value_arg <- function(name, default = NULL) {
  hit <- args[startsWith(args, paste0("--", name, "="))]
  if (length(hit) == 0L) default else sub(paste0("^--", name, "="), "", hit[[length(hit)]])
}
file_arg <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])
here <- normalizePath(dirname(file_arg), winslash = "/")
root <- normalizePath(
  value_arg("root", file.path(here, "..", "..", "..")),
  winslash = "/", mustWork = TRUE
)
lib <- normalizePath(value_arg("lib"), winslash = "/", mustWork = TRUE)
if (is.null(value_arg("tarball")) || is.null(value_arg("out"))) stop("--tarball= and --out= are required.")
tarball <- normalizePath(value_arg("tarball"), winslash = "/", mustWork = TRUE)
if (dir.exists(tarball)) stop("--tarball= must name a tarball file.")
out <- value_arg("out")
if (file.exists(out)) stop("Use a fresh output directory: ", out)
if (!dir.create(out, recursive = TRUE)) stop("Cannot create output directory: ", out)
out <- normalizePath(out, winslash = "/")
csv_path <- file.path(out, "floor_checks.csv")
log_path <- file.path(out, "floor_checks.log")

no_lib <- file.path(dirname(lib), "no-such-library")
if (dir.exists(no_lib)) stop("The placeholder library path must not exist: ", no_lib)
Sys.setenv(R_LIBS = lib, R_LIBS_USER = no_lib, R_LIBS_SITE = no_lib)
setwd(root)

r_bin <- file.path(R.home("bin"), "R")
rscript <- file.path(R.home("bin"), "Rscript")
probe <- tempfile(fileext = ".R")
writeLines("cat(normalizePath(.libPaths(), winslash = '/'), sep = '\\n')", probe)

steps <- list(
  list(step = "0_library_paths", cmd = rscript, args = c("--vanilla", shQuote(probe)),
       shown = "Rscript --vanilla <probe: cat(.libPaths())>"),
  list(step = "1_r_cmd_install", cmd = r_bin,
       args = c("CMD", "INSTALL", "--preclean", "-l", shQuote(lib), shQuote(tarball)),
       shown = sprintf("R CMD INSTALL --preclean -l %s %s", lib, tarball)),
  list(step = "2_r_cmd_check", cmd = r_bin, dir = out,
       args = c("CMD", "check", "--no-manual", "--no-build-vignettes", shQuote(tarball)),
       shown = sprintf("R CMD check --no-manual --no-build-vignettes %s", tarball)),
  list(step = "3_readme_cold_start", cmd = rscript,
       args = c("--vanilla", "tools/check-readme-example.R", shQuote(paste0("--archive=", tarball))),
       shown = paste0("Rscript --vanilla tools/check-readme-example.R --archive=", tarball))
)

log <- file(log_path, open = "w", encoding = "UTF-8")
header <- c(
  sprintf("M4 floor checks, %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  sprintf("R: %s on %s", R.version.string, utils::sessionInfo()$running),
  sprintf("root: %s (commit %s)", root,
          tryCatch(system2("git", c("-C", shQuote(root), "rev-parse", "HEAD"), stdout = TRUE),
                   error = function(e) NA_character_)),
  sprintf("tarball: %s (%d bytes, sha256 %s)", tarball, file.size(tarball),
          unname(tools::sha256sum(tarball))),
  sprintf("R_LIBS=%s R_LIBS_USER=%s R_LIBS_SITE=%s", lib, no_lib, no_lib),
  ""
)
writeLines(header, log)

rows <- list()
for (s in steps) {
  started <- proc.time()[[3L]]
  setwd(if (is.null(s$dir)) root else s$dir)
  out_lines <- suppressWarnings(system2(s$cmd, s$args, stdout = TRUE, stderr = TRUE))
  setwd(root)
  seconds <- proc.time()[[3L]] - started
  status <- attr(out_lines, "status")
  status <- if (is.null(status)) 0L else as.integer(status)
  note <- ""
  if (identical(s$step, "0_library_paths")) {
    expected <- normalizePath(c(lib, .Library), winslash = "/")
    if (!identical(trimws(out_lines), expected)) {
      status <- 1L
      note <- "library paths differ from c(lib, .Library)"
    } else {
      note <- paste(trimws(out_lines), collapse = " | ")
    }
  }
  section <- c(sprintf("== %s ==", s$step), sprintf("$ %s", s$shown),
               out_lines, sprintf("-- exit %d after %.1f s %s", status, seconds, note), "")
  writeLines(section, log)
  flush(log)
  writeLines(section, file.path(out, paste0(s$step, ".log")), useBytes = TRUE)
  rows[[length(rows) + 1L]] <- data.frame(
    step = s$step, command = s$shown, exit_code = status,
    seconds = round(seconds, 1), note = note, stringsAsFactors = FALSE
  )
  cat(sprintf("%s: exit %d (%.1f s) %s\n", s$step, status, seconds, note))
  if (status != 0L && s$step %in% c("0_library_paths", "1_r_cmd_install")) break
}
close(log)
result <- do.call(rbind, rows)
utils::write.csv(result, csv_path, row.names = FALSE)
if (any(result$exit_code != 0L) || nrow(result) < length(steps)) {
  cat("FLOOR_CHECKS_FAIL\n")
  quit(save = "no", status = 1L)
}
cat("FLOOR_CHECKS_OK\n")
