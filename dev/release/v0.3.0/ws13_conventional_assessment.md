# WS13 against established R practice: a bounded reassessment

Role: proposal for the maintainer's consideration. Release lead, 2026-12-30.
Answers `maintainer_instruction_ws13_prior_art.md`. It binds nothing and
assumes no amendment is accepted. Hours are guesses. **Decided by the
maintainer on 2026-12-30 (eighth message): direction and all five
amendments approved with conditions; his message governs where this text
differs.** **Not yet
independently checked:** the focused third review takes this document as
its subject at the gate hand-back, with your three earlier points.

## Answer

- **Most of the custom software can go.** What remains custom is about 100
  lines of R for the terminal evidence and a few lines of shell. Everything
  else is YAML over tools that exist, GitHub's own records, and one
  checklist.
- **Effort: about 50 to 85 hours once, against 123 to 216.** Per release
  about 2 to 4 agent hours and 30 to 60 minutes of your time. Upkeep about
  2 to 5 agent hours per cycle.
- **Your four guarantees are kept:** one build; the verified artifact is
  what is published; protected approval before any write; one concise
  qualification record.
- **The price is five amendments** (section 4). Each replaces machine
  enforcement of an administrative rule by GitHub's native record plus a
  recorded human judgement. No product gate, floor, platform, review or
  evidence requirement changes.
- **Tooling readiness: January 3 to 5.** Freeze unchanged. Publication
  objective of January 11 to 12 kept, with more margin.

## 1. What the prior art does

Read today: dplyr's check workflow and its 1.2.0 release checklist, the
ggplot2 and recipes checklists, r-lib/actions issue 755, the release
chapter of "R Packages".

| Practice there | In ledgr's accepted design |
| --- | --- |
| One workflow of standard `r-lib/actions` steps over an OS and R matrix; no custom scripts | The same base, plus records, certificate, adapters and a publisher |
| No aggregate job, no certificate; "green" is the run page | A validated JSON certificate |
| No retry mechanism. r-lib's maintainer on a retry option: "If the check workflow only succeeds after a bunch of tries, that just means that it is broken, no?" | A machine-enforced retry protocol |
| Release by a checklist issue (`usethis::use_release_issue()`): a person runs named commands and ticks them off | A publication script, a rehearsal driver, a record format |
| The tarball is rebuilt at submission (`devtools::submit_cran()`) | One build, published unchanged. **ledgr asks more here, deliberately, and it is cheap** |

ledgr's real additions over that practice are four: the artifact is built
once and published unchanged; publication needs a protected approval;
local qualification evidence (timing, private data, the terminal fixture)
has to be tied to the candidate; and the measured floor. The rest of the
accepted design is machinery for proving that procedures were followed.

## 2. Component by component

Order of preference as instructed: existing ledgr, R tooling, native
GitHub, a documented procedure, custom code.

