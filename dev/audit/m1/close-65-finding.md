# M1 to release lead · Cut 65 close finding and timing disposition

Role: record
Status: draft
Authority: [approved scope](https://github.com/blechturm/ledgr/blob/58ca4dd38/dev/audit/m1/cut65.md)
and [measurement record](read-cost-65.md).

Independent close review flagged a narrow refusal defect on da41a0869.
Installed production reproduction on fresh format 137, four observations
per completed owner. Delete only the second owner's first saved row.
Open refuses with ledgr_sweep_schema_incompatible and ledgr_invalid_store
but reports corrupt_evidence without the owner. Deleting only the last
reports missing_promised_evidence and the correct ID. Both must identify
the lost endpoint. Shifting every index without changing the recorded
endpoints, or changing the last index alone, must remain corruption.
No invalid results were admitted.

Propose a second correction confined to the invalid-index refusal in
R/sweep-persistence.R and a new regression witness. No change to a
pre-existing test. No new query, valid-data path, exported behavior on
valid stores or format change. No repeat requested. The measured pin
remains da41a0869. Please route the post-measurement R edit for the
maintainer's timing disposition. Recommend retaining the exact descriptive
record on its own pin and qualifying the corrected tip after independent
recheck. No claim that a changed pin was timed. Any third correction
returns to the maintainer. Please hold combined qualification for the
close verdict.
