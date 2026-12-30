"""Usage: python -B pin_integrated_compare.py E:/ledgr-tmp/pin-port-all <fresh-output>
Read only saved exports. Rebuild the 87 keyed capture comparisons and the four
opening joins. Recount the retained two-sided export and port records separately.
No R session, package execution, strategy replay or seed generation.
"""
import csv
import gzip
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

OLD, NEW = "40343f75", "5bec69a3e"
MATCH, BOTH = "independently established agreement", "both missing"
DIFF, ABSENT = "attributed difference", "unavailable evidence"
RECORD = "matched column record"
MISSING = object()
KEYS = dict(sweep="candidate_row", sweep_attrs="attribute",
            sweep_returns="candidate_id ts_utc", sweep_trades="candidate_id seq",
            fills="run_id event_seq action", trades="run_id event_seq action",
            equity_curve="run_id ts_utc", ledger_events="run_id event_seq",
            run_diagnostics="run_id diagnostic_seq", metrics="run_id metric",
            public_completion="run_id", run_conditions="run_id seq",
            bars="instrument_id ts_utc", run_completion="run_id")
RATES = {"volatility", "sharpe_ratio"}


def read(file):
    with (gzip.open if file.suffix == ".gz" else open)(file, "rt", encoding="utf-8-sig", newline="") as fp:
        yield from csv.DictReader(fp)


def write(file, rows):
    rows = iter(rows)
    first = next(rows)
    with (gzip.open if file.suffix == ".gz" else open)(file, "wt", encoding="utf-8", newline="") as fp:
        writer = csv.DictWriter(fp, fieldnames=list(first))
        writer.writeheader()
        writer.writerow(first)
        writer.writerows(rows)


def load(file):
    return json.loads(file.read_text(encoding="utf-8-sig"))


def encode(v):
    return "<absent>" if v is MISSING else json.dumps(v, separators=(",", ":"))


def index(rows, columns):
    result = {}
    for n, item in enumerate(rows):
        row = item if isinstance(item, dict) else {"value": item}
        key = tuple(row[c] for c in columns.split()) if columns else (n,)
        if key in result:
            raise ValueError(("duplicate", key))
        result[key] = row
    return result


def tables(data):
    for path, group in data["now"].items():
        for tab, rows in group.items():
            yield (path, tab), rows
    for i, rows in enumerate(data["bars"], 1):
        yield (f"input/{i}", "bars"), rows
    for i, probes in enumerate(data["probes"], 1):
        for label, group in (probes or {}).items():
            for tab, rows in group.items():
                yield (f"witness/{i}/{label}", tab), rows
    yield ("conditions", "issues"), data["issues"]


def joined(tab, left, right):
    a, b = (index(rows, KEYS.get(tab)) for rows in (left, right))
    for key in dict.fromkeys([*a, *b]):
        x, y = a.get(key, {}), b.get(key, {})
        for field in dict.fromkeys([*x, *y]):
            av, bv = x.get(field, MISSING), y.get(field, MISSING)
            if MISSING in (av, bv):
                state = ABSENT
            elif encode(av) != encode(bv):
                state = "changed"
            else:
                state = BOTH if av is None else MATCH
            yield key, field, av, bv, state, x, y


def captures(root, prep, counts, rates):
    old, new = root / "attention6-final-2/capture", prep / "capture"
    names = sorted(f.name for f in old.glob("*_tables.json"))
    assert len(names) == 87 and names == sorted(f.name for f in new.glob("*_tables.json"))
    for name in names:
        w = name.removesuffix("_tables.json")
        a, b = (dict(tables(load(folder / name))) for folder in (old, new))
        for path, tab in dict.fromkeys([*a, *b]):
            k = path, tab
            for key, field, av, bv, state, x, y in joined(tab, a.get(k, []), b.get(k, [])):
                owner = ""
                if state == "changed":
                    if (w == "fe_declared" and tab == "sweep" and field in RATES
                            and x["status"] == y["status"] == "INCOMPLETE"
                            and x["annualized_return"] is y["annualized_return"] is None
                            and av is not None and bv is None):
                        state, owner = DIFF, "Cut 64 LDG-3448 tickets.yml:30218"
                        rates[path, key, field] = av
                    else:
                        raise ValueError((w, path, tab, key, field, av, bv))
                counts["captures", state] += 1
                yield dict(workload=w, path=path, table=tab, key=repr(key), field=field,
                           **{OLD: encode(av), NEW: encode(bv)}, state=state, owner=owner)


