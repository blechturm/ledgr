# Inputs are actual author and recipient objects. Compare before any CSV rounding.
ids <- names(a$runs)
stopifnot(length(ids) == 8L, setequal(ids, names(b$runs)))
emit <- function(name, rows) write.csv(do.call(rbind, rows), file.path(out, paste0(name, ".csv")),
                                       row.names = FALSE)
parts <- function(x, y) {
  stopifnot(identical(names(x), names(y)), length(x) > 0L)
  as.data.frame(Map(function(i, j) identical(i, j, num.eq = FALSE), x, y))
}
form <- function(id) sub("-hand$", "-composed", id)
runs <- list()
compare_run <- function(path, id, x, y, tx, ty) {
  data.frame(path, id, parts(x$data, y$data), same_text = identical(tx$text, ty$text),
             same_config = identical(x$record$config, y$record$config),
             same_source = identical(x$record$source, y$record$source),
             same_fills = identical(x$data$fills$qty, y$data$fills$qty),
             from = x$record$qty, to = y$record$qty)
}
for (id in ids) {
  runs[[length(runs)+1L]] <- compare_run("recovery", id, a$runs[[id]], b$runs[[id]],
                                          a$texts[[id]], b$texts[[id]])
  for (stage in c("author", "reader")) {
    block <- if (stage == "author") a else b
    pair <- function(kind, other) compare_run(paste(stage, kind), id, block$runs[[id]],
      block$runs[[other]], block$texts[[id]], block$texts[[other]])
    if (endsWith(id, "-hand")) runs[[length(runs)+1L]] <- pair("forms", form(id))
    if (startsWith(id, "base-")) runs[[length(runs)+1L]] <- pair("edit", sub("^base-", "edit-", id))
  }
}
emit("comparisons", runs)
sweep_rows <- matches <- list()
for (id in ids) {
  for (mode in c("serial", "workers")) {
    x <- a$sweeps[[id]][[mode]]
    r <- x$rows
    stopifnot(length(r$status) == 2, all(r$status == "DONE"), !anyNA(r$execution_seed),
              length(x$returns$ts_utc) > 0L, all(vapply(x$provenance, function(p)
                identical(p$strategy_hash, a$runs[[id]]$record$source), logical(1))))
    sweep_rows[[length(sweep_rows)+1L]] <- data.frame(id, mode, candidate = r$candidate_id,
      goal = vapply(r$params, function(p) p$goal, numeric(1)), seed = r$execution_seed,
      status = r$status, equity = r$final_equity, total_return = sprintf("%.17g", r$total_return),
      warnings = vapply(r$warnings, function(w) paste(w, collapse = "/"), character(1)),
      error = r$error_class)
    against <- function(path, y) {
      eq <- parts(x$rows, y$rows)
      data.frame(path, id, candidates = all(unlist(eq)),
        differences = paste(names(eq)[!unlist(eq)], collapse = "/"),
        same_seeds = eq$execution_seed, same_params = eq$params,
        same_returns = identical(x$returns, y$returns, num.eq = FALSE),
        same_trades = identical(x$trades, y$trades, num.eq = FALSE))
    }
    if (mode == "serial") matches[[length(matches)+1L]] <- against("serial vs workers", a$sweeps[[id]]$workers)
    if (endsWith(id, "-hand")) matches[[length(matches)+1L]] <- against(paste(mode, "forms"), a$sweeps[[form(id)]][[mode]])
  }
}
emit("candidates", sweep_rows)
emit("sweeps", matches)
