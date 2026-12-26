# Round 3 copy (links one level deeper, eight chapters). Rscript --vanilla render.R <scratch> <source-root> <output-directory>
args <- commandArgs(TRUE)
root <- normalizePath(args[2])
dest <- normalizePath(args[3])
read <- function(name) readRDS(file.path(args[1], paste0(name, ".rds")))
cases <- c(read("make"), read("read"))
stopifnot(!anyDuplicated(names(cases)))
lines <- function(file) readLines(file, encoding = "UTF-8", warn = FALSE)
paths <- function(dir, pattern) list.files(file.path(root, dir), pattern, full.names = TRUE)
save_md <- function(file, text) {
  text <- sub("[ \t]+$", "", text)
  stopifnot(!any(grepl("([A-Za-z]:[\\\\/]|Rtmp|/Users/)", text)))
  writeLines(enc2utf8(text), file.path(dest, file), useBytes = TRUE)
}
source_files <- paths("R", "\\.R$")
sources <- setNames(lapply(source_files, lines), basename(source_files))
site <- function(fn) {
  i <- lapply(sources, function(x) which(startsWith(x, paste0(fn, " <- function"))))
  pos <- unlist(i)
  stopifnot(length(pos) == 1L)
  sprintf("[%s:%s](../../../../R/%s#L%s)", names(pos), pos, names(pos), pos)
}
ns <- lines(file.path(root, "NAMESPACE"))
exports <- sort(sub("^export\\((.+)\\)$", "\\1", grep("^export\\(", ns, value = TRUE)))
stopifnot(setequal(exports, getNamespaceExports("ledgr")), !anyDuplicated(exports))
methods <- grep("^S3method\\((print|format|summary|str),", ns, value = TRUE)
generic <- sub("^S3method\\((.*),.*$", "\\1", methods)
cls <- sub("^.*,(.*)\\)$", "\\1", methods)
classes <- cls[generic == "print"]
aliases <- unlist(lapply(paths("man", "\\.Rd$"), function(f) {
  a <- grep("^\\\\alias\\{", lines(f), value = TRUE)
  setNames(rep(basename(f), length(a)), sub("^\\\\alias\\{(.*)\\}$", "\\1", a))
}))
stopifnot(all(exports %in% names(aliases)))
refs <- function(files) {
  v <- lapply(files, function(f) {
    x <- lines(f)
    unique(unlist(regmatches(x, gregexpr("\\bledgr_[[:alnum:]_]+(?=\\s*\\()", x, perl = TRUE))))
  })
  as.integer(table(factor(unlist(v), levels = exports)))
}
examples <- refs(c(file.path(root, "README.md"), paths("vignettes", "\\.qmd$")))
tests <- refs(paths("tests/testthat", "\\.R$"))
result <- function(id, width = "80") cases[[id]]$views[[width]]
method <- function(z) {
  m <- intersect(strsplit(z$class, "/", fixed = TRUE)[[1]], classes)
  if (length(m)) m[1] else ""
}
dispatch <- vapply(cases, function(z) method(z$views[["80"]]), "")
first <- function(g, cl) {
  if (g == "print") {
    i <- which(dispatch == cl & vapply(cases, function(z) isTRUE(z$views[["80"]]$visible), TRUE))
    if (!length(i)) stop('Missing example for print.', cl)
    return(names(cases)[i[1]])
  }
  switch(g, summary = if (cl == "ledgr_snapshot") "snapshot-summary" else "flat-summary",
         format = "formatted", str = "pulse-str")
}
ids <- mapply(first, generic, cls, USE.NAMES = FALSE)
stopifnot(all(vapply(seq_along(ids), function(i) {
  id <- ids[i]
  if (!id %in% names(cases)) stop("Missing example for ", generic[i], ".", cls[i], " (", id, ")")
  z <- result(id)
  if (generic[i] == "print") return(isTRUE(z$visible) && method(z) == cls[i])
  z$class != "error" && startsWith(cases[[id]]$call, paste0(generic[i], "("))
}, TRUE)))
size <- function(id, w) {
  z <- result(id, w)
  sprintf("%d / %d", length(z$text), max(c(0, nchar(z$text, type = "width"))))
}
size_col <- function(ids, w) vapply(ids, size, "", w = w)
link <- function(id) sprintf("[%s](gallery.md#%s)", id, id)
locations <- function(keys) vapply(keys, site, "")
stopifnot(all(vapply(cases, function(z) identical(names(z$views), c("80","120")), TRUE)))
fallback <- names(cases)[dispatch == "" & vapply(cases, function(z) {
  isTRUE(z$views[["80"]]$visible) && startsWith(z$views[["80"]]$class, "ledgr_")
}, TRUE)]
overview <- c("# WS11a inventory", "", "[Findings](README.md) · [Console gallery](gallery.md) · [Exports](#exports) · [Fallbacks](#fallbacks)", "",
  "## Display methods", "",
  "One exercised case per registered method. Each size pair gives logical lines and the widest line in display columns before terminal wrapping. Local paths are measured before masking. The gallery records the returned value and visibility.", "",
  "| Method | Source | Example | Width 80 | Width 120 |", "| --- | --- | --- | ---: | ---: |",
  sprintf("| `%s` | %s | %s | %s | %s |", paste(generic, cls, sep = "."),
          locations(paste(generic, cls, sep = ".")), link(ids), size_col(ids, "80"), size_col(ids, "120")),
  "", "## Fallbacks", "",
  "Public results observed without an applicable ledgr print method. Base matrices and lists may print attributes in full. Ordinary tibbles, vectors and other unclassed results remain in the gallery.", "",
  "| Class chain | Example | Width 80 | Width 120 |", "| --- | --- | ---: | ---: |",
  sprintf("| `%s` | %s | %s | %s |", vapply(fallback, function(id) result(id)$class, ""),
          link(fallback), size_col(fallback,"80"), size_col(fallback,"120")),
  "", "## Exports", "",
  "Each name links to its Rd topic. The last two columns count files with a literal call on one line in the README and source vignettes, then top-level test and helper R files. This includes examples and comments. Dynamic calls and external consumers are outside the count. Zero is insufficient grounds for removal.", "",
  "| Export and help | Definition | Guides | Tests |", "| --- | --- | ---: | ---: |",
  sprintf("| [`%s`](../../../../man/%s) | %s | %d | %d |", exports, aliases[exports], locations(exports), examples, tests))
