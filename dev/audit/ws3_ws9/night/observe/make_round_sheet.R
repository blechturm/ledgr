# Builds the three-round sheet of the worker-memory window from the two rows
# the tool's build wrote (one launch per cell each): every round holds all six
# cells (synthetic and private, 1, 2 and 4 workers), so that a cut at the hard
# limit leaves whole rounds. Commands are taken over by exact substitution of
# the row folder; nothing else in a command changes.
#   Rscript --vanilla make_round_sheet.R <memory_window.csv> <new sheet.csv> <estimate_min> <limit_min>
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 4:5, (length(a) == 5L && identical(a[[5L]], "overwrite")) || !file.exists(a[[2L]]))
rows <- utils::read.csv(a[[1L]], colClasses = "character", check.names = FALSE)
stopifnot(identical(rows$step, c("worker_memory_g1", "worker_memory_g3")))
split <- function(x) strsplit(x, " && ", fixed = TRUE)[[1L]]
g1 <- split(rows$command[[1L]]); g3 <- split(rows$command[[2L]])
# The sheet runner starts only the fixed Rscript with an existing script, so
# every call of the Python tool goes through its R entry.
entry <- "\"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe\" dev/audit/ws3_ws9/night/observe/observe.R"
through_entry <- function(x) {
  stopifnot(all(grepl("^(\"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe\" |python -B dev/audit/ws3_ws9/night/observe/observe.py )", x)))
  sub("^python -B dev/audit/ws3_ws9/night/observe/observe.py", entry, x)
}
g1 <- through_entry(g1); g3 <- through_entry(g3)
late <- function(x) grepl("observe[.]R (check|aggregate) ", x)
stopifnot(sum(!late(g1)) == 4L, sum(late(g1)) == 6L, sum(!late(g3)) == 9L, sum(late(g3)) == 6L)
out <- lapply(1:3, function(k) {
  move <- function(x, from) {
    # A subfolder per input inside the round's folder; file names stay the
    # planned cell names the drivers require.
    to <- sprintf("<report>/worker_memory_round%d/%s/", k, sub("worker_memory_", "", from))
    stopifnot(all(grepl(paste0("<report>/", from, "/"), x, fixed = TRUE)))
    gsub(paste0("<report>/", from, "/"), to, x, fixed = TRUE)
  }
  # Both drivers need the parent folder of what they write to exist.
  make <- sprintf("%s mkdir \"<report>/worker_memory_round%d/g1\" \"<report>/worker_memory_round%d/g3\"", entry, k, k)
  commands <- c(make, move(g1[!late(g1)], "worker_memory_g1"), move(g3[!late(g3)], "worker_memory_g3"),
                move(g1[late(g1)], "worker_memory_g1"), move(g3[late(g3)], "worker_memory_g3"))
  data.frame(step = sprintf("worker_memory_round%d", k), campaign = "M3", command = paste(commands, collapse = " && "),
             library = rows$library[[1L]], estimate_min = a[[3L]], limit_min = a[[4L]], limit_gib = rows$limit_gib[[1L]],
             kind = rows$kind[[1L]], gate = rows$gate[[1L]],
             comment = sprintf("Round %d of 3: one observed job per cell, synthetic then private grid, 100 candidates on 1, 2 and 4 workers; three launches per cell over the three rounds, fixed before the start. Memory only; no clock is read. Every launch and the largest peak per cell are reported. The window is one launched task with the runner's own end time, row limits and restoration. The private result tree stays private; agents read only the aggregate files and fixed console labels.", k),
             stringsAsFactors = FALSE)
})
out <- do.call(rbind, out)
con <- file(a[[2L]], "wb")
utils::write.table(out, con, sep = ",", quote = TRUE, row.names = FALSE, col.names = TRUE, qmethod = "double", eol = "\n")
close(con)
cat("ROWS", nrow(out), "| commands per row", length(split(out$command[[1L]])), "\n")
