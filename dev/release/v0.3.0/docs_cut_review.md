# Independent review of WS12's documentation cut proposal (2027-01-02)

Role: record. A fresh Codex session (Astra, medium), static reading only, verbatim below.
Subject: `dev/audit/ws12/docs_cut_proposal.md` at `872aa0146`.

Release lead's check: three findings read at their source and confirmed. Site-only guides stay
in the source archive (macro plan, lines 4301 to 4302). The workflow step the proposal wants to
retire does not exist. The proposed indicator example could remove a registration the reader
already had, because registering identical logic again succeeds without inserting anything. The
other findings are passed on unchecked.

On the measured costs: the maintainer ordered their disclosure in `NEWS.md` (sixty-third to
sixty-sixth messages), and the text is in. WS12 need not add another.

---

**READY AFTER CHANGES**

The proposed cut has the right editorial structure and substantial reusable drafts. Correct the archive rule, complete the missing teaching and audit work, and specify detecting checks before registration. No product change is needed.

References below use **P** = `dev/audit/ws12/docs_cut_proposal.md` at `872aa0146`, **M** = `macro_plan.md`, **D** = `rfc_documentation_roles_v0_2_3_synthesis.md`, **MD** = its `maintainer_decisions.md`, **L** = `ledgr_roadmap.md`. Draft references are on the proposal branch.

### 1. Coverage — Type 1

| Finding | Consequence and smallest correction |
|---|---|
| P21–23,59 contradict M4301–4302 and MD53–61. | Site-only sources must **remain in the archive**. Drop the `.Rbuildignore` edits and checkout relocation for these sources. Assert absence from installed guides and `inst/doc`. |
| P15–19 omits M2214–2225,4121–4130. `sweeps.qmd` draft 106–116 compares three scores. | Readers cannot distinguish an interior failure from an untried setting or measured zero. Extend the existing example with verified gap and neighbourhood evidence. |
| P15–18 misses M2352–2359,2381–2391. `metrics-and-accounting.qmd` draft 353–356,404–405 delegates the comparison. | Restore one worked metric-convention comparison in Reading a Run. Complete split-unit implications, reverse-split cash and the Horizon link in Import and correct `README.Rmd` 76–77. |
| P17,61–62 versus M2296–2301. `reproducibility.qmd` draft 154–178 only preflights a dplyr dependency. | Supply the small tested, installed personal package, preserved source/version and executed qualified call. Retain the script and link both routes. |
| P17–18 versus M2142–2144,2192–2199 and D134–140,288–292. | `walk-forward.qmd` draft 139–141 asserts warm-up. Demonstrate pre-scoring history, withheld versus undefined statistics and an eligible undefined Sharpe. Preserve comparison qualifiers after filtering. |
| P18 versus D57–65,147–157. | The TTR patch at `visible-setup.patch` 1130–1174 removes setup but leaves the catalogue and multiple lessons. Narrow to one task, relocate exact rules to help and verify the four offline symptom routes. |
| P28–40 versus M1804–1810,1992–1995 and L506–508. | Close U1 explicitly. Extend M5 beyond the selected links to the existing 43 Rd pages without examples, 10 with `\dontrun` and four `@inheritParams` occurrences. Record dispositions, not a blanket rewrite. |
| P53–59 versus M1793–1795,2097–2104,4186–4190,4218,4257–4259. | Five manual pairs cannot establish design consistency. Trace the 38 R2 references, apply the five WS119 citation repairs and contract fragment, and link execution notes to M1 ownership, stops and tests. |
| P45–52,69–70 versus M2201–2210,2302–2316,2392–2398,4103–4112. | Align draft GitHub Release copy, retain the specific cold-read tasks and Cut 52 sign-off. Carry forward `README.md` draft 162–179 friction evidence to H141/H001/C9 and v0.3.1 without a new register. |

**Unsupported scope.** P66–69 names a nonexistent GFM step in `.github/workflows/R-CMD-check.yaml` 217–225,285–286. Remove that instruction. P48–50 and `shared-copy.md` 159–175 supply performance copy, but the three accepted authorities do not prescribe those exact NEWS figures. Require the lead's measurement reconciliation before insertion. P72–73 has no demonstrated estimating basis.

### 2. Product safety

