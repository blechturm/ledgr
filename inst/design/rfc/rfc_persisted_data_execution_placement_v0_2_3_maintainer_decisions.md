# Persisted-data execution placement · maintainer decisions

RFC stage 6 · decisions by the maintainer, 2026-12-29 · recorded by Claude
(Fable 5.2) from the maintainer's written disposition of
[seed v2](rfc_persisted_data_execution_placement_v0_2_3_seed_v2.md) at
`2d5efd48`. Quoted sentences are the maintainer's. Nothing here is accepted
synthesis: Q7 awaits a focused Type 2 response, and synthesis and final
review follow by other authors.

No general persistence redesign, execution-core rewrite, production
placement migration or broad optimization campaign is authorized. The scope
freeze, review requirements and release gates stay in force.

## Decisions

| # | Question | Decision |
| --- | --- | --- |
| Q1 | Four placement questions | **Accept.** |
| Q2 | Independent reference and verification | **Accept with clarification.** |
| Q3 | Ordering, equality and caller settings | **Accept with clarification.** |
| Q4 | Arithmetic and reductions | **Accept.** |
| Q5 | Failure action and fallback | **Accept.** |
| Q6 | Proportionate performance evidence | **Accept.** |
| Q7 | Reuse of proofs within an operation | **Focused independent Type 2 response required before final acceptance.** |
| Q8 | C3 disposition for v0.3.0 | **Accept.** |
| Q9 | Authoritative locations | **Accept.** |

### Q1. Four placement questions

Adopt the four questions of seed v2 Section 3 as the standing placement
criteria: what can change, where should it run, how would disagreement
surface, what improves. Apply them together to placement, execution and
transfer-route decisions.

"Incorporate these criteria into the existing engineering, RFC and
verification process. Do not introduce a second governance system, universal
review ceremony or additional standalone release gate." They "guide
engineering judgement proportionately to the semantic and operational risk
of the proposed change."

### Q2. Independent reference and verification

"A producer cannot establish its own semantic correctness by reproducing the
same computation through the same underlying implementation." Independent
evidence is required at every affected public boundary, proportionate to
risk. Four things are distinguished:

- an independent executable reference used during development and
  qualification;
- runtime validation of persisted and externally supplied evidence;
- verification that reconstructed evidence corresponds to the economic state
  actually presented to the strategy;
- integrity checks that can safely rely on previously established,
  still-valid proof.

"Where research evidence could otherwise silently diverge from execution, an
effective independent runtime safeguard is required." This is not a
universal duty to duplicate every calculation or to run a second execution
on every read. Keep the single canonical economic fold and the existing
ownership of execution semantics. "The membership-axis finding is the
mandatory counterexample against which this principle must be explained and
challenged."

### Q3. Ordering, equality and caller settings

Use unsigned UTF-8 byte semantics for identifier ordering and equality
wherever stable identifier mechanics are required. Preserve explicit
caller-requested order, declared universe order, contractual economic
priority, existing domain-specific precedence rules, and explicit direction,
null placement and complete tie keys.

"An identifier's byte ordering does not establish economic authority between
conflicting sources." A deterministic order of two contradictory vendor
declarations does not say which vendor is authoritative. That needs an
explicit domain decision.

Shared DuckDB instances: support the workflow; make the relevant statements
invariant to caller settings; refuse unsupported configurations explicitly
and before effects where invariance cannot be guaranteed; never silently
alter the caller's settings. The obligation covers predicates, equality,
joins, grouping, partitions, ranges, window functions and any other
setting-sensitive operation that can affect a public answer, not only
`ORDER BY`.

### Q4. Arithmetic and reductions

A reduction moved into SQL must match the applicable exact reference
wherever identity, economic outcomes, evidence, selection or equality depend
on it. Tolerances are admissible only where the owning contract establishes
them. Keep existing accepted tolerance policies with their input domains and
classification boundaries. "A fixed evaluation order alone does not
establish numerical equivalence." No generalized tolerance to ease an
optimization.

### Q5. Failure action and fallback

Preserve fail-closed behaviour. No retry through another implementation
after a failed proof, a semantic disagreement, detected corruption, a
partial write, or an unexpected engine-specific failure that compromises the
operation. Preselection among independently qualified equivalent physical
plans is permissible before any disagreement occurs. An engine-specific
detector names its precise scope, what it establishes, what remains
unverified and the refusal preceding reliance. "A detector cannot certify
unrelated statements or an entire engine version through a single successful
witness."

### Q6. Proportionate performance evidence

