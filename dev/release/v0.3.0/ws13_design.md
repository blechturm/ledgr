# WS13: the design as settled

Role: design summary for the cut proposals and briefs. Release lead,
2026-12-30, 12:04. It is `ws13_conventional_assessment.md` as decided by
the maintainer's eighth message (`maintainer_decisions_2026-12-30.md`) and
corrected by the focused third review (`ws13_third_review.md`, verdict
SOUND AFTER CORRECTIONS). It supersedes `ws13_selected_architecture.md`,
`ws13_interfaces.md` and the four-session part of `ws13_execution_plan.md`.
Every clause of the accepted certification texts stands unless one of the
amendments below names it. Hours are guesses.

## 1. The review's five blocking corrections and how each is met

All five are the review's category 1 (a loss if left as the assessment
described it). Each is met inside the approved direction and the
maintainer's own conditions; none needs a further amendment.

| # | Correction | Resolution |
| --- | --- | --- |
| 1 | **Completeness.** A final job over `needs` cannot see a missing matrix leg, a skipped step or a job left out of its dependencies | The final job runs with `if: always()`, requires every listed job to have succeeded, and compares the run's actual jobs (GitHub's jobs API for the attempt that ran them) with a short committed list of expected jobs and legs; a missing, failed, cancelled or skipped entry fails it. A conditional gate may be absent only when named in that list with its condition. `fail-fast: false`; no `continue-on-error` on a mandatory check. Certification needs a completed successful run **and** the final job's success. The independent census review reconciles the list, the dependencies, the matrix and every condition against the accepted obligations |
| 2 | **Exact floor restoration.** The existing builder resolves again, rewrites its manifest and installs by name from the dated index; the verifier checks versions only | Part A's proposal settles the smallest change, with evidence: the committed manifest is a read-only input, its versions are installed into a fresh library from the recorded sources, any difference fails, and a missing source is reported as unavailable and blocks. Both failure witnesses stay. Existing code is reused where it demonstrably meets this, and not otherwise |
| 3 | **Exact artifact.** Every package check must consume the verified G0 tarball, including the README install; a retry must use the original tarball | The build job runs once and is never rerun; every check downloads its tarball and verifies the hash; `tools/check-readme-example.R` and `run_floor_checks.R` install from the archive in certification. If the original tarball cannot be retrieved in a retry, the retry is unavailable |
| 4 | **Publication verification.** Dispatching on a ref and standard commands do not by themselves refuse wrong provenance, artifacts or state | Plain steps of `publish.yaml`, after approval and before any write: the named run is this repository's certification workflow on an eligible ref (never `cert/scratch-*`) at the candidate commit, the named attempt succeeded and its final job succeeded; `github.workflow_sha` equals the candidate and the checkout is that commit, so every helper runs from it; tarball hash and site content identity equal the recorded values; the evidence commit named in the qualification record exists with the candidate as its parent; the effective ruleset equals the recorded one, and an incomplete read stops; `main` can fast-forward; the tag does not exist; the Pages policy admits the run's ref. No attestation |
| 5 | **Durable evidence and recovery.** Native logs expire; a failed publication must leave a record | Certification's final job gathers a small evidence bundle (job list with conclusions and links for each attempt, each job's environment output, the failing section of a failed check as the tool wrote it, the hashes) and uploads it. The coordinator attaches it and the Markdown qualification record to the Release. `publish.yaml` ends with a step that always runs and writes what was completed and what is outstanding; that goes into the closeout record. A failed or unconfirmed site deployment stays outstanding until the maintainer disposes of it |

## 2. What is built

