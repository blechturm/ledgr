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

## Windows archive checks (step 4)

Windows 11 x64 (build 26300), R 4.6.1 x64 (UCRT), and Rtools45 GCC 14.2.0
on 2026-12-30. The detached checkout was clean at
`328df2cdbf0a5dae72341f0f905ced33584c162e`. A single build from that checkout
produced `ledgr_0.3.0.tar.gz` (2,418,958 bytes), SHA-256
`08c7691eb93463384c27f8038e056e5eec372eaf36beb4da9542042cf4f5aa2c`.
The runner recorded the same commit and archive digest. The manifest SHA-256
was `0783288c4714caf8f96d83ad48fec3f306097650e71f3b8a32855e214b8ddeee`.

`<root>` is `<home>/ledgr-wt/ws137`, `<step>` is `E:/ledgr-tmp/ws137/step4`,
`<floor>` is `<step>/source/dev/bench/v0_2_3_install_floor`, `<rbin>` is
`C:/Program Files/R/R-4.6.1/bin/x64`, and `<commit>` is the SHA above.
`TMPDIR`, `TEMP`, and `TMP` pointed to `<step>/tmp`. `R_USER` pointed to
`<step>/r-user` and `LEDGR_INTERNAL_DEBUG=1` was set before R started. The
build exited 0 in 13.53 s after R startup warned that Windows could not set
four categories to the inherited `C.UTF-8` locale. The runner used
`English_United States.utf8` and the check recorded a UTF-8 session.

The library copy keeps the runner's ledgr installation under `<step>`.
`verify.R` returned `VERIFY_OK` on the original restoration (0.36 s) and the
copy (0.27 s). Both held exactly 107 manifest packages before the run.

```text
git -C "<root>" archive --format=tar --output=<step>/committed-tree.tar <commit>
git -C "<root>" -c core.autocrlf=false clone --no-local --no-checkout --single-branch --branch fix/ws137-measured-floor "<root>" "<step>/source"
tar --force-local -xf "<step>/committed-tree.tar" -C "<step>/source"
git -C "<step>/source" update-ref --no-deref HEAD <commit>
git -C "<step>/source" -c core.autocrlf=false reset --mixed <commit>
git -C "<step>/source" status --porcelain=v1
robocopy E:/ledgr-tmp/ws137/session2/windows-lib "<step>/windows-lib" /E /COPY:DAT /DCOPY:DAT /XJ /R:0 /W:0 /NFL /NDL /NJH /NP
"<rbin>/Rscript.exe" --vanilla "<floor>/verify.R" "--manifest=<floor>/manifest.csv" --lib=E:/ledgr-tmp/ws137/session2/windows-lib
"<rbin>/Rscript.exe" --vanilla "<floor>/verify.R" "--manifest=<floor>/manifest.csv" "--lib=<step>/windows-lib"
"<rbin>/R.exe" CMD build --no-build-vignettes "<step>/source"
Get-FileHash -Algorithm SHA256 -LiteralPath "<step>/archive/ledgr_0.3.0.tar.gz", "<floor>/manifest.csv"
"<rbin>/Rscript.exe" --vanilla "<floor>/run_floor_checks.R" "--root=<step>/source" "--tarball=<step>/archive/ledgr_0.3.0.tar.gz" "--lib=<step>/windows-lib" "--out=<step>/checks"
```

The build ran from `<step>/archive`. The runner installed ledgr and executed
`tools/check-readme-example.R` from the checkout. It executed
`R CMD check --no-manual --no-build-vignettes` on the archive from
`<step>/checks`.

The runner set `R_LIBS` to `<step>/windows-lib` and set `R_LIBS_USER`
and `R_LIBS_SITE` to the nonexistent `<step>/no-such-library`. Its child
`.libPaths()` probe recorded only `<step>/windows-lib` followed by
`C:/Program Files/R/R-4.6.1/library`. The check's `00install.out` shows
`-I'<step>/windows-lib/cpp11/include'`. The installed `DESCRIPTION` files in
the probed floor path identify the following versions.

| Package | Version |
| --- | --- |
| codetools | 0.2-20 |
| DBI | 1.3.0 |
| digest | 0.6.39 |
| rlang | 1.3.0 |
| tibble | 3.3.1 |
| cpp11 | 0.5.5 |
| collapse | 2.1.8 |
| duckdb | 2.0.0 |

