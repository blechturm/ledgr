"""LDG-3463: first package commit on the integration line that moves each identity.

Bisects the first-parent commits that touch R/ or src/ between the commit that
set the terminal reference and the current tip. One R process at a time. Equal
ends of an interval are not searched further (a change and its exact reversal
inside it would stay unseen).
"""
import csv
import io
import os
import shutil
import subprocess
import tarfile
import time

REPO = "<home>/ledgr-wt/int-v030"
W = "E:/ledgr-tmp/ldg3463"
R = "C:/Program Files/R/R-4.6.1/bin/x64/"
OLD, NEW = "bdf950b9d", "ac9083936"
FIX = "dev/bench/v0_2_2_long_window_regression/"
env = {k: v for k, v in os.environ.items() if k not in ("LC_ALL", "LANG", "R_LIBS")}
os.makedirs(W + "/tmp", exist_ok=True)
env.update(TMPDIR=W + "/tmp", TEMP=W + "/tmp", TMP=W + "/tmp", LEDGR_INTERNAL_DEBUG="1")


def git(*a, raw=False):
    out = subprocess.run(["git", "-C", REPO, *a], capture_output=True, check=True).stdout
    return out if raw else out.decode().strip()


def log(x):
    with open(W + "/attribute.log", "a", encoding="utf-8") as f:
        f.write(time.strftime("%H:%M:%S ") + x + "\n")


for name, c in (("old", OLD), ("new", NEW)):
    os.makedirs(W + "/fixture-" + name, exist_ok=True)
    for f in ("terminal_release.R", "helpers.R"):
        open(W + "/fixture-" + name + "/" + f, "wb").write(git("show", c + ":" + FIX + f, raw=True))

commits = [git("rev-parse", "--short=9", OLD)] + git(
    "log", "--first-parent", "--reverse", "--format=%h", "--abbrev=9", OLD + ".." + NEW, "--", "R", "src", "DESCRIPTION").split()
cache = {}


def probe(i, fixture="new"):
    if (i, fixture) in cache:
        return cache[i, fixture]
    c = commits[i]
    d = W + "/" + c
    lib, out = d + "/lib", d + "/" + fixture + ".csv"
    s = time.time()
    if not os.path.exists(lib + "/ledgr/DESCRIPTION"):
        shutil.rmtree(d, ignore_errors=True)
        os.makedirs(lib)
        os.makedirs(d + "/src")
        keep = [p for p in ("R", "src", "inst", "man", "DESCRIPTION", "NAMESPACE", ".Rbuildignore", "LICENSE")
                if git("ls-tree", c, p)]
        keep = [p for p in keep if p not in ("inst", "man")]
        tarfile.open(fileobj=io.BytesIO(git("archive", c, *keep, raw=True))).extractall(d + "/src")
        with open(d + "/install.log", "wb") as f:
            rc = subprocess.run([R + "R.exe", "CMD", "INSTALL", "--no-docs", "--no-test-load", "-l", lib, d + "/src"],
                                stdout=f, stderr=f, env=env).returncode
        if rc:
            log("%s install failed" % c)
    with open(d + "/" + fixture + ".log", "wb") as f:
        rc = subprocess.run([R + "Rscript.exe", "--vanilla", W + "/probe.R", lib, W + "/fixture-" + fixture, out],
                            stdout=f, stderr=f, env=env, timeout=900).returncode
    v = None
    if rc == 0:
        v = {(r["arm"], r["field"]): r["value"] for r in csv.DictReader(open(out, encoding="utf-8"))}
    log("%s #%d %s exit=%s %ds" % (c, i, fixture, rc, time.time() - s))
    cache[i, fixture] = v
    return v


def subject(c):
    return git("log", "-1", "--format=%s", c)


moves = []


def split(lo, hi):
    a, b = probe(lo), probe(hi)
    if a is None or b is None:
        raise SystemExit("no reading at %s or %s" % (commits[lo], commits[hi]))
    if a == b:
        return
    if hi - lo == 1:
        for k in sorted(set(a) | set(b)):
            if a.get(k) != b.get(k):
                moves.append([commits[hi], subject(commits[hi]), *k, a.get(k, ""), b.get(k, "")])
        return
    mid = (lo + hi) // 2
    while probe(mid) is None:  # a build or fixture that cannot run: step towards hi
        mid += 1
        if mid == hi:
            log("no readable commit between %s and %s" % (commits[lo], commits[hi]))
            for k in sorted(set(a) | set(b)):
                if a.get(k) != b.get(k):
                    moves.append([commits[lo] + ".." + commits[hi], "unresolved range", *k, a.get(k, ""), b.get(k, "")])
            return
    split(lo, mid)
    split(mid, hi)


log("commits=%d" % len(commits))
o, n = probe(0, "old"), probe(0, "new")
if o and n:
    for k in sorted(o):
        if o[k] != n[k]:
            moves.append(["fixture", "strategy text of the fixture (LDG-3462), on " + commits[0], *k, o[k], n[k]])
split(0, len(commits) - 1)
with open(W + "/moves.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["commit", "subject", "arm", "field", "before", "after"])
    w.writerows(moves)
log("finished moves=%d" % len(moves))
