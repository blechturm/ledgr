# The recorded oracle's checker (Cut 27 decision 7, LDG-3282): compares a
# candidate's outputs with the pin's records without loading the pin, or
# ledgr at all (asserted at the end).
#
#   Rscript oracle_check.R --records=<dir> --manifest=<dir> --candidate=<dir>
#     --out=<csv> [--accepted=<csv>]
#
# Records: as oracle_manifest.R describes, under --records; the manifest
# (oracle_records.csv, oracle_tables.csv) under --manifest. Candidate: the
# same layout with the candidate's outputs, gate/<workload>_lean.rds
# (loop_parity.R --dump-lean) and cut18/cut18_lean_d0.rds and
# cut18_lean_d1.rds (cut18_witness.R --dump).
#
# Fails (exit 1) on:
# - a record the manifest lists that is missing, or whose sha256 differs
#   (corrupt); a file under --records the manifest does not list (extra);
#   a loaded record whose tables disagree with oracle_tables.csv;
# - a candidate output missing for a recorded workload or case;
# - a path, table or case present on one side only;
# - a table or case not identical() to the record, unless --accepted lists
#   it (kind, key, path, table, authority, candidate_sha256): an accepted
#   difference must name its authority (a ledger entry or format/identity
#   change) and the candidate's exact table digest; an accepted row that no
#   comparison uses also fails.
#
# --dispositions=<csv> (LDG-3285, Cut 28; evidence/ldg3285/population.md):
# the approved dispositions of records whose harness subject or callable
# retires at the switch (kind, id, recorded_in, subject, disposition,
# authority, replacement_witness, notes). The record archive is still checked
# in full (step 1, and every record against oracle_tables.csv). Then:
# - the table must be well formed: known kind (workload, case, fault) and
#   disposition (compare_unchanged, compare_under_difference, retarget,
#   retire_harness_only), a subject and an authority on every row, a
#   replacement witness on every retarget, no (kind, id) twice (a fault:
#   no (recorded_in, id) twice); a workload id
#   must be a recorded workload, a case id a recorded case, a fault id a name
#   in its recorded_in file (relative to this script's directory);
# - a retarget or retire_harness_only row takes its workload or case out of
#   the comparison: its record is still validated, and a candidate output
#   for it must be absent (present: an extra retirement);
# - every other recorded workload and case is a surviving output: required
#   exactly once (missing: an unlisted omission; a candidate output, path,
#   table or case name for no record, or given twice, fails);
# - a compare_under_difference row is unused, and fails, unless some
#   comparison of its workload or case is ACCEPTED through --accepted.
# Fault rows are checked for form only here; O6 (LDG-3292) executes them.
# Without --dispositions the checker behaves exactly as before.
#
# Scoped acceptances (LDG-3292, its second acceptance item): when the
# --accepted table has a `rules` column, every row is a scoped acceptance and
# must carry rules (an unscoped row fails). `rules` lists the row's exact
# affected fields and their independently specified transformations, items
# separated by ";", each `field|op|arg|AUTHORITY`. `field` is a column, or
# `value[<key>]` for the value cells of a key/value table's row <key> (the
# key is the table's first column). The record's table is transformed item by
# item; environment items (env_*) normalize the named field on both sides; then
# the transformed record must be identical() to the normalized candidate, so
# every other field, value, type, attribute, order and population is held
# identical; after that the row's candidate_sha256 must equal the digest of
# the normalized candidate table (an integrity check, not an authorization).
# Each item must apply (an item that changes no cell fails). Each AUTHORITY
# must be a code of the registry below, and the row's `authority` column must
# equal its items' codes, sorted and joined by "+" (an unknown or unlisted
# authority fails). Ops:
#   drop_column           the record's column is removed (with its a0_types entry)
#   map        old>new    every cell must be `old` and becomes `new`
#   json_drop  name       each cell loses its one JSON member "name":<scalar>
#   json_map   name:o>n   each cell's one member "name":o becomes "name":n
#   a0_drop    name       an a0-encoded list cell loses its one character
#                         element `name`; its length prefix drops by one
#   bijection  class      identity-derived values: record value v becomes the
#                         candidate's w, where v -> w is one injective mapping
#                         per workload and class across every table and field
#                         that names the class (consistency of dependent fields)
#   wf_prefix  class      walk-forward run ids `wf_<12 hex>_...` (also comma
#                         lists, event ids and run ids inside a config; a cell
#                         naming no run id must be unchanged): the 12-hex prefix is mapped by
#                         the injective mapping <class>12, which must equal
#                         the first 12 characters of the <class> bijection
#   env_tmp               environment: the R session temp directory and the
#                         runner's work directory name in a path,
#                         Rtmp<id>/(loop_parity|oracle_candidate)/, become
#                         <SESSION_TMP>/ on both sides
#   env_clock             environment: a wall-clock UTC timestamp
#                         (YYYY-MM-DDTHH:MM:SSZ) becomes <WALL_CLOCK> on both sides
#   path_map   old>new    a cut18 case outcome (kind cut18, key d0/d1, path the
#                         case): `field` is a "/"-separated path into the nested
#                         outcome (error/fields/call) holding the character
#                         scalar `old`, which becomes `new`; the case's only items
# --gate-only=1: the cut18 records are still checked against the manifest,
# but their comparisons are left to O4 (reported SKIPPED, not compared).
local({
  argv <- commandArgs(TRUE)
  arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  assign("ck", list(records = arg("records"), manifest = arg("manifest"), candidate = arg("candidate"),
                    out = arg("out"), accepted = arg("accepted", ""), dispositions = arg("dispositions", ""),
                    gate_only = identical(arg("gate-only", "0"), "1")), globalenv())
})
# The authorities a scoped acceptance may name (LDG-3292).
authority_registry <- c(
  IDENTITY_RULE_6 = "identity rule 6 (pulse plumbing synthesis Section 5 Q4; LR-12, LR-20): config identity drops the retired execution-mode and checkpoint fields; identity_rule_version 6; identity-derived hashes and ids follow",
  STORE_SCHEMA_126 = "store schema 126 (pulse plumbing synthesis Section 5 Q4; LR-12, LR-20)",
  EXECUTION_MODE_REMOVED = "the retired execution_mode (LR-12): the runs and run_telemetry column and the execution-assumptions element",
  FEATURE_ENGINE_VERSION = "feature_engine_version moves with the bound preparation helpers (Cut 28 decision 7; holistic A H1)",
  FEE_SPLIT = "the stored fills reader splits leg fees with ledgr_fill_leg_fees() (amendment fee split)",
  Q3 = "deletion-readiness seed v2 Q3 (Cut 28 decision 5)",
  ENV_DB_PATH = "environment: the database path's R session temp directory and the runner's work directory name",
  ENV_WALL_CLOCK = "environment: the wall-clock walk_forward/wf_folds selected_at_utc (RNG cut decision 17)",
  RISK_MERGE_CALL = "a risk refusal's condition call names ledgr_apply_risk_plan(), the one risk application the helpers merged into (deletion-readiness seed v2 Section 4.3; Cut 28 amendment_ws49b (2))")
