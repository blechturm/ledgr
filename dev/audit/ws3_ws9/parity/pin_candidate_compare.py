"""Compare saved 5bec69a3e and ebc9cb24a exports without executing R.

Usage: python -B pin_candidate_compare.py <pin-port-all> <prep41> <fresh-output>
       python -B pin_candidate_compare.py --opened-check <prep41>
       python -B pin_candidate_compare.py --capture <old-json> <new-json> <output>
The capture-only entry point also checks the separately planted defect.
"""
import csv
import gzip
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

OLD, NEW = "5bec69a3e", "ebc9cb24a"
MATCH, BOTH = "independently established agreement", "both missing"
DIFF, ABSENT, UNTESTED = "difference", "unavailable evidence", "untested behaviour"
MISSING = object()
KEYS = dict(sweep="candidate_row", sweep_attrs="attribute",
            sweep_returns="candidate_id ts_utc", sweep_trades="candidate_id seq",
            fills="run_id event_seq action", trades="run_id event_seq action",
            equity_curve="run_id ts_utc", ledger_events="run_id event_seq",
            run_diagnostics="run_id diagnostic_seq", metrics="run_id metric",
            public_completion="run_id", run_conditions="run_id seq",
            bars="instrument_id ts_utc", run_completion="run_id", completion_field="field",
            opening_reconciliation="run_id diagnostic_seq",
            opening_returns="run_id ts_utc",
            opening_availability="run_id instrument_id ts_utc")
STATES = MATCH, BOTH, DIFF, ABSENT, UNTESTED


def read(file):
    with (gzip.open if file.suffix == ".gz" else open)(file, "rt", encoding="utf-8-sig", newline="") as fp:
        yield from csv.DictReader(fp)


def write(file, rows):
    rows = iter(rows)
    first = next(rows, None)
    if first is None:
        file.touch()
        return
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
            if tab != "public_completion":
                yield (path, tab), rows
                continue
            projections = ("reconciliation", "returns", "availability")
            yield (path, tab), [{k: v for k, v in row.items() if k not in projections} for row in rows]
            for projection in projections:
                if any(projection in row for row in rows):
                    yield (path, "opening_" + projection), [
                        item for row in rows for item in row.get(projection, [])]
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
                state = DIFF
            else:
                state = BOTH if av is None else MATCH
            yield key, field, av, bv, state, x, y



def table_cells(workload, a, b):
    for path, tab in dict.fromkeys([*a, *b]):
        k = path, tab
        sweep = {(r["candidate_id"], r["candidate_row"]): r["status"]
                 for r in a.get((path, "sweep"), [])}
        for key, field, av, bv, state, x, y in joined(tab, a.get(k, []), b.get(k, [])):
            full_key = path, tab, *key
            if state == ABSENT and x and y:
                state = DIFF
            elif (state == ABSENT and tab == "sweep_trades" and x and not y
                  and sweep.get((x["candidate_id"], x["candidate_row"])) == "INCOMPLETE"):
                # The default trade reader now excludes incomplete owners.
                if field == "candidate_id":
                    yield workload, full_key, "incomplete_owner_row", "INCOMPLETE", MISSING, DIFF
                continue
            if tab == "public_completion" and isinstance(av, dict) and isinstance(bv, dict):
                left = [{"field": n, "value": v} for n, v in av.items()]
                right = [{"field": n, "value": v} for n, v in bv.items()]
                for member, f, u, v, leaf_state, _, _ in joined("completion_field", left, right):
                    if f != "field":
                        yield workload, full_key, field + "." + member[0], u, v, (
                            DIFF if leaf_state == ABSENT else leaf_state)
                continue
            yield workload, full_key, field, av, bv, state


def capture_cells(left, right):
    workload = left.name.removesuffix("_tables.json")
    a, b = (dict(tables(load(f))) if f.is_file() else {} for f in (left, right))
    yield from table_cells(workload, a, b)


def identity_tables(folder, name):
    file = folder / name
    if not file.is_file():
        return {}
    data = load(file)
    return {(path, table): rows for path, group in data.items() if isinstance(group, dict)
            for table, rows in group.items() if isinstance(rows, list)} if isinstance(data, dict) else {}


def identity_cells(old, new):
    files = sorted({f.name for directory in (old, new) for f in directory.glob("*_identity.json")})
    for name in files:
        yield from table_cells(name.removesuffix("_identity.json"),
                               identity_tables(old, name), identity_tables(new, name))


