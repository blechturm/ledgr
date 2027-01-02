# Prepare launch evidence and manifests for the night sheet's existing drivers.
args <- commandArgs(TRUE)
night <- "dev/audit/ws3_ws9/night"
rscript <- file.path(R.home("bin"), "Rscript.exe")
mode <- args[[1L]]
args <- args[-1L]

if (mode == "booked-grid") {
  # The outer night runner guards the process tree for this booked slot.
  stopifnot(length(args) == 7L)
  result <- args[[6L]]
  launch <- paste0(result, ".launch.csv")
  stopifnot(!file.exists(result), !file.exists(launch))
  started <- as.numeric(Sys.time())
  worker <- processx::run(rscript, c("--vanilla", file.path(night, "measure/grids.R"),
    "run", args, "booked"), stdout = "", stderr = "", error_on_status = FALSE)
  wall <- as.numeric(Sys.time()) - started
  write.csv(data.frame(file = basename(result), status = worker$status, wall_seconds = wall),
    launch, row.names = FALSE)
  quit(save = "no", status = worker$status)
}

if (mode == "short-manifest") {
  # The shared checker has already accepted these slots. The four reset
  # commands precede this step in the same fail-fast chain.
  stopifnot(length(args) == 4L, !file.exists(args[[2L]]))
  raw <- read.csv(args[[1L]], stringsAsFactors = FALSE)
  # Records are named by harness slot number; a process id may repeat.
  stopifnot(nrow(raw) == 16L, all(raw$outcome == "ok"), !anyNA(raw$pid),
    !anyNA(raw$slot), !anyDuplicated(raw$slot), all(raw$arm %in% c("base", "candidate")),
    sum(raw$arm == "base") == 8L)
  arm_build <- setNames(args[3:4], c("base", "candidate"))
  paired <- data.frame(cell = raw$arm, repetition = raw$pair, file = paste0("slot_", raw$slot, ".rds"),
    mode = "clock", build = unname(arm_build[raw$arm]), reset = FALSE)
  arms <- rep(names(arm_build), each = 2L)
  reps <- rep(1:2, times = 2L)
  resets <- data.frame(cell = paste0("reset-", arms), repetition = reps,
    file = paste0("reset-", arms, "-", reps, ".rds"), mode = "reset",
    build = unname(arm_build[arms]), reset = TRUE)
  write.csv(transform(rbind(paired, resets), n = 100L, flat = FALSE, exit_status = 0L),
    args[[2L]], row.names = FALSE)
  quit(save = "no")
}


