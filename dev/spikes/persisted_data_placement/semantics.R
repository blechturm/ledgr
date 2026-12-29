# C3 probe, part 2: where plain R and DuckDB give different answers to the
# same relational question. No ledgr code runs here; this isolates the
# dependency behaviour a placement change would inherit.
#
# Usage: Rscript dev/spikes/persisted_data_placement/semantics.R <out dir>
# Writes semantics.csv (one row per check) and semantics_env.csv.
# Small: about 2 million rows at most, well under 1 GB, a few seconds.

out_dir <- commandArgs(trailingOnly = TRUE)[1L]
stopifnot(!is.na(out_dir), dir.exists(out_dir))
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
q <- function(sql) DBI::dbGetQuery(con, sql)
rows <- list()
note <- function(case, check, r, duckdb, agree = identical(r, duckdb)) {
  show <- function(x) paste(format(x, digits = 17), collapse = " ")
  rows[[length(rows) + 1L]] <<- data.frame(case = case, check = check, r = show(r), duckdb = show(duckdb),
    agree = agree, stringsAsFactors = FALSE)
}
bits <- function(x) sprintf("%a", x)

# (a) Order of string identifiers.
ids <- c("AAPL", "aapl", "A_B", "A-B", "A.B", "A1", "A10", "A2", "Z", "a", "B", "_X", "brk.b", "BRK.A",
  "BRK_B", "0700.HK", "1A", enc2utf8("\u00c4B"), enc2utf8("\u00c9"))
DBI::dbWriteTable(con, "ids", data.frame(id = ids, stringsAsFactors = FALSE))
sql_order <- q("SELECT id FROM ids ORDER BY id")$id
note("identifier order", "R sort() in the session locale", sort(ids), sql_order)
note("identifier order", "R sort(method = 'radix')", sort(ids, method = "radix"), sql_order)
note("identifier order", "R order() after enc2native in C locale (stringi-free)",
  ids[order(ids, method = "radix")], sql_order)
note("identifier order", "SQL min(id) against R min(id)", min(ids), q("SELECT min(id) AS m FROM ids")$m)

# (b) Missing and non-finite doubles.
x <- c(1, NA, NaN, Inf, -Inf, 0, -0, 2)
DBI::dbWriteTable(con, "nf", data.frame(i = seq_along(x), x = x))
back <- q("SELECT x FROM nf ORDER BY i")$x
note("non-finite", "NA survives a round trip as NA (not NaN)", which(is.na(x) & !is.nan(x)), which(is.na(back) & !is.nan(back)))
note("non-finite", "NaN survives a round trip as NaN", which(is.nan(x)), which(is.nan(back)))
note("non-finite", "ascending order of row ids (R order() default, SQL ORDER BY x)", order(x),
  as.integer(q("SELECT i FROM nf ORDER BY x, i")$i))
note("non-finite", "max ignoring missing (R max(na.rm = TRUE), SQL max())", max(x, na.rm = TRUE), q("SELECT max(x) AS m FROM nf")$m)
note("non-finite", "sum ignoring missing (R sum(na.rm = TRUE), SQL sum())", sum(x[1:2], 2, na.rm = TRUE),
  q("SELECT sum(x) AS s FROM nf WHERE i IN (1, 2, 8)")$s)
note("non-finite", "count of rows equal to NaN (R sum(x == NaN), SQL WHERE x = 'NaN')", sum(x == NaN, na.rm = TRUE),
  as.numeric(q("SELECT count(*) AS n FROM nf WHERE x = 'NaN'::DOUBLE")$n))
note("non-finite", "distinct non-missing values (R unique(), SQL DISTINCT): count", length(unique(x[!is.na(x)])),
  as.integer(q("SELECT count(DISTINCT x) AS n FROM nf")$n))
note("non-finite", "sign of negative zero survives a round trip", bits(1 / x[7]), bits(1 / back[7]))

# (c) Row order when the ORDER BY key has ties, and with no ORDER BY at all.
n <- 2000000L
DBI::dbExecute(con, sprintf("CREATE TABLE ties AS SELECT (i %% 1000)::INTEGER AS k, i AS payload FROM range(%d) t(i)", n))
tie_order <- function(threads, sql) {
  DBI::dbExecute(con, sprintf("SET threads = %d", threads))
  digest::digest(q(sql)$payload, algo = "xxhash64")
}
for (sql in c("SELECT payload FROM ties ORDER BY k", "SELECT payload FROM ties",
  "SELECT min(payload) AS payload FROM ties GROUP BY k", "SELECT payload FROM ties WHERE payload % 7 = 0")) {
  h <- c(vapply(c(1L, 8L, 8L, 8L), tie_order, "", sql = sql))
  note("row order", paste0("same rows in same order at 1 thread and three 8-thread repeats: ", sql), h[[1L]], unique(h[-1L]),
    agree = length(unique(h)) == 1L)
}
DBI::dbExecute(con, "SET preserve_insertion_order = false")
h <- c(vapply(c(1L, 8L, 8L, 8L), tie_order, "", sql = "SELECT payload FROM ties WHERE payload % 7 = 0"))
note("row order", "same filter with preserve_insertion_order = false", h[[1L]], unique(h[-1L]), agree = length(unique(h)) == 1L)
DBI::dbExecute(con, "SET preserve_insertion_order = true")

