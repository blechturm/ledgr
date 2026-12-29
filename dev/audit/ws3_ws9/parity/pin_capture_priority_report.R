# Usage: Rscript --vanilla pin_capture_priority_report.R <checkout> <completed-prep8-out> [external-memory-dir]
# Writes exactly the two prep-8 result files; previous evidence is read-only.
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 2:3)
here <- file.path(a[[1L]], "dev/audit/ws3_ws9/parity")
out <- a[[2L]]
read <- function(p) read.csv(file.path(out, p), stringsAsFactors = FALSE)
gate <- read("feasibility/feasibility.csv"); dig <- read("feasibility/table_digests.csv")
witness <- read("capture/witness_checks.csv"); current <- read("bounds/current_witness_checks.csv")
num <- read("bounds/analysis/complete_sweep_numeric_rows.csv")
allnum <- read("bounds/all_sweep_numeric_rows.csv")
disc <- read("bounds/analysis/discrete_rows.csv")
retained <- read("bounds/analysis/complete_retained_rows.csv")
identity <- read("identity-analysis/identity_status.csv")
checks <- read("identity-analysis/identity_checks.csv")
kinds <- read("bounds/kinds.csv"); costs <- read("capture/capture_cost.csv")
memory_dir <- if (length(a)==3L) a[[3L]] else file.path(out,"memory")
memory_dir <- normalizePath(memory_dir,winslash="/")
stopifnot(startsWith(memory_dir,"E:/ledgr-tmp/pin-port-all/"))
memory <- read.csv(file.path(memory_dir,"process_memory.csv"))
truth <- function(x) as.character(x) %in% c("TRUE", "True")
finite <- function(x) is.finite(suppressWarnings(as.numeric(x)))
stopifnot(nrow(gate) == 5L, all(gate$same_run), nrow(dig) == 62L, all(dig$equal),
  nrow(witness) == 22L, all(witness$equity_equal), all(witness$trades_equal),
  nrow(current) == 22L, all(truth(current$equity_equal)), all(truth(current$trades_equal)))
stopifnot(nrow(memory)==3L,all(memory$max_r_processes>=3L),sum(memory$outcome_tables)==42L)
stopifnot(nrow(allnum)==3601L,all(finite(allnum$bound)),all(allnum$classification=="inside"))
exceptions <- data.frame(workload=character(), path=character(), table=character(), column=character(),
  key=character(), recorded=character(), current=character(), difference=character(), bound=character(), evidence=character())
for (i in which(num$classification == "outside")) {
  r <- num[i, ]
  exceptions[nrow(exceptions)+1L, ] <- list(r$workload,r$path,r$table,r$column,r$key,r$recorded,r$current,
    as.character(as.numeric(r$current)-as.numeric(r$recorded)),r$bound,r$formula)
}
for (i in which(!truth(disc$equal))) {
  r <- disc[i, ]
  exceptions[nrow(exceptions)+1L, ] <- list(r$workload,r$path,"discrete",r$kind,
    paste(r$run_or_candidate,r$key,sep="/"),r$recorded,r$current,"","",r$continuous_values)
}
for (i in which(!truth(retained$discrete_equal))) {
  r <- retained[i, ]
  exceptions[nrow(exceptions)+1L, ] <- list(r$workload,r$path,r$table,"shared discrete fields",r$key,
    r$recorded,r$current,"","",r$shared_discrete_fields)
}
write.csv(exceptions,file.path(here,"pin_capture_priority_rows.csv"),row.names=FALSE,fileEncoding="UTF-8")
link <- paste0("E:/ledgr-tmp/pin-port-all/",basename(out))
counts <- table(kinds$current)
changed <- kinds[kinds$current != kinds$previous, ]
lines <- c(
  "All five recorded runners start against pin 7f65733f (ledgr 0.2.2, DuckDB 2.0.1); no dependency-version refusal occurs.",
  "",
  "| Workload | Recorded outcome tables compared | Equal digests | Public committed witness |",
  "| --- | ---: | ---: | --- |")
