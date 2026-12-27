# Diagnostic panel source · maintainer decisions, 2026-12-27

Role: record
Status: accepted
Authority: Maintainer decisions for the synthesis. No cut authorization.

The maintainer initiated a separate bounded RFC and accepted the independent
[Type 2 response](rfc_diagnostic_panel_source_v0_3_0_response.md) at 6c3d02c9.
Require mandatory agreement of the two direct native fields for synthesis.
Exclude subordinate clustered diagnostics. No change to the separately
accepted row rule, sweep check or implementation authority.

[Direct constructor probe](../../../dev/audit/m1/research/direct.R)
on installed d22beb29, Windows R 4.6.1, debug off. Run
`Rscript --vanilla dev/audit/m1/research/direct.R --require-refusal`.
For clustered DSR and MinTRL, numeric and status, changing only the direct
metadata to absent, foreign, partial-name or nonscalar gave an identical
snapshot. Changing only all row hashes gave a different accepted snapshot.
The refusal witness fails. The paired return series have opposite signs to
exercise default clustering. See [the economic control](../../../dev/audit/m1/research/probe.R)
for live eligibility. No cut or synthesis acceptance implied.
