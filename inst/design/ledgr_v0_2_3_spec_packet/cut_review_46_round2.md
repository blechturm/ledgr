# Cut 46 cut review, round 2

Date: 2026-12-20
Mode: Type 1, focused
Reviewer: Codex (GPT-6), independent clean-context session, not the round 1 author
Reviewed commit: e0052ffa73ef2f024daf4811a3c391dce1d91986
Brief: drafted by Claude; the brief says the maintainer has not read it or the cut.
This review remains provisional under inst/design/rfc_cycle.md:356 until the
maintainer reads brief and response together and accepts the framing.

Verdict: PASS_AFTER_PATCHES

F1 through F4 were applied in all named places. One timing specification gap
remains. R1 supplies exact replacement text that completely resolves it and
needs no further review once applied. I have changed only this report, not
tickets.yml. No design concern requires NEEDS_TYPE_2.

## Findings

### R1 - medium; blocks: yes, until the exact replacement below is applied

Specify separate run and reopen cells and the reopen clock.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9579,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:20335;
inst/design/manual/benchmark_methodology.qmd:257;
R/run-store.R:1117 and R/run-store.R:1189.

Decision (7) reproduces F3's requested text, and scope (h) correctly pins the
base to 85fbbd32. It requires a run and a reopen with identical inputs and a
multi-lot opening. It does not specify whether those are separate cells or a
combined clock, nor whether the reopen clock includes creating its run,
opening the snapshot, or only reopening the run. The shared harness has no
default for this: each matrix cell names a clock implemented by its workload.
A combined run-plus-reopen number could conceal the changed reader's cost.
These are different measured operations, even without a numerical threshold.

Use the already required accepted three-lot witness to pin the opening. The
existing ledgr_run_open() call includes reading and validating config_json,
including the changed check. No new reader, timing gate, or product behavior
is needed.

In decision (7), replace the span beginning "Before measurement," and ending
"local host." with exactly:

> Before measurement, register a local protocol in the shared
> dev/bench/timing/ harness with two separate cells: carried_run, whose
> wall clock surrounds the complete ledgr_run() call through its return,
> and carried_reopen, whose wall clock surrounds the complete
> ledgr_run_open(snapshot, run_id) call through its return. The base is
> 85fbbd32 and the candidate is the final candidate commit recorded by the
> harness. Both arms use identical synthetic inputs, including decision
> (5)(iii)'s accepted opening: three FIFO lots c(.1, .2, .3), each at 10,
> with opening position 0.6000000000000001. Snapshot creation and sealing
> and experiment construction are outside both clocks. For carried_reopen,
> create the matching DONE run and close its original backtest handle
> before the clock, then time reopening it with the existing snapshot
> handle. Close each returned backtest handle after its clock. Register
> the remaining synthetic input details and any fixed repetition count
> before measurement, identically in both arms; record the reopen
> lifecycle explicitly. Record both cells under that protocol on the
> registered local host.

The rest of decision (7) stays as written, including the verbatim seven-shape
review, no timing threshold, the explicit maintainer-disposition route and
the wait for a free machine. Scope (h), acceptance and workstream 76 already
refer to decision (7), so this replacement binds them without further edits.
The record can still be registered during implementation, before its first
slot. No timing job is authorized by this review.

## What I found clean

- F1: decision (2) and decision (6)'s contract sentence reproduce the requested
  text, including normalization, nonzero names, both directions, numeric exact
  comparison without names, the existing refusal, and the NULL-lot path
  (tickets.yml:9504 and tickets.yml:9570). The source removes zero positions
  before comparison (R/config-validate.R:177), normalizes empty lot input to
  NULL (R/backtest-config.R:466), and constructs a position-based book when
  lots are absent (R/lot-accounting.R:338). The two decisions agree.
- F2: the full requested addition is present in decision (5)(iii), including
  the test placement (tickets.yml:9556). LDG-3339's witness acceptance repeats
  the arithmetic, JSON, name, zero and NULL cases (tickets.yml:20353).
  Workstream 76's review reason checks them and independently sourced
  expectations (tickets.yml:10510); its reference to every decision (5)
  witness retains the required failure signals. Scope (c) owns decision (5)
  (tickets.yml:20332). No required witness was lost by the summaries.
- The discriminator matches the executable reduction: appended lots update
  net by successive additions (R/lot-accounting.R:847), and the FIFO rebuild
  uses a successive-addition accumulator (R/lot-accounting.R:875).
  Round 1's probe source and captured output support the two literal values,
  the explicit-zero case and canonical JSON preservation; see the durable
  account at cut_review_46.md:82. Candidate tests remain future work.
- F3: decision (7)'s requested text was applied; scope (h), acceptance and
  the close-review reason own the timing record and verbatim shape review,
  with an explicit recorded maintainer disposition as the alternative
  (tickets.yml:9575, tickets.yml:20335, tickets.yml:20367 and
  tickets.yml:10510). Both reader callers exist: R/run-store.R:1189 and
  R/walk-forward-inspection.R:518. R1 completes the clock specification;
  it does not reopen the accepted obligation.
- Decision (7), scope (h) and sequencing agree on registration before timing,
  the shared harness, a record before close review and waiting for the
  maintainer's machine availability (tickets.yml:9587, tickets.yml:9612 and
  tickets.yml:20335). Decision (8)'s functional checks remain separate.
  Decision (9)'s stopping conditions are intact (tickets.yml:9588).
  No timing ratio has become a new stopping condition or acceptance gate.
- The identity paragraph remains consistent (tickets.yml:9598). Name
  agreement already exists in the base (R/config-validate.R:245); zero and
  NULL behavior is preserved. Exact quantity refusal changes admission,
  including stored-run revalidation, without changing representation or
  hashing. The patched contract sentence is explicitly conditional on
  supplying FIFO lots, so it does not require lots for explicit zeros or
  position-based openings.
- F4: the observation reproduces the requested text (tickets.yml:9623).
  Round 1's probe source and captured output support both named reductions
  and the flat ending book, as recorded at cut_review_46.md:157. It remains
  out of scope and introduces no accounting requirement.
- No newly asserted product fact exceeded the source or round 1 evidence.
  The new witnesses and timing record are obligations, not claims that they
  already pass. Previously clean findings were not reopened. The independent
  input check for this focused review was the actual revision diff, the
  normalization and reduction code, both reader call sites, and the original
  probe source and output, rather than revision 2's summary alone.

## What I ran

Read-only Git HEAD, status and the requested d6aaa60c..e0052ffa diff for
tickets.yml; targeted source, review, governance and timing-harness reads;
inspection of round 1's supplied probe source and captured output. HEAD
matches the brief and the initial worktree was clean. Git's initial ownership
check refused; explicit git-dir and work-tree arguments permitted read-only
inspection without changing configuration.

No R invocation, test suite, package check, load_all(), timing job,
installation, private-data access, commit, push or branch change. The supplied
libraries and existing scratch files were not changed. Only this ASCII report
was written. Final checks verified its encoding and that it is the only
worktree change.
