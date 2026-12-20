# Cut 47 review, round 1

Role: record, independent cut review under `inst/design/rfc_cycle.md:267-324`.
Status: under review, 2026-12-20.
Authority: provisional until the maintainer reads the Codex-drafted brief and
response together and accepts the framing (`inst/design/rfc_cycle.md:356-359`).
Mode: Type 1
Reviewer: Codex, independent session.
Verdict: CHANGES_REQUIRED

**Brief.** Type 1 coverage followed by Type 2 grouping and review points.
Are the inputs right and does each accepted requirement have an owner?
Are the grouping, scope, evidence and review points sound?

**Reviewed range.** Revision 1 over `e08102abd4fac29bb942776a9d23fe3cdcecef60`
on `release/v0.2.3`. The uncommitted inputs, identified by Git blob prefix,
were `inst/design/ledgr_roadmap.md` (`409265ce`), this packet's
`macro_plan.md` revision 32 (`436726ac`) and `tickets.yml` (`01842971`,
lines 9719-9808, 10734-10740 and 20639-20677).

## Type 1 finding

### F1. Restore the governance headers before accepting the planning inputs

**Blocking.** The two revised plans introduce five structural findings
against the reviewed base. `inst/design/ledgr_roadmap.md:3-8` loses Role,
Status and Authority. `macro_plan.md:5-13` loses Status and Authority.
The scanner recognizes field names with the colon inside any bold markup
and checks the role token separately (`tools/governance-report.R:392-406,422-478`).
The prose still explains the split of responsibilities. The scanner can
no longer read it. These findings would enter the accepted branch base
before LDG-3359 checks for new findings (`tickets.yml:9752-9756,20656-20659`).

Restore the three machine-readable fields on both plans, keeping the
roadmap working and the macro plan accepted. Preserve the authority split
in `inst/design/rfc/rfc_governance_lifecycle_v0_2_2_synthesis.md:54-69`.
Recheck the planning delta against `e08102ab` before acceptance. At close
compare findings by source, kind and target so unrelated resolutions
cannot hide a new finding. No historical cleanup is required.

**Reproduction.** On Windows R 4.6.1, UTF-8, from the repository root,
the default `Rscript tools/governance-report.R` reported 1,601 structural
findings marked new against its older baseline `31ad6d39`. To isolate
the five introduced here, run the following in R. The second call reads
the same two files from the base commit in memory.

```r
source("tools/governance-report.R")
paths <- c("inst/design/ledgr_roadmap.md",
           "inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md")
governance_scan_headers(".", paths)
governance_read_lines <- function(path) {
  rel <- sub("^\\./", "", path)
  system2("git", c("show", paste0("e08102ab:", rel)), stdout = TRUE)
}
governance_scan_headers(".", paths)
```

The base had zero header findings on those files. The reviewed versions
had five. The focused result should return to zero.

## Coverage and Type 2 assessment

LDG-3359 owns all of stage A (`macro_plan.md:289,1005-1010`). Its first
three decisions cover the local branch, current guidance, RFC routes,
version and NEWS while retaining the packet and prior evidence. The
numbering follows the highest existing IDs. The in-memory heading change
alone lost the disclosure required by `contract-documentation-terminal-disclosure`
(`tests/testthat/test-documentation-terminal-disclosure.R:11-18`).
The session probe at `tickets.yml:9781-9786` reproduced `6b64b15a`,
`15b5b0db` and `15b5b0db`. The installed checks cover the version writers
and the default used by `R/walk-forward.R:413-425`.

One workstream and one Type 1 review after installed verification and
before closure are appropriate. The branch, guidance and build must agree
on one release. The work chooses no new economic rule, identity algorithm
or certification boundary. Later product repairs and final certification
retain their owners. No design escalation is needed.
