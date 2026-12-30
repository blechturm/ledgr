# Cut 73 implementation record

Role: record  
Date: 2026-12-30 (Vienna time)  
Input: `fix/ws137-measured-floor` at `9e2b43caa`, clean at entry. `DESCRIPTION`
and the two graph scripts match the integrated Cut 64 source `1c07054f8`.

The first session stopped at step 1 because it could not reach Posit Package
Manager. Its [search](find_snapshot.log) and [resolver](resolve.log) logs
record that access failure. The second session entered with only the three
prior audit files.

## Graph and stop decision

Neither the graph refresh nor the Windows restore triggered decision 4.
The 2026-10-24 Posit snapshot supplies the exact approved package pins. The
search considered 236 published snapshots and found 2026-10-24 as the joint
minimum. DuckDB 1.5.6 is the sole failing pin on 2026-10-23. The resolved
closure contains 107 packages, with 7 imports, 1 linking dependency, 9 hard
transitives and 90 check-only packages. It drops the retired `yyjsonr`. The
other rows retain their historical versions, roles and source URLs.

All 215 closure constraints pass. The base `utils` constraint in `pbo`
requires 4.1.2 and is also met by `utils` in R 4.6.0. The direct Suggests
constraints pass with mirai 2.7.3 and testthat 3.3.2. A post-edit resolution
from the actual checkout reproduced the manifest byte for byte and reproduced
the constraint rows in their historical Windows collation order.

| Dependency | Approved floor | Measured on 2026-10-24 |
| --- | --- | --- |
| R | 4.6.0 | 4.6.0 coherence target. Windows ran on 4.6.1. |
| codetools | 0.2-20 | 0.2-20 |
| DBI | 1.3.0 | 1.3.0 |
| digest | 0.6.39 | 0.6.39 |
| rlang | 1.3.0 | 1.3.0 |
| tibble | 3.3.1 | 3.3.1 |
| cpp11 | 0.5.5 | 0.5.5 |
| collapse | 2.1.8 | 2.1.8 |
| duckdb | 2.0.0 | 2.0.0 |

`find_snapshot.R` normalizes codetools to `0.2.20` for comparison. Its
source index row and source archive retain `0.2-20`. The approved versions
are the sufficient floors submitted for integrated qualification.

## Commands and evidence

Windows 11 x64 (build 26300), R 4.6.1 x64 at
`C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe`, and Rtools45 GCC 14.2.0.
RStudio supplied Quarto 1.6.42 and Pandoc 3.4. In shared mode, one top-level
R invocation ran at a time with `MAKEFLAGS=-j2` for the source restore.
`LEDGR_INTERNAL_DEBUG=1` was set before the Windows restore and checks of its
library. R's Schannel connection initially failed. `CURL_SSL_BACKEND=openssl`
and the Git for Windows CA bundle enabled verified HTTPS to the same URLs.

`<root>` is `<home>/ledgr-wt/ws137`. `<floor>` is its
`dev/bench/v0_2_3_install_floor` directory and `<manifest>` is the in-tree
`<floor>/manifest.csv`. `<scratch>` is `E:/ledgr-tmp/ws137/session2`.
`TMPDIR`, `TEMP` and `TMP` pointed to `<scratch>/tmp`. Libraries, source
downloads and raw logs lived under `<scratch>`. The restore exposed only
its target library and the R installation library to the installer.

1. `Rscript --vanilla "<floor>/build_library.R" --snapshot=2026-10-24 --resolve-only "--root=<scratch>/input" "--manifest=<scratch>/manifest.csv"` exited 0 in 3.189 s. The input copy carried the six conditional floors.
2. `Rscript --vanilla "<floor>/find_snapshot.R" "--root=<scratch>/input" "--out=<scratch>/snapshot_search.csv"` exited 0 in 139.958 s and printed `MINIMUM_SNAPSHOT=2026-10-24 (predecessor 2026-10-23 fails)`.
3. The post-edit command repeated step 1 with `--root=<root>` and `--manifest=<scratch>/recheck/manifest.csv` under `English_United States.utf8` collation. It exited 0 in 3.027 s. [Graph transcripts](graph-refresh.log)

