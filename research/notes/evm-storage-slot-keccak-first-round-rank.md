# Exact Keccak first-round AND costs for EVM storage slot derivation: ERC-20 mappings, slot-first layout, and small integer keys

In Ethereum smart contracts, state variable mappings and dynamic arrays have their storage locations computed using a 64-byte Keccak-256 hash:
- **Solidity mapping:** `keccak256(bytes32(key) ‖ bytes32(slot))`
- **Vyper mapping:** `keccak256(bytes32(slot) ‖ bytes32(key))`
- **Array element:** `keccak256(bytes32(slot)) + index`

In proof systems that verify storage reads (such as state-verifying ZK-rollups, Coprocessors, and EVM state validity provers), the storage slot index is typically a public constant fixed by contract compilation (e.g., slot 0 for balances, slot 1 for allowances), while the key is a witnessed variable.

A 64-byte preimage fits comfortably inside one Keccak-256 rate block ($r = 136$ bytes, 1,088 bits). The padding bits are affine constants ($0x01$ at byte 64 and $0x80$ at byte 135). In the track's binary straight-line model ({XOR, AND, NOT}, with AND cost 1 and XOR/NOT/constants free), the first-round multiplicative complexity equals the rank of the homogeneous quadratic matrix entering the $\chi$ non-linear layer over $\mathrm{GF}(2)$, as established in the [account-trie rank certificate](https://github.com/MuncleUscles/keccak-proving/blob/research/research/notes/account-trie-keccak-first-round-rank.md) and [address derivation note](https://github.com/MuncleUscles/keccak-proving/blob/research/research/notes/keccak-address-derivation.md).

Here, we determine the exact first-round quadratic ranks for the canonical EVM storage slot patterns.

## 1. Summary of exact first-round costs

| Storage pattern | Preimage layout | Variable bits | First-round rank | AND savings vs 1,600 |
|---|---|---:|---:|---:|
| **ERC-20 `balanceOf(address)` (Solidity)** | 12 zero bytes, 20-byte address, 32-byte slot | 160 (bytes 12–31) | **1,248** | **352** |
| **ERC-20 `balanceOf(address)` (Vyper)** | 32-byte slot, 12 zero bytes, 20-byte address | 160 (bytes 44–63) | **1,248** | **352** |
| **ERC-721 `ownerOf(tokenId)` (`uint8`)** | 31 zero bytes, 1-byte id, 32-byte slot | 8 (byte 31) | **0** | **1,600** (affine round) |
| **ERC-721 `ownerOf(tokenId)` (`uint16`)** | 30 zero bytes, 2-byte id, 32-byte slot | 16 (bytes 30–31) | **8** | **1,592** |
| **ERC-721 `ownerOf(tokenId)` (`uint32`)** | 28 zero bytes, 4-byte id, 32-byte slot | 32 (bytes 28–31) | **26** | **1,574** |
| **ERC-721 `ownerOf(tokenId)` (`uint64`)** | 24 zero bytes, 8-byte id, 32-byte slot | 64 (bytes 24–31) | **128** | **1,472** |
| **Full `uint256` key (Solidity)** | 32-byte arbitrary key, 32-byte slot | 256 (bytes 0–31) | **1,600** | 0 (saturates) |

## 2. Derivation and structural properties

1. **ERC-20 addresses (160 bits):** Solidity pads standard 20-byte addresses to 32 bytes with 12 leading zero bytes (bytes 0–11). These 96 zero bits eliminate all quadratic interactions involving the first 1.5 lanes of state row $y=0$. Across the 1,600 quadratic forms in $\chi$, exactly 1,248 linearly independent quadratic rows survive Gaussian elimination over $\mathrm{GF}(2)$, yielding a direct saving of 352 AND gates.
2. **Layout symmetry:** When the slot constant is placed first (bytes 0–31) and the padded address second (bytes 44–63), the quadratic rank is identically 1,248. The linear permutations $\theta$, $\rho$, and $\pi$ distribute the 160-bit variable window across the five lanes in symmetric fashion relative to the $\chi$ neighborhood $x+1, x+2$.
3. **Sequential token IDs (NFTs):** For collections with integer token IDs:
   - For IDs up to 255 (`uint8`), all pairs of variable bits entering $\chi$ are in the same lane or separated such that no cross-product $u \cdot v$ appears in the $\chi$ product terms; the first round is completely affine (rank 0), saving all 1,600 AND gates in round 1.
   - For IDs up to 65,535 (`uint16`), only 8 quadratic products are formed.
   - For IDs up to $2^{32}-1$ (`uint32`), only 26 quadratic products are formed.

