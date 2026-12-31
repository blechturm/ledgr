# Shared-mode probe of the night runner's guard step (copy of night.R lines 240-257).
# A: what the process listing costs. B: what the guard sees when a listed child has exited.
# C: a cheaper listing and whether it finds the same processes. Nothing here is a timing record.
cat("ps", format(packageVersion("ps")), "processx", format(packageVersion("processx")), "\n")
r <- "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"
main_code <- "system2('ping', c('-n', '120', '127.0.0.1'), stdout = FALSE); Sys.sleep(20)"
f <- tempfile(fileext = ".R"); writeLines(main_code, f)
child <- processx::process$new(r, c("--vanilla", f), cleanup_tree = TRUE)
Sys.sleep(3)

guard_list <- function() tryCatch(c(list(child$as_ps_handle()), ps::ps_children(child$as_ps_handle(), recursive = TRUE)),
  error = function(e) { cat("LISTING ERROR", class(e)[1], conditionMessage(e), "\n"); list() })
guard_read <- function(handles) vapply(handles, function(h) tryCatch(as.numeric(ps::ps_memory_info(h)[["rss"]]),
  error = function(e) NA_real_), 0)
name_of <- function(h) tryCatch(ps::ps_name(h), error = function(e) "?")

# A: cost of the listing, three calls; user + system against elapsed says whether it occupies a core.
cat("A processes on host:", length(ps::ps_pids()), "\n")
for (i in 1:3) {
  t <- system.time(h <- guard_list())
  cat(sprintf("A listing %d: elapsed %.2f s, user %.2f, system %.2f, handles %d\n", i, t[["elapsed"]], t[["user.self"]], t[["sys.self"]], length(h)))
}
pids <- ps::ps_pids()
t1 <- system.time(hs <- lapply(pids, function(p) tryCatch(ps::ps_handle(p), error = function(e) NULL)))
hs <- hs[!vapply(hs, is.null, NA)]
t2 <- system.time(ct <- vapply(hs, function(x) tryCatch(as.numeric(ps::ps_create_time(x)), error = function(e) NA_real_), 0))
t3 <- system.time(pp <- vapply(hs, function(x) tryCatch(ps::ps_ppid(x), error = function(e) NA_integer_), 0L))
cat(sprintf("A parts: handles for %d processes %.3f s; creation times %.3f s; parent ids %.3f s (%.1f ms each)\n",
  length(hs), t1[["elapsed"]], t2[["elapsed"]], t3[["elapsed"]], 1000 * t3[["elapsed"]] / length(hs)))

# C: cheaper listing. Only processes created at or after the row's main process can be its descendants.
cheap_list <- function() {
  root <- child$as_ps_handle(); born <- as.numeric(ps::ps_create_time(root))
  hs <- lapply(ps::ps_pids(), function(p) tryCatch(ps::ps_handle(p), error = function(e) NULL))
  hs <- hs[!vapply(hs, is.null, NA)]
  ct <- vapply(hs, function(x) tryCatch(as.numeric(ps::ps_create_time(x)), error = function(e) NA_real_), 0)
  young <- hs[!is.na(ct) & ct >= born]
  pid <- vapply(young, ps::ps_pid, 0L)
  ppid <- vapply(young, function(x) tryCatch(ps::ps_ppid(x), error = function(e) NA_integer_), 0L)
  keep <- ps::ps_pid(root)
  repeat { more <- unique(c(keep, pid[ppid %in% keep])); if (length(more) == length(keep)) break; keep <- more }
  c(list(root), young[pid %in% keep & pid != ps::ps_pid(root)])
}
for (i in 1:3) {
  t <- system.time(hc <- cheap_list())
  cat(sprintf("C cheap listing %d: elapsed %.3f s, user %.2f, system %.2f, handles %d\n", i, t[["elapsed"]], t[["user.self"]], t[["sys.self"]], length(hc)))
}
h <- guard_list()
same <- setequal(vapply(h, ps::ps_pid, 0L), vapply(hc, ps::ps_pid, 0L))
cat("C same processes as the guard's listing:", same, "| names:", paste(vapply(h, name_of, ""), collapse = " "), "\n")

# B: list as the guard does, let one listed child end, then read as the guard does.
names_h <- vapply(h, name_of, "")
victim <- which(tolower(names_h) == "ping.exe")
cat("B listed:", length(h), "handles; ping listed:", length(victim) == 1L, "\n")
if (length(victim) == 1L) {
  ps::ps_kill(h[[victim]])
  for (i in 1:100) { if (!isTRUE(tryCatch(ps::ps_is_running(h[[victim]]), error = function(e) FALSE))) break; Sys.sleep(0.05) }
  cls <- tryCatch({ ps::ps_memory_info(h[[victim]]); "no error" }, error = function(e) paste(class(e), collapse = "/"))
  readings <- guard_read(h)
  stop_now <- child$is_alive() && (!length(readings) || anyNA(readings))
  cat("B reading of the ended child: condition", cls, "\n")
  cat("B readings unreadable:", sum(is.na(readings)), "of", length(readings), "| main alive:", child$is_alive(),
    "| guard condition 'process memory unreadable':", stop_now, "\n")
  running <- vapply(h, function(x) isTRUE(tryCatch(ps::ps_is_running(x), error = function(e) FALSE)), NA)
  kept <- readings[!(is.na(readings) & !running)]
  cat("B with ended processes dropped: unreadable", sum(is.na(kept)), "of", length(kept),
    "| condition:", child$is_alive() && (!length(kept) || anyNA(kept)), "\n")
}
invisible(child$kill_tree()); invisible(child$wait(5000))
cat("DONE main alive:", child$is_alive(), "\n")
