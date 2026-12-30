<!--
Status (release lead, 2026-12-30, 12:05): DRAFT cut proposal for Part A of WS13 (the measured floor),
authorized by the maintainer on 2026-12-30 to proceed through the normal process.
Drafted by a fresh Codex session, read-only (11:57 to 12:02). Read in full by the release lead.
Not yet reviewed: the independent cut review by a non-drafter is running. Binds nothing until accepted.
In this text "M4/" abbreviates dev/bench/v0_2_3_install_floor/.
Its finding on the restore path settles correction 2 of the focused WS13 review: the existing builder
needs one read-only restore mode; the verifier and the check runner are reused as written.
-->

# Draft · Cut 73 · Measured dependency floor for ledgr 0.3.0

This proposal binds nothing. The findings come from a read-only inspection. No files were changed and no qualification was run.

## 1. Summary

Refresh the hard and check-only dependency graph and declare the measured hard floors in `DESCRIPTION`.  
Researchers gain a known-working install at the declared minimum versions.  
Keep two tickets in WS137. LDG-3469 delivers the floors and exact restore, then LDG-3470 proves them.  
The tooling change is one mode in the existing builder, with no second installer or workflow.  
Measure first on Cut 64, then integrate the floors and qualify the settled candidate before product freeze.  
Decide the package floors, whether to keep R 4.6.0, and where to run the Ubuntu proof.

## 2. Measured inputs

`M4/` below means `dev/bench/v0_2_3_install_floor/`. **S** is `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md`. **A** is `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md`.

- **Authority.** The Fifth message §§1 and 5 calls for reuse, exact restoration, both platforms, both failure witnesses, and integrated qualification before freeze. The Eighth message §1 makes reuse conditional on meeting the requirements. S D4 and §5 item 4 require exact versions and sources, a mismatch failure, and a blocking unavailable result. A row 18, procedure steps 1–3 and 6, and T6 specify Ubuntu R 4.6.0, the plain check, the README check, the `check_only` set and local Windows proof. `maintainer_decisions_2026-12-30.md:376–402,510–531,841–849`; S `:125–142,319–331`; A `:190–193,365–372,405–409`.
- **Trees.** Cut 64 at `1c07054f8` and integration at `8459f56b0` have byte-identical `DESCRIPTION` files. Both declare R 4.6.0, collapse 2.1.8 and duckdb 2.0.0, with six unversioned hard dependencies. `yyjsonr` is absent from both. The six old proposed floors are still unapplied. `DESCRIPTION:17–55`; `M4/proposed_description_floors.md:3–40`.
- **Historical manifest.** The 2026-10-24 Posit snapshot pins 108 packages, including 90 `check_only` and the stale `yyjsonr` import at line 9. `coherence.csv` records 216 satisfied constraints. The snapshot search found that 2026-10-23 fails on DuckDB. The old proof was Windows R 4.6.1 and used the retired fast profile. `M4/manifest.csv:1–19,20–109`; `M4/coherence.csv:2–217`; `M4/snapshot_search.csv:2–7`; `M4/find_snapshot.R:25–39,85–110`; `M4/closeout.md:9–46,75–97`.
- **Builder.** It reads the dated source index, resolves the hard and Suggests closures from `DESCRIPTION`, computes URLs and rewrites the manifest and coherence CSV. It then installs by package name from that snapshot, prefers matching Windows binaries where usable, and checks for missing or different versions against the graph it just generated. `--manifest` is an output path. `M4/build_library.R:30–45,56–93,127–191`.
- **Verifier and restore verdict.** `verify.R` reads the supplied manifest and checks the named library for missing, wrong-version or extra packages, allowing ledgr itself. It checks versions and membership only. The conventional assessment’s first row is therefore only partly right. A scratch builder run followed by verification against the committed CSV detects version drift, but the builder never consumes the committed `source_url` values and a failed fetch can end as a generic missing installation. Passing the committed CSV to the builder overwrites it. D4 needs a read-only input mode that fetches those exact URLs and reports unavailable separately. `M4/verify.R:19–53`; `M4/build_library.R:129–191`; `ws13_conventional_assessment.md:51–58`.
- **Checks now.** Since LDG-3462 the runner probes the child library paths, installs ledgr from the checkout, checks the supplied tarball with `R CMD check --no-manual --no-build-vignettes`, then runs the README cold start. The earlier 35.5-minute check proves runner wiring on a provisional library. The old gut changes the expected version in a copied manifest. The ordinary CI R-floor leg uses current dependencies. `M4/run_floor_checks.R:41–75,89–117`; `tools/check-readme-example.R:17–55,57–104`; `dev/audit/ws134/floor_witness/README.md:3–22`; `M4/gut_verify.R:22–42`; `.github/workflows/R-CMD-check.yaml:89–99,175–197`.

