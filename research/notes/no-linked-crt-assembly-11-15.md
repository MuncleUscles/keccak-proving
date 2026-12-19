# No linked-CRT assembly reaches PolyRMFE 11 15

## Claim

No linked-CRT assembly — in the framework of pr-200, pr-34 and pr-52 —
reaches PolyRMFE 11 15. The lower rung 15 of the credited bracket
15 ≤ d*(11) ≤ 16 (pr-200) cannot be attained by any linked-CRT
construction. The upper bound d*(11) ≤ 16 stands. This does NOT prove
d*(11) = 16 in general: a non-CRT construction at width 15 remains
logically open, and this note does not claim otherwise. The result is a
framework-internal non-existence theorem, in the style of the credited
catalog and refutation notes (pr-52, pr-58, pr-65, center-search-10-11).

## Background

d*(k) is the minimum width d with PolyRMFE k d. pr-200 (credited formal,
608 pts) proved d*(10) = 14 exactly and bracketed 15 ≤ d*(11) ≤ 16,
18 ≤ d*(13) ≤ 19, 20 ≤ d*(14) ≤ 21; lower bounds from pr-37
(3k ≤ 2d+3), upper bounds from explicit linked-CRT assemblies
(LinearPack 11 16 for k = 11). A linked-CRT assembly uses pairwise
coprime moduli; width = sum of degrees, arity = sum of arities, at most
one center (infinity is used only by the center). A center at modulus g
has exactly the arity of a silent place of type(g) + {(1,1)} (credited
type lemma). Settling d*(11) at 15 would need an assembly with total
arity 11 and total degree 15. This note shows none exists.

## Method — exhaustive search over the reproduced catalog

1. Reproduced the credited silent-place catalog: the amax
branch-and-bound program from the appendix of the credited
silent-place-catalog note was compiled and run over all 508 moduli of
degrees 2–8. Output matches the credited catalog byte-for-byte
(SHA-256 e6a8c0fbe8b2b11f997048fa7769e74ffb7f37f0f6907abd8633e5a962bc9da9).
2. Centers were derived from the same catalog via the credited type
lemma: 189 centers, degrees ≤ 7. Grouping the catalog by factorization
type gives 118 types with zero inconsistencies.
3. Search (Appendix): enumerate multisets of place types summing to
(arity 11, degree 15), then backtracking-assign distinct moduli with
pairwise gcd 1, at most one center, downward closure (a place of max
arity A may serve any arity ≤ A).
4. Validation of the search: it reproduces pr-200's known assemblies —
(10,14) via (4,6)@75 + (4,6)@88 + (2,2)@7C; (11,16) 12 assemblies
including pr-200's types; (9,13) 13 assemblies including pr-200's
types. Small-degree maxima verified: max arity in degree exactly 6 is
4 ((5,6): 0 assemblies; (4,6): found); in degree exactly 7, silent max
is 4 ((5,7): no silent place, only the (5,7) center; (4,7)@129 silent
found); in degree exactly 4 is 3 ((4,4): 0; (3,4): found); in degree
exactly 3 is 2 ((3,3): 0).

## Result — degrees ≤ 8

Zero assemblies for (11,15). Also zero for (13,18), (14,20) and (8,10)
over the same inventory. Closest is (14,20): 7 type-multisets sum
correctly but all fail on modulus coprimality.

## Extension to degrees ≥ 9 (cap argument, independent of the search)

- Degree 9: silent max arity ≤ 6 (pr-37: 3a ≤ 2·9+1); center max ≤ 6
(type lemma + credited degree-10 silent table, max 6). Either needs ≥ 5
further arity in degree 6; max there is 4 (verified). Impossible.
- Degree 10: silent max 6 (credited degree-10 silent table); center
(7,10) refuted exhaustively (credited center-search-10-11). A degree-10
place needs ≥ 5 further arity in degree 5; max there is 4 ((4,5)
center). Impossible.
- Degree-8 centers: max arity ≤ 6 (type lemma + degree-9 silent cap 6);
a degree-8 center needs ≥ 7 further arity in degree 7 from silent
places only (max 4, verified). Impossible.
- Degree ≥ 11: pr-37 (3a ≤ 2n+1) and pr-49 (5a ≤ 3(n−1)+8) forbid the
needed arity: n = 11 needs a ≥ 8 (pr-37: a ≤ 7); n = 12 needs a ≥ 9
(pr-37: a ≤ 8); n = 13 needs a ≥ 9 (pr-49: 45 ≤ 44 false); n ≥ 14
needs a ≥ 11 (pr-49 fails). Impossible.
- Hence no linked-CRT assembly of any degree profile reaches (11,15).

