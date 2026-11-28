# LDG-3285 (Cut 28): every debug-only branch in the lean modules that move,
# with its line, its enclosing function or stage closure, the functions it
# calls and the condition. classify_debug_sites.csv (hand-written, committed
# beside the output) gives each site its class: (a) a property check on the
# lean code's own output, kept in debug (pulse plumbing R1), or (b) a
# comparison with a second package implementation, deleted with it (holistic
# B H2). The script fails if a site has no class or a class names no site.
#   Rscript debug_sites.R --tree=<repository> --out=<dir> [--classes=<csv>]
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
tree <- normalizePath(arg("tree"), winslash = "/", mustWork = TRUE)
out <- arg("out"); dir.create(out, showWarnings = FALSE, recursive = TRUE)
lean_files <- c("loop.R", "plan.R", "fifo.R", "marks.R", "facts.R", "checks.R", "prepare.R")
debug_cond <- function(e) {
  while (is.call(e) && identical(e[[1L]], as.name("&&"))) e <- e[[2L]]
  identical(e, as.name(".lean_debug")) || identical(e, as.name("debug"))
}
rows <- list()
for (f in lean_files) {
  exprs <- parse(file.path(tree, "dev", "lean_core", f), keep.source = TRUE)
  for (i in seq_along(exprs)) {
    e <- exprs[[i]]
    if (!(is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=") && length(e) == 3L)) next
    top <- paste(deparse(e[[2L]]), collapse = "")
    sr <- attr(exprs, "srcref")[[i]]
    # srcrefs of sub-expressions are not kept by parse(); locate each debug if
    # by its deparsed condition in the function's source lines.
    src <- as.character(sr); first <- sr[[1L]]
    walk <- function(x, inner) {
      if (!is.call(x)) return(invisible())
      h <- as.character(x[[1L]])[1L]
      if (h %in% c("<-", "<<-") && length(x) == 3L && is.call(x[[3L]]) && identical(x[[3L]][[1L]], as.name("function"))) {
        return(walk(x[[3L]], paste(deparse(x[[2L]]), collapse = "")))
      }
      if (identical(x[[1L]], as.name("if")) && debug_cond(x[[2L]])) {
        cond <- paste(deparse(x[[2L]], width.cutoff = 500L), collapse = " ")
        calls <- setdiff(unique(all.names(x[[3L]], functions = TRUE)), all.vars(x[[3L]]))
        calls <- calls[grepl("^(ledgr_|lean_)", calls)]
        hit <- grep(substr(gsub("\\s+", " ", cond), 1L, 40L), gsub("\\s+", " ", src), fixed = TRUE)
        rows[[length(rows) + 1L]] <<- data.frame(file = f, fn = top, inner = inner,
          line = if (length(hit)) paste(first + hit - 1L, collapse = " ") else NA_character_,
          condition = substr(cond, 1L, 140L), calls = paste(sort(calls), collapse = " "), stringsAsFactors = FALSE)
        if (length(x) == 4L) walk(x[[4L]], inner)
        return(invisible())
      }
      for (k in seq_along(x)[-1L]) if (!identical(x[[k]], quote(expr = ))) walk(x[[k]], inner)
    }
    walk(e[[3L]], "")
  }
}
s <- do.call(rbind, rows)
s$site <- ave(seq_len(nrow(s)), s$file, s$fn, s$inner, FUN = seq_along)
s$site_id <- sprintf("%s::%s%s#%d", s$file, s$fn, ifelse(nzchar(s$inner), paste0("/", s$inner), ""), s$site)
utils::write.csv(s, file.path(out, "debug_sites.csv"), row.names = FALSE)
cat("debug sites:", nrow(s), "\n")
cl <- arg("classes")
if (!is.null(cl)) {
  k <- utils::read.csv(cl, stringsAsFactors = FALSE)
  miss <- setdiff(s$site_id, k$site_id); extra <- setdiff(k$site_id, s$site_id)
  bad <- k$site_id[!k$class %in% c("a", "b")]
  cat("classified:", nrow(k), "; a", sum(k$class == "a"), "; b", sum(k$class == "b"), "\n")
  if (length(miss) || length(extra) || length(bad)) {
    cat("unclassified:", miss, "\nunknown:", extra, "\nbad class:", bad, "\n"); quit(status = 1L)
  }
}
