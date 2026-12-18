"""Cut 44, LDG-3348: an oracle for fractional sizing in exact rational
arithmetic, written from the precision synthesis, Section 3.

    python sizing_oracle.py <new out dir>

Writes three case tables with their expected results:

    grid_cases.csv    the largest grid value no higher than a quantity
    budget_cases.csv  the weighted rule (and the whole-unit branch, d = 0)
    add_cases.csv     the add_value rule on a held position

Nothing here uses floating-point arithmetic to decide a result. A double is
its exact rational value (fractions.Fraction); fl() rounds an exact rational
to the nearest binary64, ties to even, by integer arithmetic. Every division,
addition, subtraction and multiplication of Section 3 is one exact operation
followed by one fl().

Section 3, for digits d = 1..7:  n = 10^d,  K = 2^52 - 2,  g(k) = fl(k / n)
for integer 0 <= k <= K.  P is the positive finite decision price, A the
finite non-negative budget.

    refusal     A > 0 and fl(A / P) > fl(K / n), overflow included: no result
    zero        A == 0: the weighted target is zero; an add keeps the holding
    weighted    the largest k in [0, K] with fl(g(k) * P) <= A; the target
                is g(k)
    add_value   with holding H: T(k) = fl(H + g(k)), D(k) = fl(T(k) - H);
                the largest k in [0, K] with fl(D(k) * P) <= A; the target is
                T(k), or the holding itself when T(k) == H

Both costs are non-decreasing in k (fl is monotone), so the largest k is
found by bisection on the exact predicate.

The grid and budget case generators are those of the RFC's numeric spike,
kept draw for draw (same seeds, same order), so that its counts can be
compared: 39,022 grid cases and 20,980 budget cases. The add cases are new.
"""
import csv
import math
import os
import random
import struct
import sys
from fractions import Fraction

K = 2**52 - 2
MIN_SUB = math.ulp(0.0)
MAX = sys.float_info.max


def bits(x):
    """The 64 bits of a double as an integer."""
    return int.from_bytes(struct.pack(">d", x), "big")


def from_bits(b):
    return struct.unpack(">d", b.to_bytes(8, "big"))[0]


def hx(x):
    return struct.pack(">d", x).hex()


def fl(x):
    """The binary64 nearest to the exact rational x, ties to even; overflow
    gives infinity. Integer arithmetic only."""
    x = Fraction(x)
    if x == 0:
        return 0.0
    sign = -1 if x < 0 else 1
    p, q = abs(x.numerator), x.denominator
    e = p.bit_length() - q.bit_length()
    if (p < (q << e)) if e >= 0 else ((p << -e) < q):
        e -= 1
    # 2^e <= p/q < 2^(e+1). Subnormals share the exponent -1022.
    e_eff = max(e, -1022)
    shift = 52 - e_eff
    a, b = (p << shift, q) if shift >= 0 else (p, q << -shift)
    m, r = divmod(a, b)
    if 2 * r > b or (2 * r == b and m % 2):
        m += 1
    if m == 2**53:
        m //= 2
        e_eff += 1
    if e_eff > 1023:
        return sign * math.inf
    return sign * math.ldexp(m, e_eff - 52)


def grid(k, n):
    return fl(Fraction(k, n))


def largest(affordable):
    """The largest k in [0, K] for which the monotone predicate holds; it
    holds at 0."""
    lo, hi = 0, K + 1
    while hi - lo > 1:
        mid = (lo + hi) // 2
        if affordable(mid):
            lo = mid
        else:
            hi = mid
    return lo


def step_status(d, budget, price):
    if not math.isfinite(d) or int(d) != d or not 0 <= d <= 7:
        return "invalid_step"
    if not math.isfinite(budget) or budget < 0:
        return "invalid_budget"
    if not math.isfinite(price) or price <= 0:
        return "invalid_price"
    return "ok"


# ---- The three functions -----------------------------------------------------

def grid_floor(d, q_bits):
    """The largest grid value no higher than the quantity (spike's form)."""
    if not math.isfinite(d) or int(d) != d or not 0 <= d <= 7:
        return "invalid_step", None
    x = from_bits(q_bits)
    if not math.isfinite(x) or x < 0:
        return "invalid_quantity", None
    if d == 0:
        return "ok", q_bits if x == 0 else bits(float(math.floor(x)))
    n = 10**int(d)
    if x == 0:
        return "ok", 0
    if x > grid(K, n):
        return "range", None
    k = largest(lambda m: grid(m, n) <= x)
    return "ok", bits(grid(k, n))


def weighted(d, budget, price):
    status = step_status(d, budget, price)
    if status != "ok":
        return status, None
    q = fl(Fraction(budget) / Fraction(price))
    if d == 0:
        # The whole-unit branch as it is today: floor of the quotient.
        if budget == 0 or math.isinf(q):
            return "ok", budget if budget == 0 else q
        return "ok", float(math.floor(q))
    if budget == 0:
        return "ok", 0.0
    n = 10**int(d)
    if q > grid(K, n):
        return "range", None
    p = Fraction(price)
    k = largest(lambda m: fl(Fraction(grid(m, n)) * p) <= budget)
    return "ok", grid(k, n)


