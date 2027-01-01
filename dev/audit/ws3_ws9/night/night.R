# One night, from the package root. Preparation: invoke ONLY with --dry-run.
# Rscript night.R --plan=<csv> --report=<dir> [--dry-run] [--simulate=<spec>]
#   [--now=<ISO local time>] [--until=<YYYY-MM-DDTHH:MM:SS, local>] [--set name=value ...]
# CSV command chains use ' && ' solely as an ordered list of R invocations;
# they are tokenized here, never passed to a shell. No retry or relabeling.
# Pre-window prerequisite, in addition to the preflight checks below:
# exercise both arms' actual inputs untimed; compare every cell's work
# label between arms and to the calibration record wherever one exists.
# Any difference blocks the window. See ../protocol_draft/aa_run_sheet.md
# and ../cut43_gate/label_check.R. This is a manual preparation prerequisite.
night_balanced <- "381b4222-f694-41f0-9685-ff5bb260df2e"
night_high <- "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
night_rscript <- "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"

night_tokens <- function(s) {
  if (length(strsplit(paste0(s, "x"), '"', fixed = TRUE)[[1L]]) %% 2L != 1L)
    stop("Unbalanced command quoting")
  tokens <- regmatches(s, gregexpr('(?:[^[:space:]"]|"[^"\r\n]*")+', s, perl = TRUE))[[1L]]
  gsub('"', '', tokens, fixed = TRUE)
}

night_shared_verdict <- function(status, output) {
  if (identical(as.integer(status), 0L) &&
      any(grepl("^(CHECK PASS|A/A VALID)", output))) return("pass")
  # check.R:291-296 adds exactly this reason for a quantitative miss.
  # check.R:323-325 prints ALL reasons. Mixed validity/ratio failures invalidate.
  header <- grep("^CHECK FAIL \\([0-9]+\\): ", output, value = TRUE)
  details <- grep("^  [^[:space:]].*: ", output, value = TRUE)
  count <- if (length(header) == 1L) suppressWarnings(as.integer(sub("^CHECK FAIL \\(([0-9]+)\\):.*", "\\1", header))) else NA_integer_
  if (identical(as.integer(status), 1L) && length(header) == 1L &&
      grepl("^CHECK FAIL \\([0-9]+\\): ratio above bound [0-9]+$", header) &&
      isTRUE(length(details) == count) && all(startsWith(details, "  ratio above bound: ")) &&
      !any(grepl("^(Error|Execution halted)", output))) return("gate_miss")
  "invalid"
}

night_tree <- function(child) tryCatch({
  root <- child$as_ps_handle()
  root_pid <- ps::ps_pid(root); born <- as.numeric(ps::ps_create_time(root))
  handles <- Filter(Negate(is.null), lapply(setdiff(ps::ps_pids(), root_pid),
    function(pid) tryCatch(ps::ps_handle(pid), error = function(e) NULL)))
  created <- vapply(handles, function(h) as.numeric(ps::ps_create_time(h)), 0)
  young <- which(created >= born)
  handles <- c(list(root), handles[young]); created <- c(born, created[young])
  pids <- vapply(handles, ps::ps_pid, 0L)
  parents <- c(NA_integer_, vapply(handles[-1L],
    function(h) tryCatch(ps::ps_ppid(h), error = function(e) NA_integer_), 0L))
  keep <- 1L
  repeat {
    parent <- match(parents, pids[keep])
    next_keep <- union(keep, which(created >= created[keep[parent]]))
    if (length(next_keep) == length(keep)) break
    keep <- next_keep
  }
  handles[keep]
}, error = function(e) list())

night_rss <- function(handles) {
  readings <- lapply(handles, function(h) tryCatch(as.numeric(ps::ps_memory_info(h)[["rss"]]),
    error = function(e) {
      if (isTRUE(tryCatch(ps::ps_is_running(h), error = function(e) TRUE))) NA_real_
    }))
  as.numeric(unlist(readings))
}

