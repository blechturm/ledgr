# Freeze path: conditional dependencies (2026-12-30, 14:22)

Role: record. Release lead. Written for section 1 of the campaign budget paper
(`budget_2026-12-31.md` on `audit/ws3-ws9-v0.3.0`), which cites it instead of
restating a day-for-day forecast. Basis: `forecast_2026-12-30.md` sections 1
and 7. A date here is a consequence of the conditions beside it, not a
commitment.

**Statement.** A product freeze on January 5 is the clean path. It holds only
if every row below holds on its date. My expectation remains January 6 to 7.
January 4 is not supported.

| # | Condition | Needed by | State on Dec 30, 14:22 | If it slips |
| --- | --- | --- | --- | --- |
| 1 | Private-side Codex decision | Dec 31 morning | **Met** (decided Dec 30); isolated screened copy being prepared | — |
| 2 | Budget and consolidated amendment accepted | Dec 31 | Paper in its second correction round | Rehearsals and nights move day for day |
| 3 | Cut 65 closed (needs one 45-minute exclusive slot) | Jan 1 | Slot awaits the maintainer's word on the host | Integration moves day for day |
| 4 | WS136 closed, with visual acceptance | Jan 1 | Second test-correction round running | Integration moves day for day |
| 5 | Cut 73 (dependency floor) closed | Jan 1 to 2 | Windows restore and witnesses pass; Ubuntu proof running | Integration moves day for day |
| 6 | Lint cleanup cut with the identity inventory | Jan 1 to 2 | Not registered | Integration moves day for day |
| 7 | Integrated candidate qualified; identity record (LDG-3463) accepted | Jan 2 to 3 | Not started; needs rows 3 to 6 | Night 1 moves day for day |
| 8 | Rehearsals of the night drivers (3 to 4 h exclusive) | Jan 2 | Of 16 steps: 5 with commands, 8 in correction, 3 not drafted | A step without a rehearsed driver leaves its night |
| 9 | Night 1 (Jan 2 to 3) and night 2 (Jan 3 to 4), each valid and read | Jan 4 | Each needs its own go-ahead | See reserve |
| 10 | Release-candidate parity comparison on the integrated candidate, with disposition | Jan 3 to 4 | First group of investigations started | Freeze waits for the disposition |

**What the reserve absorbs.** One reserve night (January 4 to 5) exists. It
absorbs either one day of slip in rows 2 to 8 or one invalid night, not both.
A second event of either kind moves the freeze to January 6 or later.

**What is not in this table.** Whether the certification and publication
tooling (Cut 74) must be complete inside the frozen candidate is an open
maintainer decision; its assessment is due December 31. With tooling inside
the frozen candidate, the clean date for a reviewed and rehearsed tooling set
is January 8 and governs. With a product freeze that leaves the workflow files
open under review, January 5 can stand for the product.