def guards(root, prep):
    original = load(root / "attention6-final-2/capture/s2_cost_chain_tables.json")["now"]["run"]["equity_curve"]
    for name in ("economic", "removed", "duplicate"):
        try:
            flags = [z[:5] for z in joined("equity_curve", original, load(prep / f"guards/{name}.json"))
                     if z[4] not in (MATCH, BOTH)]
        except ValueError as exc:
            assert name == "duplicate" and exc.args[0][0] == "duplicate"
            yield dict(probe=name, key=repr(exc.args[0][1]), field="", observed="duplicate")
            continue
        assert name != "duplicate" and len(flags) == (1 if name == "economic" else 7)
        for key, field, a, b, state in flags:
            assert (state == "changed" and field == "equity") if name == "economic" else state == ABSENT
            yield dict(probe=name, key=repr(key), field=field, observed=state)

def canonical(v):
    if isinstance(v, str) and v.endswith(".000000Z"):
        return v[:-8] + "Z"
    if isinstance(v, bool):
        return str(v).upper()
    return v


def opening_fields(data):
    pin, now = data["oracle"]["run"], data["now"]["run"]
    public, = now["public_completion"]
    rid = public["run_id"]
    for tab in ("equity_curve", "ledger_events", "run_diagnostics", "run_completion",
                "metrics", "fills"):
        current = now.get(tab, [])
        if tab == "run_completion":
            aliases = dict(completion_status="intended_terminal_status",
                           requested_start_utc="intended_start_utc", requested_end_utc="intended_end_utc")
            current = [dict(run_id=rid, **{aliases.get(f, f): v for f, v in public["completion"].items()})]
        old = index(pin.get(tab, []), KEYS[tab])
        new = index(current, KEYS[tab])
        if tab == "equity_curve":
            new = {(rid_key, canonical(ts)): row for (rid_key, ts), row in new.items()}
            assert len(new) == len(current)
        if tab not in ("metrics", "fills"):
            if old.keys() != new.keys():
                raise ValueError(("removed" if old.keys() - new.keys() else "extra", tab, old.keys() ^ new.keys()))
        for key, row in new.items():
            assert row["run_id"] == rid
            base = old.get(key, {})
            if tab == "fills":
                base = index(pin["ledger_events"], KEYS["ledger_events"])[key[:2]]
                assert base["event_type"] == "FILL"
            for field, value in row.items():
                if field == "_row":
                    continue
                source = base.get(field, MISSING)
                label = tab
                if tab == "fills" and field in ("run_id", "event_seq", "ts_utc", "instrument_id",
                                                 "side", "qty", "price", "fee"):
                    label = "fills_from_ledger"
                elif tab == "fills":
                    source = MISSING
                if tab == "run_diagnostics" and field == "feature_identity":
                    label = "diagnostics"
                    source = base["feature_identity_json"]
                if tab == "run_diagnostics" and field == "detail":
                    decoded = json.loads(base["detail_json"] or "{}") or {}
                    if base["stage"] == "reconciliation":
                        rec = index(public["reconciliation"], KEYS[tab])[key]
                        value = {k: v for k, v in rec.items() if k not in ("run_id", "diagnostic_seq", "ts_utc")}
                    value = value or {}
                    assert decoded.keys() == dict(value).keys()
                    for name, leaf in dict(value).items():
                        yield "detail", key, name, decoded[name], leaf
                else:
                    yield label, key, field, source, value

    decisions = [x for x in pin["run_diagnostics"] if x["stage"] == "decision"]
    def by_time(rows, fields):
        return index([{**x, "ts_utc": canonical(x["ts_utc"])} for x in rows], fields)

    sources = {"returns": by_time(pin["equity_curve"], "ts_utc"),
               "availability": by_time(decisions, "instrument_id ts_utc"),
               "reconciliation": index(pin["run_diagnostics"], "run_id diagnostic_seq")}
    for tab, columns in (("returns", "ts_utc"), ("availability", "instrument_id ts_utc"),
                         ("reconciliation", "run_id diagnostic_seq")):
        for key, row in index(public[tab], columns).items():
            base = sources[tab][tuple(map(canonical, key))]
            assert row["run_id"] == base["run_id"] == rid
            for field, value in row.items():
                if tab == "reconciliation" and field not in ("run_id", "diagnostic_seq", "ts_utc"):
                    # These leaves were joined to JSON by diagnostic sequence above.
                    continue
                yield tab, key, field, base.get(field, MISSING), value


