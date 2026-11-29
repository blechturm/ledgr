# LDG-3292 item 6, preparation family: the pin's live parts of the recorded
# preparation captures, taken on the pin library in its own process. The
# captures (recorder/run.R on pin 7f65733f, Cut 27 close) freeze the pin's
# boundary inputs and outputs; two checks of prep_parity.R evaluated the pin
# live instead, and the switched package cannot do that for the pin:
# - the fold reader's view(p)$cutoff_col for every pulse (a closure of the
#   pin's reader output, evaluated here in the pin's namespace);
# - the duplicate-bar refusal: the pin's ledgr_history_substrate() on the
#   captured long frame with every row twice.
#
#   Rscript i6_prep_pin.R --lib=<pin library> --captures=<rds,...> --out=<dir>
#
# Writes <out>/<capture>_pinlive.rds: list(views = list(<reader record> =
# list of each pulse's cutoff_col), duplicate = list(class, message), origin,
# debug).
local({
  argv <- commandArgs(TRUE)
  a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  assign("pp", list(lib = normalizePath(a("lib"), winslash = "/", mustWork = TRUE),
                    captures = strsplit(a("captures"), ",")[[1L]], out = a("out")), globalenv())
})
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
.libPaths(c(pp$lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(pp$lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
cat("pin:", origin, "\n")
for (f in c("capture.R", "compare.R", "replay.R")) sys.source(file.path(here, "..", "recorder", f), envir = globalenv())
dir.create(pp$out, recursive = TRUE, showWarnings = FALSE)
refusal <- function(expr) tryCatch({ expr; "no refusal" }, error = function(e) list(class = class(e), message = conditionMessage(e)))
for (path in pp$captures) {
  t0 <- proc.time()[["elapsed"]]
  cap <- lc_read_capture(path)
  recs <- split(seq_along(cap$records), vapply(cap$records, `[[`, "", "boundary"))
  input <- function(i) lc_part(lc_thaw(cap$records[[i]]$input, cap$store), "arg:")
  output <- function(i) lc_thaw(cap$records[[i]]$output, cap$store)$value
  views <- list()
  for (i in recs$reader) {
    r <- output(i)
    views[[as.character(i)]] <- lapply(seq_along(r$pulse_columns), function(p) r$view(p)$cutoff_col)
  }
  s <- input(recs$substrate[[1L]])
  pin_frame <- output(recs$hydrate[[1L]])
  dup <- refusal(do.call(get("ledgr_history_substrate", envir = ns), c(list(bars = rbind(pin_frame, pin_frame)), s[setdiff(names(s), "bars")])))
  saveRDS(list(views = views, duplicate = dup, origin = origin, debug = isTRUE(get0(".ledgr_debug", envir = ns, ifnotfound = FALSE))),
          file.path(pp$out, paste0(sub("[.]rds$", "", basename(path)), "_pinlive.rds")))
  cat(sprintf("%s: %d reader record(s), duplicate refusal %s, %.0f s\n", basename(path), length(views),
              if (is.list(dup)) dup$class[[1L]] else dup, proc.time()[["elapsed"]] - t0))
  rm(cap); invisible(gc())
}
cat("PIN LIVE DONE\n")