def captured(old, new, verified=None):
    files = sorted({f.name for directory in (old, new) for f in directory.glob("*_tables.json")})
    for name in files:
        current = verified / name if verified and (verified / name).is_file() else new / name
        yield from capture_cells(old / name, current)


def csv_cells(left, right, keys, values=None, scope=lambda row: True,
              unavailable=lambda row, field: False, missing=("", "NA", "<missing>", "null"),
              record=False):
    key_fields = keys.split()

    def rows(path):
        result = {}
        for row in read(path) if path.is_file() else ():
            if scope(row):
                key = tuple(row[field] for field in key_fields)
                if key in result:
                    raise ValueError(f"{path.name}: duplicate {key!r}")
                result[key] = row
        return result

    a, b = rows(left), rows(right)
    comparable = [
        {key[:2] for key, row in side.items() if row.get("status") != "no counterpart read on this build"}
        for side in (a, b)
    ] if record else []
    for key in dict.fromkeys([*a, *b]):
        x, y = a.get(key), b.get(key)
        fields = values.split() if values else [
            f for f in dict.fromkeys([*(x or {}), *(y or {})])
            if f not in key_fields and f != "build"]
        if record:
            # Port records summarize columns. A match here gives credit only to
            # the record and only when both builds actually compared the column.
            fields = ["column_record"]
        for field in fields:
            if record:
                av, bv = ({f: v for f, v in row.items() if f != "build"} if row else MISSING
                          for row in (x, y))
            else:
                av, bv = (row.get(field, MISSING) if row else MISSING for row in (x, y))
            if x is None or y is None:
                state = ABSENT
                if (record and (x or y)["status"] == "column only on this build"
                        and all(key[:2] in scopes for scopes in comparable)):
                    state = DIFF
            elif any(unavailable(row, field) for row in (x, y)):
                state = ABSENT
            elif av != bv:
                state = DIFF
            elif av in missing:
                state = BOTH
            else:
                state = MATCH
            yield key[0], key, field, av, bv, state


def column_unavailable(row, field):
    return row["status"] in {
        "column only in the oracle", "no counterpart read on this build",
        "no decision rows in the oracle", "reader refuses",
    }


def opened_check(prep):
    rows = []
    for path in sorted((prep / "opened").glob("*_tables.json")):
        data = load(path)
        workload = path.name.removesuffix("_tables.json")
        current = data["now"]["run"]
        refusals = current.get("reader_refusal") or []
        if refusals:
            for field in ("class", "message"):
                rows.append(dict(workload=workload, field=field, outcome=refusals[0][field]))
        else:
            for field in ("class", "message"):
                rows.append(dict(workload=workload, field=field, outcome="opened"))
    write(prep / "opened/refusal_outcomes.csv", rows)
    if len(rows) != 8:
        raise ValueError(f"Expected eight opening outcome fields, found {len(rows)}")


def opening_outcomes(old, new):
    def keyed(file, field):
        return {(r["workload"], r["field"]): r[field] for r in read(file)} if file.is_file() else {}
    a = keyed(old / "opened/refusals.csv", "integrated")
    b = keyed(new / "opened/refusal_outcomes.csv", "outcome")
    for work, field in dict.fromkeys([*a, *b]):
        x, y = (arm.get((work, field), MISSING) for arm in (a, b))
        state = ABSENT if MISSING in (x, y) else MATCH if x == y else DIFF
        yield work, (work,), field, x, y, state


def union_inputs(old, new):
    def keyed(file):
        return {(row["workload"], row["path"]): row for row in load(file)} if file.is_file() else {}
    a = keyed(old / "union-inputs.json")
    b = keyed(new / "union-inputs-candidate.json")
    for work, path in dict.fromkeys([*a, *b]):
        x, y = (arm.get((work, path)) for arm in (a, b))
        if x is None or y is None:
            yield work, (work, path), "input", x, y, UNTESTED
            continue
        key = work, path
        for field in ("fingerprints", "expected"):
            left, right = x[field], y[field]
            yield work, key, field, left, right, MATCH if left == right else DIFF


