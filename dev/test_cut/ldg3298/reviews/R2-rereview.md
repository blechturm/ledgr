CHANGES_REQUIRED

| Earlier finding | Status | Evidence |
| --- | --- | --- |
| R2-1 | accepted by decision | FIX_BRIEF_2 decision 1 accepts the overlap/reverse-layout narrowing recorded in F5-response-1. The stopped reason holds. |
| R2-2 | fixed | LTB-0173 restores BBB's day-7 close of 40, equity ending at 1344, both freeze exits and the interrupted/restarted comparison. |
| R2-3 | fixed | Round-2 decision 2 supersedes the earlier stop. LTB-0171 restores the injected terminal failure, unchanged replayed holdings/cash/lots, and absent equity/completion rows. The opening-position ledger row predates the failed fold. |
| R2-4 | accepted by decision | FIX_BRIEF_2 decision 1 accepts the post-DISPOSITION losses recorded in F5-response-1. The integrator's records still need reconciliation (R2-N2). |
| R2-5 | fixed | N2 restores the original public witness as LTB-0072; F5's fast LTB-1311 also checks the public fields, two positions and three persisted equity rows. |
| R2-6 | fixed | F5 records both LCL-0809 and LCL-0810. N2 names the gate/validator assertions under LCL-0258 and zero writes under LCL-1516; the catalogue-count narrowing is accepted by FIX_BRIEF_2 decision 1. |
| R2-7 | fixed | N2 declarations now match the per-block detections in its preview, excluding the reported losses. |
| R2-8 | fixed | The named pointers resolve, bundle attribution is removed, and the budget narration is replaced. |
| R2-9 | not fixed | The stopped reason holds: no contract clause supports LCL-1527's collapse scope, and neither fix brief resolves its accepted keep. NEEDS_TYPE_2 remains; the unrelated anchor still cannot count as contract coverage. |
| Earlier table: LCL-0482 | accepted by decision | FIX_BRIEF_2 decision 1 accepts the recorded no-JSON-parse loss. |
| Earlier table: LCL-0531 | accepted by decision | FIX_BRIEF_2 decision 1 accepts the recorded typed-row/helper-scan losses; the remaining binding detector exists, but F5's pointer is stale (R2-N3). |

1. R2-N1 (major) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-finalisation.R:1783. Moving LTB-0158 to review also moves LTB-0032's cheap cash-policy identity/hash assertions and LTB-0159's constructor/refusal assertions out of fast. Neither has a fast detector; F5 ledger rows 97 and 104 still label them fast. FIX_BRIEF_1 decision 4 explicitly covers targets moved by a merge. Split these cheap assertions into fast blocks with their own claims and correct the ledger/profiles, while retaining the authorized review target.

2. R2-N2 (minor) — C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/integrator.csv:7. LCL-0043/0051/0044/0058 still end as full absorptions, and C:/Users/maxth/ledgr-wt/l98-rev/tests/claims.yml:873 and :1497 still promise the accepted-away post-DISPOSITION cases. Record the accepted narrowed ends and acceptance notes, and remove those unsupported promises from LCL-0169/LCL-0278's scopes.

3. R2-N3 (minor) — C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/F5.csv:44. The LCL-0531 row still credits deleted test-store-gate-contracts.R / LTB-0259 / LCL-0257 with the literal sizing-rule binding. Round 1 moved that assertion to fast LTB-1531 / LCL-1531 in test-persistence-current-format.R; LTB-0259 now checks its type, not its value. Update the destination, claim end, assertion and report to the real detector, retaining the accepted narrowing.

Verification: all 17 F5/N2 files pass against cut29-lib with debug off; 14 affected blocks pass with debug on. The shared state blocks pass in both execution orders. No round-2 review moves or changed frozen F5/N2 oracle files were found. Repository status remains clean.
