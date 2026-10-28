# Cut 3 response to round 1 (revision 2)

At round 1 response, the proposal remained unaccepted. The maintainer accepted
revision 2 on 2026-10-28 after the focused PASS below. Implementation remains
unstarted; `tickets.yml` records the operative acceptance.

- **P1 scaling inputs:** bound a common synthetic scaling transform before
  outcomes: low=min(raw low,open,close), OHLC=100+log(raw OHLC), preserve keys/
  volumes, explicit geometry labels. Execute positivity/OHLC and conservative
  one-unit funding checks on all four shapes. `scaling_probe.R` confirms
  stress 8,395,200 rows, 197,574 repaired raw low-floor violations, and
  G+V=266,935.278 against cash1e7 (require 2*(G+V)<cash). This input envelope
  uses no simulated trades and changes no product/generator. Dense headline
  bars/capital remain unchanged. `check.R --scaling` reruns into scratch.
- **P1 all-consumer migration:** LDG-3150/workstream8 now inventory and migrate
  dense, timing/setup/source selection, geometry/session, portfolio, PIT,
  authoring, feature/state/schedule/experiment and evidence/report consumers.
  LDG-3152 requires this complete accepted inventory and workstream8 review.
  Old bodies run only on pinned old products; new records keep new identities
  and exact economic comparisons. Frozen oracle/baseline bytes remain intact.
- **P2 budget allocation:** `cut3_peer_suite_file_plan.md` allocates every
  maintained runner, provisioner, native extractor, checker, recipe, counting,
  generation and report source plus ten shared detectors. Concrete total is
  1639 R lines including inherited795. The maintainer explicitly allowed that
  overrun on 2026-10-28; revision2 records cumulative cap1800/reserve161.
  Python/PS/non-R markup caps remain explicit. No packing, hidden helpers or
  unapproved reset. The earlier1400 estimate is rejected as incomplete, not
  retained as a feasibility claim. New helper/actual cap overrun still stops.

The native rank/PIT probe scope remains limited. This response supplies no
peer, native stress-performance or publication claim. Earlier accepted cut
records and numeric expected answers are unchanged.

Focused round2: independent Codex PASS at 1dc32dd2 plus the uncommitted
revision2 files. All three findings closed; native scratch diff/gut passed,
transformed10x7200 independently regenerated/qualified, full-shape source and
summaries inspected. No new report or patches required. Maintainer acceptance
followed on 2026-10-28; all new tickets remain planned.