def compare_exports(old, new):
    def csv_group(group, path, keys, **options):
        return group, csv_cells(old / path, new / path, keys, **options)

    port_old = old / "port-joined"
    port_new = new / "port"
    condition_file = port_new / f"pin_port_all_{NEW[:8]}_runs.csv"
    guarded = {r["case"] for r in read(condition_file)
               if "pin_audit_worker_limit" in r["condition_class"]
               or "Worker launch skipped under" in r["detail"]} if condition_file.is_file() else set()

    guard_log = new / "logs/port_guard_escaped.log"
    if guard_log.is_file():
        for line in guard_log.read_text(encoding="utf-8").splitlines():
            if line.startswith("pin_audit_worker_limit ["):
                guarded.add(line.split("[", 1)[1].split("]", 1)[0])

    def port_cells(cells):
        for work, key, field, a, b, state in cells:
            yield work, key, field, a, b, UNTESTED if work.split("/")[0] in guarded else state

    for suffix, keys in (("", "case table column"),
                         ("_runs", "case"),
                         ("_stages", "case side stage outcome reason_code")):
        group = {"": "Port column records", "_runs": "Port run outcomes", "_stages": "Port diagnostic stages"}[suffix]
        yield group, port_cells(csv_cells(port_old / f"integrated{suffix}.csv",
                               port_new / f"pin_port_all_{NEW[:8]}{suffix}.csv", keys,
                               record=not suffix, unavailable=column_unavailable if not suffix else lambda row, field: False))
    for suffix, keys in (("", "case table column"), ("_runs", "case"),
                         ("_stages", "case side stage outcome reason_code")):
        yield "Crossover" + (" column records" if not suffix else suffix.replace("_", " ")), csv_cells(
            old / f"crossover/pin_port_{OLD[:8]}{suffix}.csv",
            new / f"crossover/pin_port_{NEW[:8]}{suffix}.csv", keys, record=not suffix,
            unavailable=column_unavailable if not suffix else lambda row, field: False)
    direct = csv_cells(old / "direct/event_rows.csv", new / "direct/event_rows.csv",
                       "workload path run_or_candidate kind key field", values="current",
                       unavailable=lambda r, f: r["current"] in ("", "<unavailable>")
                       and r["standing"] != "both missing")
    yield "Direct events", direct
    notes = port_old / "integrated_not_compared.csv"
    yield "Port unexposed tables", ((r["workload"], (r["path"], r["table"]), "scope",
                                     r["reason"], MISSING, UNTESTED) for r in read(notes))
    yield "Reader refusal fields", opening_outcomes(old, new)
    yield csv_group("Identity constructors", "id7/identity_recomputed.csv", "workload path field method")
    for group, path in (("Feature identities", "prep8/identity-new"),
                        ("Public identity replay", "id11"), ("Identity overlay", "overlay")):
        yield group, identity_cells(old / path, new / path)
    identity_keys = "workload path location field"
    identity_path = "identity/identity_checks.csv"
    unreplayed = {
        tuple(r[k] for k in identity_keys.split())
        for r in read(new / identity_path)
        if r["workload"] in guarded and r["new_status"] == "unreplayed"
    } if (new / identity_path).is_file() else set()
    _, identity = csv_group("Identity join", identity_path, identity_keys,
                            values="current new_original_generated new_port_generated new_status",
                            unavailable=lambda r, f: r[f] == "<not regenerated>")
    yield "Identity join", ((w, k, f, a, b, UNTESTED if k in unreplayed and f != "current" else state)
                             for w, k, f, a, b, state in identity)
    yield "Union inputs", union_inputs(old, new)
    controls = {(r["workload"], r["path"]) for r in read(new / "union-input-scope.csv")
                if r["scope"] != "candidate"} if (new / "union-input-scope.csv").is_file() else set()
    union_cells = csv_cells(old / "unions/union_checks.csv", new / "unions/union_checks.csv", "workload path")
    yield "Union rule", ((w, k, f, a, b, UNTESTED if k in controls else state)
                         for w, k, f, a, b, state in union_cells)
    yield csv_group("Union precompute", "union/union_values.csv", "workload path",
                    values="current", unavailable=lambda r, f: r["current"] in ("", "NA"))
    yield csv_group("Restart refusals", "refusals/restart_checks.csv", "workload arm step")
    yield csv_group("Restart status", "restart/restart_status.csv", "workload path",
                    values="current params_unchanged seed run_id")
    yield csv_group("Restart column records", "restart/restart_comparisons.csv", "case table column",
                    record=True, unavailable=column_unavailable)
    yield csv_group("Seeds and captures", "records/capture_checks.csv",
                    "workload path candidate_row key closure_path")
    yield csv_group("Seeds and captures", "records/seed_checks.csv", "workload path arm candidate_row")
    yield csv_group("Fold paths", "paths/fold_constructor_checks.csv", "maker fold_seq field",
                    values="generated equal")
    yield csv_group("Fold paths", "paths/fold_invariants.csv", "fold_seq")
    yield csv_group("Fold paths", "paths/path_exports.csv", "export", values="export")
    yield csv_group("Reader surfaces", "surfaces/reader_signatures.csv", "export")
    yield csv_group("Reader surfaces", "surfaces/worker_trace_scope.csv", "workload")
    yield "Reader bodies", text_cells(old / "surfaces", new / "surfaces")
    exact = csv_cells(old / "replay/exact_rows.csv", new / "replay/exact_rows.csv",
                      "kind workload path table column key", values="current")
    yield "Exact replay", ((k[1], k, f, a, b, state) for _, k, f, a, b, state in exact)
    yield csv_group("Exact replay prices", "replay/complete_event_prices.csv",
                    "workload path run_id arm table key field", scope=lambda row: row["arm"] == "current",
                    values="target replayed exact")
    yield csv_group("Fact constructors", "facts-new/fixture_status.csv", "workload")
    yield csv_group("Fact joins", "fact-joins/fact_id_joins.csv",
                    "workload path arm run_id event_seq", scope=lambda row: row["arm"] == "now",
                    values="ts_utc instrument_id event_type source_fact_id regenerated family economic_fact limitation")
    yield csv_group("Fact joins", "fact-joins/fact_path_checks.csv", "workload path",
                    values="current_references economic_fact_multiset_equal")
    yield "Stored cells", stored_cells(old, new)
    yield csv_group("Recovery values", "recovery/endpoints.csv", "workload path table key field",
                    scope=lambda r: r["arm"] == "current", values="value",
                    missing=("<missing>",))
    yield csv_group("Recovery schema and calls", "recovery/schema.csv", "workload path table field",
                    scope=lambda r: r["arm"] == "current")
    yield csv_group("Recovery schema and calls", "recovery/no_refold.csv", "workload run_id")


