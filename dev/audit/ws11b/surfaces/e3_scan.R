# WS11b surfaces, E3: which ledgr names do the private adapters reach, and how?
#
#   Rscript e3_scan.R <lib> <private-research-root> <ledgr-worktree> <out-dir> <entry[,entry...]>
#
# <private-research-root> is the private research workspace (written as
# <private-research> in committed evidence). <entry> names the adapter's
# production entry point(s); the closure over the adapter package's own
# function definitions reachable from them is the "adapter production" role.
# Output: per-name and per-role aggregates only (ledgr names, counts). No
# private function names, file names, paths or code are written.
args <- commandArgs(TRUE)
stopifnot(length(args) == 5L)
.libPaths(c(args[[1]], .libPaths()))
root <- normalizePath(args[[2]], winslash = "/")
wt <- normalizePath(args[[3]], winslash = "/")
out <- args[[4]]
entries <- strsplit(args[[5]], ",", fixed = TRUE)[[1]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

ns <- asNamespace("ledgr")
exports <- getNamespaceExports("ledgr")
internals <- ls(ns, all.names = TRUE)
status_of <- function(x) ifelse(x %in% exports, "exported", ifelse(x %in% internals, "internal", "absent"))

r_files <- function(dir, recursive = TRUE) {
  if (!dir.exists(dir)) return(character())
  f <- list.files(dir, "\\.[Rr]$", recursive = recursive, full.names = TRUE)
  f[!grepl("/(\\.scratch|\\.worktrees|\\.tmp[^/]*|ledgr\\.sharadar\\.Rcheck)/", f)]
}
pkg <- file.path(root, "packages", "ledgr.sharadar")
roles <- list(
  adapter_R = r_files(file.path(pkg, "R")),
  adapter_tests = r_files(file.path(pkg, "tests")),
  sharadar_scripts = r_files(file.path(root, "scripts", "sharadar")),
  experiments = setdiff(r_files(file.path(root, "experiments")),
                        r_files(file.path(root, "experiments", "cut44-precision"))),
  crypto_private = r_files(file.path(root, "experiments", "cut44-precision")),
  other_private_packages = c(r_files(file.path(root, "packages", "ledgr.universe")),
                             r_files(file.path(root, "packages", "ledgr.fmp"))),
  crypto_public_spike = r_files(file.path(wt, "dev", "spikes", "crypto-readiness"))
)

# References in one text: qualified, internal, reflective and unqualified.
refs_in_text <- function(txt, parse_data = NULL) {
  grab <- function(re) {
    m <- gregexpr(re, txt, perl = TRUE)
    unique(unlist(lapply(regmatches(txt, m), function(s) sub(re, "\\1", s, perl = TRUE))))
  }
  q2 <- grab("(?<![:\\w.])ledgr::(?!:)([A-Za-z.][A-Za-z0-9._]*)")
  q3 <- grab("(?<![\\w.])ledgr:::([A-Za-z.][A-Za-z0-9._]*)")
  refl <- unique(c(
    grab("getFromNamespace\\(\\s*\"([A-Za-z.][A-Za-z0-9._]*)\"\\s*,\\s*\"ledgr\""),
    grab("get\\(\\s*\"([A-Za-z.][A-Za-z0-9._]*)\"\\s*,\\s*envir\\s*=\\s*asNamespace\\(\"ledgr\"\\)"),
    grab("trace\\(\\s*\"([A-Za-z.][A-Za-z0-9._]*)\"[^)]*asNamespace\\(\"ledgr\"\\)")
  ))
  # hook tables such as c(label = "ledgr_internal_name") traced with where = ns
  if (grepl("asNamespace\\(\"ledgr\"\\)", txt)) {
    refl <- unique(c(refl, grab("=\\s*\"(ledgr_[A-Za-z0-9._]+)\"")))
  }
  unq <- character()
  if (!is.null(parse_data) && nrow(parse_data)) {
    # calls to ledgr_* names, plus ledgr_* symbols that exist in the namespace
    calls <- parse_data$text[parse_data$token == "SYMBOL_FUNCTION_CALL" & grepl("^ledgr_", parse_data$text)]
    syms <- parse_data$text[parse_data$token == "SYMBOL" & grepl("^ledgr_", parse_data$text)]
    unq <- setdiff(unique(c(calls, syms[syms %in% c(exports, internals)])), c(q2, q3))
  }
  list(q2 = q2, q3 = q3, refl = setdiff(refl, character()), unq = unq)
}

file_refs <- function(f) {
  txt <- paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  pd <- tryCatch(utils::getParseData(parse(text = txt, keep.source = TRUE)), error = function(e) NULL)
  r <- refs_in_text(txt, pd)
  # unqualified ledgr_* symbols count only where the file attaches ledgr
  if (!grepl("library\\(\\s*ledgr\\s*\\)|require\\(\\s*ledgr\\s*\\)|load_all", txt)) r$unq <- character()
  # names defined locally are not ledgr references
  defined <- character()
  if (!is.null(pd)) {
    i <- which(pd$token %in% c("LEFT_ASSIGN", "EQ_ASSIGN"))
    for (j in i) {
      prev <- pd[pd$line1 == pd$line1[j] & pd$col2 < pd$col1[j] & pd$token == "SYMBOL", ]
      if (nrow(prev)) defined <- c(defined, prev$text[nrow(prev)])
    }
  }
  r$unq <- setdiff(r$unq, defined)
  r
}

rows <- list()
for (role in names(roles)) {
  for (f in roles[[role]]) {
    r <- file_refs(f)
    for (acc in c("q2", "q3", "refl", "unq")) {
      if (length(r[[acc]])) rows[[length(rows) + 1L]] <- data.frame(role = role, file = f, name = r[[acc]], access = acc)
    }
  }
}
refs <- do.call(rbind, rows)
refs$access <- c(q2 = "ledgr::", q3 = "ledgr:::", refl = "reflective", unq = "attached")[refs$access]
refs$status <- status_of(refs$name)
# private calls through :: to an unexported name would fail; record them as such
refs$status[refs$access == "ledgr::" & refs$status != "exported"] <-
  paste0(refs$status[refs$access == "ledgr::" & refs$status != "exported"], "_via_::")

# Production closure of the adapter package from its entry points.
defs <- list()
for (f in roles$adapter_R) {
  exprs <- tryCatch(parse(f, keep.source = FALSE), error = function(e) expression())
  for (e in exprs) {
    if (is.call(e) && as.character(e[[1]]) %in% c("<-", "=") && is.name(e[[2]]) &&
        is.call(e[[3]]) && identical(e[[3]][[1]], as.name("function"))) {
      defs[[as.character(e[[2]])]] <- list(file = f, body = e[[3]])
    }
  }
}
calls_of <- function(expr) unique(all.names(expr))
seen <- character()
queue <- intersect(entries, names(defs))
stopifnot(length(queue) == length(entries))
while (length(queue)) {
  fn <- queue[[1]]; queue <- queue[-1]
  if (fn %in% seen) next
  seen <- c(seen, fn)
  # string references such as do.call("name") or match.fun("name")
  txt <- paste(deparse(defs[[fn]]$body), collapse = "\n")
  strs <- regmatches(txt, gregexpr("\"[A-Za-z_.][A-Za-z0-9_.]*\"", txt))[[1]]
  nxt <- intersect(c(calls_of(defs[[fn]]$body), gsub("\"", "", strs)), names(defs))
  queue <- c(queue, setdiff(nxt, seen))
}
prod_refs <- list()
for (fn in seen) {
  txt <- paste(deparse(defs[[fn]]$body, width.cutoff = 500L), collapse = "\n")
  r <- refs_in_text(txt)
  for (acc in c("q2", "q3", "refl")) {
    if (length(r[[acc]])) prod_refs[[length(prod_refs) + 1L]] <- data.frame(name = r[[acc]], access = acc)
  }
}
prod <- unique(do.call(rbind, prod_refs))
prod$access <- c(q2 = "ledgr::", q3 = "ledgr:::", refl = "reflective")[prod$access]
prod$status <- status_of(prod$name)

# Per-name table (ledgr names only).
roles_order <- c("adapter_production", names(roles))
refs_all <- rbind(refs[, c("role", "file", "name", "access", "status")],
                  if (nrow(prod)) data.frame(role = "adapter_production", file = "closure", prod) else NULL)
key <- unique(refs_all[, c("name", "access", "status")])
for (r in roles_order) {
  sub <- refs_all[refs_all$role == r, ]
  key[[r]] <- vapply(seq_len(nrow(key)), function(i) {
    length(unique(sub$file[sub$name == key$name[i] & sub$access == key$access[i]]))
  }, 0L)
}
key <- key[order(key$status, key$access, key$name), ]
utils::write.csv(key, file.path(out, "e3_names.csv"), row.names = FALSE)

summ <- do.call(rbind, lapply(roles_order, function(r) {
  sub <- refs_all[refs_all$role == r, ]
  files <- if (r == "adapter_production") NA_integer_ else length(roles[[r]])
  data.frame(
    role = r, files_scanned = files,
    files_referencing_ledgr = if (r == "adapter_production") NA_integer_ else length(unique(sub$file)),
    exported_names = length(unique(sub$name[sub$status == "exported"])),
    # internal names reached with :::, reflection, or unqualified under load_all
    internal_names_private_access = length(unique(sub$name[sub$status == "internal"])),
    absent_names = length(unique(sub$name[grepl("^absent", sub$status)])),
    files_with_private_access = if (r == "adapter_production") NA_integer_ else
      length(unique(sub$file[sub$status == "internal"])),
    files_with_absent_names = if (r == "adapter_production") NA_integer_ else
      length(unique(sub$file[grepl("^absent", sub$status)]))
  )
}))
summ$production_closure_functions <- ifelse(summ$role == "adapter_production", length(seen), NA_integer_)
summ$production_closure_files <- ifelse(summ$role == "adapter_production",
  length(unique(vapply(seen, function(fn) defs[[fn]]$file, ""))), NA_integer_)
# are the adapter files with private access outside the production closure?
prod_files <- unique(vapply(seen, function(fn) defs[[fn]]$file, ""))
priv_adapter_files <- unique(refs$file[refs$role == "adapter_R" & refs$status != "exported"])
cat("adapter R files with non-exported references:", length(priv_adapter_files),
    "; of these inside the production closure:", length(intersect(priv_adapter_files, prod_files)), "\n")
summ$private_files_in_production_closure <- ifelse(summ$role == "adapter_production",
  length(intersect(priv_adapter_files, prod_files)), NA_integer_)
utils::write.csv(summ, file.path(out, "e3_summary.csv"), row.names = FALSE)
print(summ, row.names = FALSE)
cat("\nadapter production closure:", length(seen), "functions of", length(defs), "defined\n")
cat("production ledgr names:\n"); print(prod[order(prod$status, prod$name), ], row.names = FALSE)
