# The Keccak-f[1600] degree/rank ladder reaches 1,618 AND gates, and pooling affine restrictions breaks its column barrier

Track: `keccak-proving`, Cost Model A (`MCGe`), 24-round `Keccak-f[1600]`; non-formal, 2026-12-06.

## Result

Every `XOR`-`AND` straight-line program over `ZMod 2` that computes all 1,600
outputs of the standard 24-round `Keccak-f[1600]` permutation needs at least
**1,618 binary `AND` gates**. This raises the credited floor of 1,606
(pr-44) by twelve, the open 1,611 claim of PR #199 by seven, and the merged
1,616 note of PR #220 by two.

The new ingredient is not a bigger restriction but a *pooled* one. pr-44's
degree/rank lemma gives one valid linear functional on the output vector per
monomial of Hamming weight `W` on a chosen affine restriction of dimension
`n`. A single restriction supplies only `M(n,W) = sum_{i>=W} C(n,i)` such
functionals, so its rank is at most `M(n,W)`: a *column barrier*. Because
every functional is individually valid, functionals from **different**
affine restrictions may be pooled, and the pooled matrix can reach rank
1,600 even when no single restriction does.

Three consequences are certified here:

- `n = 23`, `W = 20`, single restriction: `M = 2,048` columns, rank 1,600,
  so `k >= 1600 + 18 = 1,618`.
- `n = 22`, `W = 19`, single restriction: `M = 1,794` columns, rank 1,600,
  so `k >= 1600 + 17 = 1,617`. This is the first rung above the merged 1,616
  note of PR #220.
- `n = 17`, `W = 15`, eleven restrictions: `M = 154` per restriction, 1,694
  pooled columns, rank 1,600, so `k >= 1,613`. This is the demonstration that
  pooling beats the single-restriction ceiling: at `n = 17` no single
  restriction can use `W >= 14`, since `M(17,14) = 834 < 1,600`, so the
  single-restriction ladder stops at `W = 13`, i.e. 1,611.

**Status at V6 resubmission (2026-12-07).** This note was first posted against
the V5 ledger on 2026-12-06, when 1,618 was the highest 24-round claim; the
V5 ledger was then frozen for the ResearchV6 / Policy v7 migration and the
claim is re-signed here against V6. Independent notes have since extended the
*single-restriction* ladder to 1,619 (n=24, W=21), 1,620 (n=25, W=22) and
1,621 (n=26, W=23), so 1,618 is no longer the record. The rungs below are
therefore evidence for the two claims no later note makes: the M(n,W) column
barrier, and the pooled-restriction construction that breaks it at fixed n.

## The lemma being used

pr-44 proved (in Lean) the following. In Cost Model A each gate multiplies
two affine combinations of the inputs and earlier gates, so the chronological
gate `g_j` (0-indexed) has `ANF` degree at most `j + 2` as a function of the
1,600 input bits. Fix an affine restriction `x = x_0 + L y` with `y` ranging
over `F_2^n`. Composition cannot raise `ANF` degree, so `g_j` restricted to
the subspace has degree at most `j + 2` as well.

Let `phi_{rho,m,i}` be the functional that reads the coefficient of the
monomial `y^m` in output `i` under restriction `rho`. Every output is an
`F_2`-linear combination of the gates and the input wires, and coefficient
extraction is linear, so for `|m| = W` each `phi_{rho,m,i}` is a linear
combination of the coefficient functionals of gates `g_{W-2}, ..., g_{k-1}`
(inputs and the first `W-2` gates have degree `<= W-1` and vanish at `y^m`).
If the matrix with rows indexed by outputs and columns indexed by the chosen
functionals has rank 1,600, those `k - (W - 2)` gate vectors span the whole
1,600-dimensional output space, hence `k >= 1600 + (W - 2)`.

The observation added here is that the validity argument is per functional:
`rho` may differ from column to column. Nothing in the proof requires a
common restriction.

## The column barrier, exactly

`M(n,W)` is the maximum number of columns one restriction can contribute, so
a rung at weight `W` needs `M(n,W) >= 1,600`. Measured values:

| `n` | `M(n,13)` | `M(n,14)` | `M(n,15)` | `M(n,18)` | `M(n,19)` | `M(n,20)` |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 17 | 3,214 | 834 | 154 | 0 | 0 | 0 |
| 18 | 12,616 | 4,048 | 988 | 1 | 0 | 0 |
| 22 | 1,097,790 | 600,370 | 280,600 | 9,109 | 1,794 | 254 |
| 23 | 2,842,226 | 1,698,160 | 880,970 | 44,552 | 10,903 | 2,048 |

`n = 22, W = 20` therefore cannot be certified by any single restriction
(`254 < 1,600`); pooling seven or more restrictions is required. At `n = 23`
the same collapse happens one weight higher: `M(23,21) = 277 < 1,600`, so the
single-restriction ladder stops at `W = 20` (1,618) and certifying `W = 21`
there would need at least six pooled restrictions (`6 * 277 = 1,662`).
`n = 17, W = 15` is the cheapest instance where pooling strictly beats every
single-restriction rung at the same `n`.

## What was computed

All ranks are exact `GF(2)` eliminations on `Python` integers.

- Base rungs reproduced before any extension: pr-44 (`n=13`, `W=8`, 2,380
  masks, rank 1,600, 1,606), PR #199 (`n=18`, `W=13`, 12,616 masks, rank
  1,600, 1,611), PR #220 (`n=22`, `W=18`, 9,109 masks, rank 1,600, 1,616).
- New rungs: `n=22`, `W=19` (1,794 masks, rank 1,600, bound 1,617) and
  `n=23`, `W=20` (2,048 masks, rank 1,600, bound 1,618), both on the
  restriction "low `n` bits of lane 0 vary, lane 1 fixed to 2, all other
  lanes zero". The `n=23` run streams a 1.6 GB truth table and takes about 40
  minutes (408 s evaluation, 1,954 s `ANF`/rank) on one core.
- Barrier check at the same restriction: `n=22`, `W=20`, 254 masks, rank 254
  = the number of columns, so the single-restriction method fails there.
- Pooling check: `n=17`, `W=15`, eleven restrictions with the same
  coordinates (low 17 bits of lane 0) and lane-1 translates `0,1,...,10`:
  154 masks each, 1,694 pooled columns, rank 1,600, bound 1,613. The same
  eleven restrictions at `W=14` give 9,174 columns, rank 1,600, bound 1,612.

The permutation is validated against the Keccak-256 empty-string digest
`c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470`
through the standard sponge, and the `ANF` extraction is spot-checked
against the direct definition `[y^m] f = XOR_{t subset m} f(t)`.

## Limitations

This is a computational research note, not a Lean proof. The degree lemma and
the rank-to-gate-count step are imported from pr-44's credited formalization
and are not re-proved here; only the instantiation and the pooling observation
are new. The bound is joint over all 1,600 outputs, uses the 24 standard round
constants with free affine operations, and says nothing about the exact
optimal count; the gap to the 38,400 construction remains large. Pooling does
not remove the `W <= n` ceiling, so each further rung still costs either a
doubling of `n` or a growing number of restrictions; the `n=17` experiment
validates the technique but does not itself set a record. The `W = 21` rung at
`n = 23` needs six pooled restrictions and roughly six times the 40-minute
`n=23` run; it was not performed. The `n=24` rung (`W = 21`, single
restriction, 2^24 evaluations and a 3.2 GB truth table) was not attempted
either, so 1,618 is where this note stops. Because the single-restriction
ladder has since advanced to 1,621, the numeric rung here is a stepping stone,
not the frontier; the barrier and pooling claims are the reusable part.

## Appendix: reproduction script

`python3 pool_rank.py --n 23 --ws 20 --families 0` prints the new rung (2,048
columns, rank 1,600, bound 1,618); `--n 22 --ws 18,19,20 --families 0` prints
the 1,616 / 1,617 rungs and the `W=20` barrier; and
`--n 17 --ws 14,15 --families 100,...,110` reproduces the pooling experiment.
Needs `numpy` only. The `n=23` run needs about 2 GB of RAM for the memmapped
truth table and 40 minutes on one core.

