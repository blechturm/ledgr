# Governance Report Evidence

Role: living usage note; Workstream 32 evidence and fixtures are historical.
Status: working; advisory only.
Authority: Cut 15 LDG-3042 and the accepted governance-lifecycle synthesis
Section 6 define the report-only boundary. Cut 30 LDG-3300 retired claim
ingestion; Cut 32 LDG-3327 reconciles these instructions.

From the repository root, run:

```text
Rscript --vanilla tools/governance-report.R --root=.
```

Run with a UTF-8 character locale. If Windows R did not start in one, set
`Sys.setlocale("LC_CTYPE", "English_United States.utf8")` in the session
before sourcing the script and calling `governance_main("--root=.")`.

The command reads tracked Markdown and Quarto sources at top-level
`inst/design` and recursively below `rfc/`, `manual/` and the current packet.
It also reads the current packet tickets and horizon inputs, and the historical
link baseline described below. It prints the baseline commit, scanned paths,
population digest, counts and findings. It no longer reads a claims registry.
No checkout directory enters report content, but raw shell stdout uses the
platform's line endings. The report SHA recorded in
ticket evidence is instead computed over the returned report lines joined
with LF and no final newline. The tool never changes a file, offers no check
mode and returns success when structural findings exist. Missing or malformed
inputs are invocation errors.

`baseline.yml` is the measured, entry-specific debt baseline. Every entry is
stored in that file and identified by source file, literal target, occurrence
index and finding kind; no directory or target-wide exemption exists. Its 51
entries and 313-source identity were captured once from the accepted
governance-scope rows of
`dev/governance_census/records/links_broken.csv`: preserve census row order,
number each source-and-literal-target occurrence, and translate
`missing_file`/`broken_anchor` to the report kind. The report does not read the
historical census. A resolved entry is printed with its full identity, and a
kind change appears as a resolved old entry plus a new finding. The baseline
describes structural evidence, not semantic completeness.

`fixtures/reviewed/`, including its `claims.yml`, records the old LTB-0273
fixture and mutations. Its `Receiver`, `Replacement`, `Operative remainder`
and `Reason` labels were provisional, not new header authority. Those fixtures
and `default_packet_revert_demo.R`, which depends on the retired
`test-governance-report.R`, are historical and are not current verification.