sha <- function(x) digest::digest(x, algo = "sha256")
sha_file <- function(f) digest::digest(file = f, algo = "sha256")
rec <- utils::read.csv(file.path(ck$manifest, "oracle_records.csv"), stringsAsFactors = FALSE)
tab <- utils::read.csv(file.path(ck$manifest, "oracle_tables.csv"), stringsAsFactors = FALSE, na.strings = "NA")
acc <- if (nzchar(ck$accepted)) utils::read.csv(ck$accepted, stringsAsFactors = FALSE, colClasses = "character", na.strings = character()) else
  data.frame(kind = character(), key = character(), path = character(), table = character(),
             authority = character(), candidate_sha256 = character())
acc$used <- rep(FALSE, nrow(acc))
scoped <- "rules" %in% names(acc)
if (scoped) acc$rules[is.na(acc$rules)] <- ""
out <- list()
note <- function(kind, key, path, table, status, detail = "") {
  out[[length(out) + 1L]] <<- data.frame(kind = kind, key = key, path = path, table = table, status = status,
                                          detail = detail, stringsAsFactors = FALSE)
}

# 1. the records against the manifest
present <- sort(list.files(ck$records, recursive = TRUE), method = "radix")
for (f in setdiff(present, rec$file)) note("record", f, "", "", "FAIL", "extra record file not in the manifest")
ok_rec <- logical(nrow(rec))
for (i in seq_len(nrow(rec))) {
  p <- file.path(ck$records, rec$file[[i]])
  if (!file.exists(p)) { note("record", rec$file[[i]], "", "", "FAIL", "missing record file"); next }
  if (!identical(sha_file(p), rec$sha256[[i]])) { note("record", rec$file[[i]], "", "", "FAIL", "record sha256 differs from the manifest (corrupt)"); next }
  ok_rec[[i]] <- TRUE
}

