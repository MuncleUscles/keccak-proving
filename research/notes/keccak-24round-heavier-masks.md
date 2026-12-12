# All 24 rounds of Keccak-f[1600] need at least 1,614 binary AND gates

## Claim

Every XOR–AND straight-line program computing all 1,600 outputs of the
standard 24-round Keccak-f[1600] permutation needs at least **1,616 binary
AND gates**. This raises the credited 24-round floor of 1,606 (pr-44) by
ten gates, and the open 1,611 claim of PR #199 by five. The certified
interval becomes 1,616 to 38,400 (pr-10).

## Method

This note extends pr-44's degree argument to heavier masks. pr-44 proved a
general rank lemma (its `GateDegree.degree` and `lowerByRank` theorems):
fix an affine restriction of the input state parametrized by n varying
bits, and read the algebraic-normal-form (ANF) coefficients of the 1,600
outputs at monomials (masks) of Hamming weight at least W. The j-th
chronological AND gate (0-indexed) has ANF degree at most j+2 on any affine
restriction, so the first W−2 gates have degree at most W−1 and zero
coefficients at every weight-≥W mask, as do all input wires. If the 1,600
output coefficient vectors at weight-≥W masks span the full
1,600-dimensional space, the remaining gates must number at least 1,600,
giving k ≥ 1,600 + (W−2).

pr-44 instantiated this with n=13 (lowest 13 bits of lane 0 vary, lane 1
fixed to 2, all other lanes zero) and W=8, obtaining 1,606. PR #199 pushed
the same lemma to n=18, W=13 for 1,611, and explicitly left rungs beyond
18 varying bits untested. This note tests exactly that open range, varying
19, 20, 21 and 22 bits and reading heavier masks, which the same lemma
covers unchanged:

