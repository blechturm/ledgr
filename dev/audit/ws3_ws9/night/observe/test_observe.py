"""Exercise the CLI against real G1 capture copies, never private records."""
import csv
import json
from pathlib import Path
import subprocess
import sys
import tempfile

from report import EPOCH, SECOND, cells, identity, workers_for

cli = [sys.executable, "-B", str(Path(__file__).with_name("observe.py"))]


def expect(label, *args, code=1):
    p = subprocess.run(cli + list(args), capture_output=True, text=True)
    assert (p.returncode, p.stdout.strip(), p.stderr) == (code, label, ""), label
    print(label)


def load(path):
    header = json.loads((path / "header.json").read_text())
    frames = list(map(json.loads, (path / "samples.jsonl").read_text().splitlines()))
    seen = {identity(p): p for f in frames for p in f["processes"]}
    (key, w), = cells(header, seen, ())
    return header, frames, key, workers_for(key, seen)


def write(path, header, frames):
    (path / "header.json").write_text(json.dumps(header))
    with (path / "samples.jsonl").open("w") as stream:
        for frame in frames:
            print(json.dumps(frame), file=stream)


def refuse(temp, label):
    out = temp / "rejected.csv"
    expect("REFUSE " + label, "check", temp)
    expect("REFUSE " + label, "aggregate", out, temp)
    assert not out.exists()


def defects(source, temp):
    for field in ("version", "available", "threads"):
        h, frames, _, _ = load(source)
        if field == "version":
            h["version"] = 1
        elif field == "available":
            del frames[0][field]
        else:
            del next(p for f in frames for p in f["processes"])[field]
        write(temp, h, frames)
        refuse(temp, "record_version")

    for label in ("no_samples", "workers", "gap", "exit", "identity", "job_peak", "inactive"):
        h, frames, parent, workers = load(source)
        target = next(iter(workers))
        if label == "no_samples":
            frames = [f for f in frames if parent not in map(identity, f["processes"])]
        elif label == "workers":
            for f in frames:
                f["processes"] = [p for p in f["processes"] if identity(p) != target]
        elif label == "gap":
            i = len(frames) // 2
            shift = 10 * SECOND - (frames[i]["t"] - frames[i-1]["t"])
            for f in frames[i:]:
                f["t"] += shift
            h["end"] += shift
        elif label == "exit":
            h["exit"] = 7
        elif label == "identity":
            del frames[0]["processes"][0]["created"]
        elif label == "job_peak":
            del h["job_peak"]
        else:
            for f in frames:
                for p in f["processes"]:
                    if identity(p) == target:
                        p["cpu"] = 0
        write(temp, h, frames)
        refuse(temp, "worker_presence" if label == "inactive" else label)


def worker_defects(root, temp):
    for w in (2, 1):
        h, frames, parent, _ = load(root / f"n10_w{w}")
        pid = 1 + max(p["pid"] for f in frames for p in f["processes"])
        for f in frames:
            for p in f["processes"]:
                if identity(p) == parent:
                    f["processes"].append(dict(p, pid=pid, ppid=parent[0],
                                               created=parent[1] + 1, role="script"))
                    break
        write(temp, h, frames)
        refuse(temp, "workers")

    # Nine preparation polls followed by eight worker polls. Even a worker
    # present throughout the worker span has fewer than half the parent polls.
    h, frames, parent, workers = load(root / "n10_w2")
    first = next(f for f in frames if parent in map(identity, f["processes"]))
    processes = {identity(p): p for f in frames for p in f["processes"]}
    target = min(workers)
    for duration in (4, 2):
        frames = []
        for i in range(17):
            live = [parent]
            if i >= 9:
                live.extend(k for k in workers if k != target or i < 9 + duration)
            rows = [dict(processes[k], cpu=i * 1000) for k in live]
            frames.append(dict(first, t=first["t"] + i * SECOND, processes=rows))
        h["end"] = frames[-1]["t"] + SECOND
        write(temp, h, frames)
        if duration == 4:
            expect("PASS", "check", temp, code=0)
            out = temp / "delayed.csv"
            expect("PASS", "aggregate", out, temp, code=0)
            with out.open() as f:
                row, = csv.DictReader(f)
            assert float(row["worker_alive_share"]) == 8 / 17
            assert abs(float(row["first_worker_s"]) - float(row["first_s"]) - 9) < 1e-6
        else:
            refuse(temp, "worker_presence")


def counters(root):
    for w in (1, 2, 4):
        source = root / f"n10_w{w}"
        _, frames, parent, descendants = load(source)
        workers = descendants if w > 1 else {parent}
        cell = workers | {parent}
        polls = [(f["available"], {identity(p): p["threads"] for p in f["processes"]})
                 for f in frames if parent in map(identity, f["processes"])]
        with source.with_suffix(".csv").open() as f:
            row, = csv.DictReader(f)
        assert float(row["min_available_gib"]) == round(min(a for a, _ in polls) / 2**30, 8)
        assert int(row["max_cell_processes"]) == max(len(cell & r.keys()) for _, r in polls)
        assert int(row["max_other_processes"]) == max(len(r.keys() - cell) for _, r in polls)
        assert int(row["max_parent_threads"]) == max(r[parent] for _, r in polls)
        groups = [[r.get(k, 0) for k in workers] for _, r in polls]
        assert int(row["max_workers_threads"]) == max(map(sum, groups))
        assert int(row["max_single_worker_threads"]) == max(map(max, groups))


def schedule(root, temp):
    # Replay three independent G1 trees as a schedule with explicit launch identities.
    combined, paths = [], []
    for w in (1, 2, 4):
        h, frames, parent, _ = load(root / f"n10_w{w}")
        # A shared-host wait between commands is outside the simulated job.
        if combined:
            t = combined[-1]["t"] + SECOND
            while t < frames[0]["t"] - SECOND:
                combined.append(dict(t=t, available=combined[-1]["available"], processes=[]))
                t += SECOND
        combined.extend(frames)
        path = temp / f"{w}.launch.csv"
        paths.append(path)
        path.write_text(f"workers,status,pid,created\n{w},0,{parent[0]},{(parent[1]-EPOCH)/SECOND:.17g}\n")
    h["workers"] = [1, 2, 4]
    write(temp, h, combined)
    out = temp / "aggregate.csv"
    expect("PASS", "aggregate", out, temp, *paths, code=0)
    with out.open() as f:
        rows = list(csv.DictReader(f))
    assert [int(r["workers"]) for r in rows] == [1, 2, 4]
    assert len({r["command_job_peak_commit_gib"] for r in rows}) == 1
    paths[1].write_text(paths[1].read_text().rsplit(",", 1)[0] + ",1\n")
    expect("REFUSE no_samples", "check", temp, *paths)


if __name__ == "__main__":
    root = Path(sys.argv[1])
    with tempfile.TemporaryDirectory(dir=root) as folder:
        temp = Path(folder)
        expect("REFUSE exit", "run", temp / "failed", temp / "console", "1", "--",
               sys.executable, "-c", "raise SystemExit(7)", code=7)
        expect("REFUSE exit", "check", temp / "failed")
        defects(root / "n10_w2", temp)
        worker_defects(root, temp)
        counters(root)
        schedule(root, temp)