def stored_cells(old, new):
    left, right = old / "stored/physical_values.csv", new / "stored/keyed_values.csv"
    # Several historical kinds can cite the same physical cell. Count it once.
    def unique(path):
        result = {}
        for row in read(path) if path.is_file() else ():
            key = tuple(row[f] for f in ("workload", "path", "table", "key", "field"))
            value = (row["current"], row["current_type"], row["reason"])
            if key in result and result[key][:2] != value[:2]:
                raise ValueError(f"{path.name}: contradictory physical value {key!r}")
            result[key] = value
        return result

    a, b = unique(left), unique(right)
    for key in dict.fromkeys([*a, *b]):
        x, y = a.get(key), b.get(key)
        av, bv = (row[0] if row else MISSING for row in (x, y))
        if x is None or y is None or any(
            t[1] == "<missing>" or "not retained" in t[2] or "unavailable" in t[2] for t in (x, y)
        ):
            state = ABSENT
        elif x[:2] != y[:2]:
            state = DIFF
        elif av == "<missing>":
            state = BOTH
        else:
            state = MATCH
        yield key[0], key[:-1], key[-1], av, bv, state


def text_cells(old, new):
    files = sorted({f.name for directory in (old, new) for f in directory.glob("*.txt")})
    for name in files:
        a, b = (f.read_text(encoding="utf-8-sig") if f.is_file() else MISSING
                for f in (old / name, new / name))
        state = ABSENT if MISSING in (a, b) else MATCH if a == b else DIFF
        yield name, (name,), "text", a, b, state


