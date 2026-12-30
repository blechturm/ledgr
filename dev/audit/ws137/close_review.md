# WS137: independent Type 1 close review (2026-12-30)

Role: review record. A fresh Codex session that neither drafted nor implemented, verbatim, local home prefix redacted. Subject: `fix/ws137-measured-floor` at the commit of the Ubuntu evidence. Verdict NEEDS_TYPE_2 on one input question, with four required and two advised patches.

NEEDS_TYPE_2

`M4` refers to `dev/bench/v0_2_3_install_floor/`. Audit filenames are relative to `dev/audit/ws137/`.

**1. Acceptance and Section 12**

- **LDG-3469, `tickets.yml:30329` — partly met.** The floors, exact closure and zero unmet constraints are substantiated on the Cut 64 inputs. Confirmation against the settled tree is still open (`implementation.md:15–27,233–236`).
- **LDG-3469, `tickets.yml:30330` — met.** Both restores used the recorded pins, preserved their input bytes and blocked on the planted unavailable source. The option and nonempty-library refusals are recorded (`windows-restore.log:1–2,327–329`, `windows-witnesses.log:6–14`, `ubuntu-wsl/driver_a.log:11–27`).
- **LDG-3470, `tickets.yml:30340` — partly met.** Both platforms restored and verified the same graph, used clean checkouts at the archive’s source commit, and passed the README cold start. Both native checks reported two warnings. The archive and settled-tree qualifications remain open (`implementation.md:115–187,197–236`).
- **LDG-3470, `tickets.yml:30341` — met.** On both platforms cpp11 0.5.4 produced one mismatch against 0.5.5. The planted HTTP 404 blocked restore with an empty library and all 107 rows missing (`windows-witnesses.log:3–10,35–56,60–169`, `ubuntu-wsl/driver_a.sh:31–41`, `ubuntu-wsl/ubuntu-wrong-version-verify.log:1–5`, `ubuntu-wsl/ubuntu-unavailable-restore.log:9–16`, `ubuntu-wsl/ubuntu-unavailable-verify.log:2–111`).
- **Section 12 amendments 1–4.** (1) Checkout/archive binding carried out (`implementation.md:118–123,197–198,219–225`). (2) Final-candidate repeats are recorded, and the settled-tree T6 proof is pending (`implementation.md:233–236`). (3) R 4.6.0 and the historical snapshot were retained. No floor increase was triggered, and qualification remains open (`M4/build_library.R:133`, `maintainer_decisions_2026-12-30.md:1259–1276`). (4) Read-only restore carried out (`M4/build_library.R:67–129`).
- **Section 12 amendments 5–8.** (5) Both witnesses and alternate source URLs recorded. (6) Search CSV refreshed in place, historical headers added, evidence under `dev/audit/ws137/` (`M4/snapshot_search.csv:1–17`, `M4/closeout.md:3`, `M4/proposed_description_floors.md:3`). (7) Register wording carried out (`tickets.yml:30327–30330`). (8) Partial. Windows records Quarto 1.6.42 and Pandoc 3.4. Ubuntu records neither tool’s presence or version (`implementation.md:47–50,189–195`, `ubuntu-wsl/driver_a.log:1–8`, `ubuntu-wsl/driver_b.log:1–9`).

**2. DESCRIPTION.** The only edits declare codetools 0.2-20, DBI 1.3.0, digest 0.6.39, rlang 1.3.0, tibble 3.3.1 and cpp11 0.5.5. R 4.6.0, collapse 2.1.8 and duckdb 2.0.0 are retained. The requested product and test diff is empty (`DESCRIPTION:17–30`).

**3. Manifest.** Offline reconstruction from `DESCRIPTION` and the restored package metadata matched all 107 rows: 7 imports, 1 linking dependency, 9 hard transitives and 90 check-only packages from 24 Suggests. Every URL names the pinned source in Posit’s 2026-10-24 snapshot. The only historical package removed was `yyjsonr`. DuckDB alone fails on the predecessor (`M4/manifest.csv:1–108`, `M4/snapshot_search.csv:2–17`, `graph-refresh.log:1–22`).
All 215 recorded constraints evaluate true, including `pbo`’s `utils` constraint on R 4.6.0. The installed metadata for codetools, lattice and MASS lists lower R minima than the recorded index rows. Both sets pass. I could verify the installed graph and recorded constraints offline. Live snapshot-index completeness remains unverified (`M4/coherence.csv:19,79,85,99`).
The committed LF manifest hashes to `ad997660ced7fa8cc0a61ce0f4f13c4fbe19611a9539f021a355544204435b4c`, matching Ubuntu. Converting only the 108 line endings to CRLF reproduces Windows’ `0783288c4714caf8f96d83ad48fec3f306097650e71f3b8a32855e214b8ddeee` exactly (`.gitattributes:1–2`, `ubuntu-wsl/driver_a.log:12–13,26`, `windows-restore.log:1–2`).

