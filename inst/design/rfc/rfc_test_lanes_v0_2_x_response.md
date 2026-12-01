# Test lanes: Type 2 response

Status: provisional. The seed author's drafted brief and this response need
maintainer acceptance together under `inst/design/rfc_cycle.md`, "Briefs".

The cost problem is real. I would accept deliberate admission, visible costs
and enforced ceilings, but reject cheapest-per-rule-group selection and defer
the third membership. The evidence shows uncontrolled admission and weak budget
enforcement; it does not establish that sharing fast membership with CRAN caused
either failure. A third lane can be useful, but it does not fix those mechanisms.

I reproduced the census arithmetic by reading both supplied CSVs and statically
joining the final census to `l98-int`'s declarations and normalized claims view.
No suite was rerun. Code citations below are in `rfc-lanes` unless prefixed
`l98-int/`; the CSVs are in `l98-out/rfc/`.

The final census has 360 blocks totaling 99.45 block-seconds, versus 361 and
107.61 before round 2. Its 24 blocks over one second total 35.66 seconds; the
median is 0.10. Cheapest declared detector per rule group gives 64 blocks and
8.99 seconds; per group and kind gives 126 and 26.04. The normalized claims view
gives 353 fast claims and 97.83 seconds for their cheapest detectors. These
support the seed's arithmetic, with two qualifications.

First, block-seconds are neither the runner clock nor the cost of a new
selection. `l98-out/verify2/fast_d0_summary.csv` records 101.15 elapsed seconds
for the final 360-block run. The runner includes file execution and a collection
checkpoint in that clock, but starts it after helper setup
(`tests/test-control-plane.R:811-825`). Package loading and preflight are outside
it too. CRAN's whole check costs more again. The proposed subset needs its own
fresh-process ordinary and isolated measurements; neither 26 seconds nor a
fixed local-to-hosted ratio establishes its budget.

There is a concrete cache trap. Cheapest-per-group-and-kind selects LTB-0571
(0.02 s) and LTB-0573 (0.05 s), but drops LTB-0572 (1.40 s). LTB-0571 tests
cost resolution directly. LTB-0572 runs the costed scenario and compares its
published fills, ledger and equity with the pin; LTB-0573 then checks invariants
on the cached scenario (`l98-int/tests/testthat/test-fold-accounting.R:88-119`).
Without LTB-0572, LTB-0573 must pay for that run itself
(`l98-int/tests/testthat/helper-shared-fixtures.R:237-248`). The selection both
underprices retained work and loses an exact publication oracle. The two
rounds' aggregate difference also cannot by itself distinguish sharing gains
from moved work and host variation.

Second, a rule group is an address, not one independently falsifiable promise.
`contracts.md#contract-execution-accounting-events` contains distinct cost,
publication, event-kind, ordering and atomicity obligations. Three oracle labels
do not make those interchangeable. The earlier synthesis explicitly chose
independently falsifiable claims over headings (D3), and Cut 29 decision 8
requires assertion-level preservation, not merely an executing ID. P2 abandons
that distinction. Its "smallest violation" has no unique meaning for a group.
An at-most-one rule rewards narrower tests, omitted boundary cases and moving
assertions into larger blocks. Group counts can stay fixed while promises grow;
splitting headings can also manufacture slots. Report group coverage as
navigation, never as completeness or permission to demote another detector.

The enforcement history needs equal weight. Today's workflow passes
`--advisory` to both timing checks
(`.github/workflows/R-CMD-check.yaml:214-257`). A new YAML ceiling cannot make
that a merge gate. Conversely, Cut 29 decision 10 deliberately authorizes one
ordinary reset after three registered hosted runs, requires disposition of an
overrun, and preserves the separate 105-second CRAN gate. This RFC should not
retroactively revoke that decision or present its authorized exception as
silent drift. It should prevent routine future rebasing.

My preferred next design keeps the two memberships and changes admission:

- Keep `fast` on pushes and in CRAN mode, with `review` as extended evidence.
  New blocks need explicit profile authority; omission fails closed rather
  than silently admitting them to either lane. File shorthand may remain, but
  the change report must expose every newly admitted block. Authors propose
  `review` unless they justify fast admission in the change review.
- Admit fast evidence for distinct failure conditions and required integration
  paths. Use the existing claims view and Cut 29 form; do not create a second
  coverage registry. Retain the accepted ordinary canonical/parity core or name
  its demonstrated successor. Demotion names the promise that moves, its
  surviving detector if any, and the resulting detection delay. Another block
  under the same heading is insufficient justification.
- A change adding or modifying review-only evidence must run `review` at that
  commit before merge. So must a product change whose relevant protection is
  review-only. Nightly and release remain backstops. Otherwise review-by-default
  rewards adding features whose first meaningful check happens after merging.
- After Cut 29's authorized close, freeze its resulting ordinary bound and the
  independently retained CRAN bound. Gate on the registered environment with
  the existing one-run/two-confirmation median protocol and retained censuses.
  Resolve the workflow's advisory status explicitly before claiming enforcement.
  A ceiling increase requires a reasoned maintainer decision about feedback
  cost and detection coverage; a slower measurement alone is not that reason.

Do not adopt 45/90 seconds or derive hosted bounds by ratio from these CSVs.
Local clocks remain diagnostic until their own controlled environment and
budget are deliberately bound. Independent ordinary and isolated-CRAN clocks
are still necessary even with identical membership. The current final local
block sum already exceeds the proposed 90 seconds; choosing it now would create
an immediate pruning obligation without showing which promises can safely move.

P5 is useful with modest scope: report whole-run elapsed time against its bound,
added/removed/moved block IDs and claims, and block timing deltas. Compare deltas
only under matching conditions and flag cold-cache attribution; do not gate
individual blocks on noisy timings. Report review cost as Cut 29 decisions 10
and 11 require. Count maintained control-plane additions under decision 11's
existing rule. This is cheaper than adding a new selection optimizer or timing
service. P6 should preserve decision 6's exceptions for creation tests, odd
inputs, tampering and changed execution contexts. A constructor/comment lint
would encourage boilerplate reasons without proving safe reuse; review actual
fixture lifecycle instead.

Optional-package skips remain acceptable only when the promised claim has an
executing non-optional detector, as the accepted synthesis already requires.
Another detector of the broad group cannot substitute for a TTR-specific claim.
Durability or worker promises may need durable or worker tests: place those in
review with their detection delay explicit rather than manufacturing a cheap
stand-in to fill a cell.

If the maintainer wants substantially shorter CRAN feedback than push feedback,
that is a valid separate requirement and could justify a third membership.
Before choosing it, compare an actually executed, reviewed two-lane core with
the proposed three-lane selection. The maintainer owns the coverage tradeoff;
an independent reviewer checks concrete lost failure conditions, using cheapest
selection only as a candidate list. No automatic migration or demotion.

A third membership also has real implementation cost: current selection uses
profile equality, claims require all their detectors to have one profile, and
the gate checker accepts only fast
(`tests/test-control-plane.R:426-434,641-642`, `tools/check-test-gate.R:20`).
Nested selection needs explicit promise semantics without cloning claims.
Actual package checks enter through `tests/testthat.R:19-24`, which defaults
to fast in ordinary mode; changing only `--mode=cran` would not change what
CRAN runs. Any later three-lane design must cover that entry point, optional
dependencies and independent census reconciliation in every selection.

The bounded resource is feedback time. Comprehensive detection cannot remain
constant as independent behavior grows without either cheaper evidence or an
accepted increase in detection delay. Make that tradeoff visible on each
change. A quota on contract headings conceals it. Product behavior remains
outside this RFC.
