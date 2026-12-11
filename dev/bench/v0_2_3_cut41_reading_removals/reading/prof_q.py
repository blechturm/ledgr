# Scratch: query an Rprof file. Function names only.
#   python prof_q.py <stem> incl f1,f2,...        inclusive samples, seconds, us per pulse
#   python prof_q.py <stem> under f [depth]       first non-wrapper callee under f (or chain of `depth`)
#   python prof_q.py <stem> callers f [depth]     caller chains of f
#   python prof_q.py <stem> pair f,g              samples with g below f
import re, sys
from collections import Counter
stem, cmd, arg = sys.argv[1], sys.argv[2], sys.argv[3]
depth = int(sys.argv[4]) if len(sys.argv) > 4 else 1
kind, what, wall, pulses, fills, samples, reps = open(stem + ".csv").read().strip().split(",")
wall = float(wall); pulses = int(pulses); reps = int(reps)
st = []
for i, l in enumerate(open(stem + ".rprof", encoding="utf-8", errors="replace")):
    if i == 0: continue
    n = re.findall(r'"([^"]*)"', l)
    if n: st.append(n[::-1])
per = wall * reps / len(st)
sec = lambda n: n * per / reps
us = lambda n: n * per / reps / pulses * 1e6
wrap = {"eval", "evalq", "withCallingHandlers", "tryCatch", "tryCatchList", "tryCatchOne", "doTryCatch",
        "withVisible", "force", "FUN", "lapply", "vapply", "do.call", "fn"}
print(f"{kind} {what}: {wall:.2f} s/run, {pulses} pulses, {len(st)} samples, {per*1000:.1f} ms/sample, {us(1):.2f} us/pulse/sample")
if cmd == "incl":
    for f in arg.split(","):
        n = sum(1 for s in st if f in s)
        self_n = sum(1 for s in st if s[-1] == f)
        print(f"  {n:5d} incl {sec(n):7.2f} s {us(n):8.1f} us/pulse | self {self_n:4d} {us(self_n):7.1f} us/pulse  {f}")
elif cmd == "under":
    c = Counter(); tot = 0
    for s in st:
        if arg in s:
            i = len(s) - 1 - s[::-1].index(arg)
            rest = [x for x in s[i + 1:] if x not in wrap]
            c[" > ".join(rest[:depth]) if rest else "(self)"] += 1; tot += 1
    print(f"under {arg}: {tot} samples, {sec(tot):.2f} s, {us(tot):.1f} us/pulse")
    for k, v in c.most_common(40): print(f"  {v:5d} {us(v):8.1f} us/pulse  {k}")
elif cmd == "callers":
    c = Counter(); tot = 0
    for s in st:
        if s[-1] == arg:
            c[" < ".join(reversed([x for x in s[:-1] if x not in wrap][-depth:]))] += 1; tot += 1
    print(f"self samples of {arg}: {tot}, {us(tot):.1f} us/pulse")
    for k, v in c.most_common(25): print(f"  {v:5d} {us(v):8.1f} us/pulse  {k}")
elif cmd == "pair":
    f, g = arg.split(",")
    n = sum(1 for s in st if f in s and g in s[s.index(f):])
    print(f"  {n:5d} {sec(n):7.2f} s {us(n):8.1f} us/pulse  {g} under {f}")
