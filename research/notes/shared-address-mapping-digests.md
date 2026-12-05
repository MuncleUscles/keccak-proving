# Shared Keccak circuits for several mapping slots of the same address

Two Solidity mappings with fixed base slots 0 and 1 can derive their respective storage locations for the same variable address with **at most 70,931 two-input AND gates in total**. Computing the two specialized Keccak-256 digests separately with the 36,704-gate construction uses 73,408 gates. Sharing saves 2,477 gates, or 3.37%. Both outputs are complete 256-bit digests. Each absorbs its own Ethereum padding and applies all 24 rounds. Each instance has one common variable, the 20-byte address. The slot numbers are compile-time constants. [Solidity storage layout](https://docs.soliditylang.org/en/latest/internals/layout_in_storage.html#mappings-and-dynamic-arrays)

| Fixed base slots | Shared ANDs in round 1 | Round 2 | Round 3 | Total for all digests | Saved vs separate circuits |
|---|---:|---:|---:|---:|---:|
| 0 and 1 | 1,248 | 1,972 | 3,199 | 70,931 | 2,477 |
| 0 and 2 | 1,248 | 1,972 | 3,199 | 70,931 | 2,477 |
| 0, 1, 2 and 3 | 1,248 | 2,415 | 6,396 | 139,083 | 7,733 |
| 0 and 2²⁵⁶ − 1 | 1,248 | 3,200 | 3,200 | 72,160 | 1,248 |

## Construction and count

Write a product of affine wires as (a + c)(b + d), where c,d are constants in GF(2) and a,b have no constant term. The term ab is the only part that can cost an AND. The remaining terms da + cb + cd are free. The compiler interns the unordered pair {a,b}, shares every repeated product, replaces zero products by zero and uses a² = a. The identity holds for arbitrary Boolean wire values, so reuse stays valid when the wires denote functions of earlier gate outputs. Each AND reads only previously generated wires.

For any number m of fixed mapping base slots, the first theta/rho/pi output has the same variable part in every slot variant. Consequently the quadratic matrix of chi and its selected independent product rows agree across all m instances. Separating each selected product's free affine correction leaves exactly 1,248 shared ANDs. The first-round lower bound for a single fixed mapping also applies to the batch because projecting the batch onto any single output is free. Computing the entire batch of first-round states therefore has multiplicative complexity exactly 1,248 for m ≥ 1. A direct digest upper bound is **1,248 + 35,456m** for arbitrary choices of fixed slots.

For the tabulated improvements, run the second and third linear steps separately for each slot, then reuse identical normalized products across their chi steps. The compiler records affine forms over original input bits and shared product wires with exact bit masks. The table counts the distinct products actually emitted. Compute rounds 4–23 conventionally and retain the required four chi lanes in round 24, adding 20 × 1,600 + 256 gates per digest. These are upper bounds for the batch of complete digests. No lower bound for the full digest, wall-clock speedup or EVM gas saving is claimed.

## Prior work and reproduction

PR 89 uses the quadratic rank of the complete first-round state for a single account-trie key. PR 75 projects the last chi layer onto digest bits. PR 99 audits common subexpressions in one unrestricted permutation. This construction applies the rank certificate to multiple distinct complete digests of the same input address and explicitly compiles products shared between their later states. See [PR 89](https://github.com/MuncleUscles/keccak-proving/pull/89), [PR 75](https://github.com/MuncleUscles/keccak-proving/pull/75) and [PR 99](https://github.com/MuncleUscles/keccak-proving/pull/99).

Save the block below as batch.py and run python3 batch.py with Python 3.10+ and GNU Nettle. It emits the gates, counts them and checks 180 digests against Nettle's independent Keccak permutation. This is an executable research note without formal Lean verification.

```python
import ctypes
import ctypes.util
import random
from functools import reduce
from operator import xor

ROT = (0, 1, 62, 28, 27, 36, 44, 6, 55, 20, 3, 10, 43,
       25, 39, 41, 45, 15, 21, 8, 18, 2, 61, 56, 14)


def indices(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask ^= bit


def product(left, right):
    """Exact Boolean product as affine mask and set of quadratic monomials."""
    affine = 0
    quadratic = set()
    for i in indices(left):
        for j in indices(right):
            if not i or not j or i == j:
                affine ^= 1 << max(i, j)
            else:
                quadratic ^= {(min(i, j), max(i, j))}
    return affine, quadratic


def synthesize(nbytes, prefix=b"", suffix=b""):
    if nbytes < 0:
        raise ValueError("invalid input length")
    return synthesize_layout(prefix + bytes(nbytes) + suffix,
                             tuple(range(len(prefix), len(prefix)+nbytes)))


def synthesize_layout(template, variable_bytes):
    """Input bytes follow the supplied offsets; all other bytes stay fixed."""
    size = len(template)
    if size > 135 or len(set(variable_bytes)) != len(variable_bytes):
        raise ValueError("requires one block and distinct offsets")
    if any(not 0 <= pos < size for pos in variable_bytes):
        raise ValueError("variable byte outside message")
    positions = {pos: i for i, pos in enumerate(variable_bytes)}
    fixed = int.from_bytes(template, "little")

    def wire(x, y, z):
        i = 64 * (x + 5*y) + z
        if i//8 in positions:
            return 1 << (8*positions[i//8] + i%8 + 1)
        return ((fixed >> i) & 1) ^ int(i in (8*size, 1087))

    def parity(x, z):
        return reduce(xor, (wire(x, y, z) for y in range(5)))

    b = {}
    for x in range(5):
        for y in range(5):
            for z in range(64):
                linear = wire(x, y, z) ^ parity((x-1)%5, z) ^ parity((x+1)%5, (z-1)%64)
                b[y, (2*x+3*y)%5, (z+ROT[x+5*y])%64] = linear

    gates, outputs, pivots = [], {}, {}
    for key, current in b.items():
        x, y, z = key
        left = b[(x+1)%5, y, z] ^ 1
        right = b[(x+2)%5, y, z]
        affine, row = product(left, right)
        gate_mask = 0
        while row:
            pivot = max(row)
            if pivot not in pivots:
                gate = 1 << len(gates)
                gates.append((left, right))
                pivots[pivot] = (row, affine, gate_mask ^ gate)
                # The current output can use this original product directly.
                affine, gate_mask = 0, gate
                break
            old_row, old_affine, old_gates = pivots[pivot]
            row ^= old_row
            affine ^= old_affine
            gate_mask ^= old_gates
        outputs[key] = (current ^ affine ^ int(key == (0, 0, 0)), gate_mask)
    return gates, outputs


MASK = (1 << 64) - 1
RC = (1, 0x8082, 0x800000000000808a, 0x8000000080008000,
      0x808b, 0x80000001, 0x8000000080008081, 0x8000000000008009,
      0x8a, 0x88, 0x80008009, 0x8000000a, 0x8000808b,
      0x800000000000008b, 0x8000000000008089, 0x8000000000008003,
      0x8000000000008002, 0x8000000000000080, 0x800a,
      0x800000008000000a, 0x8000000080008081, 0x8000000000008080,
      0x80000001, 0x8000000080008008)


def rotate(word, n):
    return ((word << n) | (word >> (64-n))) & MASK


def finish(lanes, start=1):
    for round_index in range(start, 24):
        c = [lanes[x] ^ lanes[x+5] ^ lanes[x+10] ^ lanes[x+15] ^ lanes[x+20]
             for x in range(5)]
        b = [0]*25
        for i, lane in enumerate(lanes):
            x, y = i%5, i//5
            theta = lane ^ c[(x-1)%5] ^ rotate(c[(x+1)%5], 1)
            b[y+5*((2*x+3*y)%5)] = rotate(theta, ROT[i])
        count = 4 if round_index == 23 else 25
        lanes = [b[i] ^ (~b[5*(i//5)+(i+1)%5] & b[5*(i//5)+(i+2)%5])
                 for i in range(count)]
        lanes[0] ^= RC[round_index]
    return b"".join(lane.to_bytes(8, "little") for lane in lanes)


def emit_product(left, right, gates, by_pair):
    """Normalize both factors to zero constant, carrying affine terms separately."""
    a, b = left & ~1, right & ~1
    offset = (int(left & right & 1) ^
              (a if right & 1 else 0) ^ (b if left & 1 else 0))
    if not a or not b:
        return offset
    if a == b:
        return a ^ offset
    pair = (min(a, b), max(a, b))
    if pair not in by_pair:
        by_pair[pair] = 1 << (161 + len(gates))
        gates.append(pair)
    return by_pair[pair] ^ offset


def initial(slot, gates, by_pair):
    products, readouts = synthesize(20, bytes(12), slot.to_bytes(32, "big"))
    refs = [emit_product(a, b, gates, by_pair) for a, b in products]
    state = {}
    for key, (offset, mask) in readouts.items():
        for i in indices(mask):
            offset ^= refs[i]
        state[key] = offset
    return state


def round_circuit(state, rc, gates, by_pair):
    c = {(x,z): state[x,0,z] ^ state[x,1,z] ^ state[x,2,z] ^
                state[x,3,z] ^ state[x,4,z] for x in range(5) for z in range(64)}
    b = {}
    for (x,y,z), value in state.items():
        shifted = (y, (2*x+3*y)%5, (z+ROT[x+5*y])%64)
        b[shifted] = value ^ c[(x-1)%5,z] ^ c[(x+1)%5,(z-1)%64]
    result = {}
    for (x,y,z), value in b.items():
        product = emit_product(b[(x+1)%5,y,z] ^ 1, b[(x+2)%5,y,z], gates, by_pair)
        result[x,y,z] = value ^ product ^ ((rc >> z) & 1 if x == y == 0 else 0)
    return result


def compile_slots(slots):
    gates, by_pair = [], {}
    states = [initial(slot, gates, by_pair) for slot in slots]
    counts = [len(gates)]
    for rc in RC[1:3]:
        states = [round_circuit(s, rc, gates, by_pair) for s in states]
        counts.append(len(gates)-sum(counts))
    return gates, states, counts


def verify(slots, circuit):
    gates, states, _ = circuit
    lib = ctypes.CDLL(ctypes.util.find_library("nettle"))
    perm = lib.nettle_sha3_permute
    perm.argtypes = [ctypes.POINTER(ctypes.c_uint64)]
    perm.restype = None
    rng = random.Random(763)
    addresses = [bytes(20), bytes([255])*20] + [rng.randbytes(20) for _ in range(16)]
    for address in addresses:
        wires = 1 | (int.from_bytes(address, "little") << 1)
        for i, (a, b) in enumerate(gates):
            out = (a & wires).bit_count() & (b & wires).bit_count() & 1
            wires |= out << (161+i)
        for slot, state in zip(slots, states):
            lanes = [0]*25
            for (x,y,z), value in state.items():
                lanes[x+5*y] |= ((value & wires).bit_count() & 1) << z
            block = bytes(12)+address+slot.to_bytes(32,"big")+b"\x01"+bytes(70)+b"\x80"+bytes(64)
            words = (ctypes.c_uint64*25)(*(int.from_bytes(block[i:i+8],"little") for i in range(0,200,8)))
            perm(words)
            assert finish(lanes, start=3) == b"".join(x.to_bytes(8,"little") for x in words[:4])
    return len(addresses)*len(slots)


if __name__ == "__main__":
    for slots in ((0,1), (0,2), (0,1,2,3), (0,2**256-1)):
        circuit = compile_slots(slots)
        counts = circuit[2]
        upper = sum(counts) + len(slots)*(20*1600+256)
        print(f"{slots}: rounds {counts}, digest upper {upper}, checks {verify(slots,circuit)}")

```