def add_value(d, budget, price, holding):
    status = step_status(d, budget, price)
    if status != "ok":
        return status, None
    if not math.isfinite(holding):
        return "invalid_holding", None
    if d == 0:
        return "invalid_step", None
    if budget == 0:
        return "ok", holding
    n = 10**int(d)
    if fl(Fraction(budget) / Fraction(price)) > grid(K, n):
        return "range", None
    h, p = Fraction(holding), Fraction(price)

    def target(m):
        return fl(h + Fraction(grid(m, n)))

    def affordable(m):
        delta = fl(Fraction(target(m)) - h)
        return fl(Fraction(delta) * p) <= budget

    t = target(largest(affordable))
    return "ok", holding if t == holding else t


# ---- Case generators ---------------------------------------------------------

def grid_cases():
    rng = random.Random(3052)
    for d in range(1, 8):
        n = 10**d
        for x in (0.0, -0.0, 5e-324, 1e-310, 1e-100, 1e300):
            yield "zero_tiny_and_large", d, bits(x)
        groups = {
            "small_lattice": list(range(1, 1001)),
            "power_edges": [2**p + i for p in range(2, 52) for i in (-1, 0, 1)],
            "upper_edges": list(range(K - 100, K + 4)),
            "random": [rng.randrange(1, K) for _ in range(600)],
        }
        for group, values in groups.items():
            for k in values:
                mid = bits(grid(k, n))
                for off in (-1, 0, 1):
                    yield group, d, mid + off
    for x in (0.0, -0.0, 5e-324, 0.29, 0.9999999999999999, 1.0,
              1.0000000000000002, float(K), float(K + 1), float(2**53), MAX):
        yield "legacy_whole", 0, bits(x)
    for d in (-1, 0, 7, 8, 1.5, math.nan, math.inf):
        for x in (-1.0, math.nan, math.inf, -math.inf, 1.0):
            yield "invalid_or_edge", d, bits(x)


def budget_cases():
    rng = random.Random(64)
    yield "quotient_overshoot", 2, 0.0013, 0.01
    yield "quotient_undershoot", 1, fl(Fraction(0.1) * Fraction(0.09)), 0.09
    yield "ordinary_exact_fit", 7, 0.5, 0.25
    for d in range(1, 8):
        n = 10**d
        yield "zero_budget", d, -0.0, MIN_SUB
        yield "zero_budget", d, 0.0, 0.01
        for label, ks in (
            ("notional_neighbors", [*range(1, 101), *(rng.randrange(1, K) for _ in range(360))]),
            ("upper_range", [K - 2, K - 1, K, K + 1, K + 2]),
        ):
            for k in ks:
                ps = (0.01, 0.09, 6.3e-11, 1e-300, 1e300, 1.0) if label == "upper_range" else (
                    rng.choice((0.01, 0.09, 6.3e-11, 1.0, 101.0051)),
                    math.ldexp(rng.uniform(0.5, 1), rng.randrange(-1022, 1024)),
                )
                for p in ps:
                    mid = fl(Fraction(grid(k, n)) * Fraction(p))
                    if not math.isfinite(mid):
                        yield label, d, MAX, p
                        continue
                    for b in (math.nextafter(mid, 0), mid, math.nextafter(mid, math.inf)):
                        yield label, d, b, p
        for b in (MIN_SUB, MIN_SUB * 2, MIN_SUB * 3, MIN_SUB * 117, sys.float_info.min,
                  math.nextafter(sys.float_info.min, 0), math.nextafter(sys.float_info.min, math.inf)):
            for p in (MIN_SUB, MIN_SUB * 9, MIN_SUB * 211, sys.float_info.min, 0.25, 1.0):
                yield "underflow_plateaus", d, b, p
        for _ in range(120):
            b, p = (math.ldexp(rng.uniform(0.5, 1), rng.randrange(-1073, 1024)) for i in range(2))
            yield "independent_inputs", d, b, p
    for b in (-0.0, 0.0, 0.35, 1.0, float(K), float(2**53), MAX):
        for p in (MIN_SUB, 0.01, 1.0, 1e8, MAX):
            yield "whole", 0, b, p
    for d, b, p in ((-1, 1, 1), (8, 1, 1), (math.nan, 1, 1), (2, -1, 1),
                    (2, math.nan, 1), (2, math.inf, 1), (2, 1, math.inf),
                    (2, 1, math.nan), (2, 1, 0), (2, 1, -1)):
        yield "invalid", d, b, p


