# WS13: a minimum-sufficient alternative

Role: proposal for the maintainer's consideration. Release lead, 2026-12-30,
revision 2. Commissioned by `maintainer_instruction_ws13_minimum.md`.
Decision 4 stays open. This binds nothing, authorizes nothing, and assumes
no amendment is accepted. All hours and line counts are guesses.

**Revision 2** follows an independent check of revision 1 (fresh Codex
session, read-only), which returned NOT SOUND. Its main findings were
right and are applied: revision 1 underpriced the work, described two
losses as "preserved", made the certificate too thin, and had the
publication steps in an order that contradicted its own risk statement.
The check and what was done with it are in section 11.

Sources: the certification synthesis ("S",
`inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md`),
the accepted amendment ("A",
`inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md`),
the playbook ("L", `inst/design/release_ci_playbook.md`), the two
workflows, the draft `ws13_tooling_proposal.md` and the reuse assessment
`ws13_tooling_simplification.md`. Read on integration `7a1f1beeb`.

## Summary

- **Most of the saving needs no amendment.** Building floor and
  certification on what exists, without the draft's extra files, saves
  about a third of the effort and gives up nothing.
- **Manual publication saves little effort.** About 8 to 15 hours on top.
  Its real gain is what the project does not own afterwards: no publication
  workflow, no publication environment, no bootstrap on `main`. Its real
  price is two guarantees that change, stated in section 4.
- **Effort:** about 55 to 88 agent hours, 23 to 38 review hours and 6 to 10
  attended hours (84 to 136 in total), against 125 to 223 for the draft.
- **Not simplified:** the single build, the measured floor, the terminal
  evidence chain, a certificate that validates its fields and refuses a
  missing result, and the hard hash check before publication.
- **First decision needed:** the route for publication (section 10). Parts
  A and B are the same under either answer.

## 1. Rule of reading

Every clause of S and A stands as written unless section 4 or 6 names it.
This document describes mechanisms; where it does not mention a clause,
the clause is kept, and the cut's census must show its owner as S requires.
That includes D5 and D6 in full, A's rows 12 to 29, the registered local
records (H1, rule 5, golden roots, Sharadar, the conditional WSL gate), the
conditional win-builder rule, the second-host portability rehearsal, T5
and T8.

## 2. Reuse inventory

"Reuse": used as it is. "Adapt": a change to an existing file. "New": a
file that does not exist today. The checker opened each file; its
correction is in the last column where it differed from revision 1.

| Component of the draft | Verdict | In the alternative | Size of the change |
| --- | --- | --- | --- |
| **A. Floor** | | | |
| Floors in `DESCRIPTION`, manifest regenerated | Adapt | The same substantive work | Edits small; re-resolving and qualifying the frozen graph is the work |
| `restore_library.R` | Adapt | A restore path in `build_library.R` that installs the committed versions from the recorded sources and never resolves | Not small: today the script resolves, rewrites its files and installs by name |
| Installed-version verifier | Reuse | `verify.R` | None |
| Floor checks | Adapt | `run_floor_checks.R` | Small: it must check the archive only, not the checkout |
| `measured-floor.yaml`, snapshot search file, separate coherence file | Drop | One floor job, called by certification and by the nightly schedule beside the existing matrix | |
| **B. Certification** | | | |
| Lint, Ubuntu, R-floor, Windows, minimal, coverage lanes | Adapt | One definition of each lane, used by ordinary CI and by certification, taking the G0 tarball | Not small: today's jobs hang on the event planner, build their own tarballs and run coverage inline |
| Debug-off leg, debug comparison, article freshness | Reuse | `tools/debug-comparison.R`, `tools/render-vignettes-gfm.R` | One matrix entry |
| README cold start | Adapt | `tools/check-readme-example.R` with an archive install | Small; `README.Rmd` is not in the archive and must come from the checkout |
| Coverage | Reuse | `tools/check-coverage.R` in its own job on the unpacked G0 source | Small |
| Site bundle | Adapt | The build steps of `pkgdown.yaml`, run once in certification | Small |
| `certify.yaml` | New | Trigger, concurrency keyed on the SHA, G0, the lanes, G9, G10 | About 150 lines |
| Per-job records | New, small | One shared script, about 40 lines, that each job runs last: gate, class, owner, SHA, tarball hash, command, environment manifest, outcome, duration | Replaces the draft's separate helpers |
| `terminal-evidence.R`, `registered-evidence.R` | One adapter | One G9 script around the existing terminal functions and record checkers | Not small; the same under every route, and it waits for LDG-3463's constructor |
| `certificate.R` and `certificate-schema.json` | One script, no schema file | G10 reads the per-job records against the gate list, checks every required field of D1 and D7, writes one JSON with a schema version, fails on anything missing | About 80 to 120 lines |
| Retry driver and `retry-policy.md` | Drop the driver | GitHub's "re-run failed jobs"; G10 records both attempts from the API, refuses a third, and refuses a second without the recorded transient class | Rule in the playbook |
| Census files and checker | One-off | The independent inventory and the set comparison S section 5 item 1 asks for, run at the cut and kept as cut evidence | Not a maintained tool |
| **C. Publication** | | | |
| `publish.yaml`, `verify-publication.R`, `rehearse-publication.R` | One script | `tools/publish.sh`, section 3C: it verifies, asks, writes and reads back; `--dry-run` is the rehearsal | About 150 to 220 lines |
| Disposable repository | Drop | See amendment 3 | |
| Protected publication environment, bootstrap, provenance of the publisher | Drop | See amendments 1 and 2 | |
| Ruleset on `main` and `v*` | Keep | One-time setting, plus write-once `evidence/**` refs | |
| Site deployment | Adapt | `pkgdown.yaml`: dispatch only, with an input for the certified bundle | Not 20 lines: cross-run download, unchanged transfer, digest check, outcome. The least certain item; see section 9 |
| Five publication record files | One | The script's log, attached to the Release | |