| Component of the selected design | Failure it prevents | Already addressed by | Verdict |
| --- | --- | --- | --- |
| Restore path in `build_library.R` | Installing other versions than the measured floor | The existing script installs from one dated package snapshot, and `verify.R` fails on any difference from the committed manifest | **Eliminate.** Existing ledgr tooling |
| Separate check definitions for certification | Checks differing between CI and certification | The existing workflow's tier planner | **Existing:** a `certify` tier of `R-CMD-check.yaml`, started by a thin `certify.yaml` on `cert/**`; build once, every job checks that tarball |
| Per-job record script, gate list, record artifacts | A lane missing or failing unnoticed | GitHub's run: every job's conclusion, log and attempt | **Eliminate.** Each job uploads its `sessionInfo()` output; nothing else |
| Certificate script with field validation | A missing result read as success | A last job that needs every other job and fails unless each succeeded (one native expression over `needs`) | **Native.** A matrix leg that fails or is lost fails its job |
| Machine-readable certificate | Not knowing which bytes were certified | GitHub's artifact attestation (`actions/attest`): a signed statement binding the tarball's digest to this repository, workflow run and commit, checked with `gh attestation verify` | **Native,** plus the tarball's SHA-256 in the run summary |
| Failure classes and smallest failing block in a record | Misdiagnosis | testthat, `R CMD check` and lintr print them into the job log, as today | **Eliminate.** Diagnosis is read from the native log |
| Retry branch, declaration commit, chronology checks | Passing by repetition | See section 3 | **Procedure** |
| Registered-record adapter | A stale or missing local record | The existing checkers, and the independent review each record already gets | **Procedure,** plus one job step per checker that exists |
| Terminal evidence check (hosted) | A forged or mistaken local terminal record | Nothing native. The fixture's own check functions exist | **Custom, kept:** about 100 lines of R calling the existing functions on the evidence commit |
| Census checker with planted omissions | A gate lost in the move | The independent cut review | **Procedure:** the review compares the old steps with the new table |
| Publication script, harness, record format, exit codes | Publishing unverified or wrong bytes | `gh attestation verify`, `sha256sum -c`, git's refusal of a non-fast-forward, the ruleset, `gh release create --verify-tag` | **Native:** about 60 lines of plain steps in `publish.yaml` |
| Provenance comparison of publisher files | An old or edited publisher promoting the candidate | Dispatching `publish.yaml` on the candidate's own ref | **Native,** if GitHub runs the selected ref's workflow file (to be shown in the first rehearsal run; section 6) |
| Rehearsal driver | An untried release path | The real workflow, run once on the disposable repository, and a `dry_run` input | **Procedure** with a checklist |
| Publication record | Not knowing what was written | The publication run's log and the Release page | **Eliminate** |
| Ruleset, protected environment, client prompt rules | Accidental or unapproved publication | GitHub settings | **Keep** (settings, no code) |
| Live ruleset comparison | A silently changed protection | Three lines: fetch the ruleset, compare with the committed JSON | **Keep** |
| Interface contract between four sessions | — | Not needed: two sessions with separate files | **Eliminate** |

## 3. Retry

**Proposed procedure.** A job fails. The coordinator reads the native log.
If, and only if, the failure is one of the accepted transient classes
(runner loss; network or mirror failure; the accepted native-abort
signature), the coordinator writes one entry into the release's
qualification record before doing anything else: run, job, the lines of
the log that show the class, the class, the time. Then "re-run failed
jobs", once. GitHub keeps both attempts with their logs. The build job is
not rerun, so both attempts check the same tarball; the summary job prints
the commit and the tarball hash in each attempt. A failure in the second
attempt ends that certification; the next step is a diagnosis, not a third
attempt. A product or test failure is never rerun.

**Does this need an amendment?** D8 as written does not ask for machine
enforcement: "One retry, in a new clean job on the same candidate, only
for a declared transient class ... Both attempts are recorded." The
procedure meets those words. It departs from two later texts: the
selected architecture's G10 rules, which are mine, and one phrase of your
fifth message ("including preservation and binding of both attempts"),
which the record's entry and GitHub's attempt history satisfy by reference
and not by a computed binding. I read it as needing your confirmation, not
a change to D8. It is amendment 2 below so that it is explicit.

## 4. Amendments this needs

