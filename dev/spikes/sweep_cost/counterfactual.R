# Disposable R process only. Leave the engine, seeds, typed evidence and write path alone.
stopifnot(arm == "C", mode %in% c("bulk", "both", "verify", "gut"))
ns <- asNamespace("ledgr")
original <- get("ledgr_sweep_row", ns)
# Evaluate the package's own row arguments as a named list instead of a tibble expression.
# Keep the conversions, nested lists, column order and one-row tibble class.
fast <- original
expr <- as.list(body(original)[[2]])
stopifnot(identical(expr[[1]], quote(tibble::tibble)), identical(expr[[5]], quote(!!!evaluation)))
fields <- as.call(c(list(quote(c)), list(as.call(c(list(quote(list)), expr[2:4])),
                  quote(evaluation), as.call(c(list(quote(list)), expr[-(1:5)])))))
body(fast) <- substitute(tibble::new_tibble(FIELDS, nrow = 1L), list(FIELDS = fields))
checked <- function(...) {
  actual <- fast(...)
  stopifnot(identical(actual, original(...), num.eq = FALSE))
  actual
}
if (mode != "bulk") assignInNamespace("ledgr_sweep_row",
  if (mode == "both") fast else checked, ns = "ledgr")
iteration <- 0L
bind <- function(rows) {
  val <- tibble::as_tibble(collapse::rowbind(rows))
  if (mode %in% c("verify", "gut")) {
    ref <- tibble::as_tibble(do.call(rbind, rows))
    if (mode == "gut" && kind == "sweep") val$requested_start_utc <- as.numeric(val$requested_start_utc)
    check <- vapply(names(ref), function(k) identical(ref[[k]], val[[k]], num.eq = FALSE), logical(1))
    if (kind == "walk") {
      iteration <<- iteration + 1L
      tag <- paste0("shape-", iteration)
    } else tag <- "shape"
    write.csv(data.frame(field = names(ref), type = vapply(ref, typeof, ""),
      class = vapply(ref, function(z) paste(class(z), collapse = "/"), ""),
      rows = nrow(ref), equal = check), dest(tag), row.names = FALSE)
    stopifnot(identical(names(val), names(ref)), identical(class(val), class(ref)))
  }
  val
}
impl <- get("ledgr_sweep_impl", ns)
code <- as.list(body(impl))
at <- which(vapply(code, identical, logical(1), quote(out <- tibble::as_tibble(do.call(rbind, rows)))))
stopifnot(length(at) == 1L)
code[[at]] <- substitute(out <- BIND(rows), list(BIND = bind))
body(impl) <- as.call(code)
assignInNamespace("ledgr_sweep_impl", impl, ns = "ledgr")
finish <- function() invisible(NULL)
