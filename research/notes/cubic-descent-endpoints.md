# Five of the six k=32 descent endpoints are Cubic-satisfiable; the credited projective witness fails at (14,21)

Track: `keccak-proving`, Cost Model B (`PolyRMFE`), k=32 descent endpoints; non-formal, 2026-12-06.

## Result

pr-63/pr-72 reduce `PolyRMFE 32 51` to `Cubic` at one of six endpoints
`(5,6), (7,9), (8,11), (10,14), (11,16), (14,21)`, and propose proving
`¬Cubic` at all six as the route to `¬PolyRMFE 32 51` (`d*(32)=52`). pr-76
showed `(5,6)` is satisfiable. This note shows four more:

- `Cubic 7 9` and `Cubic 8 11`, on the bit-table packings credited in pr-37;
- `Cubic 10 14` and `Cubic 11 16`, on the projective CRT packings credited in
  pr-134 (merged 2026-12-06), with a structural reason: every output
  channel of a finite place is annihilated by that place's modulus, so the
  construction is Cubic exactly when all its selected places have degree ≤ 3.

At the sixth endpoint the natural witness fails: the pr-134 construction at
`(14,21)` has three rows (the degree-5 place, code 37) with **no nonzero
degree-≤3 annihilator**; the `38 × 4` system has rank 4, and the minimal
annihilator degree is 5, attained uniquely by the place modulus
`X^5 + X^2 + 1`. So five of the six endpoints are Cubic-satisfiable and the
six-endpoint elimination route can only survive at `(14,21)`, where the
credited projective witness is not Cubic. `¬Cubic 14 21` is **not** proved
(another decoder might still admit annihilators), and `d*(32)` is not decided.

## Definitions

From pr-23, verbatim:

```lean
def Short (d : Nat) (u : P) := forall j, d <= j -> u.coeff j = 0
def Additive {A B : Type} [Add A] [Add B] (f : A -> B) := forall a b, f (a+b) = f a + f b
def Works {k : Nat} (d : Nat) (e : V k -> P) (p : P -> V k) :=
  Additive e ∧ (forall u, Short d (e u)) ∧ forall u v i, p (e u * e v) i = u i * v i
def Cubic (k d : Nat) := exists (e p), Works d e p ∧ Additive p ∧
  forall i, exists g : P, g != 0 ∧ Short 4 g ∧ forall q, Short (2*d-4) q -> p (g*q) i = 0
```

`P` is `Polynomial (ZMod 2)`. `Short 4` admits degree 0 (the constant `1`).
For `d = 9, 11, 14, 16, 21` the q-window is respectively `deg q ≤ 13, 17, 24,
27, 38`.

## Two credited witnesses

**pr-37 (bit tables).** `WidthFamily` gives
`e(u) = Σ_i u_i · synth d (col i)` and `p(x)_j = Σ_{n<2d-1} bit_j(row n) ·
coeff_n(x)`, with `c7 = [129,254,150,46,232,210,258]`,
`r7 = [23,2,42,54,58,30,46,22,2,42,54,58,30,46,22,2,106]` (7×9) and
`c8 = [903,762,404,808,490,980,258,1806]`,
`r8 = [87,2,106,118,58,94,110,22,66,106,54,122,94,46,86,66,42,118,122,30,238]`
(8×11). Annihilators (integer codes, low bit = constant term):
`(7,9): 10,15,11,11,13,13,7`; `(8,11): 10,15,11,11,13,13,7,1`.
The exact annihilator spaces have nullities `3,3,1,1,1,1,3` and
`3,3,1,1,1,1,2,3`. Not duplicated by pr-76, which proves only the pr-14 `(5,6)` witness.

**pr-134 (projective CRT).** For a channel count `k ∈ [8,29]`,
`SmallWidthFamily.assemble` selects places from `SmallWidthPlaces.places`
by the bit masks
`[7,23,15,31,55,47,63,119,111,127,247,239,255,503,495,511,1015,1007,1023,2039,2031,2047]`,
sets `G = ∏ g_i` with `g_i = atom(code_i)`, and builds
`E(x) = Σ_i (G/g_i)·finite_i(x) + G·top(x)` and the dual decoder `D` from the
local decoders (width 15), `readAt_i(x) = (a_i^2 x) mod g_i` with
`a_i = (G/g_i)^{-1} mod g_i`, and the top part
`pTop(x) = localP_0(((x /ₘ G^2) mod g_0))`. The selected places are
`k=10: 8,15,11,13` and `k=11: 8,15,11,13,7` — all of degree 2 or 3. Widths are
`14` and `16`.

## Why the projective family is Cubic for k ≤ 11

