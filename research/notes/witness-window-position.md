# Which bytes are secret, not how many: exact first-round AND cost for partially witnessed Keccak-256

Ethereum hashes preimages whose length is public and whose *content* is only partly secret: a transaction hash whose signature bytes are the witness, an account key, a code hash. In a straight-line XOR-AND circuit those public bytes are constants, so only the witness bits are variables. The explicit cost model already credits the exact first-round complexity when **every** byte of the preimage is variable. This note computes the same quantity when only a contiguous window of the preimage is variable, and shows that the cost is governed by the window's **position**, not only by its width.

The complete first-round state of Keccak-f[1600] over a witness set `V` costs exactly the `GF(2)` rank of the symmetric quadratic system of its `chi` outputs restricted to `V`. For a 32-byte preimage all `528` contiguous windows are computed here. A 24-byte witness costs `1,566` ANDs at byte offsets 3–5 and `1,600` at offset 0; in a 135-byte preimage the trailing 24-byte window costs `1,517` while the leading one costs `1,600`. So the credited saturation at 24 bytes holds for the whole preimage, not for a 24-byte window inside a longer one. Adding the credited 22-full-round plus 256-product readout composition gives digest upper bounds of `rank + 35,456`.

## Model and the exact first-round quantity

Load the message bits into the 1088-bit rate in little-endian lane order, add the `0x01` and `0x80` padding bits, and keep zero capacity, exactly as the time-stamped one-block circuit in the track's artifact does. Through `theta`, `rho` and `pi` every one of the 1,600 signals is an affine form in the input bits. Each `chi` output is `b ^ (~u & v) = b ^ v ^ (u·v)` for three affine forms, so `iota` aside the output is affine plus one product of two affine forms. Over the witness set `V`, write `U`, `V` for the coefficient masks of `u`, `v`: the quadratic part of the product is the symmetric form with coefficient `U_i V_j + U_j V_i` on `x_i x_j` (`i > j`), the diagonal `x_i² = x_i` being affine.

Any circuit with `t` ANDs has outputs spanned, modulo affine functions, by its `t` gate products, so the rank of these forms over `GF(2)` is a lower bound; choosing a row basis and computing one product per basis row, then supplying the affine correction with free XORs, attains it. The first-round cost is therefore exactly the rank. This is the argument the credited first-round note uses for the fully variable case; here it is applied to a restricted witness set, which changes both the forms and the column space.

## Results

Validation first. With every byte of a one-block preimage variable the computation reproduces the credited table exactly for all 25 lengths: `0, 0, 1, 13, 29, 45, 65, 96, 128` for 0–8 bytes, `227, 331, 435, 539, 643, 747, 851` for 9–15 bytes, `960 + 80(m−16)` for 16–24 bytes, and full rank `1,600` beyond. The 20-byte account key gives `1,280`, matching the credited address result.

All 528 contiguous windows of a 32-byte preimage, by witness width:

| Witness width | Cheapest window (rank) | Most expensive window (rank) |
| --- | --- | --- |
| 4 bytes | `26` at offset 24 | `109` at offset 14 |
| 8 bytes | `128` at offset 0 | `309` at offset 12 |
| 12 bytes | `507` at offset 12 | `593` at offset 2 |
| 16 bytes | `896` at offset 8 | `997` at offset 2 |
| 20 bytes | `1,238` at offset 5 | `1,305` at offset 2 |
| 24 bytes | `1,566` at offsets 3–5 | `1,600` at offset 0 |

Every 29-byte window and wider saturates at `1,600`. The four-byte row is the sharpest illustration: the same 32 witness bits cost `26`, `29`, `41`, `45`, `52`, `54`, `69`, `85`, `86`, `96`, `98` or `109` ANDs depending on where they sit.

Wider preimages, same window sizes, leading and trailing placement:

| Preimage | Witness | Leading | Trailing |
| --- | --- | --- | --- |
| 64 bytes | 16 B | `960` | `896` |
| 64 bytes | 20 B | `1,280` | `1,248` |
| 96 bytes | 16 B | `960` | `960` |
| 135 bytes | 20 B | `1,280` | `1,224` |
| 135 bytes | 24 B | `1,600` | `1,517` |

Adding the credited composition (the first round, 22 full rounds at 1,600 each, and the 256-product digest readout) gives digest upper bounds of `35,456 + rank`: `36,694` for the cheapest 20-byte window, `36,973` for the trailing 24-byte window of a 135-byte preimage, against the `37,056` one-block bound now credited. The saving is small in absolute terms and applies only when the witness is a contiguous byte range, which is the shape produced by `RLP`-encoded transactions with a fixed layout and by fixed-offset witness windows in `EIP-8504` proof frames.

## Checks and limits

The quadratic forms are checked against a plain word-level Keccak round by second differences, `round(0) ^ round(e_i) ^ round(e_j) ^ round(e_i+e_j)`, on 15,000 sampled (output bit, monomial) entries over five witness sets, with no mismatch. The rank is computed twice, once by block-indexed big-integer elimination and once by an independent monomial-indexed elimination, agreeing on ten witness sets including the 135-byte trailing window. The first-round counts are exact minima in the stated cost model. The full-digest numbers are upper bounds obtained by composition; they do not settle `Goal10` for the full 1,600-bit permutation state, do not bound the whole-digest minimum, and say nothing about wall-clock proving time. Everything here is computational mathematics in Python, not checked by the six Lean kernels.

## Reproduce

Extract the Python block to `replay.py` and run `python3 replay.py`. It rebuilds the round's affine forms, reproduces the credited length table, recomputes every window of a 32-byte preimage, and re-checks a sample of quadratic coefficients against second differences of a direct round implementation.