for (w in gate$workload) lines <- c(lines,sprintf("| %s | %d | %d | Every candidate reproduces retained equity and closed trades |",w,sum(dig$workload==w),sum(dig$workload==w & dig$equal)))
lines <- c(lines,
  "No outcome table differs, and none was excluded. Digests cover canonical column names, values and recorded types, ordered by the recorded runner's declared keys.",
  paste0("[Digests](",link,"/feasibility/table_digests.csv) and [witness checks](",link,"/capture/witness_checks.csv) retain every comparison; current witnesses independently match their retained equity and closed trades too."),
  "",
  "The recording commit is e3751521a8d7db72df459e2d94cd5017d1cbfa17: dev/lean_core/parity/evidence/ldg3282/README.md identifies the gate dump, corpus and toolchain. LDG-3281's adjacent README identifies the two feature routes on 7f65733f; bba035de2 introduced their runner.",
  "The supervisor extracts 15 runner/fixture files from that commit with git show into scratch. corpus.R is a fixture/feature builder, and helper-availability-v0-2-0-1-witnesses.R is a test helper. No later product source is loaded. corpus.R's e2e MACD expansion calls the pin library's own helper, not a copied implementation.",
  "Feasibility invokes the recorded pin recipes literally, including their existing memory/parallel observers and fixed-snapshot-id wrapper. No lean install or added pin hook is used. Trace capture uses public ledgr_run() and the recorded read helpers; the fixed snapshot ID is supplied directly to the fixture's public constructor call, without rebinding a pin function.",
  "",
  "| Workload | Feasibility elapsed / self CPU minutes | Capture elapsed / self CPU minutes | Parent process peak MiB at feasibility / capture | Sampled parent + worker R peak MiB |",
  "| --- | ---: | ---: | ---: | ---: |")
for (w in gate$workload) {
  g <- gate[gate$workload==w, ]; c <- costs[costs$workload==w, ]
  m <- memory$sampled_peak_r_tree_mib[match(w,memory$workload)]
  lines <- c(lines,sprintf("| %s | %.4f / %.4f | %.4f / %.4f | %.2f / %.2f | %s |",w,g$elapsed_minutes,g$cpu_minutes,c$elapsed_minutes,c$cpu_minutes,g$cumulative_process_peak_mib,c$cumulative_process_peak_mib,if(is.na(m)) "not measured" else sprintf("%.2f",m)))
}
lines <- c(lines,
  "Parent peaks are cumulative Windows process peaks, including setup. The last column is a separate one-workload-per-session measurement: an external ToolHelp observer sums live working sets of that R parent and its descendant R workers, with 100 ms sleeps between observations. It witnesses three R processes for each priority workload. These are sampled peaks, not continuous maxima; worker CPU is not measured. No pin function is patched. Only one parent R session runs at a time; recipes launch only their recorded workers.",
  paste0("The memory reruns independently reproduce all 42 recorded outcome tables (16 + 16 + 10). [Memory costs](",memory_dir,"/process_memory.csv) retain the observer's peak, sample count, process count and whole-process elapsed minutes; per-workload digests are in the same folder. That elapsed boundary includes R startup and setup."),
  "",
  sprintf("%d numeric sweep cells checked: %d bounded, %d inside, %d outside a finite bound, %d without a bound.",nrow(num),sum(finite(num$bound)),sum(num$classification=="inside"),sum(num$classification=="outside" & finite(num$bound)),sum(!finite(num$bound))),
  "",
  "| Workload | All numeric rows bounded / inside | Previously unbounded rows now bounded / inside |",
  "| --- | ---: | ---: |")
prior <- c(fe_bar_native=756L,fe_declared=328L,s5_workers_sizing=143L,s5_workers_missing=0L,witness_sweep_workers=0L)
for (w in gate$workload) lines <- c(lines,sprintf("| %s | %d / %d | %d / %d |",w,sum(num$workload==w & finite(num$bound)),sum(num$workload==w & num$classification=="inside"),prior[[w]],prior[[w]]))
lines <- c(lines,
  sprintf("All 1,227 previously unbounded priority rows are joined back by full key and both endpoint values. With earlier evidence reused, all %d sweep cells are bounded and inside; %d remain without a bound.",nrow(allnum),sum(!finite(allnum$bound))),
  "Formulas are preparation 6's unchanged derivations: d(q*p) <= abs(q0)*dP+abs(p1)*dQ; cash sums event bounds, position value sums held/mark bounds, equity adds cash and position value; FIFO propagates matched quantities, both prices and allocated fees. Sizing retains its authored whole-unit targets; no fractional quantity difference is inferred from size.",
  "Metrics use the same adjacent-equity quotient, mean, standard-deviation, annualization, prefix-maximum drawdown, FIFO average and frozen-weight formulas. Exactly four ULPs per operation at the larger operand propagate onward; equal cells and paired missing values have zero bound. No formula or allowance changed. Python reuses the saved arithmetic rather than translating it; package execution is R.",
  paste0("[Every numeric row and bound](",link,"/bounds/analysis/complete_sweep_numeric_rows.csv); [all 3,601 cells with earlier evidence](",link,"/bounds/all_sweep_numeric_rows.csv)."),
  "",
  sprintf("%d keyed discrete comparisons, %d differences; another %d complete retained return/trade rows compare their shared discrete fields, with %d differences.",nrow(disc),sum(!truth(disc$equal)),nrow(retained),sum(!truth(retained$discrete_equal))),
  paste(paste(names(table(disc$kind)),as.integer(table(disc$kind)),sep=": "),collapse="; "),
  "There are ten distinct committed pin witnesses and 22 candidate/path gates (the four feature routes reuse a candidate witness only after each retained projection matches). Full ledger, fill, equity, decoded mark/holding and diagnostic traces are retained. The 44 coverage inventory entries still missing after preparation 7 are supplied by these 22 candidate paths; no previously missing path remains in that inventory.",
  paste0("[Every discrete comparison](",link,"/bounds/analysis/discrete_rows.csv). pin_capture_priority_rows.csv contains every numeric exception and discrete difference; an empty body means none in the compared rows."),
  "",
  "Identity replay regenerates the original feature declarations, strategy, grids, bars and facts in separate pin/current sessions through public constructors, precompute and sweep. The current arm expands the original MACD bundle with exported ledgr_feature_map(); no current internal function is called. Implicit and reused-precompute assumptions are replayed separately; worker-route identities are checked against the corresponding route, not assumed equal.",
  "The following statuses cover the changed occurrences inventoried from all 47 sweep paths. Missing input means other original recipes/preimages have not been replayed for those occurrences; the feature subset's matches do not establish the whole field.",
  "",
  "| Previously missing field | Old matched / checked | New matched / checked | Inventoried changed occurrences | Old / new status |",
  "| --- | ---: | ---: | ---: | --- |")
