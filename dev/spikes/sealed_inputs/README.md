# Sealed input evidence for Cut 57

Role: record, non-binding research for the maintainer
Status: working evidence for Cut 57 revision 1, 2026-12-22
Authority: Only the accepted contracts and decisions bind implementation.

**Question.** Does the evidence support separating shared lineage from
individual facts without changing the coverage of snapshot verification?
[Prerequisite](probe_findings.md) met. The catalogue still has 16 fields
and real inputs repeat evidence. Stop and return to the maintainer under
D7 if required evidence cannot be assigned without loss or costs force a
change in scope. This is a design input, not a successor implementation.

**Proceed to cut review.** Preserve source links and observation clocks.
Do not add a per-observation dictionary just for compression. No evidence
supports rewriting the bar hash or promising smaller snapshots.

## Maintained inputs

[Runner](adapters.R) used synthetic tests from the companion research
checkout at d51ebe6332a66457d9a28cce145644a529313b6a, its installed
Sharadar package and sourced FMP helpers. [Output](evidence/adapters.csv)
records only counts and field names. Paths below are under `packages/`
at that revision. No live vendor calls or changes to the companions.

| Path | Observed shape and required handoff |
| --- | --- |
| `ledgr.sharadar/R/ledgr-adapter.R:47-52,169-185,262-302,413-422` | Sealed sets, members, lifetime and generated NYSE sessions share build ID and adapter policy. Link to typed metadata. Keep split adjustment and the generated schedule declaration distinct. |
| `ledgr.sharadar/R/ledgr-adapter-dividends.R:350-358,467` | Eight projected actions shared the same two payload fields. Preserve row knowledge reason, tier, build, vintage, validation and cash fields separately. |
| `ledgr.sharadar/R/membership-facts.R:98-127` | Two boundaries, two payloads. Both UTC strings equalled their effective instants. Keep translation and upstream policy, lag days, lineage hash and representation limit together. Check the boundary against the typed set clock before dropping that duplicate. Never take the first boundary for all sets. |
| `ledgr.sharadar/R/lifetime-facts.R:140-147` | Translation and lifecycle policy, source lineage hash and knowledge policy. Retain the terminal assertion and clocks at row scope. |
| `ledgr.fmp/R/ledgr-smoke.R:18-41,112-152` | Instrument writer emits `meta_json`. Flat smoke ran at constant equity. Map provider, exchange, ID policy and the character source priority (`core-tables.R:83-84`) to typed instrument evidence. The returned smoke metadata is separate. |
| `ledgr.universe/R` | Source scan only. No direct `ledgr::` call or metadata/provenance writer found. Check the upstream selection handoff with the consumer. |

Also cover [CSV](../../../R/csv-utils.R#L9-L34), data frames, Yahoo,
low-level creation and [qlcal overrides](../../../R/availability-facts.R#L898-L989).
The [store validator](../../../R/availability-persistence.R#L611-L635)
uses source for conflict detection. Moving it to an opaque note breaks that
rule. Removed inputs must fail loudly even when new columns are also present.

One extra handoff sits outside the packages. At the same private revision,
`experiments/dividend-build-v004/build_worker.R:315-343` queries family
metadata and extracts knowledge labels from action JSON. Replace that audit
on the new build before the one-time refresh. A different old reader,
`experiments/estimator-run-v004/worker.R:88-93`, refers to ledger cashflow
metadata already retired by Cut 55. Neither is a reason to keep a decoder.

## Same-time effects

[Two pairs of installed runs](order.R) differ within each pair only in a
provider note on one of two cash dividends. Both holdings are one share.
Changing version 1 to 2
changed the [derived ID](../../../R/availability-facts.R#L1814-L1837),
so the [load order](../../../R/corporate-action-settlement.R#L1-L9)
and the [per-credit scan](../../../R/corporate-action-settlement.R#L486-L516)
reversed. Starting at 1, adding .01 then .12 gave 1.1299999999999999,
the reverse 1.1300000000000001. A second pair used `if (ctx$cash > 1.13)
ctx$flat() else ctx$hold()`. One kept positions worth 20 and the other sold
both holdings on the next bar. [All four cash series](evidence/order.csv)
reconstructed exactly. This is a deliberately sensitive synthetic strategy
on the current product. No successor key or real portfolio was tested.

[W1 census](evidence/ties.csv) grouped complete, validated cash amounts
with three present clocks by entitlement, effective and knowledge instants.
Of 56,658 rows, 55,932 belonged to 6,070 groups with multiple parents.
The largest clock group had 109 rows. The census does not test holdings,
posting eligibility, actual simultaneous credits or numerical differences.

Propose a separate decision on a bytewise economic order within equal
entitlement times, independent of evidence, before changing fact IDs.
Keep one scan in ledger order. Re-keying alone cannot promise bit parity.
The Cut 55 walk-forward tie decision does not apply here.

## Cost and counterexample

[Projection](projection.R) used 50,000 synthetic assertions with the same
integer keys, clocks, source and revision columns. Control adds the product's
provenance text. Alternative adds knowledge, note and a link to one or two
build/policy rows. Two builds alternate in the distinct case and every note
differs. This isolates a projection, without indexes, constraints or seal.
Each file was checkpointed and closed. Reads return ordered evidence,
including the join on typed reads and **undecoded** text on controls.

| Evidence | File bytes, text / linked | Write through close, s | Reopen and read, s | Mean of five warm reads, s |
| --- | ---: | ---: | ---: | ---: |
| Shared | 536,576 / 798,720 | .07 / .09 | .06 / .06 | .012 / .024 |
| Distinct | 2,109,440 / 1,060,864 | .08 / .09 | .06 / .05 | .024 / .018 |

One illustrative pass, four threads. The smaller arm reverses. Subsecond
read differences varied on replay. The existing [row builder](../../../R/availability-facts.R#L1778-L1810)
alone took 1.75 / 7.08 s for shared / distinct input after .08 / .11 s
preparing lists. No successor admission was timed. Price the whole path
before claiming an improvement. Use typed vectors and group once.

[Installed scale case](scale.R) used 1,000 instruments, 2,000 status
assertions with 1,000 correction links, six declared sessions, 5,000
accepted bars and 1,000 excluded invalid highs. Without sessions quarantine
refused as required. Changing only evidence from shared to distinct changed
the root. Files were 5,517,312 / 5,779,456 bytes. Status construction took
.12 / .24 s, creation including seal 1.25 / 1.26 s, verified open after
move .19 / .18 s and quarantine read .05 / .08 s. Single observations.
[Ten small cases](run.R) and [ownership probe](owners.R) cover semantics.
No successor, host comparison, cold-lake forecast or regression gate here.

## Reproduce

Use the installed base and its matching companion libraries in fresh
processes with `LEDGR_INTERNAL_DEBUG=0` and `TZ=UTC`. Run from any path.

```text
Rscript --vanilla <folder>/check.R
Rscript --vanilla <folder>/check.R <companion-packages-directory> <closed-Cut56-W1-file>
Rscript --vanilla <folder>/check.R gut
```

[Checker](check.R) runs into scratch and diffs generated CSVs against
[evidence](evidence/). The full replay reproduced all eight CSVs.
Private arguments add the adapter and exact W1
checks. Physical block counts are specific to that file. Timings are
observations only. The gut assigns the first distinct row to the wrong
existing build. [Projection](evidence/projection.csv) line 5 retained
50,000 rows and matching ordinary fields, but evidence changed TRUE to
FALSE and the diff failed. No package scope change. Demoted disk and
speed claims. Deleted no product path. No second execution or hash engine.
