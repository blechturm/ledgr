"""Join cell identities and reduce the same validated samples for both commands."""
import csv
import json
from pathlib import Path

SECOND = 10_000_000
EPOCH = 11644473600 * SECOND


class Refusal(Exception):
    pass


def need(ok, label):
    if not ok:
        raise Refusal(label)


def identity(p):
    for key in ("pid", "created"):
        need(type(p.get(key)) is int and p[key] > 0, "identity")
    return p["pid"], p["created"]


def cells(header, seen, launches):
    counts = header["workers"]
    need(counts in ([1], [2], [4], [1, 2, 4]), "declaration")
    if launches:
        need(len(launches) == len(counts), "launch")
        for path, w in zip(launches, counts):
            need(path.endswith(".launch.csv"), "launch")
            with open(path, newline="", encoding="utf-8-sig") as f:
                row, = csv.DictReader(f)
            need(int(row["workers"]) == w and int(row["status"]) == 0, "launch")
            matches = [k for k in seen if k[0] == int(row["pid"]) and
                       abs((k[1] - EPOCH) / SECOND - float(row["created"])) < 0.00001]
            need(len(matches) == 1, "no_samples")
            yield matches[0], w
    else:
        need(len(counts) == 1, "launch")
        children = [k for k, p in seen.items() if p["ppid"] == header["root"]
                    and p["role"] == "script"]
        need(children, "no_samples")
        need(len(children) == 1, "identity")
        yield children[0], counts[0]


def gib(value):
    return round(value / 2**30, 8)


def intervals(points, flags):
    spans = []
    for i, flag in enumerate(flags):
        if flag:
            if not i or not flags[i-1]:
                spans.append([points[i-1], points[i]])
            else:
                spans[-1][1] = points[i]
    return json.dumps(spans, separators=(",", ":"))


def workers_for(key, seen):
    # Resolve links to the latest creation of that PID preceding the child.
    descendants, latest = {key}, {}
    for k in sorted(seen, key=lambda x: x[1]):
        if latest.get(seen[k]["ppid"]) in descendants:
            descendants.add(k)
        latest[k[0]] = k
    return {k for k in descendants - {key} if seen[k]["role"] in ("script", "r", "term")}


def summarize(key, w, samples, seen, header):
    frames = [(t, rows, available) for t, rows, available in samples if key in rows]
    need(frames, "no_samples")
    ticks = [t for t, _, _ in frames]
    points = [round((t + EPOCH - key[1]) / SECOND, 7) for t in ticks]
    gaps = [(b-a)/SECOND for a, b in zip(ticks, ticks[1:])]
    need(points[0] <= 5 and all(0 < gap <= 5 for gap in gaps), "gap")
    descendants = workers_for(key, seen)
    need(len(descendants) == (0 if w == 1 else w), "workers")
    workers = {key} if w == 1 else descendants
    presence = dict.fromkeys(workers, 0)
    previous, last, activity = {}, {}, []
    totals = {role + "_" + metric: [] for role in ("parent", "workers", "all")
              for metric in ("ws", "commit")}
    sightings = []
    cell_max = other_max = parent_threads = group_threads = single_threads = 0
    for i, (_, rows, _) in enumerate(frames):
        live = workers.intersection(rows)
        if live:
            sightings.append(i)
        size = len(live | {key})
        cell_max = max(cell_max, size)
        other_max = max(other_max, len(rows) - size)
        parent_threads = max(parent_threads, rows[key]["threads"])
        threads = [rows[k]["threads"] for k in live]
        group_threads = max(group_threads, sum(threads))
        single_threads = max(single_threads, max(threads, default=0))
        for k in live:
            presence[k] += 1
        active = {k for k in live if k in previous and rows[k]["cpu"] > previous[k]["cpu"]}
        activity.append(active)
        for k in live | {key}:
            last[k] = rows[k]
        for metric in ("ws", "commit"):
            parent = rows[key][metric]
            group = sum(rows[k][metric] for k in live)
            totals["parent_" + metric].append(parent)
            totals["workers_" + metric].append(group)
            totals["all_" + metric].append(parent if w == 1 else parent + group)
        previous = rows
    need(sightings and min(presence.values()) * 2 >= sightings[-1] - sightings[0] + 1
         and workers == set().union(*activity),
         "worker_presence")
    row = dict(workers=w, pid=key[0], created=key[1], distinct=len(workers),
               samples=len(frames), first_s=points[0], last_s=points[-1],
               first_worker_s=points[sightings[0]], worker_alive_share=len(sightings)/len(frames),
               min_available_gib=gib(min(a for _, _, a in frames)),
               max_cell_processes=cell_max, max_other_processes=other_max,
               max_parent_threads=parent_threads, max_workers_threads=group_threads,
               max_single_worker_threads=single_threads,
               mean_gap_s=round(sum(gaps)/len(gaps), 7), max_gap_s=max(gaps))
    for label, flags in (("two", [len(a) >= 2 for a in activity]),
                         ("all", [a == workers for a in activity])):
        row[label + "_share"] = sum(flags)/len(flags)
        row[label + "_intervals_s"] = intervals(points, flags)
    for name, values in totals.items():
        peak = max(values)
        row[name + "_gib"] = gib(peak)
        row[name + "_s"] = points[values.index(peak)]
    row["parent_peak_ws_gib"] = gib(last[key]["peak_ws"])
    row["parent_peak_commit_gib"] = gib(last[key]["peak_commit"])
    row["worker_peaks"] = json.dumps([[*k, gib(last[k]["peak_ws"]), gib(last[k]["peak_commit"])]
                                      for k in sorted(workers)], separators=(",", ":"))
    row["command_job_peak_commit_gib"] = gib(header["job_peak"])
    row["command_job_minus_cell_sample_commit_gib"] = gib(header["job_peak"] - max(totals["all_commit"]))
    return row


def evaluate(folder, *launches, output=None):
    folder = Path(folder)
    header = json.loads((folder / "header.json").read_text())
    need(header.get("version") == 2, "record_version")
    need(header["exit"] == 0, "exit")
    need((header.get("job_peak") or 0) > 0, "job_peak")
    samples, seen = [], {}
    with (folder / "samples.jsonl").open() as f:
        for line in f:
            frame = json.loads(line)
            need(type(frame.get("available")) is int and frame["available"] >= 0 and
                 all(type(p.get("threads")) is int and p["threads"] >= 0
                     for p in frame["processes"]), "record_version")
            rows = {identity(p): p for p in frame["processes"]}
            samples.append((frame["t"], rows, frame["available"]))
            seen.update(rows)
    need(samples, "no_samples")
    pairs = list(cells(header, seen, launches))
    need(len(set(k for k, _ in pairs)) == len(pairs), "launch")
    ticks = [t for t, _, _ in samples] + [header["end"]]
    need(all(0 < b - a <= 5 * SECOND for a, b in zip(ticks, ticks[1:])), "gap")
    results = [summarize(k, w, samples, seen, header) for k, w in pairs]
    if output:
        with open(output, "x", newline="") as f:
            writer = csv.DictWriter(f, fieldnames=results[0])
            writer.writeheader()
            writer.writerows(results)