**4. Restore.** The mode reads the manifest, refuses the two flags and a nonempty library, and downloads only the named URLs. Before any install it checks each archive’s `DESCRIPTION` for exact package name and version. That meets `cut73_proposal.md:39–40`, which specifies identity checks without a content checksum. The 118 changed lines are +99/−19, net +80. The proposal calls for one small mode and gives no numeric cap. The separate fetch and staging path is warranted by exact URLs and preflight validation. Library setup and dependency ordering are shared, and installation uses R’s installer (`M4/build_library.R:40–129,236–265`).

**5. Platform proof.** Both used the archive from `328df2cdb`. I independently hashed it to `08c7691eb93463384c27f8038e056e5eec372eaf36beb4da9542042cf4f5aa2c`, matching both logs. Ubuntu used exactly R 4.6.0, cloned fresh, restored into a newly created library, and checked the archive digest before use. Attempt 1 exposed missing `libuv1-dev`. Installing that prerequisite and starting with a fresh library preserves attempt 2’s validity (`windows-archive-checks-step4.log:3–5`, `ubuntu-wsl/driver_a.sh:10–30`, `ubuntu-wsl/driver_b.sh:13–22`, `ubuntu-wsl/attempt-1/driver_a.log:30–53`).
Verification and the library probes establish the pinned versions available to each check. Compiler logs establish use of the pinned cpp11 headers. The committed session records identify R and show successful test execution. They do not enumerate every loaded namespace and version (`windows-archive-checks-step4.log:38–77`, `ubuntu-wsl/ubuntu-verify-before-checks.log:1–3`, `ubuntu-wsl/floor_checks.log:2–20`, `ubuntu-wsl/testthat.tail.log:26–33`).

**6. Inputs**

- **(a) Archive — Type 2.** Both runs used the prescribed check command, ran vignette R code and skipped rebuilding outputs. Both warnings trace to the build omitting `inst/doc`. The runner accepts a supplied tarball, and historical M4 ran a fast profile with no tarball check. Neither establishes that the trial archive is sufficient for T6. D2 and amended D4 require G3 to consume the G0 archive with built vignettes. G0 rendering needs Quarto CLI, Pandoc and its R dependencies. G3 keeps the manifest’s pinned vignette packages for checks and code execution. Its check flag does not require rendering again or establish a CLI version floor (`M4/run_floor_checks.R:54–62,113–117`, `M4/closeout.md:30–42`, `ubuntu-wsl/00check.log:62–94,123–152`, certification synthesis `:94–101,134–142`, v0.3.0 amendment `:291`).
- **(b) Windows.** R 4.6.1 with Rtools is expressly prescribed. The exact R 4.6.0 proof is Ubuntu’s (`cut73_proposal.md:66–70`, `maintainer_decisions_2026-12-30.md:1259–1266`).
- **(c) Tree.** `9e2b43caa` descends from the named `1c07054f8` and differs only in governance records. It is the right integrated Cut 64 measurement input. Still owed and recorded: confirm actual Cut 65, WS136 and lint changes against settled metadata, qualify the integrated archive on both platforms before freeze, then repeat Windows and run hosted Ubuntu G3 on the final candidate (`cut73_proposal.md:74–77,187–193`, `tickets.yml:12594`, `implementation.md:233–236`).
- **(d) Slot.** WSL attempt 2 ran 14:24–15:21 CET and overlapped the Windows check in a declared shared period. The record establishes shared execution, but I found no specific booking or evidence of the full concurrent job count (`messages.md:2167–2172,2305–2311`, `coordination.md:303–324`, `ubuntu-wsl/driver_a.log:1,28`, `ubuntu-wsl/driver_b.log:1,9`, `windows-archive-checks-step4.log:64–68`).

**7. Hygiene.** No literal home path, private path or credential found in the audit files. The changed `M4/closeout.md:28,106` retains two historical home paths in scope. Unchanged floor files contain 19 out-of-scope occurrences across 17 lines in five files.

**Required patches**

1. Redact both home prefixes as `<home>/` (`M4/closeout.md:28,106`).
2. Record the canonical LF and Windows CRLF hashes and their verified equivalence. Distinguish index constraints from installed metadata (`implementation.md:23–27,68,122–123,204–209`).
3. Complete the Ubuntu tool and booking record. Cite the actual slot or obtain a booked repeat if it cannot be substantiated (`implementation.md:189–195`, `maintainer_decisions_2026-12-30.md:1263–1266`).
4. Complete settled-tree confirmation and both-platform qualification once the archive input is decided. Record the source SHA, archive digest and native results (`implementation.md:219–236`, `tickets.yml:12594,30329,30340`).

**Advised patches**

1. Make the Ubuntu replay driver stop on failed verification before copying the library or launching checks (`ubuntu-wsl/driver_b.sh:19–22`).
2. Retain the resolved namespace paths and versions in the next check record to make runtime provenance explicit (`implementation.md:158–174,219–225`).

**To the maintainer.** Decide whether T6 requires a vignette-built archive for local qualification or whether the warning-bearing trial evidence may be accepted with the representative check deferred to G3. Until that disposition and the settled-tree proof, the conditional floor approval remains open. The record gives no basis to raise a floor or change product code or test expectations.