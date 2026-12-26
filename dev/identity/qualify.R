# Run once per encoding rule on the supported builds. Only digest and rlang
# are needed. Source the two isolated modules to avoid loading store code.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
root <- args[[1L]]
utf8 <- args[[2L]] == "utf8"
if (!utf8) stopifnot(Sys.setlocale("LC_ALL", "C") != "")
stopifnot(l10n_info()[["UTF-8"]] == utf8)
source(file.path(root, "R/parameter-value.R"))
source(file.path(root, "R/identity-encoding.R"))
hex <- function(x) paste(as.character(x), collapse = "")
body_hash <- function(x) {
  body <- serialize(x, NULL, version = 2L)[-(1:14)]
  digest::digest(body, algo = "sha256", serialize = FALSE)
}

# Base R values assembled without ledgr, in payload order. Verify the frozen
# hashes independently before testing constructor + writer on each build.
accent <- intToUtf8(233L)
latin <- rawToChar(as.raw(233))
Encoding(latin) <- "latin1"
unmarked <- rawToChar(charToRaw(accent))
x <- list(a = list(TRUE, NA_integer_, -0, NA_real_, NULL, character(), accent),
          b = structure(c(NA_integer_, 2L), levels = c("u", NA_character_), class = "factor"),
          c = structure(-1L, class = "Date"),
          d = structure(1, class = c("POSIXct", "POSIXt"), tzone = "UTC"))
a <- as.raw(0:31)
b <- as.raw(32:63)
pins <- c("8c50f8833f585f245a00b6dd7e1e20285e2284a8c6507eeb9e75e87b9a7f11fb",
          "889514273f8072cb51ebdcb01c5c7b88f26fa143e8d9667ade4ef77fae3f7f8e",
          "9ae68d9cf72cb5f04034c934a198bbeff42404c0715a7fcbe55e0ac7a90e2196")
stopifnot(identical(c(
  body_hash(list("ledgr.parameter", 1L, "indicator", x)),
  body_hash(list("ledgr.candidate_seed", 1L, "sweep", 42L, NULL, NULL, a, b)),
  body_hash(list("ledgr.candidate_seed", 1L, "walk_forward", 42L, 3L, "train", a, b))
), pins))
hash <- function(value) hex(ledgr_parameter_fingerprint(ledgr_parameter_value(value, "indicator"), "indicator"))
y <- rev(x)
y$a[[4L]] <- NA_real_ + 0
y$a[[7L]] <- latin
y$d <- structure(1, tzone = "UTC", class = c("POSIXct", "POSIXt"))
stopifnot(hash(y) == pins[1], ledgr_candidate_seed(42L, a, b) == 143987753L,
          ledgr_candidate_seed(42L, a, b, 3L, "train") == 451317150L,
          ledgr_candidate_seed(42L, a, b, 3L, "test") == 1589150391L)
y$a[[7L]] <- unmarked
result <- tryCatch(hash(y), ledgr_invalid_parameter_value = function(e) "refused")
stopifnot(result == if (utf8) pins[1L] else "refused")
# Windows-1252 code points at 0x80 through 0x9f. No substitution for gaps.
points <- c(8364, NA, 8218, 402, 8222, 8230, 8224, 8225,
            710, 8240, 352, 8249, 338, NA, 381, NA,
            NA, 8216, 8217, 8220, 8221, 8226, 8211, 8212,
            732, 8482, 353, 8250, 339, NA, 382, 376)
for (i in seq_along(points)) {
  s <- rawToChar(as.raw(127L + i))
  Encoding(s) <- "latin1"
  expected <- if (is.na(points[i])) "refused" else hash(list(v = intToUtf8(points[i])))
  stopifnot(tryCatch(hash(list(v = s)), ledgr_invalid_parameter_value = function(e) "refused") == expected)
}
grown <- integer()
for (i in seq_len(100L)) grown[i] <- i
keys <- c(intToUtf8(26085L), accent, "z", intToUtf8(c(101L, 769L)), "e", "ea", "a")
stopifnot(hash(list(v = grown)) == hash(list(v = 1:100)),
          identical(names(ledgr_parameter_value(stats::setNames(as.list(1:7), keys))),
                    keys[c(7, 5, 6, 4, 3, 2, 1)]))
elapsed <- system.time(for (i in seq_len(1000L)) hash(x))
cat(R.version$os, as.character(getRversion()), Sys.getlocale("LC_CTYPE"),
    Sys.getlocale("LC_COLLATE"),
    as.character(packageVersion("digest")), as.character(packageVersion("rlang")),
    "PASS", elapsed[["elapsed"]], "s per 1000 records\n")
