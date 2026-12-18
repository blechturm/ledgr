# Workstream 73 close review: exact prices

Date: 2026-12-18

Mode: Type 1, one-workstream close review against the accepted Cut 44 claim.
Reviewer: Codex (GPT-6), independent clean-context session.
Reviewed commit: af9bb9a9; base: 717a258e.
The operative review brief was drafted by Claude, the implementing agent;
the brief says the maintainer had not read it.

Verdict: CHANGES_REQUIRED

The inspected product edits implement the accepted exact-price rule. I found
no product defect or reason to reopen the design. The close is blocked by
an attribution gap and a lost identity-type detector. The passing suite and
the independently reproduced fixture values do not discharge those points.

## Findings

### F1 - Later quantity differences are counted, but not attributed

Severity: high. Blocks: yes. Product defect: no; evidence/checker defect.

Evidence: dev/bench/v0_2_3_cut44_precision/fixture_report.R:36 excludes
different-quantity rows from the price/fee relation. Its only explanation
of those rows is at :67-70: the first differing cash timestamp precedes the
first differing quantity timestamp. It never checks the quantity against
the decision equity, target, risk cap or position, nor the corresponding
fee and cash arithmetic. The narrative at
dev/bench/v0_2_3_cut44_precision/README.md:233 presents that temporal trace
as the attribution of 70 differing quantities out of 90 comparisons.
tests/testthat/fixtures/fold-accounting/PROVENANCE.md:131 repeats the claim
that a change without that attribution fails.

I copied the four recorded fixture arms into scratch and added 1000 to the
last combined-arm costed ledger quantity (2021-02-02; originally
0.35598478114548016), leaving its fee, cash delta, fills and equity alone.
The unedited fixture_report.R returned status 0 and FIXTURE REPORT OK.
Even its changed-cell counts and 70 differing-quantity tally stayed the
same. This is an unrelated, economically inconsistent quantity, with no
sizing explanation. Earlier cash divergence cannot explain its magnitude.
The absence of the advertised expect_unchanged check in that script
(:13) also means a printed difference count is not an attribution gate.

Required correction: complete decision (13)'s trace on the frozen inputs
and reviewed arms. For every differing quantity/admission, retain the
decision equity and mark, requested and post-risk target, prior position,
resolved delta, fee inputs and affordability result needed to check the
existing arithmetic. Check their links, including the cap expression at
R/risk-model.R:451 and publication arithmetic at R/ledger-writer.R:7.
Check changed fees on these rows using their changed quantity/open and the
unchanged cost steps. Reject an unexplained difference rather than treating
cash-first chronology as sufficient. Preserve equality on unaffected
fields. Demonstrate rejection of the planted quantity fault, then update
the README, fixture provenance and ticket evidence with the actual result.
This needs executable evidence and another review; prose replacement alone
cannot resolve it. It does not call for a second execution engine.

Authority: inst/design/contracts.md#contract-execution-cost-model;
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8847, decision (13);
the workstream's review.reason at :9626.

### F2 - The direct identity hash test lost its current-number type fault

Severity: medium. Blocks: yes. Product defect: no; test coverage regression.

Evidence: tests/testthat/test-execution-and-feature-identity.R:52 still
uses list(NULL, 6, 5L, "6") after changing the valid rule to 7L. Before
the bump, double 6 and string "6" tested rejection of the current number
with the wrong type. They now also have the wrong value. Thus an improper
coercion can pass these assertions by rejecting the old number alone.
The stored-session type loop at
tests/testthat/test-persistence-current-format.R:137 similarly retains
"6", rather than testing a string holding the current number.

I planted an in-memory fault in config_hash_payload's entry comparison:
compare as.integer(config[["identity_rule_version"]]) with the rule
constant. The entire identity topic file still passed all 148 expectations,
while config_hash accepted double 7. The shipped code correctly refuses
this input through identical() at R/config-hash.R:6. No product file was
changed by this experiment.

