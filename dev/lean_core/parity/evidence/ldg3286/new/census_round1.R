# LDG-3286 correction round 2 (review finding: the census is not a
# completeness proof). A token-level scan that adds what census3286.R and
# gap_census.R miss:
# - subjects: every package function whose LDG-3285 plan is not "unchanged"
#   (change, rebuild, replace_body, merge_owner, keep_debug_check, move_keep,
#   and also delete, merged_into, keep_inert), plus the R/ source files the
#   switch edits (by_file_package.csv), as file-name strings;
# - every spelling: a call (`f(`, `ledgr:::f(`), a value (`ledgr:::f`,
#   `ledgr::f`, a bare symbol, `x$f`), an argument name (`f = ` in a mock or
#   a list), a quoted name inside a string (get(), getFromNamespace(),
#   exists(), mocks, ledgr_test_body_occurrences(), scan constants);
# - units: test_that blocks, top-level helper functions, top-level
#   non-function assignments ("constant"), and other top-level code;
# - inheritance: a unit inherits the subjects of every helper or constant it
#   names, by call, as a value or in a string, to a fixed point.
# Comments are not hits. For each (unit, subject) pair the script says
# whether census3286.R's own patterns already reached it ("census_known"),
# and for new pairs whether an inventory row or a census disposition already
# names the subject.
#   Rscript census_round1.R --tree=<repo> --evidence=<repo>/dev/lean_core/parity/evidence --out=<dir>
# Output: census_round1.csv (one row per unit with a hit) and
# census_round1_pairs.csv (one row per unit x subject x spelling).
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
tree <- arg("tree"); ev <- arg("evidence"); out <- arg("out")
rd <- function(...) utils::read.csv(file.path(...), stringsAsFactors = FALSE, colClasses = "character")
pl <- rd(ev, "ldg3285", "list", "switch_list.csv")
byf <- rd(ev, "ldg3285", "list", "by_file_package.csv")
inv <- rd(ev, "ldg3286", "inventory.csv")
cen <- rd(ev, "ldg3286", "census.csv")
gap <- rd(ev, "ldg3286", "new", "gap_census.csv")
dsp <- rd(ev, "ldg3286", "new", "census_dispositions.csv")

family_of <- c(change = "change", rebuild = "replaced", replace_body = "replaced",
  merge_owner = "merge_owner", keep_debug_check = "merge_owner", move_keep = "merge_owner",
  delete = "deleted", merged_into = "deleted", keep_inert = "keep_inert")
subj <- pl[pl$plan %in% names(family_of), c("fn", "plan")]
subj$family <- unname(family_of[subj$plan])
src_files <- byf$file
# census3286.R reached these subjects in any spelling (its alt() families and
# its literal patterns); ledgr_execution_spec only as "ledgr_execution_spec(".
any_spelling_known <- c(subj$fn[subj$family %in% c("replaced", "merge_owner", "deleted")],
  "ledgr_run_fold_impl", "ledgr_validate_execution_spec", "ledgr_history_substrate_fold_reader",
  "ledgr_feature_engine_version", "ledgr_fold_diagnostic_writer")
call_only_known <- "ledgr_execution_spec"

esc <- function(x) gsub("([][{}()+*^$|\\\\?.])", "\\\\\\1", x)
word_re <- function(x) paste0("(?<![A-Za-z0-9_.])(", paste(esc(x), collapse = "|"), ")(?![A-Za-z0-9_])")
fn_re <- word_re(subj$fn)
file_re <- paste0("(?<![A-Za-z0-9_.-])(", paste(esc(src_files), collapse = "|"), ")")
get_like <- c("get", "get0", "getFromNamespace", "exists", "getExportedValue", "match.fun", "assignInNamespace", "mget")
mock_like <- c("local_mocked_bindings", "with_mocked_bindings", "stub", "trace", "untrace", "local_mock", "with_mock")
scan_like <- c("body", "deparse", "functionBody", "formals", "args", "ledgr_test_body_occurrences", "environment", "srcref", "getSrcref")

