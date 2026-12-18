# 1,620-AND lower bound for the full-state two-block Keccak sponge (n=25, W=22)

**Claim.** Every XOR-AND program computing all 1,600 outputs of the
full-state two-block sponge — 48 rounds of Keccak-f[1600], block 1 fixed
to 136 zero bytes, block 2 varying over the 25-bit padded restriction
below — needs at least **1,620 binary AND gates** (fan-in-2 AND, XOR
free, as in pr-44). This answers the track's explicit Goal 3 (>1,602
ANDs for the two-block sponge). Computation run 7 Dec 2026.

## Why this is new — and not #248 or #117

- **PR #248** bounds the *single* 24-round permutation at 1,620
  (n=25, W=22). This note bounds a different object: the two-block
  sponge (48 rounds). The sponge bound does not follow from #248's: the
  second permutation's input is `S1 XOR emb(block2)`, an affine
  translate of the plain input, and the rank had to be recomputed on
  that translated slice. It was recomputed (Step B below), and it is
  1,600.
- **PR #117** attempted this same transfer but supplied no reproducible
  computation and no padding-valid restriction, and its ceiling was
  1,601 via pr-19's certificate. This note supplies the reproduced
  computation on a padding-valid restriction and reaches 1,620 via the
  #248 rung.
- **PR #239** (1,619, single permutation) was rejected with novelty 1 /
  significance 0 as a bare parameter increment. This is not a bare
  increment: new object (sponge, not permutation), an explicit open
  goal answered, and an independently reproduced computation.

## The method (pr-44 rank/degree lemma)

Fix an affine restriction with `n` varying bits; read the ANF
coefficients of the 1,600 outputs at masks of weight >= `W`. The j-th
AND gate has degree at most `j+2`, so the first `W-2` gates contribute
nothing at weight->=W masks. If the coefficient matrix has rank 1,600,
any XOR-AND program computing those outputs needs >= `1,600 + (W-2)`
gates.

Ladder (reproduced from #248's note; Step A below re-runs the headline
rung):

| n | W | masks M(n,W) | rank | bound | status |
|---|---|---|---|---|---|
| 13 | 8 | 2,380 | 1,600 | 1,606 | pr-44, CREDITED |
| 18 | 13 | 12,616 | 1,600 | 1,611 | PR #199 |
| 22 | 18 | 9,109 | 1,600 | 1,616 | pr-220, credited floor |
| 22 | 19 | 1,794 | 1,600 | 1,617 | PR #228 |
| 23 | 20 | 2,048 | 1,600 | 1,618 | PR #228 |
| 23 | 21 | 277 | 277 | none (column barrier) | PR #228 |
| 24 | 21 | 2,325 | 1,600 | 1,619 | PR #239, REJECTED |
| 25 | 22 | 2,626 | 1,600 | 1,620 | PR #248, registration-pending |

## The transfer (the new part)

The full-state sponge output after two blocks is exactly the second
permutation's output: `keccakF(S1 XOR emb(block2))`, all 1,600 bits,
where `S1 = keccakF(0)` (block 1 is 136 zero bytes, a constant any
circuit may hardcode).

Restriction: vary **25 MESSAGE bits of block 2 only** — the low 25 bits
of message lane 0 (`t` in `[0, 2^25)`); message lane 1 fixed to 2; all
other message bits zero; real pad10*1 padding (byte 16 = `0x01`, bytes
17..134 zero, byte 135 top bit set). Every sampled input is a valid
padded two-block message. The 25 varying bits (lane-0 bits 0..24,
message bytes 0..3) are disjoint from both pad bits; lane 1 = 2 is
message byte 8, also disjoint.

Translated permutation input `X(t) = S1 XOR emb(block2(t))`, per lane
(XOR, never assignment — overwriting S1 would silently define a
different restriction):

| lane | X(t) |
|---|---|
| 0 | S1[0] ^ t (t = low 25 bits) |
| 1 | S1[1] ^ 0x2 |
| 2 | S1[2] ^ 0x1 (pad start) |
| 3..15 | S1[l] |
| 16 | S1[16] ^ 0x8000000000000000 (pad end) |
| 17..24 | S1[l] |

`S1 = keccakF(0)`:

