# Which diagnostic panel identity may an objective snapshot record?

Role: record
Status: superseded
Authority: Non-binding historical proposal.
Replacement: 2026-12-27 [Accepted synthesis](rfc_diagnostic_panel_source_v0_3_0_synthesis.md).

Type 2 seed, initiation authorized 2026-12-27. Separate decision from the
[accepted M1 row check](../../../dev/audit/m1/research/proposal.md).
No change to contracts or implementation yet.

## Evidence and scope

Run `Rscript --vanilla dev/audit/m1/research/probe.R` against installed
d22beb29. In a nine-bar retained sweep both quantities meet both numeric
criteria. Compute a genuine diagnostic on the negative return matrix,
then replace **all** its summary hashes with the original panel hash.
Both DSR probability and minimum track record now disqualify both
candidates against the original sweep. The native metadata still identifies
the negative panel. A single-source check on rows cannot see the conflict.
Coherent foreign evidence already fails at the sweep. This requires an
edited R object. No native producer was found to generate this mismatch.

[Return panels](../contracts.md#contract-result-return-panels) define
source-neutral normalized evidence. [Business objectives](../contracts.md#contract-result-business-objectives)
snapshot diagnostic values. R/validation-dsr.R:242-247 and
R/validation-min-track-record.R:75-80 emit the same panel hash in nested
metadata as in their rows. R/business-objective.R:691-718 discards the
second copy at construction. R/sweep-filter.R:211-231 can only compare
the recorded source against its own panel. It cannot resolve the conflict.

## Proposal for challenge

For either native class, before freezing numeric or status evidence, require
the scalar character panel_hash at the exact metadata / panel / panel_hash
path to be present, nonmissing and equal to the one nonblank summary
source. Fail with ledgr_invalid_diagnostic_threshold and ledgr_invalid_args
for missing, malformed or conflicting copies. No partial-name matching,
coercion or fallback. Freeze the same scalar from the rows as today.
Preserve the independent sweep mismatch condition for coherent foreign
evidence. No verification change for previously constructed thresholds.

This adds a precondition at one public input. Treating the nested hash as
optional permits dropping the contradicting field. Trusting metadata alone
would admit conflicting rows. A contract limiting guarantees to intact
producer output would leave a detectable contradiction capable of changing
eligibility. Assess the cost to legitimate callers of requiring both copies.
Do not claim authenticity, protection from coordinated edits or proof that
the scores were computed correctly. No new fields, provenance scheme,
candidate policy, format, identity, diagnostic API or H110 investigation.

## Acceptance if chosen

At the public constructor, exercise both native families and both admissible
columns. Keep uniform contradictory hashes and missing metadata distinct
from mixed rows. Check both kinds of valid input, unchanged snapshot,
criterion and objective hashes, unchanged eligibility, and foreign-source
refusal only on filtering. Test with the accepted row checks in place.
One additional scalar comparison per criterion, no loop or store read.
Sequence after the two accepted checks only with separate cut authorization.
If rejected, record the explicit limit of the consistency guarantee.
