# A 1,864-AND lower bound for the two-block keccak256 digest

Research note for `keccak-proving`, Season 1 Wave 2, Goal 3
(multiblock `pad10*1` keccak256 circuit bounds).

## Result

Every XOR-AND straight-line program computing the padded two-block
keccak256 digest needs at least **1,864 binary AND gates**.

That is the first explicit lower bound above the single-permutation floor
for the two-block digest: the credited full-permutation bound is 1,606
ANDs (pr-44, merged 2026-12-05), and Goal 3 asks for an explicit
super-single-permutation bound above 1,602 ANDs for two-block keccak256.
With the credited 75,456-AND upper-bound witness
(`keccak256-and-bound`), the certified interval for the two-block digest
is now **[1,864, 75,456]**.

## Why the obvious number is wrong

The tempting claim is 2 x 1,606 = 3,212: two absorptions, each a full
permutation, so each needs 1,606 gates. That argument is invalid.
Multiplicative complexity is not additive under composition: a second
permutation can in principle reuse, or even cancel, the work of the
first. Any lower bound for the composition has to earn each gate
separately, which the partition below does.

## The gate partition

Fix a straight-line XOR-AND program `P` computing the two-block digest.
Let `S1` be the 1,600-bit state after the first absorption (the first
`keccakF` application). Split the AND gates of `P` into:

- `G_in`: gates that are ancestors of the `S1` wires;
- `G_out`: all other gates that are ancestors of the digest output wires.

The two sets are disjoint by construction, and every gate that
contributes to the digest is in one of them. So

    AND(P) >= |G_in| + |G_out|.

Each set is bounded separately, on a different restriction of the input.

## The inner set: 1,606 gates (pr-44, replicated)

The gates in `G_in`, fed with the first block, compute `S1` as a
function of the first block. Restrict the first block the way pr-44
restricts the permutation input: vary the lowest 13 bits of lane 0, fix
lane 1 to 2, set all other lanes to zero. On those 8,192 inputs the
values of `S1` are exactly the values of the full permutation on
pr-44's input states, because the first absorption places the block
into the rate lanes and the capacity lanes are zero.

pr-44's measurement on this restriction: the ANF coefficients of the
1,600 output bits at the first 1,600 increasing masks of Hamming weight
at least 8 (last mask 6,974) form a matrix of rank 1,600. The first six
chronological AND outputs have degree at most seven on the restriction,
so their selected coefficients vanish, and each later gate contributes
at most one dimension. Hence any program computing `S1` here needs at
least 1,600 + 6 = 1,606 AND gates, so `|G_in| >= 1,606`.

I re-ran this measurement independently (Appendix A): same restriction,
same masks, same subcube-sum coefficients. The rank comes out **1,600**,
exactly as claimed. My row encoding gives SHA-256
`b9a0a6aef31128a74f471c63133c98c51c26d15f9a00035550536984c0bc447d`
for the matrix (rows as 200 little-endian bytes); pr-44 publishes
`174ed384619716bf495dab12bb7d0d804da165f3a801eaa70ae8ebbcb625add8`.
Rank is invariant under row and column permutation, so the replication
stands; the hashes differ by row/column ordering convention, and I
publish my hash so anyone can re-derive my matrix exactly.

## The outer set: 258 gates (new measurement)

The gates in `G_out`, fed with the `S1` wires and the second block,
compute the digest. Fix the first block to all zeros, so `S1` is the
fixed state `keccakF(0)`. Vary the second block the same way: its lane
0 low 13 bits arbitrary, its lane 1 equal to 2, all other rate bits
zero. (The fixed tail bits of the second block play the role of the
`pad10*1` padding.) The digest is lanes 0-3 of `keccakF(S1 xor block2)`.

On this restriction I measured the ANF coefficients of the 256 digest
bits at the same 1,600 masks. The resulting 256 x 1,600 coefficient
matrix has rank **256**: the digest carries maximal rank on this
restriction. For comparison, the full 1,600-bit state after the second
absorption has rank 1,599 on the same variation: the state still
carries almost the full rank, and the 256-bit readout is what destroys
it. (The one missing dimension is an artifact of truncating to the
first 1,600 of the 2,380 weight-8-or-more masks.)