Require material benefit on the affected installed workflow before adopting
an optimization. Keep the shared timing harness, matched workloads, noise
assessment, applicable memory and worker measurements, cold and warm
distinctions, economic parity and existing release gates. Compare the
cheapest credible alternative or explain its exclusion. Where evidence is
inconclusive, retain the existing implementation unless a separately
established correctness requirement demands a change. "Correctness repairs
do not depend on demonstrating a speed improvement."

### Q7. Reuse of proofs within an operation

Not accepted yet. "The direction in Section 3.5 appears reasonable. However,
the paragraph was added after the independent response and concerns
precisely the class of optimizations identified by the lifecycle
investigations. I want this independently challenged before it becomes
binding." The maintainer supplied and accepted the operative brief (Type 2,
focused design challenge; scopes A proof reuse, B correctness referrals,
C the Q2 and Q3 clarifications). A fresh reviewer who did not write Section
3.5 responds. The seed author then reproduces executable findings, records
dispositions and incorporates accepted corrections.

### Q8. C3 disposition for v0.3.0

C3 closes through accepted placement criteria, explicit architectural
responsibilities, independently reviewed verification requirements,
traceable routing of both correctness defects, and no production placement
migration arising automatically from the RFC. "The two correctness findings
remain separate release obligations. C3 design closure must not be
interpreted as closure of those defects or as evidence that the affected
production paths already satisfy the accepted criteria."

### Q9. Authoritative locations

Use the existing governance architecture: the accepted synthesis for the
decision, rationale, alternatives and boundaries; the applicable contract
groups for binding shipped guarantees; the optimization and benchmark manual
for worked examples and guidance; `decisions.md` and the RFC pipeline for
traceability and outstanding obligations; existing packets and ticket
registration for production changes. Minimize duplicated normative prose.
No revived ADR process and no new standing governance artifact.

## The two correctness findings

Both are classified release-blocking, assigned to the WS3/WS9 preparation
agent, and kept separate from M1 and from the placement decision. Each gets
its own design investigation, implementation proposal and independent
verification. No production implementation is authorized at this stage.

| Finding | Maintainer direction |
| --- | --- |
| A. Membership precedence and committed decision evidence | Prefer refusing genuinely ambiguous competing complete declarations. Keep existing temporal precedence. Do not let byte or lexicographic order of caller-supplied IDs choose an economically authoritative declaration. Bind persisted and reconstructed decision evidence to the axis actually presented to the strategy; making every resolver choose the same set is insufficient on its own. Do not infer historical strategy inputs from today's resolver, locale or DuckDB behaviour. Coordinate any durable representation change with M1's WS126. |
| B. Shared DuckDB settings | Shared instances are a legitimate advanced workflow. Prefer statement-level invariance. Never modify caller-owned settings. Refuse explicitly and before effects where a configuration cannot be supported. No categorical exclusion without showing that narrower protections are insufficient. No indiscriminate rewrite of every statement; a risk-based inventory. |

## Decisions of 2026-12-29, second round

Recorded from the maintainer's written decision on the package at `173cff96`.

- **The Roaring setting.** "I accept the existing Cut 42 Roaring compression
  safeguard as the sole explicit, contracted exception to the general
  prohibition on modifying caller-owned settings. Preserve its existing
  scope, other compression exclusions, failure behaviour, instance-wide
  disclosure and retirement trigger. The exception grants no broader
  permission to modify caller settings."
- **Q7.** The dispositions of the focused Type 2 response and the revised
  Sections 3.5 and 5a of seed v2 are accepted.
- **Next.** Independently authored synthesis and independent final
  verification, then return for acceptance under the established process.
- **Investigation A.** The order-independent ambiguity rule is supported. A
  focused Type 2 RFC on membership authority and runtime evidence
  correspondence is authorized. Format implications are coordinated with
  WS126 at once. "The precise binding mechanism remains subject to review."
- **Investigation B.** The session-local settings approach is the preferred
  design candidate. The remaining between-statement risk on caller-supplied
  connections is to be investigated explicitly, including whether entry and
  callback checks give sufficient protection.
- No production implementation is authorized.
- **Coordination.** The WS11b agent is primary release lead. Technical
  ownership of WS3/WS9 and of both correctness investigations stays with the
  WS3/WS9 preparation agent. Release-level integration, scheduling and
  cross-agent coordination move to the release lead.

## What follows

1. Focused Type 2 response on Section 3.5 and the referrals (Q7).
2. Dispositions and any corrected seed text.
3. If no substantive decision remains: synthesis by a different author,
   then independent final verification.
4. Return for maintainer acceptance before final obligation routing.
