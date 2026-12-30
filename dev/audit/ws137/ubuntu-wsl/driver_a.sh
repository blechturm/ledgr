#!/usr/bin/env bash
# WS137 / LDG-3470, Ubuntu part A: restore, verify and witnesses under WSL with R 4.6.0.
set -u
OUT=/mnt/e/ledgr-tmp/ws137/wsl
COMMIT=328df2cdb
ROOT=$HOME/ws137-floor-$COMMIT-a2
LOG=$OUT/driver_a.log
F=dev/bench/v0_2_3_install_floor
step(){ local name=$1; shift; local s; s=$(date +%s); "$@" > "$OUT/ubuntu-$name.log" 2>&1; local rc=$?; echo "ubuntu-$name exit=$rc, seconds=$(( $(date +%s)-s ))" >> "$LOG"; return $rc; }
echo "started=$(date -Is)" > "$LOG"; echo "attempt=2 (attempt 1 stopped at fs 2.1.0: system library libuv1-dev absent; no floor involved)" >> "$LOG"
{ R --version | head -1; lsb_release -ds; echo "locale=$(locale | grep LC_COLLATE)"; echo "nproc=$(nproc)"; } >> "$LOG" 2>&1
if [ -e "$ROOT" ]; then echo "STOP root exists" >> "$LOG"; exit 3; fi
mkdir -p "$ROOT"
missing=""
for p in libcurl4-openssl-dev libssl-dev libjpeg-dev libpng-dev libicu-dev zlib1g-dev libuv1-dev; do dpkg -s "$p" >/dev/null 2>&1 || missing="$missing $p"; done
echo "system_packages_missing=[$missing ]" >> "$LOG"
if [ -n "$missing" ]; then step apt sudo -n apt-get install -y --no-install-recommends $missing || { echo "STOP apt" >> "$LOG"; exit 4; }; fi
step clone git -c core.autocrlf=false clone -q --branch fix/ws137-measured-floor https://github.com/blechturm/ledgr "$ROOT/src" || { echo "STOP clone" >> "$LOG"; exit 5; }
git -C "$ROOT/src" checkout -q --detach "$COMMIT" || { echo "STOP checkout" >> "$LOG"; exit 5; }
echo "commit=$(git -C "$ROOT/src" rev-parse HEAD)" >> "$LOG"
cd "$ROOT/src" || exit 5
m0=$(sha256sum $F/manifest.csv | cut -d' ' -f1)
export MAKEFLAGS=-j4
step restore Rscript --vanilla $F/build_library.R --restore --lib="$ROOT/lib"
rc=$?
m1=$(sha256sum $F/manifest.csv | cut -d' ' -f1)
echo "manifest_sha256_before=$m0" >> "$LOG"; echo "manifest_sha256_after=$m1" >> "$LOG"
echo "library_entries=$(ls "$ROOT/lib" 2>/dev/null | wc -l)" >> "$LOG"
if [ $rc -ne 0 ]; then echo "STOP restore failed" >> "$LOG"; tail -n 40 "$OUT/ubuntu-restore.log" >> "$LOG"; exit 6; fi
step verify Rscript --vanilla $F/verify.R --lib="$ROOT/lib" || { echo "STOP verify failed" >> "$LOG"; exit 7; }
# Witness 1: one wrong installed version must fail verification.
cp -a "$ROOT/lib" "$ROOT/lib-wrong"
step wrong-version-install Rscript --vanilla -e 'args <- commandArgs(TRUE); .libPaths(c(args[1], .Library)); install.packages("https://packagemanager.posit.co/cran/2026-10-24/src/contrib/Archive/cpp11/cpp11_0.5.4.tar.gz", repos = NULL, type = "source", lib = args[1]); cat(as.character(packageVersion("cpp11", lib.loc = args[1])), "\n")' "$ROOT/lib-wrong"
step wrong-version-verify Rscript --vanilla $F/verify.R --lib="$ROOT/lib-wrong"
# Witness 2: an unavailable source blocks without substitution, on a library created empty.
sed 's|/src/contrib/cpp11_0.5.5.tar.gz|/src/contrib/ws137-missing/cpp11_0.5.5.tar.gz|' $F/manifest.csv > "$ROOT/manifest-unavailable.csv"
echo "planted_rows=$(diff $F/manifest.csv "$ROOT/manifest-unavailable.csv" | grep -c '^>')" >> "$LOG"
mkdir "$ROOT/lib-unavailable"
step unavailable-restore Rscript --vanilla $F/build_library.R --restore --lib="$ROOT/lib-unavailable" --manifest="$ROOT/manifest-unavailable.csv"
echo "unavailable_library_entries=$(ls "$ROOT/lib-unavailable" | wc -l)" >> "$LOG"
step unavailable-verify Rscript --vanilla $F/verify.R --lib="$ROOT/lib-unavailable"
# Refusals of the restore mode.
mkdir "$ROOT/lib-refuse"
step refuse-snapshot Rscript --vanilla $F/build_library.R --restore --snapshot=2026-10-24 --lib="$ROOT/lib-refuse"
step refuse-resolve-only Rscript --vanilla $F/build_library.R --restore --resolve-only --lib="$ROOT/lib-refuse"
step refuse-nonempty Rscript --vanilla $F/build_library.R --restore --lib="$ROOT/lib-wrong"
echo "refuse_library_entries=$(ls "$ROOT/lib-refuse" | wc -l)" >> "$LOG"
echo "manifest_sha256_end=$(sha256sum $F/manifest.csv | cut -d' ' -f1)" >> "$LOG"
echo "worktree_changes=$(git status --short | wc -l)" >> "$LOG"
echo "finished=$(date -Is)" >> "$LOG"