files <- c(list.files(file.path(tree, "tests", "testthat"), pattern = "[.]R$", full.names = TRUE),
  list.files(file.path(tree, "tests", "testthat", "fixtures"), pattern = "[.]R$", full.names = TRUE),
  list.files(file.path(tree, "tests"), pattern = "[.]R$", full.names = TRUE))
rel <- function(f) {
  t1 <- paste0(file.path(tree, "tests", "testthat"), "/")
  t0 <- paste0(file.path(tree, "tests"), "/")
  if (startsWith(f, t1)) substring(f, nchar(t1) + 1L) else paste0("../", substring(f, nchar(t0) + 1L))
}

units <- list(); toks <- list()
for (f in files) {
  ex <- parse(f, keep.source = TRUE)
  pd <- utils::getParseData(ex)
  pd <- pd[order(pd$line1, pd$col1, -pd$line2, -pd$col2), ]
  term <- pd[pd$terminal, ]
  term$prev <- c("", term$token[-nrow(term)])
  # Context call of a token: the function named by the call two levels up.
  par_of <- stats::setNames(pd$parent, pd$id)
  call_name <- function(call_id) {
    kids <- pd[pd$parent == call_id, ]
    if (!nrow(kids)) return("")
    first <- kids[1L, ]
    if (first$token != "expr") return("")
    g <- pd[pd$parent == first$id & pd$token == "SYMBOL_FUNCTION_CALL", ]
    if (nrow(g)) g$text[nrow(g)] else ""
  }
  ctx_of <- function(id) {
    p <- par_of[[as.character(id)]]
    for (k in 1:4) {
      if (is.null(p) || p == 0) return("")
      nm <- call_name(p)
      if (nzchar(nm) && !identical(nm, term$text[term$id == id])) return(nm)
      p <- par_of[[as.character(p)]]
    }
    ""
  }
  fr <- rel(f)
  add_unit <- function(test, kind, first, last) units[[length(units) + 1L]] <<- data.frame(file = fr, test = test, kind = kind, first = first, last = last, stringsAsFactors = FALSE)
  calls <- pd[pd$token == "SYMBOL_FUNCTION_CALL" & pd$text == "test_that", ]
  block_ranges <- NULL
  for (j in seq_len(nrow(calls))) {
    p <- pd$parent[pd$id == pd$parent[pd$id == calls$id[j]]]
    node <- pd[pd$id == p, ]
    txt <- utils::getParseText(pd, p)
    ce <- tryCatch(parse(text = txt)[[1L]], error = function(e) NULL)
    title <- if (is.null(ce)) NA_character_ else tryCatch(as.character(eval(ce[[2L]], baseenv()))[1L], error = function(e) NA_character_)
    add_unit(title, "block", node$line1, node$line2)
    block_ranges <- rbind(block_ranges, c(node$line1, node$line2))
  }
  srs <- attr(ex, "srcref")
  for (i in seq_along(ex)) {
    e <- ex[[i]]
    a <- srs[[i]][[1L]]; b <- srs[[i]][[3L]]
    if (is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=", "<<-")) {
      is_fn <- is.call(e[[3L]]) && identical(e[[3L]][[1L]], as.name("function"))
      add_unit(paste(deparse(e[[2L]]), collapse = ""), if (is_fn) "helper" else "constant", a, b)
    } else {
      inside <- !is.null(block_ranges) && any(block_ranges[, 1L] >= a & block_ranges[, 2L] <= b)
      is_tt <- is.call(e) && grepl("test_that$", paste(deparse(e[[1L]]), collapse = ""))
      if (!is_tt) add_unit(paste0("<toplevel ", a, "-", b, ">"), "toplevel", a, b)
    }
  }
  # Hits: one row per terminal token naming a subject.
  sym <- term[term$token %in% c("SYMBOL_FUNCTION_CALL", "SYMBOL", "SYMBOL_SUB"), ]
  sym$name <- gsub("^`|`$", "", sym$text)
  sym <- sym[sym$name %in% subj$fn, ]
  hits <- NULL
  if (nrow(sym)) {
    sp <- ifelse(sym$token == "SYMBOL_FUNCTION_CALL", "call", ifelse(sym$token == "SYMBOL_SUB", "arg_name", "value"))
    sp <- ifelse(sym$prev %in% c("NS_GET", "NS_GET_INT"), paste0("ns_", sp), ifelse(sym$prev %in% c("'$'", "'@'"), paste0("dollar_", sp), sp))
    hits <- data.frame(line = sym$line1, subject = sym$name, spelling = sp, ctx = vapply(sym$id, ctx_of, ""), stringsAsFactors = FALSE)
  }
  str <- term[term$token == "STR_CONST", ]
  for (k in seq_len(nrow(str))) {
    s <- str$text[k]
    m <- regmatches(s, gregexpr(fn_re, s, perl = TRUE))[[1L]]
    m2 <- regmatches(s, gregexpr(file_re, s, perl = TRUE))[[1L]]
    if (length(m) || length(m2)) {
      cx <- ctx_of(str$id[k])
      sp <- if (cx %in% get_like) "get_string" else if (cx %in% mock_like) "mock_string" else "string"
      if (length(m)) hits <- rbind(hits, data.frame(line = str$line1[k], subject = unique(m), spelling = sp, ctx = cx, stringsAsFactors = FALSE))
      if (length(m2)) hits <- rbind(hits, data.frame(line = str$line1[k], subject = paste0("R/", unique(m2)), spelling = "source_file_string", ctx = cx, stringsAsFactors = FALSE))
    }
  }
  # Helper and constant references (any spelling) are resolved after all files.
  refs <- term[term$token %in% c("SYMBOL_FUNCTION_CALL", "SYMBOL", "STR_CONST"), c("line1", "text", "token")]
  refs$text <- ifelse(refs$token == "STR_CONST", gsub("^[\"']|[\"']$", "", refs$text), gsub("^`|`$", "", refs$text))
  toks[[fr]] <- list(hits = hits, refs = refs)
}
u <- do.call(rbind, units)
u <- u[!duplicated(u[c("file", "first", "kind")]), ]
# A toplevel unit's own tokens exclude the blocks nested inside it.
in_unit <- function(i, lines) {
  r <- lines >= u$first[i] & lines <= u$last[i]
  if (u$kind[i] == "toplevel") {
    bl <- u[u$file == u$file[i] & u$kind == "block" & u$first >= u$first[i] & u$last <= u$last[i], ]
    for (k in seq_len(nrow(bl))) r <- r & !(lines >= bl$first[k] & lines <= bl$last[k])
  }
  r
}
named <- u[u$kind %in% c("helper", "constant"), ]
direct <- vector("list", nrow(u)); refd <- vector("list", nrow(u))
for (i in seq_len(nrow(u))) {
  tk <- toks[[u$file[i]]]
  h <- tk$hits
  direct[i] <- list(if (is.null(h)) NULL else h[in_unit(i, h$line), , drop = FALSE])
  rf <- tk$refs[in_unit(i, tk$refs$line1), , drop = FALSE]
  # Helpers are global across files (testthat sources every helper-*.R);
  # a file's own top-level names are visible in that file.
  cand <- named[(startsWith(named$file, "helper") | named$file == u$file[i]) & named$test != u$test[i], ]
  hit_names <- unique(rf$text[rf$text %in% cand$test])
  refd[i] <- list(hit_names)
}
# Transitive closure over helper and constant references.
key <- paste(u$file, u$kind, u$test)
subj_set <- lapply(direct, function(d) if (is.null(d) || !nrow(d)) character() else unique(d$subject))
via <- vector("list", nrow(u))
resolve_named <- function(nm, file) {
  k <- which(u$kind %in% c("helper", "constant") & u$test == nm & (u$file == file | startsWith(u$file, "helper")))
  if (length(k) > 1L && any(u$file[k] == file)) k <- k[u$file[k] == file]
  k
}
named_idx <- lapply(seq_len(nrow(u)), function(i) unlist(lapply(refd[[i]], resolve_named, file = u$file[i])))
inh <- lapply(seq_len(nrow(u)), function(i) character())
inh_via <- lapply(seq_len(nrow(u)), function(i) character())
for (pass in 1:10) {
  changed <- FALSE
  for (i in seq_len(nrow(u))) for (k in setdiff(named_idx[[i]], i)) {
    add <- setdiff(union(subj_set[[k]], inh[[k]]), inh[[i]])
    if (length(add)) {
      inh[[i]] <- union(inh[[i]], add); changed <- TRUE
    }
    if (length(union(subj_set[[k]], inh[[k]])) && !(u$test[k] %in% inh_via[[i]])) inh_via[[i]] <- union(inh_via[[i]], u$test[k])
  }
  if (!changed) break
}
cat("closure passes", pass, "\n")
# Pairs.
fam_of_subject <- function(s) ifelse(startsWith(s, "R/"), "source_file", subj$family[match(s, subj$fn)])
pairs <- list()
for (i in seq_len(nrow(u))) {
  d <- direct[[i]]
  if (!is.null(d) && nrow(d)) {
    ag <- unique(d[c("subject", "spelling", "ctx")])
    pairs[[length(pairs) + 1L]] <- data.frame(file = u$file[i], test = u$test[i], kind = u$kind[i], subject = ag$subject,
      how = "direct", spelling = ag$spelling, ctx = ag$ctx, via = "", stringsAsFactors = FALSE)
  }
  ih <- setdiff(inh[[i]], subj_set[[i]])
  if (length(ih)) {
    # name the helpers each inherited subject comes through, and how each is referenced
    vs <- vapply(ih, function(s) {
      ks <- named_idx[[i]][vapply(named_idx[[i]], function(k) s %in% union(subj_set[[k]], inh[[k]]), logical(1))]
      paste(unique(paste0(u$kind[ks], ":", u$test[ks])), collapse = " ")
    }, "")
    pairs[[length(pairs) + 1L]] <- data.frame(file = u$file[i], test = u$test[i], kind = u$kind[i], subject = ih,
      how = "inherited", spelling = "", ctx = "", via = unname(vs), stringsAsFactors = FALSE)
  }
}
pr <- do.call(rbind, pairs)
pr$family <- fam_of_subject(pr$subject)
# Did census3286.R reach the pair? Its units are blocks and helpers; its
# inheritance follows helper calls `h(` only; comments excluded either way.
cen_key <- paste(cen$file, cen$kind, cen$test)
gap_key <- paste(gap$file, gap$kind, gap$test)
call_helper <- function(i_file, i_test, via) {
  # every helper on the via path is a helper (not a constant) referenced by call
  if (!nzchar(via)) return(TRUE)
  all(startsWith(strsplit(via, " ")[[1L]], "helper:"))
}
direct_called <- function(file, test, nm) {
  # the unit references helper nm with a call spelling
  i <- which(u$file == file & u$test == test)[1L]
  rf <- toks[[file]]$refs
  rf <- rf[in_unit(i, rf$line1), ]
  any(rf$token == "SYMBOL_FUNCTION_CALL" & rf$text == nm)
}
pr$census_known <- vapply(seq_len(nrow(pr)), function(r) {
  if (!(pr$kind[r] %in% c("block", "helper"))) return(FALSE)
  s <- pr$subject[r]
  sp_ok <- if (pr$how[r] == "direct") {
    s %in% any_spelling_known || (s %in% call_only_known && pr$spelling[r] %in% c("call", "ns_call"))
  } else {
    vh <- sub("^helper:", "", strsplit(pr$via[r], " ")[[1L]])
    s %in% c(any_spelling_known, call_only_known) && call_helper(pr$file[r], pr$test[r], pr$via[r]) &&
      any(vapply(vh, function(h) direct_called(pr$file[r], pr$test[r], h), logical(1)))
  }
  sp_ok
}, logical(1))
# Coverage of new pairs by an inventory row or a disposition naming the subject.
inv_text <- paste(inv$claim, inv$asserts, inv$depends_on, inv$target_or_authority, inv$justification, inv$question)
row_of <- function(file, test, kind) {
  k <- which((inv$file == file & inv$test == test) |
    (kind %in% c("helper", "constant") & grepl(file, inv$file, fixed = TRUE) & grepl(test, inv$test, fixed = TRUE)) |
    (grepl(file, inv$file, fixed = TRUE) & grepl(test, inv$test, fixed = TRUE) & nzchar(test)))
  k
}
pr$row_id <- ""; pr$row_names_subject <- FALSE; pr$disposition <- ""; pr$disp_names_subject <- FALSE
for (r in seq_len(nrow(pr))) {
  k <- row_of(pr$file[r], pr$test[r], pr$kind[r])
  sname <- sub("^R/", "", pr$subject[r])
  if (length(k)) {
    pr$row_id[r] <- paste(inv$row_id[k], collapse = " ")
    pr$row_names_subject[r] <- any(grepl(sname, inv_text[k], fixed = TRUE))
  }
  d <- which(dsp$file == pr$file[r] & dsp$test == pr$test[r])
  if (length(d)) {
    pr$disposition[r] <- paste(unique(paste0(dsp$decision[d], ifelse(nzchar(dsp$row_id[d]), paste0(":", dsp$row_id[d]), ""))), collapse = " ")
    pr$disp_names_subject[r] <- any(grepl(sname, dsp$reason[d], fixed = TRUE))
  }
}
pr$in_census <- ifelse(paste(pr$file, pr$kind, pr$test) %in% cen_key, cen$status[match(paste(pr$file, pr$kind, pr$test), cen_key)],
  ifelse(paste(pr$file, pr$kind, pr$test) %in% gap_key, "gap census", ""))
