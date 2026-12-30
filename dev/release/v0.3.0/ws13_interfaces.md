# WS13: interface contract for the parallel sessions

Role: coordination record. Release lead, 2026-12-30. **Status: draft until
the focused third review has returned; then frozen.** After freezing, a
change needs the release lead and is announced to every session.

It fixes only what two sessions must agree on. Everything else is the
owning session's to decide. Authority: the maintainer's fifth and sixth
messages of 2026-12-30 (`maintainer_decisions_2026-12-30.md`) and
`ws13_selected_architecture.md`.

## 1. Sessions, branches, files

All branches start from `integration/v0.3.0`. No session edits a file it
does not own. A needed change in another session's file is requested from
the release lead.

| Session | Branch | Owns |
| --- | --- | --- |
| A | `fix/ws137-measured-floor` | `dev/bench/v0_2_3_install_floor/`, `DESCRIPTION` |
| B1 | `tooling/ws13-b1` | `.github/workflows/R-CMD-check.yaml`, `.github/workflows/certify.yaml`, `.github/actions/`, `tools/check-readme-example.R` |
| B2 | `tooling/ws13-b2` | `tools/gate-record.R`, `tools/release-certificate.R`, `tools/release-records.R`, `tools/release-gates.csv`, `dev/release_tooling/` (fixtures, harnesses, census inventory) |
| C | `tooling/ws13-c` | `tools/publish.sh`, `.github/workflows/publish.yaml`, `.github/workflows/pkgdown.yaml`, `dev/release_tooling/publication/` |
| Release lead | `tooling/ws13` | Merges the four; pushes `cert/scratch-*` and `evidence/scratch-*`; the documents at the close |

Nobody touches `R/`, `src/`, `tests/`, `man/`, `vignettes/`, `NEWS.md`,
`inst/design/` or the register. Sessions commit on their branch and do not
push; the release lead inspects and pushes.