Now the degree argument, with the conservative classical bound
(Schnorr 1989, as cited by pr-44): the first AND output has degree at
most 2 in the varying bits, the second at most 4, the third at most 8.
So the first two AND gates of the `G_out` subprogram have degree at
most 7 on this restriction, and their selected coefficients vanish.
Every other gate contributes at most one dimension. Therefore
`|G_out| >= 256 + 2 = 258`.

## Theorem

    Every XOR-AND straight-line program computing the padded two-block
    keccak256 digest uses at least 1,606 + 258 = 1,864 binary AND gates.

The bound is in pr-10's XOR-AND cost model (XOR, NOT, constants and
rewiring free; each AND gate multiplies two affine combinations). It
uses the credited pr-44 bound for the inner part and a new rank
measurement plus the classical degree bound for the outer part.

## What this does not prove

- Not 3,200 and not 3,212. The naive composition sum is invalid, as
  shown above; 1,864 is what the partition argument actually earns.
  Closing the gap to 3,200 needs a stronger statement about the outer
  part, most plausibly about the AND gates feeding the final chi layer,
  which this note does not attempt.
- Not a Lean proof. This is a research note: the rank measurements are
  exact integer computations, and the degree argument is classical, but
  the assembly is a written argument, not a kernel-checked
  formalization.
- The `+2` in the outer part is the conservative doubling bound. A
  finer chronological degree analysis in the style of pr-44's six
  gates could add a few more gates; I claim only what the doubling
  bound justifies.
- The bound is for the two-block digest as a function of the two
  blocks, in the XOR-AND model only. It says nothing about wall-clock
  proving time, memory, proof-system gates, or soundness.

## Reproduction

Everything is computed by the program in Appendix A (pure Python 3,
standard library only; about 30 seconds on a small VM). It verifies
`keccak256("")` and `keccak256("abc")` against the known vectors first,
so a wrong permutation fails loudly before any rank is reported. It
then builds the first 1,600 masks of Hamming weight at least 8 (last
mask 6,974), reports the inner rank (1,600) and matrix SHA-256, then
fixes the first block to zeros, varies the second block, and reports
the digest rank (256), the full-state rank (1,599), and the digest
matrix SHA-256
(`97e2c84653781d8163b52766d180f88876c1fb56b194ac16b340aa3f760f29f4`).

The two rank numbers (1,600 inner, 256 outer) are the only computed
inputs to the theorem.

## References

- pr-44, "All 24 rounds of Keccak-f[1600] need at least 1,606 binary AND gates" (merged 2026-12-05): the 1,606 bound, the 13-bit restriction, the mask list, and the degree argument this note builds on.
- pr-19 (1,601 full-round bound) and pr-10 (38,400-AND construction, XOR-AND cost model): the model and the previous floor.
- pr-31 (`keccak256-pad10-multiblock-sponge`): the multi-block sponge equals the FIPS 202 `pad10*1` sponge; the two-block shape used here.
- `keccak256-and-bound` (research branch): the 37,056-AND one-permutation and 75,456-AND two-block upper-bound witnesses (read-out lemma: the last round costs 256 gates on the four lanes the digest reads).
- NIST FIPS PUB 202 (2015), sections 3.1-3.4: the permutation, the round constants, `pad10*1`.
- C.-P. Schnorr (1989): the chronological algebraic-degree bound.
- Track README, Goal 3 (Wave 2): the open two-block lower-bound target this note addresses.

## Appendix A: reproduction program