Exact corrections, retaining all currently planted values:

At tests/testthat/test-execution-and-feature-identity.R:52, use:

```r
  for (bad in list(NULL, 6, 5L, "6", 7, "7")) {
```

At tests/testthat/test-persistence-current-format.R:137, use:

```r
  for (rule in list(NULL, "6", 4L, "7")) {
```

Keep the existing refusal classes and message assertions. Run the affected
topics and confirm that the coercion fault now fails. Update the recorded
expectation counts. Moving an older-integer fault from 5 to 6 is legitimate
and already done in the stored-run/session/sweep tests; it does not replace
the separate current-value/wrong-type property.

Authority: inst/design/contracts.md#contract-execution-identity;
tests/README.md:49; Cut 44 decision (13)'s corruption-property preservation.

### F3 - The ticket overcounts import-changed fixture files

Severity: low. Blocks: no. Product defect: no; evidence transcription error.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18117 says eleven
of twelve fixture files already change under the import arm. The table at
dev/bench/v0_2_3_cut44_precision/README.md:203 and the recorded import
summaries show eight. Four have zero import differences: cost-resolution,
tight-cash ledger, sizing fills and sizing ledger. The LDG-3346 evidence
and the actual installed values use the correct eight-file disposition.

Exact correction: replace "twelve fixture files, eleven of which the import
arm" with "twelve fixture files, eight of which the import arm" at that
ticket evidence entry.

## Checks found clean, and their limits

1. **Product scope and rounding.** Read all changed product lines in the
   six named R files and followed import through seal, resolver through
   planner and publication, and accounting/replay consumers. The executable
   changes remove OHLC rounding, test facts-lane positivity on admitted
   doubles, remove final fill rounding and its three arguments, and bump
   the identity constant. No other admission rule, reason precedence,
   duplicate/order policy, cost-step order, fee basis, risk, affordability
   tolerance or lot policy is changed. The raw bounds check intentionally
   exposes violations formerly hidden on the fact-free lane. References:
   R/snapshot_adapters.R:104, :123; R/availability-ingest.R:136, :142, :174;
   R/cost-model.R:368, :410; R/fold-plan.R:135; R/ledger-writer.R:7.
   Searches and inspection found no remaining price/cash round or decimal
   quantization on these paths, including SQL and src/. The remaining
   rounds are import volume, simulated volume, timestamps and display, plus
   the expressly retained instrument-field encoder at R/snapshots-hash.R:82.
   No price_round_digits occurrence remains in R/, tests/, tools/, timing,
   vignettes/, man/ or src/. Both runner callers already omitted it
   (R/backtest-runner.R:534; R/sweep.R:1688). One shared resolver remains.

2. **Frozen source and fixture independence.** Compared all 142 R source
   files in each installed arm's staging tree with the base and the stated
   substitutions. Only the two importer files differ in import, only the
   final resolver round differs in fill, and both combines precisely those
   economic edits. The arms intentionally retain the old identity marker
   and unused argument; they isolate economics, not the candidate's API
   cleanup and version gate. Candidate staged R/ and src/ equal this
   checkout. All 143 recorded file digests and sizes matched. Fresh
   fixture_arm.R runs reproduced all twelve base fixtures byte for byte,
   then reproduced the twelve combined-arm replacements from the base
   tree. A fresh installed-candidate run reproduced the installed fixtures,
   and all twelve match the committed both tables and the scratch both
   tables. The candidate is a check, not their expectation source.
   References: dev/bench/v0_2_3_cut44_precision/build_arm.R:39;
   fixture_arm.R:117, :161; records/digests.csv:1. All four provenance
   additions name authority, base commit, scenario, command, arm and digest
   inventory, with unchanged cells retained. The claimed pre-edit ordering
   is recorded in the ticket/provenance; I could not independently inspect
   commit chronology because Git refused repository ownership. Source and
   value independence were verified by reproduction, not timestamps.

