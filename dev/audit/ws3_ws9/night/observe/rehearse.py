"""Synthetic G1 rehearsal from the repository root."""
import os
from pathlib import Path
import subprocess
import sys
import time

from capture import guard, listing

night = Path("dev/audit/ws3_ws9/night")
cli = [sys.executable, "-B", str(night / "observe/observe.py")]
r = "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"
# Folder that holds lib-ebc9cb24 and lib-duckdb-2.0.0 (no user path in the file).
env = os.environ["WS9_ENV_ROOT"].rstrip("/\\") + "/"
build = [env + "lib-ebc9cb24", env + "lib-duckdb-2.0.0",
         "ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6"]


def invoke(*args):
    code = subprocess.call(cli + list(args))
    if code:
        sys.exit(code)


def observe(tag, workers, command):
    for _ in range(30):
        guard()
        if not any(role == "script" for _, _, role, _ in listing()):
            break
        time.sleep(20)
    else:
        print("WAIT_LIMIT", flush=True)
    guard()
    invoke("run", root / tag, root / ("logs-" + tag), str(workers), "--", r, *command)


if __name__ == "__main__":
    root = Path(sys.argv[1])
    for name in ("tmp", "results"):
        (root / name).mkdir(parents=True, exist_ok=True)
    for var in ("TMPDIR", "TMP", "TEMP"):
        os.environ[var] = str(root / "tmp")
    common = [*build, root / "input.rds"]
    observe("init", 1, [night / "measure/grids.R", "init", *common,
                         root / "grids", root / "fixture"])
    for n, w in [(10, 1), (10, 2), (10, 4)]:
        tag = f"n{n}_w{w}"
        observe(tag, w, [night / "night_wiring_inputs.R", "booked-grid", *common,
                         root / f"grids/{n}.csv", root / f"results/{tag}_r1.rds", str(w)])
        invoke("check", root / tag)
        invoke("aggregate", root / (tag + ".csv"), root / tag)