save_md("inventory.md", overview)
clean <- function(x) sub("^(Database: +).*[/\\\\]author.duckdb", "\\1<scratch>/author.duckdb", x)
block <- function(z) {
  x <- clean(c(z$text, z$notes))
  if (length(x) > 125L) x <- c(head(x, 20L), sprintf("[... %d lines omitted ...]", length(x) - 25L), tail(x, 5L))
  c("```text", x, "```")
}
groups <- vapply(cases, "[[", "", "group")
order <- unique(groups)[c(4,1,2,5,6,7,3,8)]
slug <- function(x) gsub(" ", "-", gsub(",", "", tolower(x)))
gallery <- c("# WS11a console gallery", "", "[Findings](README.md) · [Method and export inventory](inventory.md) · [Recreate the objects](capture.R)", "",
  "Choose a chapter, then expand a case. The first code block shows the expression evaluated with the fixture bindings in the script. Its result class and visibility precede the return from automatic printing. A dash means no automatic print. Conditions follow console output. R and pillar set the requested widths. A terminal may wrap longer lines.", "",
  "Matching displays appear once. More than 125 lines are excerpted with an omission count. Local database paths are masked and trailing spaces trimmed. Generated identifiers and elapsed times can differ on rerun.", "",
  sprintf("- [%s](#%s)", order, slug(order)),
  "", "## Start with a question", "",
  "| Can I tell… | First view | Follow the evidence |",
  "| --- | --- | --- |",
  "| why a purchase is missing? | [Backtest](#refused) | [Explanation](#one-decision) · [Columns](#refused-focused) · [Timing](#refused-timing) |",
  "| which dates contributed? | [Prototype](#test-median) | [Without carry](#values-raw) · [Default](#values-default) |",
  "| why a return stops early? | [Run list](#incomplete-list) | [Completion](#incomplete-completion) · [Valuation](#incomplete-valuation) |",
  "| which candidate failed? | [Four visible rows](#truncated) | [Failed row](#failed-only) · [Cause](#failure-reason) |",
  "| who won the fold? | [Session](#walk) | [Winner](#winner) · [Returns](#fold-outcomes) |",
  "| why a run was promoted? | [Stored context](#promotion) | [Author’s note](#note) |",
  "| what came with a local copy? | [Reopened book](#reopened) | [Metadata](#metadata) · [Source](#copied-source) · [Equity](#copied-equity) |")
for (g in order) {
  gallery <- c(gallery, "", paste("##", g))
  for (id in names(cases)[groups == g]) {
    stopifnot(length(parse(text = cases[[id]]$call)) == 1L)
    x <- result(id)
    y <- result(id, "120")
    stopifnot(identical(x$class,y$class), identical(x$visible,y$visible), identical(x$print_return,y$print_return))
    same <- identical(x,y)
    gallery <- c(gallery, "", sprintf('<a id="%s"></a>', id), "",
      "<details>", sprintf("<summary><strong>%s</strong> · %s · %d / %d lines</summary>", id,
      gsub("_"," ",sub("/.*$", "",x$class),fixed = TRUE), length(c(x$text,x$notes)),length(c(y$text,y$notes))), "",
      "```r", cases[[id]]$call, "```", "",
      sprintf("Result `%s` (%s) · Print return `%s`", x$class,
        if (is.na(x$visible)) "condition" else if (x$visible) "visible" else "invisible", x$print_return), "",
      if (same) "**80 and 120 columns**" else "**80 columns**", "", block(x),
      if (!same) c("", "**120 columns**", "", block(y)), "", "</details>")
  }
}
save_md("gallery.md", gallery)
cat(length(exports),"exports,",length(methods),"display methods,",length(cases),"cases,",
    length(fallback),"fallback views,",sum(examples == 0),"exports without guide matches\n")
