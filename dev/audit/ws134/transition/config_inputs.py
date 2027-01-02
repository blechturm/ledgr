"""Run config_inputs.R on each state of the chain and list what changed between them."""
import csv
import os
import subprocess

R = "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"
b = "E:/ledgr-tmp/ldg3463/"
env = dict(os.environ, LC_ALL="English_United States.utf8", TMPDIR=b + "tmp", TMP=b + "tmp", TEMP=b + "tmp")
states = [("reference (old fixture)", b + "bdf950b9d/lib", "fixture-old"),
          ("fixture edit", b + "bdf950b9d/lib", "fixture-new"),
          ("36d210b87 Cut 52", b + "36d210b87/lib", "fixture-new"),
          ("b41c7aeea Cut 54", b + "b41c7aeea/lib", "fixture-new"),
          ("2b5a36fd6 Cut 55", b + "2b5a36fd6/lib", "fixture-new"),
          ("e8287b3bd Cut 57", b + "e8287b3bd/lib", "fixture-new"),
          ("candidate ebc9cb24a", "E:/ledgr-tmp/q15/lib", "fixture-new")]
os.makedirs(b + "config-inputs", exist_ok=True)
last = None
for i, (name, lib, fixture) in enumerate(states):
    out = f"{b}config-inputs/{i}.csv"
    p = subprocess.run([R, "--vanilla", b + "config_inputs.R", lib, b + fixture, out],
                       env=env, capture_output=True, text=True, encoding="utf-8", errors="replace")
    print("==", name, "| exit", p.returncode)
    print("\n".join("   " + x for x in p.stdout.strip().splitlines()))
    if p.returncode:
        print(p.stderr[-1500:])
        continue
    with open(out, encoding="utf-8", newline="") as f:
        now = {(r["arm"], r["path"]): r for r in csv.DictReader(f)}
    if last is not None:
        for arm in ("straight", "interrupted"):
            o = {k[1]: v for k, v in last.items() if k[0] == arm}
            n = {k[1]: v for k, v in now.items() if k[0] == arm}
            print("  ", arm, "leaves", len(n))
            for k in sorted(set(o) | set(n)):
                if k not in n:
                    print("     -", k, o[k]["value"])
                elif k not in o:
                    print("     +", k, n[k]["value"])
                elif o[k]["digest"] != n[k]["digest"]:
                    print("     ~", k, o[k]["value"], "->", n[k]["value"])
    last = now