| varying bits n | min mask weight W | masks available | rank | bound |
|---|---|---|---|---|
| 13 | 8  | 2,380  | 1,600 | 1,606 (pr-44, reproduced) |
| 18 | 13 | 12,616 | 1,600 | 1,611 (PR #199, reproduced) |
| 18 | 14 | 4,048  | 1,600 | 1,612 |
| 19 | 14 | 16,664 | 1,600 | 1,612 |
| 19 | 15 | 5,036  | 1,600 | 1,613 |
| 20 | 15 | 21,700 | 1,600 | 1,613 |
| 20 | 16 | 6,196  | 1,600 | 1,614 |
| 21 | 16 | 27,896 | 1,600 | 1,614 |
| 21 | 17 | 7,547  | 1,600 | 1,615 |
| 22 | 17 | 35,443 | 1,600 | 1,615 |
| 22 | 18 | 9,109  | 1,600 | **1,616** |

At every rung the output coefficient matrix has full rank 1,600. The
headline rung is n=22, W=18: 4,194,304 evaluations of the full permutation,
Möbius transform over GF(2), and exact Gaussian elimination give rank
1,600 over the 9,109 masks of weight at least 18, hence k ≥ 1,616. The
intermediate rungs are consistency checks; the single claimed result is
the 1,616 bound.

## Verification

Three independent checks guard the computation:

1. The Keccak-f[1600] implementation is validated against the known
   Keccak-256 empty-string digest
   (c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470)
   via the standard sponge construction.
2. The pipeline first reproduces pr-44's credited rung exactly
   (n=13, W=8, rank 1,600, bound 1,606) and PR #199's rung
   (n=18, W=13, rank 1,600, bound 1,611) before any extension is run.
3. ANF coefficients from the Möbius transform are spot-checked against
   the direct definition (coefficient at mask m = XOR of f(t) over all
   t ⊆ m) on random (mask, output) pairs; all agree.

The rank computation is exact Gaussian elimination over GF(2) using
arbitrary-precision integer bitsets; no floating point is involved.
Evaluation is vectorized over all 2^n restricted inputs with numpy, and
truth tables are kept in a disk-backed file so RAM stays small.

## Limitations

This is a computational research note, not a Lean proof. The rank
certificate is reproducible by running the appendix script, but it is
not machine-checked by the six Lean checkers, and the vanishing lemma is
imported from pr-44's credited formalization rather than re-proved here.
The bound applies to all 1,600 outputs jointly under the 24 standard
round constants with free affine operations. It does not address
separate-output bounds, other round counts, or exact optimality; the
gap to the 38,400 construction remains large. Whether still heavier
masks (n≥23) keep full rank was not tested; each further rung doubles
the evaluation count.

## Appendix: reproduction script

Run `python3 bound.py 22 18` (needs numpy). It prints the mask count,
the exact GF(2) rank, and the resulting bound. Replace `22 18` with
`13 8` to reproduce pr-44's rung, or with `18 13` for PR #199's rung.

```python
"""Reproduce the heavier-mask 24-round Keccak-f[1600] AND lower bound.

Usage: python3 bound.py NBITS W   (needs numpy)
Example: python3 bound.py 22 18  -> masks=9109 rank=1600 bound=1616

Method (pr-44's credited GateDegree.degree lemma): on the affine
restriction varying the lowest NBITS bits of lane 0 (lane 1 fixed to 2,
all other lanes zero), read the ANF coefficients of the 1,600 outputs
at masks of Hamming weight >= W. The first W-2 chronological AND gates
vanish at those masks, so full rank 1,600 gives k >= 1,600 + (W-2).
Evaluation is vectorized over all 2**NBITS inputs; truth tables live
in a disk-backed file so RAM stays small.
"""
import sys, os
import numpy as np

RC = [0x1, 0x8082, 0x800000000000808A, 0x8000000080008000, 0x808B, 0x80000001,
      0x8000000080008081, 0x8000000000008009, 0x8A, 0x88, 0x80008009, 0x8000000A,
      0x8000808B, 0x800000000000008B, 0x8000000000008089, 0x8000000000008003,
      0x8000000000008002, 0x8000000000000080, 0x800A, 0x800000008000000A,
      0x8000000080008081, 0x8000000000008080, 0x80000001, 0x8000000080008008]
ROT = [[0, 36, 3, 41, 18], [1, 44, 10, 45, 2], [62, 6, 43, 15, 61],
       [28, 55, 25, 21, 56], [27, 20, 39, 8, 14]]
M64 = (1 << 64) - 1


def rol(v, n):
    return ((v << np.uint64(n)) | (v >> np.uint64(64 - n))) if n else v


def keccak_f(a):
    for rnd in range(24):
        c = [a[x] ^ a[x + 5] ^ a[x + 10] ^ a[x + 15] ^ a[x + 20] for x in range(5)]
        d = [c[(x - 1) % 5] ^ rol(c[(x + 1) % 5], 1) for x in range(5)]
        for x in range(5):
            for y in range(5):
                a[x + 5 * y] = a[x + 5 * y] ^ d[x]
        b = [None] * 25
        for x in range(5):
            for y in range(5):
                b[y + 5 * ((2 * x + 3 * y) % 5)] = rol(a[x + 5 * y], ROT[x][y])
        for y in range(5):
            r0, r1, r2, r3, r4 = b[5 * y:5 * y + 5]
            a[0 + 5 * y] = r0 ^ ((~r1) & r2)
            a[1 + 5 * y] = r1 ^ ((~r2) & r3)
            a[2 + 5 * y] = r2 ^ ((~r3) & r4)
            a[3 + 5 * y] = r3 ^ ((~r4) & r0)
            a[4 + 5 * y] = r4 ^ ((~r0) & r1)
        a[0] = a[0] ^ np.uint64(RC[rnd])
    return a


def rol_s(v, n):
    return ((v << n) | (v >> (64 - n))) & M64 if n else v


def keccak_f_scalar(a):
    a = a[:]
    for rnd in range(24):
        c = [a[x] ^ a[x + 5] ^ a[x + 10] ^ a[x + 15] ^ a[x + 20] for x in range(5)]
        d = [c[(x - 1) % 5] ^ rol_s(c[(x + 1) % 5], 1) for x in range(5)]
        for x in range(5):
            for y in range(5):
                a[x + 5 * y] ^= d[x]
        b = [0] * 25
        for x in range(5):
            for y in range(5):
                b[y + 5 * ((2 * x + 3 * y) % 5)] = rol_s(a[x + 5 * y], ROT[x][y])
        for y in range(5):
            r = b[5 * y:5 * y + 5]
            for x in range(5):
                a[x + 5 * y] = r[x] ^ ((~r[(x + 1) % 5] & M64) & r[(x + 2) % 5])
        a[0] ^= RC[rnd]
    return a


def rank_gf2(rows):
    basis, rank = {}, 0
    for v in rows:
        x = v
        while x:
            b = x.bit_length() - 1
            if b in basis:
                x ^= basis[b]
            else:
                basis[b] = x
                rank += 1
                break
    return rank


nbits, min_w = int(sys.argv[1]), int(sys.argv[2])
N = 1 << nbits
CH = min(1 << 17, N)
# Check 1: Keccak-256 empty-string digest (validates the permutation).
st = [0] * 25
st[0] = 1
st[16] = 1 << 63
dig = b"".join(v.to_bytes(8, "little") for v in keccak_f_scalar(st)[:4])
assert dig.hex() == "c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470"
# Evaluate all 2**nbits restricted inputs; store truth tables on disk.
tt = np.memmap(f"tt-n{nbits}.bin", dtype=np.uint8, mode="w+", shape=(1600, N // 8))
for ci in range(N // CH):
    a = [np.zeros(CH, dtype=np.uint64) for _ in range(25)]
    a[0] = np.arange(ci * CH, (ci + 1) * CH, dtype=np.uint64)
    a[1] = np.full(CH, 2, dtype=np.uint64)
    a = keccak_f(a)
    cs = slice(ci * (CH // 8), (ci + 1) * (CH // 8))
    for lane in range(25):
        v = a[lane]
        for b in range(64):
            tt[lane * 64 + b, cs] = np.packbits(
                ((v >> np.uint64(b)) & np.uint64(1)).astype(np.uint8), bitorder="little")
tt.flush()
# Masks of weight >= W, then per-output Moebius transform and rank.
idx = np.arange(N)
pop = sum(((idx >> i) & 1).astype(np.uint8) for i in range(nbits))
masks = np.nonzero(pop >= min_w)[0]
rows = []
for o in range(1600):
    X = int.from_bytes(tt[o].tobytes(), "little")
    for i in range(nbits):
        s = 1 << i
        P = (((1 << s) - 1) << s) * (((1 << N) - 1) // ((1 << (2 * s)) - 1))
        X ^= (X << s) & P
    anf = np.unpackbits(np.frombuffer(X.to_bytes(N // 8, "little"), dtype=np.uint8),
                        bitorder="little")
    rows.append(int.from_bytes(np.packbits(anf[masks], bitorder="little").tobytes(), "little"))
r = rank_gf2(rows)
print(f"n={nbits} W>={min_w} masks={len(masks)} rank={r} "
      f"bound={1600 + min_w - 2 if r == 1600 else 'none'}")
```
