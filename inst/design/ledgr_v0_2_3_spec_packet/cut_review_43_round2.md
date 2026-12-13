**Verdict: PASS_AFTER_PATCHES**

Focused Type 1, provisional until the maintainer reads this report with the brief. Reviewed the current files; HEAD names `claude/ws17-diagnostic-records` and its ref is `429e23465bf53acd77c51b51e57140b3abe87130`. Apply the exact corrections below. No design decision needs reopening.

**R1 - Medium: the close-review instructions still test the earlier conditions.** `tickets.yml:9065,9072`, decisions (3), (5), (8), (12) and (15). WS71 asks for stored-run witnesses but does not ask whether the producer argument proves every admitted case; neither review explicitly checks the exception validation owner. WS72 still says only "used only on whole boundaries" and "unchanged expectations". Those instructions could accept an unproved omission path or an economically inexact whole-boundary anchor, or reject an authorized format-fixture update. Authority: `contract-persistence-fold-evidence`, `contract-result-read-surfaces`, `contract-persistence-current-format`; synthesis 2.1, 2.2, 2.5 and 2.6.

Exact replacements within the existing `review.reason` scalars (retain their other sentences):

WS71, replace its opening sentence with:

```yaml
Check that the frozen records are what the cut says: extracted through the pinned base build's public readers before product edits and retained as external files, for every proof family of decision (10), with doubles kept as bits, and that the comparison reads those files and can fail (alter one value, one zero sign, one order and one sequence in scratch).
```

WS71, replace "Check the boundary map of measured input (f) on the stored-run witnesses and name a position-changing path it misses, if there is one." with:

```yaml
Check the boundary map against the producer and its hand-offs, not only the stored-run witnesses: for every admitted case on each path it must establish the exact net owner, complete boundary keys, canonical last-event selection and decision cutoff under decision (3). Check the reachable witnesses or reachability arguments required by LDG-3340, including the carried opening's first P1 disposition or P4 fill. Family equality witnesses this argument and is not its proof; a missing proof or unequal witness returns to the maintainer before omission ships.
```

WS71, replace "that the validation still runs in production before the fold commits and now as an explicit call" with:

```yaml
that explicit production validation runs after terminal writes and before commit on normal, no-pulse and stopped folds, and after rollback on the exception path with original-error precedence preserved; and that only known-empty registration and atomic attempt initialization bypass validation
```

WS72, after its sentence on exact anchor owners, keys and rounding, insert:

```yaml
Independently check the per-path producer and hand-off proof of decision (3), with family equality as its witness rather than its substitute. Check opening anchors and their ledger postings publish in the same initialization/replacement transaction; a preparation failure or fold exception retains those openings, a fold rollback retains no P1/P4 anchors, and replacement leaves no earlier header or anchor. Check no-pulse and stopped-fold validation and explicit exception validation after rollback, preserving original-error precedence and the narrow empty-initialization exception of decision (5).
```

WS72, replace its explanation-anchor sentence with:

```yaml
Check that the explanation uses an anchor only when the economic cutoff takes every coalesced boundary whole and that anchor is proved exact for the accounting-derived economic prefix. Check projection fallback inside boundaries and on unproved producer prefixes, including the frozen carried-opening mismatch and its dependency-net demonstration; preserve standalone availability and its validation boundaries.
```

WS72, replace "that the test changes are the listed ones with unchanged expectations" with:

```yaml
that the test changes follow decision (12)'s property mapping, preserve input scenarios, logical expectations, refusal classes and required messages, demonstrate the mapped detectors, and change format literals, fingerprint probes and catalogue fixtures only under its explicit exceptions, with the reviewed DDL value diff and extraction command and authority in PROVENANCE.md
```

In decision (15), replace "when a path of decision (3) does not reach equality" with:

```yaml
when a path of decision (3) lacks its producer proof or has an unequal witness
```

Also remove the remaining F6 ambiguity in `out_of_scope:8412-8413`: replace "keeping the prepared provider between reads, a durable proof cache or any other cache" with:

