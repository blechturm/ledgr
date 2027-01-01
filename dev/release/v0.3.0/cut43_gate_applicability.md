# The gate calibration of 2026-12-31 still applies, 2027-01-01

Role: record. Statement of the release lead for the row `cut43_gate` of the
campaign, as the launch note asks for. It compares the calibration's own
captures with the precheck of 2027-01-01, 11:22, taken by WS3/WS9 on the final
sheet (campaign branch `12c53feb0`). SHA-256 of that precheck:
`b12b7dbcf62ceda71dc45f63a32f2f0dfc44c4a5235d1fb39105c84cb050656e`.

**Result: it applies.** The release candidate
`ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6` may be measured against the base
`1c07054f87229dcc99bc8fdce5f94f2b55b6da3a` with this calibration.

| Compared | Result |
| --- | --- |
| Precheck then and now, 329 entries each | 317 equal. The 12 others name the candidate (commit, four trees, two file counts) or the place of the record (checkout, label, output folder, its name, attempt) |
| Base commit and trees, compiler, R, packages and their locations, registry, stores, thread and debug variables, host | Equal |
| Window capture then, precheck now | Also different, as expected for a capture by day: mode, power plan, processor mask, DuckDB threads (24 without the mask, 16 with it) and the command |
| Six harness files and four protocol files, SHA-256 against the frozen copies of the calibration | All ten equal |
| Campaign checkout | Clean |
| Work labels of the ten cells on the candidate | Equal to the calibration, run by WS3/WS9 under the mask |

**What this does not cover.** The window capture at the launch must show mode
`window`, mask 65535 and 16 DuckDB threads; the launcher stops if the capture
fails. The five limits the maintainer accepted for this run (fiftieth message of
2027-01-01) stay as they are. The statement ends if the candidate, the registry,
the stores, a package or one of the ten files changes.

The captures hold local paths and stay on the host.
