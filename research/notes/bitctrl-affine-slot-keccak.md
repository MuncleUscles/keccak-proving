# Sharing round-two Keccak products across affine families of Solidity slots

For one 20-byte address and fixed Solidity base slots 0 through 31, one binary straight-line circuit computes all 32 full Ethereum Keccak-256 mapping locations in **1,088,529 two-input ANDs**. Executing the credited identical-product compiler under the same model and layout takes 1,089,049. The improvement is 520 ANDs and is entirely inside the second round. The inputs are separate 64-byte ABI messages, `zero12 || address || uint256be(slot)`, with the Ethereum Keccak suffix 0x01 and terminal rate bit. Each digest uses all 24 rounds.

| Consecutive slots starting at zero | Pair-interning round 2 | Quadratic reduction round 2 | Pair-interning total | New total |
| ---: | ---: | ---: | ---: | ---: |
| 2 | 1,972 | 1,972 | 70,931 | 70,931 |
| 4 | 2,415 | 2,380 | 139,083 | 139,048 |
| 8 | 2,982 | 2,859 | 275,066 | 274,943 |
| 16 | 3,654 | 3,394 | 546,566 | 546,306 |
| 32 | 4,489 | 3,969 | 1,089,049 | 1,088,529 |

## Why the products can be shared

Use the quotient in which Boolean variables obey x²=x. A product of two affine masks splits exactly into an affine mask and a square-free quadratic row. For each pivot store an equation between the pivot row and an affine mask over live wires. The first round starts with the 160 address bits and an empty table. At a new pivot, emit the original product and record the equation obtained by XORing the already recorded equations and the free affine part into it. If the reduced row is zero, the accumulated affine mask already computes the product. This inductive invariant holds on every address. It uses no assumptions about statistical independence of wires.

In round two, widen the polynomial coordinates with one fresh Boolean coordinate for each first-round gate. **Keep the first-round equations** in the pivot table. They express quadratic functions of raw address bits as affine masks containing the corresponding live gate wires. Earlier round-two products enlarge the same table. Each equation uses already available gates or the gate emitted at that pivot. This is a valid circuit, regardless of dependencies between the actual Boolean values of the lifted coordinates. Pair interning finds two identical factors up to constants. It cannot generally detect an XOR of distinct product polynomials or use the old equations to eliminate that XOR.

There is also a size bound independent of Gaussian elimination. Take a fixed affine family of padded blocks indexed by d public selector bits z, holding the address unchanged. Immediately before first chi, a factor is u(address) plus a constant affine in z. Its product splits into a shared quadratic part, a linear address part whose coefficients are affine in z, and a constant depending on z. After the free linear part of round two, remove each factor's constant. The remaining mask is affine in z over the same address and first-round gate coordinates. A product of two such masks, as a function of public z, is multilinear of degree at most two. Its value at any selector is an XOR of its values at the all-zero selector, singletons and pairs. The coefficient of z_i z_j is P(e_i+e_j)+P(e_i)+P(e_j)+P(0). Thus the entire round-two product batch needs at most 1,600·(1+d+d(d−1)/2) products, with free reconstruction and constant corrections. The measured construction goes further by reducing the concrete products using the live-wire equations.

Round three uses ordinary pair interning. The bound then appends 20 complete chi layers and the four-lane final readout per digest, charging exactly 20·1,600+256 ANDs per instance. The equality for all inputs follows from the circuit construction and standard round equations. Differential checks against GNU Nettle exercise both padding and output ordering independently. This is a circuit upper bound, with XOR and affine rewiring free. It gives no global optimality, gas, proof-system speed or Lean-kernel guarantee.

## Sources and reproduction