def equivalent(a, b):
    if type(a) in (float, int) and isinstance(b, str):
        return a == float(b)
    return canonical(a) == canonical(b)


def openings(prep, counts, columns, runs):
    refused = defaultdict(dict)
    for x in read(prep / "opened/refusals.csv"):
        w, rid = x["workload"], x["run_id"]
        assert x["pin"] == x["prior"] and x["integrated"] == "opened"
        refused[w][x["field"]] = x["pin"]
        runs[w] = rid
    assert set(runs) == {"reconciliation_stop", "s4_cash_quantity_refused", "s4_cash_refused", "s4_quantity_refused"}
    for w, rid in runs.items():
        data = load(prep / "more" / (w + "_tables.json"))
        assert refused[w] == {"class": "ledgr_run_terminal_evidence_invalid",
                              "message": f"Run '{rid}' is INCOMPLETE without an availability-aware terminal contract."}
        assert data["oracle"]["run"]["reader_refusal"] == [refused[w]]
        assert data["now"]["run"]["public_completion"][0]["run_id"] == rid
        seen = set()
        for tab, key, field, a, b in opening_fields(data):
            k = tab, key, field
            if k in seen:
                raise ValueError(("duplicate", w, k))
            seen.add(k)
            if a is MISSING:
                state = ABSENT
            elif not equivalent(a, b):
                raise ValueError((w, k, a, b))
            else:
                state = BOTH if a is None else MATCH
            counts["openings", state] += 1
            columns[w, tab, field][state] += 1
            yield dict(workload=w, run_id=rid, table=tab, key=repr(key), field=field,
                       recorded=encode(a), current=encode(b), state=state)

def opening_guards(prep):
    for probe in ("economic", "removed", "duplicate"):
        data = load(prep / "more/reconciliation_stop_tables.json")
        rows = data["now"]["run"]["equity_curve"]
        key = (rows[0]["run_id"], canonical(rows[0]["ts_utc"]))
        if probe == "economic":
            rows[0]["equity"] = "1"
            changes = [(k, f) for tab, k, f, a, b in opening_fields(data)
                       if a is not MISSING and not equivalent(a, b)]
            assert changes == [(key, "equity")]
            observed = "changed"
        else:
            if probe == "removed":
                del rows[0]
            else:
                rows.append(rows[0])
            try:
                list(opening_fields(data))
            except ValueError as exc:
                observed = exc.args[0][0]
                assert observed == probe
            else:
                raise AssertionError(probe)
        yield dict(probe=probe, key=repr(key), field="equity", observed=observed)


def exports(prep, counts, rates):
    for file in sorted((prep / "build-joins").glob("*.csv.gz")):
        seen = set()
        for row in read(file):
            key = row["workload"], row["key"], row["field"]
            assert key not in seen, (file.name, key)
            seen.add(key)
            x, y = row[OLD], row[NEW]
            types = row["left_type"], row["right_type"]
            if "object" in types:
                assert "<absent>" in (x, y)
                state = ABSENT
            elif x == y and types[0] == types[1]:
                state = BOTH if types[0] == "NoneType" or x == '"NA"' else MATCH
            else:
                _, path, tab, candidate = json.loads(row["key"])
                assert file.name == "id8.csv.gz" and tab == "sweep" and key[0] == "fe_declared"
                assert rates[path, tuple(json.loads(candidate)), key[2]] == json.loads(x) and y == "null"
                state = DIFF
            assert state == row["state"], (file.name, key)
            counts["overlapping exports", state] += 1


