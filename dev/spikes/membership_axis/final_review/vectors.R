# Stage 8 final review: recompute the synthesis member_digest test vectors
# independently, in R (openssl or digest) and in DuckDB sha256().
# Usage: Rscript vectors.R [installed ledgr library]
lib <- commandArgs(trailingOnly = TRUE)
if (length(lib)) .libPaths(c(lib[[1L]], .libPaths()))

frame <- function(ids) {
  raw <- lapply(ids, function(x) {
    b <- charToRaw(enc2utf8(x))
    c(charToRaw(as.character(length(b))), charToRaw(":"), b)
  })
  if (length(raw)) do.call(c, raw) else raw(0)
}
payload <- function(ids) c(charToRaw("ledgr:membership-axis:1"), as.raw(0x0a), frame(ids))

sha_r <- if (requireNamespace("openssl", quietly = TRUE)) {
  function(r) paste(as.character(openssl::sha256(r)), collapse = "")
} else {
  function(r) digest::digest(r, algo = "sha256", serialize = FALSE)
}

e <- intToUtf8(0xE9)
cases <- list(
  "Empty" = character(0),
  "A,BC" = c("A", "BC"),
  "AB,C" = c("AB", "C"),
  "A:,e-acute" = c("A:", e),
  "e-acute,A:" = c(e, "A:")
)
expected <- c(
  "9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2",
  "109c7d7574bfde8577511c0b8701c5a6b7c381b01188b9c3393ba77a79f2ef07",
  "b63aa0a8684d461e9453ba2d4e843d9aab18ec61b28fd58eec92708351e4f8db",
  "6a95280c28d84fc8ea6584e915506e675ff8dcb9ba2814bd75eac196ab7e23ea",
  "72a91a663a2e0596720883a658aacfbb32223946512b11f0659547096ba173da"
)
expected_frames <- c("", "313a41323a4243", "323a4142313a43", "323a413a323ac3a9", "323ac3a9323a413a")

con <- DBI::dbConnect(duckdb::duckdb())
out <- do.call(rbind, Map(function(nm, ids, exp, fexp) {
  p <- payload(ids)
  r_hex <- sha_r(p)
  fr <- paste(as.character(frame(ids)), collapse = "")
  # DuckDB: build the payload as a BLOB from hex, hash it.
  hexp <- paste(as.character(p), collapse = "")
  sql <- sprintf("SELECT sha256(unhex('%s')) AS h", hexp)
  d_hex <- DBI::dbGetQuery(con, sql)$h
  data.frame(case = nm, frame_hex = fr, frame_ok = identical(fr, fexp),
    r_ok = identical(r_hex, exp), duckdb_ok = identical(d_hex, exp),
    r_digest = r_hex, stringsAsFactors = FALSE)
}, names(cases), cases, expected, expected_frames))
DBI::dbDisconnect(con, shutdown = TRUE)
print(out[, c("case", "frame_hex", "frame_ok", "r_ok", "duckdb_ok")], row.names = FALSE)
cat("hash backend:", if (requireNamespace("openssl", quietly = TRUE)) "openssl" else "digest", "\n")
cat("duckdb:", as.character(utils::packageVersion("duckdb")), "\n")
cat("ALL_OK:", all(out$frame_ok, out$r_ok, out$duckdb_ok), "\n")