```yaml
keeping the prepared provider between reads, a durable proof cache or any other new cache; the existing diagnostic validation proof and its persisted-state/transaction invalidation rules are preserved
```

**R2 - Medium: the dependency text still blocks the explicitly permitted start.** `sequencing:8372-8385`, LDG-3340 final acceptance and LDG-3341 dependency. "LDG-3340 ... with its base A/A and entry measurements ... then LDG-3341" and "Ticket dependencies bind" require full predecessor closure. LDG-3340 instead explicitly permits LDG-3341 to proceed on acceptance items 1 to 5 while the last item waits for the host. LDG-3210 correctly reruns both arms in one record; it does not have the old split-window defect.

Replace the entire Cut 43 `sequencing` value with:

```yaml
    sequencing: >-
      Cut 41 and Cut 42 are closed; the base is release/v0.2.3 dfda8552
      (product 2fc398a0). Two serial workstreams. Workstream 71: complete
      LDG-3340 acceptance items 1 to 5 and register its protocol before
      product edits; then LDG-3341 may proceed while LDG-3340's final
      acceptance item waits for the maintainer to release the host.
      Complete that remaining item before workstream 71's Type 1 close
      review. For LDG-3341, the LDG-3340 dependency is this start condition,
      not full predecessor closure; all other ticket dependencies bind
      without exception. Workstream 72 starts only after workstream 71's
      review is accepted: LDG-3342 (codec rule 2: writer, validation,
      decoder, store version), LDG-3343 (the explanation's anchor read),
      LDG-3210 (one complete paired base/final-candidate gate record using
      the pinned base again; entry measurements supply no denominator),
      LDG-3344 (contract text, records and final verification), then its
      Type 1 close review. Work needing no timing may proceed while the
      machine is in use, subject to those prerequisites. Every timing
      window waits for the maintainer's word under decision (13).
```

Prepend to LDG-3341's `scope` value:

```yaml
      Start only after LDG-3340 acceptance items 1 to 5 and protocol
      registration are complete; its final measurement item may remain
      open under the sequencing exception above.
```

**R3 - Low: the review record overstates literal application and omits additions.** `cut_review:8419`. "Six findings, each applied with the review's text" is not true in every named location. Its final sentence records only three of the additions listed in this round's brief. "No fourth position-changing event type exists" also strengthens round 1's "was found". Keep the report's limits rather than turning inspection into a universal result.

Exact replacements within that scalar:

- Replace "Six findings, each applied with the review's text" with "Six findings addressed in the draft; the decision remedies retain the review's conditions, while some ticket repetitions are paraphrased or extended".
- Replace "no stored ordinal is needed" with "no stored ordinal was needed on the inspected paths, with a counterexample returned to the maintainer".
- Replace "no fourth position-changing event type exists" with "no fourth position-changing event type was found".
- Replace its final sentence, beginning "Added by Claude beyond the review's patches:", with:

```yaml
Added by Claude beyond the review's patches: decision (10)'s base-public-reader extraction and frozen-file comparison wording; the ten test files in LDG-3340; the third lifecycle gap and opening call sites in measured input (f); decision (4)'s opening-publication sentence; LDG-3340's reachable-witness or reachability-argument clauses; LDG-3341's no-pulse, stopped-prefix and post-rollback validation acceptance; LDG-3343's carried-case dependency-net scratch demonstration; and LDG-3342's requirement that restart leaves no earlier header. These additions implement the report's conditions and do not change its decisions.
```

**Remedy audit and checks found clean.**

