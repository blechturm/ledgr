PASS

LDG-3307, Type 1 re-review 1, ccbbed60..1a2f32bc. All four round 1 findings are closed. No new consequential assertion gap found in the fixes. Accept all four fixes as-is.

The exact four round 1 replacements were rerun in separate fresh R processes, installed with assignInNamespace() before the shared runner sourced the scratch tests. Both debug settings loaded C:/Users/maxth/ledgr-wt/cut30-shared/lib/ledgr; no load_all or install. Each mutation failed the intended test through value assertions, with zero test errors and skips.

| Round 1 probe | Fixed assertions that detect it | Debug 0: failed tests / expectations | Debug 1: failed tests / expectations |
| --- | --- | ---: | ---: |
| ledgr_projection_slice: add 1000 to feature_values | test-context-feature-path.R:184,186,189,191: literal SMA reads, literal equities, reused versus fresh sweep | 1 / 4 | 1 / 4 |
| ledgr_feature_certify: return the caller's def after successful non-custom certification | test-context-strict-features.R:183: tampered return computes 999 rather than the literal one-session returns | 1 / 1 | 1 / 1 |
| ledgr_history_feature_calculate: set stable_after to requires_bars | test-context-indicator-computation.R:166 and test-context-strict-features.R:79-90: premature values/readiness and premature restart readiness | 2 / 5 | 2 / 5 |
| ledgr_ttr_raw_call: discard params$args$wilder | test-context-ttr-adapter.R:150,163,167: registered variants and the eight-close EMA example | 2 / 4 | 2 / 4 |

Accept as-is: the precompute test anchors the candidate-to-candidate and reuse-to-fresh comparisons in literal reads and equities; neither comparison supplies its own oracle. The tampered built-ins are actually executed through the shared history calculator. The distinct dependency/readiness widths, exact fn windows, LTB-0310 width probe and carried/strict SMA and return series have independent arithmetic expectations. Direct-TTR expectations receive explicit case arguments or literal segment inputs/spans; they do not obtain expected arguments, widths or values from ledgr. The restored EMA segment checks call TTR independently on each segment. As an additional check, discarding params$args$maType at ledgr_ttr_raw_call failed the parity test at line 150 in both debug modes (10 reported expectation failures each). The comparisons therefore detect misforwarded algorithm arguments.

The complete diff changes only the four named test files and LDG-3307's evidence in tickets.yml: 153 insertions, 14 deletions. The remaining edits update counts, results and the explanations of these fixes, including the TTR skip correction. No product, helper, fixture or unrelated test changes. git diff --check passed; the worktree remains unchanged. Scratch tests, scripts and logs are under the temporary directory ldg3307-rereview-834677ed587642509ff2db23e2ae1242. Only this report was written persistently.

Unmodified fourteen-file bundle: 133 tests / 1,682 expectations passed in each debug mode, zero failures, errors or skips. This confirms the revised bundle counts. Elapsed seconds per file follow; concurrent review processes make these descriptive timings. Startup reported unsupported C.UTF-8 locale settings; no test failed on a fixture read.

| File (test- prefix and .R suffix omitted) | Debug 0 | Debug 1 |
| --- | ---: | ---: |
| context-feature-path | 9.18 | 9.24 |
| context-feature-resolution | 2.55 | 2.55 |
| context-indicator-computation | 13.35 | 13.37 |
| context-inspection | 6.62 | 6.70 |
| context-prepared-views | 2.95 | 2.94 |
| context-pulse-data | 13.12 | 12.93 |
| context-strict-features | 13.21 | 13.29 |
| context-ttr-adapter | 17.73 | 17.66 |
| strategy-decision-axis | 10.67 | 10.75 |
| strategy-feature-maps | 3.36 | 3.38 |
| strategy-outputs | 17.84 | 17.73 |
| strategy-provenance | 13.31 | 11.67 |
| strategy-reproducibility | 33.11 | 24.85 |
| strategy-supported-surface | 3.14 | 2.64 |
| Runner total, including overhead | 161.1 | 150.6 |

Checked:

- Round 1 findings 1-4 against the fix diff, tests/README.md, the review brief, relevant contract rule groups and revised ticket evidence; LTB-0310 read, never executed.
- Four original fault probes and an extra maType forwarding probe, each with debug 0 and 1; independent arithmetic and direct-TTR oracles, including segment restarts.
- Unmodified bundle controls in both modes, revised counts, per-file timings, diff scope and unchanged worktree.
