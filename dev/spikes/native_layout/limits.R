# Additional physical boundary cases for the same relation. No product validator.
limits <- function(con, out) {
  insert <- function(id, t) {
    t$slot <- 1L
    t$domain <- "edge"
    t$parent_id <- id
    t$role <- "strategy"
    bulk(con, "probe_nodes", t)
  }
  chain <- function(n) {
    x <- list(NA_real_)
    for (i in seq_len(n)) x <- list(x)
    list(key = x[[1]])
  }
  for (d in 16:17) insert(paste0("d", d), template(chain(d)))
  # One named field containing a wide list of nulls. Root and field count.
  wide <- template(list(key = list(NULL)))
  for (n in 65536:65537) {
    x <- wide[c(1L, 2L, rep(3L, n - 2L)), ]
    x$node <- seq_len(n)
    x$len[2] <- n - 2L
    x$pos[-(1:2)] <- seq_len(n - 2L)
    insert(paste0("n", n), x)
  }
  # The oversized declaration is tiny on disk. Check actual and declared
  # counts in SQL, before asking DBI for payloads.
  x <- template(list(key = c(1, NA_real_)))
  x$len[2] <- 16777217L
  insert("oversized", x)
  x$len[2] <- 2L
  x$dbl[[2]] <- rep(c(0, -0, 3.25, NA_real_), 4194304L)
  insert("short_decl", x)
  x$len[2] <- length(x$dbl[[2]])
  timed("max vector insert", insert("vmax", x))
  dbExecute(con, "create table probe_selection(run_id varchar, position integer, source varchar,
    source_fold integer, train_score double, test_score double, primary key(run_id,position))")
  audit <- data.frame(run_id = c("run1", "run2"), position = 1L, source = c("previous","train"),
                      source_fold = 1L, train_score = c(NA_real_, 0), test_score = c(0, NA_real_))
  bulk(con, "probe_selection", audit)
  dbExecute(con, "checkpoint")
  audit
}
read_limits <- function(con, audit, out) {
  q <- function(sql) dbGetQuery(con, sql)
  got <- q("select * from probe_selection order by run_id")
  stopifnot(same(got, audit))
  print(got)
  edges <- q("with recursive walk as (
    select parent_id, node, 0 as d from probe_nodes where domain='edge' and parent=0
    union all select n.parent_id, n.node, w.d+1 from walk w join probe_nodes n
      on n.parent_id=w.parent_id and n.parent=w.node where n.domain='edge' and w.d<=17)
    select n.parent_id, count(*) as nodes, max(case when n.kind='list' then d end) depth,
    sum(if(kind='list',0,len)) declared, sum(coalesce(len(dbl),0)) actual
    from probe_nodes n join walk using(parent_id,node) where domain='edge'
    group by 1 order by 1")
  # These boundary fixtures have only double payloads. Production must check every kind.
  edges$within <- with(edges, nodes <= 65536 & depth <= 16 & declared <= 16777216 &
                         actual == declared)
  print(edges)
  part <- timed("max vector fetch", q("select dbl from probe_nodes where domain='edge'
     and parent_id='vmax' and node=2"))
  stopifnot(same(part$dbl[[1]], rep(c(0, -0, 3.25, NA_real_), 4194304L)))
  write.csv(edges, file.path(out, "bounds.csv"), row.names = FALSE)
}
