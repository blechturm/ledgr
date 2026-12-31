# Qualification record

- Release and version:
- Candidate ref and SHA:
- Evidence ref and SHA, sole parent, manifest and file hashes:
- G0 archive name, original artifact ID and SHA-256:
- Site digest and complete path and file hash list:
- Terminal pack hash or durable reference, both pin and transition blobs:
- Clone 1 and 2 paths, compilers, native output digests and payload agreement:
- Certification repository, workflow, run ID and link, successful attempt and G10 verdict:
- Effective ruleset hash and reviewed setup record:
- Coordinator and review disposition:

## Gates and evidence

Use one row per gate or leg and include local readiness checks. Give job and
attempt IDs and links for hosted jobs. Record commands, durations, OS, locale,
toolchain, dependency versions and sources. Link screened logs and hashes,
including the smallest useful failure block. Record each G9 outcome.

| Gate or leg | Owner and class | Job and attempt | Outcome or skip predicate and reason | Commands, duration and environment | Evidence and hashes |
| --- | --- | --- | --- | --- | --- |

## Registered records

Repeat the row for each of H1 revision 3, installed rule 5, rule-4 golden roots,
Sharadar and triggered WSL. Record the D5 decision in the owning workstream's
`release_evidence`. Give the reason for reuse or non-applicability.

| Record | Owner and invalidation set | Source SHA and environment | Reproduction and checker or local proof | Rerun, reuse or not applicable, reason and disposition | Evidence and hash |
| --- | --- | --- | --- | --- | --- |

## Exceptions, failures and retry

| Gate and failure class | Original run, attempt, job, time and evidence | Disposition, exception and authority | Retry attempt and outcome, or refusal |
| --- | --- | --- | --- |

- Before retry, eligibility and unchanged candidate SHA, evidence SHA, G0 artifact ID and SHA-256:
- Reviewed qualification and screened Release attachment names and hashes:
