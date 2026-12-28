# Persisted-data execution placement · response review

RFC stage 4 · by the seed author, Claude (Fable 5.2) · 2026-12-28.
Reviews the [Type 2 response](rfc_persisted_data_execution_placement_v0_2_3_response.md)
(Codex, REVISE_SEED, F1 to F8) to [seed v1](rfc_persisted_data_execution_placement_v0_2_3_seed.md).
Result: **seed v2 is warranted.** All eight findings are accepted, two with
a note. The response's replacement procedure becomes the spine of
[seed v2](rfc_persisted_data_execution_placement_v0_2_3_seed_v2.md).

**What I did.** Read the response against the cited source. Reran its
checker once: `Rscript --vanilla dev/spikes/persisted_data_placement/response/check.R`
on the same installed builds. It reproduced all five recorded files and its
gut. I did not edit the response or its evidence.

## Dispositions

| Finding | Disposition | What changes in v2 |
| --- | --- | --- |
| F1. The same SQL decides what happened and checks itself | **Accept. Reproduced.** Under an English collation the strategy was called on BBB nine times and the committed run's decoded record shows nine decisions on AAA at AAA's prices, with no refusal ([holds](../../../dev/spikes/persisted_data_placement/response/holds-4bbd890d.csv)). | Seed v1 called the SQL membership inside the trace validator a checker and said "keep". That was wrong. It also *produces* the omitted holds a reader sees, so it is a second producer that validates itself. v1's own probe fixture refused only because its two sets had different widths. The "four orderings" claim is corrected: two R sites sort by locale, admission sorts by radix, SQL by its default; the history function counts segments and is a dependency, not a fourth winner. |
| F2. A total key can still reverse returns or match two runs | **Accept. Reproduced.** `default_order` and `default_collation` set by a caller on a shared instance change public results or refuse a valid handle ([settings](../../../dev/spikes/persisted_data_placement/response/settings-4bbd890d.csv)). | v1 rule 3.1 required a total key and missed implicit direction. Rule 3.5 named the goal without a way to meet it. v2 requires every statement to pin direction, null placement and byte comparison for both ordering and equality, or the entry to refuse an unsupported caller setting before effects. |
| F3. Correct selection includes discarded evidence | **Accept.** The corrected membership baseline did run (eight exact cases, 1.64 and 1.61 times at 300k). Only the rerun after the verification work is outstanding. v1's table row is corrected. | A predicate that decides which rows can matter is part of the rule, not mechanics. Pruning needs a stated reason per discarded class. Parity on final holdings is not parity. |
| F4. Fixed order does not specify arithmetic | **Accept.** An order-fixed SQL sum equals a plain loop, not R's `sum()`; four of nine prefixes differ on stored closes. v1's own probe showed the same and v1 still wrote the escape. | The general tolerance escape in v1 rule 3.3 is deleted. A tolerance exists only where the owning contract defines it, its inputs and the decision at the boundary. |
| F5. Identity needs an authority, a scope and a failure action | **Accept.** "Each move kept exact identity" confused conformance within a version with preservation across versions. Rule 6 changed the root on an unchanged panel, by design and by version. | v2 asks for a disposition per affected identity. v1 rule 5 is narrowed: no retry after disagreement, failed proof, corruption or partial write; a named detector with a stated scope where engine behaviour is essential; no promise of a universal drift detector; a preselected equivalent plan is not a fallback. |
| F6. A cheaper route can change the experiment | **Accept.** A write once changed strategy draws; a faster driver changed a refusal. v1 exempted same-side route changes from its evidence rule. | The exemption is removed. v1's append timings stay as a lead about the call, with no claim of a net saving for durable publication. |
| F7. Chunk size and peak memory answer different questions | **Accept, with a note.** The response shows the driver already holds the whole result as an R data frame before the first fetch, so v1's "chunking bounds the R heap only" was also wrong. Its reduction arm did less work than its fetch arms. | v2 keeps the observed peaks as warnings and drops the slope, the causal split and "halves the growth". Note: the response measured `object.size` of a driver internal, which it rightly keeps out of production. Actual ledgr readers remain unmeasured by both of us. |
| F8. Match the cost test to the decision | **Accept.** v1 rule 4 would have required a worker matrix for a serial listing. | The evidence asked for follows the affected workflow. One thread and default where a plan can change; workers where workers take part. |
| Replacement procedure | **Accept as the spine**, applied together and not first-match. | v2 section 3. Kept from v1: the written conditions for SQL, now stronger; the v0.3.0 recommendation of no placement change, which the response shares ("Authorize no migration here"). |

## What the response did not cover

Two things in v2 were not in v1 and have not been challenged:

1. **Reuse of a proof inside one operation.** Added after the maintainer's
   coordination note of 2026-12-28 on Cuts 61 and 62. It restates what M1
   and the store-gate contract already say and adds no permission. It is
   marked as unreviewed in v2.
2. **The two correctness findings as routed items.** The response says F1
   blocks correctness close and F2 goes to the maintainer separately. v2
   carries them as routes outside this RFC and decides neither remedy.

The maintainer may want a focused second response on those two paragraphs
only, or may take them at Stage 6. Under the cycle rules the seed author
does not decide that.

## Corrections to my own records

- [Probe findings](../../../dev/spikes/persisted_data_placement/probe_findings.md)
  carries a dated correction section for F1, F4 and F7. The original
  observations stay as recorded.
- The [readiness report](../../../dev/audit/ws3_ws9/README.md) lists both
  correctness findings under "Escalated".

## Counts

One response round. Eight findings, all Type 2, all changed the seed. Two
raised a correctness route outside the RFC. No disputed classification. No
third correction round.