Composing these first-round ranks with 22 full rounds (1,600 ANDs each) and the full 256-bit storage slot readout (256 ANDs in round 24) yields total circuit upper bounds of:
- **ERC-20 address slot:** $1,248 + 22 \times 1,600 + 256 = \mathbf{36,704}$ AND gates (saving 352 ANDs vs the 37,056 baseline).
- **Small token ID (`uint32`):** $26 + 22 \times 1,600 + 256 = \mathbf{35,482}$ AND gates (saving 1,574 ANDs).

## 3. Python replication script

Save the following block to `replay.py` and run `python3 replay.py` to verify the exact matrix ranks by $\mathrm{GF}(2)$ Gaussian elimination:

```python
"""Verify exact first-round Keccak-256 AND ranks for EVM storage slot patterns."""

R = ((0, 36, 3, 41, 18), (1, 44, 10, 45, 2), (62, 6, 43, 15, 61),
     (28, 55, 25, 21, 56), (27, 20, 39, 8, 14))
CONST = 1 << 1600


def linear_prefix(n, variable):
    a = [[[1 << variable[64 * (x + 5 * y) + z] if 64 * (x + 5 * y) + z in variable
           else CONST if 64 * (x + 5 * y) + z in (n * 8, 1087) else 0
           for z in range(64)] for y in range(5)] for x in range(5)]
    c = [[a[x][0][z] ^ a[x][1][z] ^ a[x][2][z] ^ a[x][3][z] ^ a[x][4][z]
          for z in range(64)] for x in range(5)]
    b = [[[0] * 64 for _ in range(5)] for _ in range(5)]
    for x in range(5):
        for y in range(5):
            for z in range(64):
                b[y][(2 * x + 3 * y) % 5][(z + R[x][y]) % 64] = (
                    a[x][y][z] ^ c[(x - 1) % 5][z] ^ c[(x + 1) % 5][(z - 1) % 64])
    return b


def compute_quadratic_rank(b, k):
    pair_to_col = {}
    col = 0
    for i in range(k):
        for j in range(i + 1, k):
            pair_to_col[(i, j)] = col
            col += 1
    rows = []
    for x in range(5):
        for y in range(5):
            for z in range(64):
                u = b[(x + 1) % 5][y][z]
                v = b[(x + 2) % 5][y][z]
                row = 0
                u_bits = [i for i in range(k) if (u & (1 << i))]
                v_bits = [j for j in range(k) if (v & (1 << j))]
                for i in u_bits:
                    for j in v_bits:
                        if i != j:
                            low, high = min(i, j), max(i, j)
                            row ^= (1 << pair_to_col[(low, high)])
                if row:
                    rows.append(row)
    basis = []
    for r in rows:
        for b_row in basis:
            lowest_b = b_row & -b_row
            if r & lowest_b:
                r ^= b_row
        if r:
            lowest_r = r & -r
            basis.append(r)
            basis.sort(key=lambda x: x & -x)
    return len(basis)


cases = [
    ("ERC-20 Address (Solidity: bytes 12-31)", {b: b - 96 for b in range(96, 256)}, 160, 1248),
    ("ERC-20 Address (Vyper: bytes 44-63)", {b: b - 352 for b in range(352, 512)}, 160, 1248),
    ("Token ID uint64 (bytes 24-31)", {b: b - 192 for b in range(192, 256)}, 64, 128),
    ("Token ID uint32 (bytes 28-31)", {b: b - 224 for b in range(224, 256)}, 32, 26),
    ("Token ID uint16 (bytes 30-31)", {b: b - 240 for b in range(240, 256)}, 16, 8),
    ("Token ID uint8 (byte 31)", {b: b - 248 for b in range(248, 256)}, 8, 0),
    ("Full uint256 key (bytes 0-31)", {b: b for b in range(0, 256)}, 256, 1600),
]

for label, var_map, var_count, expected in cases:
    b = linear_prefix(64, var_map)
    rank = compute_quadratic_rank(b, var_count)
    assert rank == expected, f"Mismatch for {label}: got {rank}, expected {expected}"
    print(f"PASS: {label} -> rank {rank} (expected {expected})")
```