| Piece | Form | Size (guess) |
| --- | --- | --- |
| Floor | The existing tooling with the smallest change Part A's proposal shows necessary; `DESCRIPTION` floors; refreshed manifest | Cut 73 |
| Certification | A `certify` tier in `R-CMD-check.yaml`, started by a thin `certify.yaml` on `cert/**` with SHA-keyed, non-cancelling concurrency; build once; every job on that tarball; the site built once with its content identity; the terminal-evidence job; the final job of correction 1 | About 120 to 170 workflow lines, a 15-line expected-jobs list |
| Terminal evidence | One R script that runs the existing check functions on the evidence commit, as the accepted Section 2.3 lists them, with the path set from the accepted LDG-3463 record | About 100 lines; waits for LDG-3463 |
| Registered records | One step per existing checker; the rest by the independent reviews those records already have, listed in the qualification record | A few lines each |
| Publication | `publish.yaml`: `workflow_dispatch` on the candidate's ref, one job in the protected environment, the checks of correction 4, then the amended order: fast-forward `main`, tag, Release with tarball, qualification record and evidence, site deployment from the certified content, read-back and smoke check | About 90 to 120 lines |
| `pkgdown.yaml` | Manual site-only build; no deployment on push to `main` | Smaller than today |
| Documents | Playbook section (gate table with classes and owners, retry rule, release checklist, rehearsal checklist), qualification record template, contract sentence | Text |
| Cut-level, not kept as tooling | The independent census with its inventory and one planted omission; the rehearsal on the disposable repository | — |

Not built: per-job record script, certificate script and schema, retry
branch, publication script and harness, rehearsal driver, interface
contract, attestations.

## 3. The amendments, as approved

| # | Amended | To | Conditions the maintainer attached |
| --- | --- | --- | --- |
| 1 | D1, D7: validated certificate and per-gate records | The certification run, artifact identity, and a concise durable qualification record | Completeness as correction 1; the record and required evidence attached to the Release; Section 2.3 and the registered-record obligations in full |
| 2 | Machine enforcement of the retry | The coordinator records run, job, class, evidence and time before one native rerun | Accepted classes only; same candidate and tarball; no retry of product or test failures; a second failure blocks; ambiguous cases to the maintainer; a passing retry proves nothing about the first failure |
| 3 | S section 5 item 1: mechanical census check | Independent review at the cut | Independently enumerated inventory; reconciliation with workflow steps, playbook prerequisites and contract requirements; one deliberate omission |
| 4 | Site archive bytes | Site content identity | Complete, ordered relative paths with content hashes, on both sides, including files an uploader could drop; built once; the tarball stays byte-identical |
| 5 | Self-checking rehearsal driver | The real workflow on the disposable repository, by checklist | His list of exercises; a missing one leaves the rehearsal incomplete; the repository needs separate authorization |
| Earlier today | D9 order; publisher provenance; terminal path wording | As installed on integration `8459f56b0` | — |

**One amendment is still open: the evidence directory.** The accepted text
names `dev/release/v0.3.0/certification/terminal/` in one place (Section
2.3, "It adds files only under"). The review found no other literal use
and no check that depends on it. A version-independent location needs that
one literal replaced, for example by `dev/release_evidence/terminal/`.
Until the maintainer decides, the accepted directory is used.

## 4. Assumptions to show on hosted runs

| Assumption | Review's standing | Shown by |
| --- | --- | --- |
| A job in a protected environment starts no step before approval | Confirmed in documentation | Rehearsal |
| A dispatch on a non-default ref runs that ref's workflow file; `github.workflow_sha` is its commit | Confirmed in documentation | A scratch certification run prints the values; the rehearsal exercises a changed publisher |
| The build job's artifact survives "re-run failed jobs" with the same hash | Believed | A scratch run with a planted transient failure |
| The final job sees every job and leg through the jobs API, also for a runner that never started | To be shown; a public report says a matrix aggregate can stay green | Scratch runs with a failed, a cancelled, a skipped and a missing leg |
| The Pages policy admits the publication run's ref | Doubtful as first written: today only `main` is admitted, and the fast-forward does not change the run's ref | A one-time owner setting, exercised with a refusal in the rehearsal |

## 5. Estimate and execution

| | Assessment | After the review |
| --- | --- | --- |
| Agent hours | 32 to 54 | 40 to 62 |
| Review hours | 14 to 24 | 16 to 26 |
| Attended hours | 4 to 7 | 5 to 9 |
| Total | 50 to 85 | 61 to 97 |

The additions are the completeness check, the evidence bundle, the fuller
publication checks, and a rehearsal the review judged underpriced at 2 to
3 hours (now 5 to 8, with 2 to 3 attended).

Two sessions: the floor (Cut 73); the workflows (one combined cut,
proposal and independent cut review today or tomorrow). Documents by the
release lead. Tooling ready January 4 to 6; freeze and publication
expectations unchanged from `ws13_execution_plan.md`.