# 1b. the disposition table (only with --dispositions)
retired <- list(gate = character(), cut18 = character())
differ_rows <- NULL
if (nzchar(ck$dispositions)) {
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  cols <- c("kind", "id", "recorded_in", "subject", "disposition", "authority", "replacement_witness", "notes")
  classes <- c("compare_unchanged", "compare_under_difference", "retarget", "retire_harness_only")
  disp <- utils::read.csv(ck$dispositions, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
  if (length(miss <- setdiff(cols, names(disp)))) {
    note("disposition", "", "", "", "FAIL", paste("disposition table lacks column(s):", paste(miss, collapse = ", ")))
    disp <- disp[0L, , drop = FALSE]
  }
  gate_ids <- rec$key[rec$kind == "gate"]
  case_ids <- tab$path[tab$kind == "cut18"]
  # a fault name is unique within its registry file; workloads and cases are unique outright
  dkey <- paste(disp$kind, ifelse(disp$kind == "fault", disp$recorded_in, ""), disp$id)
  dup <- duplicated(dkey) | duplicated(dkey, fromLast = TRUE)
  ok_disp <- logical(nrow(disp))
  for (j in seq_len(nrow(disp))) {
    d <- disp[j, ]
    bad <- c(
      if (!d$kind %in% c("workload", "case", "fault")) paste0("unknown kind '", d$kind, "'"),
      if (!d$disposition %in% classes) paste0("unknown disposition class '", d$disposition, "'"),
      if (!nzchar(d$id) || !nzchar(d$subject) || !nzchar(d$authority)) "incomplete row (id, subject and authority are required)",
      if (identical(d$disposition, "retarget") && !nzchar(d$replacement_witness)) "a retarget without a replacement witness",
      if (dup[[j]]) "duplicate disposition (the same kind and id, and for a fault the same recorded_in, given twice)",
      if (d$kind == "workload" && !d$id %in% gate_ids) "unknown id: not a recorded workload",
      if (d$kind == "case" && !d$id %in% case_ids) "unknown id: not a recorded case",
      if (d$kind == "fault" && !(nzchar(d$recorded_in) && file.exists(file.path(here, d$recorded_in)) &&
          any(grepl(paste0("(^|[^A-Za-z0-9_.])", gsub(".", "[.]", d$id, fixed = TRUE), "($|[^A-Za-z0-9_.])"),
                    readLines(file.path(here, d$recorded_in), warn = FALSE))))) "unknown fault id: not a name in its recorded_in file")
    k <- if (d$kind == "case") "cut18" else d$kind
    if (length(bad)) note(k, d$id, "", "", "FAIL", paste(bad, collapse = "; "))
    else ok_disp[[j]] <- TRUE
    if (length(bad) == 0L && d$kind == "fault") note("fault", d$id, "", "", "DISPOSITION", paste0(d$disposition, ": ", d$authority))
  }
  gone <- ok_disp & disp$disposition %in% c("retarget", "retire_harness_only")
  retired$gate <- disp$id[gone & disp$kind == "workload"]
  retired$cut18 <- disp$id[gone & disp$kind == "case"]
  retired$detail <- stats::setNames(paste0(disp$disposition, ": ", disp$authority), paste(disp$kind, disp$id))
  differ_rows <- disp[ok_disp & disp$disposition == "compare_under_difference" & disp$kind != "fault", , drop = FALSE]
  # a candidate output for no recorded workload
  for (f in setdiff(sub("_lean[.]rds$", "", list.files(file.path(ck$candidate, "gate"), pattern = "_lean[.]rds$")), gate_ids)) {
    note("gate", f, "", "", "FAIL", "candidate output for no recorded workload")
  }
}

# 2. each record against its candidate output
accept <- function(kind, key, path, table, cand) {
  j <- which(acc$kind == kind & acc$key == key & acc$path == path & acc$table == table)
  if (length(j) != 1L) return("")
  acc$used[[j]] <<- TRUE
  if (identical(acc$candidate_sha256[[j]], sha(cand))) acc$authority[[j]] else NA_character_
}
# --- scoped acceptances -----------------------------------------------------
idmaps <- new.env(parent = emptyenv())   # per workload and class: old -> new
idmap_pair <- function(key, class, old, new) {
  m <- if (exists(paste(key, class), envir = idmaps)) get(paste(key, class), envir = idmaps) else character()
  bad <- character()
  for (i in seq_along(old)) {
    o <- old[[i]]; n <- new[[i]]
    if (is.na(o) || is.na(n)) { if (!identical(is.na(o), is.na(n))) bad <- c(bad, "NA on one side only"); next }
    if (o %in% names(m)) { if (!identical(m[[o]], n)) bad <- c(bad, sprintf("%s maps to two values", o)) }
    else if (n %in% m) bad <- c(bad, sprintf("%s is the image of two values", n))
    else m[[o]] <- n
  }
  assign(paste(key, class), m, envir = idmaps)
  unique(bad)
}
env_tmp_re <- "Rtmp[A-Za-z0-9]+(/|\\\\+)(loop_parity|oracle_candidate)(/|\\\\+)"
env_ops <- c("env_tmp", "env_clock")
# Applies one rule item to cells `x` (a character or other atomic column, or
# the selected value cells); returns list(x, problems, changed).
rule_cells <- function(x, op, arg, side, key) {
  p <- character(); changed <- 0L
  chr <- function() if (!is.character(x)) p <<- c(p, sprintf("%s applies to character cells only", op))
  if (op == "map") {
    oe <- strsplit(arg, ">", fixed = TRUE)[[1L]]
    if (length(oe) != 2L) return(list(x = x, problems = "map needs old>new", changed = 0L))
    if (!all(as.character(x) == oe[[1L]], na.rm = FALSE) || anyNA(x)) p <- c(p, sprintf("a cell is not %s", oe[[1L]]))
    changed <- sum(as.character(x) != oe[[2L]], na.rm = TRUE)
    x[] <- if (is.character(x)) oe[[2L]] else methods::as(oe[[2L]], class(x)[[1L]])
  } else if (op %in% c("json_drop", "json_map")) {
    chr()
    if (op == "json_drop") {
      re <- sprintf('"%s":(-?[0-9.eE+]+|"[^"]*"|true|false|null),|,"%s":(-?[0-9.eE+]+|"[^"]*"|true|false|null)', arg, arg)
      to <- ""
    } else {
      nm <- sub(":.*$", "", arg); oe <- strsplit(sub("^[^:]*:", "", arg), ">", fixed = TRUE)[[1L]]
      re <- sprintf('"%s":\\Q%s\\E(?=[,}])', nm, oe[[1L]])
      to <- sprintf('"%s":%s', nm, oe[[2L]])
    }
    hits <- vapply(gregexpr(re, x, perl = TRUE), function(g) sum(g > 0L), integer(1L))
    if (any(hits != 1L)) p <- c(p, sprintf("%s %s: a cell has %s matches, not exactly one", op, arg, paste(unique(hits[hits != 1L]), collapse = "/")))
    x <- sub(re, to, x, perl = TRUE); changed <- sum(hits)
  } else if (op == "a0_drop") {
    chr()
    re <- sprintf("@%d:%sA9:character\\[1\\]\\(\\d+:[^)]*\\)", nchar(arg), arg)
    hits <- vapply(gregexpr(re, x, perl = TRUE), function(g) sum(g > 0L), integer(1L))
    lens <- suppressWarnings(as.integer(sub("^L4:list\\[([0-9]+)\\]\\(.*$", "\\1", x)))
    if (any(hits != 1L) || anyNA(lens)) p <- c(p, sprintf("a0_drop %s: a cell is not an a0 list with exactly one such element", arg))
    else x <- paste0("L4:list[", lens - 1L, "](", sub("^L4:list\\[[0-9]+\\]\\(", "", sub(re, "", x, perl = TRUE)))
    changed <- sum(hits)
  } else if (op == "env_tmp") {
    chr()
    hits <- vapply(gregexpr(env_tmp_re, x, perl = TRUE), function(g) sum(g > 0L), integer(1L))
    x <- gsub(env_tmp_re, "<SESSION_TMP>/", x, perl = TRUE); changed <- sum(hits)
  } else if (op == "env_clock") {
    chr()
    ok <- !is.na(x) & grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$", x)
    if (!all(ok)) p <- c(p, "env_clock: a cell is not a UTC timestamp")
    x[ok] <- "<WALL_CLOCK>"; changed <- sum(ok)
  } else {
    p <- c(p, sprintf("unknown op '%s'", op))
  }
  list(x = x, problems = p, changed = changed)
}
# The scoped comparison of record table `a` with candidate table `b` under the
# acceptance row `r`; returns list(ok, detail).
scoped_compare <- function(key, a, b, r) {
  items <- strsplit(strsplit(r$rules, ";", fixed = TRUE)[[1L]], "|", fixed = TRUE)
  p <- character()
  if (!length(items)) return(list(ok = FALSE, detail = "unscoped acceptance: no rules"))
  if (any(lengths(items) != 4L)) return(list(ok = FALSE, detail = "a rule item is not field|op|arg|AUTHORITY"))
  auths <- vapply(items, `[[`, "", 4L)
  if (length(u <- setdiff(auths, names(authority_registry)))) p <- c(p, paste("unknown authority:", paste(u, collapse = ", ")))
  if (!identical(paste(sort(unique(auths)), collapse = "+"), r$authority)) {
    p <- c(p, sprintf("authority '%s' is not the items' authorities '%s'", r$authority, paste(sort(unique(auths)), collapse = "+")))
  }
  if (!is.data.frame(a) || !is.data.frame(b)) {
    # A recorded case outcome (cut18): only path_map items, each changing one
    # character scalar at a path of the nested outcome.
    if (!all(vapply(items, `[[`, "", 2L) == "path_map")) return(list(ok = FALSE, detail = "a case outcome takes path_map items only"))
    ta <- a
    for (it in items) {
      path <- strsplit(it[[1L]], "/", fixed = TRUE)[[1L]]
      oe <- strsplit(it[[3L]], ">", fixed = TRUE)[[1L]]
      v <- tryCatch(ta[[path]], error = function(e) NULL)
      if (length(oe) != 2L || !is.character(v) || length(v) != 1L || !identical(v, oe[[1L]])) {
        p <- c(p, sprintf("path_map %s: the record's value is not the character scalar %s", it[[1L]], oe[[1L]])); next
      }
      ta[[path]] <- oe[[2L]]
    }
    if (length(p)) return(list(ok = FALSE, detail = paste(unique(p), collapse = "; ")))
    if (!identical(ta, b)) return(list(ok = FALSE, detail = "after the scoped transformation the case outcomes still differ"))
    if (!identical(sha(b), r$candidate_sha256)) return(list(ok = FALSE, detail = "the scoped transformation holds, but the candidate's table digest differs"))
    return(list(ok = TRUE, detail = paste0(r$authority, ": ", r$rules)))
  }
  ta <- a; nb <- b
  for (it in items) {
    field <- it[[1L]]; op <- it[[2L]]; arg <- it[[3L]]
    kv <- regmatches(field, regexec("^value\\[(.+)\\]$", field))[[1L]]
    col <- if (length(kv)) "value" else field
    if (op == "drop_column") {
      if (!col %in% names(ta)) { p <- c(p, sprintf("drop_column %s: not a record column", col)); next }
      if (col %in% names(nb)) p <- c(p, sprintf("drop_column %s: the candidate still has it", col))
      keep <- names(ta) != col
      types <- attr(ta, "a0_types", exact = TRUE)
      ta <- ta[, keep, drop = FALSE]
      if (!is.null(types)) attr(ta, "a0_types") <- types[keep]
      for (nm in setdiff(names(attributes(a)), c("names", "row.names", "class", "a0_types"))) attr(ta, nm) <- attr(a, nm)
      next
    }
    if (!col %in% names(ta) || !col %in% names(nb)) { p <- c(p, sprintf("%s: not a column on both sides", col)); next }
    rows_a <- rows_b <- seq_len(nrow(ta))
    if (length(kv)) {
      rows_a <- which(as.character(ta[[1L]]) == kv[[2L]]); rows_b <- which(as.character(nb[[1L]]) == kv[[2L]])
      if (!length(rows_a) || !identical(rows_a, rows_b)) { p <- c(p, sprintf("%s: key rows differ or are absent", field)); next }
    } else if (nrow(ta) != nrow(nb)) { p <- c(p, sprintf("%s: row counts differ", field)); next }
    if (op %in% c("bijection", "wf_prefix")) {
      av <- as.character(ta[[col]][rows_a]); bv <- as.character(nb[[col]][rows_b])
      if (identical(av, bv)) { p <- c(p, sprintf("%s %s: changes no cell (unused item)", op, field)); next }
      if (op == "bijection") {
        p <- c(p, idmap_pair(key, arg, av, bv))
        ta[[col]][rows_a] <- nb[[col]][rows_b]
      } else {
        re <- "wf_([0-9a-f]{12})_"
        ga <- regmatches(av, gregexpr(re, av)); gb <- regmatches(bv, gregexpr(re, bv))
        # cells naming no run id stay as they are (grid labels)
        if (!identical(lengths(ga), lengths(gb)) || any(lengths(ga) == 0L & av != bv)) {
          p <- c(p, sprintf("wf_prefix %s: cells without matching run-id prefixes", col)); next
        }
        pa <- substr(unlist(ga), 4L, 15L); pb <- substr(unlist(gb), 4L, 15L)
        p <- c(p, idmap_pair(key, paste0(arg, "12"), pa, pb))
        m <- get(paste(key, paste0(arg, "12")), envir = idmaps)
        tv <- av
        for (o in unique(pa)) if (o %in% names(m)) tv <- gsub(paste0("wf_", o, "_"), paste0("wf_", m[[o]], "_"), tv, fixed = TRUE)
        ta[[col]][rows_a] <- tv
      }
      next
    }
    ra <- rule_cells(ta[[col]][rows_a], op, arg, "record", key)
    p <- c(p, ra$problems)
    ta[[col]][rows_a] <- ra$x
    if (op %in% env_ops) {
      rb <- rule_cells(nb[[col]][rows_b], op, arg, "candidate", key)
      p <- c(p, rb$problems)
      nb[[col]][rows_b] <- rb$x
      if (rb$changed == 0L) p <- c(p, sprintf("%s %s: no candidate cell to normalize (unused item)", op, field))
    } else if (ra$changed == 0L) p <- c(p, sprintf("%s %s: changes no cell (unused item)", op, field))
  }
  if (length(p)) return(list(ok = FALSE, detail = paste(unique(p), collapse = "; ")))
  if (!identical(ta, nb)) {
    cols <- union(names(ta), names(nb))
    d <- cols[!vapply(cols, function(cn) identical(ta[[cn]], nb[[cn]]), logical(1L))]
    return(list(ok = FALSE, detail = paste0("after the scoped transformation the tables still differ",
      if (length(d)) paste0(" in: ", paste(d, collapse = ", ")) else " (attributes or order)")))
  }
  if (!identical(sha(nb), r$candidate_sha256)) return(list(ok = FALSE, detail = "the scoped transformation holds, but the candidate's table digest differs"))
  list(ok = TRUE, detail = paste0(r$authority, ": ", r$rules))
}
compare <- function(kind, key, path, table, a, b) {
  if (identical(a, b)) return(note(kind, key, path, table, "IDENTICAL"))
  if (scoped) {
    j <- which(acc$kind == kind & acc$key == key & acc$path == path & acc$table == table)
    if (length(j) != 1L) return(note(kind, key, path, table, "FAIL", "different, not an accepted difference"))
    acc$used[[j]] <<- TRUE
    s <- scoped_compare(key, a, b, acc[j, ])
    return(note(kind, key, path, table, if (s$ok) "ACCEPTED" else "FAIL", s$detail))
  }
  auth <- accept(kind, key, path, table, b)
  if (is.na(auth)) note(kind, key, path, table, "FAIL", "accepted difference listed, but the candidate's table digest differs")
  else if (nzchar(auth)) note(kind, key, path, table, "ACCEPTED", auth)
  else note(kind, key, path, table, "FAIL", "different, not an accepted difference")
}
for (i in which(ok_rec)) {
  r <- rec[i, ]
  pin <- readRDS(file.path(ck$records, r$file))
  expect <- tab[tab$kind == r$kind & tab$key == r$key, ]
  if (r$kind == "gate") {
    got <- do.call(rbind, lapply(names(pin), function(p) do.call(rbind, lapply(names(pin[[p]]), function(t)
      data.frame(path = p, table = t, sha256 = sha(pin[[p]][[t]]), stringsAsFactors = FALSE)))))
    if (!identical(paste(got$path, got$table, got$sha256), paste(expect$path, expect$table, expect$sha256))) {
      note("gate", r$key, "", "", "FAIL", "record tables disagree with oracle_tables.csv"); next
    }
    cf <- file.path(ck$candidate, "gate", paste0(r$key, "_lean.rds"))
    if (r$key %in% retired$gate) {
      if (file.exists(cf)) note("gate", r$key, "", "", "FAIL", "extra retirement: a candidate output is present for a retired workload")
      else note("gate", r$key, "", "", "RETIRED", retired$detail[[paste("workload", r$key)]])
      next
    }
    if (!file.exists(cf)) { note("gate", r$key, "", "", "FAIL", "candidate output missing"); next }
    cand <- readRDS(cf)
    if (nzchar(ck$dispositions) && (anyDuplicated(names(cand)) || any(vapply(cand, function(p) anyDuplicated(names(p)) > 0L, logical(1L))))) {
      note("gate", r$key, "", "", "FAIL", "a path or table is given twice in the candidate output")
    }
    for (p in union(names(pin), names(cand))) for (t in union(names(pin[[p]]), names(cand[[p]]))) {
      a <- pin[[p]][[t]]; b <- cand[[p]][[t]]
      if (is.null(a) || is.null(b)) note("gate", r$key, p, t, "FAIL", if (is.null(a)) "table only in the candidate" else "table only in the record")
      else compare("gate", r$key, p, t, a, b)
    }
  } else {
    if (!identical(sort(names(pin)), sort(expect$path)) ||
        !identical(vapply(names(pin), function(k) sha(pin[[k]]), ""), stats::setNames(expect$sha256, expect$path)[names(pin)])) {
      note("cut18", r$key, "", "", "FAIL", "record cases disagree with oracle_tables.csv"); next
    }
    if (ck$gate_only) { note("cut18", r$key, "", "", "SKIPPED", "--gate-only: the cut18 cases are compared by O4"); next }
    for (d in c("d0", "d1")) {
      cf <- file.path(ck$candidate, "cut18", paste0("cut18_lean_", d, ".rds"))
      if (!file.exists(cf)) { note("cut18", d, "", "", "FAIL", "candidate output missing"); next }
      cand <- readRDS(cf)
      if (nzchar(ck$dispositions) && anyDuplicated(names(cand))) {
        note("cut18", d, "", "", "FAIL", paste("a case is given twice in the candidate output:", paste(unique(names(cand)[duplicated(names(cand))]), collapse = ", ")))
      }
      for (k in union(names(pin), names(cand))) {
        if (k %in% retired$cut18) {
          if (!is.null(cand[[k]])) note("cut18", d, k, "", "FAIL", "extra retirement: a candidate outcome is present for a retired case")
          else note("cut18", d, k, "", "RETIRED", retired$detail[[paste("case", k)]])
        } else if (is.null(pin[[k]]) || is.null(cand[[k]])) note("cut18", d, k, "", "FAIL", if (is.null(pin[[k]])) "case only in the candidate" else "case only in the record")
        else compare("cut18", d, k, "", pin[[k]], cand[[k]])
      }
    }
  }
}
for (j in which(!acc$used)) note(acc$kind[[j]], acc$key[[j]], acc$path[[j]], acc$table[[j]], "FAIL", "accepted difference not observed")
if (scoped) {
  dk <- paste(acc$kind, acc$key, acc$path, acc$table)
  for (j in which(duplicated(dk))) note(acc$kind[[j]], acc$key[[j]], acc$path[[j]], acc$table[[j]], "FAIL", "an acceptance is listed twice")
  # A walk-forward prefix mapping must be the first 12 characters of its
  # session bijection.
  for (nm in grep("12$", ls(idmaps), value = TRUE)) {
    m12 <- get(nm, envir = idmaps); base <- sub("12$", "", nm)
    m <- if (exists(base, envir = idmaps)) get(base, envir = idmaps) else character()
    pre <- stats::setNames(substr(m, 1L, 12L), substr(names(m), 1L, 12L))
    bad <- names(m12)[!names(m12) %in% names(pre) | m12[names(m12)] != pre[names(m12)]]
    if (length(bad)) note("gate", sub(" .*$", "", nm), "", "", "FAIL",
      sprintf("walk-forward run-id prefixes are not their session ids' prefixes (%s)", paste(bad, collapse = ", ")))
  }
}
for (j in seq_len(NROW(differ_rows))) {
  d <- differ_rows[j, ]
  so_far <- do.call(rbind, out)
  hit <- if (d$kind == "workload") so_far$kind == "gate" & so_far$key == d$id else so_far$kind == "cut18" & so_far$path == d$id
  if (!any(hit & so_far$status == "ACCEPTED")) {
    note(if (d$kind == "workload") "gate" else "cut18", d$id, "", "", "FAIL",
         "unused disposition: compare_under_difference, but no comparison is an accepted difference")
  }
}
res <- do.call(rbind, out)
if ("ledgr" %in% loadedNamespaces()) stop("oracle_check.R loaded ledgr")
utils::write.csv(res, ck$out, row.names = FALSE)
cat(sprintf("%s\n", paste(names(table(res$status)), table(res$status), sep = " ", collapse = ", ")))
bad <- res[res$status == "FAIL", ]
if (nrow(bad)) print(utils::head(bad, 20), row.names = FALSE)
cat(if (nrow(bad)) "ORACLE CHECK FAIL\n" else if (ck$gate_only) "ORACLE CHECK PASS (gate only)\n" else "ORACLE CHECK PASS\n")
quit(save = "no", status = if (nrow(bad)) 1L else 0L)
