# WS97 independent close review

Type 1. Fresh Claude CLI Fable, high effort, over c5914141 and the working
tree for LDG-3395 and LDG-3396. Codex drafted the brief for the maintainer
and condensed the response under [Briefs](../rfc_cycle.md#briefs).
The reviewer inspected code and evidence read-only. Codex ran the checks.
The review covers isolated publication and recovery before the live switches.

## Round 1 · Changes required

1. **Parent ID.** A marked UTF-8 identifier could refuse after writing
   the same unmarked bytes. Independently reproduced on the run route.
   [Sweep IDs](../../../R/sweep-persistence.R) already require ASCII.
   Normalize the [owner binding](../../../R/parameter-store.R) to unnamed
   UTF-8. Exercise both representations in the [topic](../../../tests/testthat/test-native-parameter-storage.R).
2. **Link construction.** The reviewer questioned using `as.integer()` on
   a grown link vector. On Windows R 4.6.1 a 100-element grown vector and
   the sequence had identical body hashes even before construction.
   Remove the dependency on allocation history anyway. Construct plain
   columns, committing lengths and flattened ordered links separately in
   [membership](../../../R/parameter-membership.R). Check the grown
   vector on recovery and refuse reversed links.
3. **Write failures.** A malformed publication request could recommend
   rebuilding an intact store. Refuse internal publication faults with
   `ledgr_internal_error`. Check both transaction and membership faults.
   Independently, a stored null byte caused a driver error at materialization.
   Preserve that error as the cause of the [reader's](../../../R/parameter-read.R)
   evidence refusal. Plant a damaged level to detect it.
4. **Reproduction.** Added a [runnable copy check](../../../dev/spikes/native_layout/product.R)
   using the original fixture, package code and a read-only reopened file.
   [Observation and detecting checks](../../../dev/identity/storage.md).
5. **Bulk work.** Check label missingness recursively in base R and
   temporal fractions in one vector. Each root and each factor still
   needs its own order or dictionary. The final assembly handles one
   heterogeneous node at a time without repeated table scans.

WS98 must keep durable run inputs outside attempt cleanup. WS99 owns
definition identity and retrieval, and the final nullability of mandatory
membership columns when the live sweep writer switches. The isolated
topic now also reads both indicator records. No separate owner for aliases
or folds. No production caller switched here.

## Round 2 · Focused PASS

Fresh high-effort Fable verified all five dispositions and the null-byte
correction by inspection. No blocking findings. Codex repeated the
installed nine-topic run and the copy script together after the changes.
The [recorded counts](../../../dev/identity/storage.md) are post-correction.
A separate planted null byte in a scalar owner binding raised
`ledgr_parameter_evidence_invalid` with `duckdb_error` as its cause,
matching the LIST case. The unmarked ID witness uses a UTF-8 locale.

Two non-blocking observations. Per-member checks retain type before
flattening can coerce links, and detect duplicates within each mapping
while permitting sharing between mappings. Before WS98 exposes recovery,
distinguish operational DuckDB errors such as memory exhaustion from
invalid evidence. The private reader currently wraps both and preserves
the cause. An intact store should never prompt a rebuild on that basis.
The maintainer accepted the review framing, dispositions and WS97.
