# A 258-AND lower bound for the two-block keccak256 digest

Research note for `keccak-proving`, Season 1 Wave 2, Goal 3
(multiblock `pad10*1` keccak256 circuit bounds). This note corrects
and replaces the withdrawn 1,864-AND claim of PR #77.

## Result

Every XOR-AND straight-line program computing the padded two-block
keccak256 digest needs at least **258 binary AND gates**.

This is the first explicit lower bound for the two-block digest: no
lower bound for it exists in the ledger (pr-31 proves sponge
equivalence with no counts; `keccak256-and-bound` gives only upper
bounds). With the credited 75,456-AND upper-bound witness, the
certified interval for the two-block digest is now **[258, 75,456]**.

## Method: a direct rank argument, no partition

Fix the first block to all zeros, so the state after the first
absorption is the fixed `S1 = keccakF(0)`. The message is 152 bytes:
block 1 is 136 zero bytes, block 2 holds 16 message bytes followed by
real `pad10*1` padding (byte 16 is `0x01`, bytes 17..134 are zero,
byte 135 has its top bit set). Vary the second block the way pr-44
varies the permutation input: its lane 0 low 13 bits arbitrary, its
lane 1 equal to 2, all other message bits zero. The digest is lanes
0-3 of `keccakF(S1 xor block2)`.

On this restriction I measured the ANF coefficients of the 256 digest
bits at the first 1,600 increasing masks of Hamming weight at least 8
(last mask 6,974, the pr-44 mask list). The resulting 256 x 1,600
coefficient matrix has rank **256**: the digest carries maximal rank.
For comparison, the full 1,600-bit state after the second absorption
has rank 1,598 on the same variation: the state still carries almost
the full rank, and the 256-bit readout is what destroys it. The
readout wall is the whole story of this note.

Degree argument (Schnorr 1989, as cited by pr-44): the first AND
output has degree at most 2 in the varying bits, the second at most 4,
the third at most 8. So the first two AND gates have degree at most 7
on this restriction and their selected coefficients vanish; every
other gate contributes at most one dimension. Therefore any program
computing the digest here needs at least 256 + 2 = **258** AND gates.

## The ceiling: the rank method cannot beat 258 for the digest

The ANF-coefficient matrix of the digest has only 256 rows, so its
rank is at most 256, and the degree bonus adds at most a few gates
(2 by the doubling bound). No rank argument on the 256-bit digest can
exceed about 258. Any bound above 1,602 for the two-block digest
needs a fundamentally different idea, not a finer rank measurement.

## Why the 1,864 claim of PR #77 is withdrawn

PR #77 claimed 1,606 + 258 = 1,864 by splitting a program's gates
into ancestors of the `S1` wires and all other gates feeding the
digest. That split is invalid: a circuit computing only the digest
need not compute, or expose, the intermediate state `S1` at all, so
"ancestors of the `S1` wires" is undefined for general circuits and
the credited 1,606 bound cannot be charged to an obligatory inner
subprogram. Multiplicative complexity is not additive under
composition, and this note does not claim otherwise.

The reproduction program in PR #77 also had a real bug: its `mob`
(Mobius) transform was the identity function, so its reported ranks
were ranks of truth-table matrices, not ANF-coefficient matrices.
The corrected transform is in Appendix A, with a self-test the old
code fails: `mob` of the truth table of `f = x0` must be `2`
(coefficient only at mask 1), and the transform is an involution.
With the corrected transform, the pr-44 replication below matches
pr-44's published matrix hash exactly.

## The pr-44 replication (validation)

I re-ran pr-44's measurement independently (Appendix A): same
restriction, same masks, same ANF coefficients. The rank comes out
**1,600**, exactly as claimed, and my matrix SHA-256 is now
`174ed384619716bf495dab12bb7d0d804da165f3a801eaa70ae8ebbcb625add8`,
identical to pr-44's published hash. The corrected Mobius is
confirmed by this exact match and by the self-test in Appendix A.

## What this does not prove