night_watch <- function(child, limit_gib, limit_min, used_min, mem_floor, tree = night_tree) {
  started <- Sys.time()
  peak <- 0; lowest <- Inf; reason <- ""
  repeat {
    free <- as.numeric(ps::ps_system_memory()[["avail"]]) / 2^30
    readings <- night_rss(tree(child))
    used <- sum(readings, na.rm = TRUE) / 2^30
    peak <- max(peak, used); lowest <- min(lowest, free)
    elapsed <- as.numeric(difftime(Sys.time(), started, units = "mins"))
    # Limits cover the whole step, including checker children, not each command.
    if (used > limit_gib) reason <- "memory limit"
    if (elapsed + used_min > limit_min) reason <- "time limit"
    if (!is.finite(free) || free < mem_floor) reason <- "free memory floor or unreadable"
    if (child$is_alive() && (!length(readings) || anyNA(readings))) reason <- "process memory unreadable"
    if (nzchar(reason)) { child$kill_tree(); child$wait(); break }
    if (!child$is_alive()) break
    Sys.sleep(1)
  }
  list(reason = reason, peak = peak, lowest = lowest, elapsed = elapsed)
}

night_main <- function(args) {
  k <- 1L
  while (k <= length(args)) {
    arg <- args[[k]]
    if (arg == "--set") {
      k <- k + 1L
      if (k > length(args)) stop("--set requires name=value")
      if (startsWith(args[[k]], "--") || !grepl("^[^=]+=", args[[k]]))
        stop("Invalid --set value: ", args[[k]])
    } else if (arg != "--dry-run" && !grepl("^--(plan|report|simulate|now|until|set)=", arg)) {
      stop("Unknown argument: ", arg)
    }
    k <- k + 1L
  }
  value <- function(name, default = NULL) {
    hit <- grep(paste0("^--", name, "="), args, value = TRUE)
    if (length(hit)) sub(paste0("^--", name, "="), "", tail(hit, 1L)) else default
  }
  dry <- "--dry-run" %in% args
  if ((!is.null(value("simulate")) || !is.null(value("now"))) && !dry)
    stop("--simulate and --now require --dry-run")
  repo <- normalizePath(".", winslash = "/")
  here <- "dev/audit/ws3_ws9/night"
  source("dev/bench/timing/host.R", local = TRUE)
  report <- value("report")
  if (is.null(report)) stop("--report is required")
  # Resolve the closest existing ancestor, including any junction, before writing.
  absolute <- function(path) {
    tail_parts <- character()
    while (!file.exists(path) && !dir.exists(path)) {
      tail_parts <- c(basename(path), tail_parts)
      parent <- dirname(path)
      if (identical(parent, path)) stop("Unresolvable report directory")
      path <- parent
    }
    do.call(file.path, as.list(c(normalizePath(path, winslash = "/"), tail_parts)))
  }
  report <- absolute(report)
  allowed <- c(paste0(repo, "/dev/audit/ws3_ws9"), "E:/ledgr-tmp/night-prep")
  if (grepl("(^|[/\\\\])\\.\\.([/\\\\]|$)", report) ||
      !any(vapply(allowed, function(p) startsWith(tolower(report), paste0(tolower(p), "/")), TRUE)))
    stop("Report must be below an authorized output root")
  if (file.exists(file.path(report, "steps.csv"))) stop("Report already exists; choose a fresh report directory")
  scrub <- function(s) {
    for (p in unique(c(Sys.getenv("USERPROFILE"), Sys.getenv("HOME"), path.expand("~")))) {
      if (nzchar(p)) {
        s <- gsub(p, "<home>", s, fixed = TRUE)
        s <- gsub(gsub("\\", "/", p, fixed = TRUE), "<home>", s, fixed = TRUE)
      }
    }
    gsub("[A-Za-z]:[/\\\\]Users[/\\\\][^/\\\\[:space:]\"']+", "<home>", s, perl = TRUE)
  }
  settings <- list(report = report)
  k <- 1L
  while (k <= length(args)) {
    assignment <- NULL
    if (args[[k]] == "--set") {
      k <- k + 1L
      if (k > length(args)) stop("--set requires name=value")
      assignment <- args[[k]]
    } else if (startsWith(args[[k]], "--set=")) assignment <- substring(args[[k]], 7L)
    if (!is.null(assignment)) {
      pos <- regexpr("=", assignment, fixed = TRUE)[[1L]]
      if (pos < 2L) stop("--set requires name=value")
      settings[[substr(assignment, 1L, pos - 1L)]] <- substring(assignment, pos + 1L)
    }
    k <- k + 1L
  }
  settings$report <- report
  floor_value <- function(name, default) {
    x <- as.numeric(if (is.null(settings[[name]])) default else settings[[name]])
    if (length(x) != 1L || !is.finite(x) || x <= 0) stop("Invalid resource floor")
    x
  }
  mem_floor <- floor_value("min-free-gib", 8)
  disk_floor <- floor_value("min-disk-gib", 20)
  fill <- function(s) {
    for (name in names(settings)) s <- gsub(paste0("<", name, ">"), settings[[name]], s, fixed = TRUE)
    s
  }
  spec <- value("simulate", "")
  sim <- list()
  if (nzchar(spec)) for (s in strsplit(spec, ",", fixed = TRUE)[[1L]]) {
    part <- strsplit(s, ":", fixed = TRUE)[[1L]]
    if (length(part) != 2L || !part[[2L]] %in% c("pass", "fail", "invalid", "gate_miss", "guard"))
      stop("Bad simulation specification")
    sim[[part[[1L]]]] <- part[[2L]]
  }
  outcome <- function(key, default) if (is.null(sim[[key]])) default else sim[[key]]
  fixed_now <- value("now")
  parse_now <- function(s) {
    if (!grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(Z|[+-][0-9]{2}:[0-9]{2})?$", s))
      stop("--now must be an ISO timestamp")
    zoned <- nchar(s) > 19L
    t <- as.POSIXct(substr(s, 1L, 19L), format = "%Y-%m-%dT%H:%M:%S", tz = if (zoned) "UTC" else "")
    if (zoned && substr(s, 20L, 20L) != "Z") {
      hour <- as.integer(substr(s, 21L, 22L)); minute <- as.integer(substr(s, 24L, 25L))
      if (hour > 23L || minute > 59L) stop("Invalid ISO offset")
      offset <- (hour * 60L + minute) * 60L
      t <- t + if (substr(s, 20L, 20L) == "+") -offset else offset
    }
    # All cutoff decisions use the host's local zone, including zoned inputs.
    as.POSIXct(as.numeric(t), origin = "1970-01-01", tz = "")
  }
  virtual <- if (is.null(fixed_now)) Sys.time() else parse_now(fixed_now)
  if (is.na(virtual)) stop("--now must be an ISO local timestamp")
  clock <- function() if (dry) virtual else Sys.time()
  stamp <- function() format(clock(), "%Y-%m-%dT%H:%M:%S%z")
  # An overnight session belongs to the evening date; 07:00 through 21:59
  # is closed. Evenings target tomorrow's 07:00; early mornings today's.
  day <- as.Date(format(clock(), "%Y-%m-%d"))
  if (as.integer(format(clock(), "%H")) >= 22L) day <- day + 1L
  cutoff <- as.POSIXct(paste(day, "07:00:00"), tz = "")
  cutoff_reason <- "07:00 cutoff"
  # --until replaces the 07:00 rule for this launch only: it may start at any
  # hour, and a row starts only if its maximum ends by the stated time.
  until <- value("until")
  if (!is.null(until)) {
    cutoff <- as.POSIXct(until, format = "%Y-%m-%dT%H:%M:%S", tz = "")
    if (sum(startsWith(args, "--until=")) != 1L || !identical(format(cutoff, "%Y-%m-%dT%H:%M:%S"), until))
      stop("--until must be given once, as a local time like 2027-01-02T12:00:00")
    if (cutoff <= clock() || cutoff > clock() + 24 * 3600)
      stop("--until must lie within 24 hours after the launch")
    cutoff_reason <- format(cutoff, "%H:%M deadline")
  }
  rows <- data.frame(step = character(), campaign = character(), start = character(), end = character(),
    exit_status = integer(), guard_line = character(), verdict = character(), reason = character())
  window_entered <- FALSE
  actions <- data.frame(order = integer(), action = character(), at = character(), detail = character())
  probes <- data.frame(check = character(), phase = character(), observed = character(), effective = character())
  action <- function(name, detail = "") {
    actions[nrow(actions) + 1L, ] <<- list(nrow(actions) + 1L, name, stamp(), scrub(detail))
  }
  record_check <- function(name, phase, observed, effective = observed) {
    probes[nrow(probes) + 1L, ] <<- list(name, phase, scrub(observed), scrub(effective))
    identical(effective, "pass")
  }
  host <- function(phase, number = 0L) {
    raw <- suppressWarnings(system2("powershell", c("-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File",
      shQuote(file.path(here, "night_host.ps1")), "-ReportPath", shQuote(report)), stdout = TRUE, stderr = TRUE))
    problems <- character()
    probe <- tryCatch(timing_parse_probe(raw, as.double(Sys.time())), error = function(e) NULL)
    resource <- strsplit(sub("^resource,", "", grep("^resource,", raw, value = TRUE)), ",", fixed = TRUE)
    if (!is.null(attr(raw, "status")) || is.null(probe) || length(resource) != 1L) {
      problems <- "host probe unreadable"
    } else {
      p <- probe$procs
      # Only self and descendants, matched by PID AND creation time. Ancestor
      # R sessions are foreign. A reused or unreadable parent never exempts one.
      root <- p[p$pid == Sys.getpid(), , drop = FALSE]
      owned <- if (nrow(root) == 1L && isTRUE(root$created > 0)) root else p[FALSE, ]
      repeat {
        parent <- match(p$ppid, owned$pid)
        child <- !is.na(parent) & p$created > 0 & p$created >= owned$created[parent]
        child[is.na(child)] <- FALSE
        next_owned <- p[p$pid %in% owned$pid | child, , drop = FALSE]
        if (nrow(next_owned) == nrow(owned)) break
        owned <- next_owned
      }
      if (nrow(root) != 1L || !isTRUE(root$created > 0)) problems <- c(problems, "driver identity unreadable")
      if (any(tolower(p$name) %in% timing_r_names & !p$pid %in% owned$pid))
        problems <- c(problems, "foreign R process")
      expected <- if (phase == "preflight" || dry) night_balanced else night_high
      if (!identical(probe$plan_guid, expected)) problems <- c(problems, "power plan")
      if (!dry && phase != "preflight" && !isTRUE(root$affinity == 65535)) problems <- c(problems, "affinity")
      r <- suppressWarnings(as.numeric(resource[[1L]]))
      if (length(r) != 3L || any(!is.finite(r))) problems <- c(problems, "resources unreadable") else {
        if (r[[1L]] <= mem_floor) problems <- c(problems, "free memory floor")
        if (r[[2L]] <= disk_floor) problems <- c(problems, "free disk floor")
        if (r[[3L]] != 1) problems <- c(problems, "mains power")
      }
    }
    observed <- if (length(problems)) paste(problems, collapse = "; ") else "pass"
    effective <- outcome(paste0("host_check@", number), outcome("host_check", observed))
    record_check("host", phase, observed, effective)
  }
  metadata <- function(commands) {
    problems <- character()
    for (cmd in commands) {
      if (startsWith(cmd, "PENDING:")) next
      tokens <- night_tokens(cmd)
      for (t in tokens[grepl("^--(base|candidate|protocol)=", tokens)]) {
        v <- sub("^--[^=]+=", "", t)
        if (grepl("<[A-Za-z0-9_-]+>", v)) { problems <- c(problems, "unresolved plan input"); next }
        if (startsWith(t, "--protocol=")) {
          if (!all(file.exists(file.path(v, c("matrix.csv", "thresholds.csv", "workloads.R", "protocol.md")))))
            problems <- c(problems, "protocol folder missing")
        } else {
          # Plain git: an unreadable checkout fails the pre-flight; no trust override.
          g <- suppressWarnings(system2("git", c("rev-parse", "--verify",
            shQuote(paste0(v, "^{commit}"))), stdout = TRUE, stderr = TRUE))
          if (!is.null(attr(g, "status")) || !any(grepl("^[a-f0-9]{40}$", g))) problems <- c(problems, "commit missing or unreadable")
        }
      }
      if (any(grepl("<[A-Za-z0-9_-]+>", tokens))) problems <- c(problems, "unresolved command placeholder")
    }
    unique(problems)
  }
  power <- function(guid) {
    status <- system2("powercfg", c("/setactive", guid), stdout = FALSE, stderr = FALSE)
    if (status != 0L) stop("Power plan change failed")
  }
  guarded <- function(tokens, row, stage) {
    if (dry) stop("Internal refusal: child execution in dry-run")
    if (length(tokens) < 2L || !identical(tokens[[1L]], night_rscript) || !file.exists(tokens[[2L]]))
      stop("Command must be the fixed Rscript executable and an existing script")
    dir <- file.path(report, row$step)
    scratch <- file.path(dir, "temp")
    obs <- file.path(dir, "observations")
    dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
    dir.create(obs, recursive = TRUE, showWarnings = FALSE)
    env <- c("current", TMPDIR = scratch, TMP = scratch, TEMP = scratch,
      CUT33_OBSERVATIONS = obs, CUT43_OBSERVATIONS = obs, WS3_SIDECAR = obs)
    if (row$step == "schur_fold") env[["WS9_SCHUR_OBSERVATIONS"]] <- obs
    for (name in c("cut33-inputs", "cut43-inputs")) if (!is.null(settings[[name]]))
      env[[if (name == "cut33-inputs") "CUT33_INPUTS" else "CUT43_INPUTS"]] <- settings[[name]]
    if (row$library == "duckdb-2.0.0") {
      lib <- settings[["duckdb-2.0.0-lib"]]
      if (is.null(lib) || !dir.exists(lib)) stop("Pinned library missing")
      env[["R_LIBS"]] <- paste(c(lib, Sys.getenv("R_LIBS"))[nzchar(c(lib, Sys.getenv("R_LIBS")))], collapse = .Platform$path.sep)
    }
    # File-backed pipes avoid blockage. Only scrubbed output is retained.
    log <- tempfile(tmpdir = scratch)
    child <- processx::process$new(tokens[[1L]], tokens[-1L], env = env,
      stdout = log, stderr = "2>&1", cleanup_tree = TRUE)
    on.exit(if (child$is_alive()) child$kill_tree(), add = TRUE)
    watch <- night_watch(child, row$limit_gib, row$limit_min, stage$used_min, mem_floor)
    status <- if (nzchar(watch$reason)) 9L else child$get_exit_status()
    output <- if (file.exists(log)) readLines(log, warn = FALSE) else character()
    unlink(log)
    writeLines(scrub(output), file.path(dir, paste0("command-", stage$index, ".log")))
    list(status = status, output = output, guard = watch$reason,
      line = sprintf("GUARD peak %.2f GiB | lowest free %.1f GiB | %.1f min | %s", watch$peak, watch$lowest, watch$elapsed,
        if (nzchar(watch$reason)) paste("STOPPED:", watch$reason) else paste("exit", status)), minutes = watch$elapsed)
  }
  execute <- function(cmd, row) {
    chains <- strsplit(cmd, " && ", fixed = TRUE)[[1L]]
    used <- 0; lines <- character(); verdict <- "pass"; exit <- 0L
    for (j in seq_along(chains)) {
      tokens <- night_tokens(chains[[j]])
      res <- guarded(tokens, row, list(index = j, used_min = used))
      used <- used + res$minutes; lines <- c(lines, res$line); exit <- res$status
      if (nzchar(res$guard)) { verdict <- "guard"; break }
      script <- basename(tokens[[2L]])
      verdict <- if (identical(tokens[[2L]], "dev/bench/timing/check.R")) {
        night_shared_verdict(res$status, res$output)
      } else if (script == "ws9-verified-open-1-check-pairs.R") {
        if (res$status == 0L && "PAIR CHECK PASS" %in% res$output) "pass" else
          if (res$status == 1L && all(c("PAIR CHECK VALID", "PAIR CHECK MISS") %in% res$output)) "gate_miss" else "invalid"
      } else if (script == "gates.R") {
        if (res$status == 4L) "host_fail" else if (res$status == 5L) "invalid" else
          if (res$status == 1L && any(grepl("MISS", res$output)) && !any(grepl("Error", res$output))) "gate_miss" else
          if (res$status == 0L) "pass" else "invalid"
      } else if (row$gate == "yes" && res$status == 1L && "GATE MISS" %in% res$output &&
                 !any(grepl("^(Error|WORKLOAD FAIL|INVALID)", res$output))) "gate_miss" else
        if (res$status == 0L) "pass" else if (row$kind == "harness") "invalid" else "workload_fail"
      if (verdict != "pass") {
        # A failed runner still gets its shared checker, if it wrote an attempt.
        # Its nonzero exit never becomes a gate pass.
        next_is_check <- j < length(chains) && grepl("dev/bench/timing/check.R", chains[[j + 1L]], fixed = TRUE)
        if (row$kind == "harness" && next_is_check && verdict == "invalid") {
          check <- guarded(night_tokens(chains[[j + 1L]]), row, list(index = j + 1L, used_min = used))
          lines <- c(lines, check$line)
          if (nzchar(check$guard)) verdict <- "guard"
        }
        break
      }
    }
    list(verdict = verdict, exit = exit, guard = paste(lines, collapse = " ; "))
  }
  result_status <- 0L
  tryCatch({
    plan <- read.csv(value("plan"), stringsAsFactors = FALSE, check.names = FALSE, fileEncoding = "UTF-8-BOM")
    fields <- c("step", "campaign", "command", "library", "estimate_min", "limit_min", "limit_gib", "kind", "gate")
    if ("comment" %in% names(plan)) plan$comment <- NULL
    if (!identical(names(plan), fields) || !nrow(plan) || anyNA(plan) || anyDuplicated(plan$step) ||
        any(!grepl("^[A-Za-z0-9_-]+$", plan$step)) || any(!nzchar(plan$campaign)) ||
        any(!plan$library %in% c("host", "duckdb-2.0.0")) || any(!plan$kind %in% c("script", "harness")) ||
        any(!plan$gate %in% c("yes", "no")) || any(!is.finite(as.matrix(plan[c("estimate_min", "limit_min", "limit_gib")]))) ||
        any(plan$estimate_min <= 0 | plan$limit_min <= 0 | plan$limit_gib <= 0)) stop("Invalid plan")
    rows <- data.frame(step = plan$step, campaign = plan$campaign, start = "", end = "", exit_status = NA_integer_,
      guard_line = "", verdict = "skipped", reason = "not reached", stringsAsFactors = FALSE)
    action("preflight", if (dry) "dry-run; read-only probes" else "read-only probes")
    if (!is.null(until)) action("until", format(cutoff, "%Y-%m-%dT%H:%M:%S%z"))
    host_ok <- host("preflight")
    meta <- metadata(vapply(plan$command, fill, ""))
    if (any(plan$step %in% c("verified_open_calibration", "verified_open_comparison")) &&
        (is.null(settings$candidate) || !grepl("^[a-f0-9]{40}$", settings$candidate)))
      meta <- c(meta, "full retained candidate commit required")
    pending <- any(startsWith(plan$command, "PENDING:"))
    if (pending) meta <- c(meta, "PENDING command")
    record_check("plan inputs", "preflight", if (length(meta)) paste(unique(meta), collapse = "; ") else "pass",
      if (dry) "dry-run: recorded, not required to exist" else if (length(meta)) "fail" else "pass")
    if (!dry && any(plan$library == "duckdb-2.0.0") &&
        (is.null(settings[["duckdb-2.0.0-lib"]]) || !dir.exists(settings[["duckdb-2.0.0-lib"]])))
      meta <- c(meta, "pinned library missing")
    if (outcome("preflight", "pass") != "pass") stop("simulated preflight failure")
    if (!host_ok) { rows$reason <- "preflight host check failed"; result_status <- 2L; return(result_status) }
    if (!dry && length(meta)) { rows$reason <- "preflight plan inputs failed"; result_status <- 2L; return(result_status) }
    if (clock() >= cutoff) { rows$reason <- cutoff_reason; return(result_status) }
    if (!dry) {
      window_entered <- TRUE
      power(night_high)
      a <- system2("powershell", c("-NoProfile", "-NonInteractive", "-Command", shQuote(sprintf(
        "(Get-Process -Id %d).ProcessorAffinity = [IntPtr]65535", Sys.getpid()))), stdout = FALSE, stderr = FALSE)
      if (a != 0L) stop("Affinity change failed")
    }
    action("window", if (dry) "would set High performance and affinity 0xFFFF" else "High performance; affinity 0xFFFF")
    blocked <- list(); calibration_ok <- FALSE
    for (i in seq_len(nrow(plan))) {
      row <- plan[i, ]; campaign <- row$campaign
      if (clock() >= cutoff) { rows$reason[i:nrow(plan)] <- cutoff_reason; break }
      if (!is.null(blocked[[campaign]])) { rows$reason[i] <- blocked[[campaign]]; next }
      if (row$step == "verified_open_comparison" && !calibration_ok) {
        rows$reason[i] <- "calibration prerequisite not satisfied"; next
      }
      if (!host("step", i)) {
        rows$reason[i:nrow(plan)] <- paste0("host check failed before ", row$step)
        result_status <- 2L; break
      }
      if (clock() >= cutoff) { rows$reason[i:nrow(plan)] <- cutoff_reason; break }
      if (!is.null(until) && clock() + row$limit_min * 60 > cutoff) {
        # Later rows of the campaign may read this row's output.
        rows$reason[i] <- blocked[[campaign]] <- paste0(cutoff_reason, ": maximum of ", row$step, " does not fit")
        next
      }
      rows$start[i] <- stamp()
      action(paste0("step:", row$step), if (dry) "would run" else "started")
      res <- if (dry) {
        v <- outcome(row$step, if (row$kind == "script") "pass" else "pass")
        list(verdict = if (v == "fail") "workload_fail" else v,
          exit = if (v == "pass") 0L else if (v == "guard") 9L else 1L,
          guard = if (v == "guard") "GUARD simulated STOPPED: time or memory limit" else "GUARD dry-run: no child launched")
      } else execute(fill(row$command), row)
      if (dry) virtual <- virtual + row$estimate_min * 60
      rows$end[i] <- stamp(); rows$exit_status[i] <- res$exit; rows$guard_line[i] <- res$guard
      rows$verdict[i] <- if (dry) paste0("dry_run_", res$verdict) else res$verdict
      rows$reason[i] <- if (dry && startsWith(row$command, "PENDING:")) "PENDING: simulated only" else ""
      if (row$step == "verified_open_calibration") calibration_ok <- res$verdict == "pass"
      if (res$verdict == "host_fail") {
        if (i < nrow(plan)) rows$reason[(i + 1L):nrow(plan)] <- "host check failed inside step"
        result_status <- 2L; break
      }
      if (res$verdict %in% c("invalid", "workload_fail", "guard") ||
          (res$verdict == "gate_miss" && row$gate != "yes"))
        blocked[[campaign]] <- paste0("campaign stopped: ", row$step, " ", res$verdict)
    }
    result_status
  }, error = function(e) {
    result_status <<- 2L
    action("failure", conditionMessage(e))
    if (nrow(rows)) {
      active <- nzchar(rows$start) & !nzchar(rows$end)
      rows$end[active] <<- stamp(); rows$verdict[active] <<- "driver_error"
      rows$reason[active | rows$reason == "not reached"] <<- paste("driver failure:", scrub(conditionMessage(e)))
    }
    2L
  }, finally = {
    restored <- tryCatch({ if (!dry && window_entered) power(night_balanced); TRUE }, error = function(e) FALSE)
    action("restore", if (dry) "dry-run: would restore Balanced; no change" else if (!window_entered)
      "no change: refused before window" else if (restored) "Balanced restored" else "RESTORE FAILED: run restore_plan.R")
    dir.create(report, recursive = TRUE, showWarnings = FALSE)
    write.csv(rows, file.path(report, "steps.csv"), row.names = FALSE, na = "", fileEncoding = "UTF-8")
    write.csv(rows[rows$verdict == "skipped", c("step", "reason"), drop = FALSE], file.path(report, "not_reached.csv"), row.names = FALSE)
    write.csv(actions, file.path(report, "actions.csv"), row.names = FALSE)
    write.csv(probes, file.path(report, "preflight.csv"), row.names = FALSE)
    writeLines(c(if (dry) "DRY RUN ONLY: no step or state change executed." else "Night report.",
      sprintf("Floors: free memory > %.1f GiB; report drive free disk > %.1f GiB.", mem_floor, disk_floor),
      "Restore is the final action; inspect steps.csv and not_reached.csv.",
      if (dry) "Observed probes and simulated effective outcomes are separate in preflight.csv.",
      if (!restored) "RESTORE FAILED: human recovery required."), file.path(report, "morning.txt"))
    if (!restored) return(2L)
  })
}

if (sys.nframe() == 0L) quit(save = "no", status = night_main(commandArgs(TRUE)))
