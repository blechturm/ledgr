"""Windows job capture. No process strings leave the snapshot filter."""
import _winapi as win
import ctypes as c
import json
import msvcrt
import os
import subprocess
import time
from pathlib import Path

K = c.WinDLL("kernel32", use_last_error=True)
D, Q, H, P = c.c_uint32, c.c_uint64, c.c_void_p, c.c_void_p
assert c.sizeof(H) == 8


def api(name, result, *args):
    fn = getattr(K, name)
    fn.restype, fn.argtypes = result, args
    return fn


def require(value):
    if not value:
        raise OSError(c.get_last_error())
    return value


class Entry(c.Structure):
    _fields_ = [("size", D), ("usage", D), ("pid", D), ("heap", Q),
                ("module", D), ("threads", D), ("ppid", D), ("priority", D),
                ("flags", D), ("exe", c.c_wchar * 260)]


class Memory(c.Structure):
    _fields_ = [("size", D), ("faults", D), ("peak_ws", Q), ("ws", Q),
                ("quota", Q * 4), ("pagefile", Q), ("peak_commit", Q), ("commit", Q)]


create = api("CreateJobObjectW", H, P, P)
assign = api("AssignProcessToJobObject", D, H, H)
query = api("QueryInformationJobObject", D, H, D, P, D, P)
set_info = api("SetInformationJobObject", D, H, D, P, D)
resume = api("ResumeThread", D, H)
snapshot = api("CreateToolhelp32Snapshot", H, D, D)
first = api("Process32FirstW", D, H, P)
next_entry = api("Process32NextW", D, H, P)
open_process = api("OpenProcess", H, D, D, D)
in_job = api("IsProcessInJob", D, H, H, P)
times = api("GetProcessTimes", D, H, P, P, P, P)
memory = api("K32GetProcessMemoryInfo", D, H, P, D)
status = api("GlobalMemoryStatusEx", D, P)


def guard():
    data = (Q * 8)(64)
    require(status(data))
    if data[2] < 8 * 2**30:
        raise MemoryError
    return data[2]


def listing():
    snap = snapshot(2, 0)
    require(snap != H(-1).value)
    try:
        e = Entry(c.sizeof(Entry))
        ok = require(first(snap, c.byref(e)))
        while ok:
            name = e.exe.lower()
            role = {"rscript.exe": "script", "rterm.exe": "term",
                    "r.exe": "r"}.get(name, "helper")
            yield e.pid, e.ppid, role, e.threads
            ok = next_entry(snap, c.byref(e))
    finally:
        win.CloseHandle(snap)


def info(job, kind, buf):
    require(query(job, kind, buf, c.sizeof(buf), None))
    return buf


def sample(job):
    # JOBOBJECT_BASIC_PROCESS_ID_LIST has two DWORDs followed by ULONG_PTRs.
    ids = info(job, 3, (Q * 4097)())
    live = set(ids[1:1 + (ids[0] >> 32)])
    rows = []
    for pid, ppid, role, threads in listing():
        if pid not in live:
            continue
        handle = open_process(0x1010, False, pid)
        if not handle:
            continue
        try:
            member = D()
            require(in_job(handle, job, c.byref(member)))
            if not member.value:
                continue
            start, end, kernel, user = Q(), Q(), Q(), Q()
            m = Memory()
            if not memory(handle, c.byref(m), c.sizeof(m)):
                continue
            require(times(handle, *map(c.byref, (start, end, kernel, user))))
            if not end.value:
                rows.append(dict(pid=pid, ppid=ppid, role=role, created=start.value,
                                 threads=threads,
                                 cpu=kernel.value + user.value, ws=m.ws, commit=m.commit,
                                 peak_ws=m.peak_ws, peak_commit=m.peak_commit))
        finally:
            win.CloseHandle(handle)
    return rows, bool(live)


def launch(job, logs, command):
    si = subprocess.STARTUPINFO()
    si.dwFlags = subprocess.STARTF_USESTDHANDLES
    with open(os.devnull, "rb") as stdin, (logs / "out.log").open("xb") as out, \
            (logs / "err.log").open("xb") as err:
        handles = [msvcrt.get_osfhandle(f.fileno()) for f in (stdin, out, err)]
        si.hStdInput, si.hStdOutput, si.hStdError = handles
        si.lpAttributeList = {"handle_list": handles}
        for h in handles:
            os.set_handle_inheritable(h, True)
        proc, thread, pid, _ = win.CreateProcess(
            None, subprocess.list2cmdline(command), None, None, True, 4, None, None, si)
    try:
        require(assign(job, proc))
        require(resume(thread) == 1)
    except BaseException:
        win.TerminateProcess(proc, 1)
        win.CloseHandle(proc)
        raise
    finally:
        win.CloseHandle(thread)
    return proc, pid


def run(folder, logs, workers, sep, *command):
    guard()
    counts = list(map(int, workers.split(",")))
    if sep != "--" or not command or counts not in ([1], [2], [4], [1, 2, 4]):
        raise ValueError
    folder, logs = Path(folder), Path(logs)
    folder.mkdir(parents=True)
    logs.mkdir(parents=True, exist_ok=True)
    job = require(create(None, None))
    proc = None
    try:
        # x64 JOBOBJECT_EXTENDED_LIMIT_INFORMATION (144 bytes).
        limits = (Q * 18)()
        limits[2] = 0x2000  # JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE
        require(set_info(job, 9, limits, c.sizeof(limits)))
        proc, root = launch(job, logs, command)
        previous = {}
        with (folder / "samples.jsonl").open("x", buffering=1) as stream:
            while True:
                available = guard()
                tick = time.monotonic()
                stamp = time.time_ns() // 100
                rows, live = sample(job)
                if not live:
                    break
                for p in rows:
                    key = (p["pid"], p["created"])
                    p["active"] = key in previous and p["cpu"] > previous[key]
                previous = {(p["pid"], p["created"]): p["cpu"] for p in rows}
                print(json.dumps(dict(t=stamp, available=available, processes=rows)), file=stream)
                time.sleep(max(0, tick + 1 - time.monotonic()))
        peak = info(job, 9, limits)[17]
        code = win.GetExitCodeProcess(proc)
        header = dict(version=2, root=root, workers=counts,
                      exit=code, job_peak=peak, cadence_s=1, end=stamp,
                      definitions=dict(t="Unix 100ns", created="Windows FILETIME 100ns",
                                       available="GlobalMemoryStatusEx ullAvailPhys bytes",
                                       threads="PROCESSENTRY32W cntThreads per process",
                                       cpu="kernel + user 100ns; active if increased since previous sample",
                                       ws="WorkingSetSize bytes", commit="PrivateUsage bytes",
                                       peak_ws="PeakWorkingSetSize bytes",
                                       peak_commit="PeakPagefileUsage bytes",
                                       job_peak="PeakJobMemoryUsed bytes, whole command"))
        (folder / "header.json").write_text(json.dumps(header, indent=2))
        return code
    finally:
        win.CloseHandle(job)
        if proc:
            win.CloseHandle(proc)
