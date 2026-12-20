# Cut 46 cut review, round 1

Date: 2026-12-20
Mode: Type 1
Reviewer: Codex (GPT-6), independent clean-context session, not the implementer
Reviewed commit: d6aaa60ca22b741d5c76d645914eadc0e0cb7946
Brief: drafted by Claude; the brief says the maintainer has not read it or the cut.
This review remains provisional under inst/design/rfc_cycle.md:356 until the
maintainer reads brief and response together and accepts the framing.

Verdict: CHANGES_REQUIRED

The entry refusal is consistent with the accepted whole-close and opening-anchor
rules. I found no producer path that requires a Type 2 referral. The draft needs
an explicit zero/null-lot rule, a witness that distinguishes its required
reduction from sum(), and compliance with the reader-path review obligations.
One measured observation should also name its reduction.

## Findings

### F1 - medium; blocks: yes - Specify zero positions and the null-lot case

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9481 and :9524;
R/config-validate.R:177; R/config-validate.R:242; R/experiment.R:75;
R/backtest-runner.R:192; R/backtest-config.R:466;
R/lot-accounting.R:338.

Decision (2) requires every name in opening.positions to occur in the carried
lots. The current validator and runner first remove zero positions, while
ledgr_opening() retains explicitly named zeros. For example, an opening with
positions AAA = ((.1 + .2) + .3), BBB = 0 and three AAA lots .1, .2, .3 is
currently accepted and coherent. Literal application of the draft would reject
it. The draft also does not explicitly distinguish an instrument missing from
a supplied lot list from a completely absent lot list. NULL or empty carried
lots normalize to NULL; in that case the book is built from positions, so no
carried-lot name comparison is needed. A list carrying only frozen holdings,
pending rows or position facts must retain that behavior.

Replace decision (2) with:

> (2) The fix is at entry, in validate_ledgr_config()'s carried-lots check
> (R/config-validate.R:242-256). Keep the existing normalization of carried
> input and opening positions, including removal of zero opening positions.
> If normalized carried$lots is NULL, retain the existing path that constructs
> the opening book from positions; this includes empty lot input and a carried
> record containing only other carried fields. Otherwise the unique instrument
> names in the supplied lots and the names of the nonzero opening positions
> must agree both ways. An extra lot instrument or a nonzero position without
> a supplied lot is a mismatch. For each matched instrument, compare its
> numeric opening position exactly, without names or a tolerance, with the
> left-to-right FIFO-order net computed by the same reduction that
> ledgr_lot_book_from_opening() uses. Do not use sum(), a different reduction,
> or a tolerance. Explicit zero positions require no lots; a positive supplied
> lot against a zero or absent position is a mismatch. A mismatch keeps class
> ledgr_invalid_config and message "Config field opening.carried.lots must sum
> to opening.positions." Refuse before any store write. The fold, lot kernel,
> runner, walk-forward and disposition are unchanged.

Replace decision (6)'s proposed contract sentence with:

> A carried opening that supplies FIFO lots must name exactly its nonzero
> opening positions in those lots, and each position must equal its FIFO-order
> lot net exactly; otherwise configuration validation refuses with
> ledgr_invalid_config before any store write.

These are specification corrections preserving the existing zero/null behavior,
not an alternative design for carrying state.

### F2 - medium; blocks: yes - No witness distinguishes the required reduction

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9504 and :9519;
R/lot-accounting.R:847; R/lot-accounting.R:875;
R/lot-accounting.R:332; tests/README.md:38.

The one-lot refusal case detects retention of the old tolerance, but replacing
all.equal() with exact equality to tapply(..., sum) would also pass it. The
three supplied hand-over histories end with only one or two lots; those cases
do not expose the difference between sequential addition and sum(). The
specified critical arithmetic rule therefore lacks a detector. The name and
zero rules also have no required witnesses.

I reproduced a small discriminator: three untouched FIFO lots c(.1, .2, .3)
produce net 0.60000000000000009, whereas sum() gives 0.59999999999999998.
The actual carried-opening producer and its canonical JSON round trip preserve
the first value exactly. These expectations need no output captured from a
candidate.

Append this text to decision (5)(iii), and include it in LDG-3339's witness
acceptance item and workstream 76's close-review reason:

> Also use three FIFO lots c(.1, .2, .3), each at 10. The literal opening
> position 0.6000000000000001, independently given by (.1 + .2) + .3, is
> accepted; the literal position 0.6 refuses with the same class and message
> before a run row is written. Do not derive either expected number with a
> package lot or validation function. Check the accepted opening after a
> canonical configuration JSON round trip too. Cover names in both directions:
> a supplied lot without a nonzero opening position and a nonzero opening
> position without a supplied lot both refuse. A matching carried opening
> with an additional explicitly named zero position is accepted, and a
> carried record with NULL lots retains position-based construction. Keep
> these cases beside the carried-opening refusal case in
> test-walk-forward-fold-lifecycle.R.

