# Independent check of audit 0358fd449

No additional unowned change appeared in the compared evidence between 40343f75 and 5bec69a3e. The 139 pin differences below remain unexplained.
The [corrected keyed values](E:/ledgr-tmp/pin-port-all/prep23/review-2/walk/keyed_values.csv) and [port records](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/port_review.csv) supersede review 1. Earlier evidence remains intact.

1. **Walk-forward attribution.** The [comparator](pin_direct_3_compare.py) and both documents separate the 139 fields with blank owners. Their state is “different from the pin, equal on both current builds, downstream of demonstrated price differences, not replayed”.
   Total differences stay at 233. Attributed differences fall from 233 to 40. Cut 44 falls from 179 to 40 reproduced prices. Downstream fields assigned to Cut 44 fall from 139 to 0 and open downstream fields rise from 0 to 139.
   Attributed counts change from 39 to 0 in equity, 8 to 4 in ledger, 60 to 0 in reconciliation and 90 to 0 in scores. The open fields comprise 39, 4, 60 and 36 respectively.
   The [ten largest](comparison3_downstream_largest.csv) are in [comparison 3](direct_comparisons.md#3-recorded-two-fold-selection). The largest relative change is 5.7566653e-8 for fold 1 training annualized return, candidate `large`. Relative size divides absolute change by the absolute pin value.

2. **Seed attribution.** Unqualified Cut 54 assignments fall from 54 to 0. Provisional assignments rise from 0 to 54, based on field and ticket. I neither regenerated the seed rule nor replayed the opening, cost chain or fold carry.

3. **Port counts.** Integrated matches fall from 11,082 to 11,000. Identified paired absences rise from 0 to 82, comprising 76 ledger and six diagnostic columns. The earlier build retains 10,794 matched records and zero identified all-missing columns.
   Within the four openings, matches fall from 296 to 214. Ledger matches fall from 124 to 48 and full diagnostic matches from 80 to 74. Paired absences rise from 0 to 76 and 0 to 6 respectively.
   For `reconciliation_stop`, matches change from 74 to 55 and paired absences from 0 to 19. For each of `s4_cash_quantity_refused`, `s4_cash_refused` and `s4_quantity_refused`, they change from 74 to 53 and 0 to 21.
   [Opening cells](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/reader_values.csv) confirm 142 value-bearing columns. The other 72 matches are decision summaries. Neither build has an established value-bearing total across the port. Both retain 523 open attributions.

4. **Retention and scope.** The [closing table](maintainer_table.md#open-work-and-unavailable-evidence) separates untested work from unavailable evidence. The tracing control covers retained public fields only.
   I rebuilt and ran the [build comparator and opening joins](pin_integrated_compare.py) from saved inputs. All 657,567 keyed capture fields and 2,067 keyed opening fields retained their classifications. Both sets of guards detected substitution, removal and duplication.
   Only existing evidence was used. No package workloads ran and no commit was made.