def add_cases():
    rng = random.Random(4474)
    # The witness of the synthesis: a nominal one-step add to a holding of 1
    # has a represented delta of 0.10000000000000009 and must become no add.
    yield "named_witness", 1, 0.1, 1.0, 1.0
    yield "named_witness", 1, 0.2, 1.0, 1.0
    yield "named_witness", 2, 0.35, 0.01, 0.0
    for d in range(1, 8):
        n = 10**d
        holdings = [0.0, 1.0, 0.1, 0.3, 2.5, 0.123456789, 1e-7, 7.0000001, 1234.5678, 1e6 + 0.1,
                    float(2**40) + 0.5, float(2**52), float(2**53), 1e300,
                    grid(rng.randrange(1, 10**9), n), grid(rng.randrange(1, K), n)]
        for h in holdings:
            yield "zero_budget", d, 0.0, 1.0, h
            yield "zero_budget", d, -0.0, MIN_SUB, h
            for k in [1, 2, 3, 10, 99, *(rng.randrange(1, 10**6) for _ in range(6)),
                      *(rng.randrange(1, K) for _ in range(4))]:
                for p in (1.0, 0.01, 101.0051, rng.choice((0.09, 6.3e-11, 3.7e5)),
                          math.ldexp(rng.uniform(0.5, 1), rng.randrange(-200, 200))):
                    # A budget at, just below and just above the cost of the
                    # represented delta of k steps, and of the nominal k steps.
                    t = fl(Fraction(h) + Fraction(grid(k, n)))
                    delta = fl(Fraction(t) - Fraction(h))
                    for cost in (fl(Fraction(delta) * Fraction(p)), fl(Fraction(grid(k, n)) * Fraction(p))):
                        if not math.isfinite(cost) or cost <= 0:
                            continue
                        for b in (math.nextafter(cost, 0), cost, math.nextafter(cost, math.inf)):
                            yield "delta_neighbors", d, b, p, h
        for _ in range(60):
            b, p = (math.ldexp(rng.uniform(0.5, 1), rng.randrange(-60, 60)) for i in range(2))
            yield "independent_inputs", d, b, p, grid(rng.randrange(0, 10**7), n)
        for b in (MIN_SUB, MIN_SUB * 3, sys.float_info.min):
            for p in (MIN_SUB, MIN_SUB * 9, sys.float_info.min, 1.0):
                for h in (0.0, 1.0, 0.3):
                    yield "underflow_plateaus", d, b, p, h
        for k in (K - 1, K, K + 1, K + 2):
            for p in (1.0, 0.01, 1e-300):
                b = fl(Fraction(grid(k, n)) * Fraction(p))
                if math.isfinite(b) and b > 0:
                    for h in (0.0, 1.0):
                        yield "upper_range", d, b, p, h
    for d, b, p, h in ((0, 1, 1, 1), (8, 1, 1, 1), (2, -1, 1, 1), (2, math.nan, 1, 1),
                       (2, math.inf, 1, 1), (2, 1, 0, 1), (2, 1, math.inf, 1), (2, 1, 1, math.inf),
                       (2, 1, 1, math.nan)):
        yield "invalid", d, b, p, h


def main():
    out = sys.argv[1]
    if os.path.exists(out):
        sys.exit("the output directory exists")
    os.makedirs(out)
    counts = {}
    with open(os.path.join(out, "grid_cases.csv"), "w", newline="", encoding="ascii") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(("family", "decimals", "quantity_bits", "status", "target_bits"))
        n = 0
        for family, d, q in grid_cases():
            status, target = grid_floor(d, q)
            w.writerow((family, d, f"{q:016x}", status, "" if target is None else f"{target:016x}"))
            n += 1
        counts["grid"] = n
    with open(os.path.join(out, "budget_cases.csv"), "w", newline="", encoding="ascii") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(("case", "decimals", "budget", "price", "status", "target", "computed_cost"))
        n = 0
        for case, d, b, p in budget_cases():
            status, t = weighted(d, b, p)
            cost = "" if t is None else hx(math.inf if math.isinf(t) else fl(Fraction(t) * Fraction(p)))
            if d == 0 and t == 0 and math.copysign(1, t) < 0:
                cost = hx(-0.0)
            w.writerow((case, d, hx(b), hx(p), status, "" if t is None else hx(t), cost))
            n += 1
        counts["budget"] = n
    with open(os.path.join(out, "add_cases.csv"), "w", newline="", encoding="ascii") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(("case", "decimals", "budget", "price", "holding", "status", "target"))
        n = 0
        for case, d, b, p, h in add_cases():
            b, p, h = float(b), float(p), float(h)
            status, t = add_value(d, b, p, h)
            w.writerow((case, d, hx(b), hx(p), hx(h), status, "" if t is None else hx(t)))
            n += 1
        counts["add"] = n
    print("ORACLE cases: grid %(grid)d, budget %(budget)d, add %(add)d" % counts)


if __name__ == "__main__":
    main()
