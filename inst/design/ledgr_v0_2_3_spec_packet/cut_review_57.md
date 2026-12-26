# Cut 57 · Independent review of revision 1

Role: record, independent ticket-cut review for v0.3.0
Status: accepted. The maintainer accepted the framing and F1–F4 on 2026-12-22. Original verdict retained.
Authority: Codex drafted the brief under [Briefs](../rfc_cycle.md#briefs). Only [tickets.yml](tickets.yml) sequences work. No implementation authority.
Reviewer: fresh Codex session `cut57_review`, 2026-12-22

**CHANGES_REQUIRED.** Type 1 found two gaps in the base controls and one
installed proof to assign explicitly. Type 2 found a decision point after
the proposed freeze. Keep the four workstreams and the single switch.

Reviewed `release/v0.3.0` at `be7c1d873846ff886f0a34719b5d038ce62e952c`
with working design changes and `dev/spikes/sealed_inputs`. Line numbers
refer to the draft with `tickets.yml` SHA-256
`1874ecdb41cb6497b7566faf390eb4680b3d2bcc75ac832f2f19ffcb38d891fe`.

## F1 · High · Type 1 · A complete-set omission returns tomorrow's evidence

I supplied two complete membership snapshots in universe `univ`, source
`data`, with knowledge equal to effective time. On 2024-01-02 at 16:00 UTC
set `index|v1` contains AAA. One day later set `index` contains BBB.
Resolving CCC at the first instant with `ledgr_facts_resolve()` gave
`FALSE`, `omitted_from_complete_set`, `set:index|v1`. Its only evidence
was **the Jan 3 header**. This reproduced on the family and on a sealed
snapshot with two daily bars per instrument including CCC.

The constructor accepts the supplied ID (`R/availability-facts.R:197–218`).
The provider combines references for display
(`R/availability-provider-prepared.R:195–204`). Inspection splits on
every pipe and looks up the pieces in all history
(`R/availability-inspection.R:112–115,404–415`). A shared prefix is
enough to expose future evidence. No malformed store is involved.

LDG-3417 and LDG-3422 already own [cutoff correctness](../contracts.md#contract-availability-fact-inspection)
and [Section 16](../rfc/rfc_native_representation_v0_2_3_synthesis.md#16-membership-evidence)
(`tickets.yml:27925–27932,28114–28120`). Record this base failure before
acceptance. Require exact supporting keys independent of display text for
omitted and present members, including source links on a copy. Matching
the two base routes alone would preserve the leak.

## F2 · Type 1 · Check family and bundle versions before normalization

On the same family I changed only `schema_version`. Both `0L` and `2L`
passed `ledgr_facts_history()` on the v1 product. Removing the field gave
a base R `simpleError`. Bundle markers `1.9` and `"1"` passed too.
The family integrity check omits its version, the bundle coerces its own,
and civil resolution can rebuild a family before inspection
(`R/availability-facts.R:1000–1029,1122–1132,1513–1548`).

LDG-3418/3419 cover tampering, while LDG-3420's explicit old-store check
covers the database (`tickets.yml:27953–27959,28001–28008,28051–28057`).
Include an actual saved v1 family and bundle in LDG-3417. Require a
classed refusal for old, missing and malformed versions at both levels
before interpreting or rehashing rows, including a stale child in a
current bundle. Keep the [rebuild boundary](../rfc_cycle.md#pre-cran-compatibility-policy).

## F3 · Type 1 · Carry the installed isolation witness forward

The [snapshot gates](../contracts.md#contract-verification-terminal-and-snapshot-gates)
retain [Section 4](../rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#4-detecting-evidence-before-adoption).
Its item 5 (lines 361–367) tests caller, sibling and split-store settings,
one parent verification and zero worker opens or proofs. LDG-3421 covers
caller settings and LDG-3425 measures growth and H1 dispatch
(`tickets.yml:28088–28095,28216–28232`). Equal results and memory limits
can pass even if every worker opens and verifies the file. Assign that
installed witness to LDG-3426 and its base control to LDG-3417. Reuse
[worker-isolation.R](../../../dev/bench/v0_2_3_cut33_snapshot/worker-isolation.R#L22-L76).
It passed here with one and four parent threads, one full hash each and
zero proofs on each of two workers. No extra timing gate is needed.

## F4 · Type 2 · Review the concrete choices before freezing them

WS110 still chooses the two membership inputs, shared field vocabulary,
metadata bounds, exact economic tie order and independent byte oracle
(`tickets.yml:27921–27932,27941–27981`). The sole scheduled review after
LDG-3418 is Type 1 (`tickets.yml:14015–14021`). This review cannot
challenge a manifest that does not yet exist. For example, list expansion
replicates every non-member field and inserts a placeholder for an empty
set (`R/availability-facts.R:2040–2047`). A row note cannot silently become
set evidence there. The projection used integer links and only two builds
(`dev/spikes/sealed_inputs/projection.R:7–13,27–34`), so it cannot settle
the proposed character key layout or its cost.

Put the concrete choices through Type 2 before they bind, preferably in
the focused cut re-review if ready. Keep WS110's Type 1 verification
against the agreed manifest before WS111, as [review modes](../rfc_cycle.md#review-modes-workstreams-and-routes)
require (lines 289–295). Keep WS111 atomic across the root, store gate,
economics and readers. WS112 can then remove dead code and qualify the
provider handoff. Keep the matched installed cost decision in WS113.
The current W1 bar time dominates verification, so the shared projection
cannot justify assuming a cold win or relaxing the gate.

## Evidence and limits

Windows R 4.6.1, DuckDB 2.0.1, UTC, debug off, WS109 candidate library.
`git diff f7ec41ef be7c1d87 -- R src DESCRIPTION NAMESPACE` was empty.
`Rscript --vanilla dev/spikes/sealed_inputs/check.R` reproduced the five
public CSVs. Adding `gut` failed at `projection.csv:5` as intended.
R warned that the requested C.UTF-8 locale was unavailable. I used
disposable synthetic inputs and read the private aggregate records.
I did not replay private adapters or W1, qualify a fresh base build or
run the successor. The remaining unchanged-base and later-day checks are
already [acceptance prerequisites](macro_plan.md#1-planning-rules)
(`tickets.yml:12039–12041,27900–27915`). They remain open.
