# Footgun probe for shared test fixtures: build once, copy per test.
.libPaths(c("C:/Users/maxth/ledgr-wt/cut28-scratch/lib-ci", .libPaths()))
suppressPackageStartupMessages(library(ledgr))
say <- function(...) cat(sprintf(...), "\n")
d <- tempfile("fx"); dir.create(d)
bars <- ledgr_sim_bars(3L, 30L, seed = 1L, start = "2021-01-04", instrument_prefix = "A")
pa <- file.path(d, "a.duckdb")
sa <- ledgr_snapshot_from_df(bars, db_path = pa)
say("1. files after build, before close: %s", paste(list.files(d), collapse = ", "))
info_a <- ledgr_snapshot_info(sa)
close(sa)
say("   files after close: %s", paste(list.files(d), collapse = ", "))

# 2. a copy has the same identity
pb <- file.path(d, "b.duckdb"); pc <- file.path(d, "c.duckdb")
invisible(file.copy(pa, pb)); invisible(file.copy(pa, pc))
sb <- ledgr_snapshot_open(pb)
info_b <- ledgr_snapshot_info(sb)
say("2. snapshot_id equal: %s; hash equal: %s", identical(info_a$snapshot_id, info_b$snapshot_id),
    identical(info_a$snapshot_hash, info_b$snapshot_hash))

# 3. runs on two copies: same result, each store sees only its own run
strat <- function(ctx, params) { t <- ctx$flat(); t[[1L]] <- 5; t }
run_on <- function(snap, id) {
  e <- ledgr_experiment(snap, strat, opening = ledgr_opening(cash = 1e4), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(e, run_id = id); eq <- ledgr_results(bt, "equity"); h <- ledgr_run_info(snap, id)$config_hash
  close(bt); list(eq = eq, hash = h)
}
rb <- run_on(sb, "r1")
sc <- ledgr_snapshot_open(pc)
rc <- run_on(sc, "r1")
say("3. equity identical: %s; config_hash identical: %s", identical(rb$eq, rc$eq), identical(rb$hash, rc$hash))
say("   runs listed in b: %d, c: %d", nrow(ledgr_run_list(sb)), nrow(ledgr_run_list(sc)))
close(sb); close(sc)
sa2 <- ledgr_snapshot_open(pa)
say("   runs listed in the original a: %d", nrow(ledgr_run_list(sa2)))

# 4. copy while the original is open
pd <- file.path(d, "d.duckdb")
ok <- tryCatch(file.copy(pa, pd), error = function(e) conditionMessage(e))
say("4. copy while a is open: %s", format(ok))
sd <- tryCatch(ledgr_snapshot_open(pd), error = function(e) e)
say("   open that copy: %s", if (inherits(sd, "error")) conditionMessage(sd) else "ok")
if (!inherits(sd, "error")) close(sd)
close(sa2)

# 5. a run handle after close: what can still be read?
se <- ledgr_snapshot_open(pb)
e <- ledgr_experiment(se, strat, opening = ledgr_opening(cash = 1e4), cost_model = ledgr_cost_zero())
bt <- ledgr_run(e, run_id = "r5")
close(bt)
r <- tryCatch(nrow(ledgr_results(bt, "equity")), error = function(e) paste("error:", conditionMessage(e)))
say("5. results from a closed handle: %s", r)
close(se)

# 6. tamper a copy after it was verified in this session
pf <- file.path(d, "f.duckdb"); invisible(file.copy(pa, pf))
sf <- ledgr_snapshot_open(pf); close(sf)
con <- DBI::dbConnect(duckdb::duckdb(), pf)
tabs <- DBI::dbListTables(con)
bt_tab <- intersect(c("snapshot_bars", "bars"), tabs)[1]
DBI::dbExecute(con, sprintf("UPDATE %s SET close = close + 1 WHERE rowid = 0", bt_tab))
DBI::dbDisconnect(con, shutdown = TRUE)
r6 <- tryCatch({ s <- ledgr_snapshot_open(pf); close(s); "opened (tamper NOT detected)" },
               error = function(e) paste("refused:", class(e)[1]))
say("6. reopen after tampering a verified copy (table %s): %s", bt_tab, r6)
say("   tables: %s", paste(tabs, collapse = ", "))

# 6b. control: tamper a fresh copy before its first open in this session
pg <- file.path(d, "g.duckdb"); invisible(file.copy(pa, pg))
con <- DBI::dbConnect(duckdb::duckdb(), pg)
DBI::dbExecute(con, "UPDATE snapshot_bars SET close = close + 1 WHERE rowid = 0")
DBI::dbDisconnect(con, shutdown = TRUE)
r6b <- tryCatch({ s <- ledgr_snapshot_open(pg); close(s); "opened (tamper NOT detected)" },
                error = function(e) paste("refused:", class(e)[1]))
say("6b. tamper before first open: %s", r6b)
# 6c. the verified copy f in a fresh process
r6c <- system2(file.path(R.home("bin"), "Rscript"), c("-e", shQuote(sprintf(
  ".libPaths(c('C:/Users/maxth/ledgr-wt/cut28-scratch/lib-ci', .libPaths())); suppressPackageStartupMessages(library(ledgr)); cat(tryCatch({ s <- ledgr_snapshot_open('%s'); close(s); 'opened' }, error = function(e) paste('refused:', class(e)[1])))", pf))),
  stdout = TRUE, stderr = FALSE)
say("6c. the tampered copy f in a fresh process: %s", paste(r6c, collapse = " "))
