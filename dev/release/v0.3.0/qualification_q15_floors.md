# Minimum-version qualification of the candidate (2027-01-01)

Role: record, release lead. For LDG-3470 (Cut 73). Result: **passed on both
platforms.**

**Subject.** The archive of [q15](qualification_q15.md), built once from
`ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`, SHA-256
`21db2f952e45269b3dca11a6fbb85d84e4ba4b5869dd48dba037cca92c0156c7`. Both runs
checked that checksum first and ran from a clean checkout of that commit.

**Settled tree.** This is the qualification that the close review of
2026-12-30 left open (its required patch 4): Cut 65, WS136 and the lint cleanup
are integrated. Since the reviewed commit `adf461f3e`, `DESCRIPTION` and the
whole folder `dev/bench/v0_2_3_install_floor` are unchanged, so the reviewed
graph of 107 packages is the candidate's graph.

**Libraries.** Copies of the two libraries restored from the manifest on
2026-12-30. `verify.R` printed `VERIFY_OK` on each copy before its run. The
manifest's SHA-256 is
`ad997660ced7fa8cc0a61ce0f4f13c4fbe19611a9539f021a355544204435b4c` with line
feeds (Ubuntu) and
`0783288c4714caf8f96d83ad48fec3f306097650e71f3b8a32855e214b8ddeee` with Windows
line ends; the review showed that nothing else differs.

| Step | Windows, R 4.6.1 | Ubuntu 24.04 (WSL), R 4.6.0 |
| --- | --- | --- |
| Only the floor library and base R visible | yes | yes |
| `R CMD INSTALL` | exit 0 (30 s) | exit 0 (19 s) |
| `R CMD check --no-manual --no-build-vignettes` | **Status: OK** (40.5 min) | **Status: OK** (31.3 min) |
| README example from a cold start | exit 0 (31 s) | exit 0 (21 s) |
| Runner's verdict | `FLOOR_CHECKS_OK` | `FLOOR_CHECKS_OK` |
| Checkout afterwards | clean | clean |
| Finished | 05:03 | 05:25 |

No warnings or notes. Debug checks were on. The libraries were not restored
again. The restore itself and the two failure witnesses (a wrong version, an
unavailable source) stand as recorded on 2026-12-30 under `dev/audit/ws137/`.

Logs: `E:/ledgr-tmp/q15/followup` and `E:/ledgr-tmp/q15/floor-ubuntu`, outside
the repository. Nothing here is timing evidence.