# Materialize the frozen private drivers' expected.csv launch inventories.
if (mode %in% c("private-grid-book", "private-grid-book-second", "private-grid-book-cell", "private-reads-book", "private-walk-book")) {
  source(file.path(night, "measure_private/common.R"))
  book <- function(cell, reps, input, grid, workers, n, minutes) {
    repetition <- seq_len(reps)
    data.frame(cell, repetition, file = paste0(cell, "_r", repetition, ".rds"),
      input, grid, workers, n, minutes, gib = 24)
  }
  write_book <- function(rows, path) {
    path <- measure_output(path)
    stopifnot(!file.exists(path))
    write.csv(rows, path, row.names = FALSE)
  }
  tryCatch({
    if (mode == "private-grid-book-cell") {
      # One 100-candidate cell of the regular window for the worker-memory row
      # (one observed job per worker count): one book row at the given worker
      # count, with the second book's repetition and file pattern.
      stopifnot(length(args) == 3L, args[[3L]] %in% c("1", "2", "4"))
      out <- measure_scratch(args[[2L]])
      spec <- measure_read_rds(args[[1L]])
      stopifnot(identical(sort(names(spec)), c("grids", "input")),
        is.character(spec$grids), identical(sort(names(spec$grids)), c("10", "100")))
      descriptor <- measure_output(file.path(out, "regular.rds"))
      stopifnot(!file.exists(descriptor))
      saveRDS(spec$input, descriptor)
      measure_input(descriptor)
      w <- as.integer(args[[3L]])
      row <- book(paste0("n100_w", w, "-single"), 1L, descriptor, spec$grids[["100"]], w, 100L, 30)
      row$repetition <- 2L
      row$file <- paste0("n100_w", w, "_r2.rds")
      write_book(row, file.path(out, "expected.csv"))
    } else if (mode == "private-grid-book-second") {
      # The second 100-candidate run on the regular window (reinstatement
      # trigger of campaign_minimum.md, section 6): repetition 2 at one, two
      # and four workers, with the first book's cell names and file pattern.
      stopifnot(length(args) == 2L)
      out <- measure_scratch(args[[2L]])
      spec <- measure_read_rds(args[[1L]])
      stopifnot(identical(sort(names(spec)), c("grids", "input")),
        is.character(spec$grids), identical(sort(names(spec$grids)), c("10", "100")))
      descriptor <- measure_output(file.path(out, "regular.rds"))
      stopifnot(!file.exists(descriptor))
      saveRDS(spec$input, descriptor)
      measure_input(descriptor)
      rows <- lapply(c(1L, 2L, 4L), function(w) {
        row <- book(paste0("n100_w", w, "-single"), 1L, descriptor, spec$grids[["100"]], w, 100L, 30)
        row$repetition <- 2L
        row$file <- paste0("n100_w", w, "_r2.rds")
        row
      })
      write_book(do.call(rbind, rows), file.path(out, "expected.csv"))
    } else if (mode == "private-grid-book") {
      stopifnot(length(args) == 3L)
      out <- measure_scratch(args[[3L]])
      window <- function(path, label, sizes) {
        spec <- measure_read_rds(path)
        stopifnot(identical(sort(names(spec)), c("grids", "input")),
          is.character(spec$grids), identical(sort(names(spec$grids)), sort(as.character(sizes))))
        descriptor <- measure_output(file.path(out, paste0(label, ".rds")))
        stopifnot(!file.exists(descriptor))
        saveRDS(spec$input, descriptor)
        measure_input(descriptor)
        list(input = descriptor, grid = spec$grids)
      }
      regular <- window(args[[1L]], "regular", c(10L, 100L))
      five_year <- window(args[[2L]], "five-year", c(10L, 1000L))
      grid_cell <- function(window, n, workers, reps, label = "") {
        cell <- paste0("n", n, "_w", workers)
        # Keep the frozen worker timeout inside the Windows polling range.
        rows <- book(cell, reps, window$input, window$grid[[as.character(n)]], workers, n,
          if (n == 10L) 10 else 30)
        rows$cell <- paste0(rows$cell, label)
        rows
      }
      rows <- c(lapply(c(1L, 2L, 4L), function(w) grid_cell(regular, 10L, w, 5L)),
        list(grid_cell(five_year, 10L, 4L, 5L, "-five-year")),
        lapply(c(1L, 2L, 4L), function(w) grid_cell(regular, 100L, w, 1L, "-single")),
        list(grid_cell(five_year, 1000L, 4L, 1L, "-five-year-single")))
      # The frozen booked-name check uses n/w/r. Separate the five-year
      # repetitions of the 10/four-worker cell by their file ordinals.
      rows[[4L]]$file <- paste0("n10_w4_r", 6:10, ".rds")
      write_book(do.call(rbind, rows), file.path(out, "expected.csv"))
    } else {
      stopifnot(length(args) == if (mode == "private-reads-book") 3L else 2L)
      input <- args[[1L]]
      m <- measure_input(input)
      measure_binding(input)
      n <- nrow(read.csv(m$grid))
      if (mode == "private-reads-book") {
        largest <- args[[2L]]
        existing <- measure_input(largest)
        stopifnot(n == 1L, !is.null(existing$run_id), !is.null(existing$answers))
        measure_binding(largest)
        rows <- list(transform(book("lifecycle", 5L, input, m$grid, 1L, n, 10),
          mode = "lifecycle", selector = "unused", reference = "unused"))
        for (surface in c("overview", "completion", "valuation", "actions", "sizing"))
          rows[[length(rows) + 1L]] <- transform(
            book(surface, 5L, largest, existing$grid, 1L, nrow(read.csv(existing$grid)), 10),
            mode = "read", selector = surface, reference = "unused")
        write_book(do.call(rbind, rows), args[[3L]])
      } else {
        stopifnot(length(measure_read_rds(m$folds)) == 26L || !m$outside)
        measure_read_rds(m$gap_folds)
        rows <- book("rolling", 2L, input, m$grid, 1L, n, 15)
        write_book(transform(rows, mode = "run", selector = "unused", reference = "unused"), args[[2L]])
      }
    }
    cat("PASS\n")
  }, error = function(e) {
    cat("REFUSE driver_error\n")
    quit(save = "no", status = 1L)
  })
  quit(save = "no")
}

stopifnot(mode == "cut56-declare", length(args) == 6L)
deps <- args[[1L]]
out <- args[[2L]]
protocol <- args[[3L]]
base <- args[[4L]]
candidate <- args[[5L]]
label <- args[[6L]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
registry <- file.path(out, "reference-registry.csv")
stopifnot(!file.exists(registry))
reference <- normalizePath(file.path(night, "cut56_fields/base-sweep.csv"), winslash = "/", mustWork = TRUE)
write.csv(data.frame(path = reference), registry, row.names = FALSE)
paired <- file.path(out, label)
runner <- c("dev/bench/timing/runner.R", paste0("--protocol=", protocol),
  paste0("--base=", base), paste0("--candidate=", candidate), paste0("--label=", label), paste0("--out=", paired))
command <- paste(shQuote(c(rscript, runner)), collapse = " ")
declaration <- processx::run(rscript, c("--vanilla", file.path(night, "declare.R"),
  deps, registry, ".", base, candidate, file.path(out, "archive-precheck.csv"),
  "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c", "0xFFFF", label, paired, "precheck"),
  env = c("current", LEDGR_DECLARE_COMMAND = command), stdout = "", stderr = "", error_on_status = FALSE)
quit(save = "no", status = declaration$status)
