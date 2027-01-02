# The full-state two-block Keccak sponge needs at least 1,621 AND gates, and the three-block sponge at least 1,620

## Claim

Every XOR–AND straight-line program computing all 1,600 outputs of the
**full-state two-block Keccak sponge** — 48 rounds of Keccak-f[1600],
block 1 fixed to 136 zero bytes, block 2 varying over a 26-bit
pad10*1-valid restriction — needs at least **1,621 binary AND gates**.
Every such program computing all 1,600 outputs of the **full-state
three-block sponge** — 72 rounds, blocks 1 and 2 fixed to zero, block 3
varying over a 25-bit pad10*1-valid restriction — needs at least
**1,620 binary AND gates**. The two-block figure raises the merged
1,620 bound of PR #270 by one gate; the three-block figure is the first
bound for any sponge deeper than two blocks. Computation run 7 Dec 2026.

## Why this is new — and not #270, #257, #248, or #117

- **PR #270** (merged) transferred the n=25, W=22 rung to the two-block
  sponge for 1,620 and explicitly recorded "nothing is claimed about the
  n=26, W=23 rung (1,621): not attempted." This note performs that
  n=26 transfer (masks 2,952, rank 1,600) and adds the three-block
  object, whose slice is a *different* affine translate (S2 = keccakF(S1)
  rather than S1) with its own recomputed rank.
- **PR #257** (merged) proves 1,621 for the single 24-round
  *permutation*. This note claims no new permutation bound: it
  reproduces #257's rung (and #248's and #270's) only as pipeline
  validation. The sponge bounds do not follow from the permutation
  bounds: the second/third permutation input is an affine translate of
  the plain input, and the ANF rank must be recomputed on that slice.
- **PR #117** (rejected) asserted a sponge transfer with no
  reproducible computation and a padding-domain mismatch. This note
  fixes both: a pad10*1-valid restriction on every sampled input,
  published scripts, validation checks, and row hashes.
- This is not a bare parameter increment: two new objects (a stronger
  two-block restriction and the first three-block restriction), three
  credited rungs reproduced exactly, and an independent keccak256
  cross-check of the message construction.

## Method (pr-44 rank/degree lemma, imported from credited pr-44)

Fix an affine restriction of the input parametrized by n varying bits
and read the ANF coefficients of the 1,600 outputs at masks of Hamming
weight ≥ W. The j-th chronological AND gate has ANF degree at most j+2
on any affine restriction, so the first W−2 gates (and all input wires)
vanish at every weight-≥W mask. If the 1,600 output rows at those masks
span GF(2)^1600, the program needs ≥ 1,600 + (W−2) AND gates.

Translation by a constant (XOR of a fixed slice into the permutation
input) changes only the constant term of each affine form; the degree
filtration is unaffected, but the coefficients at weight-≥W masks
change, so the rank is recomputed for each slice.

