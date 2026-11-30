# Cut 29, LDG-3295: what happens to each registered claim whose every detecting block the draft
# disposition table deletes. Re-registrations name the surviving carrier (from the Claude
# reviewer's covered_by records); the rest retire by kind; LCL-0014 is suspended until WS14.
#   Rscript claims_disposition.R --claims=<tests/claims.yml> --table=<disposition_draft.csv> --out=<csv>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
t <- utils::read.csv(arg("table"), stringsAsFactors = FALSE, na.strings = character())
if (anyDuplicated(t$block_id[nzchar(t$block_id) & t$block_id != "NA"])) stop("duplicate block ids in the table", call. = FALSE)
bad_dec <- !t$proposed %in% c("keep", "review", "merge", "delete")
if (any(bad_dec)) stop("undecided or unknown decisions: ", paste(t$file[bad_dec], t$line[bad_dec], t$proposed[bad_dec], collapse = "; "), call. = FALSE)
cl <- yaml::read_yaml(arg("claims"))$claims
# A claim survives through a merge only when the merge ends at a kept or review block; a detecting
# block missing from the table, or a merge that does not end at one, refuses (nonzero exit).
addr <- paste0(t$file, ":", t$line)
kept_addr <- addr[t$proposed %in% c("keep", "review")]
merge_ok <- t$proposed == "merge" & sub(" \\[.*$", "", t$target) %in% kept_addr
st <- vapply(cl, function(c) { j <- match(unlist(c$detecting_blocks), t$block_id)
  if (anyNA(j)) stop(c$id, ": a detecting block is not in the table", call. = FALSE)
  if (any(t$proposed[j] == "merge" & !merge_ok[j])) stop(c$id, ": a merge does not end at a kept or review block", call. = FALSE)
  if (any(t$proposed[j] %in% c("keep", "review"))) "kept" else if (any(merge_ok[j])) "merged" else "lost" }, "")
reregister <- c(
  "LCL-0009" = "test-rng-isolation.R:510", "LCL-0072" = "test-derived-state.R:61",
  "LCL-0043" = "test-terminal-outcomes.R:539", "LCL-0051" = "test-terminal-outcomes.R:539",
  "LCL-0058" = "test-terminal-outcomes.R:539", "LCL-0044" = "test-risk-fold.R:317",
  "LCL-0065" = "test-strategy-authoring-ws16.R:93 [LTB-0530], via the assertions transferred from test-strategy-context-entrances.R:109 [LTB-0085]",
  "LCL-0171" = "test-risk-fold.R:317",
  "LCL-0204" = "test-run-continuity-ii.R:169", "LCL-0401" = "test-corporate-action-cash.R:259")
kind <- c(
  "LCL-0271" = "governance/build", "LCL-0273" = "governance/build", "LCL-0505" = "governance/build",
  "LCL-0512" = "governance/build", "LCL-0075" = "governance/build (peer harness owns it)",
  "LCL-0275" = "governance/build (scale recorder owns it)", "LCL-0398" = "governance/build",
  "LCL-0405" = "governance/build", "LCL-0406" = "governance/build", "LCL-0473" = "governance/build",
  "LCL-0235" = "governance/build", "LCL-0253" = "governance/build", "LCL-0060" = "governance/build",
  "LCL-0265" = "governance/build (package build owns it)",
  "LCL-0079" = "documentation text", "LCL-0080" = "documentation text", "LCL-0099" = "documentation text",
  "LCL-0101" = "documentation text", "LCL-0103" = "documentation text", "LCL-0116" = "documentation text",
  "LCL-0118" = "documentation text", "LCL-0127" = "documentation text", "LCL-0129" = "documentation text",
  "LCL-0161" = "documentation text", "LCL-0187" = "documentation text", "LCL-0427" = "documentation text",
  "LCL-0500" = "documentation text", "LCL-0534" = "documentation text", "LCL-0032" = "documentation text",
  "LCL-0059" = "documentation text", "LCL-0024" = "vignette example adapter",
  "LCL-0045" = "vignette example adapter", "LCL-0046" = "vignette example adapter",
  "LCL-0020" = "performance or call-count shape", "LCL-0037" = "performance or call-count shape",
  "LCL-0038" = "performance or call-count shape", "LCL-0147" = "performance or call-count shape",
  "LCL-0152" = "performance or call-count shape", "LCL-0155" = "performance or call-count shape",
  "LCL-0157" = "performance or call-count shape", "LCL-0188" = "performance or call-count shape",
  "LCL-0189" = "performance or call-count shape", "LCL-0246" = "performance or call-count shape",
  "LCL-0287" = "performance or call-count shape", "LCL-0323" = "performance or call-count shape",
  "LCL-0343" = "performance or call-count shape", "LCL-0383" = "performance or call-count shape",
  "LCL-0517" = "performance or call-count shape", "LCL-0536" = "performance or call-count shape",
  "LCL-0402" = "tombstone", "LCL-0408" = "tombstone", "LCL-0487" = "tombstone", "LCL-0544" = "tombstone",
  "LCL-0197" = "tombstone", "LCL-0237" = "tombstone", "LCL-0066" = "tombstone",
  "LCL-0139" = "dead code (route the accessors for deletion)", "LCL-0141" = "dead code (route the accessors for deletion)",
  "LCL-0183" = "dead code (route the accessors for deletion)",
  "LCL-0135" = "helper or sink shape", "LCL-0508" = "helper or sink shape", "LCL-0144" = "helper or sink shape",
  "LCL-0249" = "carried by the rule-4 corpus literal", "LCL-0281" = "mis-scoped resume (resume retired)")
ids <- vapply(cl, `[[`, "", "id"); scope <- vapply(cl, function(c) as.character(c$scope)[[1L]], "")
lost <- ids[st == "lost"]
out <- data.frame(id = lost, scope = scope[match(lost, ids)], disposition = vapply(lost, function(i)
  if (i %in% names(reregister)) paste("re-register:", reregister[[i]])
  else if (identical(i, "LCL-0014")) "suspend until WS14 (inert selector; no live detector)"
  else if (i %in% names(kind)) paste("retire:", kind[[i]]) else "UNCLASSIFIED", ""), row.names = NULL)
utils::write.csv(out, arg("out"), row.names = FALSE)
print(table(sub(":.*$", "", sub(" \\(.*$", "", out$disposition))))
print(table(out$disposition[grepl("^retire", out$disposition)]))
if (any(out$disposition == "UNCLASSIFIED")) stop("unclassified: ", paste(out$id[out$disposition == "UNCLASSIFIED"], collapse = ", "))
