# Cut 73 (dependency floors): confirmation of the last open point

Role: record · 2027-01-01, 05:28
Subject: required patch 4 of the [close review](https://github.com/blechturm/ledgr/blob/ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6/dev/audit/ws137/close_review.md)
of 2026-12-30, met by [the settled-tree qualification](qualification_q15_floors.md).
Reviewer: a fresh Codex session (Sol, medium) that wrote and ran none of it.
Its report follows unchanged.

---

**CONFIRMED**

| Check | Result | Evidence |
|---|---|---|
| 1. Candidate archive | Pass | The q15 build logs record one successful build with vignettes from `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`. I independently hashed `ledgr_0.3.0.tar.gz` to `21db2f952e45269b3dca11a6fbb85d84e4ba4b5869dd48dba037cca92c0156c7` and found 26 rendered HTML vignettes under `inst/doc`. Both native checks passed the `inst/doc` and package-vignette checks. Both development warnings are gone. |
| 2. Platform inputs | Pass | Both drivers checked that digest before use. Windows checked the candidate HEAD and worktree cleanliness before and after. Ubuntu cloned fresh, checked out the exact SHA, and finished with zero worktree changes. Both library probes showed only the floor library and R’s base library. Native logs report R 4.6.1 on Windows and exactly R 4.6.0 on Ubuntu. |
| 3. Settled tree | Pass | `qual-c72` HEAD is `ebc9cb24a`. Git shows identical `DESCRIPTION`, `dev/bench/v0_2_3_install_floor`, and `dev/audit/ws137` objects at `adf461f3e` and `ebc9cb24a`. Candidate history contains Cut 65, WS136, and the Cut 75 lint cleanup. |
| 4. Native results | Pass | Install, package check, and README cold start each exited `0` on both platforms. Both `2_r_cmd_check.log` files and both native `00check.log` files report `Status: OK`. Both runners printed `FLOOR_CHECKS_OK`. |
| 5. Ubuntu guard and booking | Pass | `q15_floor_ubuntu.sh` exits `3` if `verify.R` fails, before launching checks. Update 100, item 6, booked the run at 04:19 CET. The preceding Linux check ended at 04:53:12 CET and the floor run started at 04:53:22 CET. |
| 6. Record accuracy | Pass | The drivers show copies of the prior restores and debug enabled. Both verification logs report `VERIFY_OK` for 107 packages. I reproduced both manifest hashes by changing only line endings. Native install/check/README durations match the record’s rounding: Windows 30.3 s / 40.5 min / 30.6 s, Ubuntu 18.7 s / 31.3 min / 21.2 s. The runs finished at 05:03 and 05:25 CET with clean checkouts and zero check warnings or notes. |

**Findings**

Required patch 4 is met. I found no false statement in `qualification_q15_floors.md`.

**Notes**

- Both checks logged an installed-size `INFO` entry. Both ran the vignette R code and skipped rebuilding the rendered outputs, as prescribed.
- The evidence records resolved library paths, exact installed versions, and the compiler’s `cpp11` include path. A full loaded-namespace inventory from advised patch 2 is absent.
- Final-candidate floor qualification and hosted Ubuntu G3 remain separate requirements under the maintainer’s disposition.