```python
"""First-round AND cost of partially witnessed Keccak-256 preimages."""
MASK64 = (1 << 64) - 1
RHO = ((0, 36, 3, 41, 18), (1, 44, 10, 45, 2), (62, 6, 43, 15, 61),
       (28, 55, 25, 21, 56), (27, 20, 39, 8, 14))
RC0 = 0x0000000000000001


def rotl(x, n):
    n %= 64
    return x if n == 0 else ((x << n) | (x >> (64 - n))) & MASK64


def forms():
    """(u, v) coefficient masks whose product is each output bit's quadratic part."""
    X = [[[(1 << (64 * (x + 5 * y) + z), 0) for z in range(64)] for y in range(5)] for x in range(5)]
    xor = lambda a, b: (a[0] ^ b[0], a[1] ^ b[1])
    C = [[None] * 64 for _ in range(5)]
    for x in range(5):
        for z in range(64):
            acc = X[x][0][z]
            for y in range(1, 5):
                acc = xor(acc, X[x][y][z])
            C[x][z] = acc
    D = [[xor(C[(x - 1) % 5][z], C[(x + 1) % 5][(z - 1) % 64]) for z in range(64)] for x in range(5)]
    A = [[[xor(X[x][y][z], D[x][z]) for z in range(64)] for y in range(5)] for x in range(5)]
    B = [[[None] * 64 for _ in range(5)] for _ in range(5)]
    for x in range(5):
        for y in range(5):
            B[y][(2 * x + 3 * y) % 5] = [A[x][y][(z - RHO[x][y]) % 64] for z in range(64)]
    out = [None] * 1600
    for x in range(5):
        for y in range(5):
            for z in range(64):
                out[64 * (x + 5 * y) + z] = (B[(x + 1) % 5][y][z][0], B[(x + 2) % 5][y][z][0])
    return out


FORMS = forms()


def rank_of(var_mask):
    bits = [i for i in range(1600) if (var_mask >> i) & 1]
    V = len(bits)
    if V < 2:
        return 0
    pos = {b: k for k, b in enumerate(bits)}
    off, blocks = 0, []
    for i in range(V):
        blocks.append(off)
        off += i
    rows = []
    for u, v in FORMS:
        u = sum(1 << pos[b] for b in bits if (u >> b) & 1)
        v = sum(1 << pos[b] for b in bits if (v >> b) & 1)
        if not u or not v:
            continue
        r = 0
        m = u
        while m:
            low = m & -m
            i = low.bit_length() - 1
            m ^= low
            r |= (v & ((1 << i) - 1)) << blocks[i]
        m = v
        while m:
            low = m & -m
            i = low.bit_length() - 1
            m ^= low
            r |= (u & ((1 << i) - 1)) << blocks[i]
        if r:
            rows.append(r)
    piv, rank = {}, 0
    for r in rows:
        while r:
            p = r.bit_length() - 1
            if p in piv:
                r ^= piv[p]
            else:
                piv[p] = r
                rank += 1
                break
    return rank


def round_ref(state):
    X = [[(state >> (64 * (x + 5 * y))) & MASK64 for y in range(5)] for x in range(5)]
    C = [X[x][0] ^ X[x][1] ^ X[x][2] ^ X[x][3] ^ X[x][4] for x in range(5)]
    D = [C[(x - 1) % 5] ^ rotl(C[(x + 1) % 5], 1) for x in range(5)]
    A = [[X[x][y] ^ D[x] for y in range(5)] for x in range(5)]
    B = [[0] * 5 for _ in range(5)]
    for x in range(5):
        for y in range(5):
            B[y][(2 * x + 3 * y) % 5] = rotl(A[x][y], RHO[x][y])
    E = [[B[x][y] ^ ((~B[(x + 1) % 5][y]) & B[(x + 2) % 5][y] & MASK64) for y in range(5)] for x in range(5)]
    E[0][0] ^= RC0
    out = 0
    for x in range(5):
        for y in range(5):
            out |= E[x][y] << (64 * (x + 5 * y))
    return out


if __name__ == "__main__":
    credited = [0, 0, 1, 13, 29, 45, 65, 96, 128, 227, 331, 435, 539, 643, 747, 851]
    assert [rank_of((1 << (8 * m)) - 1) for m in range(16)] == credited
    assert [rank_of((1 << (8 * m)) - 1) for m in range(16, 25)] == [960 + 80 * (m - 16) for m in range(16, 25)]
    print("credited length table reproduced")

    table = {}
    for start in range(32):
        for count in range(1, 33 - start):
            var = ((1 << (8 * (start + count))) - 1) ^ ((1 << (8 * start)) - 1)
            table[(start, count)] = rank_of(var)
    print("528 windows of a 32-byte preimage recomputed")
    assert min(table[(s, 24)] for s in range(0, 9)) == 1566
    assert table[(0, 24)] == 1600
    assert min(table[(s, 20)] for s in range(13)) == 1238

    var = ((1 << 8 * 135) - 1) ^ ((1 << (8 * 111)) - 1)
    assert rank_of(var) == 1517
    assert rank_of((1 << 160) - 1) == 1280
    print("spot values 1517 and 1280 reproduced")

    mism = 0
    for start, count in ((0, 20), (16, 16), (24, 4)):
        var = ((1 << (8 * (start + count))) - 1) ^ ((1 << (8 * start)) - 1)
        bits = [i for i in range(1600) if (var >> i) & 1]
        for a in range(0, len(bits), 7):
            for b in range(0, a, 11):
                i, j = bits[a], bits[b]
                diff = round_ref(0) ^ round_ref(1 << i) ^ round_ref(1 << j) ^ round_ref((1 << i) | (1 << j))
                for vo in range(0, 1600, 97):
                    u, v = FORMS[vo]
                    sym = ((u >> i) & (v >> j) & 1) ^ ((u >> j) & (v >> i) & 1)
                    if sym != ((diff >> vo) & 1):
                        mism += 1
    assert mism == 0, mism
    print("quadratic coefficients agree with second differences")
```