## 3. Scope by ticket

| Ticket | Tracked files and smallest change |
| --- | --- |
| **LDG-3469** | Edit `DESCRIPTION`, `M4/manifest.csv`, `M4/coherence.csv` and `M4/build_library.R`. Add `M4/cut73_snapshot_search.csv`. Recompute the complete closure, including all declared Suggests and their hard closure. Commit the resolver’s five-column manifest with exact source URLs. Record platform install types in run evidence. |
| **LDG-3469 restore** | Add `--restore` to `build_library.R`. Read the committed manifest, require a clean library, and download only the named archives into scratch. Check each archive’s package and version. Reuse library setup and dependency ordering over the pinned archives, then use the existing R installer. A missing source reports `FLOOR_UNAVAILABLE` with package, version and URL and exits nonzero before installation. Record a compile failure separately. |
| **LDG-3470** | Add `M4/cut73_qualification.md` with the commands, results, log references and final floor rationale. Reuse `find_snapshot.R`, `verify.R`, `run_floor_checks.R` and `tools/check-readme-example.R` as written. Keep the historical M4 checks and closeout as evidence of their original run. |
| **Governance** | Edit `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` after acceptance and at close. Retain the accepted proposal as `dev/release/v0.3.0/cut73_proposal.md`. Use `cut73_review.md` beside it and `M4/cut73_close_review.md` if the respective review has findings. |

Keep both assigned tickets. The second can independently falsify the first against committed inputs. A third ticket would split one qualification claim across more handoffs.

## 4. Out of scope

Hosted and nightly G3 belong to Part B. Workflow edits and changes under `R/`, `src/` or `tests/` are excluded. If a raised floor requires a product or test change, stop and return the smallest reproducer and the floor decision to the maintainer before editing. Keep the existing test expectations.

The intended product change is the supported dependency range. Archive and commit identity change. Installed `DESCRIPTION` also feeds worker bootstrap identity, so use one build consistently across workers. No change to durable product identity or stored format is expected. `R/parallel-workers.R:291–310`.

## 5. Witnesses

Proposed restore invocation, using absolute paths and the target R installation’s `Rscript`:

```text
Rscript --vanilla "<floor-dir>/build_library.R" --restore "--manifest=<floor-dir>/manifest.csv" "--lib=<empty-lib>"
Rscript --vanilla "<floor-dir>/verify.R" "--manifest=<floor-dir>/manifest.csv" "--lib=<empty-lib>"
Rscript --vanilla "<floor-dir>/run_floor_checks.R" "--root=<checkout>" "--tarball=<archive>" "--lib=<restored-lib>" "--out=<fresh-logs>"
```

Use a clean checkout without a checkout-local `lib/`. Set `LEDGR_INTERNAL_DEBUG=1` before loading ledgr. Record the candidate SHA, manifest and archive SHA-256, source URLs, visible libraries, OS, R, compiler, system libraries, relevant build tools, collation probe, commands, exits and clocks. Keep the raw logs in the release evidence bundle under `cut73/<candidate-sha>/` and the cited excerpts and bundle reference in `M4/cut73_qualification.md`.

