# Cut 30: Type 2 cut re-review 1

Verdict: **PASS_WITH_PATCHES**.

Reviewed read-only at `613a0ab6a35991a0c890e8edd08ce037074efd6e`. No tests, installations, fault runs or benchmarks were run. Paths and lines below refer to that commit.

1. **LDG-3301 still requires workload results before those workloads exist.**

   Evidence: `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:10989` leaves the suite empty; `:5714` makes WS53 precede the pilot. Nevertheless, LDG-3301's acceptance at `:11010` requires Linux and Windows runs to exercise locale ordering, paths, locks and cleanup while preserving required identity bytes/roots. The first JSON/locale workloads are assigned to LDG-3302 at `:11025`; the snapshot/root and persistence topics arrive at `:11078` and `:11139`. Moving the debug comparison to the pilot resolved round 1's finding 4, but finding 7's new platform acceptance introduces the same ordering problem for these other observations. The synthesis requires the observations (`inst/design/rfc/rfc_test_suite_plain_v0_2_x_synthesis.md:134`) and requires the pilot before expansion (`:159`); it does not require an empty-suite CI replacement to supply them.

   Failure allowed: WS53 either closes using an empty suite as apparent platform evidence or authors separate behavioural workloads ahead of the pilot. Environment provisioning belongs here; evidence from the real tests belongs with their authorship and final close.

   Replace LDG-3301's entire locale/platform acceptance item at `tickets.yml:11010` with:

   > WS53 acceptance covers provisioning/selecting supported locales on Linux and Windows and recording an actual ordering difference against C in standard job logs. LDG-3302 owns running the pilot's real locale and canonical-byte checks on both platforms before the maintainer's continue decision. LDG-3311 owns the completed-suite evidence that locale ordering, paths, locks and resource cleanup are exercised on Linux and Windows while the required identity bytes/roots remain equal. Those workload results are acceptance requirements of LDG-3302 and LDG-3311 respectively, not prerequisites for closing LDG-3301 with the empty suite. Failure to obtain the differing order in these equipped CI jobs is a failure, not a platform skip. Keep standard logs; the minimal-dependency job adds no copied-library manifest.

Checked:

- Findings 1–9 against their replacement text and `git diff ca3f34b6 613a0ab6`: all corrections are present in their intended locations, with no substantive text dropped or garbled.
- The cut entry, WS53–56 and LDG-3300–3311: rule-group ownership, pilot/accounting completion, mining, retained tools, registered campaign conditions, debug-comparison handoffs and final close; Decision 1 still requires a particular maintainer disposition rather than an automatic waiver.
- Accepted synthesis Sections 2–8, settled Section 8 decisions and rebuild → cleanup → governance order. No remaining mandatory bundle campaigns, replacement registry or numerical acceptance threshold was found.

Only this report was written, outside the checkout.