All four runner steps exited 0 and the runner printed `FLOOR_CHECKS_OK`.
The checkout install took 34.5 s. The native check took 2,801.1 s and
reported `Status: 2 WARNINGs` (0 errors, 2 warnings, 0 notes). The two
warnings were `checking files in 'vignettes'` and `checking package
vignettes`. Both report missing rendered vignette outputs in `inst/doc`
for the archive built with `--no-build-vignettes`. The testthat run reported
`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 18780 ]`. The README cold start took
34.1 s and printed `README example check passed.` R finished at 15:09:17 CET.

The raw runner CSV, check output and step logs are under `<step>/checks`.
The [redacted transcript](windows-archive-checks-step4.log) records the
library probe, versions, native check status, and README output.

## Ubuntu under WSL with R 4.6.0 (release lead, 2026-12-30)

Run by the release lead; Codex sessions cannot use WSL. Distribution Ubuntu
24.04.4 LTS, R 4.6.0, in shared mode with four make jobs. Evidence, with home
paths redacted, in `dev/audit/ws137/ubuntu-wsl/`; the two driver scripts are
beside it. The full compile log of the restore stays local; its summary lists
every package installed.

- **Source.** A clean clone of `fix/ws137-measured-floor` at `328df2cdb`
  with LF line endings, inside the WSL file system.
- **Attempt 1 stopped, attempt 2 is the record.** Attempt 1 stopped at
  `fs 2.1.0` because the system library `libuv1-dev` was absent
  (`FLOOR_INSTALL_FAILED fs 2.1.0`); no floor was involved. I installed that
  one system package with `apt-get` and started again with an empty library.
  `attempt-1/driver_a.log` keeps the first attempt.
- **Restore and verify.** `build_library.R --restore` into an empty library:
  exit 0, 107 packages from source in 1,241 s. `verify.R`: `VERIFY_OK`,
  107 manifest packages, 107 installed. The manifest's SHA-256 is identical
  before and after the restore and at the end of the run
  (`ad997660ced7fa8cc0a61ce0f4f13c4fbe19611a9539f021a355544204435b4c`). The
  clone has no changes afterwards.
- **Wrong version.** `cpp11 0.5.4` installed over `0.5.5` in a copy of the
  library: `verify.R` exits 1, `VERIFY_FAIL differences=1`, the one row is
  `cpp11 0.5.5 0.5.4 version`.
- **Unavailable source.** A manifest copy with one planted source address
  (one changed row), restored into a library created empty: exit 2,
  `FLOOR_UNAVAILABLE cpp11 0.5.5 <planted address>`, zero library entries,
  nothing substituted; `verify.R` on that library exits 1 with 107 missing.
- **Refusals of the restore mode.** With `--snapshot`, with `--resolve-only`
  and into a non-empty library: exit 1 each, nothing installed.
- **Floor checks on the archive built once on Windows.** The same archive as
  the Windows step (`ledgr_0.3.0.tar.gz`, SHA-256
  `08c7691eb93463384c27f8038e056e5eec372eaf36beb4da9542042cf4f5aa2c`,
  compared before use), locale `en_US.UTF-8`, against a copy of the verified
  library: library paths are the floor library and R's base library only;
  install exit 0; `R CMD check --no-manual --no-build-vignettes` exit 0,
  `Status: 2 WARNINGs` in 2,061 s; README cold start exit 0;
  `FLOOR_CHECKS_OK`. Both warnings are the ones the Windows check reports:
  the archive was built without vignettes, so `inst/doc` is absent
  ("Files in the 'vignettes' directory but no files in 'inst/doc'",
  "Package vignettes without corresponding single PDF/HTML"). Whether an
  archive built without vignettes is the right subject for this proof is a
  question for the Type 1 close.

Not done here: confirmation of the graph against the settled dependency
metadata on the integrated tree after Cut 65, WS136 and the lint cut; the
hosted Ubuntu G3 in certification; the Windows floor proof on the final
candidate.

## After the Type 1 close review (release lead, 2026-12-30)