The original witnesses otherwise have real failure signals. Witness (i) fails
on the pre-Cut-44 delisting; (ii) fails there too in an actual two-window
session; (iii) fails on the current base because configuration validation
accepts the mismatch. The sale-to-zero exposure is already owned by the base
record at tickets.yml:20265. Entry refusal before a run exists prevents that
exposure as well as delisting, independently of the strategy. A separate
sale-to-zero product fix is not needed to close this ticket.

### F3 - medium; blocks: yes - The changed check is on reader paths

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9528, :9546 and
:9590; R/run-store.R:1189; R/walk-forward-inspection.R:492 and :519;
AGENTS.md:53; inst/design/manual/optimization_coding_style.qmd:94.

Decision (7) says the check is not on result-reader paths. The same changed
validator runs when reopening a stored run and when reading a linked
walk-forward run configuration. The identity-impact paragraph acknowledges the
first call. Being outside the pulse loop does not exempt these callers from
the file-level obligation to walk the seven shapes verbatim and record an
end-to-end timing. The draft records no maintainer exception.

Replace decision (7) with:

> (7) Timing and shape review. This is entry validation and also runs on the
> stored-run and walk-forward configuration reader paths. The workstream's
> close review walks, verbatim, the seven shapes in
> inst/design/manual/optimization_coding_style.qmd over the changed check and
> the reduction it calls. Before measurement, register a local protocol in
> the shared dev/bench/timing/ harness for an end-to-end carried-opening run
> and stored-run reopen, on the base and candidate with identical inputs,
> including a multi-lot opening. Record the results under that protocol on
> the registered local host. This cut introduces no timing threshold. Any
> exemption from the file-level review obligations requires an explicit
> maintainer disposition recorded in this cut before it is relied on.

Add to LDG-3339's scope and acceptance, and workstream 76's close-review reason:

> Decision (7)'s registered timing record and verbatim seven-shape review
> exist and are reviewed, or the cut records the maintainer's explicit
> disposition of that obligation.

This asks the cut to follow an existing obligation; I ran no timing job.

### F4 - low; blocks: no - Distinguish sum() from an event-order double scan

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9565;
R/fold-loop.R:666; R/terminal-outcomes.R:197;
inst/design/contracts.md:619 and :891.

The out-of-scope observation's 6.7e-14 is reproducible with the supplied
witness's R sum() on event-ordered rows. Name that reduction explicitly:
it accumulates in extended precision, whereas the cut elsewhere distinguishes
successive double additions from sum(). For the ticket's terminal run I
reproduced 6.7112981838590713e-14 with sum(), but
1.1368683772161603e-13 with successive double additions in event_seq order.
The position and lot book end at zero.
The observation remains out of scope: the contracts specify signed fill
quantities and lot-derived positions, including rounding cleanup; they do not
require summing the published deltas to reproduce the book net exactly.

Replace the observation beginning "One observation" with:

> One observation from the measurement is not addressed: after the ticket's
> terminal witness, R's sum() of ledger position_delta gives
> 6.7112981838590713e-14, and a left-to-right double scan in event_seq order
> gives 1.1368683772161603e-13, while the position and lot book are flat.
> Fills publish their signed quantity while positions follow the lots
> (Cut 44). No contract requires either reduction of that column to equal
> the position exactly; any new such requirement is the maintainer's to route.

## What I found clean

- Authority and scope: macro_plan.md:2315 and :2606 reserve the disposition
  defect and require retaining its cash, quantity, realization and witness.
  The original public defect is already fixed by Cut 44; retaining its
  regression while closing the remaining imported-opening exposure is a
  coherent reading of that authority. The derivation's second exposure is
  explicit at dev/spikes/diagnostic_records/rounding_bound/derivation.md:317;
  the original public failure is independently described at
  dev/spikes/diagnostic_records/rounding_bound/review_round1.md:59.
- Cause: R/backtest-runner.R:545 and :554 install the book and configured
  positions separately. R/config-validate.R:244 permits a sum-based relative
  tolerance of 1e-12. Whole-close admission uses exact quantity equality at
  R/lot-accounting.R:762; dust cleanup is at :798. Dispositions take the
  configured/current position at R/terminal-outcomes.R:151 and :174;
  fills take abs(target - position) at R/fold-plan.R:124. Thus an imported
  mismatch can evade the whole close and exceed dust. The reproduced
  two-ulp sale leaves a short lot, so changing only the disposition would
  not close the exposure.
- No further disagreement route was found for constructor-valid openings
  and normal execution. Plain openings supply one lot per nonzero position
  (R/lot-accounting.R:342); missing basis refuses before installation
  (R/fold-event-buffer.R:117). Appending preserves the FIFO reduction;
  consuming rows rebuild it at R/lot-accounting.R:860, and empty books have
  zero net. Fills install book nets at R/fold-loop.R:666; dispositions do
  so at R/terminal-outcomes.R:180. A retry revalidates the same opening
  through R/run-prepare.R:2. Sweep construction uses positions for both
  state and book (R/sweep.R:1720). This does not claim safety for arbitrary
  manual mutation of otherwise validated object fields.
