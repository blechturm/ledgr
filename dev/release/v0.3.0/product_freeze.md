# Product freeze, v0.3.0 (2027-01-02)

Role: record. **Accepted by the maintainer** in the seventy-first message
([decisions](maintainer_decisions_2027-01-02.md)); asked for in [freeze_request.md](freeze_request.md).

## Frozen product

| Part | Identity |
| --- | --- |
| Commit | `e913cfc86ab01cc5eb8657063c5357e93229a2c4` on `integration/v0.3.0` |
| Whole tree | `5a799c65d5e66a1a9a92f4fa620347c22de5ab54` |
| `R/` | `28d82df93b5a7b1f2fc76834abf0e473b807ed1f` |
| `src/` | `b8e90af3c4a5592f4e411e01c2cc7ccfc0699a1a` |
| `NAMESPACE` | `479086294008efabc2214420bfc2889c7eef940a` |
| `DESCRIPTION` (version 0.3.0) | `371dbe2c426e4a798392a2f671c109978dac2d89` |

The last four parts are the same objects in the qualified candidate `ebc9cb24a`. Since then only
`NEWS.md` and records changed. Hosted run 53283804704 on the frozen commit passed: lint, the
Ubuntu package check and the minimal-dependency check.

## Rules

- **Frozen:** package code, public functions, economics, version, identities, stored formats.
- **Open under their own reviews:** documentation, help text, examples, Cut 74. Help edits change
  `R/` comments, so the `R/` identity above will move; each such change must show that no function
  body, default, export or identity moved.
- **A change in behaviour** needs the maintainer's explicit approval and an assessment of the
  qualification evidence it affects.
- **Before publication, still mandatory:** worker memory and H1, against this product.
- `release/v0.3.0` stays at `4168ab82`. The freeze authorizes no merge or push there.

## Accepted with the freeze

**Comparison with v0.2.2.** The verdict stays `GATE_DIFFERS`. All limits in the freeze request stand.

| Cause | Differences |
| --- | --- |
| Proven | Order of cash postings inside a pulse (Cut 57); last digits of cash and what follows from it in the single runs (Cut 50); recorded candidate seeds (`b41c7aeea`) |
| Inferred | Two sweep candidates: same final equity as a proven single run, not replayed themselves |
| Unresolved | Last digits of metrics in the other two sweep candidates and 37 of 702 walk-forward metric values; at most 3.7e-15 relative; consistent with Cut 50, no proof |

No further v0.2.2 runs are requested.

**Reconstruction memory.** Closed as completed on the existing evidence. The measured peaks, output
sizes and limits stay in their records. Nobody may claim that reconstruction uses a bounded
workspace; the question stays in Horizon.

**`ledgr_dsr()` message.** Check 68.47 fails on the wording in both debug modes and stays recorded
as a failure ([revalidation](revalidation_q15.md)). The refusal itself is right and stays. The
documentation cut states what the message gets wrong; the wording is corrected in v0.3.1.
