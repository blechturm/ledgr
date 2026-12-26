# WS96 independent close review

Type 1. Claude CLI Fable 5.2, high effort, clean context over c5914141
and the working tree. Accepted under [Briefs](../rfc_cycle.md#briefs).
Codex drafted the brief for the maintainer and condensed the response.
Check LDG-3393–3394 against the right inputs independently, including
detecting evidence, isolation, optimization shapes and fault sensitivity.
The review covers the private constructor, writer and their qualification.

## Round 1 · Changes required

1. **Declared Latin-1.** The original explicit ISO conversion read a
   euro as a control character. An R-marked byte 80 (hex) and UTF-8 euro
   could get different identities despite equal R text. The reviewer
   suggested refusing ambiguous text or following R's conversion.
   The author checked all 32 C1 bytes on Windows and Linux. Follow R for
   the 27 shared mappings. Refuse 81, 8d, 8f, 90 and 9d (hex) because
   Windows retains controls where Linux emits literal substitution text.
   [Constructor](../../../R/parameter-value.R) and [tests](../../../tests/testthat/test-native-parameter-identity.R)
   now check this distinction. Preserve the refusal for byte-changing
   captures. Test bytes-marked text with otherwise valid UTF-8.
2. **Collation.** The original test passed under testthat's C collation
   after replacing radix order with default order. Exercise deliberately
   different collations in the topic, with restoration, and record both
   LC_CTYPE and LC_COLLATE in [qualification](../../../dev/identity/qualify.R).
3. **Evidence.** The reviewer saw planned tickets and no durable matrix.
   [Results and replay](../../../dev/identity/README.md) now accompany the
   pins and the [tickets](tickets.yml) carry evidence per acceptance item.

The reviewer reported reproducing the pins independently with openssl
and running the Windows 4.6.1 topic and qualifier under UTF-8 and C.
Linux and R 4.6.0 were outside that reviewer's verification. Of 35 reported
in-memory faults, 28 were detected. Besides the findings, the reviewer
observed equivalent grown-vector bytes, redundant rejection paths and a
C-only check. The author corrected the growth comment, retained explicit
construction and used direct attribute assignment to avoid dispatching
a names replacement method. Per-node paths are lazy R arguments. No
live execution path has changed.

WS97 must match the independent names and levels checks on storage reads.
WS99 must supply normalized integer seed coordinates from the parent for
both scopes. Calling the internal envelope with arbitrary types would give
different bytes. The private handoff assumes the contracted input types.
No authorization for later workstreams follows from this review.

## Round 2 · PASS

Fresh Claude CLI Fable, high effort, focused Type 1 review of the three
corrections and their consequences. The reviewer read the implementation,
test inputs, pins and result records. It did not rerun the matrix.
The reviewer found F1–F3 resolved and no remaining blocker. Byte conversion
preserves R text where unambiguous. The collation control must exhibit two
different orders. The recorded pins and seed results agree with the
independently assembled base R inputs.

The author took both optional evidence suggestions after the verdict.
The [qualifier](../../../dev/identity/qualify.R) now checks the full
27-entry mapping and five undefined bytes, passing all eight cells again.
The ticket identifies the separate 1,000-pair check as a one-off observation.
No product changes followed the PASS. The maintainer accepted the framing,
both responses and WS96 on 2026-12-22.