- Carry reachability: R/walk-forward.R:1283 replays the ledger with the same
  kernel; R/accounting-replay.R:553 derives positions from its applied nets.
  The hand-over gathers live lots in FIFO order at R/walk-forward.R:1326.
  This holds after a boundary fill, a disposition, or an untouched opening,
  including several lots per instrument. The filter at :1302 drops tiny
  positions and their lots together, through the held-ID selection at :1330;
  its economic treatment is unchanged by this check. Frozen status is
  metadata (R/walk-forward.R:1394). Corporate-action quantity effects are
  currently reported or refused, not applied as a separate quantity mutation
  (R/corporate-action-settlement.R:447). No mismatch requiring NEEDS_TYPE_2
  was found. JSON preserves numeric values and array order under
  contract-json-durable-bytes (inst/design/contracts.md:2050); the probes
  also checked that property with nontrivial carried numbers.
- Refusal is preferable within the existing contracts to changing the run's
  displayed opening or weakening the exact whole close. The former would
  disagree with the configured diagnostic anchor; the latter would undo
  contract-execution-fills-and-lots (inst/design/contracts.md:891).
  contract-execution-accounting-events (inst/design/contracts.md:641) and
  contract-execution-walk-forward-folds (inst/design/contracts.md:490) retain
  their economics. No additional engine or execution-mode branch is proposed.
- Reopen impact follows directly from R/run-store.R:1189: invalid carried
  configurations become ledgr_invalid_run with the configuration refusal as
  parent. Linked walk-forward config reads similarly wrap the refusal as
  ledgr_walk_forward_invalid_session (R/walk-forward-inspection.R:518).
  Refusing these formerly admitted inconsistent inputs needs no compatibility
  reader or stored-format bump: representation and identity rules do not
  change. This conforms to AGENTS.md:20.
- Witness (i)'s zero PnL follows independently from equal buy/disposition
  prices and zero fees; quantity/cash and position/lot checks are valid
  cross-surface relations. Its 1e-12 comparison with decimal 0.3 is distinct
  from the required exact state relations. The topic files are appropriate
  under the proposed continuous-carry contract sentence and tests/README.md;
  no ticket-specific file or reference engine is required.
- One ticket, one workstream and one independent close review fit the cut.
  The retired ratio gate is not revived. The proposed suite/debug comparison
  and blocking lint are sufficient functional verification for the scoped
  validator change, with F2's witnesses and F3's obligation added. No package
  check is otherwise required by the listed API/runner/snapshot/CI triggers.
  The stop on changed base evidence, changed existing tests/fixtures,
  inexact own-producer carry or a design concern is sound; AGENTS.md's ban on
  weakening a failing test and the third-round escalation still apply.

## What I ran

No suite, package check, load_all(), timing job, installation, private input,
commit, push or branch change. The supplied installed libraries were read-only.
Only this report was written in the review worktree; extra probes and synthetic
stores were written in the authorized shared scratch area.

All R invocations used the specified R 4.6.1 Rscript executable with literal
absolute arguments. External probe basenames and output-directory basenames
are given below without machine-specific paths. "Current" means the supplied
Cut 45 library; "pre44" means the supplied pre-Cut-44 library.

| Probe | Library/debug | Result / scratch output basename |
| --- | --- | --- |
| ldg3339_witness.R | Current, 1 and 0 | All measured outcomes reproduced; review_r1_current_debug1 and review_r1_current_debug0 |
| ldg3339_witness.R | pre44, 1 and 0 | Original delisting refusal and both carried exposures reproduced; review_r1_pre44_debug1 and review_r1_pre44_debug0 |
| ldg3339_handover.R | Current, 1 | All three histories exactly equal their rebuilt book nets; review_r1_handover |
| review_r1_probes.R | Current, 1 | Untouched three-lot opening, explicit zero, disposition, tiny-only and mixed holdings, frozen holding and final fill all hand over exactly, also after canonical JSON; review_r1_producer_cases |
| review_r1_probes.R, extended with delta reductions | Current, 1 | Same cases plus terminal ticket history; F2 discriminator and F4 reductions reproduced; review_r1_producer_cases2 |
| review_r1_session.R | Current, 1 | Two-window session DONE; second opening exact, one full disposition, no second-window fills, stored configuration exact; review_r1_session_current |
| review_r1_session.R | pre44, 1 | Same session refuses with ledgr_lot_state_invariant at disposition; review_r1_session_pre44 |

The session probe places the seven target decisions on days 4-10, carries the
last fill into day 11, and delists on day 12 before another trade. The
multi-lot probes use lots c(.1, .2, .3) at 10; the tiny holding is 5e-13; the
frozen probe has no AAA prices after day 2 and a separate liquid clock. These
are synthetic inputs. R emitted locale-setting startup warnings; each probe
completed, with the expected product refusals caught and reported.

I also inspected the named source, contracts, governance, test rules and Cut 45
form. Git HEAD matched the brief. The diff from 85fbbd32 to d6aaa60c contains
only tickets.yml. Initial git -C ownership checks refused; an explicit git-dir
and work-tree, still with git -C, permitted read-only inspection without a
configuration edit. The initial worktree was clean.
