"""Windows attribution only. Monitor the experiment process and its two identified
R daemons. No process enumeration, launcher, thresholds or gate records."""
import csv
import ctypes as c
from ctypes import wintypes as w
import os
from pathlib import Path
import subprocess
import sys
import time


class Counters(c.Structure):
    _fields_ = [("cb", w.DWORD), ("faults", w.DWORD)] + [
        (name, c.c_size_t) for name in
        "peak_ram ram peak_paged paged peak_nonpaged nonpaged commit high private".split()
    ]


def api(name, result, *args):
    fn = getattr(c.windll.kernel32, name)
    fn.argtypes = args
    fn.restype = result
    return fn


open_process = api("OpenProcess", w.HANDLE, w.DWORD, w.BOOL, w.DWORD)
close = api("CloseHandle", w.BOOL, w.HANDLE)
memory = api("K32GetProcessMemoryInfo", w.BOOL, w.HANDLE, c.POINTER(Counters), w.DWORD)
buf = Counters()
buf.cb = c.sizeof(buf)


def sample(proc, folder):
    handles = {}
    rows = []
    end = time.monotonic() + 180
    discover = 0
    try:
        while proc.poll() is None:
            if time.monotonic() > end:
                raise TimeoutError("Diagnostic did not finish")
            if time.monotonic() >= discover and len(handles) < 3:
                discover = time.monotonic() + .10
                for path in folder.glob("*.events"):
                    pid = int(path.stem.split("-")[1])
                    if pid not in handles:
                        handle = open_process(0x1000, False, pid)  # query limited information
                        if not handle:
                            raise c.WinError()
                        handles[pid] = handle
            if handles:
                start = time.time()
                values = []
                for pid, handle in handles.items():
                    if memory(handle, c.byref(buf), buf.cb):
                        values.append((pid, buf.commit, buf.high, buf.ram))
                finish = time.time()
                rows.extend(((start+finish)/2, finish-start, *v) for v in values)
            time.sleep(.005)
    finally:
        for handle in handles.values():
            close(handle)
    with (folder / "fast.csv").open("x", newline="") as out:
        writer = csv.writer(out)
        writer.writerow(["time", "span", "pid", "commit", "high", "ram"])
        writer.writerows(rows)


def run(rscript, source, dest, arm, stage, label):
    folder = dest / f"{arm}-{stage}-{label}"
    lib = (dest if arm == "current" else source) / arm
    state = source / ("final" if arm == "current" else arm) / "input/build-state.json"
    assert not folder.exists() and stage in ("run", "sweep")
    env = dict(os.environ, R_LIBS=os.pathsep.join(map(str, [lib/"lib", lib/"ext"])),
               LEDGR_EXT_LIB=str(lib/"ext"), H1_DIAG_WORKER_DIR=str(source/"h1"),
               LEDGR_INTERNAL_DEBUG="0")
    cmd = [rscript, "--vanilla", Path(__file__).with_name("memory-phases.R").resolve(),
           lib/"lib", state, stage, folder]
    with folder.with_suffix(".log").open("x") as log:
        with subprocess.Popen(cmd, cwd=dest, env=env, stdout=log, stderr=subprocess.STDOUT) as proc:
            sample(proc, folder)
            if proc.returncode:
                raise RuntimeError(f"Check private log for {folder.name}")
    print(folder.name, "reference checked", flush=True)


if __name__ == "__main__":
    rscript, source, dest, stage, label, *arms = sys.argv[1:]
    for arm in arms:
        run(rscript, Path(source), Path(dest), arm, stage, label)