def build_port(prep, counts, rates, runs):
    for name in ("build", "build_runs"):
        seen = set()
        for row in read(prep / "port-joined" / (name + ".csv")):
            key = tuple(json.loads(row["key"]))
            w = row["workload"]
            assert key not in seen, key
            seen.add(key)
            a, b = (json.loads(row[k]) for k in ("old_record", "new_record"))
            for obj in (a, b):
                if obj:
                    del obj["build"]
            if a == b and a:
                state = MATCH
            elif name == "build_runs":
                message = f"Run '{runs[w]}' is INCOMPLETE without an availability-aware terminal contract."
                assert a["condition_class"].split("/")[0] == "ledgr_run_terminal_evidence_invalid"
                assert a["detail"] == message and a["stage"] == "reader_open"
                assert b == dict(a, outcome="ran", stage="done", condition_class="", detail="")
                state = DIFF
            elif w in runs and key[1] == "reader_refusal":
                assert (a is None) == (key[2] == "") and (b is None) == (key[2] in ("class", "message"))
                state = DIFF
            elif a is None or b is None:
                state = ABSENT
            else:
                path = key[0].split("/")[1]
                assert w == "fe_declared" and key[1] == "sweep" and key[2] in RATES
                assert a["now_value"] == rates[path, (a["first_row"],), key[2]]
                assert b == dict(a, now_value="NA")
                state = DIFF
            assert state == row["state"], key
            counts[name, state] += 1


def port(review, out, columns, runs):
    homes = {x["workload"]: x["home"] for x in read(review / "port_by_workload.csv")}
    records = list(read(review / "port_review.csv"))
    totals, by_workload, evidence = Counter(), Counter(), Counter()
    for x in records:
        w = x["case"].split("/")[0]
        build = x["build"]
        x["review_1_state"] = x["state"]
        x["value_evidence"] = ""
        if x["state"] == MATCH:
            x["state"], x["value_evidence"] = RECORD, "column summary only"
            if build == NEW and w in runs:
                group = columns.get((w, x["table"], x["column"]))
                if group:
                    assert ABSENT not in group
                    if group[MATCH]:
                        x["value_evidence"] = "contains compared values"
                    else:
                        assert group[BOTH]
                        x["state"] = BOTH
                        x["value_evidence"] = x["owner_or_reason"] = "all checked cells missing on both sides"
                else:
                    assert x["table"] == "run_diagnostics, instrument decisions by time and instrument"
            evidence[build, x["value_evidence"]] += 1
        totals[build, x["state"], x["owner_or_reason"]] += 1
        by_workload[build, homes[w], w, x["kind"], x["state"]] += 1
    write(out / "port_review.csv", records)
    for name, counter, fields in [
        ("port_counts", totals, "build state reason"),
        ("port_by_workload", by_workload, "build home workload kind state"),
        ("port_evidence", evidence, "build evidence")]:
        write(out / (name + ".csv"), (dict(zip(fields.split(), k), count=n) for k, n in counter.items()))


def main(root, out):
    if not __debug__:
        raise RuntimeError("Run with assertions enabled")
    prep = root / "prep22"
    out.mkdir(parents=True)
    counts, columns, runs, rates = Counter(), defaultdict(Counter), {}, {}
    write(out / "guards.csv", guards(root, prep))
    write(out / "opening_guards.csv", opening_guards(prep))
    write(out / "reader_values.csv", openings(prep, counts, columns, runs))
    write(out / "cells.csv.gz", captures(root, prep, counts, rates))
    exports(prep, counts, rates)
    build_port(prep, counts, rates, runs)
    port(root / "prep23/review-1", out, columns, runs)
    write(out / "build_check.csv", (dict(population=k, state=s, count=n) for (k, s), n in counts.items()))


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
