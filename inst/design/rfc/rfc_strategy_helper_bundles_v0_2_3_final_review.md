# Strategy helper bundles | Stage 8 final review

Role: record, independent Type 1 verification by Codex, 2026-12-21.
Status: draft, provisional. Codex drafted the brief at the maintainer's request.
The maintainer must reread the brief and this review together and accept the
framing ([brief rule](../rfc_cycle.md#briefs)).
Authority: review only. No acceptance, cut or implementation.

The Stage 8 brief asked whether the synthesis is ready for acceptance
against the actual inputs, with particular attention to composition,
identity, recovery and consistency with the accepted product decisions.

**NEEDS_TYPE_2. Hold acceptance.** The [synthesis](rfc_strategy_helper_bundles_v0_2_3_synthesis.md)
leaves two questions of public behavior unresolved. What code is recoverable
for a retained signal wrapper? Whose code executes when promoting a saved
candidate, and when has the user trusted stored code? Return those questions
to the maintainer for focused challenge. The [stage 6 decisions](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md)
stand. The other findings require corrections to carry them through.

## Findings

1. **A valid signal wrapper can still replace another strategy.** S4, S9
   and S13 keep wrapper settings, check the inner function and leave the
   registry key unchanged. Section 5 acknowledges the inner source is missing
   (synthesis lines 91–92, 138–143, 177–180, 263). Both constant LONG and
   constant FLAT pass the proposed inner checks. Their outer source calls
   `fn(ctx)` and captures quantities (`R/signal-strategy.R:63-68,91,130`).
   The fingerprint reads only free *variables*, so it sees the quantities
   and misses that call target (`R/determinism.R:137-171`). I obtained equal
   text and keys. After registering FLAT, lookup by the LONG key gave FLAT
   (`R/strategy-fn.R:8-14,17-27`, `R/backtest-runner.R:1039-1043`).
   Rebinding exports cannot supply the lost signal or quantities
   (`R/strategy-extract.R:267-280`).

   **Required disposition.** Resolve the retained wrapper's execution,
   disclosure and recovery contract before claiming S1 applies to every
   functional strategy. D2–D5 require effective code, settings and direct
   requirements to survive in the appropriate identities and evidence.
   Verify opposite signals, changed quantities, two live experiments,
   conflicting same-ID reuse, saved inspection and trusted recovery. A
   future WS11b decision cannot establish today's proposed invariant.

2. **Saved promotion has no explicit trust boundary in the draft.** S11
   says promotion reconstructs through S9, while S13 promises a warning
   and audit for a different valid experiment (lines 142, 157–160, 186,
   274). The [promotion contract](../contracts.md#contract-promotion-commit)
   and `R/sweep.R:751-755,808-845` use the supplied experiment and the
   candidate's settings and seed. There is no trust argument. S9's reader
   needs a run, and the actual sweep-only file has zero runs
   (`dev/spikes/strategy_helpers/response_evidence/saved.csv:2`).

   **Required disposition.** Settle the execution authority and explicit
   trust action under D3–D5. Verify the sweep-only case with saved code A
   and a different valid experiment B, including when A's package is absent.
   Opening, selecting and supplying B must never silently authorize parsing
   or running A. State which requirements apply and which identities the
   audit compares. No new API is assumed here.

3. **A formal is insufficient proof of local function lookup.** S2.2
   and Section 6.2 (lines 64–69, 272) accept a formal in call position.
   With an enclosing `min <- function(...) 99`, the local
   `g <- function(min) min(2, 1)` returns 99 for `g(0)`. R skips the
   numeric formal. After isolating the strategy over base, I got 1.
   This needs neither a bundle nor dynamic lookup. In S8 a helper in the
   outer frame can also intercept such a lookup. The spike checked one
   particular pair in a base-parent environment
   (`dev/spikes/strategy_helpers/composition/inputs.R:34-60`).

   **Required disposition.** Apply S2's uncertainty refusal whenever the
   callable binding or possible fallback cannot be established. Check this
   case independently under [MASK-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-mask-1)
   and with a same-named reachable helper. Keep a proven function argument
   as a positive control. D1 and D2 prohibit a silent change of meaning.

4. **Text and the search rule do not determine a provider across hosts.**
   S13's premise at lines 178–180 fails for the actual S2 rule.
   `R/strategy-preflight.R:701-721,732-750,764-789` searches a session's
   installed and loadable priority packages. I found different exported
   functions named `multinom` in mgcv and nnet, in that search order.
   With mgcv unavailable, nnet can win the same lookup. This is a different
   provider even without a change to any installed version label. D3
   explicitly includes providers. D4's exclusion of recommended-package
   *versions* does not remove that obligation.

   **Required disposition.** Require the same admitted provider identities
   through execution, evidence and trusted recovery or refuse the mismatch.
   Cover a change of available providers and a missing provider. Reconcile
   S3's unconditional config parity (line 83) with S10 and S15's narrower
   promise (lines 147, 202–203).

5. **The two recovery operations disagree on an empty valued prefix.**
   S12 (lines 162–175) routes every valid committed terminal case through
   state reconstruction. A stopped INCOMPLETE run can have no achieved
   bounds. Publication accepts exactly zero equity rows
   (`R/run-finalize.R:59-75,94-111,144-155`). [State reconstruction](../contracts.md#contract-result-reconstruction)
   requires a valued pulse and refuses this case (`R/derived-state.R:41-52`).
   The existing finalizer also opens its own transaction and writes
   telemetry separately (`R/run-finalize.R:386-393,469-502`), while
   reconstruction already owns one (`R/public-api.R:213-230`).

   **Required disposition.** Bind the D6 outcome for valid empty-prefix
   publication and repeat, including what the caller receives when there
   is no state to return. Retain the stop diagnostic check, exact empty
   projection, atomic status change and failure rollback. Verify both
   FAILED and RUNNING with no research packages, plus refusal without
   terminal proof. Distinguish publication from ordinary state repair.

6. **Literal body equality would reject ordinary sourced code.** S5
   (lines 97–101) asks for identical attributes but the spike deliberately
   used `keep.source = FALSE` on both sides
   (`dev/spikes/strategy_helpers/composition/inputs.R:34-38,58-60`).
   I found unequal bodies for a commented, braced function parsed with
   source references and then reparsed from the package's text. Removing
   source metadata alone restored equality.

   **Required disposition.** Exclude non-executable source references
   explicitly from the comparison, preserving executable attributes and
   exact literals. Exercise a normal sourced script with source retention
   enabled, a comment-only change and the independent SOURCE-1 pair.

7. **The format and evidence inventory is incomplete.** S11 says candidate
   rows stay unchanged, S13 adds versions to sweep provenance, and S15
   names no ordinary compact provenance bump (lines 158, 181–185, 198).
   The saved parent, compact row and reproduction key have distinct markers
   (`R/experiment-store-schema.R:1-4`, `R/sweep.R:601-615,2142-2150`,
   `R/sweep-persistence.R:522-532`). A missing field on the candidate
   side is normally treated as unrecorded in `R/promotion-context.R:31-47`.
   An empty dependency set versus a nonempty one could escape comparison.
   S16 also omits a specific two-valid-experiment audit witness required
   by [WS11](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-source-1)
   (macro plan lines 1048–1053).

   **Required disposition.** Distinguish source stored once from compact
   identity carried through selection. Version each changed record and
   refuse stale markers. Require the promotion warning and both recorded
   identities in both directions across the empty/nonempty boundary and
   on a version-only change, in memory and reopened. Check S14's v2 marker
   at extraction and promotion (`R/walk-forward-inspection.R:240,304`,
   `R/rng.R:128-135`) separately from the unchanged pulse rule.

## Independent checks and limits

I read both seeds, both responses, the response review, stage 6, the draft,
the contracts and the local probe and composition evidence. Reviewed
`release/v0.3.0` at `19c05266c99693b8524e58fd34af0d61e86d17bb` plus local
records. Draft SHA-256 `8bb1049f052b0d1469d933af23af30978922eebe536c533522bf8a333e5419ea`.
The package source under R and src agrees with the recorded Cut 51 commit
`1ededc25`. The additional response saw only a summary.

The clash arithmetic checks out. Two shares at 11 and two at 12 leave 954
cash and 1,026 at 18. Four at 11 leave 956 and 1,028. The recorded fault
therefore changes economics as claimed (`dev/spikes/strategy_helpers/composition/review.md:31-42`).
The recorded factory encloses the caller (`composition/compose.R:4-12`).
The proposed separate root frame removes that particular interception.
The original spike establishes no general S8 result. S14 correctly separates
the existing evidence key from future draws (`R/walk-forward-identity.R:128-158`).
The parameter remedy worked for the adjacent double, consistent with the
[canonical bytes contract](../contracts.md#contract-json-durable-bytes).

I ran the following read-only checks from the checkout root with
`Rscript --vanilla -`, Windows x64 R 4.6.1, locale C, debug enabled and
the user library on the path. They source checkout functions directly.
I did not rerun the full spike or a candidate execution.

```r
for (f in c("config-canonical-json","strategy-extract","strategy-preflight",
            "strategy-provenance","signal-strategy","determinism",
            "strategy-schedule","strategy-fn","backtest-config"))
  sys.source(file.path("R", paste0(f,".R")), .GlobalEnv, keep.source=FALSE)
key <- function(f) ledgr_strategy_spec(f)$params$strategy_key
a <- ledgr_signal_strategy(function(ctx) "LONG")
b <- ledgr_signal_strategy(function(ctx) "FLAT")
ka <- key(a)
kb <- key(b)
print(c(identical(ka,kb), identical(ledgr_deparse_one(a),ledgr_deparse_one(b))))
print(environment(ledgr_get_strategy_fn(ka))$fn(NULL))
print(intersect(c("mgcv","nnet"), ledgr_strategy_tier1_search_order()))
print(identical(mgcv::multinom, nnet::multinom))
x <- 1 + .Machine$double.eps
print(identical(ledgr_strategy_extract_parse_json(ledgr_strategy_params_info(list(x=x))$json)$x,x))
f <- eval(parse(text="function(x) { # comment\n x + 1 }",keep.source=TRUE)[[1]])
g <- eval(parse(text=ledgr_deparse_one(f),keep.source=FALSE)[[1]])
print(c(identical(body(f),body(g)),identical(body(utils::removeSource(f)),body(g))))
local({
  min <- function(...) 99
  h <- function(ctx,params) { g <- function(min) min(2,1); g(0) }
  print(h(NULL,NULL))
  environment(h) <- baseenv()
  print(h(NULL,NULL))
})
```

In order I saw equal keys and text, FLAT, both packages, unequal functions,
an exact parameter round trip, unequal then equal bodies, and 99 then 1.

## Separate corroboration by the coordinating Codex session

I ran the checkout at the same commit with Windows R 4.6.1, yyjsonr
0.1.22 and `LEDGR_INTERNAL_DEBUG=1`. I used `Rscript --vanilla -` with
`pkgload::load_all(root, export_all=FALSE, helpers=FALSE, compile=FALSE)`.
I used the nine AAA bars, snapshot, opening and zero costs from
`dev/spikes/strategy_helpers/response_review_probe.R:60-66` in a temporary
DuckDB file. For each row I built a fresh experiment, called
`ledgr_run(exp, params=list(), seed=42, run_id=id)`, read final equity
and `ledgr_run_info()`, then closed the run. Only the signal and ID varied.

| Signal returned by the wrapped function | Run ID | Final equity |
| --- | --- | ---: |
| LONG | first | 1,007 |
| FLAT | second | 1,000 |
| FLAT | first | 1,007 |

All three calls had the same config and source hash prefixes
(`39c59991d59952da` and `6e79bab02eebb23a`). The third call returned
the earlier LONG result. This confirms finding 1 at the public run boundary.

With `function(ctx,params) c(AAA=if (params$threshold>1) 2 else 1)`
on the same fixture, thresholds `1` and `1 + .Machine$double.eps` gave
1,007 and 1,014 on fresh IDs. Reusing the first ID with the second
threshold raised `ledgr_run_hash_mismatch`.

I also checked the shadowing example in S8 directly in R. With the
`research.R` pair, a caller defining `min <- function(a,b) b` before
`move_book(ctx,params$goal)`, a holding of zero and a goal of four,
the original returned two, the spike's `compose()` returned four and a
handwritten S8 function returned two. This checks only that example.
