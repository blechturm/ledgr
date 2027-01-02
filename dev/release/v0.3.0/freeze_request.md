# Product freeze request, v0.3.0 (2027-01-02, 11:28)

Role: request of the release lead to the maintainer. **Accepted** on 2027-01-02, see [product_freeze.md](product_freeze.md). Text as sent.

**Proposed frozen product:** `integration/v0.3.0` at `e913cfc86`. Its package code equals the
qualified candidate `ebc9cb24a`; since then only `NEWS.md` and records changed.

## What freezes, and what stays open

- **Frozen:** package code, public functions, economics, version, identities and stored formats
  (macro plan, "Remaining order", row Freeze).
- **Open under their own reviews:** documentation, help text and examples (stage E); the
  certification and publication tooling (Cut 74). The one commit that is certified and published
  comes after both. Any change to package behaviour reopens the freeze through the maintainer.

## Prerequisites

| Prerequisite | State |
| --- | --- |
| Cuts | All closed except Cut 74 |
| Checks on the candidate | Windows and Ubuntu package checks, whole suite, debug comparison, dependency floors: passed ([q15](qualification_q15.md), [floors](qualification_q15_floors.md)) |
| Hosted checks at `e913cfc86` | Running when this was written; the freeze takes effect only if they pass |
| Revalidation of Cuts 63, 65, 68 and the WS11b list | Done; one line fails, on the wording of a refusal ([record](revalidation_q15.md)) |
| Terminal identity transition (LDG-3463) | Accepted |
| Performance campaign | Run; the two misses were accepted for v0.3.0 and their costs are in `NEWS.md` |
| Comparison with the earlier integrated build | 747,752 values agree; 1,041 differ, each with a confirmed owner |
| Dense reference | Equal |
| v0.2.2, public | Done |
| v0.2.2, private Sharadar workloads | 15 of 15 tables compared; see below |
| Worker memory and H1 | Not done. Mandatory before publication (seventieth message) |

## Private comparison with v0.2.2

Gate 638bb49, its last change reviewed SOUND. Record SHA-256 `5e3813c7…6814`; the first record
(`b45e24c1…5e19`) is unchanged, and its 13 tables read the same in both.

- **Identical:** every fill of the four single runs (28,540; 28,609; 10,703; 10,550) and, in all
  26 folds, the selected candidate.
- **Different with a proven cause:** the order of cash postings inside a pulse (Cut 57, `e8287b3bd`);
  the last digits of cash and of what follows from it (Cut 50, `b9fa01adf`); the recorded
  candidate seeds (`b41c7aeea`), which no strategy here uses.
- **Different, cause likely but not proven:** last digits of metrics in two of the four sweep
  candidates, and 37 of 702 walk-forward metric values. The largest relative difference is
  3.7e-15. They fit Cut 50. The other two sweep candidates end on exactly the same final equity
  as a proven single run, on both builds; they were not replayed themselves. A proof needs new
  v0.2.2 runs, because the frozen reference holds no cash series for these candidates.
- **Aggregate record:** `dev/audit/ws3_ws9/parity/private_v022/` on the audit branch at `a83a34676`.

## Limits of the comparisons

- Against the pin, 124 columns are explained only in part and 20 cannot be compared, because
  the failed run has no end point. The two original union sweeps are refused before they start.
- Internal assertions and recipes that were never ported, missing end points and most historical
  worker fields were not compared.
- On the candidate, 161,014 values are missing on both sides, 14,746 have no counterpart and 1,239
  raw-table scopes are untested. None of these counts as agreement.
- **Correction to update 140:** it called 139 walk-forward differences against the pin open. They
  were reproduced bit for bit on 2026-12-30 ([check 7](parity_check7.md)). 24 of them rest on
  inferred training fills.

## Questions to the maintainer

1. Accept the comparison result with these limits and the unproven last digits.
2. Freeze the product at `e913cfc86` as described.
3. Close the reconstruction memory item as done.
4. Document the misleading `ledgr_dsr()` message now and correct it in v0.3.1.

H1 is not part of this request. Its contract also needs the sweep dispatch check and the read-side
peak of the decision trace; the scripts that did this for Cuts 52 to 56 have not been found. The
question on the run ID and the window follows when that is settled.
