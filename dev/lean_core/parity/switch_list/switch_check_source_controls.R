# Controls for switch_check.R's source checks (supplement re-review 3, Q2 and
# Q3), on the model tree placement_sites_controls.R writes (R/ plus the lean
# modules renamed through the name map). Each variant edits one function in a
# copy and must change the source-only result by exactly its expected lines.
#   Rscript switch_check_source_controls.R --repo=<repository> --model-tree=<scratch>/model_tree
#     --scratch=<empty dir> --out=<csv>
a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE)[[1L]])
repo <- normalizePath(a("repo"), winslash = "/"); model <- normalizePath(a("model-tree"), winslash = "/")
scratch <- a("scratch"); out <- a("out")
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
base <- file.path(repo, "dev/lean_core/parity/evidence/ldg3285")
check <- file.path(repo, "dev/lean_core/parity/switch_list/switch_check.R")
run <- function(tree) {
  o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript.exe"), c(check, paste0("--baseline=", base), paste0("--candidate-tree=", tree), "--sources-only=1"),
    stdout = TRUE, stderr = TRUE))
  # Drop printed vectors (the scanner's summary is [n] after startup warnings),
  # the startup-warning header, the status line and locale warnings (WS48 close review C1).
  o[!grepl("^\\[[0-9]+\\]|^During startup - Warning messages:", o) & !startsWith(o, "switch check:") & !grepl("^Warning|^In |setting|LC_", o)]
}
# A copy of the model with one top-level definition replaced (in the files
# matching files_like: "^zz_" for the lean definition the model takes last).
variant <- function(name, fn, replacement, files_like = "") {
  tree <- file.path(scratch, name); dir.create(file.path(tree, "R"), recursive = TRUE, showWarnings = FALSE)
  files <- list.files(file.path(model, "R"), full.names = TRUE)
  invisible(file.copy(files, file.path(tree, "R"), overwrite = TRUE))
  hit <- 0L
  for (f in list.files(file.path(tree, "R"), pattern = files_like, full.names = TRUE)) {
    ex <- parse(f, keep.source = TRUE); sr <- attr(ex, "srcref"); x <- readLines(f, warn = FALSE)
    for (i in rev(seq_along(ex))) {
      e <- ex[[i]]
      if (is.call(e) && as.character(e[[1L]])[1L] %in% c("<-", "=") && identical(e[[2L]], as.name(fn))) {
        x <- c(x[seq_len(sr[[i]][[1L]] - 1L)], replacement, x[-seq_len(sr[[i]][[3L]])]); hit <- hit + 1L
      }
    }
    writeLines(x, f)
  }
  stopifnot(hit >= 1L)
  tree
}
base_out <- run(model)
cases <- list(
  input_check_noop = list(variant("input_check_noop", "ledgr_fill_input_check", "ledgr_fill_input_check <- function(fill, i, single = FALSE) invisible(TRUE)"),
    plus = "debug-only refusal missing from its owner: R/ledger-writer.R::ledgr_fill_input_check#1 (owner ledgr_fill_input_check)", minus = character()),
  settled_witness_noop = list(variant("settled_witness_noop", "ledgr_facts_debug_settled", "ledgr_facts_debug_settled <- function(facts_state, i, cash, positions, lot_state) invisible(TRUE)"),
    plus = "debug-only refusal missing from its owner: dev/lean_core/facts.R::lean_facts_debug_settled#1 (owner ledgr_facts_debug_settled)", minus = character()),
  cost_check_moved = list(variant("cost_check_moved", "ledgr_cost_model_resolve", c(
      "ledgr_cost_model_resolve <- function(model, side, qty, open) {",
      "  cols <- list(price = open, fee = 0 * qty)",
      "  if (.ledgr_debug && length(cols$price) != length(qty)) rlang::abort(\"The cost resolver must return one price and one fee per fill.\", class = c(\"ledgr_invalid_pulse_plan\", \"ledgr_invalid_fold_execution\"))",
      "  cols",
      "}"), files_like = "^zz_"),
    plus = character(),
    minus = c("debug-only refusal missing from its owner: R/fold-carrier.R::ledgr_plan_resolve#1 (owner ledgr_cost_model_resolve)",
      "placement has 0 sites, 1 expected: ledgr_cost_model_resolve -> rlang::abort (The cost resolver must return one price )")))
res <- list(data.frame(control = "model", expected = "", got = paste(length(base_out), "problems"), ok = length(base_out) > 0L))
for (nm in names(cases)) {
  got <- run(cases[[nm]][[1L]])
  added <- setdiff(got, base_out); removed <- setdiff(base_out, got)
  ok <- setequal(added, cases[[nm]]$plus) && setequal(removed, cases[[nm]]$minus)
  res[[nm]] <- data.frame(control = nm, expected = paste(c(paste("+", cases[[nm]]$plus), paste("-", cases[[nm]]$minus)), collapse = " | "),
    got = paste(c(paste("+", added), paste("-", removed)), collapse = " | "), ok = ok)
}
res <- do.call(rbind, res)
utils::write.csv(res, out, row.names = FALSE)
for (k in seq_len(nrow(res))) cat(sprintf("%-22s %s\n", res$control[k], if (res$ok[k]) "OK" else paste("FAIL; got:", res$got[k])))
if (!all(res$ok)) quit(status = 1L)
cat("SOURCE CONTROLS PASS\n")