# Users of a helper or constant (transitive), with their rows: a scan
# constant's edit is owned by the rows of the blocks that read it.
users <- lapply(seq_len(nrow(u)), function(k) integer())
for (i in seq_len(nrow(u))) for (k in setdiff(named_idx[[i]], i)) users[[k]] <- c(users[[k]], i)
for (pass in 1:10) for (k in seq_len(nrow(u))) users[[k]] <- unique(c(users[[k]], unlist(users[users[[k]]])))
pr$user_rows <- ""; pr$user_rows_name_subject <- FALSE
for (r in which(pr$kind %in% c("helper", "constant"))) {
  k <- which(u$file == pr$file[r] & u$test == pr$test[r] & u$kind == pr$kind[r])[1L]
  us <- users[[k]]
  rk <- unique(unlist(lapply(us, function(i) row_of(u$file[i], u$test[i], u$kind[i]))))
  if (length(rk)) {
    pr$user_rows[r] <- paste(sort(inv$row_id[rk]), collapse = " ")
    pr$user_rows_name_subject[r] <- any(grepl(sub("^R/", "", pr$subject[r]), inv_text[rk], fixed = TRUE))
  }
}
# Unit flags used by the triage (direct text plus inherited helpers).
retired_re <- "execution_mode|event_mode|db_live|audit_log|checkpoint_every|telemetry_stride|write_fill_live|ledgr_write_fill_events|\\bt_pulse\\b|telemetry_samples"
srcs <- lapply(stats::setNames(files, vapply(files, rel, "")), readLines, warn = FALSE)
unit_text <- function(i) { l <- srcs[[u$file[i]]][u$first[i]:u$last[i]]; paste(l[!grepl("^\\s*#", l)], collapse = "\n") }
ut <- vapply(seq_len(nrow(u)), unit_text, "")
own_rc <- grepl(retired_re, ut, perl = TRUE)
rc <- own_rc
for (pass in 1:10) for (i in seq_len(nrow(u))) if (!rc[i] && any(rc[named_idx[[i]]])) rc[i] <- TRUE
shape_re <- "capture\\.output|expect_output|expect_snapshot|\\bprint\\(|\\bformat\\(|\\bncol\\(|expect_named\\(|length\\(names\\(|\\bstr\\("
producer_re <- "ledgr_experiment\\(|ledgr_run_info\\(|ledgr_run_list\\(|ledgr_compare_runs\\(|ledgr_config\\("
hash_re <- "[\"'][0-9a-f]{32,}[\"']"
ukey <- paste(u$file, u$kind, u$test)
pi <- match(paste(pr$file, pr$kind, pr$test), ukey)
pr$unit_rc <- rc[pi]
pr$unit_shape <- grepl(shape_re, ut[pi], perl = TRUE) & grepl(producer_re, ut[pi], perl = TRUE)
pr$unit_hash <- grepl(hash_re, ut[pi], perl = TRUE)
# Change subjects whose only change is a retired control (LR-12, LR-20, LR-27).
rc_only <- pl$fn[pl$plan == "change" & grepl("^LR-12, LR-20, LR-27 \\(pulse plumbing Section 7", pl$authority)]
# A value spelling (captured, compared, scanned or mocked) is always read.
plain_use <- pr$how == "inherited" | pr$spelling %in% c("call", "ns_call", "dollar_call")
plain_use <- plain_use & !(pr$ctx %in% c(scan_like, mock_like))
pr$triage <- ifelse(pr$subject %in% rc_only & pr$unit_rc & nzchar(pr$in_census), "rc_family_in_census",
  ifelse(pr$subject %in% rc_only & !pr$unit_rc & plain_use & !pr$unit_shape & !pr$unit_hash & pr$kind == "block", "rc_rule_plain_use",
  ifelse(pr$subject %in% rc_only & !pr$unit_rc & plain_use & pr$kind == "helper", "rc_rule_plain_use_helper", "read")))
