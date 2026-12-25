# Current libraries only. Run in separate Rscript processes for each R patch.
Sys.setenv(TZ = "UTC")
# Additional historical observations need only base R, never a package install.
sample_record <- function() list(weights = c(front = 1, back = 2),
  kind = factor(c("b", NA), levels = c("b", "a")),
  cutoff = as.POSIXct("2024-01-01", tz = "UTC"),
  risk = list(max = 1:10, absent = NULL), since = as.Date("2024-01-01"))
if ("base-only" %in% commandArgs(TRUE)) {
  a <- serialize(sample_record(), NULL, version = 2L, xdr = TRUE)
  cat(as.character(getRversion()), paste(sprintf("%02x", as.integer(a)), collapse = ""), "\n")
  quit(save = "no")
}
suppressPackageStartupMessages(library(ledgr))
cat(R.version.string, "\n")
for (p in c("ledgr", "digest", "rlang", "duckdb", "DBI"))
  cat(p, as.character(packageVersion(p)), "\n")
bytes <- function(x, v) serialize(x, NULL, version = v, xdr = TRUE)
key <- function(x) digest::digest(x, algo = "sha256", serializeVersion = 2L, skip = "auto")
identity_probe <- function() {
  w <- c(front = 1, back = 2)
  f <- factor(c("b", NA), levels = c("b", "a"))
  other <- f
  attributes(other) <- rev(attributes(f))
  pos <- as.numeric("0")
  neg <- -pos
  utf <- enc2utf8("caf\u00e9")
  latin <- iconv(utf, from = "UTF-8", to = "latin1")
  x <- sample_record()
  a <- bytes(x, 2L)
  cat("raw v2", digest::digest(a, algo = "sha256", serialize = FALSE),
      "\ndigest v2", key(x), "\nrlang", rlang::hash(x), "\n")
  cat("header omitted", identical(key(x), digest::digest(a[-seq_len(14L)], algo = "sha256",
                                                         serialize = FALSE)), "\n")
  compare <- function(label, a, b) {
    cat(label, identical(a, b, num.eq = FALSE), identical(bytes(a, 2), bytes(b, 2)),
        identical(bytes(a, 3), bytes(b, 3)), identical(key(a), key(b)),
        identical(rlang::hash(a), rlang::hash(b)), "\n")
  }
  cat("pair identical_bits XDR2 XDR3 digest2 rlang\n")
  compare("order", w, rev(w))
  compare("shape", c(1, 2), list(1, 2))
  compare("sequence", 1:10, c(1:10))
  compare("factor_attributes", f, other)
  # Reconstruct only this pair in a fixed order to isolate attribute order.
  rebuild <- function(z) structure(as.integer(z), levels = levels(z), class = "factor")
  compare("factor_fixed", rebuild(f), rebuild(other))
  compare("text_marks", utf, latin)
  compare("utf8", utf, enc2utf8(latin))
  compare("zero", pos, neg)
  compare("missing", NA_integer_, NA_real_)
  compare("names", 2L, c(window = 2L))
  compare("empty", NULL, integer())
  cat("parameter pair, ledgr current, digest v2\n")
  for (p in list(list(weights = w), list(weights = rev(w)))) {
    z <- ledgr:::ledgr_strategy_params_info(p)
    cat(z$hash, key(z$value), "\n")
  }
  invisible(x)
}
identity_probe()
if ("profile" %in% commandArgs(TRUE)) {
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
  source(file.path(here, "encoding.R"))
  old <- function(x) digest::digest(typed_write(x), algo = "sha256", serialize = FALSE)
  measure <- function(f, value, n) {
    for (i in seq_len(30)) f(value)
    t <- as.numeric(Sys.time())
    for (i in seq_len(n)) f(value)
    (as.numeric(Sys.time()) - t) * 1e6 / n
  }
  for (value in list(list(qty = 11L), list(universe = sprintf("I%03d", 1:100), cash = 1e6,
      pulse = "EOD", seed = 1L, timing = "next_open", strategy = list(qty = 11L), feature = list()))) {
    n <- if (length(value) == 1) 2000L else 250L
    clocks <- matrix(0, 6, 2, dimnames = list(NULL, c("digest_v2", "spike_writer")))
    for (i in 1:6) for (j in if (i %% 2) 1:2 else 2:1)
      clocks[i, j] <- measure(list(key, old)[[j]], value, n)
    print(apply(clocks, 2, quantile, probs = c(0, 0.5, 1)))
  }
}
