# Maintainer instruction: reconsider WS13 against established R practice (2026-12-30)

Role: record. Release lead. The maintainer's message of 2026-12-30, received
about 11:25, verbatim. The answer is `ws13_conventional_assessment.md`.

---

Before freezing the WS13 interface contract, I would like us to reconsider
the proposed architecture in light of established practice among prominent
R package maintainers.

The governing principle is that ledgr is the product. Release engineering
is supporting infrastructure and should remain proportionate to its
purpose.

I have reviewed the public CI workflows and release procedures of dplyr,
ggplot2, tidyr, rlang, recipes, data.table and DuckDB's R package.

Some relevant prior art:

- "dplyr CI workflow" (https://github.com/tidyverse/dplyr/blob/main/.github/workflows/R-CMD-check.yaml)
- "dplyr 1.2.0 release checklist" (https://github.com/tidyverse/dplyr/issues/7801)
- "ggplot2 4.0.5 release checklist" (https://github.com/tidyverse/ggplot2/issues/6938)
- "recipes 1.4.0 release checklist" (https://github.com/tidymodels/recipes/issues/1562)
- "r-lib/actions" (https://github.com/r-lib/actions)
- "r-lib discussion of CI retries" (https://github.com/r-lib/actions/issues/755)
- "R Packages — Releasing to CRAN" (https://r-pkgs.org/release.html)

The recurring pattern is extensive reuse of established tooling, automated
technical checks, native CI facilities and relatively straightforward
maintainer-controlled release procedures.

I recognize that ledgr has additional requirements, particularly around
private qualification evidence, economic parity, artifact identity and
pre-CRAN distribution. These justify some additional infrastructure. I am
increasingly concerned, however, that we are engineering administrative
guarantees whose implementation and maintenance costs exceed their
practical value.

The revised estimate of 123–216 hours reinforces that concern.

## 1. Reconsider the minimum sufficient architecture

Please revisit WS13 Parts A, B and C against the following order of
preference.

1. Existing ledgr infrastructure.
2. Established R ecosystem tooling.
3. Native GitHub Actions functionality.
4. A documented, maintainer-controlled procedure or checklist.
5. Bespoke implementation where a concrete requirement cannot reasonably
   be satisfied otherwise.

For each significant custom component, identify the specific failure it
prevents, whether an existing mechanism already addresses it and whether
the residual risk warrants maintaining custom software.

Please challenge the need for the component itself, including assumptions
inherited from previous design rounds.

## 2. Retry handling as a concrete example

I am particularly unconvinced that we need a dedicated "retry/<name>"
branch, a declaration commit and additional machinery to establish its
chronology.

Please evaluate a simpler procedure using:

- Native GitHub Actions reruns.
- Inspection of the original failure by the coordinator.
- A declaration of eligibility in an existing coordination or release
  record before the rerun.
- Native attempt history and retained evidence.
- Verification of candidate and artifact identity.
- One permitted retry, with subsequent failure blocking certification.

Preserve the accepted transient classes, prohibition on deterministic
retries, native failure diagnostics and retention of both attempts.

If relying on documented coordinator judgement in place of machine
enforcement requires an amendment, identify that explicitly and bring it to
me for disposition.

Do not construct a comparably elaborate alternative mechanism simply to
remove the dedicated branch.

## 3. Apply the same scrutiny across WS13

In particular, reconsider:

- The amount of custom per-job evidence infrastructure.
- Certificate construction and validation.
- Duplication between native GitHub records and our own records.
- Publication and rehearsal machinery.
- Automated enforcement of exceptional and administrative procedures.
- Requirements that could reasonably be discharged through a release
  checklist and explicit maintainer judgement.

I remain positively disposed towards building once, publishing the verified
artifact, protected publication approval and a concise consolidated
qualification record. Please find the simplest reliable implementation of
those guarantees.

## 4. Preserve substantive qualification requirements

This instruction does not relax any substantive release requirement.

In particular, preserve:

- All product correctness, economic parity, performance and resource gates.
- Dependency-floor and cross-platform qualification.
- Independent reviews and existing acceptance authority.
- Candidate and artifact identity.
- Required evidence completeness and diagnostic visibility.
- Publication integrity and explicit maintainer approval.
- The existing scope freeze.

Distinguish carefully between a required outcome and the particular
mechanism proposed to achieve it.

Where simplification would change an accepted guarantee, identify the exact
amendment, practical consequence and residual risk. Do not silently
reinterpret accepted requirements.

## 5. Bring me a revised recommendation

Please provide a concise comparison covering:

- What can be eliminated entirely.
- What can be replaced by existing tooling.
- What can become a documented operational procedure.
- What genuinely needs custom implementation.
- Any amendments requiring my approval.
- Revised one-time implementation effort, recurring release effort and
  ongoing maintenance burden.
- Consequences for tooling readiness, product freeze and publication.

Keep this assessment bounded. I do not want another extensive design
exercise or an additional layer of governance around the simplification
itself.

## 6. Execution

Please keep the interface contract in draft until we have considered this
assessment.

Continue the already authorized focused third review and Part A work that
remains applicable. Hold implementation that would prematurely commit us to
the disputed architecture. Preserve the parallel execution strategy
wherever it remains useful.

All existing agent responsibilities, release governance and unrelated
product work remain unchanged.

My objective is a rigorous research product supported by a conventional,
dependable and inexpensive release process. We should be able to sustain
substantially shorter release cycles from v0.3.1 onwards without
accumulating a second software product devoted to releasing the first.