| Witness | Run | Required evidence and record |
| --- | --- | --- |
| Exact Ubuntu restore | On Ubuntu R **4.6.0**, run restore and verify against the committed manifest in a fresh library. | Exit 0, `VERIFY_OK`, source fetch and install log, exact inventory, unchanged manifest digest. Record under `ubuntu/restore`. |
| One wrong installed version | Copy the restored library, install cpp11 0.5.4 in the copy if the refreshed pin is 0.5.5, and verify against the unchanged committed manifest. Use an explicitly recorded alternate version if that pin changes. | Exit 1, `VERIFY_FAIL differences=1`, and the one expected-versus-installed row. Record under `ubuntu/wrong-version`. |
| One unavailable source | In a scratch manifest, make one recorded URL return a controlled 404. Keep that package and version available in the dated index so a fallback could succeed. Run restore in a fresh library. | Nonzero exit, `FLOOR_UNAVAILABLE` naming the row and URL, no alternate fetch or installed replacement, and checks blocked. Record under `ubuntu/unavailable`. |
| Plain check and README | Run the existing runner on the verified Ubuntu library and the integrated candidate archive. Use the manifest’s `check_only` set. | Four successful steps, `FLOOR_CHECKS_OK`, native `R CMD check` status and test result, and `README example check passed.` Keep the CSV, runner and step logs under `ubuntu/checks`. |
| Local Windows proof | On Windows R 4.6.1 with Rtools, restore and verify the same manifest in a clean library, then run the same checks on the same archive. | `VERIFY_OK`, `FLOOR_CHECKS_OK`, native check and README results, and Windows toolchain and library record under `windows/`. |

## 6. Sequencing against the freeze

1. After the brief, independent cut review, acceptance and registration, measure on Cut 64 at `1c07054f8`. Use `find_snapshot.R` and `build_library.R --resolve-only` with scratch outputs. Start with the historical snapshot and recheck the predecessor, exact closure and all constraints.
2. **Cut 65:** checked the implementation diff `1c07054f8..0fda17a10`. It changes R, tests, help and contracts, with no dependency metadata changes. Added calls use declared rlang, tibble, DBI and dplyr. **WS136:** checked the accepted file list, which covers presentation R files, tests, help, contract and gallery replay. Implementation diff **source not found** on `fix/ws136-run-presentation` or in its worktree. **Lint:** the accepted scope is layout and specified mechanical token changes. Final file list **source not found** in the release records or local refs. None of the reviewed scope calls for a dependency change. `cut72_proposal.md:589–611`; `lint_cleanup_proposal.md:25–49`; `maintainer_decisions_2026-12-29.md:885–916`.
3. After Cut 65, WS136 and lint are integrated, check the actual diffs and confirm the graph once against settled `DESCRIPTION`, including the proposed floors. A new dependency, constraint or tool requirement reopens measurement. Integrate `DESCRIPTION`, the manifest and restore tooling before building the definitive integrated qualification archive.
4. Qualify that SHA and archive on both platforms, complete the independent close and obtain maintainer acceptance before freeze. A later dependency change invalidates this evidence. The forecast places integrated qualification around January 2 and expects freeze January 6–7. The actual disposition governs. `forecast_2026-12-30.md:34–58`.

## 7. Machine needs

| Run | Booking guess |
| --- | --- |
| Cut 64 snapshot search and closure | 5–15 minutes of index work. A trial check, if needed, takes a shared slot. |
| Final Ubuntu and Windows checks | 35–60 minutes per check. Ubuntu uses local WSL. Windows uses native R and Rtools. Allow 1–3 additional hours per cold source restore as a planning guess, chiefly for compiled packages. |
| Failure witnesses | About 10–20 minutes with the Ubuntu library and scratch copies ready. |

Provision R 4.6.0, the compiler, system headers and a collation locale that sorts differently from C in WSL. Neither proposed run needs a container. Book restores, builds and checks outside the current exclusive reservation, Cut 43 timing, A/A windows and campaign nights. Use the shared machine queue. `forecast_2026-12-30.md:38–50,95–103`; `coordination.md:272–289`; `M4/closeout.md:75–86`.

## 8. Review