**Before registration of the cut** (the maintainer's sequencing exception):
only interface definitions, workflow skeletons, reusable job scaffolding,
synthetic fixtures, development harnesses, provisional evidence and
certificate structures, and non-mutating publication verification. The
independent cut review may still require changes or reject the approach.

**Witnesses first.** Each session writes the detecting witness for a
behaviour (the fixture and the refusal it must produce) before it
implements the behaviour.

## 2. Scratch runs

| Rule | Mechanism |
| --- | --- |
| A push to `cert/<name>` starts certification of that commit | `certify.yaml`, `on.push.branches: ['cert/**']` |
| Its evidence is the head of `evidence/<name>` | Resolved once at the start; its only parent must be the candidate commit |
| No duplicate ordinary run | `R-CMD-check.yaml` ignores `cert/**` and `evidence/**` pushes |
| A scratch result is not release evidence and cannot be published | The certificate carries `purpose: "development"` and `eligible_for_publication: false` whenever the ref matches `cert/scratch-*`; the publisher refuses such a certificate |
| No publication permission in certification | `certify.yaml` declares `contents: read` and `actions: read` only: no `pages`, no `id-token`, no `contents: write`, no environment |
| Content | The repository's own tree and synthetic fixtures. No private data, no licensed inputs, no local paths |

No scratch work dispatches `publish.yaml`, approves an environment,
deploys, creates a Release or a `v*` tag, or moves `main`.

## 3. Artifacts

| Artifact name | Files | Produced by | Read by |
| --- | --- | --- | --- |
| `g0-tarball` | `ledgr_<version>.tar.gz`, `g0.sha256` (one line: hash, two spaces, file name) | B1 | Every check job; C |
| `site-bundle` | `site.tar`, `site.sha256` | B1 | C |
| `gate-record-<gate>-<leg>` | `record.json` | Every job, through B2's script | B2 |
| `certificate` | `certificate.json`, `status.md` | B2 | C; the maintainer |

Every consumer recomputes the SHA-256 of what it downloaded and stops on a
difference. The hash in `site.sha256` is over `site.tar`, the archive that
is deployed.

**The declared evidence path: one authoritative location, not yet
settled.** The accepted amendment names
`dev/release/v0.3.0/certification/terminal/` (its Section 2.3, "What G9
receives"). The first draft of this contract wrote
`dev/release_evidence/terminal/` without saying that it departed from the
accepted text. A version-independent location needs the maintainer's
formal amendment of that sentence. Until he has disposed of it, sessions
read the location from one constant, `EVIDENCE_PATH`, defined once in
`tools/release-records.R` and used by the workflow, the checker, the
fixtures and the playbook text; no other file spells the directory out.
Whatever the location, the rest of Section 2.3 is unchanged: the evidence
commit's only parent is the candidate; its diff touches only that path; it
holds `clone-1/`, `clone-2/` and `manifest.csv` (path, SHA-256 for every
file); the ref is written once and retained.

## 4. The per-job record (`record.json`)

Written by `Rscript tools/gate-record.R` as the last step of every job,
with `if: always()`.

| Field | Content |
| --- | --- |
| `schema_version` | `1` |
| `gate`, `leg` | From `tools/release-gates.csv` |
| `class`, `owner` | From the same file |
| `repository`, `candidate_sha` | |
| `tarball_sha256` | The verified G0 hash; empty only for G0's own failure |
| `command` | The exact command of the gate |
| `environment` | `runner_image`, `os`, `r_version`, `packages` (name, version, source), `compiler`, `quarto`, `pandoc` where used |
| `outcome` | One of `pass`, `fail_product`, `fail_test`, `fail_infrastructure`, `unavailable`, `advisory_miss`, `authorized_exception`, `skipped_conditional` |
| `reason` | Required for the last three outcomes and for `unavailable` |
| `failure_block` | Required for every failing outcome: the smallest failing block the owning tool exposes, copied from that tool's own output file or summary (testthat's failure summary, the failing section of the `R CMD check` log, lintr's findings, a checker's refusal line), with the name of the file it was copied from. Not produced by parsing logs afterwards |
| `log_url` | The native log of the job |
| `run_id`, `run_attempt`, `job_name`, `started_at`, `duration_s` | |

The artifact of a record carries the attempt in its name
(`gate-record-<gate>-<leg>-a<attempt>`), so a rerun never overwrites the
first attempt's record. The records are the only store; the certificate
embeds them and links the native logs.

`tools/release-gates.csv`: `gate, leg, class, owner, conditional, job_name`.
It is the list G10 checks the records against.

## 5. The certificate (`certificate.json`)

| Field | Content |
| --- | --- |
| `schema_version` | `1` |
| `purpose`, `eligible_for_publication` | Section 2 |
| `repository`, `candidate_sha`, `package_version` | |
| `workflow` | Path and blob hash of `certify.yaml` at the candidate |
| `run_id`, `run_attempt` | |
| `attempts` | For each attempt: every job's name, conclusion and log URL, from the API |
| `retry` | Empty, or the transient class with who declared it and when, recorded before the rerun |
| `tarball`, `site_bundle` | Name and SHA-256 |
| `terminal_evidence` | Evidence commit, its parent, the manifest's hash, every file hash, the pin and transition blobs, both compilers, native output digests, G9's outcomes |
| `local_provenance` | What was verified locally before the push, kept apart from G9's own checks |
| `gates` | Every record of section 4 |
| `registered_records` | Each record's ID, owner, action, checker and outcome |

**Retry declaration (D8).** Before "re-run failed jobs", a commit is
pushed to `retry/<name>` (same `<name>` as `cert/<name>`), with the
candidate as its only parent, adding one file `retry.json`: `run_id`, the
failed `job_name`, `declared_class` (`runner_loss`, `network_or_mirror`,
or `native_abort` with the accepted signature it matched), `declared_by`,
`declared_at`. Its push time must precede the start of the second attempt.

**G10 writes an eligible certificate only when all of this holds:**

- every job in `tools/release-gates.csv` has a record in the attempt that
  counts for it, or is a conditional gate with a recorded reason; a job
  GitHub lists without a record is `fail_infrastructure` or `unavailable`,
  never a pass;
- every record has every required field, and no outcome is a failure or
  `unavailable`;
- the attempt number is one; or it is two, and a retry declaration exists
  that predates it, names a job that failed in the first attempt, carries
  an accepted class, and is consistent with that job's first-attempt
  record and failure block (a `fail_product` or `fail_test` record cannot
  be retried; a `native_abort` must show the accepted signature in its
  failure block);
- nothing failed in the second attempt (a repeated transient failure
  blocks), and there is no third attempt;
- both attempts ran on the same candidate commit and the same
  `g0-tarball` hash.

The certificate's `attempts` holds, for each attempt, the job list with
conclusions and log links and that attempt's records. `retry` holds the
declaration and the commit that carries it.

## 6. The floor's commands (session A to B1)

Existing argument style, unchanged: `--lib=`, `--manifest=`.

| Command | Exit | Marker on the last line |
| --- | --- | --- |
| `build_library.R --restore --lib=<dir>` | 0 restored exactly; 3 a source is unavailable; 1 anything else | `FLOOR_RESTORED`, `FLOOR_UNAVAILABLE <package> <version>` |
| `verify.R --lib=<dir>` | 0 exact; 1 a difference | `FLOOR_VERIFY_OK`, `FLOOR_VERIFY_MISMATCH <package>` |
| `run_floor_checks.R --lib= --tarball= --out=` | 0 all steps passed | As today |

`--restore` never resolves and never rewrites the manifest.

## 7. The publication script (session C)

`tools/publish.sh --run=<id> --attempt=<n> --version=<x.y.z>
--target=<owner/repo> --mode=dry-run|publish`

| Exit | Meaning |
| --- | --- |
| 0 | Complete and read back; or, in dry-run, every check passed and the requests are written |
| 10 | Refused before any write; the reason is the last line |
| 20 | Partial: something was written and something is outstanding; the record says what |

The publication record (`publication-record.json`): certificate run and
attempt, candidate, version, the provenance blob hashes it compared, the
inventory before, one entry per step with request, status, time and
result, what is outstanding, the inventory after, the read-back.

**Order inside the protected job.** GitHub holds the job until the
environment's reviewer approves; nothing in it runs earlier. So: the
maintainer reads the certificate, dispatches and approves; the script then
verifies certificate, artifacts, provenance, repository state, ruleset and
deployment eligibility against the state at that moment; only after every
check has passed does it write. There is no pre-approval stage.

Provenance set, compared by blob hash with the candidate commit before any
write: `publish.yaml`, `tools/publish.sh`, `pkgdown.yaml`, and every file
the script sources or calls.
