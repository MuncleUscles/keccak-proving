# All 24 rounds of Keccak-f[1600] need at least 1,620 binary AND gates

## Claim

Every XOR–AND straight-line program computing all 1,600 outputs of the
standard 24-round Keccak-f[1600] permutation needs at least **1,620 binary
AND gates**. This raises the credited 24-round floor of 1,616 (pr-220) by
four gates, the open 1,618 claim of PR #228 by two, and the open 1,619 claim
of PR #239 by one. The certified interval becomes 1,620 to 38,400 (pr-10).

## Method

This note extends pr-44's degree argument one rung past PR #239. pr-44
proved a general rank lemma (its `GateDegree.degree` and `lowerByRank`
theorems): fix an affine restriction of the input state parametrized by n
varying bits, and read the algebraic-normal-form (ANF) coefficients of the
1,600 outputs at monomials (masks) of Hamming weight at least W. The j-th
chronological AND gate (0-indexed) has ANF degree at most j+2 on any affine
restriction, so the first W−2 gates have degree at most W−1 and zero
coefficients at every weight-≥W mask, as do all input wires. If the 1,600
output coefficient vectors at weight-≥W masks span the full 1,600-dimensional
space, the remaining gates must number at least 1,600, giving
k ≥ 1,600 + (W−2).

pr-44 instantiated this with n=13 and W=8, obtaining 1,606. PR #199 pushed
it to n=18, W=13 for 1,611; pr-220 pushed it to n=22, W=18 for 1,616;
PR #228 pushed it to n=23, W=20 for 1,618 and proved the single-restriction
barrier stops at n=23 for W=21 (M(23,21)=277 < 1,600); PR #239 took the n=24
rung (W=21) for 1,619 and claimed the single-restriction maximum — at n=24
only, since W=22 there is impossible (M(24,22)=301 < 1,600). The ladder
continues at larger n: M(25,22) = C(25,22)+C(25,23)+C(25,24)+C(25,25) =
2,300+300+25+1 = 2,626 ≥ 1,600, so a single restriction at n=25, W=22
certifies k ≥ 1,620:

| varying bits n | min mask weight W | masks available | rank | bound |
|---|---|---|---|---|
| 13 | 8  | 2,380  | 1,600 | 1,606 (pr-44, reproduced) |
| 18 | 13 | 12,616 | 1,600 | 1,611 (PR #199, reproduced) |
| 22 | 18 | 9,109  | 1,600 | 1,616 (pr-220, reproduced) |
| 22 | 19 | 1,794  | 1,600 | 1,617 (PR #228, reproduced) |
| 23 | 20 | 2,048  | 1,600 | 1,618 (PR #228, reproduced) |
| 23 | 21 | 277    | 277   | none (column barrier, reproduced) |
| 24 | 21 | 2,325  | 1,600 | 1,619 (PR #239, reproduced) |
| 25 | 22 | 2,626  | 1,600 | **1,620** |

At the headline rung the output coefficient matrix has full rank 1,600.
The headline rung is n=25, W=22: 33,554,432 evaluations of the full
permutation, Möbius transform over GF(2), and exact Gaussian elimination
give rank 1,600 over the 2,626 masks of weight at least 22, hence
k ≥ 1,620. The intermediate rungs are consistency checks; the single
claimed result is the 1,620 bound. The next single-restriction rung would
be n=26, W=23 (M(26,23)=2,952), for 1,621; it was not attempted.

## Verification

Four independent checks guard the computation:

1. The Keccak-f[1600] implementation is validated against the known
   Keccak-256 empty-string digest
   (c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470)
   via the standard sponge construction.
2. The pipeline first reproduces pr-44's credited rung exactly
   (n=13, W=8, rank 1,600, bound 1,606), PR #199's rung (n=18, W=13,
   rank 1,600, bound 1,611), pr-220's rung (n=22, W=18, rank 1,600,
   bound 1,616), PR #228's rungs (n=22, W=19, rank 1,600, bound 1,617;
   n=23, W=20, rank 1,600, bound 1,618), PR #239's rung (n=24, W=21,
   rank 1,600, bound 1,619), and #228's column barrier at n=23, W=21
   (rank 277), before the headline rung is run.