- Not above 1,602, and not a Goal 3 rung. This note gives the first
  explicit lower bound for the two-block digest (258) and proves the
  rank method cannot beat about 258 for it. Closing Goal 3 needs a
  new idea, not a finer rank measurement.
- Not 3,200 and not 3,212. The naive composition sum is invalid, as
  shown above.
- Not a Lean proof. This is a research note: the rank measurements
  are exact integer computations, and the degree argument is
  classical, but the assembly is a written argument, not a
  kernel-checked formalization.
- The bound is for the two-block digest as a function of the two
  blocks, in the XOR-AND model only. It says nothing about wall-clock
  proving time, memory, proof-system gates, or soundness.

## Reproduction

Everything is computed by the program in Appendix A (pure Python 3,
standard library only; one to two minutes on a small VM). It verifies
`keccak256("")` and `keccak256("abc")` against the known vectors
first, checks the corrected Mobius by self-test, verifies the padded
block construction against `keccak256` of the 152-byte message, then
reports the inner rank (1,600) and matrix SHA-256, then the digest
rank (256), the full-state rank (1,598), and the digest matrix
SHA-256 (`0321f0d4eb41b5ee5009d97d6f6b70094b16e13c6af4fdbd2da455ef90e0f724`).

## References

- pr-44, "All 24 rounds of Keccak-f[1600] need at least 1,606 binary AND gates" (merged 2026-12-05): the 1,606 bound, the 13-bit restriction, the mask list, and the degree argument.
- pr-19 (1,601 full-round bound) and pr-10 (38,400-AND construction, XOR-AND cost model): the model and the previous floor.
- pr-31 (`keccak256-pad10-multiblock-sponge`): the multi-block sponge equals the FIPS 202 `pad10*1` sponge; the two-block shape used here.
- `keccak256-and-bound` (research branch): the 37,056-AND one-permutation and 75,456-AND two-block upper-bound witnesses.
- PR #77 (rejected 2026-12-05): the withdrawn 1,864-AND claim; its partition argument and its `mob` bug are corrected here.
- NIST FIPS PUB 202 (2015), sections 3.1-3.4: the permutation, the round constants, `pad10*1`.
- C.-P. Schnorr (1989): the chronological algebraic-degree bound.
- Track README, Goal 3 (Wave 2): the open two-block lower-bound target; this note gives its first explicit lower bound and its rank-method ceiling.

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
        v = (v & ~u) | ((v & u) ^ (((v & ~u) << s) & u))
    return v


# self-test the Mobius transform: f = x0 has ANF coefficient only at mask 1.
# The old (identity) mob fails this: it returns the truth table itself.
assert mob(sum(1 << x for x in range(8192) if x & 1)) == 2
assert mob(mob(sum(1 << x for x in range(8192) if x & 1))) == sum(1 << x for x in range(8192) if x & 1)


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

# Padded two-block digest: 152-byte message, block1 = 136 zero bytes,
# block2 = 16 message bytes (lane0 = y, lane1 = 2) + 0x01 at byte 16,
# zeros, top bit set in byte 135. Lanes: lane2 = 0x01, lane16 = 2^63.
S1 = kf([0] * 25)
PAD = [0] * 25
PAD[2] = 0x01
PAD[16] = 0x8000000000000000
msg0 = bytes(136) + (0).to_bytes(8, "little") + (2).to_bytes(8, "little")
st0 = list(S1)
for i in range(25):
    st0[i] ^= PAD[i]
st0[1] ^= 2
assert b"".join(kf(st0)[i].to_bytes(8, "little") for i in range(4)) == k256(msg0)
odt = [0] * 256
oft = [0] * 1600
for y in range(8192):
    st = list(S1)
    st[0] ^= y
    st[1] ^= 2
    for i in range(25):
        st[i] ^= PAD[i]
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

Observed output (Python 3.12):

```text
inner rank: 1600
inner matrix sha256: 174ed384619716bf495dab12bb7d0d804da165f3a801eaa70ae8ebbcb625add8
outer digest rank: 256
outer full-state rank: 1598
outer digest matrix sha256: 0321f0d4eb41b5ee5009d97d6f6b70094b16e13c6af4fdbd2da455ef90e0f724
```