### Windows restore and witnesses

- `Rscript --vanilla "<floor>/build_library.R" --restore "--manifest=<manifest>" "--lib=<scratch>/windows-lib"` exited 0 in 2,977.886 s. It fetched and installed 107 source archives. Manifest SHA-256 before and after was `0783288c4714caf8f96d83ad48fec3f306097650e71f3b8a32855e214b8ddeee`.
- `Rscript --vanilla "<floor>/verify.R" "--manifest=<manifest>" "--lib=<scratch>/windows-lib"` exited 0 in 0.228 s with `VERIFY_OK` and 107 installed packages. [Restore and verify transcript](windows-restore.log)
- Copied `windows-lib` to `wrong-version-lib` and installed cpp11 0.5.4 there with `Rscript --vanilla "<scratch>/install-one.R" "<scratch>/cpp11_0.5.4.tar.gz" "<scratch>/wrong-version-lib"`. The helper called `R CMD INSTALL --library=<scratch>/wrong-version-lib` on that archive and exited 0 in 1.633 s. The [alternate source](https://packagemanager.posit.co/cran/2026-10-24/src/contrib/Archive/cpp11/cpp11_0.5.4.tar.gz) returned HTTP 200. Verification against `<manifest>` with `--lib=<scratch>/wrong-version-lib` exited 1 in 0.215 s with `VERIFY_FAIL differences=1` and the sole row `cpp11 0.5.5 0.5.4 version`.
- Created `unavailable-lib` empty and changed only the cpp11 URL in `<scratch>/unavailable-manifest.csv`. `curl -sSL -o NUL -w '%{http_code}'` returned 404 for the planted URL below and 200 for the original URL. Restore with `--manifest=<scratch>/unavailable-manifest.csv --lib=<scratch>/unavailable-lib` exited 2 in 7.062 s and printed the marker below. The library still had zero entries. Verification with the same manifest and library exited 1 in 0.157 s with `VERIFY_FAIL differences=107`. Every manifest row appeared once as missing. [Witness transcripts](windows-witnesses.log)

```text
FLOOR_UNAVAILABLE cpp11 0.5.5 https://packagemanager.posit.co/cran/2026-10-24/src/contrib/ws137-missing/cpp11_0.5.5.tar.gz
```

Additional restore probes refused `--snapshot`, `--resolve-only`, a nonempty
library and a URL serving cpp11 0.5.4 in a row pinned to 0.5.5. Each exited 1.
The installation failure path reports `FLOOR_INSTALL_FAILED` and exits 3.
The source build completed without exercising that failure path.

### Windows archive checks and WSL

Step 4 waits for the release lead's commit. The current HEAD does not contain
the working-tree implementation, so it cannot supply a clean checkout and
archive at the same source commit for `run_floor_checks.R`. R work ended at
14:13:32 local time, ahead of the 18:00 cutoff. Step 5 was skipped as requested
and stays with the release lead.

## Files and remaining proof

- `DESCRIPTION` declares the six approved package floors and retains the
  other three floors in the table.
- `manifest.csv` records the exact five-column source closure.
  `coherence.csv` records its constraints. `snapshot_search.csv` records the
  refreshed search and predecessor in place.
- `build_library.R` adds read-only `--restore`, checks every downloaded
  archive before installation and shares the existing library setup and
  dependency ordering. Git reports 99 additions and 19 deletions, for 118
  gross changed lines and a net increase of 80.
- `closeout.md` and `proposed_description_floors.md` link the historical M4
  records to this refreshed graph.
- This record and the three new logs under `dev/audit/ws137/` document the
  graph, Windows restore and witnesses with home paths redacted. The prior
  session's two logs remain alongside them.

Confirm the graph against settled dependency metadata and the actual
integrated Cut 65, WS136 and lint changes. LDG-3470 still needs Ubuntu
R 4.6.0 restore, verification and both witnesses, plus the plain package
check and README cold start on both platforms from the clean integrated
archive's source commit. Record the commit and archive SHA-256 for the
independent Type 1 close. The final candidate requires the Windows floor
proof again and Ubuntu G3 in certification.
