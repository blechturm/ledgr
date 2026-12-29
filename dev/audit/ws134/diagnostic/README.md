# LDG-3462 diagnostic terminal-fixture run (2026-12-29)

One full run of `run_release.R --release terminal` with no `--accept`, from a
clean clone of the diagnostic candidate `candidate/v0.3.0-c71diag` at
`f305e6fc` (integration `3c64111e` plus this cut). Debug on. The run
uses 504 sessions and 30 instruments.

| Check | Result |
| --- | --- |
| Original pin blob before and after | `f2563a8c…` both; clean working tree |
| Stages | All 16 completed, from build provenance through oracle comparison |
| Interruption | FAILED at 1998-07-17T21:00:00Z, no partial output; rollback rows verified |
| Reopen and straight/retry parity | Exact: 678 events, 504 equity rows, 17,017 diagnostics |
| Equity run IDs | Checked on each arm before stripping |
| Existing assertions | **All 27 pass** (economic, valuation, terminal outcomes, warnings) |
| Normalized output schema | **Identical** to the pin |
| Outputs (events, equity, diagnostics, valuation, outcomes, warnings) | **Identical** to the pin: no difference outside identity fields |
| Oracle comparison | Refused, as expected: 25 differences, all identity fields ([diff](terminal_diff.csv)) |

## The 25 identity differences

| Field | Paths | Expected by the proposal? |
| --- | --- | --- |
| `strategy_source_hash` | straight, reopened, interrupted, resumed | Yes: the fixture strategy changed (`getOption()` replaced by a restart) |
| `config_hash` | four arms | Yes: it includes the strategy digest |
| `snapshot_hash` | `/snapshot` and four arms | No |
| `strategy_params_hash` | four arms | No |
| `risk_chain_hash` | four arms | No |
| `feature_set_hash` | four arms | No |

The pin was last updated at `bdf950b9` (Cut 49, 2026-12-21). Accepted
identity transitions landed after it:
- native snapshot rule 6 (Cut 57);
- typed parameters and PARAM-1 (Cut 54);
- native representation and typed experiment identity (Cuts 55–57).

The 17 extra differences are consistent with those transitions, but they
are **not yet attributed field by field**. Under the accepted proposal they
are a finding for the maintainer's separate disposition. No reference value
was changed.
