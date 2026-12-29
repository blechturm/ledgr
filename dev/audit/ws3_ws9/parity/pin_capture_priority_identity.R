# Usage: Rscript --vanilla pin_capture_priority_identity.R <library> <recipes> <fresh-out> <old|new>
# Original public constructor inputs, in separate sessions for the two builds.
a <- commandArgs(TRUE)
stopifnot(length(a) == 4L, a[[4L]] %in% c("old", "new"), !dir.exists(a[[3L]]))
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/")
support <- dirname(script)
lib <- normalizePath(a[[1L]], winslash = "/")
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"), paste0(lib, "/ledgr")))
repo <- normalizePath(a[[2L]], winslash = "/")
here <- file.path(repo, "dev/lean_core/parity")
out <- a[[3L]]
stopifnot(startsWith(out, "E:/ledgr-tmp/pin-port-all/"))
dir.create(out, recursive = TRUE); work <- out
ns <- asNamespace("ledgr"); loop_reach <- list()
source(file.path(repo, "dev/bench/v0_2_3_output_freeze/lib.R"))
source(file.path(here, "loop_workloads_features.R"))
if (a[[4L]] == "new") {
  # Adapt only this ordinary fixture helper's bundle expansion. All feature
  # declarations and callback bodies remain the recording commit's inputs.
  public_bundle <- function(bundle) unname(ledgr_feature_map(bundle)$indicators)
  public_expansion <- function(x) {
    if (!is.call(x)) return(x)
    if (identical(x[[1L]], quote(ns$ledgr_indicator_bundle_indicators))) x[[1L]] <- as.name("public_bundle")
    for (j in seq_along(x)) if (!identical(x[[j]], quote(expr = ))) x[j] <- list(public_expansion(x[[j]]))
    x
  }
  body(fx_e2e_features) <- public_expansion(body(fx_e2e_features))
}
for (expr in parse(file.path(support, "pin_capture_priority_probe.R"), keep.source = FALSE)) {
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("feature_setup"))) eval(expr)
}
for (id in c("fe_bar_native", "fe_declared")) {
  fx <- feature_setup(id)
  grid <- fe_grid()
  pre <- ledgr_precompute_features(fx$exp, grid)
  tabs <- list()
  for (route in c("implicit", "reuse")) {
    sw <- if (route == "implicit") ledgr_sweep(fx$exp, grid, seed = 3L, workers = 1L, retain = a0_retain()) else
      ledgr_sweep(fx$exp, grid, seed = 3L, workers = 1L, precomputed_features = pre, retain = a0_retain())
    tabs[[route]] <- a0_sweep_tables(sw)
  }
  jsonlite::write_json(tabs, file.path(out, paste0(id, "_identity.json")), dataframe = "rows",
    auto_unbox = TRUE, na = "null", null = "null", digits = NA)
  ledgr_snapshot_close(fx$snapshot)
  cat(id, a[[4L]], "identity generated through public precompute/sweep\n")
}