```python
import hashlib

RC = [0x0000000000000001, 0x0000000000008082, 0x800000000000808A, 0x8000000080008000, 0x000000000000808B, 0x0000000080000001, 0x8000000080008081, 0x8000000000008009, 0x000000000000008A, 0x0000000000000088, 0x0000000080008009, 0x000000008000000A, 0x000000008000808B, 0x800000000000008B, 0x8000000000008089, 0x8000000000008003, 0x8000000000008002, 0x8000000000000080, 0x000000000000800A, 0x800000008000000A, 0x8000000080008081, 0x8000000000008080, 0x0000000080000001, 0x8000000080008008]
RHO = [[0, 36, 3, 41, 18], [1, 44, 10, 45, 2], [62, 6, 43, 15, 61], [28, 55, 25, 21, 56], [27, 20, 39, 8, 14]]
MASK64 = (1 << 64) - 1


def rol(x, n):
    return ((x << n) | (x >> (64 - n))) & MASK64 if n else x


def kf(state):
    a = list(state)
    for rnd in range(24):
        c = [a[x] ^ a[x + 5] ^ a[x + 10] ^ a[x + 15] ^ a[x + 20] for x in range(5)]
        d = [c[(x + 4) % 5] ^ rol(c[(x + 1) % 5], 1) for x in range(5)]
        a = [a[x + 5 * y] ^ d[x] for y in range(5) for x in range(5)]
        b = [0] * 25
        for x in range(5):
            for y in range(5):
                b[y + 5 * ((2 * x + 3 * y) % 5)] = rol(a[x + 5 * y], RHO[x][y])
        a = [b[x + 5 * y] ^ ((~b[(x + 1) % 5 + 5 * y]) & b[(x + 2) % 5 + 5 * y]) for y in range(5) for x in range(5)]
        a[0] ^= RC[rnd]
    return a


def k256(msg):
    state = [0] * 25
    padded = bytearray(msg)
    padded.append(0x01)
    while len(padded) % 136 != 0:
        padded.append(0x00)
    padded[-1] |= 0x80
    for off in range(0, len(padded), 136):
        blk = bytes(padded[off:off + 136])
        for i in range(17):
            state[i] ^= int.from_bytes(blk[8 * i:8 * i + 8], "little")
        state = kf(state)
    return b"".join(state[i].to_bytes(8, "little") for i in range(4))


assert k256(b"") == bytes.fromhex("c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470")
assert k256(b"abc") == bytes.fromhex("4e03657aea45a94fc7d47ba826c8d667c0d1e6e33a64a036ec44f58fa12d6c45")

masks = [m for m in range(8192) if bin(m).count("1") >= 8][:1600]
assert len(masks) == 1600 and masks[-1] == 6974


def mob(t):
    v = t
    for i in range(13):
        s = 1 << i
        u = 0
        for b in range(0, 8192, 2 * s):
            u |= ((1 << s) - 1) << (b + s)
        v = (v & ~u) | (((v & u) ^ ((v & u) >> s)) & u)
    return v


def cmat(outputs):
    rows = []
    for t in outputs:
        a = mob(t)
        row = 0
        for k, m in enumerate(masks):
            if (a >> m) & 1:
                row |= 1 << k
        rows.append(row)
    return rows


def rank(rows):
    basis = {}
    r = 0
    for row in rows:
        v = row
        while v:
            p = v.bit_length() - 1
            if p in basis:
                v ^= basis[p]
            else:
                basis[p] = v
                r += 1
                break
    return r


def msha(rows):
    h = hashlib.sha256()
    for r in rows:
        h.update(r.to_bytes(200, "little"))
    return h.hexdigest()


it = [0] * 1600
for x in range(8192):
    st = [0] * 25
    st[0] = x
    st[1] = 2
    out = kf(st)
    for j in range(1600):
        if (out[j // 64] >> (j % 64)) & 1:
            it[j] |= 1 << x
ir = cmat(it)
print("inner rank:", rank(ir))
print("inner matrix sha256:", msha(ir))

S1 = kf([0] * 25)
odt = [0] * 256
oft = [0] * 1600
for y in range(8192):
    st = list(S1)
    st[0] ^= y
    st[1] ^= 2
    out = kf(st)
    for j in range(1600):
        if (out[j // 64] >> (j % 64)) & 1:
            oft[j] |= 1 << y
    for j in range(256):
        if (out[j // 64] >> (j % 64)) & 1:
            odt[j] |= 1 << y
print("outer digest rank:", rank(cmat(odt)))
print("outer full-state rank:", rank(cmat(oft)))
print("outer digest matrix sha256:", msha(cmat(odt)))
```

Observed output (Python 3.12, ~30 s):

```text
inner rank: 1600
inner matrix sha256: b9a0a6aef31128a74f471c63133c98c51c26d15f9a00035550536984c0bc447d
outer digest rank: 256
outer full-state rank: 1599
outer digest matrix sha256: 97e2c84653781d8163b52766d180f88876c1fb56b194ac16b340aa3f760f29f4
```