3. **Cases, lanes and platforms.** Recomputed the comparisons from the
   frozen records: baseline twice is equal; Windows and Ubuntu agree on
   25,971 baseline, 26,126 import, 26,005 fill and 26,228 combined cells.
   Each candidate platform record equals its combined arm, all 26,228
   cells. Read the tiny-price, long-decimal, hidden-bounds, nonpositive,
   zero-volume, refusal/quarantine and separate CSV-parser records and
   their producers (run_cases.R:176-237). Exact import stores input OHLC
   bits; direct seal stores input bits in every arm; the import lanes keep
   round-eight volume. A 4e-9 sealed open fills after fill-round removal;
   1.4e-8 stays 1.4e-8. Facts-lane bounds already used raw values, so that
   hidden violation's refusal is unchanged there. No policy waiver was
   needed. Existing platform fixture digests also support byte equality.

4. **Four-arm attribution.** On each equal-stored-open case pair,
   baseline/fill and import/both, all 408 common ledger events have equal
   sides and quantities, zero differing fees and zero old-price/round-new
   violations. Fixed targets isolate the spread/fee witness. Import effects
   match the frozen raw doubles. The rewritten buy/sell fee arithmetic is
   correct and preserves operation order (test-fold-accounting.R:228).
   The twelve fixture changed-cell counts reproduce exactly. The costed
   fixture's later quantities and downstream fee/cash effects remain
   insufficiently attributed for decision (13): F1. No assertion here
   treats that temporal trace as a proof of every changed cell.

5. **Rewritten tests and inventory.** Changes remain in existing topic
   files and the inventoried fixture folders. The snapshot test now needs
   an OHLC-wide nudge because changing close alone would make its previously
   rounded fixture violate raw bounds; this preserves a valid hash-
   sensitivity witness and is legitimate. Zero/negative refusal cases,
   quarantine, direct append, volume, fee arithmetic, next-open identity,
   affordability, corruption classes and required messages remain. There
   is no new skip or tolerance. The exception is the type detector in F2.
   The older-rule 5-to-6 substitution is appropriate for the new current
   rule. Suite counts alone did not reveal the lost detector.

6. **Identity and current-only readers.** Rule 7 is 7L. Config/hash and
   session gates use exact identity, without coercion (R/config-hash.R:6;
   R/config-validate.R:419; R/run-registration.R:105;
   R/walk-forward-inspection.R:467). Sweep save checks the exact attribute
   before serialization (R/sweep-persistence-schema.R:250). Reopen's
   as.integer reads the INTEGER column after catalogue validation; it is
   not an old-rule compatibility path (R/db-schema-current.R:129;
   R/sweep-persistence.R:388). Focused tests confirm rule-6 configs,
   sessions and saved sweeps refuse with the named classes. The real
   rule-6 store was refused with ledgr_store_rebuild_required under
   ledgr_invalid_store. The fingerprint includes the rule constant
   (R/store-gate.R:3). Snapshot hash rule 5, schema 129 and saved-sweep
   schema 7 remain unchanged. No migration or second execution mode appears.

7. **Key dispositions and installed wording.** Fresh identity_probe.R
   reproduced all 37 candidate values. The recorded base/candidate
   comparison and the code agree: config_hash and session_id change;
   walk-forward candidate_key and ordinary-sweep reproduction key stay
   equal with their other inputs fixed; the walk-forward reproduction key
   changes through source_sweep.sweep_id. The experiment hash keeps the
   config rule in its payload (R/walk-forward-identity.R:176); candidate
   payloads omit it (:59); reproduction carries the source ID
   (R/sweep.R:620). The ticket candidly says the experiment hash itself
   was not separately read. The new contract sentences in
   contract-snapshot-bar-validation, contract-execution-cost-model and
   contract-execution-identity, the identity help, and NEWS.md:3 are true
   of the inspected code. They do not promise unchanged dependent economics.