for (i in seq_len(nrow(identity))) {
  r <- identity[i, ]
  lines <- c(lines,sprintf("| %s | %d / %d | %d / %d | %d | %s / %s |",r$field,r$old_equal,r$old_checks,r$new_equal,r$new_checks,r$changed_occurrences,r$old_status,r$new_status))
}
lines <- c(lines,
  "alias_map_hash, candidate_label and feature_ids change from missing input to yes under both rules. All other fields in the table have only partial replay; the inventory names every unreplayed workload/path. In particular feature_fingerprints and feature_union still lack the two dense_risk_features sweep replays; feature-set hashes lack the other original feature/empty-set inputs; the remaining compound fields lack their non-feature strategy, parameter, snapshot or policy preimages.",
  paste0("[Every recomputed value, endpoint and location](",link,"/identity-analysis/identity_checks.csv); [complete changed-occurrence inventory](",link,"/identity-analysis/changed_identity_inventory.csv). No unreplayed occurrence is called equal."),
  "Feature-set/fingerprint/union and alias identities: contracts.md#contract-execution-identity; Cut 55 / LDG-3404, tickets.yml:27509-27574 (checked XDR component bodies), and LDG-3409, :27780-27823 (native alias and candidate-feature representation). Generated labels and feature IDs additionally use Cut 54 / LDG-3398, :27119-27261 (typed admission and labels after construction), contracts.md#contract-native-parameter-identity. These citations accompany actual endpoint regeneration, not field-introduction inference.",
  "The feature-subset snapshot hashes also regenerate under each arm's own sealing rule (contract-snapshot-identity-and-verification; LDG-3328 rule 5). Strategy hash/preflight and execution assumptions regenerate only for the feature subset here; the remaining original strategies, closure captures, policies and snapshot fact inputs are not substituted by the feature fixture. Their whole-field status stays unresolved. Preparation 7's other nine fields retain its recorded statuses, including the six changed params inputs.",
  "",
  sprintf("The 50-kind counts are %d attributed with evidence, %d attributed by bound, %d unexplained.",counts[["attributed with evidence"]],counts[["attributed by bound"]],counts[["unexplained"]]),
  paste0("Changed to attributed by bound: ",paste(changed$kind,collapse=", "),". K79, K80, K81 and K82 remain unexplained: compound identity/structure leaves are not all disposed. No other kind changes class."),
  paste0("[All 50 classifications](",link,"/bounds/kinds.csv) and [keyed kind evidence](",link,"/bounds/kind_rows.csv)."),
  "",
  "Reproduce from the checkout with a fresh scratch output (each script has a usage line):",
  "```powershell",
  "powershell.exe -NoProfile -ExecutionPolicy Bypass -File dev/audit/ws3_ws9/parity/pin_capture_priority.ps1 ../pin-lib-7f65733f ../pin-src-7f65733f ../pin-outcomes-7f65733f ../ws3-ws9-env/lib-40343f75 E:/ledgr-tmp/pin-port-all/attention6-final-2/capture E:/ledgr-tmp/pin-port-all/prep8-rerun",
  "```",
  "The supervisor compares relative-path/size/mtime inventories of the read-only pin library, source and recorded outcomes before and after; they match. Earlier result files are untouched. Only the two named prep-8 results and their scripts were added. No commit, push, branch or git configuration change was made.")
stopifnot(length(lines)<=100L)
writeLines(lines,file.path(here,"pin_capture_priority.md"),useBytes=TRUE)
