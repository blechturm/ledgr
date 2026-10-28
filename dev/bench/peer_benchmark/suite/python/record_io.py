"""Native adapter entry point; no fills, funding or accounting implementation."""
import argparse
import importlib.util
import json
import os
import sys
import time
from pathlib import Path

ENTERED = time.time()
ENTRY_MONOTONIC = time.perf_counter()
HERE = Path(__file__).resolve().parent
sys.path = [x for x in sys.path if Path(x or ".").resolve() != HERE]

def main():
    parser = argparse.ArgumentParser()
    for key in ("engine", "input", "out", "launch"):
        parser.add_argument("--" + key, required=True)
    parser.add_argument("--trace", action="store_true")
    parser.add_argument("--probe", choices=["terminal"])
    args = parser.parse_args()
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=False)
    def phase(name):
        (out / "phase.txt").write_text(name, encoding="utf-8")
    phase("import")
    import pandas as pd
    spec = importlib.util.spec_from_file_location("native_adapter", HERE / (args.engine + ".py"))
    adapter = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = adapter
    spec.loader.exec_module(adapter)
    imported = time.perf_counter()
    phase("input")
    bars = pd.read_csv(args.input, float_precision="round_trip")
    bars["ts_utc"] = pd.to_datetime(bars.ts_utc, utc=True)
    input_end = time.perf_counter()
    if args.probe=="terminal":
        adapter.terminal_probe(bars,out)
        return
    phase("preparation")
    prepared = adapter.prepare(bars, out)
    prep_end = time.perf_counter()
    times = []
    for arm in ("cold", "warm"):
        if arm == "warm":
            import gc
            gc.collect()
            phase("retained")
            time.sleep(0.6)
        phase(arm)
        start = time.perf_counter()
        result = adapter.run(prepared, trace=args.trace)
        finish = time.perf_counter()
        times.append(dict(arm=arm, clock_sec=ENTERED-float(args.launch)+finish-ENTRY_MONOTONIC if arm=="cold" else finish-start,
                          import_sec=imported-ENTRY_MONOTONIC if arm=="cold" else None,
                          startup_sec=ENTERED-float(args.launch) if arm=="cold" else None,
                          input_sec=input_end-imported if arm=="cold" else None,
                          preparation_sec=prep_end-input_end if arm=="cold" else None,
                          iteration_sec=finish-start, pid=os.getpid(), outputs="fills;equity;cash;asset_holdings"))
        (out / "timing.json").write_text(json.dumps(times, indent=2), encoding="utf-8")
        phase("record")
        for name, frame in result.items():
            if frame is not None:
                frame.to_csv(out / (arm+"_"+name+".csv"), index=False, float_format="%.17g")
        # Serialization is outside the clock; no indicator payload or old book enters warm.
        del result
    phase("complete")
    (out / "timing.json").write_text(json.dumps(times, indent=2), encoding="utf-8")
    import importlib.metadata as metadata
    (out / "environment.json").write_text(json.dumps(dict(python=sys.version,
        packages={d.metadata["Name"]: d.version for d in metadata.distributions()},
        reuse=adapter.REUSE,threads={k:os.environ.get(k) for k in ("OMP_NUM_THREADS","OPENBLAS_NUM_THREADS","MKL_NUM_THREADS","NUMEXPR_NUM_THREADS","NUMBA_NUM_THREADS","PYTHONHASHSEED")}), indent=2), encoding="utf-8")

if __name__ == "__main__":
    main()