- **Independent cut review before registration.** A reviewer who did not draft this checks ownership of D4, S §5 item 4 and A row 18 first, then challenges the grouping, restore gap and freeze order. The maintainer writes the operative brief and names its mode.
- **Independent Type 1 close after LDG-3470.** Independently identify the right candidate, manifest and sources. Check the floor rationale, isolation, archive binding, both positive runs, both refusals and scope. A design concern returns `NEEDS_TYPE_2`. Send a third correction to the maintainer. Record verdicts, dispositions and review ratios without using ratios as a gate. `inst/design/rfc_cycle.md:267–334,354–387`.

## 9. Effort

| Role | Guess and basis |
| --- | --- |
| Agent | **10–18 h.** Graph refresh, small restore change, two platforms and two failure witnesses. |
| Independent review | **4.5–8.5 h.** Cut review and Type 1 close, including source and witness checks. |
| Attended maintainer | **1–2 h.** Briefs, floor and venue decisions, acceptance and close. |

These are the Part A estimates in `ws13_selected_architecture.md:217–230` and `ws13_tooling_sizing.md:82–91`. Machine bookings are elapsed time.

## 10. Decisions for the maintainer

1. **Package floors.** Adopt the table’s six new floors if the refreshed graph qualifies, or commission a lower-version measurement to preserve wider compatibility at the cost of more runs and possible freeze delay.
2. **R floor.** Keep R 4.6.0, or amend row 18 and raise it to 4.6.1 if 4.6.0 cannot qualify, which would drop support for 4.6.0.
3. **Ubuntu venue.** Use local WSL in a booked slot, or use a pinned Ubuntu container on an available host if WSL cannot provide the toolchain, which adds image setup but keeps the proof independent of hosted G3.

| Package | Floor today | Measured floor proposed for confirmation | Basis |
| --- | --- | --- | --- |
| codetools | None | 0.2-20 | M4 snapshot and April snapshot agree. |
| DBI | None | 1.3.0 | M4 snapshot and April snapshot agree. |
| digest | None | 0.6.39 | M4 snapshot and April snapshot agree. |
| rlang | None | 1.3.0 | M4 tested 1.3.0. The earlier 1.2.0 environment was untested. |
| tibble | None | 3.3.1 | M4 snapshot and April snapshot agree. |
| cpp11 | None | 0.5.5 | M4 compiled against 0.5.5. The earlier 0.5.4 environment was untested. |
| collapse | 2.1.8 | 2.1.8 | Existing floor met by the snapshot. |
| duckdb | 2.0.0 | 2.0.0 | Existing floor sets the historical snapshot date. |

These are historical M4 results, pending Cut 73 confirmation. They establish sufficiency on that graph. `DESCRIPTION:17–30`; `M4/proposed_description_floors.md:28–59`.

## 11. Proposed register text

Insert under the existing keys after acceptance. Replace the bracketed fields with the actual decisions and review records. Shape follows Cut 71, WS134 and LDG-3462.

```yaml
cuts:
  - id: 73
    name: "Measure and qualify the dependency floor"
    cut: "<registration date>"
    status: "open"
    workstreams: [137]
    accepted: "<maintainer acceptance and proposal pointer>"
    cut_review: "<independent verdict and dispositions>"
    authority: "WS13 Part A, T6. S D4 and section 5 item 4, A row 18 and procedure step 6."
    sequencing: "LDG-3469 then LDG-3470. Measure on Cut 64, confirm the settled graph, integrate and qualify before product freeze."
    identity: "Dependency support and archive identity change. No intended durable identity or stored-format change."
workstreams:
  - id: 137
    name: "Measured dependency floor"
    cut: 73
    status: "pending"
    requires_review_acceptance: true
    review: {mode: "Type 1", point: "After LDG-3470, before product freeze", reason: "Verify the settled floor inputs, exact restore, both platforms and both blocking witnesses."}
tickets:
  - id: "LDG-3469"
    title: "Refresh hard floors, manifest and exact restore"
    workstream: 137
    status: "pending"
    priority: "P1"
    effort: "M"
    dependencies: ["LDG-3462"]
    scope: "T6 metadata and existing M4 builder."
    acceptance:
      - "Settled DESCRIPTION has measured hard floors and a coherent exact manifest including check-only dependencies and source URLs."
      - "Restore reads the committed manifest into a clean library and blocks when a recorded source is unavailable."
  - id: "LDG-3470"
    title: "Qualify the measured floor on Ubuntu and Windows"
    workstream: 137
    status: "pending"
    priority: "P1"
    effort: "M"
    dependencies: ["LDG-3469"]
    scope: "Integrated archive qualification and the two D4 failure witnesses."
    acceptance:
      - "Ubuntu R 4.6.0 and local Windows verify the same manifest and pass the plain check and README cold start on the integrated archive."
      - "One wrong installed version fails verification and one unavailable source blocks without substitution. Both outcomes are recorded."
```
## 12. Amendments after the independent cut review