| # | Accepted text | Proposed | What changes in practice | Residual risk |
| --- | --- | --- | --- | --- |
| 1 | D1 and D7: a certificate that records every gate's ID, class, outcome and owner, job IDs, each job's environment manifest, evidence hashes; per-gate summaries with failure class and smallest failing block | The certificate is the certification run on GitHub, the tarball's attestation, and a one-page qualification record that names commit, version, tarball hash, run and attempt, the local evidence with hashes and its independent checks, and your acceptance. Each job uploads its `sessionInfo()` | No JSON to validate. Classes and owners live in the playbook's gate table. A failure is classified by a person from the native log | A conditional skip misread. Bounded: the summary job accepts only success, so a skip must be an explicit, named exception in the workflow |
| 2 | Your fifth message, section 1, on retry binding; the architecture's G10 retry rules | The procedure of section 3 | Eligibility is a recorded judgement, not a computed check | A coordinator misclassifies a product defect as transient and it passes on the rerun. A successful retry does not show that the first failure was transient. The record keeps the first failure and its classification open to review; ambiguous cases go to the maintainer |
| 3 | S section 5 item 1: a census "checked mechanically", with an independently enumerated inventory | The independent cut review of the tooling cut checks the table of old steps against new owners | A reviewer's comparison instead of a script | A step overlooked by both drafter and reviewer |
| 4 | D9 step 7 and D1: the site bundle's SHA-256; "re-uploads the verified site bundle ... and deploys it unchanged" | The site is built once in certification; publication deploys that artifact's files without rebuilding; identity is a hash over the sorted list of file hashes, computed on both sides | Content identity instead of archive-byte identity (GitHub's Pages upload re-packs files) | None I can name for the content. This was the least certain item of the previous design and it disappears |
| 5 | D12 and S section 5 item 8: a rehearsal that asserts inventories and fails on a missing measurement; items 2 and 3 as registered detecting evidence | One execution of the real publication workflow on the disposable repository, with an altered tarball and a foreign run each refused once, timings noted from the run pages, recorded on a checklist | A checklist instead of a self-checking driver | A rehearsal step skipped by oversight |

Not amended, and kept in full: D2 (one build); D4 and G3 (the measured
floor, exact, with the verifier); every gate of D3 as amended, including
debug off, the floor leg, Windows, minimal dependencies with the
visible-library check, coverage in its own job; D5 and D6; D9's mutations
in your amended order inside a protected environment; D10; D11 with its six
outcomes; the accepted terminal evidence section with its six conditions
and LDG-3463's separate acceptance; your amendments of today.

**One point where I recommend against simplifying:** the hosted check of
the terminal evidence. It could become an independent review like every
other local record, but it guards the product's economic identity, the
accepted text is yours of yesterday with six conditions, and it costs
about 100 lines.

## 5. What a release then consists of

- **Files:** `R-CMD-check.yaml` with a `certify` tier (about 80 to 120 more
  lines); `certify.yaml` (about 15 lines); `publish.yaml` (about 60);
  `pkgdown.yaml` reduced to a manual site-only build; one R script for the
  terminal evidence (about 100 lines); the floor tooling as it is; a
  playbook section with the gate table, the retry rule and the release
  checklist; a qualification record template.
- **A release:** terminal clones and evidence commit; push to `cert/vX.Y.Z`;
  one run; the coordinator fills the qualification record; you read it and
  the run page; you dispatch `publish.yaml` on that ref and approve; the
  job verifies the attestation, the hashes, the ruleset and the refs, then
  fast-forwards `main`, creates the tag and the Release, deploys the site
  and reads back; you tick the checklist.

| | Selected design | This proposal |
| --- | --- | --- |
| One-time: agent / review / attended | 80–139 / 34.5–59.5 / 8.75–17 | 32–54 / 14–24 / 4–7 |
| One-time total | 123–216 h | 50–85 h |
| New workflow lines (354 today) | about 250–400 | about 160–200 |
| New script lines | about 400–600 | about 100–130 |
| Per release: agent / review / attended | 3–6 h / 1–3 h / 45–90 min | 2–4 h / 1–2 h / 30–60 min |
| Upkeep per cycle | 4–10 h | 2–5 h |
| Parallel sessions | Four | Two: the floor; the workflows. Documents by the release lead |
| Tooling ready | January 6–7 (earliest 4) | January 3–5 |
| Disposable-repository rehearsal | 8–14 h, 2–4 h attended | About 2–3 h, 1 h attended |

Product freeze is unaffected either way; Part A stays on its path and
gets smaller (no restore path). Publication on January 11 to 12 stays the
objective, with about three days of margin on the tooling side instead of
none.

## 6. Assumptions to show early, on hosted scratch runs

1. A workflow dispatched on a non-default ref runs that ref's copy of the
   file. GitHub's documentation says the file must exist on the default
   branch; I could not confirm from it which copy runs. If it is the
   default branch's copy, provenance needs one blob comparison step.
2. A job in an environment with a required reviewer does not start before
   approval. The documentation says it "must follow any protection rules
   for the environment before running".
3. `actions/attest` and `gh attestation verify -R` work for this public
   repository, and the verification can be restricted to the certification
   workflow.
4. Artifacts of the build job survive "re-run failed jobs".
5. The Pages environment admits the ref the publication runs on, or the
   deployment step runs after the fast-forward on `main`.

## 7. Decisions for the maintainer

1. Adopt this direction in place of the selected design: yes, no, or in
   part.
2. Amendments 1 to 5, each: accept, change or reject.
3. Whether the hosted terminal-evidence check stays (my recommendation) or
   becomes an independent review.
4. Whether the focused third review should take this document as its
   subject (my recommendation), or be dropped as no longer applicable.
