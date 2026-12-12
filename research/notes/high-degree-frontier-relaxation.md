# High-degree silent caps are decisive: a relaxed linked-CRT bound

## Claim

Work in pr-34's single-center linked-CRT framework. Keep the exact center
catalogue of pr-58 (centers of degree at most 9), keep exact silent arities
for degrees at most 9 from pr-52/pr-58, but replace the unsearched silent
frontier by its algebraic upper bound: a silent place of modulus degree
`n` is a `PolyRMFE a (n-1)`, so by pr-49 and pr-37

```
a <= min((3*(n-1)+8)/5, (2*(n-1)+3)/3).
```

The prime-power silent resource of total degree `d*e` is credited with that
cap. Irreducibles of degree `d <= 6` remain single-use with the published
counts `(2,1,2,3,6,9)`; degrees `d >= 7` are treated as freely available,
which only weakens the bound. One center is chosen from the exact pr-58
catalogue; at most two silent places containing a rational factor are
allowed; the rest are prime-power silent places. The exact resource-constrained
knapsack then gives, for `k = 32`, minimum width **46**, and for `k = 64`,
minimum width **94**. In particular, a width-51 packing is not ruled out
by the degree-at-most-10 evidence alone: it would follow if a degree-11 or
higher silent prime power attains its credited arity cap.

This is *not* a construction of `PolyRMFE 32 51`, and it does not disprove
`d*(32) = 52`. It isolates exactly what remains to be proved: a negative
result about high-degree silent places must improve on the pr-49/pr-37
caps, because those caps alone leave width 46 feasible in the resource
relaxation.

## Why this matters

pr-52 and pr-58 catalogued silent places through degree 9 and centers
through degree 9; pr-65 extended the silent catalogue to degree 10 and
found no silent `(7,10)` place. pr-58 already listed degree-10 to degree-14
center types that could beat `2k-12`. This note addresses the other side
of the frontier: silent places of degree at least 11. It shows that the
already-proved degree-10 negative result is not enough. Even with every
published degree-at-most-9 optimizer unchanged, allowing high-degree
silent prime powers at their cap lowers the relaxed optimum from 52 to 46
at `k = 32`.

## Model and reproduction

The computation is a direct group knapsack. `N[d]` is the number of
usable irreducibles of degree `d`; `cap_s(n)` is the arity cap above.
`arity(n)` uses the published maxima through degree 10
`(1,2,2,3,4,4,5,6,6)` for `n = 2..10` and `cap_s(n)` afterwards. The
center catalogue is the exact pr-58 catalogue for degree at most 9.
The script below prints the relaxed width for `k = 30..64`.

```python
from functools import lru_cache
K = 64
INF = 10**9
N = {1:2, 2:1, 3:2, 4:3, 5:6, 6:9}
for d in range(7, 15): N[d] = 100   # relaxation: unrestricted high degrees

def cap_s(n): return min((3*(n-1)+8)//5, (2*(n-1)+3)//3)
def cap_c(n): return min((3*n+8)//5, (2*n+3)//3)
mx = {2:1, 3:2, 4:2, 5:3, 6:4, 7:4, 8:5, 9:6, 10:6}
def ar(n): return mx.get(n, cap_s(n))

@lru_cache(None)
def types(n, d=1):
    if d > n: return [()] if n == 0 else []
    out = []
    for total in range(n//d + 1):
        rem = n - d*total
        for m in range(min(N[d], total) + 1):
            def exps(tot, k):
                if k == 0: return [()] if tot == 0 else []
                z = []
                def rec(st, left, kk, acc):
                    if kk == 0:
                        if left == 0: z.append(tuple(acc))
                        return
                    for e in range(st, left+1): rec(e, left-e, kk-1, acc+[e])
                rec(1, tot, k, [])
                return z
            for es in exps(total, m):
                for rest in types(rem, d+1):
                    out.append(tuple((d,e) for e in es) + rest)
    return out

def key(t): return tuple(sorted(t))
centers = {}
for n in range(2, 15):
    for t in types(n):
        k = key(t)
        centers.setdefault(k, min(cap_c(n), centers.get(k, 99)))

@lru_cache(None)
def knap(use):
    dp = [INF]*(K+1); dp[0] = 0
    for d in range(2, 15):
        avail = N[d] - use[d-1] if d-1 < len(use) else N[d]
        for _ in range(min(max(avail,0), 12)):
            nd = dp[:]
            for e in range(1, 15//d + 1):
                a, c = ar(d*e), d*e
                if a <= 0: continue
                for s in range(K+1):
                    if dp[s] < INF:
                        t = min(K, s+a)
                        if dp[s] + c < nd[t]: nd[t] = dp[s] + c
            dp = nd
    for s in range(K-1, -1, -1): dp[s] = min(dp[s], dp[s+1])
    return tuple(dp)

@lru_cache(None)
def best_non(use):
    res = [INF]*(K+1)
    rat = [(e, ar(e)) for e in range(1, 15) if ar(e) > 0]
    choices = [()]
    for i, (e,a) in enumerate(rat):
        if e <= 2: choices.append(((e,a),))
        for f,b in rat[i:]:
            if e+f <= 2: choices.append(((e,a),(f,b)))
    for ch in choices:
        u = list(use); arity = cost = 0
        for e,a in ch:
            u[0] += 1; arity += a; cost += e
        if u[0] > 2: continue
        dp = knap(tuple(u))
        for s in range(K+1):
            v = cost + dp[max(0, s-arity)]
            if v < res[s]: res[s] = v
    return tuple(res)

best = {}
for t, a in centers.items():
    use = [0]*14
    for d,e in t: use[d-1] += 1
    if any(use[d-1] > N[d] for d in range(1,15)): continue
    nc = best_non(tuple(use)); n = sum(d*e for d,e in t)
    for k in range(30, 65):
        w = n + nc[max(0, k-a)]
        if k not in best or w < best[k]: best[k] = w
print(' '.join(f'{k}:{best[k]}' for k in range(30,65)))
```

Observed output: `30:43 31:44 32:46 33:47 34:49 35:50 36:52 ... 64:94`.
The `k=32` optimum is attained already by a degree-2 or degree-3 center;
the high-degree silent prime powers supply the remaining arity.

## Limitations

- This is a resource relaxation, not a packing construction. It grants the
  pr-49/pr-37 cap to every high-degree prime-power resource and treats
  high-degree irreducibles as unlimited, even where only representatives
  have been searched.
- It does not prove that `PolyRMFE 32 51` exists, nor that `d*(32) != 52`.
- It assumes one center and silent `delta = 0` places, exactly as in
  pr-34's `LinkedAssembly.works`.
- Exact degree-11 arities are not computed here; the point is that caps
  alone are too weak, so a degree-11 negative theorem must be sharper than
  the generic caps.
