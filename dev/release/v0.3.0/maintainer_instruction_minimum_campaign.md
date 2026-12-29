# Maintainer instruction: minimum sufficient release campaign (2026-12-29)

Role: record. The maintainer's instruction, verbatim, to WS3/WS9 and the
release lead. It authorizes an assessment and proposal only.

---

I have reviewed the revised WS3/WS9 campaign proposal, including the updated estimate of approximately 14.7–15 hours of exclusive machine time.

Before we commit to the definitive campaign, I would like WS3/WS9 to prepare a minimum sufficient release campaign alongside the existing full proposal, with the coordinator reviewing its implications for the release schedule.

The objective is to minimise exclusive machine time and redundant measurement while preserving the integrity of our release qualification and our ability to make informed engineering decisions.

### 1. Preserve existing obligations

The following remain unchanged:

- Accepted correctness, economic equivalence and parity requirements.
- Binding performance and resource gates.
- Existing measurement integrity, calibration and reproducibility requirements.
- The accepted governance process and scope freeze.
- Maintainer authority over exceptions, material findings and changes to accepted requirements.

The existing full campaign remains the reference proposal until I decide otherwise.

### 2. Establish the incremental value of each measurement

For each campaign and, where useful, individual measurement cell, distinguish between:

- Binding release qualification.
- Evidence required to establish performance and resource characteristics of the retained product.
- Evidence needed to resolve a specific outstanding engineering decision.
- Exploratory performance research or future optimisation work.

Identify the governing obligation, the question being answered and what decision could change as a consequence of the result.

Where multiple measurements answer substantially the same question, identify the smallest defensible combination.

### 3. Reuse existing evidence wherever possible

Please review the existing evidence inventory and invalidation matrix against the actual changes to the measured paths.

In particular:

- Distinguish invalidation of a stored fixture from invalidation of the performance conclusion previously established using it.
- Identify measurements that remain valid after the remaining correctness and presentation work.
- Where Cut 64 invalidates persisted evidence, distinguish the need to rebuild stores and verify correctness from the need to repeat an entire performance investigation.
- Consider whether targeted confirmation measurements can establish continued applicability of earlier findings.
- Preserve the existing rules for changed execution paths, dependencies, host conditions, identities and measurement methodology.

Every proposed reuse should have a defensible justification. Historical evidence must retain its original provenance and limitations.

### 4. Specific areas to challenge

Please examine the following explicitly:

- The breadth and repetition count of the A/A calibration.
- The matched v0.2.2 comparison, preserving meaningful coverage of the known short-book and repeated-execution performance questions.
- Synthetic parameter-grid geometries and repetitions.
- Real-data Sharadar sweeps, particularly the second 100-candidate repetition and the 1,000-candidate five-year workload across all worker configurations.
- Worker scaling, transport and experimental shared-memory comparisons.
- The complete 264-slot verified-opening protocol.
- Inspection, retrieval and walk-forward measurements where earlier evidence may remain applicable.
- Investigative profiling that could instead be triggered by an observed material regression.

Consider conditional escalation where appropriate. A smaller initial measurement may justify a more extensive investigation if it exposes a material discrepancy.

Do not remove measurements merely because they are expensive. Establish whether their incremental information justifies their inclusion on the release critical path.

### 5. External benchmark evidence

Preserve the compute-once principle established in ledgr-bench.

- No general rerun of the external peer campaign.
- Reuse existing qualified peer payloads and timings wherever their identities and accepted methodology permit.
- Explicitly verify actual cache reuse and report any invalidation before undertaking expensive recomputation.
- Distinguish fresh ledgr measurements from repeated peer measurements.
- Preserve the separate internal matched v0.2.2 comparison and its methodological requirements.

The PMwR amendment remains subject to its existing acceptance process. Coordinate with the ledgr-bench specialist where necessary, without duplicating qualification or evidence inventories.

### 6. Requested proposal

Please return a side-by-side comparison covering:

| Item | Full campaign | Minimum sufficient campaign |
|---|---|---|
| Measurement cells and repetitions | | |
| Fresh processes | | |
| Exclusive timing hours | | |
| Exclusive memory hours | | |
| Other machine time | | |
| External benchmark obligations | | |
| Evidence reused | | |
| Conditional follow-up measurements | | |
| Remaining uncertainty | | |
| Expected critical-path effect | | |

For each proposed reduction, state:

- Estimated time saved.
- Evidence retained or reused.
- Information or confidence lost.
- Trigger for reinstating the measurement.
- Whether an existing maintainer decision or accepted requirement would need amendment.
- Recommended disposition of any deferred investigation.

Reconcile the process counts and elapsed-time arithmetic across the campaign document and run sheets, including the revised A/A calibration.

I am deliberately setting no numerical reduction target. If the full campaign is justified, demonstrate why. If a materially smaller campaign provides sufficient assurance, I would prefer it.

### 7. Coordination and authorization

WS3/WS9 owns the technical assessment and proposal. The coordinator owns scheduling implications, integration dependencies and the consolidated recommendation to me.

Use the existing campaign and measurement documents. Keep the assessment bounded and proportionate. Do not introduce a separate governance framework or a new general performance investigation.

Prepare this alongside existing work without displacing correctness repairs, Cut 64 preparation or scheduled qualifications.

This instruction authorizes the assessment and proposal only. It does not authorize definitive timing, additional measurement campaigns, relaxation of existing gates or implementation of the proposed reductions.

Return the recommendation for my decision before final campaign registration and execution.

**The objective is to ship v0.3.0 with convincing, reproducible evidence of its correctness, performance and resource characteristics while avoiding unnecessary repetition of work we have already completed.**
