# LDG-3285 (supplement review F4): the rules that move checks to debug inside
# package functions (LR-13 to LR-18, pulse plumbing Section 4) cite source
# addresses. A function those addresses fall in is not "unchanged" by the
# switch: the census must not keep its moved checks in production by default.
# Lists every cited address, its enclosing function and that function's plan.
#   Rscript placement_check.R --tree=<repository> --evidence=<ldg3285 dir> --out=<csv>
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
tree <- arg("tree"); ev <- arg("evidence"); out <- arg("out")
led <- readLines(file.path(tree, "inst", "design", "ledgr_v0_2_3_spec_packet", "lean_core_rules_ledger.md"), warn = FALSE)
pp <- readLines(file.path(tree, "inst", "design", "rfc", "rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md"), warn = FALSE)
src_lines <- c(led[grepl("^\\| LR-1[3-8] ", led)], pp[grep("^## 4\\.", pp):(grep("^## 5\\.", pp) - 1L)])
owner_of <- function(src) { m <- regmatches(src, regexpr("^\\| (LR-[0-9]+|[^|]+)\\|", src)); sub("^\\| *", "", sub(" *\\|$", "", m)) }
addr <- list()
for (s in src_lines) {
  # R/file.R:12,34 or R/file.R:12-34; split comma lists.
  hits <- regmatches(s, gregexpr("R/[a-z0-9_.-]+\\.R:[0-9,\\-]+", s))[[1L]]
  for (h in hits) {
    f <- sub(":.*", "", h)
    for (part in strsplit(sub("^[^:]+:", "", h), ",")[[1L]]) {
      n <- as.integer(sub("-.*", "", part))
      if (!is.na(n)) addr[[length(addr) + 1L]] <- data.frame(rule = substr(owner_of(s), 1L, 60L), file = f, line = n, stringsAsFactors = FALSE)
    }
  }
}
a <- unique(do.call(rbind, addr))
fn_at <- function(f, n) {
  p <- file.path(tree, f)
  if (!file.exists(p)) return(NA_character_)
  ex <- parse(p, keep.source = TRUE); sr <- attr(ex, "srcref")
  for (i in seq_along(ex)) if (sr[[i]][[1L]] <= n && sr[[i]][[3L]] >= n) {
    e <- ex[[i]]
    if (is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=")) return(paste(deparse(e[[2L]]), collapse = ""))
  }
  NA_character_
}
a$fn <- mapply(fn_at, a$file, a$line)
pl <- utils::read.csv(file.path(ev, "list", "switch_list.csv"), stringsAsFactors = FALSE)
a$plan <- pl$plan[match(a$fn, pl$fn)]
utils::write.csv(a, out, row.names = FALSE)
cat(nrow(a), "cited addresses in", length(unique(a$fn)), "functions\n")
print(table(a$plan, useNA = "ifany"))
u <- unique(a[a$plan %in% "unchanged", c("fn", "file")])
cat("\nunchanged functions that a debug-placement rule cites:\n"); print(u, row.names = FALSE)
