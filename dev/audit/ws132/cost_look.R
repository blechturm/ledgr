# Preparation look at the cost of LDG-3458 on the registered Cut 43 cells:
# one registered cell, called once in this fresh process on one installed
# build, with the protocol's own workload and its validation watch. Shared
# machine, no power plan: this is not gate evidence. The gate evidence is the
# Cut 43 window on the joint candidate.
#
# Usage: Rscript dev/audit/ws132/cost_look.R <ledgr library> <registry csv> <out dir>
#          --protocol=<protocol folder> --cell=<cell> --arm=<label> --slot=<name>
#
# <registry csv> is the private local registry row of the store built by that
# build (schema, fixture, path, id, root, universe, source). The slot's
# sidecar of measures is written to <out dir>/<slot>.csv; the working copy of
# the store goes below <out dir> and is removed.
a <- commandArgs(trailingOnly = TRUE)
opt <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), a, value = TRUE))
lib <- normalizePath(a[[1L]], winslash = "/")
dir.create(a[[3L]], recursive = TRUE, showWarnings = FALSE)
out <- normalizePath(a[[3L]], winslash = "/", mustWork = TRUE)
Sys.setenv(CUT43_INPUTS = normalizePath(a[[2L]], winslash = "/", mustWork = TRUE), CUT43_OBSERVATIONS = out)
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
protocol <- normalizePath(opt("protocol"), winslash = "/", mustWork = TRUE)
source(file.path(protocol, "workloads.R"))
matrix <- utils::read.csv(file.path(protocol, "matrix.csv"), stringsAsFactors = FALSE)
row <- matrix[matrix$cell == opt("cell"), , drop = FALSE]
stopifnot(nrow(row) == 1L)
pairs <- strsplit(strsplit(row$args, ";", fixed = TRUE)[[1L]], "=", fixed = TRUE)
args <- stats::setNames(lapply(pairs, `[[`, 2L), vapply(pairs, `[[`, "", 1L))
work <- file.path(out, paste0("work-", opt("slot")))
dir.create(work)
on.exit(unlink(work, recursive = TRUE), add = TRUE)
result <- get(row$workload)(args, work)
cat(sprintf("%s | %s | build %s | %s = %.3f s | work %s\n", opt("slot"), opt("cell"),
  substr(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]], 1L, 8L),
  names(result$seconds), result$seconds, result$work))
