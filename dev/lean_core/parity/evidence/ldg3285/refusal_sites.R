# LDG-3285, the refusal census (pulse plumbing Section 4, "a repository-wide
# exhaustive refusal inventory ... is a switch-cut gate"): every refusal and
# assertion site in R/ and in the lean modules that move, with its function,
# file, line, condition classes and message head, and whether it sits in a
# debug-only branch. A site is a call to rlang::abort(), stop(), stopifnot()
# or a ledgr condition constructor (ledgr_*_error(), ledgr_abort*()).
#   Rscript refusal_sites.R --tree=<repository> --out=<csv>
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
tree <- normalizePath(arg("tree"), winslash = "/", mustWork = TRUE)
out <- arg("out")
`%||%` <- function(a, b) if (is.null(a)) b else a
lean_files <- c("loop.R", "plan.R", "fifo.R", "marks.R", "facts.R", "checks.R", "prepare.R")
files <- c(list.files(file.path(tree, "R"), pattern = "[.]R$", full.names = TRUE),
           file.path(tree, "dev", "lean_core", lean_files))
is_site <- function(head) {
  head %in% c("rlang::abort", "abort", "stop", "stopifnot") ||
    (grepl("^ledgr_", head) && (grepl("_error$", head) || grepl("^ledgr_abort", head)))
}
debug_cond <- function(e) {
  while (is.call(e) && identical(e[[1L]], as.name("&&"))) e <- e[[2L]]
  identical(e, as.name(".lean_debug")) || identical(e, as.name(".ledgr_debug")) || identical(e, as.name("debug"))
}
lit <- function(e) {
  if (is.character(e)) return(paste(e, collapse = " "))
  if (is.call(e) && identical(e[[1L]], as.name("c"))) {
    v <- unlist(lapply(as.list(e)[-1L], function(a) if (is.character(a)) a else NULL))
    return(paste(v, collapse = " "))
  }
  if (is.call(e) && identical(e[[1L]], as.name("sprintf")) && is.character(e[[2L]])) return(e[[2L]])
  if (is.call(e) && identical(e[[1L]], as.name("paste0"))) {
    v <- unlist(lapply(as.list(e)[-1L], function(a) if (is.character(a)) a else "<...>"))
    return(paste(v, collapse = ""))
  }
  ""
}
rows <- list()
for (f in files) {
  exprs <- parse(f, keep.source = TRUE)
  pd <- utils::getParseData(exprs)
  for (i in seq_along(exprs)) {
    e <- exprs[[i]]
    if (!(is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=") && length(e) == 3L)) next
    fn <- paste(deparse(e[[2L]]), collapse = "")
    src0 <- attr(exprs, "srcref")[[i]]
    walk <- function(x, in_debug, sr, inner = "") {
      if (!is.call(x)) return(invisible())
      head <- paste(deparse(x[[1L]]), collapse = "")
      if (head %in% c("<-", "<<-", "=") && length(x) == 3L && is.call(x[[3L]]) && identical(x[[3L]][[1L]], as.name("function"))) {
        return(walk(x[[3L]], in_debug, sr, paste(deparse(x[[2L]]), collapse = "")))
      }
      if (identical(x[[1L]], as.name("if")) && debug_cond(x[[2L]])) {
        walk(x[[3L]], TRUE, sr, inner); if (length(x) == 4L) walk(x[[4L]], in_debug, sr, inner)
        return(invisible())
      }
      if (is_site(head)) {
        a <- as.list(x)[-1L]
        nm <- names(a) %||% rep("", length(a))
        cls <- if ("class" %in% nm) lit(a[[which(nm == "class")[1L]]]) else ""
        msg <- if (length(a)) lit(a[[if (any(nm == "")) which(nm == "")[1L] else 1L]]) else ""
        rows[[length(rows) + 1L]] <<- data.frame(file = sub(paste0(tree, "/"), "", f, fixed = TRUE), fn = fn, inner = inner,
          call = head, class = cls, message = substr(gsub("\\s+", " ", msg), 1L, 120L), debug_only = in_debug,
          stringsAsFactors = FALSE)
      }
      for (k in seq_along(x)[-1L]) if (!identical(x[[k]], quote(expr = ))) walk(x[[k]], in_debug, sr, inner)
    }
    walk(e[[3L]], FALSE, src0)
  }
}
s <- do.call(rbind, rows)
s$site <- ave(seq_len(nrow(s)), s$file, s$fn, FUN = seq_along)
s$site_id <- sprintf("%s::%s#%d", s$file, s$fn, s$site)
utils::write.csv(s, out, row.names = FALSE)
cat("sites", nrow(s), "in", length(unique(paste(s$file, s$fn))), "functions;", sum(grepl("^dev/", s$file)), "in lean modules,",
    sum(s$debug_only), "debug-only\n")