| lane | value |
|---|---|
| 0 | 0xf1258f7940e1dde7 |
| 1 | 0x84d5ccf933c0478a |
| 2 | 0xd598261ea65aa9ee |
| 3 | 0xbd1547306f80494d |
| 4 | 0x8b284e056253d057 |
| 5 | 0xff97a42d7f8e6fd4 |
| 6 | 0x90fee5a0a44647c4 |
| 7 | 0x8c5bda0cd6192e76 |
| 8 | 0xad30a6f71b19059c |
| 9 | 0x30935ab7d08ffc64 |
| 10 | 0xeb5aa93f2317d635 |
| 11 | 0xa9a6e6260d712103 |
| 12 | 0x81a57c16dbcf555f |
| 13 | 0x43b831cd0347c826 |
| 14 | 0x01f22f1a11a5569f |
| 15 | 0x05e5635a21d9ae61 |
| 16 | 0x64befef28cc970f2 |
| 17 | 0x613670957bc46611 |
| 18 | 0xb87c5a554fd00ecb |
| 19 | 0x8c3ee88a1ccf32c8 |
| 20 | 0x940c7922ae3a2614 |
| 21 | 0x1841f924a2c509e4 |
| 22 | 0x16f53526e70465c2 |
| 23 | 0x75f644e97f30a13b |
| 24 | 0xeaf1ff7b5ceca249 |

The lemma applies unchanged: translation changes only the constant
term of the affine forms; the degree filtration (j-th gate degree at
most `j+2`) is unaffected.

## Computation

**Step A — reproduce #248's headline rung.** Ran #248's appendix
script verbatim (`python3 bound.py 25 22`):

```
n=25 W>=22 masks=2626 rank=1600 bound=1620
```

About 20 minutes wall. Pipeline validated; reproduces #248 exactly
(its note: 924.7 s, rank 1,600).

**Step B — translated restriction.** Same computation with inputs
translated by `S1 XOR` pad constants (`python3 bound_translated.py
25 22`, numpy): 2^25 = 33,554,432 permutation evaluations (242.5 s)
plus Mobius ANF transform and GF(2) rank over the 2,626 weight->=22
masks (731.3 s); total 973.7 s. Result:

```
n=25 W>=22 masks=2626 rank=1600 bound=1620
rows SHA-256: 4a764128d0150fbfe3bbf9aa671a9da23fc9048789066de177ca33da4d72f650
```

The 1,600 coefficient rows (one 657-hex-digit integer per output) hash
to the value above.

**Validation checks** (all passed, before the main run):

- check1: `keccak256('')` ==
  `c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470` — OK.
- check2: vectorized `keccakF` == scalar `keccakF` on `X(t)` for
  `t` in `{0, 1, 12345, 2^25-1}` — OK.
- check3: SHA3 companion (pad byte `0x06`) ==
  `hashlib.sha3_256(msg152)` — OK, where `msg152` is 136 zero bytes +
  16 message bytes (lane 0 = 0, lane 1 = 2). This validates the whole
  two-block translated construction end to end against the stdlib.
  (pycryptodome was not installed on this VM, so no independent
  keccak256-of-msg152 check was possible.)
- check4: Mobius involution (5 random trials, n=10) + known ANF
  (AND `[0,0,0,1]`, XOR `[0,1,1,0]`) — OK.

## What is NOT claimed

- Nothing about the **256-bit digest**: the digest submatrix was not
  measured. A digest-only circuit need not compute the full state, so
  the 1,620 full-state bound does not transfer to the digest (see the
  PR #77 verdict, and the corrected 258-AND digest note now on the
  research branch).
- Nothing about the **n=26, W=23 rung** (1,621): not attempted.
- No **Lean formalization**: computational note only; the vanishing
  lemma is imported from credited pr-44.

## Reproduction

Take #248's appendix script (public in PR #248's note) and run
`python3 bound.py 25 22` for Step A. For Step B, evaluate the second
permutation on `X(t)` as specified in the per-lane table for all `t`
in `[0, 2^25)`, apply the Mobius transform to obtain ANF
coefficients, and compute the GF(2) rank of the 1,600 x 2,626
coefficient matrix at masks of weight >= 22. Expected output:
`n=25 W>=22 masks=2626 rank=1600 bound=1620`, with coefficient-rows
SHA-256 `4a764128d0150fbfe3bbf9aa671a9da23fc9048789066de177ca33da4d72f650`.
Needs numpy; about 16 minutes on a 1.5-shared-CPU VM.