The independent close review is `dev/audit/ws137/close_review.md`: verdict
NEEDS_TYPE_2 on one input question (which archive is the subject of the
local check), with three patches that can be made now and one that is owed
on the settled tree. This section makes patches 1 to 3.

- **Patch 1.** The two home paths in `closeout.md` (lines 28 and 106) are
  redacted to `<home>/`.
- **Patch 2, manifest digest.** The committed manifest has LF line endings
  and SHA-256
  `ad997660ced7fa8cc0a61ce0f4f13c4fbe19611a9539f021a355544204435b4c`; that is
  the value the Ubuntu logs record. The Windows worktree checks the file out
  with CRLF line endings (`.gitattributes`: `* text=auto`), and the Windows
  logs therefore record
  `0783288c4714caf8f96d83ad48fec3f306097650e71f3b8a32855e214b8ddeee`. The
  reviewer converted only the 108 line endings and reproduced the Windows
  value exactly: the two digests name the same content. Each platform's
  claim "unchanged by restore" compares that platform's own value before and
  after.
- **Patch 2, constraints.** The coherence record evaluates the version
  constraints of the snapshot's package index (215 constraints, all true).
  The installed metadata of codetools, lattice and MASS lists lower R minima
  than their index rows; both sets are satisfied by R 4.6.0.
- **Patch 3, Ubuntu tools.** Ubuntu 24.04.4 LTS under WSL, R 4.6.0,
  gcc 13.3.0, Pandoc 3.1.3; the Quarto command-line tool is absent there.
  The check did not rebuild vignette outputs (`--no-build-vignettes`; the
  check log shows "checking re-building of vignette outputs ... SKIPPED"),
  and the archive was built once on Windows (Quarto 1.6.42, Pandoc 3.4).
- **Patch 3, the slot.** The maintainer's decision names "a booked shared
  slot". What the record shows: the machine was in shared mode under update
  61 of `dev/release/v0.3.0/messages.md` (plan branch); the release lead
  announced the run to the WS3/WS9 owner by direct message at 14:22 ("the
  Ubuntu half of the dependency-floor proof is compiling 107 packages under
  WSL with four make jobs until about 15:30, shared mode, plus one Windows
  package check"), and the owner answered that nothing of its was timed. No
  numbered update booked the slot beforehand, and the Windows check of the
  same workstream ran at the same time. No exclusive period was open and no
  timing claim rests on either run. Whether that meets "booked" is put to
  the maintainer together with the review's question.
- **Advised patch 1** (the second Ubuntu driver should stop when the
  verification before the checks fails) is taken for the next run; the
  committed driver is the record of what ran, and that verification exited 0.

Owed and unchanged (patch 4): confirmation on the settled tree and the
qualification of its archive on both platforms, with source commit, archive
digest and native results; the form of that archive follows the
maintainer's answer to the review's question.

## Maintainer's disposition of the close review's question (2026-12-30, about 19:00)

Verbatim, from the "Seventeenth message" in
`dev/release/v0.3.0/maintainer_decisions_2026-12-30.md` on the plan branch
(`d1cb9fb39`):

> Retain the existing Windows and Ubuntu runs as development evidence,
> including their two archive-related warnings.
>
> For the already owed settled-tree qualification, require a representative
> archive built with vignettes, with the same archive qualified on both
> platforms under the accepted floor protocol.
>
> Apply the remaining required review corrections. Preserve the
> final-candidate floor qualification and existing certification
> requirements.
>
> Avoid an additional intermediate archive repetition solely to replace the
> current development evidence.

What follows for this workstream:

- The runs recorded above on `328df2cdb` are development evidence. They are
  not repeated.
- Still owed, as the review's required patch 4: on the settled tree (after
  Cut 65, WS136 and the lint cut are integrated), confirm the graph against
  the settled dependency metadata, build ONE archive with vignettes, and
  qualify that same archive on Windows and on Ubuntu with R 4.6.0 under the
  floor protocol, recording source commit, archive digest and native
  results. The Ubuntu run is booked by a numbered update beforehand, and the
  second driver stops when the verification before the checks fails
  (advised patch 1).
- Unchanged: the Windows floor proof on the final candidate and the hosted
  Ubuntu floor gate in certification.

WS137 stays open until the settled-tree qualification is recorded and
confirmed.
