# All 24 rounds of Keccak-f[1600] need at least 1,611 binary AND gates

## Claim

Every XOR–AND straight-line program computing all 1,600 outputs of the
standard 24-round Keccak-f[1600] permutation needs at least **1,611 binary
AND gates**. This raises the credited 24-round floor of 1,606 (pr-44) by
five gates. The certified interval becomes 1,611 to 38,400 (pr-10).

## Method

This note extends pr-44's degree-eight argument. pr-44 proved a general
rank lemma (its `GateDegree.degree` and `lowerByRank` theorems): fix an
affine restriction of the input state parametrized by n varying bits, and
read the algebraic-normal-form (ANF) coefficients of the 1,600 outputs at
monomials (masks) of Hamming weight at least W. The j-th chronological AND
gate has ANF degree at most j+2 on any affine restriction, so the first
W−2 gates have zero coefficients at every weight-≥W mask, as do all input
wires. If the 1,600 output coefficient vectors at weight-≥W masks span
the full 1,600-dimensional space, the remaining gates must number at
least 1,600, giving k ≥ 1,600 + (W−2).

pr-44 instantiated this with n=13 (lowest 13 bits of lane 0 vary, lane 1
fixed to 2, all other lanes zero) and W=8, obtaining 1,606. The expired
audit in PR #66 observed that the weight-eight instance is sharp at six
gates — inherent, since W−2=6. This note varies more input bits and
reads heavier masks, which the same lemma covers unchanged:

| varying bits n | min mask weight W | masks available | rank | bound |
|---|---|---|---|---|
| 13 | 8  | 2,380  | 1,600 | 1,606 (pr-44, reproduced) |
| 14 | 9  | 3,473  | 1,600 | 1,607 |
| 15 | 10 | 4,944  | 1,600 | 1,608 |
| 16 | 11 | 6,885  | 1,600 | 1,609 |
| 17 | 12 | 9,402  | 1,600 | 1,610 |
| 18 | 13 | 12,616 | 1,600 | **1,611** |

At every rung the output coefficient matrix has full rank 1,600. The
headline rung is n=18, W=13: 262,144 evaluations of the full permutation,
Möbius transform over GF(2), and exact Gaussian elimination give rank
1,600 over the 12,616 masks of weight at least 13, hence k ≥ 1,611.

## Verification

Three independent checks guard the computation:

1. The Keccak-f[1600] implementation is validated against the known
   Keccak-256 empty-string digest
   (c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470)
   via the standard sponge construction.
2. The pipeline first reproduces pr-44's credited rung exactly
   (n=13, W=8, rank 1,600, bound 1,606) before any extension is run.
3. ANF coefficients from the Möbius transform are spot-checked against
   the direct definition (coefficient at mask m = XOR of f(t) over all
   t ⊆ m) on random (mask, output) pairs; all agree.

The rank computation is exact Gaussian elimination over GF(2) using
arbitrary-precision integer bitsets; no floating point is involved.

## Limitations

This is a computational research note, not a Lean proof. The rank
certificate is reproducible by running the appendix script, but it is
not machine-checked by the six Lean checkers, and the vanishing lemma is
imported from pr-44's credited formalization rather than re-proved here.
The bound applies to all 1,600 outputs jointly under the 24 standard
round constants with free affine operations. It does not address
separate-output bounds, other round counts, or exact optimality; the
gap to the 38,400 construction remains large. Whether still heavier
masks (n≥19) keep full rank was not tested; each further rung doubles
the evaluation count.

## Appendix: reproduction script

Run `python3 bound.py 18 13` (needs numpy). It prints the mask count,
the exact GF(2) rank, and the resulting bound. Replace `18 13` with
`13 8` to reproduce pr-44's rung.

```python
import sys
import numpy as np

M = (1 << 64) - 1
RC = [0x1,0x8082,0x800000000000808A,0x8000000080008000,0x808B,0x80000001,
0x8000000080008081,0x8000000000008009,0x8A,0x88,0x80008009,0x8000000A,
0x8000808B,0x800000000000008B,0x8000000000008089,0x8000000000008003,
0x8000000000008002,0x8000000000000080,0x800A,0x800000008000000A,
0x8000000080008081,0x8000000000008080,0x80000001,0x8000000080008008]
ROT = [[0,36,3,41,18],[1,44,10,45,2],[62,6,43,15,61],[28,55,25,21,56],
[27,20,39,8,14]]

def rol(v, n):
    return ((v << n) | (v >> (64 - n))) & M if n else v

def keccak_f(a):
    a = a[:]
    for rnd in range(24):
        c = [a[x]^a[x+5]^a[x+10]^a[x+15]^a[x+20] for x in range(5)]
        d = [c[(x-1) % 5] ^ rol(c[(x+1) % 5], 1) for x in range(5)]
        for x in range(5):
            for y in range(5):
                a[x+5*y] ^= d[x]
        b = [0]*25
        for x in range(5):
            for y in range(5):
                b[y+5*((2*x+3*y) % 5)] = rol(a[x+5*y], ROT[x][y])
        for y in range(5):
            r = b[5*y:5*y+5]
            for x in range(5):
                a[x+5*y] = r[x] ^ ((~r[(x+1) % 5] & M) & r[(x+2) % 5])
        a[0] ^= RC[rnd]
    return a

def rank_gf2(rows):
    basis, rank = {}, 0
    for v in rows:
        x = v
        while x:
            b = x.bit_length() - 1
            if b in basis: x ^= basis[b]
            else: basis[b] = x; rank += 1; break
    return rank

nbits, min_w = int(sys.argv[1]), int(sys.argv[2])
n = 1 << nbits
vals = np.zeros((n, 1600), dtype=np.uint8)
for t in range(n):
    st = [0]*25; st[0] = t; st[1] = 2
    out = keccak_f(st)
    for lane in range(25):
        v, base = out[lane], lane*64
        for bit in range(64):
            vals[t, base+bit] = (v >> bit) & 1
for i in range(nbits):  # Mobius transform over GF(2)
    step = 1 << i
    idx = np.arange(n)
    sel = idx[(idx & step) != 0]
    vals[sel] ^= vals[sel ^ step]
masks = [m for m in range(n) if bin(m).count('1') >= min_w]
sub = vals[masks, :]
rows = []
for o in range(1600):
    v = 0
    for j in np.nonzero(sub[:, o])[0]:
        v |= (1 << int(j))
    rows.append(v)
r = rank_gf2(rows)
print(f"n={nbits} W>={min_w} masks={len(masks)} rank={r} bound={1600+min_w-2 if r==1600 else 'none'}")
```
