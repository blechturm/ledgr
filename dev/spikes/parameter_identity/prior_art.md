# Prior art · How much serialization does ledgr need to own?

2026-12-22 · Research for [native representation](../../../inst/design/rfc/README.md#native-representation)
after the [seven decisions](../../../inst/design/rfc/rfc_native_representation_v0_2_3_maintainer_decisions.md).
Exploratory library probes, no new product format or change to the three spike verdicts.

**Recommendation.** Keep one queryable DuckDB record. Reconstruct only allowed
values. Let base R serialize a normalized in-memory projection for the private
fingerprint, using `digest` with explicit version 2 and automatic header skipping
as the first option to qualify. Discard those bytes. Retain the bespoke writer as
a research alternative only if this simpler path fails a concrete requirement.
No new dependency. No R object decoder on the shared-file path.

## What other projects solved

| Precedent | Reuse or limit |
| --- | --- |
| [R Internals, serialization](https://cran.r-project.org/doc/manuals/r-release/R-ints.html#Serialization-Formats) and [serialize](https://stat.ethz.ch/R-manual/R-devel/library/base/html/serialize.html) | RDS and raw serialization share the underlying machinery. Version 2 XDR supplies types, lengths, order and big-endian numbers. R warns the format can evolve. Reading an object back and producing identical bytes are different promises. |
| [digest manual](https://cran.r-project.org/web/packages/digest/refman/digest.html) and [source](https://github.com/eddelbuettel/digest/blob/master/R/digest.R) | `digest(x, algo = "sha256", serializeVersion = 2L, skip = "auto")` already omits the binary v2 header. Pin the argument regardless of session options. Use the supported interface rather than hand-slicing production bytes. |
| [targets portability issue](https://github.com/ropensci/targets/issues/1244) and [resolution](https://docs.ropensci.org/targets/news/index.html) | Version 3 encoding metadata survived the old skip and could invalidate a pipeline after a move. The project changed its object hashing path. [secretbase](https://cran.r-project.org/web/packages/secretbase/refman/secretbase.html) documents skipping v3 headers. Borrow the distinction between object hashing and [target storage](https://docs.ropensci.org/targets/reference/tar_option_set.html). Retain ledgr's SHA-256. |
| [rlang hash](https://rlang.r-lib.org/reference/hash.html) | Reproducibility has endianness and package-version qualifications. The installed version merged the two zero signs. Unsuitable for the accepted distinction. |
| [Arrow R metadata](https://arrow.apache.org/docs/r/articles/metadata.html) | Feather and Parquet store typed tables. Arrow R uses schema metadata to recover R-specific attributes, understood by participating readers. Preserve the necessary metadata explicitly in ledgr tables. |
| [ArtifactDB uzuki2](https://github.com/ArtifactDB/uzuki2) | A close precedent for portable nested R lists, vectors, names, missing values and NULL. Borrow the restricted value model and validation discipline. Its HDF5/JSON containers and external references add nothing required here. |
| [qs2 and qdata](https://github.com/qsbase/qs2) | Fast object storage and a separate data-only representation. Replacing unsupported objects with NULL would lose meaning. Another file codec still needs ledgr admission, queryable fields and a durable identity rule. |
| [DuckDB R mappings](https://r.duckdb.org/reference/duckdb_types.html), [VARIANT](https://duckdb.org/docs/2.0/sql/data_types/variant) and [utility functions](https://duckdb.org/docs/2.0/sql/functions/utility) | Use regular columns and homogeneous LISTs. STRUCT fits fixed records. VARIANT object keys sort. DuckDB's general `hash()` can change across releases. Neither supplies ledgr's ordered identity contract. |

## What ran

Windows, checkout `c4393f9c` with package sources unchanged from `54fc8c27`.
R 4.6.0 and 4.6.1, checked ledgr 0.3.0, digest 0.6.39, rlang 1.3.0,
DuckDB 2.0.1, DBI 1.3.0, UTC, debug on, one OpenBLAS thread. Builds
for ledgr and DBI used 4.6.1 and DuckDB reported 4.6.2. Older runtimes
warned. Arrow R, qs2, targets and uzuki2 were literature comparisons only.

**[Identity probe](probe_reuse.R).** Run `Rscript --vanilla <absolute-script> profile`
on each patch. [Spike 1](charter_v2.md#L33-L38) explicitly compared complete
bytes. On one mixed record, the raw SHA-256 prefixes differed (`354e1efa`
and `3db7718f`). Both v2 digests began `74f5c1a9` and matched direct SHA-256
of the bytes after the 14-byte header. Using `base-only` prints complete
hex for that record without loading packages. Comparing after 28 hex
characters gave identical bodies on 4.2.0, 4.3.0, 4.3.1, 4.5.0, 4.5.2,
4.6.0 and 4.6.1. Older versions give historical context only.

- The existing [parameter hash](../../../R/strategy-provenance.R#L35-L55)
  merged reversed named weights. Digesting the admitted values separated
  them. V2 also distinguished list/vector, missing type, scalar names,
  NULL/empty and signed zero. An integer sequence and its materialized
  copy were equal under v2. V3 gave different bytes on the same host.
- **Normalize first.** Equivalent factors with reversed attribute order and
  equivalent UTF-8/Latin-1 strings each differed. Rebuilding the factor in
  a fixed attribute order and transcoding the strings restored equal hashes.
  No generic library decides which names or order affect execution.
- Median µs for encoding plus SHA-256 on R 4.6.1 were 13.2 versus 54.1
  for one quantity, 14.6 versus 561.6 for a synthetic 100-ID configuration
  slice (digest v2 versus the original [typed writer](encoding.R)). Six
  alternating warmed batches, 2,000 or 250 calls. The prototype performs
  some validation, the digest call receives prepared values. No complete
  normalization, optimized writer, database or end-to-end speed comparison.

**[Storage probe](../native_persistence/probe_reuse.R).** Run `Rscript --vanilla
<absolute-script>` for local checks. For exchange pass one new absolute
DuckDB path to the sender then the same path to the other patch. Reverse
with a new path. Only self-generated local bytes are deserialized.
The research DB contains no ledgr tables.

- Uncompressed RDS v2 matched the raw stream. BLOB storage, close, copy
  and read-only reopen preserved the bytes and value. SQL could select the
  row but could not inspect weights inside it through ordinary typed access.
  General deserialization would precede ledgr's value checks.
- DuckDB preserved Date, whole-second UTC POSIXct, factor with unused level,
  double lists with decimal, signed zero, missing, empty and NULL rows.
  SQL filtered on `w[1]`. Vector names disappeared. Adding parallel names
  restored the weights but gave an unnamed empty vector a names attribute.
  A names-present flag restored the full column list and digest in both
  transfer directions (`67dd57d1`). One factor dictionary served one column.
- Through DuckDB COPY and read_parquet the factor became character. Arrow R's
  metadata round trip was not tested. VARIANT reordered the object keys
  `z,a` to `a,z`. STRUCT retained order. Mixed integer and double SQL list
  elements became doubles. A heterogeneous R list still needs child types.

## Consequence for seed v2

Keep ledgr's part small. Define which fields enter each identity and a fixed
construction for allowed values, including class attributes, text, names,
missingness, order, version and domain. Apply the same effective values
to execution and recovery. Use typed columns for known fields, one vector
per homogeneous leaf where practical, and ordered links only for nested
lists. Preserve per-value factor levels when dictionaries differ. Keep
the sealed market-data path separate. Never persist a second object copy
just to compute a fingerprint.

Before choosing v2 serialization, verify independent expected fingerprints
on supported platforms, including locale and encoding differences, and
recompute from actual restored records through promotion and precompute.
Pin the projection and encoding version. Refuse unsupported representations
before reuse. A reproduced patch pair cannot guarantee future stability.
If durable identity must be independently computable without R, or an
admitted value still varies after normalization, revisit the explicit writer.
No package repair, integration proof or new release gate follows from this note.