The cut review (`cut73_review.md`: Type 1 PASS_AFTER_PATCHES, Type 2
PASS_AFTER_PATCHES) required three patches and advised five. All are
applied here. Where this section and the text above differ, this section
governs.

**Required**

1. **The runner tests the checkout, not the archive.** `run_floor_checks.R`
   and `tools/check-readme-example.R` install ledgr from `--root`; only the
   `R CMD check` step uses the tarball. So in this cut: the qualification
   runs from a clean checkout whose HEAD is the archive's source commit,
   and the record states that commit, the archive's SHA-256 and their
   correspondence. Making both scripts install from the archive belongs to
   the certification cut (`ws13_design.md`, correction 3), not to this one.
   LDG-3470's first acceptance line gains "at the archive's source commit".
2. **Which candidate the evidence covers.** This cut's evidence discharges
   T6: the floors, the manifest and the restore are shown to work on the
   integrated tree before the freeze. It is not the final candidate's
   proof. The procedure's step 6 (the local Windows floor proof) is run
   again on the final candidate, and G3 of the certification run covers
   Ubuntu there. A later change to `DESCRIPTION` or to a dependency
   invalidates this cut's evidence.
3. **A decision that was missing** (decision 4 below), and one fact for
   decision 2: `build_library.R:37` hardcodes `r_floor <- "4.6.0"`, so a
   changed R floor is also a change to that line.

**Advised, applied**

4. **Why a restore mode at all.** A scratch builder run, a comparison with
   the committed manifest and `verify.R` would already fail on any version
   difference and cannot substitute current versions, because the
   repository is fixed to the snapshot; LDG-3462 used that route. The
   restore mode is needed for two accepted sentences: D4's "G3 installs
   that manifest", and the focused review's correction 2 ("a read-only
   input ... from the recorded sources"). Today the builder installs a
   fresh resolution, and on Windows it may use binaries the manifest does
   not record. In restore mode the builder refuses `--snapshot` and
   `--resolve-only` and writes no manifest.
5. **Unavailable-source witness.** Record the HTTP status of the planted
   404; then run `verify.R` on the refused library and require a failure
   that lists every package as missing. For the wrong-version witness,
   record the URL the alternate cpp11 came from.
6. **No extra files.** `snapshot_search.csv` is overwritten in place; no
   `cut73_snapshot_search.csv`. `closeout.md` and
   `proposed_description_floors.md` get a one-line header pointing to this
   cut, because they still list `yyjsonr`. The evidence bundle lives under
   `dev/audit/ws137/`, with the cut's close review beside it.
7. **Register text.** LDG-3469's scope reads "LDG-3469 in the accepted
   Cut 73 proposal". It gains the acceptance line: "Restore leaves the
   manifest byte-identical; the manifest is exactly the closure of the
   settled DESCRIPTION, without yyjsonr; coherence shows zero unmet
   constraints."
8. **Environment record.** Add the presence and versions of Quarto and
   Pandoc.

**Decision 4 for the maintainer.** If the historical graph (snapshot of
2026-10-24) cannot qualify on Ubuntu with R 4.6.0 or on Windows although no
product change is needed, or the new search lands on a later snapshot:
either move to the earliest snapshot that qualifies and report the raised
floors (faster; the supported range narrows without a further question),
or stop and return the failure to the maintainer (recommended: the
supported range is his to set).