3. ANF coefficients from the Möbius transform are spot-checked against
   the direct definition (coefficient at mask m = XOR of f(t) over all
   t ⊆ m) on six random (mask, output) pairs, and against an independent
   big-integer Möbius implementation on three outputs (all 2,626 mask
   coefficients agree); all agree. The headline rank is computed by two
   different GF(2) elimination orders (highest-bit-first and
   lowest-bit-first), which agree at rank 1,600. The saved headline
   coefficient rows (1,600 rows, one hex integer per output) hash to
   SHA-256 c49b98ec2369d0978263046342035a665f065a3a527c2b15c38f994932497c04.
4. The headline n=25 run took 924.7 s in total (evaluation 223.8 s,
   ANF/rank 700.5 s) on a 1.5-CPU shared VM with numpy 1.26.4.

The rank computation is exact Gaussian elimination over GF(2) using
arbitrary-precision integer bitsets; no floating point is involved.
Evaluation is vectorized over all 2^n restricted inputs with numpy, and
truth tables are kept in a disk-backed file so RAM stays small.

## Limitations

This is a computational research note, not a Lean proof. The rank
certificate is reproducible by running the appendix script, but it is not
machine-checked by the six Lean checkers, and the vanishing lemma is
imported from pr-44's credited formalization rather than re-proved here.
The bound applies to all 1,600 outputs jointly under the 24 standard round
constants with free affine operations. It does not address separate-output
bounds, other round counts, or exact optimality; the gap to the 38,400
construction remains large. A bound above 1,620 would need the n=26 rung,
pooled affine restrictions (as in PR #228 §3), or a different method.

## Independent arithmetic check

The block below is stdlib-only Python. It re-derives every mask count and
every bound in the ladder table from first principles (the rank values
themselves are reproduced by running the appendix script, not by this
check). Paste it into `check.py` and run `python3 check.py`.

```python
"""Re-derive the ladder arithmetic from first principles (stdlib only)."""
import math


def M(n, W):
    return sum(math.comb(n, i) for i in range(W, n + 1))


ladder = [(13, 8, 2380, 1600, 1606), (18, 13, 12616, 1600, 1611),
          (22, 18, 9109, 1600, 1616), (22, 19, 1794, 1600, 1617),
          (23, 20, 2048, 1600, 1618), (23, 21, 277, 277, None),
          (24, 21, 2325, 1600, 1619), (25, 22, 2626, 1600, 1620)]
for n, W, masks, rank, bound in ladder:
    assert M(n, W) == masks, (n, W, M(n, W), masks)
    assert rank <= masks, (n, W, rank, masks)
    assert bound == (1600 + W - 2 if rank == 1600 else None), (n, W, bound)
assert M(24, 22) == 301 and M(24, 22) < 1600  # n=24 single-restriction max
assert M(25, 22) == 2626 and M(25, 22) >= 1600  # headline rung possible
assert M(26, 23) == 2952  # next rung, not attempted
print("ladder arithmetic: all mask counts and bounds re-derived OK")
print("headline: M(25,22)=2626 >= 1600, rank 1600 -> k >= 1600 + 20 = 1620")
```

## Appendix: reproduction script

Run `python3 bound.py 25 22` (needs numpy). It prints the mask count,
the exact GF(2) rank, and the resulting bound. Replace `25 22` with
`13 8` to reproduce pr-44's rung, with `18 13` for PR #199's rung, with
`22 18` for pr-220's rung, with `23 20` for PR #228's rung, or with
`24 21` for PR #239's rung.

```python
"""Compact reproduction script for the 1,620 bound (appendix version).
Usage: python3 bound.py 25 22   (needs numpy)
Method: pr-44 rank lemma on the restriction varying the lowest n bits
of lane 0 (lane 1 fixed to 2, others zero); ANF coefficients at masks
of weight >= W; full GF(2) rank 1600 gives k >= 1600 + (W-2).
"""
import itertools
import sys

import numpy as np

RC = [0x1, 0x8082, 0x800000000000808A, 0x8000000080008000, 0x808B, 0x80000001,
      0x8000000080008081, 0x8000000000008009, 0x8A, 0x88, 0x80008009, 0x8000000A,
      0x8000808B, 0x800000000000008B, 0x8000000000008089, 0x8000000000008003,
      0x8000000000008002, 0x8000000000000080, 0x800A, 0x800000008000000A,
      0x8000000080008081, 0x8000000000008080, 0x80000001, 0x8000000080008008]
ROT = [[0, 36, 3, 41, 18], [1, 44, 10, 45, 2], [62, 6, 43, 15, 61],
       [28, 55, 25, 21, 56], [27, 20, 39, 8, 14]]
M64 = (1 << 64) - 1


def rol_s(v, n):
    return ((v << n) | (v >> (64 - n))) & M64 if n else v


def kf_scalar(a):
    a = list(a)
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


def rol_v(v, n):
    return ((v << np.uint64(n)) | (v >> np.uint64(64 - n))) if n else v


def kf_vec(a):
    for rnd in range(24):
        c = [a[x] ^ a[x + 5] ^ a[x + 10] ^ a[x + 15] ^ a[x + 20] for x in range(5)]
        d = [c[(x - 1) % 5] ^ rol_v(c[(x + 1) % 5], 1) for x in range(5)]
        for x in range(5):
            for y in range(5):
                a[x + 5 * y] = a[x + 5 * y] ^ d[x]
        b = [None] * 25
        for x in range(5):
            for y in range(5):
                b[y + 5 * ((2 * x + 3 * y) % 5)] = rol_v(a[x + 5 * y], ROT[x][y])
        for y in range(5):
            r0, r1, r2, r3, r4 = b[5 * y:5 * y + 5]
            a[0 + 5 * y] = r0 ^ ((~r1) & r2)
            a[1 + 5 * y] = r1 ^ ((~r2) & r3)
            a[2 + 5 * y] = r2 ^ ((~r3) & r4)
            a[3 + 5 * y] = r3 ^ ((~r4) & r0)
            a[4 + 5 * y] = r4 ^ ((~r0) & r1)
        a[0] = a[0] ^ np.uint64(RC[rnd])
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
CH = min(1 << 15, N)
# Check 1: Keccak-256 empty-string digest validates the permutation.
st = [0] * 25
st[0] = 1
st[16] = 1 << 63
dig = b"".join(v.to_bytes(8, "little") for v in kf_scalar(st)[:4])
assert dig.hex() == "c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470"
# Evaluate all 2**nbits restricted inputs; truth tables on disk.
tt = np.memmap(f"tt-n{nbits}.bin", dtype=np.uint8, mode="w+", shape=(1600, N // 8))
for ci in range(N // CH):
    a = [np.zeros(CH, dtype=np.uint64) for _ in range(25)]
    a[0] = np.arange(ci * CH, (ci + 1) * CH, dtype=np.uint64)
    a[1] = np.full(CH, 2, dtype=np.uint64)
    a = kf_vec(a)
    cs = slice(ci * (CH // 8), (ci + 1) * (CH // 8))
    for lane in range(25):
        v = a[lane]
        for b in range(64):
            tt[lane * 64 + b, cs] = np.packbits(
                ((v >> np.uint64(b)) & np.uint64(1)).astype(np.uint8), bitorder="little")
tt.flush()
# Masks of weight >= W (generated combinatorially), then per-output
# Moebius transform and rank.
masks = []
for k in range(min_w, nbits + 1):
    for comb in itertools.combinations(range(nbits), k):
        m = 0
        for b in comb:
            m |= 1 << b
        masks.append(m)
masks = np.array(sorted(masks), dtype=np.int64)
rows = []
for o in range(1600):
    a = np.unpackbits(tt[o], bitorder="little").astype(np.uint8)
    for i in range(nbits):
        s = 1 << i
        v = a.reshape(-1, 2 * s)
        v[:, s:] ^= v[:, :s]
    rows.append(int.from_bytes(np.packbits(a[masks], bitorder="little").tobytes(), "little"))
r = rank_gf2(rows)
print(f"n={nbits} W>={min_w} masks={len(masks)} rank={r} "
      f"bound={1600 + min_w - 2 if r == 1600 else 'none'}")
```
