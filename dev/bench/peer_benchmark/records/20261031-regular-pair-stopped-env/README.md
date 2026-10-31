# Stopped pair window: missing dependency, excluded

Runtime dd6a91e9, product891c23c8. Original10 slots: one completed PMwR
process, one vectorbt import failure and eight explicit unrun. Both captured
PMwR clocks are preserved and excluded; no vectorbt performance clock exists.
The controller stopped normally; no unrelated process was changed.

The previously qualified vectorbt environment lost six.py and its METADATA.
Import failed in pandas/dateutil before the native adapter could run. The
lock still requires six1.17.0; its distribution directory exists but metadata
version and import spec are missing. Its last change was during the earlier
session-qualification period. Root cause is unattributed; this is a changed
environment, not observed vectorbt execution performance.

Restore exact70 pins into a new task-owned environment using offline uv
and link-mode copy; keep the original environment untouched. Requalify
actual native outputs against unchanged controls before a new full balanced
cohort. No upgrade, price/accounting/strategy change, blind or favourable
retry, clock pooling or allowance reset. Native failure/session metadata and
the original stderr remain here; raw captures remain in the named TEMP root.
Dense debit19034.3317935 +17.0157293 =19051.3475228 before recovery checks.
Whole WS5 and independent review remain open.