# (d) Floating-point aggregation order.
set.seed(20261228)
v <- rnorm(n) * 10^sample(-6:6, n, replace = TRUE)
DBI::dbWriteTable(con, "vals", data.frame(i = seq_len(n), g = seq_len(n) %% 50L, v = v))
plain <- 0
for (value in v) plain <- plain + value
sql_sum <- function(threads) {
  DBI::dbExecute(con, sprintf("SET threads = %d", threads))
  bits(q("SELECT sum(v) AS s FROM vals")$s)
}
sums <- c(t1 = sql_sum(1L), t2 = sql_sum(2L), t8a = sql_sum(8L), t8b = sql_sum(8L), t8c = sql_sum(8L))
note("float sum", "R sum() (long double accumulator) against SQL sum() at 1 thread", bits(sum(v)), sums[["t1"]])
note("float sum", "plain left-to-right double loop against SQL sum() at 1 thread", bits(plain), sums[["t1"]])
note("float sum", "collapse::fsum() against SQL sum() at 1 thread", bits(collapse::fsum(v)), sums[["t1"]])
note("float sum", "SQL sum() identical across 1, 2 and three 8-thread runs", sums[["t1"]], unique(sums[-1L]),
  agree = length(unique(sums)) == 1L)
note("float sum", "SQL fsum() (Kahan) identical across 1, 2 and 8 threads", {
  DBI::dbExecute(con, "SET threads = 1"); bits(q("SELECT fsum(v) AS s FROM vals")$s) }, {
  DBI::dbExecute(con, "SET threads = 8"); bits(q("SELECT fsum(v) AS s FROM vals")$s) })
grouped <- function(threads) {
  DBI::dbExecute(con, sprintf("SET threads = %d", threads))
  digest::digest(bits(q("SELECT g, sum(v) AS s FROM vals GROUP BY g ORDER BY g")$s), algo = "xxhash64")
}
g <- c(grouped(1L), grouped(8L), grouped(8L))
note("float sum", "grouped SQL sum() bit-identical at 1 and two 8-thread runs", g[[1L]], unique(g[-1L]), agree = length(unique(g)) == 1L)
r_grouped <- vapply(split(v, seq_len(n) %% 50L), sum, 0)
DBI::dbExecute(con, "SET threads = 1")
note("float sum", "grouped R sum() by split() against grouped SQL sum() at 1 thread: groups that differ", 0L,
  sum(bits(unname(r_grouped)) != bits(q("SELECT g, sum(v) AS s FROM vals GROUP BY g ORDER BY g")$s)))
ordered <- function(threads) {
  DBI::dbExecute(con, sprintf("SET threads = %d", threads))
  bits(q("SELECT sum(v ORDER BY i) AS s FROM vals")$s)
}
note("float sum", "SQL sum(v ORDER BY i) at 1 and 8 threads", ordered(1L), ordered(8L))
note("float sum", "SQL sum(v ORDER BY i) against the plain left-to-right loop", bits(plain), ordered(8L))

# (e) Timestamps, integers and literal types.
ts <- as.POSIXct("2024-03-15 14:31:00", tz = "UTC") + c(0, 0.5, 0.123456, 0.1234567, 1e-7)
DBI::dbWriteTable(con, "ts", data.frame(i = seq_along(ts), ts = ts))
ts_back <- q("SELECT ts FROM ts ORDER BY i")$ts
note("types", "POSIXct seconds survive a TIMESTAMP round trip exactly: rows that differ", 0L, sum(as.numeric(ts) != as.numeric(ts_back)))
note("types", "time zone attribute after the round trip", "UTC", paste(attr(ts_back, "tzone"), collapse = ""))
note("types", "class of count(*) in R", "integer", class(q("SELECT count(*) AS n FROM ts")$n))
note("types", "class of sum(INTEGER) in R", "integer", class(q("SELECT sum(i) AS n FROM ts")$n))
note("types", "BIGINT 2^53 + 1 returned exactly", "9007199254740993", format(q("SELECT 9007199254740993::BIGINT AS b")$b, scientific = FALSE))
note("types", "0.1 + 0.2 == 0.3 (R doubles; SQL decimal literals)", 0.1 + 0.2 == 0.3, q("SELECT 0.1 + 0.2 = 0.3 AS e")$e)
note("types", "type of the SQL literal 0.1", "double", q("SELECT typeof(0.1) AS t")$t)
note("types", "7 / 2 (R numeric; SQL integer literals)", 7 / 2, q("SELECT 7 / 2 AS d")$d)

utils::write.csv(do.call(rbind, rows), file.path(out_dir, "semantics.csv"), row.names = FALSE, fileEncoding = "UTF-8")
utils::write.csv(data.frame(key = c("R", "duckdb", "DBI", "collapse", "LC_COLLATE", "os", "logical_cores"),
  value = c(R.version.string, as.character(utils::packageVersion("duckdb")), as.character(utils::packageVersion("DBI")),
    as.character(utils::packageVersion("collapse")), Sys.getlocale("LC_COLLATE"), paste(Sys.info()[c("sysname", "release")], collapse = " "),
    as.character(parallel::detectCores()))), file.path(out_dir, "semantics_env.csv"), row.names = FALSE, fileEncoding = "UTF-8")
print(do.call(rbind, rows)[c("case", "check", "agree")], right = FALSE)