## 3. The architecture

**A. Floor.** As the instruction prefers. Regenerate the manifest against
the frozen `DESCRIPTION`, apply the measured floors, add the restore path,
prove it on Ubuntu with R 4.6.0 and locally on Windows. Registered
witnesses: one wrong installed version fails G3; an unavailable source is
reported as unavailable and blocks.

**B. Certification.** One run on one commit. A candidate may have more
than one certificate; publication names one by its run ID.

1. `certify.yaml` starts on a push to `cert/**` or by dispatch with the
   candidate SHA and the evidence SHA. No path filter. It refuses a
   checkout that differs from the requested SHA.
2. G0 runs `R CMD build` once, on the normal path that builds vignettes,
   records the SHA-256 and uploads the tarball.
3. Every lane downloads that tarball, verifies the hash, runs in a clean
   job and writes its record. Lanes do not cancel each other.
4. G9 verifies the terminal evidence as A section 2.3 lists it, item for
   item, and the registered records with their own checkers.
5. G10 validates every expected record and writes `certificate.json` and
   the status table with S's failure classes. A missing, skipped or
   incomplete record is a failure.
6. Optional: GitHub's artifact attestation on the tarball. It adds to the
   hash check and replaces nothing.

**Terminal evidence before the run** (A's six conditions): the two local
clones and their checks as A lists them; the complete pack screened for
local paths, credentials and private data before any push; pushed once as
`evidence/v0.3.0-<n>`, a ref the ruleset protects from update and deletion
through closeout; attached to the Release afterwards for retrieval by
hash; locally verified build facts kept apart from G9's own checks in the
certificate.

**C. Publication.** The maintainer runs one script.

`tools/publish.sh <run-id> <version>`:

1. **Verifies, changing nothing.** The run is the certification workflow of
   this repository at the candidate SHA, its last attempt succeeded and G10
   passed; the certificate names the terminal evidence; both downloaded
   artifacts match the certificate's hashes (stop on any difference);
   `main` can fast-forward; the tag does not exist, or exists at this SHA
   from an interrupted run; the live ruleset equals the recorded one. It
   records the current refs, Releases and Pages deployment.
2. **Asks.** It prints what it will do and waits for the version typed by
   hand. With `--dry-run` it stops here and writes the exact requests.
3. **Writes, in this order,** with full ref names: fast-forward `main`;
   create the tag; create the Release with tarball, certificate, evidence
   pack and curated notes; dispatch the site deployment with the bundle's
   run ID and hash, and wait for it.
4. **Reads back.** Remote refs, the Release assets' hashes, the deployment's
   SHA and the served site against the bundle; a clean install of the
   released tarball and the README example. It writes the publication
   record with the URLs and hashes for closeout.

A stop between writes is resumed by running the script again: each step
recognizes its own finished state and refuses any other.

**One-time settings (owner):** the ruleset; `ask` rules in the agent
clients for the script and for each command it issues, also under auto
mode; the agent briefs' prohibition. **Recurring per release:** read the
G10 table, run the script, about 45 to 60 minutes; a manifest refresh when
dependencies changed. **Workflow changes that S already requires:** remove
the tag-triggered full tier and the main-push site build; keep the manual
site-only dispatch.

**Where automation remains, and why:**

| Automated | Why |
| --- | --- |
| The certification run | Clean machines on two systems must all consume one build |
| Per-job records and G10 | A person reading ten job pages can miss a skipped lane or a missing field |
| The script's checks and writes in one process | The values that were verified must be the values that are written |
| The site deployment | Pages deploys only from a workflow run under the current setting |

## 4. Amendments the manual publication needs

Parts A and B need none. None below is assumed accepted.

**Amendment 1: D9, one publication workflow.**
- *Accepted:* one `workflow_dispatch` workflow, input the certification run
  ID, that after approval downloads, verifies, fast-forwards `main`,
  creates the tag, deploys the site unchanged, creates the Release and
  emits URLs and hashes (S:213-229); before any mutation it proves it is
  on the default branch, is the candidate's own publisher, and that the
  Pages policy admits its ref (S:235-254).
- *Guarantee:* the published bytes are the certified bytes; only a
  successful certificate of this candidate can be published; `main` only
  moves forward; a tag is never moved; durable copies exist; an old or
  edited publisher cannot promote a candidate.
- *Replacement:* `tools/publish.sh`, run by the maintainer from a checkout
  of the candidate.
- *Kept:* every check and every write of steps 1 to 9, in one process.
- *Changed:* the record is the script's log, not an Actions run. The
  publisher's provenance is the candidate checkout the maintainer runs it
  from; the script checks that its own file equals the candidate's blob.
  The site workflow's run is checked afterwards to have run at the
  candidate SHA.
- *Lost:* GitHub as an independent executor. A wrong local `gh` or a
  modified checkout is caught by the script's self-check and the
  read-back, not by a separate machine.
- *Residual risk:* a write succeeds and the next fails. The script resumes;
  no step repairs by rebuilding. If the site step fails, the Release is
  already complete and the site stays at the previous version until the
  step is repeated.
- *Saved:* about 5 to 10 agent hours and 3 to 5 review hours, and a
  workflow with its bootstrap that nobody exercises between releases.
- *Also amended:* the contract sentence of S section 4 ("created by the
  approved publication workflow") and the playbook's release order, green
  criteria and tag recipe, which S replaces in any case.

**Amendment 2: D10, the protected environment.**
- *Accepted:* the publication job runs in a protected environment with the
  maintainer as required reviewer, self-approval allowed; agent commands
  that approve, push a tag or create a release always ask, also under auto
  mode and allowlists; agent briefs forbid publishing without confirmation;
  the rehearsal shows the prompt stops an agent and that removing the rule
  makes the evidence fail (S:256-278, 337-341).
- *Guarantee:* "a release happens only by the maintainer's conscious act"
  (S:67-70). S calls it "process enforcement, not a security boundary".
- *Replacement:* the typed confirmation in the script; the same `ask`
  rules, extended to the script and the push to `main`; the same briefs;
  the same two prompt witnesses.
- *Lost:* the pause on GitHub's side before any write. A required reviewer
  on `github-pages` would pause only the site step, after the refs have
  moved, so it does not replace it.
- *Residual risk:* an agent session with the maintainer's token and a
  removed rule can run the script. The accepted design has the same
  exposure for a direct push (S:287-288); it has one more barrier for the
  workflow path.
- *Saved:* about 3 to 5 hours and one environment.

**Amendment 3: D11 and S section 5 item 5, verifying the ruleset.**
- *Accepted:* six outcomes verified at setup and again whenever the ruleset
  changes, against the named configuration; the live ruleset compared
  before refs are mutated, with a planted mismatch that stops (S:280-288,
  332-336).
- *Guarantee:* the protection works and has not changed unnoticed.
- *Replacement:* the ruleset whole; the live comparison and its planted
  mismatch in the script; re-verification on every change. The six
  outcomes are shown on sacrificial names placed under the same rules for
  the test, with the release actor and no bypass, and the effective rules
  on `main` and `v*` are read from the API.
- *Changed, not preserved:* the refusals are observed on test names. They
  show that the rules refuse; the API shows that the same rules target the
  real refs. Six observations on the real refs are not obtained. The two
  permitted outcomes are observed on the real refs at each publication.
- *Residual risk:* a targeting error the API reading misses.
- *Saved:* the disposable repository, about 4 to 8 hours. This amendment
  is needed under the draft too unless a disposable repository is
  authorized.

**Amendment 4: D12 and S section 5 item 8, the rehearsal.**
- *Accepted:* one complete rehearsal with the named measurements, a
  non-public publication dry run, rejection of an altered artifact, the
  prompt boundary, the bootstrap and a failing gate; it executes lookup,
  download and hash checks, records the exact mutations it would request
  or performs them on a disposable target, compares production inventories
  before and after, and fails when a measurement or a mutation record is
  missing (S:290-299, 344-353).
- *Replacement:* a real certification run on a rehearsal branch with all
  measurements; one run with a planted failing gate; `publish.sh --dry-run`
  against the rehearsal run with a foreign run, an unsuccessful run, an
  altered tarball and an altered site bundle each refused, the exact
  requests written, and the inventories compared; the two prompt
  witnesses.
- *Kept:* everything S lists except the two items below. S itself permits
  the request trace instead of real writes.
- *Lost:* the bootstrap item (nothing to bootstrap), and the approval wait
  in a protected environment (amendment 2).
- *Not exercised before first use, under this route and under the draft
  without a disposable repository:* the real writes, including the site
  deployment from a certified bundle.
- *Saved:* about 6 to 10 hours.

## 5. Side by side

| | Draft (A+B+C) | Reuse-first, no amendments | Minimum-sufficient |
| --- | --- | --- | --- |
| Source | `ws13_tooling_proposal.md` | `ws13_tooling_simplification.md`, size i | This document |
| Agent hours | 82 to 144 | 58 to 97 | 55 to 88 (A 10 to 16, B 33 to 52, C 12 to 20) |
| Review hours | 34.5 to 62.5 | 26 to 44 | 23 to 38 |
| Attended hours, one-time | 8.25 to 16.5 | 7 to 13 | 6 to 10 |
| Total | 125 to 223 | 91 to 154 | 84 to 136 |
| New workflow files | 3 | 2 | 1 |
| Workflow lines owned (354 today) | 690 to 890 | 590 to 750 | about 540 to 680 |
| Script lines added | 500 to 850 | 250 to 430 | about 350 to 500 |
| One-time owner settings | Ruleset, publication environment, Pages policy, client rules, disposable repository | The same without the repository, if amendment 3 is accepted | Ruleset, client rules |
| Attended time per release | 30 minutes planned | 30 minutes planned | 45 to 60 minutes |
| Gates and evidence | All | All | All, identical |
| Published bytes are certified bytes | Checked in a job | Checked in a job | Checked in the script and read back |
| Publication is one logged run on GitHub | Yes | Yes | No |
| Pause on GitHub's side before any write | Yes | Yes | No |
| Publisher must exist on `main` first | Yes | Yes | No |
| Real writes rehearsed before first use | Only with a disposable repository | No | No |
| Amendments | None, or 3 | 3, probably | 1 to 4, and the wording of section 6 |
| Product freeze | Part A must land before it | The same | The same |

**Forecast.** The forecast of 29 December priced none of this. Part A is
on the freeze path under every route. For parts B and C I cannot
substantiate a date: at the rate of this week's workstreams the
minimum-sufficient route is about five to eight working days of agent and
review time beside the product work, the draft about nine to fourteen.
Publication on January 11 to 12 is at risk under every route and least
under this one. I will price it in the forecast update once you choose.

## 6. The eight and the 25 terminal identity paths

- A names "the eight approved paths" twice (lines 175 and 185). Its text is
  draft revision 2 of 28 December, accepted verbatim on 29 December.
- The register's LDG-3463 records the maintainer's widening of the review
  scope, the same day, "from eight to all 25 identity paths observed in the
  LDG-3462 diagnostic run". The rehearsal on the Cut 64 candidate observed
  the same 25 (`identity_rehearsal_cut64.md`). Their attribution is the
  work of LDG-3463 and is open; LDG-3463 is pending.

**Proposed reconciliation.** The accepted LDG-3463 transition record is the
only authority for the path set. In A, both places read "the paths
approved in the accepted LDG-3463 transition record" instead of a count.
The same set, taken from the record and nowhere else, feeds the
constructor's refusals (a missing edit, an additional edit, an
out-of-scope path, a wrong old value, an altered value outside the set)
and G9's refusal witnesses. Whole-payload equality stays. The record keeps
its own independent review and the maintainer's acceptance (condition 6).

## 7. Where simplifying would be a false economy

1. **The single build.** Every later hash rests on it.
2. **G3 with exact restore and the verifier.**
3. **The terminal evidence chain,** every item of A section 2.3, with
   LDG-3463 accepted separately.
4. **A certificate that validates its fields.** Revision 1 reduced G10 to
   GitHub's job results; the check showed that this drops most of D1 and
   D7. A matrix result does not even name its legs.
5. **The hard hash check, and verifying and writing in one process.**
   Revision 1 had the script print commands for the maintainer to type.
6. **The planted failures,** each run once at the cut.
7. **The ruleset.**
8. **No rebuild as recovery.** Revision 1 offered the old site build as a
   fallback; that would publish bytes no certificate covers.

## 8. Recommendation

1. Take the reuse-first form of parts A and B under every route. It needs
   no amendment and carries most of the saving.
2. For publication, choose by what you want to own, not by hours: the
   script route if a publisher you can read from top to bottom and run
   with `--dry-run` matters more than GitHub's pause and its run log; the
   thin workflow otherwise. I recommend the script route for v0.3.0. It
   fits your stated preference, S already calls the approval "process
   enforcement", and the script is also the rehearsal, so there is one
   implementation instead of two.
3. Start part A first. It changes `DESCRIPTION` and must be qualified
   before the freeze.

## 9. Not verified

- **GitHub behaviour,** from general knowledge of two models and no test:
  same-repository reuse of workflow definitions runs the caller's commit;
  artifacts of successful jobs are believed to survive "re-run failed
  jobs"; cross-run artifact download needs the run ID and read permission;
  attestations work for public repositories; rulesets and their API are
  available on the free plan, and effective rules include inherited rules
  and bypass actors.
- **Doubtful:** that the ordinary Pages upload action preserves the bytes
  of a bundle it did not build. The certified inner archive has to be
  transferred unchanged and checked; if that cannot be done, the site
  digest must be defined over the file tree, which would be a fifth
  amendment. This is the least certain technical item.
- **The live settings:** Pages policy, existing rulesets and bypasses,
  client prompt rules, token scopes.
- **The hours.** Revision 1's were too low by about a third; the checker
  names G9 and G10 and the site handoff as the items most likely still
  underestimated.

## 10. Decisions for the maintainer

1. Publication by the script (amendments 1, 2 and 4) or by a thin
   protected workflow (none of the three).
2. Amendment 3, or authorization of a disposable repository later.
3. The path wording of section 6.
4. Whether part A may go through the normal process now (brief,
   independent cut review, registration), ahead of B and C.

## 11. The independent check of revision 1

Verdict NOT SOUND, five required corrections. Disposition:

| Required correction | Done in revision 2 |
| --- | --- |
| Restore the full terminal chain, screening, retention, G9 and G10 bindings, publisher refusals; make the LDG-3463 record authoritative for every path check | Sections 3B, 3C and 6. A section 2.3 is kept item for item, not restated |
| Specify gate, certificate, retry and stop contracts; restore census independence, nightly G3, complete G11, conditional CRAN evidence | Section 1 keeps every unnamed clause as written; per-job records, the G10 script and the retry rule in section 2; the census as S section 5 item 1 |
| Rewrite each amendment against the full accepted text; keep a mechanical path or state what is given up | Section 4: kept, changed and lost are separate; the script verifies and writes in one process |
| Exact site transfer, release verification, partial-write recovery, real rehearsal controls; remove the rebuild fallback; say what the probes prove | Sections 3C, 4 (amendments 3 and 4), 7 item 8, 9 |
| Reprice and substantiate the forecast; name the live assumptions | Sections 5 and 9. The forecast is stated as not substantiated |

Not adopted from the check: its reading that every clause the document
does not restate is weakened. Section 1 answers that with a rule instead
of a restatement, to keep this assessment proportionate.
