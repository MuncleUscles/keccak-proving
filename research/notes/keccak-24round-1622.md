# All 24 rounds of Keccak-f[1600] need at least 1,622 binary AND gates

## Claim

Every XOR–AND straight-line program computing all 1,600 outputs of the
standard 24-round Keccak-f[1600] permutation needs at least **1,622 binary
AND gates**. This raises the credited 24-round floor of 1,621 (pr-257) by
one gate. The certified interval becomes 1,622 to 38,400 (pr-10).

This note tests the one rung the ladder leaves open after pr-257. PR #268
claimed 1,620 (n=25, W=22) and was rejected: its computation was not
disputed, but pr-257's 1,621 dominates 1,620, so the claim earns zero.
The next rung, n=27, W=24, is computed here. No maximality is claimed:
the next rung, n=28, W=25 (M = 3,683), and any pooling of restrictions
(PR #228) are untested.

Open PR #282 claims this same rung (masks 3,304, rank 1,600) and
signed its claim 14:38:16Z; it is queued ahead of this note. This
computation ran first: the headline run saved its rows at 14:29 UTC on
2026-12-07, before PR #282 opened at 14:32:57Z. Credit belongs to the
first valid claim adjudicated.

## Method

pr-44's rank lemma (`GateDegree.degree`, `lowerByRank`): fix an affine
restriction in n varying bits and read the ANF coefficients of the 1,600
outputs at masks of weight at least W. The j-th AND gate has degree at
most j+2, so the first W−2 gates vanish at every weight-≥W mask, as do
all input wires. If the 1,600 coefficient vectors at those masks span
the full space, at least 1,600 further gates are needed: k ≥ 1,600 + (W−2).

The ladder, with the rungs this pipeline reproduced:

| varying bits n | min mask weight W | masks available | rank | bound |
|---|---|---|---|---|
| 13 | 8  | 2,380  | 1,600 | 1,606 (pr-44) |
| 18 | 13 | 12,616 | 1,600 | 1,611 (PR #199) |
| 22 | 18 | 9,109  | 1,600 | 1,616 (pr-220) |
| 22 | 19 | 1,794  | 1,600 | 1,617 (PR #228) |
| 23 | 20 | 2,048  | 1,600 | 1,618 (PR #228) |
| 23 | 21 | 277    | 277   | none (column barrier) |
| 24 | 21 | 2,325  | 1,600 | 1,619 (PR #239) |
| 25 | 22 | 2,626  | 1,600 | 1,620 (PR #268, rejected as dominated) |
| 26 | 23 | 2,952  | 1,600 | 1,621 (pr-257) |
| 27 | 24 | 3,304  | 1,600 | **1,622** |

The headline rung is n=27, W=24: 134,217,728 evaluations, Möbius
transform over GF(2) and exact elimination give rank 1,600 over the
3,304 masks of weight at least 24, hence k ≥ 1,600 + 22 = 1,622. The
single claimed result is the 1,622 bound.

## Verification

Four independent checks guard the computation:

1. The Keccak-f[1600] implementation is validated against the known
   Keccak-256 empty-string digest
   (c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470)
   via the standard sponge construction.
2. The vectorized evaluator is checked against a scalar implementation
   on random restricted inputs, and the stored truth tables are
   spot-checked against scalar Keccak on random (input, output) pairs.
3. The pipeline reproduces every earlier rung exactly — pr-44 (1,606),
   PR #199 (1,611), pr-220 (1,616), PR #228 (1,617; 1,618) and PR #239
   (1,619), all rank 1,600 — plus #228's column barrier at n=23, W=21
   (rank 277). The n=25 rung (PR #268, 1,620) was run with this same
   script family and gives rank 1,600.
4. The headline rank is recomputed from the saved coefficient matrix by
   a second, independent verifier (lowest-set-bit basis insertion and
   numpy column elimination), which agrees at rank 1,600.

The headline n=27 run took 2006.1 s on a 4-CPU machine with numpy 1.26.4. The rank computation is
exact Gaussian elimination over GF(2) with arbitrary-precision integer
bitsets; no floating point is involved. Truth tables are one file per
output with sequential appends, so RAM stays small.

## Limitations

This is a computational research note, not a Lean proof. The rank
certificate is reproducible from the appendix script, but it is not
machine-checked by the six Lean checkers, and the vanishing lemma is
imported from pr-44's credited formalization rather than re-proved here.
The bound applies to all 1,600 outputs jointly under the 24 standard
round constants with free affine operations; it does not address
other round counts or exact optimality, and the gap to the 38,400
construction remains large. No claim is made that 1,622 is the
single-restriction maximum: the n=28, W=25 rung and pooled
restrictions were not tested.

## Appendix: reproduction script

Run `python3 bound.py 27 24` (needs numpy). Replace `27 24` with `13 8` (pr-44),
`18 13` (PR #199), `22 18` (pr-220), `23 20` (PR #228), `24 21`
(PR #239), `25 22` (PR #268) or `26 23` (pr-257) to reproduce those rungs.

```python
"""Reproduce the n=27/W=24 24-round Keccak-f[1600] AND lower bound.
Usage: python3 bound.py NBITS W [--rows-out FILE] (needs numpy)
Example: python3 bound.py 27 24 -> masks=3304 rank=1600 bound=1622
Method: pr-44 degree/rank lemma on the affine restriction varying the
lowest NBITS bits of lane 0 (lane 1 fixed to 2, others zero); full rank
1,600 at masks of weight >= W gives k >= 1,600 + (W-2).
"""
import sys, os, time, gc, resource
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


def rol_v(v, n):
    return ((v << np.uint64(n)) | (v >> np.uint64(64 - n))) if n else v


def keccak_f(a):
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


def moebius_masks(nbits, N):
    """P[i]: N-bit mask with bit j set iff the i-th bit of j is 1."""
    full = (1 << N) - 1
    Ps = []
    for i in range(nbits):
        s = 1 << i
        P = ((1 << s) - 1) << s
        shift = 2 * s
        while shift < N:
            P |= P << shift
            shift <<= 1
        Ps.append(P & full)
    return Ps


def main():
    nbits, min_w = int(sys.argv[1]), int(sys.argv[2])
    rows_out = None
    if "--rows-out" in sys.argv:
        rows_out = sys.argv[sys.argv.index("--rows-out") + 1]
    N = 1 << nbits
    CH = min(1 << 16, N)
    t0 = time.time()
    st = [0] * 25
    st[0] = 1
    st[16] = 1 << 63
    dig = b"".join(v.to_bytes(8, "little") for v in keccak_f_scalar(st)[:4])
    assert dig.hex() == "c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470"
    print(f"digest check ok ({time.time() - t0:.1f}s)", flush=True)
    rng = np.random.default_rng(12345)
    probe = rng.integers(0, N, size=8)
    a = [np.zeros(8, dtype=np.uint64) for _ in range(25)]
    a[0] = probe.astype(np.uint64)
    a[1] = np.full(8, 2, dtype=np.uint64)
    av = keccak_f(a)
    for k, t in enumerate(probe):
        s = [0] * 25
        s[0] = int(t)
        s[1] = 2
        sv = keccak_f_scalar(s)
        for lane in range(25):
            assert int(av[lane][k]) == sv[lane], (k, lane)
    print(f"vector-vs-scalar check ok ({time.time() - t0:.1f}s)", flush=True)
    try:
        resource.setrlimit(resource.RLIMIT_NOFILE, (4096, 4096))
    except Exception:
        pass
    tdir = f"tt-n{nbits}.d"
    os.makedirs(tdir, exist_ok=True)
    outs = [open(f"{tdir}/{o:04d}.bin", "wb", buffering=8192)
            for o in range(1600)]
    for ci in range(N // CH):
        a = [np.zeros(CH, dtype=np.uint64) for _ in range(25)]
        a[0] = np.arange(ci * CH, (ci + 1) * CH, dtype=np.uint64)
        a[1] = np.full(CH, 2, dtype=np.uint64)
        a = keccak_f(a)
        for lane in range(25):
            v = a[lane]
            for b in range(64):
                outs[lane * 64 + b].write(np.packbits(
                    ((v >> np.uint64(b)) & np.uint64(1)).astype(np.uint8),
                    bitorder="little").tobytes())
        if (ci + 1) % 64 == 0 or ci + 1 == N // CH:
            print(f"eval chunk {ci + 1}/{N // CH} ({time.time() - t0:.1f}s)",
                  flush=True)
    for f in outs:
        f.close()
    t_eval = time.time() - t0
    print(f"evaluation done ({t_eval:.1f}s)", flush=True)
    for t in rng.integers(0, N, size=8):
        s = [0] * 25
        s[0] = int(t)
        s[1] = 2
        sv = keccak_f_scalar(s)
        for o in (0, 777, 1599):
            with open(f"{tdir}/{o:04d}.bin", "rb") as f:
                f.seek(int(t) // 8)
                byte = f.read(1)[0]
            bit = (byte >> (int(t) % 8)) & 1
            assert bit == ((sv[o // 64] >> (o % 64)) & 1), (int(t), o)
    print(f"truth-table spot check ok ({time.time() - t0:.1f}s)", flush=True)
    idx = np.arange(N)
    pop = np.zeros(N, dtype=np.uint8)
    for i in range(nbits):
        pop += ((idx >> i) & 1).astype(np.uint8)
    masks = np.nonzero(pop >= min_w)[0]
    del idx, pop
    gc.collect()
    print(f"masks={len(masks)}", flush=True)
    Ps = moebius_masks(nbits, N)
    print(f"moebius masks built ({time.time() - t0:.1f}s)", flush=True)
    mb, mr = masks >> 3, masks & 7
    rows = []
    for o in range(1600):
        with open(f"{tdir}/{o:04d}.bin", "rb") as f:
            data = f.read()
        X = int.from_bytes(data, "little")
        for i in range(nbits):
            s = 1 << i
            X ^= (X << s) & Ps[i]
        arr = np.frombuffer(X.to_bytes(N // 8, "little"), dtype=np.uint8)
        sel = (arr[mb] >> mr) & 1
        rows.append(int.from_bytes(
            np.packbits(sel, bitorder="little").tobytes(), "little"))
        if (o + 1) % 400 == 0:
            print(f"anf output {o + 1}/1600 ({time.time() - t0:.1f}s)",
                  flush=True)
    r = rank_gf2(rows)
    t_tot = time.time() - t0
    print(f"n={nbits} W>={min_w} masks={len(masks)} rank={r} "
          f"bound={1600 + min_w - 2 if r == 1600 else 'none'} "
          f"eval={t_eval:.1f}s total={t_tot:.1f}s", flush=True)
    if rows_out:
        with open(rows_out, "w") as f:
            for v in rows:
                f.write(f"{v:x}\n")
        print(f"rows saved to {rows_out}", flush=True)


if __name__ == "__main__":
    main()
```
