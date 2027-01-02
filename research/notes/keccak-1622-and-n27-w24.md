# All 24 rounds of Keccak-f[1600] need at least 1,622 binary AND gates

## Claim

Every XOR–AND straight-line program computing all 1,600 outputs of the
standard 24-round Keccak-f[1600] permutation needs at least **1,622 binary
AND gates**. This raises the credited computational floor of 1,621
([PR #257](https://github.com/MuncleUscles/keccak-proving/pull/257),
`keccak-1621-and-n26-w23`) by one gate. The certified Cost Model A interval
becomes **1,622 to 38,400** (upper from pr-10 `Goal2_Baseline`).

## Method

This note extends pr-44's degree/rank lemma one rung past PR #257. Fix an
affine restriction of the input state with *n* varying bits and read the
algebraic-normal-form (ANF) coefficients of the 1,600 outputs at monomials
(masks) of Hamming weight at least *W*. The *j*-th chronological AND gate
(0-indexed) has ANF degree at most *j+2* on any affine restriction, so the
first *W−2* gates have degree ≤ *W−1* and vanish at every weight-≥*W* mask
(as do input wires). If the 1,600 output coefficient vectors at those masks
span a 1,600-dimensional space, at least 1,600 further gates are required,
giving *k ≥ 1,600 + (W−2)*.

PR #257 instantiated *n*=26, *W*=23 for bound 1,621 and left the next
single-restriction rung open. Here
*M(27,24)=C(27,24)+C(27,25)+C(27,26)+C(27,27)=2,925+351+27+1=3,304 ≥ 1,600*,
so a single restriction at *n*=27, *W*=24 certifies *k ≥ 1,622*.

| varying bits n | min weight W | masks | rank | bound |
|---|---:|---:|---:|---:|
| 13 | 8  | 2,380  | 1,600 | 1,606 (pr-44, reproduced) |
| 18 | 13 | 12,616 | 1,600 | 1,611 (PR #199, reproduced) |
| 26 | 23 | 2,952  | 1,600 | 1,621 (PR #257) |
| 27 | 24 | 3,304  | 1,600 | **1,622** |

Restriction (same family as the ladder): vary the lowest *n* bits of lane 0;
fix lane 1 to 2; set all other lanes to 0. Headline command
`python3 bound.py 27 24` prints `masks=3304 rank=1600 bound=1622`.
Truth table `tt-n27.bin` is 26,843,545,600 bytes (memmap). Rank was
recomputed from the saved 1,600 coefficient rows with high-bit, low-bit, and
reversed-row GF(2) elimination; all three return rank 1,600.

## Relation to Goal9 / Goal10

pr-19's Lean `Goal9_KeccakLower` already proves *k ≥ 1,601*. This note is a
computational strengthening of the same Cost Model A lower envelope, not a
Lean proof of `Goal10_KeccakUpper` (sub-38,400 upper bound), which remains open.

## Limitations

Computational research note, not a 6-checker Lean theorem. The certificate is
exact GF(2) linear algebra on one affine family; it does not rule out other
circuit models (arithmetic, multi-output AND gadgets, non-straight-line). Disk
and runtime grow as *O(2^n)*; the *n*=28 / *W*=25 rung (*M(28,25)=3,724*) is
left for later.

## Appendix A — `bound.py`

```python
"""Compact reproduction script for the Keccak-f[1600] AND-gate rank bound.
Transcribed from the appendix of PR #248 (keccak-1620-and-n25-w22.md),
which extends pr-44's degree/rank lemma.
Usage: python3 bound.py 26 23   (needs numpy)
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

## Appendix B — `rank_chunk.py`

```python
"""Compute ANF-coefficient rows for a range of Keccak outputs from an existing
truth table (tt-n26.bin). Chunked so each invocation stays short.
Usage: python3 rank_chunk.py <start> <end> [nbits] [min_w]
Writes rows-n26-<start>-<end>.txt (one hex integer per output).
"""
import itertools
import sys

import numpy as np

start, end = int(sys.argv[1]), int(sys.argv[2])
nbits = int(sys.argv[3]) if len(sys.argv) > 3 else 26
min_w = int(sys.argv[4]) if len(sys.argv) > 4 else 23
N = 1 << nbits

masks = []
for k in range(min_w, nbits + 1):
    for comb in itertools.combinations(range(nbits), k):
        m = 0
        for b in comb:
            m |= 1 << b
        masks.append(m)
masks = np.array(sorted(masks), dtype=np.int64)

tt = np.memmap(f"tt-n{nbits}.bin", dtype=np.uint8, mode="r", shape=(1600, N // 8))
out_path = f"rows-n{nbits}-{start}-{end}.txt"
with open(out_path, "w") as f:
    for o in range(start, end):
        a = np.unpackbits(tt[o], bitorder="little").astype(np.uint8)
        for i in range(nbits):
            s = 1 << i
            v = a.reshape(-1, 2 * s)
            v[:, s:] ^= v[:, :s]
        row = int.from_bytes(np.packbits(a[masks], bitorder="little").tobytes(), "little")
        f.write(f"{row:x}\n")
        if (o - start + 1) % 100 == 0:
            print(f"output {o} done", flush=True)
print(f"chunk {start}-{end}: wrote {end - start} rows to {out_path}")
```
