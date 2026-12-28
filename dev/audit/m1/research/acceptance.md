# Accepted direction · registration pending

On 2026-12-27 the maintainer accepted the [independent cut review](cut_review.md)
and [revised proposal](proposal.md) at a9f7ab51 for two checks only.
Keep the work unnumbered until the other planner confirms allocation.
No planned number is reserved. The research cut can proceed on its own
once coordinated and recorded in the packet. Its distinct follow-up
RFC for the two direct diagnostic fields is outside this authorization.

## Planner handoff

Please coordinate one workstream and two ordered tickets in the active
packet. The ordered panel check precedes the single-source summary check.
No shared reader changes. Keep the independent sweep-source refusal.
Record the review with finding in the owning packet at registration,
including the later-hash-only witness and separate RFC disposition. One
independent Type 1 close review covers both. No reliance on an unreviewed
downstream qualification. Recheck the Cut 58 parent for generated labels,
saved sweep schema and test overlap. No production edits or ticket sequence here.

## Vulnerable control

Run `Rscript --vanilla dev/audit/m1/research/probe.R` against installed
d22beb29. Windows x64, R 4.6.1, DuckDB 2.0.1. In separate processes with
LEDGR_INTERNAL_DEBUG 0 and 1 set before loading, stdout agreed. Identical
panel hash after save, closing the snapshot and reopening the sweep.
Public filters gave identical eligibility and observed values for live
and reopened inputs. All four later-hash-only mutations passed construction
and filtering. In both numeric families a full-row splice changed heavy
from eligible to ineligible. Only MinTRL status changed eligibility on
a splice. Uniform relabeling remains a separate decision. The original
audit research.R --require-refusal fails on this candidate.

Compare the following lines within a candidate family after repair.
Order is DSR probability, DSR status, MinTRL length, MinTRL status.
These are measured controls, not new identity definitions.

```text
panel 03295424b1eaca79f0e0bdb5f946552d2b36690cebb9e586bb91f4a3b116d049 saved and live
source c7d733df430bb4c31ff774bfdc3aaf988313acd53f3519947a2e171ba90f9aa3 criterion 4a9b8b46832bb68c47aa6664cd28582df7622cc3bca12a06fae606046d0a606a objective 61a472c8a183a0c0df3ccd3764a70a1c08429d6a765936cd9a22f0cb2bbc833f
source 33a756d432dcf5a436e8f047a272158d7759f146d3b42709bdff6b865b6e2cb8 criterion fdea65e834a94a9ec58d788ebca3ce4500272185b0fd407b9848554f1996f0ed objective 3c4795e57820f5b78f0bbddefc19b91b73e59c6c6de1542c045979be65252f3f
source 58a31bfac3de790c6657e742047a07ac6039da2cd3524ff28161baff597d1d3a criterion ba1950a78919561978f73bfb243340a46087a69094f868807074d440229be9e9 objective 29577bba353dabe8b2f7868cfc179113788c07145297b67d8c3fc42ebc77ac1e
source 0a04a3cbeab23948a204411bd5bb835102c65627c1f5eb84f57f83089fc00053 criterion 464999860ab2e6aebc07d79a7620d778864794fec60d1abfa53f1212e2f810a8 objective cea59c3b304c0ad089c1b20bbbc9479992800ee823fac081bd22a433df81bb2e
```