- [Credited shared-address compiler, pinned](https://github.com/MuncleUscles/keccak-proving/blob/1488671628e4a0c6c053abeb24e4d5fd4e32554b/research/notes/shared-address-mapping-digests.md). This is the closest baseline; its first-round idea and three-round comparison are explicitly reused.
- [Keccak FIPS 202](https://doi.org/10.6028/NIST.FIPS.202) gives the permutation. This circuit uses Ethereum Keccak padding rather than the SHA3 suffix.
- [Solidity storage layout, v0.8.30](https://docs.soliditylang.org/en/v0.8.30/internals/layout_in_storage.html#mappings-and-dynamic-arrays) gives the input serialization. [Credited digest readout](https://github.com/MuncleUscles/keccak-proving/pull/75) supplies the four-lane truncation argument.

Save the block below as compile_slot_batches.py and run it with Python 3.10+ and GNU Nettle. Set NETTLE_LIB to the installed library path if it differs from libnettle.so.8. It reproduces both compilers' gate counts and verifies 1,612 complete digest outputs.

```python
import ctypes
import os
import random

ROT = (0, 1, 62, 28, 27, 36, 44, 6, 55, 20, 3, 10, 43, 25, 39,
       41, 45, 15, 21, 8, 18, 2, 61, 56, 14)
RC = (1, 0x8082, 0x800000000000808a, 0x8000000080008000, 0x808b,
      0x80000001, 0x8000000080008081, 0x8000000000008009, 0x8a, 0x88,
      0x80008009, 0x8000000a, 0x8000808b, 0x800000000000008b,
      0x8000000000008089, 0x8000000000008003, 0x8000000000008002,
      0x8000000000000080, 0x800a, 0x800000008000000a, 0x8000000080008081,
      0x8000000000008080, 0x80000001, 0x8000000080008008)
FIRST_GATE = 161  # Bit zero is the constant; bits 1..160 are the address.


def support(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask ^= bit


def split_product(a, b):
    """Expand two zero-constant masks into linear and square-free parts."""
    row = set()
    for i in support(a):
        for j in support(b):
            if i != j:
                row.symmetric_difference_update(((min(i, j), max(i, j)),))
    return a & b, row


class Circuit:
    def __init__(self):
        self.gates = []
        self.products = {}
        self.rows = {}

    def plain(self, a, b):
        gate = 1 << (FIRST_GATE + len(self.gates))
        self.gates.append((a, b))
        return gate

    def quotient(self, a, b):
        expression, row = split_product(a, b)
        while row:
            pivot = max(row)
            if pivot not in self.rows:
                gate = self.plain(a, b)
                self.rows[pivot] = row, expression ^ gate
                return gate
            previous, representation = self.rows[pivot]
            row ^= previous
            expression ^= representation
        return expression

    def product(self, a, b, use_rows):
        x, y = a & ~1, b & ~1
        free = ((a & b) & 1) ^ (x if b & 1 else 0) ^ (y if a & 1 else 0)
        if not x or not y:
            return free
        if x == y:
            return x ^ free
        pair = min(x, y), max(x, y)
        if pair not in self.products:
            self.products[pair] = (self.quotient(*pair) if use_rows else self.plain(*pair))
        return free ^ self.products[pair]

    def evaluate(self, address):
        values = 1 | (int.from_bytes(address, "little") << 1)
        for i, (a, b) in enumerate(self.gates):
            value = (a & values).bit_count() & (b & values).bit_count() & 1
            values |= value << (FIRST_GATE + i)
        return values


def input_state(slot):
    message = bytes(32) + slot.to_bytes(32, "big")
    block = int.from_bytes(message + b"\x01" + bytes(70) + b"\x80", "little")
    state = {}
    for x in range(5):
        for y in range(5):
            for z in range(64):
                i = 64 * (x + 5*y) + z
                state[x,y,z] = 1 << (i-95) if 96 <= i < 256 else (block >> i) & 1
    return state


def step(state, rc, circuit, use_rows):
    parity = {(x,z): state[x,0,z] ^ state[x,1,z] ^ state[x,2,z] ^
                state[x,3,z] ^ state[x,4,z] for x in range(5) for z in range(64)}
    permuted = {}
    for (x,y,z), wire in state.items():
        dest = y, (2*x+3*y)%5, (z+ROT[x+5*y])%64
        permuted[dest] = wire ^ parity[(x-1)%5,z] ^ parity[(x+1)%5,(z-1)%64]
    return {(x,y,z): wire ^ circuit.product(permuted[(x+1)%5,y,z]^1,
            permuted[(x+2)%5,y,z], use_rows) ^ ((rc>>z)&1 if x==y==0 else 0)
            for (x,y,z),wire in permuted.items()}


def compile_batch(slots, extended):
    circuit = Circuit()
    states = [input_state(slot) for slot in slots]
    counts = []
    for i in range(3):
        before = len(circuit.gates)
        states = [step(state, RC[i], circuit, i==0 or (i==1 and extended))
                  for state in states]
        counts.append(len(circuit.gates)-before)
    return circuit, states, counts


def rotate(x, n):
    return ((x<<n) | (x>>(64-n))) & ((1<<64)-1)


def finish(lanes):
    for i in range(3,24):
        parity = [lanes[x]^lanes[x+5]^lanes[x+10]^lanes[x+15]^lanes[x+20]
                  for x in range(5)]
        permuted = [0]*25
        for j, lane in enumerate(lanes):
            x,y = j%5,j//5
            v = lane ^ parity[(x-1)%5] ^ rotate(parity[(x+1)%5],1)
            permuted[y+5*((2*x+3*y)%5)] = rotate(v,ROT[j])
        lanes = [permuted[j] ^ (~permuted[5*(j//5)+(j+1)%5] &
                                 permuted[5*(j//5)+(j+2)%5])
                 for j in range(4 if i==23 else 25)]
        lanes[0] ^= RC[i]
    return b"".join(lane.to_bytes(8,"little") for lane in lanes)


def check_batch(slots, circuit, states, addresses, permutation):
    for address in addresses:
        values = circuit.evaluate(address)
        for slot,state in zip(slots,states):
            lanes = [0]*25
            for (x,y,z), mask in state.items():
                lanes[x+5*y] |= (((mask & values).bit_count() & 1)<<z)
            block = (bytes(12)+address+slot.to_bytes(32,"big")+
                     b"\x01"+bytes(70)+b"\x80"+bytes(64))
            words = (ctypes.c_uint64*25)(*(int.from_bytes(block[i:i+8],"little")
                                          for i in range(0,200,8)))
            permutation(words)
            expected = b"".join(int(w).to_bytes(8,"little") for w in words[:4])
            assert finish(lanes)==expected, (address.hex(),slot)


if __name__ == "__main__":
    lib = ctypes.CDLL(os.environ.get("NETTLE_LIB","libnettle.so.8"))
    perm = lib.nettle_sha3_permute
    perm.argtypes = [ctypes.POINTER(ctypes.c_uint64)]
    perm.restype = None
    rng = random.Random(226)
    addresses = [bytes(20), b"\xff"*20] + [rng.randbytes(20) for _ in range(24)]
    expected = {2:(70931,70931),4:(139083,139048),8:(275066,274943),
                16:(546566,546306),32:(1089049,1088529)}
    for size, limits in expected.items():
        slots = tuple(range(size))
        base = compile_batch(slots, False)[2]
        circuit, states, improved = compile_batch(slots, True)
        totals = tuple(sum(counts)+size*32256 for counts in (base,improved))
        assert totals==limits, (size,base,improved,totals)
        check_batch(slots,circuit,states,addresses,perm)
        print(size, base, improved, totals, size*len(addresses))
```