- **P28–41** touches 31 named R sources through roxygen, 15 direct Rd topics, additional moved-link pages and `DESCRIPTION` Suggests. No proposed function-body, export or `NAMESPACE` change. purrr is explicitly accepted at M4311.
- **H5b needs a concrete implementation.** `horizon_archive.md` 6743–6755 records locale-induced `NAMESPACE` and 27 unrelated Rd changes. Pin generation locale and roxygen version (`DESCRIPTION` 57), inspect the baseline separately and reject unintended namespace or executable changes.
- **One actual example hazard.** `help-proposals.md` 96–101 schedules unconditional removal after registration. `R/indicator.R` 390–399 accepts identical existing logic without inserting anything. The example could delete a user's registration. Check absence with `ledgr_indicator_list()` before registering and remove only an owned entry.
- **P56–69** touches five documentation tests, the README checker and conditional GFM retirement. These affect release detection. Preserve existing assertions. `README.Rmd` 21–23 also needs its checkout loader removed.
- Identity impact is **none if restricted as above**. `R/features-engine.R` 90 hashes function formals and bodies, `R/run-registration.R` 11–28 uses configuration and package version. Keep those, execution, schema and stored formats unchanged. Review generated diffs against the frozen baseline.

### 3. Smallest complete cut and order

| Step | Observed workload and dependencies |
|---|---|
| 1 — Articles | P15–19 accounts for 28 current sources. Twelve replacement drafts, 13 other patched pages, one leakage edit, two retained essays and one new Patterns extraction. The patch has 67 hunks across 14 files, including six overlapping Authoring Tools hunks. Maximum 19 existing moves, yielding seven installed and 22 site pages conditionally. |
| 2 — Help | P34–40 names 13 direct R files and 18 additional stems. Current moved-ID scan finds 51 references in 24 R files and 39 Rd pages. Union with direct topics is 48 Rd pages. Four worked examples are drafted at `help-proposals.md` 131–267. Resolve H5b first. |
| 3 — Shared surfaces | P45–68 names four shared files, ten manual files, three design files, five tests and two tools. Add the omitted inspection-synthesis repair and release draft. Current twins comprise 28 Markdown files and seven PNGs in five directories. Retire only after replacement evidence. |

**Required before publication:** the accepted work above, including homepage repair, archive discovery, release disclosures and signed essential plots. MD38–51 already settles the GitHub archive route, compiler prerequisites and approximately 25-line help criterion. The drafted walk-forward example spans 29 lines (`help-proposals.md` 203–231). Shorten it or retain the guide.

**Deferrable to v0.3.1:** additional reference regrouping (`help-proposals.md` 31–43), optional measured-cost exposition beyond required disclosures and further usability improvements. Preserve functioning navigation, record the lead's disposition and route friction through M4103–4112. Other plots belong in H116. External essay migration has no publication deadline (L531–542).

**Drop:** archive exclusions, duplicate checkout assertions for retained sources, imaginary CI retirement, new demo machinery and repeat WS136 visual approval (`README.md` draft 45–55). M6 NEWS collapse waits for CRAN.

**Parallel work:** start help generation preparation, article reconciliation, design tracing and checker preparation independently. The lead serializes shared copy. Maintainer acceptance precedes shipping edits and essential plot approval precedes drawing. Longest dependency chain is frozen help → offline task proof → moves and link/test reconciliation → installed and site outputs → replacement checks → cold read → WS13 independent receipt.

Reject the 8–12 days and 2–4 hours as planning evidence. `README.md` draft 5–7,23–26 records six- and eleven-minute agent slots. `evidence.md` 5–17 records 207 chunks on 17 pages, excluding final rendering. Neither establishes full-cut duration.

### 4. Verification

- **Step 1 — incomplete.** Execute visible code in fresh installed sessions, compare actual economic values and identities, and fail on hidden prerequisites, stale links or missing setup. D173–175 requires planted wrong-fill and wrong-refusal detection. `experiment-store.qmd` draft 125–149 currently prints those answers.
- **Step 2 — partly detecting.** History, promotion and rerun examples assert results. Walk-forward at `help-proposals.md` 217–226 checks handle and ID existence but merely prints trades. Assert the selected quantity, test dates and reopened outcome. Run all four through package check and retain failed offline substitutions.
- **Step 3 — incomplete.** Assert namespace location, generated README agreement, archive contents, actual browser-free HTML, redirects, startup debris, current NEWS wording and generated Markdown/`llms.txt` freshness. Preserve the detecting disclosure test at `test-documentation-terminal-disclosure.R` 8–18. Reuse M1's six controls (`dev/audit/m1/followup/README.md` 56–69).
- **Avoid duplication.** One frozen execution record can support teaching and revision 67. Rendering and independent visible-code execution detect different failures. Old and replacement freshness checks overlap only during transition. WS13's second-host receipt remains independent, outside WS12 closure (D193–194).

Static review only. No files changed, R execution, builds or renders performed. Candidate behavior and timings remain unverified.
