# LDG-3463: why 25 identities of the terminal fixture changed

Role: evidence record, release lead, 2027-01-01. Not yet reviewed and not
accepted. It proposes no change to the reference file. The Type 1 review, the
transition record with its checkers, and the maintainer's acceptance follow.

**Result.** On the candidate `ebc9cb24a`, 25 values differ from the reference
of 2026-12-21, all of them identities. All 25 trace to one edit of the test
strategy and four accepted commits. Nothing is unexplained. Every economic
value, the output schema and all 27 assertions equal the reference.

## The run

`run_release.R --release terminal` without `--accept`, from a clean clone of
`ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`, debug on, R 4.6.1, DuckDB 2.0.1,
53 seconds.

| Check | Result |
| --- | --- |
| Stages | 16 of 16 completed |
| Assertions | 27 of 27 pass |
| Reopened run, and retry after an interruption, against the straight run | identical |
| Differences from the reference | 25, all identity fields |
| Against the diagnostic run of 2026-12-29 on `f305e6fc` | same 25 paths, same old and new values |
| Exit | 1, "Terminal record differs from its oracle": expected until the transition is accepted |
| Reference file blob | `f2563a8c7822d37390eaf62149a9eda002f3ed49` before and after |

## How each change was located

The fixture's own code ran on installed builds between `bdf950b9d` (the commit
that set the reference) and `1f6825de9`, by bisection over the commits on the
integration line that touch package code. For each of the 25 paths, the chain
of found changes starts at the reference's value, has no gap, and ends at the
candidate's value. The definitive run closes the last stretch to `ebc9cb24a`.

Limit: an identity that changed and changed back between two equal probes
would stay unseen. It could not affect the candidate's values.

## The six families

| Identity | Paths | Changed by | What changed |
| --- | --- | --- | --- |
| `strategy_source_hash` | 4 | Fixture edit, LDG-3462 (Cut 71) | The strategy text: `getOption()`, which strategy admission refuses, became `findRestart()`. Same build, old and new text: only this hash and `config_hash` move |
| `strategy_params_hash` | 4 | `b41c7aeea`, Cut 54 | The hash covers typed parameter values instead of their JSON text |
| `feature_set_hash` | 4 | `2b5a36fd6`, Cut 55 | The hash covers a typed record instead of JSON text. The fixture declares no features, so the input is the empty set before and after |
| `risk_chain_hash` | 4 | `2b5a36fd6`, Cut 55 | The same change of encoding. The input is the default "no risk rule" before and after |
| `snapshot_hash` | 5 | `e8287b3bd`, Cut 57 | Snapshot hash rule 5 became rule 6. Cut 57 states that snapshot hashes change even without facts |
| `config_hash` | 4 | All of the above, and `36d210b87`, Cut 52 | It contains the other identities. Cut 52 also replaced the strategy text in the configuration by the admitted strategy's digest ("New strategy keys change config … identities") and kept rule 7; Cut 54 moved the configuration rule to 8, Cut 55 to 9 |

**Direct check of three families.** The fixture's own inputs, given to the
old and the new hash function on installed builds, reproduce the recorded
values: the empty feature set, the default risk rule, and the parameters of
both arms. Their inputs did not change; only the encoding did.
`config_hash` was not recomputed by hand. Its explanation rests on the
bisection, the change to its inputs and the accepted cut texts.

The feature engine version, which Cut 75 moved, is not among the 25: the
terminal record does not contain it.

## Evidence

Outside the repository, `E:/ledgr-tmp/ldg3463`: `definitive-ebc9cb24a/`
(diagnostic, 25 differences, build record), `attribute.py`, `attribute.log`,
`moves.csv`, `probe.R`, `family.R`. They go into the repository with the
transition record.

## Still to do

1. The transition record and the read-only target in both checkers, with the
   refusal witnesses the ticket names.
2. One independent Type 1 review of this evidence and that record.
3. The maintainer's acceptance. The reference file stays as it is.