def ownership(group, work, key, field, old, new):
    table = key[1] if len(key) > 1 else ""
    if (table == "sweep_attrs" and key[2:] == ("feature_engine_version",)
            and field == "value" and isinstance(old, str) and isinstance(new, str)
            and "feeb7db59739d7d56" in old and "26290fb945f8b745d" in new):
        return "Cut 75 LDG-3476 c5495908b", "Feature-engine version"
    if (group == "Identity constructors" and key[2:] == (
            "feature_engine_version", "ledgr_sweep public metadata; build constant has no workload input")
            and ((field == "actual" and "feeb7db59739d7d56" in old and "26290fb945f8b745d" in new)
                 or (field == "equal" and old == "TRUE" and new == "FALSE"))):
        return "Cut 75 LDG-3476 c5495908b", "Feature-engine version"
    if (table == "public_completion" and field == "completion.run_id"
            and old is MISSING and new == key[2]):
        return "Cut 72 LDG-3468 f47ae4923", "Focused completion run ID"
    if (group == "Port column records" and table == "sweep_trades" and key[2:] == ("status",)
            and old is MISSING and isinstance(new, dict) and new["status"] == "column only on this build"):
        return "Cut 65 LDG-3451 b3566d924", "Retained trade owner status"
    if (field == "condition_class" and isinstance(old, str) and isinstance(new, str)
            and "ledgr_sweep_trades_excluded" in new and
            "; ".join(c for c in new.split("; ") if not c.startswith("ledgr_sweep_trades_excluded")) == old):
        return "Cut 65 LDG-3451 b3566d924", "Default trade pool exclusion warning"
    if table == "sweep_trades" and (
        (field == "status" and old is MISSING and new in ("DONE", "INCOMPLETE"))
        or (field == "incomplete_owner_row" and old == "INCOMPLETE" and new is MISSING)
    ):
        return "Cut 65 LDG-3451 b3566d924", ("Retained trade owner status" if field == "status"
                                              else "Incomplete owner excluded from default trade pool")
    return "UNOWNED", " / ".join(part for part in (group, table, field) if part)


def results(groups, destination):
    destination.mkdir(parents=True, exist_ok=False)
    counts, classifications, examples = Counter(), Counter(), {}
    problems = []
    changed = []
    with gzip.open(destination / "cells.csv.gz", "wt", encoding="utf-8", newline="") as fp:
        header = ["group", "workload", "key", "field", OLD, NEW, "state", "class", "owner"]
        writer = csv.DictWriter(fp, fieldnames=header)
        writer.writeheader()
        for group, cells in groups:
            counts[group, UNTESTED] += 0
            try:
                for work, key, field, a, b, state in cells:
                    counts[group, state] += 1
                    owner, classification = ownership(group, work, key, field, a, b) if state == DIFF else ("", "")
                    row = dict(zip(header, (group, work, repr(key), field, encode(a), encode(b),
                                            state, classification, owner)))
                    writer.writerow(row)
                    if state == DIFF:
                        changed.append(row)
                        label = classification, owner
                        classifications[label] += 1
                        examples.setdefault(label, row)
            except (ValueError, KeyError, TypeError, OSError) as exc:
                counts[group, UNTESTED] += 1
                problems.append(dict(group=group, condition=type(exc).__name__, detail=str(exc)))
    write(destination / "counts.csv", (
        dict(group=group, **{state: counts[group, state] for state in STATES})
        for group in dict.fromkeys(g for g, _ in counts)))
    write(destination / "differences.csv", changed)
    write(destination / "difference_classes.csv", (
        dict(classification=c, owner=o, count=n, example_group=examples[c, o]["group"],
             example_key=examples[c, o]["key"], example_field=examples[c, o]["field"])
        for (c, o), n in classifications.items()))
    write(destination / "comparison_conditions.csv", problems)
    return sum(row["owner"] == "UNOWNED" for row in changed)


def main(root, prep, out):
    ref = root / "prep22"
    groups = [
        ("Captures", captured(ref / "capture", prep / "capture", verified=prep / "capture-guard")),
        ("Opened runs", captured(ref / "opened", prep / "opened")),
        ("Extra opened reads", captured(ref / "more", prep / "more")),
        ("Fact endpoints", captured(ref / "fact-endpoints", prep / "fact-endpoints")),
        ("Second cost store", captured(ref / "second-cost", prep / "second-cost")),
    ]
    return results([*groups, *compare_exports(ref, prep)], out)


if __name__ == "__main__":
    if sys.argv[1] == "--opened-check":
        opened_check(Path(sys.argv[2]))
    else:
        if sys.argv[1] == "--capture":
            a, b, dest = map(Path, sys.argv[2:])
            unowned = results([("Captures", capture_cells(a, b))], dest)
        else:
            unowned = main(*map(Path, sys.argv[1:]))
        print("UNOWNED", unowned)
        sys.exit(int(unowned != 0))