| object | n | W | masks M(n,W) | rank | bound | status |
|---|---|---|---|---|---|---|
| permutation (repro of #248) | 25 | 22 | 2,626 | 1,600 | 1,620 | reproduced |
| permutation (repro of #257) | 26 | 23 | 2,952 | 1,600 | 1,621 | reproduced |
| two-block sponge (repro of #270) | 25 | 22 | 2,626 | 1,600 | 1,620 | reproduced |
| **two-block sponge (this note)** | **26** | **23** | **2,952** | **1,600** | **1,621** | **new** |
| **three-block sponge (this note)** | **25** | **22** | **2,626** | **1,600** | **1,620** | **new** |

## The slices

**Two-block.** Block 1 is 136 zero bytes, so S1 = keccakF(0); the note
verifies S1 against PR #270's published 25-lane table. The varying
block 2 sets lane 0's low 26 bits to t ∈ [0, 2^26), lane 1 to 2, all
other message bits zero, with real pad10*1 (byte 16 = 0x01, bytes
17..134 zero, byte 135 top bit set). Per lane: input = S1 ⊕
emb(block2(t)) (XOR, never assignment).

**Three-block.** Blocks 1 and 2 are 136 zero bytes each, so the second
permutation input is S1 and S2 = keccakF(S1); block 3 carries the same
message/pad shape as above, and the final permutation input is S2 ⊕
emb(block3(t)). The S2 slice is distinct from #270's S1 slice; its
rank is computed independently.

## Computation

Runs on a 2-core shared VM, Python 3.13 / numpy 2.3.5. Truth tables are
disk-backed (peak 13.4 GB); RAM stayed under 2 GB.

- **A.** `python3 bound.py 25 22` → `n=25 W>=22 masks=2626 rank=1600
  bound=1620` (#248's script, verbatim).
- **B.** `python3 bound.py 26 23` → `n=26 W>=23 masks=2952 rank=1600
  bound=1621` (#257's rung).
- **C.** `python3 bound_sponge.py 2 25 22` → `blocks=2 n=25 W>=22
  masks=2626 rank=1600 bound=1620` (#270's rung; checks 4–5 OK; rows
  sha256(hexlines)=`a203995d4be238a1475077ee5199f68a660c43bfc088343346498ed4ec18a904`).
- **D.** `python3 bound_sponge.py 2 26 23` → `blocks=2 n=26 W>=23
  masks=2952 rank=1600 bound=1621` (**new**; checks 4–5 OK; rows
  sha256(hexlines)=`907c4469cfe211a88a1ff972b711dc8a869a40fe921c702f745cf712afe387b8`).
- **E.** `python3 bound_sponge.py 3 25 22` → `blocks=3 n=25 W>=22
  masks=2626 rank=1600 bound=1620` (**new**; checks 4–5 OK; rows
  sha256(hexlines)=`e93885180b09c492b4242d07bf3a8d16506581a024858f9e03808e0111514c59`).

Validation checks (all passed before the headline runs):

1. Keccak-256 empty-string digest matches
   `c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470`.
2. S1 = keccakF(0) equals PR #270's published lane table, word for word.
3. Vectorized keccakF equals the scalar reference on t ∈ {0, 1, 12345, 2^n−1}.
4. Independent pycryptodome keccak256 of each constructed padded
   message equals the pipeline's first four lanes, for the same sample
   points (both sponge depths).
5. Möbius coefficients spot-checked against the direct subset-XOR
   definition on 8 random (output, mask) pairs per run.

Row hashes (SHA-256 over the 1,600 coefficient rows, one hex integer
per output, newline-terminated): two-block n=26
`907c4469cfe211a88a1ff972b711dc8a869a40fe921c702f745cf712afe387b8`;
three-block n=25
`e93885180b09c492b4242d07bf3a8d16506581a024858f9e03808e0111514c59`;
reproduction rows for runs A–C are in the PR discussion.

## What is NOT claimed

- Nothing about the 256-bit digest: the digest submatrix was not
  measured; a digest-only circuit need not compute the full state.
- No new permutation bound: runs A and B are reproductions of merged
  results, offered as validation only.
- No Lean formalization: computational note; the vanishing lemma is
  imported from credited pr-44 rather than re-proved.
- The gate model is fan-in-2 AND with free XOR/NOT/constants, as in
  pr-44. The gap to the 38,400 construction (pr-10) remains large.

## Reproduction

```sh
python3 bound.py 25 22        # expect: n=25 W>=22 masks=2626 rank=1600 bound=1620
python3 bound.py 26 23        # expect: n=26 W>=23 masks=2952 rank=1600 bound=1621
python3 bound_sponge.py 2 25 22   # expect: masks=2626 rank=1600 bound=1620
python3 bound_sponge.py 2 26 23   # expect: masks=2952 rank=1600 bound=1621
python3 bound_sponge.py 3 25 22   # expect: masks=2626 rank=1600 bound=1620
```

`bound.py` is PR #248's appendix script, run verbatim (runs A and B).
`bound_sponge.py` is the same pipeline with the slice block below (plus
the S1 lane-table check, checks 1–5, and row-hash printing); everything
else — `kf_scalar`, `kf_vec`, `rank_gf2`, mask generation, Möbius,
GF(2) rank — is #248's code unchanged:

```python
blocks, nbits, min_w = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3])
N, CH = 1 << nbits, min(1 << 15, 1 << nbits)
S1 = kf_scalar([0] * 25)                    # equals PR #270's lane table
assert S1 == S1_TABLE
S = kf_scalar(S1) if blocks == 3 else S1    # S2 for the three-block slice
tt = np.memmap(f"tt-sp{blocks}-n{nbits}.bin", dtype=np.uint8, mode="w+",
               shape=(1600, N // 8))
cS = [np.uint64(x) for x in S]
for ci in range(N // CH):
    a = [np.zeros(CH, dtype=np.uint64) for _ in range(25)]
    a[0] = cS[0] ^ np.arange(ci * CH, (ci + 1) * CH, dtype=np.uint64)
    a[1] = np.full(CH, cS[1] ^ np.uint64(2), dtype=np.uint64)
    a[2] = np.full(CH, cS[2] ^ np.uint64(1), dtype=np.uint64)       # byte 16
    a[16] = np.full(CH, cS[16] ^ np.uint64(1 << 63), dtype=np.uint64)  # byte 135
    for lane in (*range(3, 16), *range(17, 25)):
        a[lane] = np.full(CH, cS[lane], dtype=np.uint64)
    a = kf_vec(a)
    cs = slice(ci * (CH // 8), (ci + 1) * (CH // 8))
    for lane in range(25):
        for b in range(64):
            tt[lane * 64 + b, cs] = np.packbits(
                ((a[lane] >> np.uint64(b)) & np.uint64(1)).astype(np.uint8),
                bitorder="little")
tt.flush()
# then #248's mask generation, per-output Möbius, rank_gf2, unchanged;
# row hash = sha256("\n".join(f"{row:0{2*len(masks)//8}x}" for row in rows) + "\n")
```

Needs numpy and pycryptodome; about 15 min for n=25 and 30 min for
n=26 per run on 2 shared cores. Delete the `tt-*.bin` truth tables
between runs (13.4 GB peak for n=26).
