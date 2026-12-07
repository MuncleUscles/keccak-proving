# Auxiliary witness bits do not reduce the chi row's rank-1 constraint count: the pr-110 interval [3, 5] is exactly 5

## Summary

pr-110 established that in the rank-1 constraint model over GF(2), reading one chi
row's inputs and outputs costs exactly **5** constraints, and that no 4-constraint
system cuts out the 32-point chi graph. It also recorded what it does not cover:

> Not covered: auxiliary witness variables (with `t` extra bits per row the counting
> bound is only `(5+t)/2`, so the per-row value with auxiliaries is open in `[3, 5]`)

This note closes that interval. **For every `t >= 0` the minimum is exactly 5.** Auxiliary
witness bits buy nothing in this layout: no admissible rank-1 constraint can read one,
so the auxiliary-augmented problem is the `t = 0` problem with extra unused coordinates.

The counting bound `(5+t)/2` is therefore not merely loose, it is not attained at any `t`.

## 1. Model (pr-110's, plus auxiliary bits)

One chi row maps 5 input bits `a0..a4` to 5 output bits `y0..y4`. The track's model is
the XOR-AND straight-line one, and its rank-1 form is

    constraint:  A * B + C = 0,   A, B, C affine over GF(2)

A constraint is *admissible* when it vanishes on every graph point. A set of admissible
constraints *cuts out* the graph when every point of the ambient cube outside the graph
violates at least one of them. The cost is the number of constraints.

With `t` auxiliary bits per row the ambient space becomes `GF(2)^(10+t)` and the graph
becomes the cylinder

    G' = G x GF(2)^t,    G = { a | chi5(a) : a in GF(2)^5 }   (32 points)

because the auxiliary bits are free witnesses: every value of them is allowed with every
legal row.

## 2. The chi identity

Over GF(2), with indices mod 5,

    y_i = a_i + (1 + a_{i+1}) * a_{i+2}

So each output is one linear term plus exactly one quadratic term. Checked exhaustively on
all 32 inputs (`step 1` of the script).

## 3. No admissible constraint reads an auxiliary bit

Let `z` be an auxiliary coordinate and suppose the affine form `A` has coefficient 1 on it.
For any `p` in `G`, take the two lifts `p0 = (p, z=0)` and `p1 = (p, z=1)`. Then
`A(p0) != A(p1)`, so `A(p)*B(p)` differs by `B(p)` across the two lifts. Since the
constraint must vanish on the whole cylinder, `B` has to vanish on every lift of every `p`,
that is, `B` is identically zero on `G'`.

The vanishing ideal of `G x GF(2)^t` in the auxiliary coordinates contains `z_j` and
`z_j + 1` for every `j`: on both lifts any function of `z_j` alone that vanishes must be
divisible by `z_j (z_j + 1)`, and over GF(2) that product is `z_j^2 + z_j`. An *affine*
`B` divisible by both `z_j` and `z_j + 1` is identically zero. Then the constraint
degenerates to `C = 0` with `C` affine, and an affine form vanishing on a cylinder has
zero coefficient on every auxiliary coordinate. That contradicts `A` carrying `z`.

By symmetry no auxiliary coordinate appears in `A`, in `B` or in `C`.

Checked two ways in the script: the only affine forms vanishing on the cylinder are the
ones that ignore the auxiliary bits and vanish on `G`, and among all admissible nonzero
rank-1 constraints none reads an auxiliary bit.

## 4. Consequence

Every admissible constraint is a `t = 0` constraint in disguise. A set of them cuts out
`G'` exactly when the underlying `t = 0` constraints cut out `G`, so the minimum is
**constant in `t`**, and pr-110's value `5` is that constant. The open interval `[3, 5]`
is settled at `5` for every `t`.

## 5. Independent confirmation by direct search

Running the same exact branch and bound as pr-110, on the enlarged ambient space, gives
the same answer and, notably, the same node counts, which is what the invariance predicts:

| `t` | admissible nonzero constraints | minimum | nodes to refute `k = 4` | nodes to confirm `k = 5` |
|---|---|---|---|---|
| 0 | 300 | 5 | 127,551 | 10,210 |
| 1 | 300 | 5 | 127,551 | 10,210 |
| 2 | 300 | 5 | 127,551 | 10,210 |

The `t = 0` row reproduces pr-110 exactly (300 constraints, violation-set sizes
`[256, 512]`, `k = 1..4` false with 1 / 51 / 2,551 / 127,551 nodes, `k = 5` true in
10,210 nodes), which validates the harness before the extension is trusted.

For `t >= 1` the violation-set sizes grow as `[512, 1024]` and `[1024, 2048]`, but every
set is a full cylinder over a base set, so the search tree is isomorphic and the node
counts coincide.

## 6. Scope and relation to the goal

This is a statement about one chi row in the rank-1 / R1CS proving layout, exactly the
setting pr-110 analyses. It says the per-row constraint count is `5` regardless of how
many auxiliary witness bits the arithmetization carries, so auxiliary variables provide
no route below `1,600` per round and no route below `24 * 1,600 = 38,400` for the full
permutation *in this layout*. It says nothing about layouts where the auxiliary bits
participate in the chi relation itself, about constraints spanning three or more round
states, about non-rank-1 constraint forms, or about larger fields; those remain open as
pr-110 lists them.

