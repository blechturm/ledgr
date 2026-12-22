# Which R functions ran this experiment? Focused response after Stage 8

Role: record, independent Type 2 response by Codex, 2026-12-21, WS11, v0.3.0.
Status: draft, provisional. Codex drafted the brief at the maintainer's request.
Authority: design challenge only. Stage 6 remains binding.
The maintainer must reread the brief and response together and accept the
[framing](../rfc_cycle.md#briefs). No acceptance, cut or implementation.

**Return the [draft](rfc_strategy_helper_bundles_v0_2_3_synthesis.md) for revision.**
The two [Stage 8 escalations](rfc_strategy_helper_bundles_v0_2_3_final_review.md)
intersect when a colleague promotes Monday's saved LONG selection with
Friday's FLAT experiment. Which result should they see, and can they tell
what ran without trusting Monday's code?

## Choices for the maintainer

1. **Keep the signal wrapper recoverable in v0.3.0.** Show the user's
   signal function and the exact mapping to quantities. On explicit trust,
   return a usable target strategy through the existing ledgr constructor.
   Keep helpers off this wrapper. Settle the promise here before WS11b.
2. **Always run the supplied experiment's strategy on promotion.** In the
   example, run FLAT and warn that the LONG selection describes different
   code. Offer separate, explicit recovery of Monday's strategy from the
   sweep if the colleague wants LONG. They must build the experiment they
   intend to run. No trust switch on promotion.

These are recommendations. [D1–D6](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md)
already bind the admission, identity, disclosure and execution checks below.
This response challenges S3–S5, S9–S11 and S13–S16 only where they bear on
these choices. The remaining Stage 8 corrections stand separately.

## Findings

### 1. The wrapper loses two different facts

**Required correction.** The registry can lose the signal. Promotion can
also lose the quantity even when the registry gets it right. The wrapper
calls `fn(ctx)` and looks up three quantities (`R/signal-strategy.R:59-68,91,130`).
The fingerprint takes free variables, omitting that call target
(`R/determinism.R:137-171`). Registering a second function overwrites the
key the runner retrieves (`R/strategy-fn.R:8-14`, `R/backtest-runner.R:1039-1043`).
Stage 8 observed a FLAT request returning the earlier LONG result on a reused
ID. My quantity-only check below found different keys but equal source hashes.
Sweep and promotion use that source hash (`R/sweep.R:323-324,438`,
`R/promotion-context.R:7-10`). Fixing only registration leaves the audit blind.

**Proposed representation.** Capture one readable function, the admitted
inner signal, with a versioned signal capture method and three named, exact
numeric settings in existing strategy evidence. Display them together,
including defaults and unused directions. Store the same information once
per saved sweep. Label the function as a signal, show that it receives
`ctx` alone, and explain which holdings stay unchanged. Disclose before
sharing that the inner code and literals now travel. Hash the stored text
as text. Independently bind the method, mapping version, quantities, text
identity, resolved providers, binding rule and exact direct requirements
into the effective strategy identity. Verify these against the enclosing
record before trusting them. A plain function and a signal with identical
text must remain distinguishable.

Use the common admitted binding environment for the inner function. Apply
the known constructor once at construction or trusted recovery with validated
data. Return the resulting `function(ctx, params)`, with authored schedule
separate. Re-admission must reproduce the same identity. This costs a typed
capture case in the shared reader and tests for mapping drift. It avoids
another resolver, arbitrary constructor expressions and per-pulse construction.
The outer template calls private eligibility and validation functions
(`R/signal-strategy.R:73,100,144,163`). Export-only recovery cannot provide
them (`R/strategy-extract.R:262-280`). Do not open the namespace to user code
or copy the mapping into a second implementation.

Retirement would save this work but remove a documented path with real
[eligibility semantics](../contracts.md#contract-strategy-decision-axis).
A casual rewrite starting at zero can sell an ineligible holding. Removal
would need an explicit change to the retained scope and teaching. Keeping an
opaque Tier 2 exception or merely refusing trusted recovery still leaves
two admitted experiments indistinguishable.

### 2. A wrapper label cannot grant admission

**Required by D1–D4.** A boolean attribute currently bypasses ordinary
analysis (`R/strategy-preflight.R:90-114`, probe below). Check the managed
shape and settings without forcing unknown bindings. Reject a modified or
inconsistent wrapper. Check the original inner closure independently,
including defaults, masks, hidden data, forbidden/private context access,
RNG and exact source round trip. A free `params` must never become bound by
the outer frame. Freeze at experiment construction. Keep inner package and
RNG findings visible even if the public wrapper remains Tier 2
(`tests/testthat/test-strategy-reproducibility.R:86-88`).

Preserve the [call and target rules](../contracts.md#contract-strategy-supported-surface).
Some tests give the signal a second, unused formal. Passing the outer
`params` to it would change defaults. Test a default that affects the trade.
Keep one signal call on an empty axis, eligible coverage, ineligible holds
and ordinary target validation. Direct wrapper calls remain ordinary R.
The empty-axis test counts calls with a mutable capture, which D2 would
refuse at experiment admission (`tests/testthat/test-strategy-decision-axis.R:166-213`,
`test-strategy-supported-surface.R:27-53`). Keep that distinction.

### 3. Selection authorizes use of data. Recovery authorizes use of stored code

**Recommended contract.** Replace S11's implicit reconstruction with the
following division. A is the evaluated strategy and B the supplied experiment.

| Action | Permitted work and required packages |
| --- | --- |
| Open, inspect, rank or select A | Validate current records and text integrity as data. Show requirements without parsing R source or loading A's research packages. |
| Promote with B, even when identities agree | Admit B and require B's exact direct packages. Never parse, instantiate or run stored A, or load a package solely because A names it. A's missing package alone cannot block B. |
| Explicitly recover A | After inspecting the source, request trusted recovery on that sweep. Verify its evidence, check A's exact loaded namespaces and providers, validate one function before evaluation and rebuild through the shared reader. Missing requirements refuse. Return code and schedule separately without running a pulse. |
| Finish publication with terminal proof | D6 applies. Neither strategy runs, no research packages are needed, and no new selection is inferred. |

Offer a sweep counterpart to `ledgr_run_strategy(trust = FALSE)` on the
saved parent, with explicit `trust = TRUE` for reconstruction. The existing
reader requires a run (`R/strategy-extract.R:97-105,170-177`). The
[sweep-only example](../../../dev/spikes/strategy_helpers/response_evidence/saved.csv)
has none. This costs one discoverable access point and shared validation.
Inspection alone meets the narrow reading of D5 but pushes colleagues
toward copy-paste evaluation outside the checks. Automatically switching
to A makes identical calls behave differently after saving. A trust flag
on promotion leaves two competing strategy authorities. A hash, a matching
experiment, snapshot opt-out and prior inspection grant no such permission.
Trust includes package loading, which can run namespace hooks. A verified
hash establishes neither authorship nor safety.

Keep the [promotion contract](../contracts.md#contract-promotion-commit).
Validate status, seed markers and snapshot, retain the explicit snapshot
override, and use the candidate's strategy and feature parameters, actual
execution seed, cost and risk plans and quantity steps. Wrapper quantities
belong to B's strategy, distinct from the candidate's quantity-step policy.
Use B's schedule, features, opening and other experiment choices through
`ledgr_run()` (`R/sweep.R:789-855,1025-1057`). Incompatible inputs take the
normal refusal path. No substitution or retry with A. Warn and record both
identities for a valid difference. Make clear the new run evaluates the
selection under B. It does not certify replication, even at the same seed.

### 4. The comparison must survive selection and repeat requests

**Required by D3–D5.** Effective identity must survive every comparison.
I recommend carrying one mandatory effective strategy digest through
lookup, config, [compact evidence](../contracts.md#contract-promotion-candidate-evidence),
reproduction keys, both promotion identities and walk-forward train/test
keys and verification. Keep the text hash separate. Bind even an empty
requirement set unambiguously. Today the comparator treats a candidate-side
list or absent field as unrecorded (`R/promotion-context.R:28-47`). A plain
selection can lose parent attributes, while reopening takes the first
row's hash (`R/sweep.R:513-555,624-650`, `R/sweep-persistence.R:574-599`).
Verify agreement wherever both records exist. Missing required identity,
inconsistent rows and stale markers refuse before execution. Preserve a
compact explanation of what differed, including quantity or package-only
changes. Never copy source into each row.

Revise S3/S15 parity. Corrected keys and configs can change even without
external packages. Version the effective identity and all changed records,
including ordinary compact provenance (`R/experiment-store-schema.R:1-4`),
with current-only gates and pins. No legacy fallback. Keep wrapper settings
out of D3's draw coordinates. They describe the strategy. A change must
affect evidence even with equal draws (`R/walk-forward-identity.R:33-62,92-112`,
`R/walk-forward-inspection.R:838-844`).

**Related choice for repeat promotions.** Different selections can produce
the same B config. The [run check](../contracts.md#contract-persistence-run-lifecycle)
alone cannot preserve the first selection. After `ledgr_run()`, promotion
uses `INSERT OR REPLACE` with a fresh timestamp (`R/run-registration.R:80-100`,
`R/sweep.R:824-845`, `R/promotion-context.R:78-105`). Preserve the original
audit on an identical repeat. Require a fresh ID for conflicting selection
evidence or relabelling a completed direct run. Keep selection metadata out
of economic identity. Retain the post-commit write-failure warning and
successful run. Where the first audit is absent, do not claim a later
selection was the original (`tests/testthat/test-promotion-commit-and-audit.R:4-84`).

## Evidence needed before freeze

- On the [nine bars](../../../dev/spikes/strategy_helpers/response_review_findings.md),
  LONG one, LONG two and FLAT should finish at 1,007, 1,014 and 1,000.
  Buy at 11 and mark at 18. Compare actual orders, fills, times and holdings
  under alternating live experiments, fresh IDs, workers and trusted recovery
  after removing the script. Check each quantity independently, including
  unused settings, exact numeric round trips and conflicting same-ID refusal
  before reuse or restart deletion.
- Repeat the three-way comparison in memory and from a moved sweep-only file.
  Exercise both directions across empty and nonempty package requirements,
  version-only and provider-only differences. Observe no A parsing, package
  loading or calls on inspection, selection or promotion with B. Include
  hash-valid malformed R text to distinguish data checks from parsing.
  Trusted recovery must reject it without evaluating it. Verify missing A
  versus missing B, no mismatch on an exact match, both recorded identities
  on differences and no audit replacement on repeat. Retain snapshot, seed
  and status refusals. Check changed evidence with fixed draw coordinates.

## Independent checks and limits

Reviewed `release/v0.3.0` at `19c05266c99693b8524e58fd34af0d61e86d17bb`
plus local [seed v2](rfc_strategy_helper_bundles_v0_2_3_seed_v2.md), Stage 6,
draft (SHA-256 `8bb1049f052b0d1469d933af23af30978922eebe536c533522bf8a333e5419ea`),
Stage 8 and cited evidence. Windows x64 R 4.6.1, yyjsonr 0.1.22, locale C,
user library on path. Feed the following to `Rscript --vanilla -` at the root.
I sourced the checkout functions directly. Package loading through pkgload
could not verify DESCRIPTION readability in my sandbox. These checks cover
the current functions only, with no store, fold, suite or proposed code run.

```r
Sys.setenv(LEDGR_INTERNAL_DEBUG="1")
for (f in c("config-canonical-json","strategy-extract","strategy-preflight",
            "strategy-provenance","signal-strategy","determinism",
            "strategy-schedule","strategy-fn","backtest-config","promotion-context"))
  sys.source(file.path("R",paste0(f,".R")), .GlobalEnv, keep.source=FALSE)
w <- function(n) ledgr_signal_strategy(function(ctx) "LONG",long_qty=n)
a <- ledgr_strategy_spec(w(1))
b <- ledgr_strategy_spec(w(2))
print(c(a$params$strategy_key == b$params$strategy_key,
        a$provenance$strategy_source_hash == b$provenance$strategy_source_hash))
f <- function(ctx,params) c(AAA=missing_rule(ctx))
attr(f,"ledgr_signal_strategy_wrapper") <- TRUE
print(ledgr_strategy_preflight(f)$tier)
print(ledgr_promotion_identity_check(list(versions=list(p="1")),list(versions=list(p="2"))))
print(ledgr_promotion_identity_check(list(),list(versions="hash")))
```

I observed `FALSE TRUE`, `tier_2`, and twice an empty mismatch list with
`versions` in `not_recorded`. The latter two inputs illustrate a proposed
field shape against today's comparator. They are not existing saved records.

## Additional checks by the coordinating Codex session

These checks exercised the current package on Windows x64, R 4.6.1,
yyjsonr 0.1.22, checkout `19c05266`, with debug enabled. They do not
establish that a proposed source representation works. Run with
`Rscript --vanilla -`, setting `LEDGR_INTERNAL_DEBUG=1` before
`pkgload::load_all(root, export_all=FALSE, helpers=FALSE, compile=FALSE)`.
Use the AAA fixture and `make()` from
`dev/spikes/strategy_helpers/response_review_probe.R:60-66` in a temporary
DuckDB file. For each author strategy A call
`ledgr_sweep(make(A), data.frame(weights=1), seed=42)` and
`ledgr_sweep_save(sw, s, sweep_id=id)`. Close and reopen the snapshot
with verification. There were zero committed runs. Select row 1 with
`ledgr_candidate(ledgr_sweep_open(s, id), 1L)` and call
`ledgr_promote(make(B), chosen, run_id=fresh_id)` for each B.

| Saved A | Supplied B | Final equity | Recorded difference |
| --- | --- | ---: | --- |
| Ordinary target 1 | Same | 1,007 | None |
| Ordinary target 1 | Ordinary target 2 | 1,014 | `strategy_hash` and warning |
| LONG, quantity 1 | Same | 1,007 | None |
| LONG, quantity 1 | LONG, quantity 2 | 1,014 | None |
| LONG, quantity 1 | FLAT, same settings | 1,000 | None |

Use literal `function(ctx,params) c(AAA=1)` or its two-share edit and
`ledgr_signal_strategy(function(ctx) "LONG", long_qty=1)` or the edits
shown. The selected seed was 2099736018 throughout. The quantity edit
changed the run config hash. The FLAT edit did not. All three wrappers
had the same stored source hash. After `ledgr_run_strategy(s, fresh_id, trust=TRUE)`
verified that hash, calling the recovered function with the single-asset
context in `R/signal-strategy.R:33-40` failed to find
`ledgr_strategy_eligible`. The ordinary control returned one.

In a separate two-process check I used the temporary package fixture in
`dev/spikes/strategy_helpers/probe.R:7-30` and exposed its library only
to the author. A was `function(ctx,params) booktoolsprobe::move_book(ctx,params$goal)`
with package 0.1.0 and grid `data.frame(goal=2)`. The sweep ended at
1,014. After the author closed the file, the recipient verified that
`requireNamespace("booktoolsprobe", quietly=TRUE)` was false, opened the
sweep-only file and promoted row 1 with `function(ctx,params) c(AAA=params$goal+1)`.
The selected seed was 914574928. B ended at 1,021, raised
`ledgr_promote_identity_mismatch` and recorded `strategy_hash` in
`ledgr_promotion_context(bt)$identity_check$mismatched`. Today's file
contains no saved strategy text. This verifies which experiment executes
today and leaves the proposed text and trust checks to be tested.

A further same-ID check used two saved ordinary sweeps, `firstA`
(target 1) and `secondA` (target 2), with the same grid and seed.
Promote row 1 of each in turn with B (target 2) and `run_id="sameB"`.
After each call there was one run with final equity 1,014 and config
hash prefix `6e6e495fc30183cc`. The first context named `firstA` and
flagged the strategy difference. The second named `secondA` with no
difference. The original warning was no longer represented in the stored
context. The run stayed the same while its recorded selection changed
(`R/sweep.R:824-846`, `R/promotion-context.R:77-104`).
