# WS97 · Private parameter storage

Windows, R 4.6.1, DuckDB 2.0.1. Byte-compiled disposable package from
the Cut 54 working tree over c5914141. These checks cover isolated storage.
The live run, sweep and promotion switches retain their own proof obligations.

## Detecting checks

The [storage topic](../../tests/testthat/test-native-parameter-storage.R)
checks plain R values, SQL columns and an independently priced three-bar
strategy. Buying 1, 2 or 3 shares on the next bar at 11 and marking at 12
adds 1, 2 or 3 to 1,000 cash. Only the two requested results are saved.
A second isolated map exercises shared links and a mapping-only failure.
The damage cases roll back separately. A payload-entry trap first fires on
a good read, then stays behind every SQL refusal. The old-format and
catalogue witnesses start from [independent rows](../../tests/testthat/fixtures/persistence-current-format/PROVENANCE.md).

In a disposable R process replace the parent ID in
`ledgr_parameter_bindings` with a constant on write and read, then repeat
the topic. The wrong-parent control alone failed. Restoring the binding
passed all 131 checks. The debug-on installed test run passed 1,270
expectations across nine topics with no warnings, failures or skips.
Use the [suite instructions](../../tests/README.md) with the filter
`native-parameter|execution-and-feature-identity|persistence-current-format|persistence-connections|verification-store-and-codebase-gates|snapshot-open-and-trust|fills-and-sweep-restoration|snapshot-identity-and-verification`.

## One end-to-end observation

Run [product.R](../spikes/native_layout/product.R) with `Rscript --vanilla`
against the installed checkout. With debug off, create the
[six-bar sealed fixture](../spikes/native_layout/probe.R)
and construct the [1,000 pairs](../spikes/native_layout/runner.R) using
the package constructor and fingerprints. In one transaction publish
members 1–1,000 twice under sweep parent `case`, strategy then feature.
Close, copy, force snapshot verification and compare the recomputed root.
Read both roles in request order and check exact R values including zero
sign and attribute order. Read only the last feature separately.

The original file occupied 2,633,728 bytes and the closed file 4,468,736.
The root was unchanged. All 2,000 records and the selective read matched.
One elapsed observation in seconds gave 0.39 for admission and fingerprints,
0.19 for writing 21,000 nodes with headers, 0.55 for full checked recovery
and 0.02 for the selective read. These are isolated costs on this machine.
They exclude the sweep parent, metrics and execution and give no release ratio.

Projection groups nodes once by owner with a bounded breadth-first traversal.
The two bulk appends share the parent transaction. Recovery uses a registered
key batch, one grouped SQL bound check and one ordered payload read. A
radix ordering indexes siblings once. Root order and factor dictionaries
are local to each record and factor respectively. Per-record hash calls
and bottom-up node assembly handle heterogeneous R values. Labels and
temporal fractions are checked in bulk. Check each definition vector's
integer type before combining values can hide a type difference, and
uniqueness within a member because candidates may share definitions.
There is no per-candidate
query, per-leaf data frame, repeated scan per owner or change to pulse work.
