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

The terminal evidence lives in the evidence commit under
`dev/release_evidence/terminal/`, with `manifest.csv` (path, SHA-256) for
every file. That directory is the declared evidence path.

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
| `run_id`, `run_attempt`, `job_name`, `started_at`, `duration_s` | |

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

G10 fails, and writes no eligible certificate, when a listed job has no
record, a record lacks a required field, an outcome is a failure or
`unavailable`, a rerun has no declared class, or the attempt number
exceeds two.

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

Provenance set, compared by blob hash with the candidate commit before any
write: `publish.yaml`, `tools/publish.sh`, `pkgdown.yaml`, and every file
the script sources or calls.
