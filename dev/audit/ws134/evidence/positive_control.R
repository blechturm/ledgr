# LDG-3462 positive control. Sources the production check_terminal() and
# compares (a) an in-memory copy of the immutable expected.json payload with
# the original, requiring zero errors, and (b) a separate copy in which only
# the trailing price of the T10 DISPOSITION ledger entry
# (outputs.events[[404L]]) changes from 0 to 1, requiring the oracle-mismatch
# result. It also runs the fixture's new field-level diff on (b), and shows
# that the legacy --accept target still refuses on this pin. No build, no
# fixture run.
#
# Usage: Rscript positive_control.R <worktree>

repo <- normalizePath(commandArgs(TRUE)[[1L]], winslash = "/")
script <- file.path(repo, "dev/bench/v0_2_2_long_window_regression")
env <- new.env()
source(file.path(script, "terminal_build.R"), local = env)
source(file.path(script, "check_terminal_record.R"), local = env)
pin_path <- file.path(script, env$terminal_pin)
say <- function(...) cat(..., "\n", sep = "")

say("pin: ", env$terminal_dir, "/", env$terminal_pin)
say("pin blob (HEAD): ", env$terminal_git(repo, "rev-parse", paste0("HEAD:", env$terminal_dir, "/", env$terminal_pin)))
say("pin blob (working file, before): ", env$terminal_git(repo, "hash-object", pin_path))

expected <- jsonlite::read_json(pin_path)
copy <- expected
clean <- env$check_terminal(copy, expected)
say("(a) matching copy: ", length(clean), " errors", if (length(clean)) paste0(": ", paste(clean, collapse = "; ")))

bad <- expected
price <- bad$outputs$events[[404L]]
stopifnot(startsWith(price, "DISPOSITION|T10|"), endsWith(price, "|0"))
bad$outputs$events[[404L]] <- sub("0$", "1", price)
say("(b) events[[404]] ", price, " -> ", bad$outputs$events[[404L]])
changed <- which(!mapply(identical, bad$outputs$events, expected$outputs$events))
say("(b) changed event positions: ", paste(changed, collapse = ","),
    "; all other payload parts identical: ",
    identical(bad[c("snapshot", "native_identities")], expected[c("snapshot", "native_identities")]) &&
      identical(bad$outputs[names(bad$outputs) != "events"], expected$outputs[names(expected$outputs) != "events"]))
mutated <- env$check_terminal(bad, expected)
say("(b) T10 price mutation: ", length(mutated), " errors: ", paste(mutated, collapse = "; "))

# The fixture's field-level diff, taken from terminal_release.R itself.
exprs <- parse(file.path(script, "terminal_release.R"), keep.source = FALSE)
wanted <- c("report_absent", "report_kind", "report_text", "report_keys", "report_diff", "report_shape",
            "report_identity")
fx <- new.env(parent = globalenv())
for (e in exprs) {
  if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.name(e[[2L]]) && as.character(e[[2L]]) %in% wanted) {
    eval(e, fx)
  }
}
stopifnot(all(wanted %in% ls(fx)))
d_clean <- fx$report_diff(env$terminal_payload(copy), env$terminal_payload(expected))
d_bad <- fx$report_diff(env$terminal_payload(expected), env$terminal_payload(bad))
say("(a) field-level diff rows: ", if (is.null(d_clean)) 0L else nrow(d_clean))
say("(b) field-level diff rows: ", nrow(d_bad))
print(d_bad, right = FALSE)
say("normalized schema identical on (b): ", identical(fx$report_shape(expected$outputs), fx$report_shape(bad$outputs)))
idt <- fx$report_identity(expected$native_identities, bad$native_identities)
say("identity fields table on (b): ", nrow(idt), " rows, all equal: ", all(idt$equal))

accept <- tryCatch(env$terminal_update_target(repo, script), error = function(e) e)
say("legacy --accept target: ", if (inherits(accept, "error")) paste("refused:", conditionMessage(accept)) else "ACCEPTED (unexpected)")
say("pin blob (working file, after): ", env$terminal_git(repo, "hash-object", pin_path))

ok <- length(clean) == 0L && identical(mutated, "Terminal record differs from its oracle") &&
  identical(changed, 404L) && is.null(d_clean) && nrow(d_bad) == 1L &&
  identical(d_bad$path, "/outputs/events/404") && inherits(accept, "error")
say(if (ok) "POSITIVE_CONTROL_OK" else "POSITIVE_CONTROL_FAIL")
quit(save = "no", status = if (ok) 0L else 1L)
