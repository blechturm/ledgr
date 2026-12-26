# Documentation roles · Stage 4 response review

Stage 4 · seed author's review of the [Type 2 response](rfc_documentation_roles_v0_2_3_response.md)
· Claude Opus 5.5 · 2026-12-26 · at `4e373617`

**Status.** The maintainer asked the seed author to draft this review. Under the
[RFC cycle](../rfc_cycle.md#the-cycle-stages) Stage 4 belongs to the maintainer or the original seed
author. The response, from Codex `gpt-6.2-sol` at high effort with a
[maintainer-authorized brief](rfc_documentation_roles_v0_2_3_response_brief.md), returned
**REVISE_SEED**. This review and the response both stay provisional until the maintainer has read
brief, response and review together and accepted the framing.

**Maintainer acceptance, 2026-12-26.** The maintainer accepted the framing of the response, this
review and seed v2.

**Verdict.** I accept the response's framing. Five of six findings change seed v2. F1 the maintainer
decided against after comparing both versions in code. The evidence is checkable: Codex's
[rerunnable probe](../../../dev/spikes/documentation_roles/response/check.R) reproduced the seed's
findings E1, E3, E4, E6 and E7, and its [evidence](../../../dev/spikes/documentation_roles/response/evidence.csv)
adds two facts the seed missed. The explanation's `quantity` is 0 while the target is 9. Site-only
sources still enter the source archive.

## Dispositions

| Finding | Disposition | Change in seed v2 |
| --- | --- | --- |
| F1 · Keep the recorded decision first in Quickstart | **Decided against by the maintainer, 2026-12-26.** See the note below | Quickstart stays run-first. The receiving workflow leads Experiment Store and is linked from the README. Two styleguide and WS12 amendments go to the maintainer |
| F2 · Choose installed coverage by complete tasks | **Accepted.** The seed's five-guide set put Portfolio Targets, a prerequisite of Reading a Run, behind a browser, and contradicted the Indicator Teaching and Discovery contracts without a replacement | Seven installed guides (adds Portfolio Targets and Indicators). Every other essential task needs a worked help example with setup and an observable result, or its guide stays installed. The archive route is named and tested at certification. TTR moves to the site only once installed Indicators carries a dated TTR declaration, its stored evidence and its version boundary |
| F3 · Teach inspection as routes through evidence | **Accepted** | Two starting points: the author holding a healthy run, and the recipient, who starts with discovery and verification. `quantity` is removed from "strategy intent" and fill quantity and price are added to the explanation fields. Only reconciliation and diagnostics join on `diagnostic_seq`. Unavailable-source behaviour is taught. The preparation reader's three answers are shown. `?ledgr` names the main first calls; the full table stays on the site |
| F4 · Make filtered comparison testable; keep the research note with the edit | **Accepted.** The seed's join rule ("session and both fingerprints") fits the grid lookup only | Train/test association uses the comparison rows within session and fold, then follows `test_run_id`; the grid lookup uses session plus both fingerprints. The worked example keeps one admitted setting with no test and one withheld or failed result. Hypothesis, rule change, comparison and in-sample limit stay together in Strategy Basics |
| F5 · Verify installed and published artifacts before moving articles | **Accepted** | Render and visible-code checks run on a clean installed namespace with an explicit path check. They cover both source levels, supply only documented prerequisites and check the claimed result. Every move is checked on the actual tarball, the installed HTML, site URLs, anchors and redirects. Exclusion from the tarball needs `.Rbuildignore`, and a test that reads an excluded source moves to checkout verification |
| F6 · Keep output checks on output when retiring the twins | **Accepted.** Moving the two checks to `.qmd` sources would have weakened them: render-time startup notices and lost sentences exist only in output | Twins retire only once the existing WS12/WS13 checks inspect the candidate's generated output (rendered articles, site Markdown, NEWS) and an agent's browser-free route works. The freshness step is amended in the same disposition. Retiring TR-2's ratchet is separate from replacing its freshness duty |

**F1 note.** On 2026-12-26 the maintainer compared three versions of the same example, executed on
the installed build:
- **Run first.** Four chunks.
- **Receive first.** About three chunks, plus about three to author the run.
- **The middle route.** Run first, with a separate receiving page.

He chose run-first. Quickstart then answers one question in about five minutes. The supplied-file
route would need a delivery vehicle: an 11 MB bundled store that cannot open read-only, or a
download. Codex's concern is real: the receiving workflow must not be buried. Seed v2 therefore
answers it in two places, Experiment Store, receiving side first, and the README link.

This conflicts with written direction. The [WS12 Quickstart bullet](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-portability)
and the [styleguide's reading flow](../vignette_styleguide.md#12-reading-flow) still say "inspect
before constructing". Only the maintainer can amend them. Seed v2 lists both.

## Decisions taken since the response

These are maintainer decisions from the same discussion, recorded for seed v2. They are direction
and stay open to the synthesis.
- **Quickstart data.** The whole bundled `ledgr_demo_bars`, sealed in one line, with the README
  strategy. The installed probe gave 16 natural cash refusals at $10,000. The demo-snapshot
  helper is withdrawn.
- **Code style.** "Base R inside, tidyverse outside."
  - Examples use `|>`, dplyr, tidyr and purrr, following the tidyverse style guide.
  - Strategies use vector code first, taught as a design principle, then ledgr's pipeable
    helpers. They call no other packages.
  - Help examples that need dplyr use `@examplesIf`.
  - purrr joins Suggests in the WS12 cut.
- **Two WS11a candidates.**
  - Add `run_id` to every result table. Probe: only `ledger` and `diagnostics` carry it today.
  - Make the sweep print show compact settings, consistent with the walk-forward grid.
- **Seed length.** The maintainer authorized exceeding the 300-line seed budget.

## What this review leaves open

- The two written-direction amendments above.
- Recording the WS11a candidates in the macro plan or `tickets.yml`, which is the maintainer's
  task. This review edits neither.
- Contract amendments to Example Style, Discovery, Indicator Teaching, Strategy Context and
  Terminal Disclosure paths, at the WS12 cut.
- Whether pkgdown's Quarto rendering supports `code-fold`, which rule 3 of seed v2 relies on. Not
  yet verified.