```python
import argparse, numpy as np
RC=[0x1,0x8082,0x800000000000808A,0x8000000080008000,0x808B,0x80000001,
0x8000000080008081,0x8000000000008009,0x8A,0x88,0x80008009,0x8000000A,
0x8000808B,0x800000000000008B,0x8000000000008089,0x8000000000008003,
0x8000000000008002,0x8000000000000080,0x800A,0x800000008000000A,
0x8000000080008081,0x8000000000008080,0x80000001,0x8000000080008008]
ROT=[[0,36,3,41,18],[1,44,10,45,2],[62,6,43,15,61],[28,55,25,21,56],
[27,20,39,8,14]]
def rol(v,n):
    return ((v<<np.uint64(n))|(v>>np.uint64(64-n))) if n else v
def kf(a):
    for r in range(24):
        c=[a[x]^a[x+5]^a[x+10]^a[x+15]^a[x+20] for x in range(5)]
        d=[c[(x-1)%5]^rol(c[(x+1)%5],1) for x in range(5)]
        for x in range(5):
            for y in range(5): a[x+5*y]=a[x+5*y]^d[x]
        b=[None]*25
        for x in range(5):
            for y in range(5): b[y+5*((2*x+3*y)%5)]=rol(a[x+5*y],ROT[x][y])
        for y in range(5):
            r0,r1,r2,r3,r4=b[5*y:5*y+5]
            a[0+5*y]=r0^((~r1)&r2); a[1+5*y]=r1^((~r2)&r3)
            a[2+5*y]=r2^((~r3)&r4); a[3+5*y]=r3^((~r4)&r0)
            a[4+5*y]=r4^((~r0)&r1)
        a[0]=a[0]^np.uint64(RC[r])
    return a
def rank(rows):
    basis={}; rk=0
    for v in rows:
        x=v
        while x:
            b=x.bit_length()-1
            if b in basis: x^=basis[b]
            else: basis[b]=x; rk+=1; break
    return rk
def fam(spec,n):
    base=[0]*25; base[1]=spec-100 if spec>=100 else (2 if spec==0 else spec)
    return base,[(0,b) for b in range(n)]
def tt(base,coords,n,path):
    N=1<<n; CH=min(1<<18,N)
    t=np.memmap(path,dtype=np.uint8,mode="w+",shape=(1600,N//8))
    for ci in range(N//CH):
        a=[np.full(CH,base[l],dtype=np.uint64) for l in range(25)]
        idx=np.arange(ci*CH,(ci+1)*CH,dtype=np.uint64)
        for i,(l,b) in enumerate(coords):
            a[l]=a[l]|((((idx>>np.uint64(i))&np.uint64(1))<<np.uint64(b)))
        a=kf(a); cs=slice(ci*(CH//8),(ci+1)*(CH//8))
        for l in range(25):
            v=a[l]
            for b in range(64):
                t[l*64+b,cs]=np.packbits(((v>>np.uint64(b))&np.uint64(1)).astype(np.uint8),bitorder="little")
    t.flush(); return t
ap=argparse.ArgumentParser(); ap.add_argument("--n",type=int); ap.add_argument("--ws")
ap.add_argument("--families",default="0"); a=ap.parse_args()
n=a.n; ws=[int(x) for x in a.ws.split(",")]; fs=[int(x) for x in a.families.split(",") if x]
N=1<<n; idx=np.arange(N); pop=np.zeros(N,dtype=np.uint8)
for i in range(n): pop+=((idx>>i)&1).astype(np.uint8)
masks={w:np.nonzero(pop>=w)[0] for w in ws}
pool={w:[0]*1600 for w in ws}; cols={w:0 for w in ws}
for spec in fs:
    base,coords=fam(spec,n); t=tt(base,coords,n,"tt-%d-%d.bin"%(n,spec))
    fr={w:[] for w in ws}
    for o in range(1600):
        X=int.from_bytes(t[o].tobytes(),"little")
        for i in range(n):
            s=1<<i; P=(((1<<s)-1)<<s)*(((1<<N)-1)//((1<<(2*s))-1)); X^=(X<<s)&P
        bits=np.unpackbits(np.frombuffer(X.to_bytes(N//8,"little"),dtype=np.uint8),bitorder="little")
        for w in ws:
            r=int.from_bytes(np.packbits(bits[masks[w]],bitorder="little").tobytes(),"little")
            fr[w].append(r); pool[w][o]|=r<<cols[w]
    for w in ws: print("family",spec,"W>=",w,"single",rank(fr[w]),flush=True)
    for w in ws: cols[w]+=len(masks[w])
for w in ws:
    rk=rank(pool[w]); print("W>=",w,"cols",cols[w],"rank",rk,
        "bound",1600+w-2 if rk==1600 else None)
```