pr$status <- ifelse(pr$census_known, "census_known",
  ifelse(pr$row_names_subject, "covered_by_row",
    ifelse(pr$disp_names_subject, "covered_by_disposition",
      ifelse(pr$user_rows_name_subject, "covered_by_user_row", "new"))))
pr <- pr[order(pr$file, pr$kind, pr$test, pr$subject), ]
utils::write.csv(pr, file.path(out, "census_round1_pairs.csv"), row.names = FALSE)
# One row per unit.
uk <- unique(pr[c("file", "test", "kind")])
agg <- function(x) paste(sort(unique(x[nzchar(x)])), collapse = " ")
res <- do.call(rbind, lapply(seq_len(nrow(uk)), function(j) {
  p <- pr[pr$file == uk$file[j] & pr$test == uk$test[j] & pr$kind == uk$kind[j], ]
  nw <- p[p$status == "new", ]
  i <- which(u$file == uk$file[j] & u$test == uk$test[j] & u$kind == uk$kind[j])[1L]
  data.frame(file = uk$file[j], test = uk$test[j], kind = uk$kind[j], first = u$first[i], last = u$last[i],
    direct = agg(paste0(p$subject[p$how == "direct"], "[", p$spelling[p$how == "direct"], ifelse(nzchar(p$ctx[p$how == "direct"]), paste0("@", p$ctx[p$how == "direct"]), ""), "]")),
    inherited = agg(p$subject[p$how == "inherited"]),
    via = agg(unlist(strsplit(p$via, " "))),
    families = agg(p$family),
    new_subjects = agg(nw$subject),
    new_families = agg(nw$family),
    row_id = agg(p$row_id), user_rows = agg(unlist(strsplit(p$user_rows, " "))),
    census_status = agg(p$in_census), disposition = agg(p$disposition),
    status = if (nrow(nw)) "new" else if (all(p$status == "census_known")) "census_known" else "covered",
    triage = if (!nrow(nw)) "" else if (any(nw$triage == "read")) "read" else agg(nw$triage),
    stringsAsFactors = FALSE)
}))
utils::write.csv(res, file.path(out, "census_round1.csv"), row.names = FALSE)
cat("units scanned", nrow(u), "(", paste(names(table(u$kind)), table(u$kind), collapse = ", "), ")\n")
cat("units with a hit", nrow(res), "; pairs", nrow(pr), "\n")
print(table(pr$status, pr$family))
print(table(res$status, res$kind))
nw <- res[res$status == "new", ]
cat("new units by triage and kind:\n"); print(table(nw$triage, nw$kind))
