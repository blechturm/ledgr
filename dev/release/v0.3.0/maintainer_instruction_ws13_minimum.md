# Maintainer instruction: a minimum-sufficient alternative for WS13 (2026-12-30)

Role: record. Release lead. The maintainer's message of 2026-12-30, received
about 09:50, verbatim. It keeps decision 4 of the morning checkpoint open
and commissions an assessment. It authorizes no implementation.

---

Please keep decision 4 open for now.

Before I approve WS13, I would like you to develop a minimum-sufficient
alternative to the current proposal.

The guiding principle is that ledgr is the product. Release engineering is
supporting infrastructure.

I am concerned that the proposed 125–223 hours of combined implementation,
review and maintainer effort, together with the resulting long-term
maintenance obligations, may be disproportionate to the needs of a
single-maintainer R package.

I want to retain our demanding qualification standards while challenging
the amount of bespoke infrastructure required to satisfy them.

## 1. Preserve substantive qualification requirements

The alternative must preserve in full:

- All applicable correctness, performance, resource and compatibility
  gates.
- Independent review and qualification requirements.
- Dependency-floor verification.
- Exact candidate identification and artifact integrity.
- Evidence provenance, reproducibility, retention and invalidation rules.
- Terminal identity verification and the separate maintainer acceptance of
  LDG-3463.
- Compute-once and evidence-reuse principles.
- Explicit maintainer authority over acceptance and publication.
- Protection against accidental or unauthorized publication.

No qualification requirement may be silently weakened, omitted or
reclassified as advisory.

## 2. Maximize reuse of existing infrastructure

Conduct a reuse inventory against the proposed A, B and C components,
including the existing:

- GitHub Actions workflows and native GitHub facilities.
- R package-check, lint, coverage and debug-comparison machinery.
- Dependency-floor measurement and verification tooling.
- Benchmark, regression and terminal evidence checkers.
- pkgdown and documentation infrastructure.
- Release playbook and established publication procedures.

For each proposed component, distinguish between direct reuse, small
adaptations and genuinely necessary new implementation.

Avoid parallel implementations of existing checks, duplicated validation
logic, general-purpose orchestration frameworks and bespoke infrastructure
where conventional tooling suffices.

## 3. Develop a minimum-sufficient architecture

My preliminary preference is as follows.

**A — Dependency floor**

Retain the substantive work. Extend the existing tooling and manifest with
the minimum changes necessary for reproducible restoration and
verification.

**B — Certification**

Retain rigorous certification of one identified build. Reuse existing CI
jobs and scripts wherever possible, with a lightweight common mechanism for
artifact identification, evidence verification and aggregation.

Investigate how little custom machinery is actually required to produce a
trustworthy, machine-readable release certificate.

**C — Publication**

Challenge this component most aggressively.

Investigate a documented, manually authorized publication procedure using
established GitHub facilities, GitHub CLI and small verification scripts,
while retaining exact-artifact integrity and the required publication
safeguards.

I am willing to accept reasonable manual maintainer involvement during a
release. An additional hour of my time per release may be entirely
preferable to maintaining a substantial custom publication subsystem.

Distinguish one-time repository configuration from recurring release work.

Where automation remains necessary, explain the specific risk or obligation
that makes it necessary.

## 4. Review the accepted automation requirements

I recognize that the minimum-sufficient alternative may require explicit
amendments to previously accepted procedural or automation requirements,
particularly in D9–D12.

You may propose such amendments for my consideration.

For each proposed amendment, identify:

- The original accepted requirement and its source.
- The guarantee it was intended to provide.
- The proposed replacement.
- Whether that guarantee is preserved, changed or lost.
- The residual risk and the implementation and maintenance effort saved.

Do not assume that any amendment is accepted.

Also reconcile the apparent discrepancy between the eight terminal identity
paths named in the certification amendment and the 25 observed paths
covered by the registered LDG-3463 work. Prefer a single authoritative,
independently accepted transition record.

## 5. Bring me a comparative assessment

Please present the existing proposal and the minimum-sufficient alternative
side by side, covering:

- Implementation effort.
- Independent review effort.
- Attended maintainer time.
- Estimated new and modified code, scripts and workflow configuration.
- One-time setup versus recurring release effort.
- Expected ongoing maintenance burden.
- Qualification and publication guarantees.
- Required maintainer amendments and residual risks.
- Impact on the product-freeze and publication forecasts.

Include your recommendation and identify any components where
simplification would be a false economy.

I am particularly interested in the smallest solution that a competent R
package maintainer could readily understand, operate, diagnose and maintain
using conventional tools.

## 6. Authorization and sequencing

This authorizes assessment and proposal preparation only.

- Decision 4 remains open.
- No WS13 implementation or registration is authorized by this instruction.
- No production repository settings, protection rules, credentials or
  publication procedures may be changed.
- No disposable repository or external infrastructure is authorized.
- Existing governance, agent responsibilities, qualification requirements
  and the v0.3.0 scope freeze remain unchanged.
- Continue the already authorized release work without disrupting the
  critical path.

Keep the assessment proportionate. I do not want the exercise of
simplifying release engineering to become another substantial engineering
project in itself.

The objective is a reliable, reproducible and maintainable release process
with the least bespoke machinery necessary to achieve it.