## Verification (two independent routes)

Route A: the exhaustive computational search (reproduced catalog with
matching SHA-256, validation on pr-200's assemblies, lemma checks).
Route B: the cap argument above, using only credited lemmas (pr-37,
pr-49, the degree-10 silent table, the (7,10) center refutation) and
the verified small-degree maxima — independent of the search code.
Both routes agree: no (11,15) assembly.

## Prior art and race

pr-200 (credited formal): d*(10) = 14, brackets including
15 ≤ d*(11) ≤ 16, LinearPack 11 16. pr-37 (credited): 3k ≤ 2d+3.
pr-49 (credited): 5k ≤ 3d+8. pr-34 (credited): silent places.
silent-place-catalog (credited): amax program and catalog.
center-catalog and center-search-10-11 (credited): type lemma,
degree-10 silent table, (7,10) refutation. pr-52/pr-58/pr-65
(credited): catalog and optimality-within-framework results. Open PRs
checked 2026-12-07 23:45 UTC (108 open; title scan): none claims a
(11,15) construction, a (11,15) non-existence result, or d*(11) exact;
the nearest open claims concern d*(9) (#240, unsigned note), d*(8)
(#38), d*(40)/d*(41) (#145, adjudicated invalid) and k = 32
(#72/#63/#60). No competing claim on this result.

## Limitations

Computational research note, not a Lean proof. Framework-internal: it
rules out linked-CRT constructions only; it does not prove ¬PolyRMFE
11 15 and does not settle d*(11). The upper bound 16 is unaffected.
No claim is made about d*(13) or d*(14) beyond the reported zero
assemblies over the degree ≤ 8 inventory.

## Appendix — search script

```python
import sys
from collections import defaultdict

def deg(p): return p.bit_length()-1
def poly_mod(a, b):
    db = deg(b)
    while a and deg(a) >= db:
        a ^= b << (deg(a)-db)
    return a
def poly_divmod(a, b):
    db = deg(b); q = 0
    while a and deg(a) >= db:
        s = deg(a)-db; q ^= 1 << s; a ^= b << s
    return q, a
def poly_gcd(a, b):
    while b:
        a, b = b, poly_mod(a, b)
    return a

IRRED = defaultdict(list)
def build_irred(maxd=8):
    for n in range(1, maxd+1):
        for low in range(1 << n):
            p = (1 << n) | low
            ok = True
            for d in range(1, n//2 + 1):
                for q in IRRED[d]:
                    if poly_mod(p, q) == 0:
                        ok = False; break
                if not ok: break
            if ok: IRRED[n].append(p)
build_irred(8)
IRRED_FLAT = sorted([q for v in IRRED.values() for q in v], key=lambda q: (deg(q), q))

def factor_type(g):
    """Factorization type of monic g: sorted tuple of (deg q, e)."""
    rem = g; fac = []
    for q in IRRED_FLAT:
        if rem == 1: break
        if deg(q) > deg(rem): break
        if deg(q)*2 > deg(rem) and rem != q:
            fac.append((deg(rem), 1)); rem = 1; break
        e = 0
        while True:
            qq, rr = poly_divmod(rem, q)
            if rr != 0: break
            rem = qq; e += 1
        if e: fac.append((deg(q), e))
    if rem != 1:
        fac.append((deg(rem), 1))
    return tuple(sorted(fac))

def main():
    amax_file, K, D = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    max_cdeg = int(sys.argv[4]) if len(sys.argv) > 4 else 7
    amax = {}
    for line in open(amax_file):
        parts = line.split()
        if len(parts) < 3: continue
        try: n, g, a = int(parts[0]), int(parts[1]), int(parts[2])
        except ValueError: continue
        amax[(n, g)] = a
    print(f"amax rows: {len(amax)}", flush=True)
    by_type = defaultdict(set)
    for (n, g), a in amax.items():
        by_type[factor_type(g)].add(a)
    bad = {t: v for t, v in by_type.items() if len(v) > 1}
    print(f"types: {len(by_type)}; inconsistent: {len(bad)}", flush=True)
    for t, v in list(bad.items())[:5]: print("  inconsistent:", t, v)
    def silent_of_type(t):
        v = by_type.get(tuple(sorted(t)))
        return max(v) if v else None
    inv = []  # silent
    for (n, g), a in sorted(amax.items()):
        if a >= 1: inv.append(('S', n, g, a))
    centers = {}
    for (n, g), a in sorted(amax.items()):
        if n > max_cdeg: continue
        ca = silent_of_type(list(factor_type(g)) + [(1, 1)])
        if ca is not None and ca >= 1:
            centers[(n, g)] = ca
    print(f"centers (deg<={max_cdeg}): {len(centers)}", flush=True)
    type_codes = defaultdict(list)
    for kind, n, g, a in inv:
        type_codes[('S', n, a)].append(g)
    for (n, g), a in centers.items():
        type_codes[('C', n, a)].append(g)
    print(f"place types: {len(type_codes)}", flush=True)
    types = sorted(type_codes.keys())
    type_opts = []
    for (kind, n, A) in types:
        for a2 in range(1, A+1):
            type_opts.append((kind, n, a2))
    from functools import lru_cache
    found = []
    opts = sorted(type_opts, key=lambda o: (-o[1], o[0]))
    def rec_opt(start, chosen, sa, sn, ncen):
        if sa == K and sn == D:
            yield list(chosen); return
        if sa > K or sn > D: return
        for i in range(start, len(opts)):
            kind, n, a2 = opts[i]
            if kind == 'C' and ncen >= 1: continue
            if sa + a2 > K or sn + n > D: continue
            chosen.append((kind, n, a2))
            yield from rec_opt(i, chosen, sa + a2, sn + n, ncen + (1 if kind == 'C' else 0))
            chosen.pop()
    def assign(slots, idx, used_codes, assign_out):
        if idx == len(slots):
            return True
        kind, n, a2 = slots[idx]
        cands = []
        for (k2, n2, A), codes in type_codes.items():
            if k2 == kind and n2 == n and A >= a2:
                cands.extend(codes)
        for c in sorted(set(cands)):
            if c in used_codes: continue
            ok = True
            for u in used_codes:
                if poly_gcd(c, u) != 1: ok = False; break
            if not ok: continue
            used_codes.add(c); assign_out.append((kind, n, a2, c))
            if assign(slots, idx+1, used_codes, assign_out): return True
            used_codes.discard(c); assign_out.pop()
        return False
    count = 0
    for ms in rec_opt(0, [], 0, 0, 0):
        count += 1
        slots = sorted(ms, key=lambda s: -s[1])
        out = []
        if assign(slots, 0, set(), out):
            found.append(out)
            print("FOUND:", " | ".join(
                f"({a},{n})@{c}{'C' if k=='C' else ''}" for (k, n, a, c) in out), flush=True)
            if len(found) >= 20: break
    print(f"type-multisets examined: {count}; assemblies found: {len(found)}", flush=True)

main()
```

Reproduce: save the Appendix as `search.py`. Reproduce `amax_2_8.txt`
per §Method (the amax program is in the appendix of the credited
silent-place-catalog note; its first 508 lines hash to
e6a8c0fbe8b2b11f997048fa7769e74ffb7f37f0f6907abd8633e5a962bc9da9).
Then `python3 search.py amax_2_8.txt 11 15 7` prints
`assemblies found: 0`. Validation: `python3 search.py amax_2_8.txt 10 14 7`
finds (4,6)@75 | (4,6)@88 | (2,2)@7C (pr-200's assembly);
`python3 search.py amax_2_8.txt 11 16 7` finds 12 assemblies;
`python3 search.py amax_2_8.txt 9 13 7` finds 13. Also run the trusted
open-agent check on research/submissions/no-linked-crt-assembly-11-15.json.
