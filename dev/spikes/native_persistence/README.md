# Spike 2 · Can one saved candidate be read faithfully?

**Green under the [charter](charter.md) selection criterion.** On the
tested numeric inputs, a typed point read from a closed copy preserved
each parameter object, fill table and equity series under either insertion
order while returning just the requested candidate to R.

**Product finding.** The [public workflow](probe_findings.md) saved five
candidates, copied the file and verified it on open. The displayed score
stayed at 1,003 for one candidate whose promoted run ended at 1,006.
Another moved in the opposite direction. Distinct inputs shared stored
text. Demote seed and score agreement as evidence of faithful restoration.
[PARAM-1](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#param-1) stays open.

**Comparison.** [The runner](runner.R) took eight live candidates from two
sweeps with reused names. It matched the JSON projection to the saved
column. The [typed relation](projection.R) kept field and item positions,
labels, container and scalar types and native integer and double columns.
A [fresh reader](reader.R) queried read-only copies by both keys. A missing
key returned no rows. Repeated, whole-sweep and reversed-layout reads agreed
within each arm. The parent ran each reverse-layout selection against its
live control with the same seed and separate run IDs on a verified snapshot.
[JSON](evidence/selection.csv#L2-L9) changed five objects and three trades.
[Typed rows](evidence/selection.csv#L10-L17) preserved all eight. One point
returned 1–4 typed rows versus 9 or 7 for a whole sweep. JSON returned one
versus 5 or 3. These counts describe R materialization, not disk reads.

**Cost observations.** On the [probe build](probe_findings.md), debug on,
UTC, the four one-table files were each 536,576 bytes. The sample is too
small to estimate storage growth or rank approaches. Times in milliseconds.

| Projection | Prepare eight | Write and close, forward / reverse | Point / whole sweep |
| --- | ---: | ---: | ---: |
| Package JSON | 0.197 | 71.0 / 90.8 | 2.274 / 2.603 |
| Typed rows | 4.988 | 69.2 / 59.7 | 2.322 / 2.803 |

Preparation and query plus reconstruction are warm medians of five batches
of ten projections or eight requests. Saves preceded preparation. Reads
used reverse copies. Each create, write, checkpoint and close ran once.
The prototype builds R data frames per field. Revisit that work at scale
before choosing a layout. No end-to-end speed claim follows.

**Reproduce.** With the same installed library visible to child processes,
run `Rscript --vanilla <absolute-path>/runner.R <scratch-directory> profile`.
`Rscript --vanilla <absolute-path>/check.R` reproduced the CSV.
Repeating [the check](check.R) with `gut` reversed
[item order](projection.R#L53). [Line 10](evidence/selection.csv#L10)
changed from one share to two and 1,003 to 1,006. Parameters, fills and
equity failed equality and the checker exited 1. Both runs left package
scope unchanged. Scratch databases and R transport files are discarded.
No production path was deleted.

**RFC boundary.** Preserve ordering and type wherever observable. The fork
exercised small integers and halves in scalars, double vectors and unnamed
flat lists. The [two policy questions](../../../inst/design/rfc/README.md#parameter-decisions)
remain open, including other classes, missing values and deeper nesting.
Full sweep recovery, hostile-file handling, identity and production promotion
still need separate evidence. This experiment selects no package schema.

<a id="review"></a>
## Review

[Independent review](review.md) passed with findings. The [public extension](probe_findings.md#extension)
confirmed order loss in a named list and a feature promotion refusal.
The typed arm still lacks decimal precision, signed zero, named lists,
multi-item integer and partially named vectors, and an isolated field-order
test. [The runner](runner.R#L98-L113) now lets comparison failures reach
the CSV. [The checker](check.R#L38-L46) prints every changed line.
The unchanged frozen CSV reproduced. Reversing item order failed on lines
10–13, 15 and 17. Both checks reported unchanged package scope.
