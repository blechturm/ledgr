# Aggregate only private WS90 observations. Argument is the private WS90 scratch root.
root <- commandArgs(TRUE)[[1L]]
profiles <- commandArgs(TRUE)[2L]
if (is.na(profiles)) profiles <- root
mib <- function(n) round(n / 2^20, 1)
for (stage in c("run", "sweep")) for (arm in c("base", "candidate")) {
  for (i in 1:3) {
    d <- file.path(root, "records", arm, stage, paste0("r", i))
    z <- read.csv(gzfile(file.path(d, "resource-samples.csv.gz")))
    summary <- read.csv(file.path(d, "resource.csv"))
    parent <- subset(z, is_worker)
    total <- tapply(z$private, z$sample, sum)
    key <- if (stage == "run") parent$private else total
    t <- if (stage == "run") parent$sample[which.max(key)] else as.integer(names(which.max(key)))
    focus <- subset(z, sample == t)
    # Index by sample rather than by sorted PID (the launcher also sees short-lived processes).
    x <- parent$private[match(t, parent$sample)]
    stopifnot(!is.na(x), nrow(parent) == length(unique(parent$sample)))
    peak <- if (stage == "run") summary$parent_peak_private_mib else summary$tree_peak_private_sum_mib
    stopifnot(abs(peak - max(key) / 2^20) < .001)
    if (stage == "sweep") {
      for (j in t + (-1L:1L)) {
        near <- z[z$sample == j, ]
        cat("sample", j, "parent", mib(near$private[near$is_worker]),
            "others", mib(sort(near$private[!near$is_worker], decreasing = TRUE)), "\n")
      }
    }
    cat(stage, arm, i, "index", t, "of", length(key), "peak", mib(max(key)),
        "parent", mib(x), "others", mib(sort(focus$private[!focus$is_worker], decreasing = TRUE)),
        "OS parent", round(summary$os_parent_peak_private_mib, 1),
        "p95", mib(quantile(key, .95)), "second", mib(sort(key, decreasing = TRUE)[2]), "\n")
  }
}
for (stage in c("run", "sweep")) for (arm in c("base", "final")) {
  for (i in if (stage == "run") c("a", "b") else c("b", "c")) {
    dir <- file.path(profiles, paste("diagnostic", arm, stage, i, sep = "-"))
    stopifnot(file.exists(file.path(dir, "summary.csv")))
    original <- if (arm == "base") "base" else "candidate"
    ref <- file.path(root, "records", original, stage, "r1", "summary.csv")
    expected <- read.csv(ref, colClasses = "character")
    actual <- read.csv(file.path(dir, "summary.csv"), colClasses = "character")
    rows <- !expected$key %in% c("elapsed_s", "power_plan")
    stopifnot(identical(actual$key, expected$key), identical(actual[rows, ], expected[rows, ]))
    files <- list.files(dir, "^(parent|child)-[0-9]+[.]csv$", full.names = TRUE)
    stopifnot(length(files) == if (stage == "sweep") 3L else 1L)
    for (f in files) {
      df <- read.csv(f, col.names = c("time","event","private","os"), header = FALSE)
      path <- sub("[.]csv$", ".alloc", f)
      stacks <- readLines(path)
      stacks <- stacks[grepl("^[0-9]+ ", stacks)]
      sizes <- as.numeric(sub(" .*", "", stacks))
      keep <- sizes >= 4 * 2^20
      stacks <- stacks[keep]
      sizes <- sizes[keep]
      sites <- sub('^[0-9]+ :"([^"]+)".*', "\\1", stacks)
      cat("hydrate", sum(grepl('"ledgr_hydrate"', stacks, fixed = TRUE)),
          "collect_aio", sum(sites == "collect_aio"), mib(sum(sizes[sites == "collect_aio"])),
          "MiB, size histogram", paste(names(table(sizes)), table(sizes), sep = "x"), "\n")
      cat(stage, arm, i, sub("-.*", "", basename(f)), "alloc", length(sizes), mib(sum(sizes)),
          "MiB, events (current/OS)", "\n")
      tags <- c("-snapshot_open","+run","-hydrate","+fold_envelope","-fold_envelope",
                "-run_finalize","-run","+history_worker_stage","-history_worker_stage",
                "+parallel_mirai_stage_history","-parallel_mirai_stage_history",
                "-sweep_eval_candidate_tasks_parallel")
      rows <- df[df$event %in% tags, ]
      cat(paste0(rows$event, " ", mib(rows$private), "/", mib(rows$os)), "\n")
    }
  }
}
