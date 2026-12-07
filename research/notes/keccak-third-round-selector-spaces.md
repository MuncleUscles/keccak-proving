# Third-round selector spaces save 161,877 ANDs across all byte suffixes

For every shared 136-byte prefix `P`, one XOR–AND circuit computes all 256 Ethereum `Keccak256(P || b)` digests in **8,537,345 bit ANDs**. Against [PR #194](https://github.com/MuncleUscles/keccak-proving/pull/194)'s 8,699,222, it saves 161,877 ANDs in round 3 of the second permutation.

## Construction

Use Model A, with free XOR, constants and fanout. The permutation is the 24-round Keccak-f[1600] of [FIPS 202, §§3.1–3.4](https://csrc.nist.gov/pubs/fips/202/final). Absorb `P` into the 1088-bit rate with zero capacity, permute once, then XOR `b` into byte 0, `01` into byte 1, and `80` into rate byte 135. Permute again and read 256 bits. This uses Ethereum Keccak padding as in [PR #31](https://github.com/MuncleUscles/keccak-proving/pull/31).

Let `T` be the 256 public byte labels. Write `L` for theta, rho and pi. A wire is a vector in `F2^T` for each fixed witness. For a pre-chi wire `i`, let `h_i` be its public vector when the shared input state of the second permutation is zero, before adding the second block. Write `n_i=wire_i+h_i`. Let `S_i` contain `n_i` for every witness. For chi neighbors `a,b`, the normalized output is

```
n_i + n_a*n_b + h_b*n_a + (1+h_a)*n_b
```

where products of public vectors act pointwise. This follows by subtracting the public value of `wire_i+(1+wire_a)*wire_b`; iota cancels in the normalized result. Consequently an output space is the sum of `S_i`, the product span `span{uv:u in S_a,v in S_b}`, `h_b*S_a`, and `(1+h_a)*S_b`. The next pre-chi space is the sum of output spaces at the wires tapped by `L`. Cancellation may make the true space smaller. This construction needs only containment.

Initialize the round-2 spaces using #194's first-round difference. Put `Y=L(X)` for the shared variable state and let `d_j` be `L` applied to selector bit `j`. The witness-dependent change at the first chi wire is `d_j[a]Y[b]+d_j[b]Y[a]` for that selector contribution. Apply `L` to each of the eight tables of linear masks in `Y`. For each wire and each formal `Y` coordinate, its coefficient across `T` is the XOR of the corresponding selector columns. The normalized wire lies in the span of these columns and the all-ones column for its label-independent value. This reproduces #194's 6,486 round-2 product pivots. Apply the above output-space rule once and `L` once to obtain the round-3 spaces.

For each product take an echelon basis. Restriction to its pivot rows is injective by unit triangularity. Compute one witness AND per pivot and recover all rows by a fixed GF(2) linear map. Restore the affine corrections. Induction over the rounds gives equality for every `P`.

## Gate certificate

Round-3 product spans have ranks from 72 through 163 and sum to 233,323, versus 395,200 using 247 pivots at every coordinate in #194. The total counts the entire workload:

```
38400 + 1600 + 6486 + 233323 + 20*1600*256 + 256*256 = 8537345
```

The first term covers the shared full permutation, the next three cover second-permutation rounds 1–3, the fifth covers rounds 4–23, and the last computes only the required chi outputs of round 24 after its full linear layer. [PR #206](https://github.com/MuncleUscles/keccak-proving/pull/206) shares first-round products in arbitrary prefix trees. #194 adds degree interpolation and wire-specific round-2 spaces. The new result propagates those spaces through the public chi correction and the linear layer, shrinking the later pivot sets on the same workload. This is a constructive batch upper bound, with XOR cost, runtime, proving cost and optimality outside scope.

## Replay

Run the Python 3.9+ block below as `replay.py`. It performs actual pivot evaluation and interpolation, checks the gate count, and compares 1,024 complete digests with a separate lane implementation that generates round constants and rotations independently. Local validation also matched all 25 final lanes of the [pinned XKCP zero-state vector](https://github.com/XKCP/XKCP/blob/d789b57c26dd7d5f628f7527c2bd006bc33b6a93/tests/TestVectors/KeccakF-1600-IntermediateValues.txt#L854).

```python
import operator
import random
from functools import reduce

W, N = 1600, 256
ONE = (1 << N) - 1
WORD = (1 << 64) - 1
ROT = (0,1,62,28,27,36,44,6,55,20,3,10,43,25,39,41,45,15,21,8,18,2,61,56,14)
RC = tuple(int(x, 16) for x in (
    '1 8082 800000000000808a 8000000080008000 808b 80000001 '
    '8000000080008081 8000000000008009 8a 88 80008009 8000000a '
    '8000808b 800000000000008b 8000000000008089 8000000000008003 '
    '8000000000008002 8000000000000080 800a 800000008000000a '
    '8000000080008081 8000000000008080 80000001 8000000080008008').split())


def index(x, y, z):
    return (x % 5 + 5*y)*64 + z % 64


def wiring():
    rows = [None]*W
    neighbors = []
    for y in range(5):
        for x in range(5):
            for z in range(64):
                rows[index(y, (2*x+3*y)%5, z+ROT[x+5*y])] = (
                    (index(x, y, z),)
                    + tuple(index(x-1, a, z) for a in range(5))
                    + tuple(index(x+1, a, z-1) for a in range(5)))
                neighbors.append((index(x+1, y, z), index(x+2, y, z)))
    return rows, neighbors


ROWS, NEIGHBORS = wiring()


def linear(values):
    return [reduce(operator.xor, (values[j] for j in row), 0) for row in ROWS]


def echelon(columns):
    pivots = {}
    for col in columns:
        while col:
            p = col.bit_length()-1
            if p not in pivots:
                pivots[p] = col
                break
            col ^= pivots[p]
    return tuple(pivots[p] for p in sorted(pivots, reverse=True))


def products(left, right):
    return echelon(a & b for a in left for b in right)


def iota(state, constant):
    for i in range(64):
        if (constant >> i) & 1:
            state[i] ^= ONE
    return state


def plain_layer(pre, constant, width=W):
    return iota([pre[i] ^ ((ONE ^ pre[a]) & pre[b])
                 for i, (a,b) in enumerate(NEIGHBORS[:width])], constant)


def compile_spaces(shifted_block):
    # Each public bit mask is a column indexed by the 256 output branches.
    h1 = linear(shifted_block)
    h2 = linear(plain_layer(h1, RC[0]))
    h3 = linear(plain_layer(h2, RC[1]))
    labels = shifted_block[:8]
    directions = [linear([int(i == j) for i in range(W)]) for j in range(8)]
    # One bit of each row denotes one formal coordinate of Y=L(X).
    shifts = [linear([(d[b] << a) ^ (d[a] << b) for a,b in NEIGHBORS])
              for d in directions]
    space2 = []
    for i in range(W):
        columns = {}
        for label, table in zip(labels, shifts):
            row = table[i]
            while row:
                q = row.bit_length()-1
                columns[q] = columns.get(q, 0) ^ label
                row ^= 1 << q
        space2.append(echelon((ONE, *columns.values())))
    prod2 = [products(space2[a], space2[b]) for a,b in NEIGHBORS]
    normalized_post2 = [echelon((
        *space2[i], *prod2[i],
        *(col & h2[b] for col in space2[a]),
        *(col & (ONE ^ h2[a]) for col in space2[b])))
        for i,(a,b) in enumerate(NEIGHBORS)]
    space3 = [echelon(col for j in row for col in normalized_post2[j]) for row in ROWS]
    prod3 = [products(space3[a], space3[b]) for a,b in NEIGHBORS]
    return (h1,h2,h3), ([(ONE,)]*W,prod2,prod3)


def interpolate(a, b, columns):
    recovered = 0
    for col in columns:
        p = col.bit_length()-1
        # Exactly one AND of two witness-dependent bits at this pivot.
        bit = ((a >> p) & 1) & ((b >> p) & 1)
        if bit ^ ((recovered >> p) & 1):
            recovered ^= col  # conditional XOR is affine selection by a fixed mask
    return recovered


def interpolate_layer(pre, public, plan, constant):
    normalized = [a ^ h for a,h in zip(pre,public)]
    state = []
    for i, (a,b) in enumerate(NEIGHBORS):
        product = (interpolate(normalized[a], normalized[b], plan[i])
                   ^ (public[b] & normalized[a]) ^ (public[a] & normalized[b])
                   ^ (public[a] & public[b]))
        state.append(pre[i] ^ pre[b] ^ product)
    return iota(state, constant)


def broadcast(block, labels):
    return [labels[i] ^ (ONE if (block >> i) & 1 else 0) for i in range(W)]


def circuit(prefix, offset, public, plans):
    # A single full rate block with zero capacity, no delimiter yet.
    prefix_int = int.from_bytes(prefix, 'little')
    state = broadcast(prefix_int, [0]*W)
    for constant in RC:
        state = plain_layer(linear(state), constant)
    state = [a ^ b for a,b in zip(state,offset)]
    for rnd,constant in enumerate(RC):
        pre = linear(state)
        state = (interpolate_layer(pre,public[rnd],plans[rnd],constant) if rnd < 3
                 else plain_layer(pre,constant,N if rnd == 23 else W))
    return [sum(((word >> b) & 1) << i for i,word in enumerate(state)).to_bytes(32,'little')
            for b in range(N)]


def lane_reference(lanes):
    # Separate lane implementation. FIPS round constants via the LFSR and rho
    # offsets via the coordinate walk, independent of RC, ROT and the compiler.
    s = lanes[:]
    lfsr = 1
    for _ in range(24):
        parity = [reduce(operator.xor,s[x::5]) for x in range(5)]
        for x in range(5):
            t = parity[(x+1)%5]
            delta = parity[(x-1)%5] ^ (((t << 1) & WORD) | (t >> 63))
            for y in range(5):
                s[x+5*y] ^= delta
        x,y = 1,0
        new = [s[0]]+[0]*24
        for t in range(24):
            z = ((t+1)*(t+2)//2)%64
            a = s[x+5*y]
            x,y = y,(2*x+3*y)%5
            new[x+5*y] = ((a << z) | (a >> (64-z))) & WORD
        s = [new[x+5*y] ^ ((~new[(x+1)%5+5*y]) & new[(x+2)%5+5*y])
             for y in range(5) for x in range(5)]
        for j in range(7):
            if lfsr & 1:
                s[0] ^= 1 << ((1 << j)-1)
            lfsr = ((lfsr << 1) ^ (0x71 if lfsr & 128 else 0)) & 255
    return s


def reference(data):
    padded = bytearray(data)
    rem = 136 - len(data)%136
    padded.extend(b'\x00'*rem)
    padded[len(data)] ^= 1
    padded[-1] ^= 128
    lanes = [0]*25
    for start in range(0,len(padded),136):
        for i in range(17):
            off = start+8*i
            lanes[i] ^= int.from_bytes(padded[off:off+8],'little')
        lanes = lane_reference(lanes)
    return b''.join(w.to_bytes(8,'little') for w in lanes[:4])


def main():
    offsets = [0]*W
    offsets[:8] = [sum(1 << b for b in range(N) if (b >> i) & 1) for i in range(8)]
    offsets[8] = offsets[1087] = ONE
    public, plans = compile_spaces(offsets)
    ranks = tuple(sum(map(len,plan)) for plan in plans)
    assert ranks == (1600,6486,233323), ranks
    assert (min(map(len,plans[2])),max(map(len,plans[2]))) == (72,163)
    total = 24*W + sum(ranks) + 20*W*N + N*N
    assert total == 8537345
    assert lane_reference([0]*25)[0] == 0xf1258f7940e1dde7
    assert reference(b'').hex() == 'c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470'
    random_bytes = random.Random(194)
    prefixes = [bytes(136), bytes(range(136)), b'\xff'*136,
                bytes(random_bytes.randrange(256) for _ in range(136))]
    for prefix in prefixes:
        actual = circuit(prefix,offsets,public,plans)
        for b,digest in enumerate(actual):
            assert digest == reference(prefix + bytes([b])), (prefix.hex(),b)
    print('Round 1, 2, 3 pivot gates:', *ranks)
    print('Total AND gates:', total, 'saving vs #194:', 8699222-total)
    print('PASS: 1024 complete independent digest comparisons and reference KATs')


if __name__ == '__main__':
    main()
```