8. **Other consumers and verification claims.** Searched suite/helpers,
   tools/, the timing harness, vignettes and help for the removed seam,
   rule-6 pins and price-round assumptions. No additional affected consumer
   was found. Timing protocols explicitly pre-round their generated inputs;
   vignette rounds display values. They are not hidden execution rounding.
   Existing debug-comparison workloads already include costed, tight-cash
   and sizing-notice scenarios (tools/debug-comparison.R:45, :58, :74).
   Read the recorded whole-suite counts: both debug settings have 77 files,
   631 blocks, 8,318 expectations, no failures/errors/skips. Read build/check
   logs and blocking-lint metadata: check Status: OK, 229 linted files and
   no findings. The debug-comparison success and Ubuntu locale disposition
   are recorded claims, not jobs rerun by this review. F3 corrects the one
   fixture-count discrepancy found in the ticket.

9. **Inputs for workstream 74.** The four arms are appropriate independent
   price-attribution inputs, and the final exact-price outputs provide a
   suitable economic baseline. They are not yet a complete same-snapshot
   sizing-control record: run_cases.R:126-130 saves fills, ledger, equity
   and selected execution diagnostics, not config_hash, targets and all
   diagnostics. Before changing sizing, retain those additional current-
   rule outputs from this installed workstream-73 build, with the same
   source inputs and sealed content hash, for the comparisons LDG-3349 and
   LDG-3350 require. Earlier-format stores must still refuse; construct
   separate current-format stores. This is completion of the planned
   control, not a design change. No fractional-sizing correctness or private
   market coverage is established here.
   dev/bench/v0_2_3_cut44_precision/README.md:425 and
   inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18365
   explicitly leave the full-production private Sharadar count unrun and
   owed before the freeze; I did not treat it as completed evidence.

## Seven-shape review

Applied inst/design/manual/optimization_coding_style.qmd:94 to the touched
ingest and resolver lines:

| Shape | Result on the changed paths |
| --- | --- |
| Per-element frames | None added; admitted OHLC columns manifest once at the ingest boundary. |
| Full-table subset per ID | None added; column masks remain vectorized. |
| Per-element parse/format | None added; no clock/text work introduced. |
| Per-row JSON | None added. |
| Discarded/repeated work | Price rounds and their argument plumbing removed; cost steps still compile once. |
| Quadratic validators | None added; whole-column positivity/bounds checks retained. |
| Scalar environment-buffer writes | None added; publication buffers untouched. |

The resolver loop is over configured cost steps and transforms the full
batch; it does not iterate over fills. The positivity lapply is over four
OHLC columns, not observations. No new growing-collection loop or
execution branch needs an exception.

## Executed and not executed

Executed with the named installed libraries only:

- check_selftest.R: unchanged control plus price-bit, quantity, event-key,
  stored-bar-bit, fee-bit and round-relation faults detected.
- fixture_arm.R against base/baseline, base/both and current/candidate;
  independent digest, source, platform and value comparisons described above.
- fixture_report.R on the scratch quantity fault: incorrectly passed, F1.
- identity_probe.R on the candidate: all 37 recorded values reproduced.
- store_refusal_probe.R on the existing synthetic rule-6 store: refused.
- Four debug-on topic files: snapshot-bar-validation 354 expectations;
  fold-accounting 313; execution-and-feature-identity 148;
  persistence-current-format 189. All passed, no skips.
- The identity topic again under the in-memory coercion fault: 148 passed;
  direct double-7 hashing was accepted, F2. The process then exited.

R startup reported unsupported inherited C.UTF-8 locale settings; none of
the four focused files failed. No source, test, fixture, ticket or script
was edited. Scratch outputs used new review-owned directories under the
brief's permitted shared cut folder. The only repository file written is
this report. Git history reads were refused; no configuration was changed.

Did not run the whole suite, package build/check, debug-comparison job,
timing, private census, private replay, or any workstream-74 implementation.
Did not open vendor data, private research or private data locations. No
commit, push or branch change was made.
