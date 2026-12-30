# Original union sweeps · preparation 34

Both original strategies were refused on integrated 5bec69a3e at experiment admission. The pin 7f65733f ran both original recipes and reproduced all 23 retained table digests.
This establishes the admission change. Original-sweep execution parity remains untested on integrated.

| Original recipe | Pin | Integrated |
| --- | --- | --- |
| `witness_prefix_reads_sweep` | Original sweep and prefix observer ran; 12 table digests reproduced | Strategy refused before sweep or prefix observer |
| `witness_sweep` | Original sweep ran; 11 table digests reproduced | Strategy refused before sweep |

[Exact outcomes](E:/ledgr-tmp/pin-port-all/prep34/unions/integrated/outcomes.csv) retain the full condition chain and message for each recipe. The primary class is `ledgr_strategy_tier3`, followed by `ledgr_strategy_preflight_error`.
Both messages say the unresolved symbol `kept` resolves to user data. The original strategy captures that mutable environment and retains its first pulse context.
The independent check record `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_check8.md` distinguishes three facts. The pin scanner missed `kept` in the original and assigned Tier 2 on ambient RNG. A control that explicitly read `kept` still passed under the pin implementation's Tier 2 policy for resolved mutable objects (`7f65733f:R/strategy-preflight.R:335 to 344`), although the pin's published contract named immutable captures.
The stricter integrated contract explicitly refuses implicit captured data and Tier 3 before registration or candidate execution (`inst/design/contracts.md:2832 to 2841`). The binding rule was introduced in `0e07ad5a9` and activated in `36d210b87`, Cut 52 WS86 LDG-3377 (tickets.yml lines 25692 to 25709).
The refusal is a contracted compatibility change. Expressing the strategy today requires a rewritten recipe using declared typed state or causal inputs. That rewrite earns no original-execution credit.
The standalone check used the original `lw_surface_exp()` before entering the recipe's internal observation hooks. No strategy substitution was made.

The [runner](pin_parity_34_unions.R) uses the recorded source and installed libraries in separate sessions. The pin retains the original memory-sink and prefix observation hooks.
[Full pin digests](E:/ledgr-tmp/pin-port-all/prep34/unions/pin-verified/digests.csv) cover sweep rows, attributes, returns, trades, memory tables, RNG and the prefix trace. Every digest matched before any regenerated pin value was used.
Both pin sweeps reproduced sorted members `172240c4…` and `68136c1c…` and the recorded union hash `6bd97ac22251b24d6e6546cfa598607fa8ca8279fdfb1d87d3973026f9886211`.
The original four candidate executions have no integrated counterpart. There is no cross-build equality credit for their outcomes or unions.
The earlier [precompute substitution](E:/ledgr-tmp/pin-port-all/prep22/union/union_values.csv) remains a separate witness. Its current members and hash do not establish original-sweep execution.

[Pin probes](E:/ledgr-tmp/pin-port-all/prep34/unions/pin-verified/guards.csv) changed a union member and failed the hash check in each recipe.
[Saved-result probes](E:/ledgr-tmp/pin-port-all/prep34/checks/final/guards.csv) changed the recorded integrated refusal class and failed the admission check for each recipe.
Integrated admission took 2.572 seconds. The first pin command took 3.478 seconds and stopped while reading the canonical hash wrapper, after the first recipe's digests matched.
I corrected the wrapper extraction. The verified pin command took 5.279 seconds and both recipes completed. This was an audit extraction correction.

The other 45 current unions remain unavailable and were outside this commission. Internal assertions, endpoint discovery and worker evidence were not investigated.
The applicable release-candidate comparison remains mandatory.
