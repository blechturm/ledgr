# Child process of runner.R. Only exchange bytes made in this invocation.
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "encoding.R"))
source(file.path(here, "observe.R"))
phase <- args[1L]
scratch <- args[2L]
versions <- args[3:4]
ver <- as.character(getRversion())
stopifnot(ver %in% versions)
if ("gut" %in% args) {
  # Deliberately lose the user's order on read, without changing either writer.
  original_read <- typed_read
  typed_read <- function(bytes) {
    y <- original_read(bytes)
    if (!is.null(names(y$weights))) y$weights <- y$weights[order(names(y$weights))]
    y
  }
}
write_record <- function(kind, rows) {
  write.csv(do.call(rbind, rows), file.path(scratch, paste0(kind, "-", ver, ".csv")), row.names = FALSE)
}
payload <- function(version, arm, key) file.path(scratch, paste(version, arm, key, sep = "-"))
economics <- function(x, y) c(fills = identical(x$fills, y$fills), equity = identical(x$equity, y$equity))
inputs <- list(
  front = list(weights = c(front = 1, back = 2)),
  back = list(weights = c(back = 2, front = 1)),
  vector = list(weights = c(1, 2)), pair = list(weights = list(1, 2)),
  sequence = list(weights = 1:2), literal = list(weights = c(1L, 2L)),
  optional = list(weights = c(1, 2), settings = list(span = 2L, cutoff = NULL)),
  date = list(weights = c(1, 2), cutoff = as.Date("2024-12-31")),
  factor = list(weights = c(1, 2), side = factor("long", levels = c("flat", "long"))),
  mixed = list(weights = c(1, 2), settings = list(side = c("hold", "buy"), allow = FALSE,
                                                  lots = 1:20, cap = 2.5))
)
study <- function() {
  s <- snapshot()
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) {
    target <- ctx$flat()
    target[] <- if (is.list(params$weights)) 2 else params$weights[[1L]]
    target
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  runs <- lapply(names(inputs), function(key) observe(ex, paste(phase, ver, key, sep = "-"), inputs[[key]]))
  names(runs) <- names(inputs)
  writers <- list(base = base_write, typed = typed_write)
  readers <- list(base = unserialize, typed = typed_read)
  records <- routes <- list()
  for (arm in names(writers)) {
    encode <- writers[[arm]]
    decode <- readers[[arm]]
    bytes <- lapply(runs, function(x) encode(x$value))
    if (phase == "send") {
      for (key in names(runs)) {
        writeBin(bytes[[key]], payload(ver, arm, key))
        if ("profile" %in% args && key %in% c("front", "mixed")) {
          profile(ver, arm, key, "write", encode, runs[[key]]$value)
          profile(ver, arm, key, "read", decode, bytes[[key]])
        }
      }
      next
    }
    for (keys in list(c("front", "back"), c("vector", "pair"), c("sequence", "literal"))) {
      a <- runs[[keys[1]]]
      b <- runs[[keys[2]]]
      eq <- identical(a$value, b$value)
      routes[[length(routes) + 1L]] <- data.frame(runtime = ver, arm, a = keys[1], b = keys[2],
        same_value = eq, same_bytes = identical(bytes[[keys[1]]], bytes[[keys[2]]]),
        same_economics = all(economics(a, b)), qty_a = a$fills$qty, qty_b = b$fills$qty,
        end_a = tail(a$equity$equity, 1L), end_b = tail(b$equity$equity, 1L))
    }
    for (sender in versions) for (key in names(runs)) {
      file <- payload(sender, arm, key)
      incoming <- readBin(file, "raw", n = file.size(file))
      local <- bytes[[key]]
      different <- if (length(incoming) == length(local)) {
        paste(which(incoming != local), collapse = " ")
      } else "length"
      restored <- decode(incoming)
      fresh <- observe(ex, paste("restore", arm, sender, ver, key, sep = "-"), restored)
      original <- runs[[key]]
      same <- economics(original, fresh)
      records[[length(records) + 1L]] <- data.frame(sender, receiver = ver, arm, input = key,
        size = length(incoming), prefix = paste(head(incoming, 14L), collapse = ""),
        same_bytes = identical(incoming, local), differing_positions = different,
        same_value = identical(original$value, restored), readmitted = identical(fresh$value, restored),
        same_reencoding = identical(encode(restored), incoming), same_fills = same[[1L]],
        same_equity = same[[2L]], qty = fresh$fills$qty, final = tail(fresh$equity$equity, 1L))
    }
  }
  if (phase == "receive") {
    write_record("exchange", records)
    write_record("pairs", routes)
  }
  write.csv(data.frame(runtime = ver, phase, platform = R.version$platform, locale = Sys.getlocale("LC_CTYPE"),
    ledgr = as.character(packageVersion("ledgr")), duckdb = as.character(packageVersion("duckdb")),
    yyjsonr = as.character(packageVersion("yyjsonr")), debug = Sys.getenv("LEDGR_INTERNAL_DEBUG")),
    file.path(scratch, paste0(phase, "-", ver, ".csv")), row.names = FALSE)
}
profile <- function(ver, arm, key, op, fun, value) {
  force(value)
  for (i in seq_len(100L)) fun(value)
  count <- if (arm == "base") 20000L else 1000L
  elapsed <- replicate(5L, {
    start <- Sys.time()
    for (i in seq_len(count)) fun(value)
    as.numeric(difftime(Sys.time(), start, units = "secs")) / count
  })
  log <- tempfile()
  Rprofmem(log)
  tryCatch(for (i in seq_len(100L)) fun(value), finally = Rprofmem(NULL))
  entries <- grep("^[0-9]+", readLines(log), value = TRUE)
  sizes <- as.numeric(sub(" .*", "", entries))
  cat(ver, arm, key, op, "median_us", median(elapsed) * 1e6, "allocations", length(sizes)/100,
      "allocated_B", sum(sizes)/100, "\n")
}
study()