- **F1:** decision (5) and LDG-3341 carry the normal/no-pulse/stopped, post-rollback and empty-initialization remedy. Opening anchors belong to codec 2 in LDG-3342, not LDG-3341. Its scope says "initialization/replacement boundary" and "Terminal transfer writes only the accepted P1/P4 anchors"; its acceptance contains the lifecycle demonstrations, changing the review's "Restart clears and republishes both kinds once." to "Restart clears and republishes both kinds once and leaves no header of the earlier attempt." The measured opening description is a source-specific replacement, as requested. `run-resume.R:14-59`, `backtest-runner.R:493-505` and `fold-loop.R:1114-1126` support the lifecycle gap. Fresh initialization is not currently wrapped like restart; LDG-3342's same-transaction requirement must cover both. No sentence in LDG-3341 requires a new table: direct empty summary/coverage initialization is already required by synthesis 2.4 and can use codec 1/schema 128.
- **F2:** decision (3) retains the remedy verbatim after whitespace normalization. Its two acceptance repetitions are not verbatim. LDG-3340 instead begins "For each path it establishes, from the producer and its hand-offs" and adds "with a reachable witness or a reachability argument"; LDG-3342 says "Family equality witnesses a path's proof and is not the proof" and returns "a path with a missing proof or an unequal witness" under decision (3). These preserve the condition, including the missing-proof stop, rather than authorizing omission by fixture equality. R1 propagates it to review and stopping instructions.
- **F3:** decision (8) carries both eligibility conditions and the carried-opening fallback. LDG-3343 joins the eligibility sentence to "; at equal economic times the canonical event order and the final included net decide". That addition is synthesis 2.5's rule. The scratch addition deliberately requires a changed **dependency net** for the carried case, not an unestablished changed public explanation row. Round 1's saved probe distinguishes the configured and replay nets. `availability-results.R:314-349,468,552` confirms the shared helper and why the standalone path must remain intact.
- **F4:** decision (12) retains the remedy verbatim. LDG-3342's last acceptance is a paraphrase: "input scenarios and logical expectations are preserved", "its detector is shown to fail", and catalogue fixtures "whose value diff is reviewed against the accepted DDL with PROVENANCE.md updated". It omits the repeated words "extraction command and authority", but explicitly binds decision (12), which retains them, refusal classes and required messages. The two catalogue fixtures and version/codec pins exist. R1 makes the review instruction respect that authorized exception.
- **F5:** LDG-3340's final acceptance and LDG-3210's added capacity/six-cell record sentences match the remedies. LDG-3210 joins "Run one complete" into its preceding sentence as "run one complete"; the remaining paired-record wording matches. The shared harness's `timing_plan()` really places adjacent arms in alternating order. R2 resolves the remaining start-condition conflict without changing the paired gates.
- **F6:** LDG-3343's scope and last acceptance retain the prescribed proof exception and prohibit only the new provider/timeline/cursor state. R1 resolves the broader cache phrase elsewhere.

The other additions are supported: all ten named test files have direct table interactions or stored diagnostic sink tests; the inventory remains a search obligation, not a closed list. The P1 net-only buffer lacks event sequences (`fold-facts.R:199-214`), and the opening publication is outside the fold transaction. The new boundary-map acceptance asks for actual producer proof or reachability reasoning, without claiming that several settlements prove repeated changes of the same instrument. The validation acceptance preserves today's exception error precedence (`output-handler.R:560-569`). Restart's no-earlier-header clause follows synthesis 2.6's atomic clearing obligation. None of these additions changes round 1's decision.

The numeric gates, record-only cells, synthesis scope and return-to-maintainer rules remain unchanged. Beyond R1-R2, I found no implementation-blocking placement contradiction or new result-dependent choice left to the implementer. The existing per-path proof, missing-private-evidence, ordinal-counterexample, resolver and gate-miss return conditions remain binding.

**Limits.** Git refused ownership; I read files and HEAD/ref directly, changed no git configuration, and make no commit-diff or clean-tree claim. Checked the two briefs and round 1 report, accepted synthesis and final review, maintainer decisions, proof-family and rounding sources, relevant contracts/process/style, current cut/tickets/review fields, and source/test boundaries cited above. This round used source inspection, searches, whitespace-normalized remedy comparison and the saved public probe output; it ran no R command or new execution witness. No timing job, suite, package check, full-history run, private E: store access, installation, power-plan change or worktree write occurred. Only this report was written.

## Installation note

Added by Claude, 2026-12-13. The text above is Codex's report on draft
`429e2346`, verbatim. Its line numbers refer to that draft. R1, R2 and R3
are applied to cut 43 as written; the cut's `cut_review` field in
[tickets.yml](tickets.yml) records the round.