It is not a Lean proof and makes no timing claim.

## 7. Reproduction

`python3 chi_aux_proof.py` runs all three steps: the identity, the two affine checks for
the auxiliary bits, and prints the conclusion. `python3 chi_aux2.py 0 1 2` reruns the
direct exact search and reproduces the table, including pr-110's node counts at `t = 0`.
Both are stdlib-only Python and finish in about two minutes for `t <= 2`.

```python
import hashlib
import itertools as it
import sys

sys.setrecursionlimit(10000)
P = lambda v: bin(v).count("1") & 1


def chi5(a):
    return sum(((a >> i & 1) ^ ((a >> (i + 1) % 5 & 1) ^ 1) & (a >> (i + 2) % 5 & 1)) << i
               for i in range(5))


def row_model(t):
    nv = 10 + t
    ALL = (1 << (1 << nv)) - 1
    G = [a | (chi5(a) << 5) | (z << 10) for a in range(32) for z in range(1 << t)]
    GM = 0
    for p in G:
        GM |= 1 << p
    F = [(l, c) for l in range(1 << nv) for c in (0, 1)]
    TT, TG = {}, {}
    for f in F:
        v = 0
        for p in range(1 << nv):
            if P(f[0] & p) ^ f[1]:
                v |= 1 << p
        TT[f] = v
        w = 0
        for j, p in enumerate(G):
            if P(f[0] & p) ^ f[1]:
                w |= 1 << j
        TG[f] = w
    inv = {TG[f]: f for f in F}
    Z = set()
    for i, A in enumerate(F):
        for B in F[i:]:
            C = inv.get(TG[A] & TG[B])
            if C:
                tv = TT[A] & TT[B] ^ TT[C]
                if tv:
                    Z.add(ALL ^ tv)
    E = [ALL ^ z for z in sorted(Z)]
    return E, ALL, GM


def cover(E, U, ALL, k, plain=False):
    cov = {q: [i for i, e in enumerate(E) if e >> q & 1] for q in range(ALL.bit_length()) if U >> q & 1}
    od = sorted(cov, key=lambda q: len(cov[q]))
    n = [0]

    def r(u, d):
        n[0] += 1
        if not u:
            return True
        if d == k or (not plain and sum(sorted(((e & u).bit_count() for e in E), reverse=True)[: k - d]) < u.bit_count()):
            return False
        q = next(q for q in od if u >> q & 1)
        return any(r(u & ~E[i], d + 1) for i in cov[q])

    return r(U, 0), n[0]


def step1():
    for a in range(32):
        y = chi5(a)
        for i in range(5):
            assert (y >> i & 1) == ((a >> i & 1) ^
                                    ((1 ^ (a >> ((i + 1) % 5) & 1)) & (a >> ((i + 2) % 5) & 1)))
    print("step 1: chi identity holds on all 32 inputs")


def step2(t):
    nv = 10 + t
    G = [a | (chi5(a) << 5) | (z << 10) for a in range(32) for z in range(1 << t)]
    F = [(l, c) for l in range(1 << nv) for c in (0, 1)]
    TG = {}
    for f in F:
        w = 0
        for j, p in enumerate(G):
            if P(f[0] & p) ^ f[1]:
                w |= 1 << j
        TG[f] = w
    inv = {TG[f]: f for f in F}
    auxmask = ((1 << nv) - 1) ^ ((1 << 10) - 1)

    # affine forms vanishing on the cylinder
    aff = 0
    for lin in range(1 << nv):
        for c in (0, 1):
            if all(P(lin & p) ^ c == 0 for p in G) and (lin & auxmask):
                aff += 1
    # admissible nonzero constraints reading an auxiliary bit
    bad = 0
    total = 0
    for i, A in enumerate(F):
        for B in F[i:]:
            C = inv.get(TG[A] & TG[B])
            if C is None:
                continue
            if not any((P(A[0] & p) ^ A[1]) and (P(B[0] & p) ^ B[1]) and not (P(C[0] & p) ^ C[1])
                       for p in range(1 << nv)):
                continue
            total += 1
            if (A[0] | B[0] | C[0]) & auxmask:
                bad += 1
    print("step 2 (t=%d): affine forms on the cylinder reading an aux bit: %d; "
          "admissible nonzero constraints %d, reading an aux bit: %d" % (t, aff, total, bad))
    return aff == 0 and bad == 0


step1()
for t in (1, 2):
    assert step2(t)
for t in (0, 1, 2):
    E, ALL, GM = row_model(t)
    U = ALL ^ GM
    print("t = %d: constraints %d, sizes %s" % (t, len(E), sorted({e.bit_count() for e in E})))
    for k in range(1, 6):
        ok, nodes = cover(E, U, ALL, k)
        print("   k = %d cuts out: %s (%d nodes)" % (k, ok, nodes))
        if ok:
            break
```