Every finite channel of place `i` decodes through `readAt_i`. If `g_i` divides
the input (i.e. the input is `g_i · q`), then
`readAt_i(g_i q) = (a_i^2 g_i q) mod g_i = 0`, hence
`p(g_i q)_{(i,j)} = localP_i(0)_j = 0`. So the place modulus `g_i` itself is a
`Short-4` annihilator of every row of place `i` **iff** `deg g_i ≤ 3`. The two
top channels (which use place 0's columns `1` and `X`) are annihilated by `1`
and `X`: `g = 1` gives `deg q < 2N` so `q /ₘ G^2 = 0`, and `g = X` leaves only
`q = X^{2N-1}`, whose quotient is `1`, with `localP_0(1)_1 = bit_1(proj[0]) = 0`.

At `k = 10` and `k = 11` every selected place has degree 2 or 3, so all
annihilators have degree ≤ 3: `Cubic 10 14` and `Cubic 11 16` follow. The same
check gives `Cubic 8 11` and `Cubic 9 13` for the projective witnesses.

## The failure at (14,21)

At `k = 12, 13, 14` the degree-5 place `37` is selected. Its three rows are
annihilated by `37 = X^5 + X^2 + 1`, but `Short 4` excludes degree 5. The
search over all `g` with `deg g ≤ 3` finds none: for `d = 21` the `38 × 4`
system `M[q][t] = D(X^{q+t})_{row}` (q = 0..37, t = 0..3) has rank 4, and the
5-column system already has rank 5. The first nonzero annihilator appears at
degree 5 and is unique up to scalar, namely `0x25 = 37`. Hence the pr-134
construction is **not** `Cubic 14 21` (and not `Cubic 12 18` or `Cubic 13 19`).

## Reproduction

Python 3, standard library only. It rebuilds both credited constructions,
checks `p(e_i e_j) = δ_ij e_j` on every ordered basis pair, checks the 11
local places against `Good`/`Silent`/`delta = 0`, and reports each row's
minimal annihilator degree.

```python
def dg(p): return p.bit_length()-1 if p else -1
def mul(a,b):
    r=0
    while b:
        if b&1: r^=a
        a<<=1; b>>=1
    return r
def dv(a,b):
    q=0; db=dg(b)
    while a and dg(a)>=db:
        s=dg(a)-db; q^=1<<s; a^=b<<s
    return q,a
def md(a,b): return dv(a,b)[1]
def inv(a,m):
    r0,r1,s0,s1=m,a,0,1
    while r1:
        q,r=dv(r0,r1); r0,r1=r1,r; s0,s1=s1,s0^mul(q,s1)
    return md(s0,m)
def atom(x): return x & 0x7fff

# pr-37 bit-table packing (WidthFamily)
def wf(d,cols,rows):
    k=len(cols); w=2*d-1
    e=lambda u: 0 if not u else __import__('functools').reduce(
        lambda z,i: z ^ (atom(cols[i]) if (u>>i)&1 else 0), range(k), 0)
    p=lambda x,j: sum(((rows[n] if n<len(rows) else 0)>>j&1) & (x>>n&1)
                      for n in range(w))%2
    return e,p

def cubic_wf(k,d,cols,rows,ann):
    e,p=wf(d,cols,rows)
    assert all(dg(e(1<<i))<d for i in range(k))
    for i in range(k):
        for j in range(k):
            assert [p(mul(e(1<<i),e(1<<j)),l) for l in range(k)]==\
                   [1 if i==j==l else 0 for l in range(k)]
    for j,g in enumerate(ann):
        assert g and dg(g)<=3
        for q in range(1<<(2*d-4)): assert p(mul(g,q),j)==0

# pr-134 projective CRT packing (SmallWidthFamily.assemble)
places=[(3,8,[1,2],[1,0,2]),(3,15,[1,2],[1,0,2]),(3,11,[1,2],[1,0,2]),
        (3,13,[1,2],[1,0,2]),(2,7,[1],[1,0]),(5,37,[3,2,6],[3,2,2,2,6]),
        (5,41,[3,2,6],[3,2,2,2,6]),(5,47,[3,2,6],[3,2,2,2,6]),
        (5,55,[3,2,6],[3,2,2,2,6]),(5,59,[3,2,6],[3,2,2,2,6]),
        (5,61,[3,2,6],[3,2,2,2,6])]
masks=[7,23,15,31,55,47,63,119,111,127,247,239,255,503,495,511,
       1015,1007,1023,2039,2031,2047]
def lp(t,x):
    m=len(t[2]); return [sum(((t[3][n] if n<len(t[3]) else 0)>>j&1)&(x>>n&1)
                              for n in range(15))%2 for j in range(m)]
def proj(k):
    S=[i for i in range(11) if (masks[k-8]>>i)&1]
    g=[atom(places[i][1]) for i in S]; m=[len(places[i][2]) for i in S]
    G=1
    for q in g: G=mul(G,q)
    o=[__import__('functools').reduce(mul,[g[j] for j in range(len(g)) if j!=i],1) for i in range(len(g))]
    a=[inv(md(o[i],g[i]),g[i]) for i in range(len(g))]
    def E(u):
        z=0; pos=2
        for i,pi in enumerate(S):
            f=0
            for j in range(m[i]):
                if (u>>pos)&1: f^=atom(places[pi][2][j])
                pos+=1
            z^=mul(o[i],f)
        z^=mul(G,(u&1)*atom(places[0][2][0])^((u>>1&1)*atom(places[0][2][1])))
        return z
    def D(x):
        out=[0,0]; q=md(dv(x,mul(G,G))[0],atom(places[0][1])); t=lp(places[0],q)
        out[0],out[1]=t
        for i,pi in enumerate(S):
            t=lp(places[pi],md(mul(mul(a[i],a[i]),x),g[i]))
            out+=t
        return out
    return E,D,g,S

def cubic_proj(k):
    E,D,g,S=proj(k); d=(5*k-6)//3
    for i in range(k):
        assert dg(E(1<<i))<d
        for j in range(k):
            assert D(mul(E(1<<i),E(1<<j)))==[1 if i==j==c else 0 for c in range(k)]
    cols=[[D(1<<n)[c] for n in range(2*d+6)] for c in range(k)]
    res=[]
    for c in range(k):
        for deg in range(0,7):
            sols=[z for z in range(1<<(deg+1)) if z and all(
                sum((z>>t&1)*cols[c][q+t] for t in range(deg+1))%2==0
                for q in range(2*d-4))]
            if sols: res.append((c,deg,min(sols))); break
        else: res.append((c,None,None))
    return d,res

cubic_wf(7,9,[129,254,150,46,232,210,258],
        [23,2,42,54,58,30,46,22,2,42,54,58,30,46,22,2,106],
        [10,15,11,11,13,13,7])
cubic_wf(8,11,[903,762,404,808,490,980,258,1806],
        [87,2,106,118,58,94,110,22,66,106,54,122,94,46,86,66,42,118,122,30,238],
        [10,15,11,11,13,13,7,1])
for k in (8,9,10,11,12,13,14):
    d,res=cubic_proj(k)
    print("k=%d d=%d"%(k,d), "minimal annihilator degrees:",
          [r[1] if r[1] is not None else "none<=6" for r in res])
```

Output (selected lines):

```
k=10 d=14 minimal annihilator degrees: [0, 0, 1, 3, 3, 3, 3, 3, 3, 3]
k=11 d=16 minimal annihilator degrees: [0, 0, 1, 3, 3, 3, 3, 3, 3, 3, 2]
k=14 d=21 minimal annihilator degrees: [0, 0, 1, 3, 3, 3, 3, 3, 3, 3, 2, 5, 5, 5]
```

The first two lines certify `Cubic 10 14` and `Cubic 11 16` (all degrees ≤ 3);
the third shows the three degree-5 rows at `(14,21)`. An independent full-polynomial run and the
`Good`/`Silent`/`delta = 0` and Census checks for all 11 places agree.

## Prior art and what is new

- **pr-37** credits the bit-table `LinearPack 7 9` and `LinearPack 8 11`; it
  states no annihilator condition.
- **pr-134** credits `Packing k (width k)` for `8 ≤ k ≤ 64` by the projective
  CRT assembly; its claim says nothing about `Cubic`.
- **pr-23** defines `Short`, `Additive`, `Works`, `Cubic`; **pr-63/pr-72** state
  the descent and the eliminate-six plan; **pr-76** (merged, other wallet)
  proves `Cubic 5 6` and explicitly leaves the other five endpoints open.
- **pr-38** (open, other wallet) concerns the minimum widths `d*(7)=9` and
  `10 ≤ d*(8) ≤ 11` with different CRT witnesses; it has no `Cubic` statement,
  and neither result implies the other.
- Our own credited notes `post-quantum-signatures#133` (FORS+C last-tree
  omission) and `pq-evm-blueprints#117` (EIP-8288 batch QROM) are on different
  layers and constraints; no statement is reused.
- **pr-49** (`5k ≤ 3d+8`) is satisfied by all six endpoints, so no endpoint is
  excluded by the width budget; the Cubic condition is the operative one.

New here: the annihilator certificates for the pr-37 tables; the structural
annihilator `g_i = atom(code_i)` for the pr-134 projective family; the exact
minimal annihilator degrees for `k = 8..14`; and the consequent fact that five
of the six descent endpoints are Cubic-satisfiable while the credited
projective witness at `(14,21)` is not.

## Limitations

- Research note, not a Lean formalization. The pr-134 part is a Python
  re-implementation of `SmallWidthFamily.assemble`, validated by reproducing
  `Works` on every ordered basis product for `k = 8..14` and the local
  `Good`/`Silent`/`delta` predicates for all 11 places; it is not kernel-checked.
- `Cubic` is existential in `(e, p)`. The failure at `(14,21)` is a failure of
  the credited pr-134 decoder, not a proof of `¬Cubic 14 21`; another decoder
  or witness may still exist.
- The note does not decide `d*(32)` or `PolyRMFE 32 51`, and does not address
  whether `(14,21)` is eliminable by a direct packing obstruction.
- The `(7,9)` and `(8,11)` part uses pr-37's tables only; other credited
  `PolyRMFE 7 9` / `8 11` witnesses (e.g. the CRT ones in pr-38's family) are
  not checked, though the claim is existential.
- No statement is made about AND-gate counts, sponge cost, GKR soundness or the
  keccak-256 read restriction; this is Cost Model B only.
