# Rscript --vanilla runner.R <scratch output directory> [gut]
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "probe.R"))
source(file.path(here, "limits.R"))
args <- commandArgs(TRUE)
out <- args[[1]]
if (!dir.exists(out)) dir.create(out, recursive = TRUE)
timed <- function(label, expr) {
  t <- proc.time()[["elapsed"]]
  value <- force(expr)
  cat(label, proc.time()[["elapsed"]] - t, "s\n")
  value
}
# proto: Spike 4's reader and fingerprint, no production admission or writer.
template <- function(v) {
  a <- flatten("case", v, NA_integer_)
  a$hash <- a$seed <- a$id <- NULL
  a$pos <- as.integer(ave(a$node, a$parent, FUN = seq_along))
  a$len <- lengths(a$ints) + lengths(a$dbl) + lengths(a$chars) + lengths(a$flags)
  a$len[a$kind == "list"] <- tabulate(a$parent, nrow(a))[a$kind == "list"]
  a
}
bulk <- function(con, table, x) {
  duckdb::duckdb_register(con, "batch", x)
  on.exit(duckdb::duckdb_unregister(con, "batch"))
  dbExecute(con, paste("insert into", table, "by name select * from batch"))
}
# Derive 1,000 effective pairs. Include non-ASCII names, repeated labels and typed empties.
pair <- function(i) list(strategy = list(a = as.integer((i - 1L) %/% 2L), z = make_record()),
                         feature = list(n = 2L + i %% 2L))
build <- function(n) {
  val <- lapply(seq_len(n), function(i) normalize(pair(i)))
  heads <- data.frame(slot = seq_len(n), label = paste0("Δ", seq_len(n)),
    strategy = vapply(val, function(x) fingerprint(x$strategy), ""),
    feature = vapply(val, function(x) fingerprint(x$feature), ""))
  project <- function(role) {
    t <- template(val[[1]][[role]])
    z <- t[rep(seq_len(nrow(t)), n), , drop = FALSE]
    z$slot <- rep(seq_len(n), each = nrow(t))
    z$role <- role
    z$ints[z$node == 2L] <- lapply(val, function(x) x[[role]][[1]])
    z
  }
  list(values = val, heads = heads, rows = rbind(project("strategy"), project("feature")))
}
restore <- function(con, domain, gut) {
  where <- sprintf(" where domain = '%s' and parent_id = 'one'", domain)
  heads <- dbGetQuery(con, paste("select * from probe_owner", where, "order by slot"))
  rows <- dbGetQuery(con, paste("select * from probe_nodes", where, "order by role, slot, node"))
  read_role <- function(role) {
    y <- rows[rows$role == role, ]
    parts <- split(seq_len(nrow(y)), y$slot)
    unname(lapply(parts, function(ii) inflate(y[ii, ], gut)))
  }
  s <- read_role("strategy")
  f <- read_role("feature")
  # Probe the mark difference separately. Identical values can serialize differently.
  cat("input and restored character marks", Encoding(pair(1L)$strategy$z$d[1]),
      Encoding(s[[1]]$z$d[1]), "unconstructed author and stored value hash equal",
      identical(fingerprint(pair(1L)$strategy), fingerprint(s[[1]])), "\n")
  normalized <- lapply(s, function(x) normalize(list(strategy = x, feature = list()))$strategy)
  list(heads = heads, pairs = unname(Map(function(strategy, feature) list(strategy = strategy,
    feature = feature), s, f)), hashes = sum(heads$strategy == vapply(normalized, fingerprint, "") &
                                              heads$feature == vapply(f, fingerprint, "")))
}
run <- function() {
  path <- tempfile(fileext = ".duckdb")
  fixture(path)
  original <- file.size(path)
  con <- dbConnect(duckdb::duckdb(), path)
  on.exit(if (dbIsValid(con)) dbDisconnect(con, shutdown = TRUE))
  root <- dbGetQuery(con, "select snapshot_hash from snapshots")
  dbExecute(con, "create table probe_owner(domain varchar, parent_id varchar, slot integer,
    label varchar, strategy varchar, feature varchar, primary key(domain, parent_id, slot),
    unique(domain, parent_id, strategy, feature))")
  dbExecute(con, "create table probe_nodes(domain varchar, parent_id varchar, slot integer,
    role varchar, node integer, parent integer, pos integer, kind varchar, len integer,
    named boolean, labels varchar[], dictionary varchar[], ints integer[], dbl double[],
    chars varchar[], flags boolean[], primary key(domain, parent_id, slot, role, node))")
  batch <- timed("assemble", build(1000L))
  cat("projected R bytes", as.numeric(object.size(batch$rows)), "\n")
  domains <- c("sweep", "session")
  for (domain in domains) {
    owners <- transform(batch$heads, domain = domain, parent_id = "one")
    nodes <- transform(batch$rows, domain = domain, parent_id = "one")
    timed(domain, dbWithTransaction(con, {
      bulk(con, "probe_owner", owners)
      bulk(con, "probe_nodes", nodes[rev(seq_len(nrow(nodes))), ])
    }))
    dbExecute(con, "checkpoint")
    cat(domain, "file bytes", file.size(path), "original", original, "\n")
  }
  audit <- limits(con, out)
  dbDisconnect(con, shutdown = TRUE)
  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(path, copy))
  s <- timed("verified copy", ledgr_snapshot_open(copy, "case", verify = TRUE))
  ledgr_snapshot_close(s)
  con <- dbConnect(duckdb::duckdb(), copy, read_only = TRUE)
  stopifnot(identical(root, dbGetQuery(con, "select snapshot_hash from snapshots")))
  cat("standalone owner query", nrow(dbGetQuery(con, "select slot, strategy, feature
    from probe_owner where domain='session'")), "\n")
  sizes <- dbGetQuery(con, "select domain, count(*) as n from probe_nodes group by domain")
  result <- lapply(domains, function(domain) {
    back <- timed(paste("restore", domain), restore(con, domain, "gut" %in% args))
    single <- timed("single", dbGetQuery(con, paste("select * from probe_nodes where domain = ?",
      "and parent_id='one' and slot=1000 and role='feature' order by node"), params = list(domain)))
    data.frame(domain, owners = nrow(back$heads), nodes = sizes$n[sizes$domain == domain],
               labels = identical(back$heads$label, owners$label),
               exact_pairs = sum(mapply(same, batch$values, back$pairs)), exact_hashes = back$hashes,
               selective = same(inflate(single), batch$values[[1000]]$feature))
  })
  print(do.call(rbind, result))
  read_limits(con, audit, out)
  write.csv(do.call(rbind, result), file.path(out, "pairs.csv"), row.names = FALSE)
}
run()
