"""Separate native profiles and exact-control rerun; does not replace timed attempts."""
import argparse
import csv
import ctypes
import importlib.util
import os
import json
from pathlib import Path
import pstats
import subprocess
import sys
import cProfile

HERE = Path(__file__).resolve().parent
SUITE = HERE.parent
RSCRIPT = "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"
PRODUCT = "C:/Users/maxth/AppData/Local/Temp/ledgr-ws3-library-891c23c8"
RLIB = "C:/Users/maxth/AppData/Local/Temp/ledgr-peer-suite-cut3-r-library"
INPUT = "C:/Users/maxth/AppData/Local/Temp/ledgr-peer-suite-cut3-normalized-inputs/500x1260.csv"
sys.path = [x for x in sys.path if Path(x or ".").resolve() != HERE]

def r_worker(engine, out, verify=None):
    command = [RSCRIPT, "--vanilla", str(SUITE / "diagnose.R"), "--engine="+engine,
               "--input="+INPUT, "--out="+str(out), "--library="+(PRODUCT if engine=="ledgr" else RLIB)]
    if verify is not None:
        command.append("--verify="+str(verify))
    subprocess.run(command, check=True, timeout=1200, creationflags=subprocess.CREATE_NO_WINDOW)

def run(out):
    out.mkdir(parents=True, exist_ok=False)
    for engine in ("ledgr", "pmwr"):
        r_worker(engine, out / engine)
    import pandas as pd
    spec = importlib.util.spec_from_file_location("native_adapter", HERE / "bt.py")
    adapter = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = adapter
    spec.loader.exec_module(adapter)
    dest = out / "bt"
    dest.mkdir()
    bars = pd.read_csv(INPUT, float_precision="round_trip")
    bars["ts_utc"] = pd.to_datetime(bars.ts_utc, utc=True)
    prepared = adapter.prepare(bars, dest)
    baseline = adapter.run(prepared)
    profiler = cProfile.Profile()
    result = profiler.runcall(adapter.run, prepared)
    profiler.dump_stats(str(dest / "profile.stats"))
    for name in ("fills", "equity", "holdings"):
        if not baseline[name].equals(result[name]):
            raise RuntimeError("Profile changed native "+name)
    for name, frame in result.items():
        if frame is not None:
            frame.to_csv(dest / ("cold_"+name+".csv"),index=False,float_format="%.17g")
    (dest / "environment.json").write_text(json.dumps(dict(python=sys.version,bt=adapter.bt.__version__,bt_core_module=adapter.bt.core.__file__),indent=2))
    stats = pstats.Stats(profiler)
    with (dest / "profile.csv").open("w",newline="",encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(["file","line","function","primitive_calls","calls","self_sec","inclusive_sec"])
        for (source,line,name),(primitive,calls,self_sec,inclusive_sec,_) in sorted(stats.stats.items(),key=lambda x:x[1][2],reverse=True):
            writer.writerow([source,line,name,primitive,calls,self_sec,inclusive_sec])
    r_worker("bt", dest, dest)

def check(expected, actual):
    differences = []
    for engine in ("ledgr", "pmwr", "bt"):
        left = (expected / engine / "financial.csv").read_text()
        right = (actual / engine / "financial.csv").read_text()
        if left != right:
            differences.append([engine,"native financial control or changed-fill gut differs"])
    with (actual / "diff.csv").open("w",newline="",encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(["engine","difference"])
        writer.writerows(differences)
    if differences:
        raise RuntimeError(differences)
    print("PASS: scratch native control diff is empty for all three engines.")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--out",type=Path,required=True)
    parser.add_argument("--check",type=Path)
    args = parser.parse_args()
    ctypes.windll.kernel32.GetCurrentProcess.restype = ctypes.c_void_p
    ctypes.windll.kernel32.SetProcessAffinityMask.argtypes = [ctypes.c_void_p, ctypes.c_size_t]
    handle = ctypes.windll.kernel32.GetCurrentProcess()
    if not ctypes.windll.kernel32.SetProcessAffinityMask(handle,0xFFFF):
        raise OSError("Cannot pin diagnostic process")
    for key in ("OMP_NUM_THREADS","OPENBLAS_NUM_THREADS","MKL_NUM_THREADS","NUMEXPR_NUM_THREADS","NUMBA_NUM_THREADS"):
        os.environ[key] = "1"
    os.environ["PYTHONHASHSEED"] = "0"
    os.environ["TZ"] = "UTC"
    run(args.out)
    if args.check:
        check(args.check,args.out)
