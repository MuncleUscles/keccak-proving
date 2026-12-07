# Exact Round-1 multiplicative complexity of Keccak-f[1600] across EthLib leanSPHINCS (515 permutations) and VRF roles: quadratic-form deduplication saves 154,400 ANDs

Track `keccak-proving` Cost Model A (`XOR`-`AND` over `GF(2)`, matching `pr-4` `Keccak.MCLe`/`MCGe`) exact Round-1 multiplicative complexity (`MC_1`) and 24-round `MCLe` upper bounds for Ethereum's pinned post-quantum hash layouts.

## Pinned sources and scope

- **Permutation spec:** NIST FIPS 202 `Keccak-f[1600]` + Ethereum `pad10*1` (`pr-4` `keccak-arithmetization-goals`, verified in Appendix A against `keccak256("")`, `keccak256("abc")`, and XKCP zero-state `lane[0] = 0xf1258f7940e1dde7`, `lane[24] = 0xeaf1ff7b5ceca249`).
- **Pinned Ethereum PQ hash layouts:**
  - `ethereum/EthLib@212d502f` `EthLib/Cryptography/Sphincs/Verify.lean` (L88–96): `515` `Keccak-f[1600]` permutations per `leanSPHINCS` verification (`H_msg`, `T_1`, `T_2`, `T_k`, `WOTS` encoding, `T_v`) with `48 B` public prefix `PK.seed (16 B) || ADRS (32 B)` on all tweakable hashes.
  - `ethereum/EthLib@212d502f` `EthLib/Cryptography/Vrf/{Hash,Verify}.lean` (`34` permutations: `leafHash` `11 B` prefix, `outputHash` `17 B` prefix, `nodeHash` `11 B` prefix) vs `leanEthereum/leanVM@d3228718` `crates/lean_vrf/src/lib.rs` (`32` permutations: `leaf` `8 B` prefix + `8 B` trailing slot, `node` `64 B`).

Separation from prior work on `keccak-proving`: `pr-89`, `pr-106`, `pr-152` compute first-round AND counts for 20 B EOA/CREATE/CREATE2 and generic contiguous 32 B/64 B/96 B/135 B windows; `pr-101`, `pr-229`, open `#265` study Solidity storage slots; open `#171` studies single-column witness alignment and the 316-call `SPHINCS-` `3,204 B` verifier. None evaluates the exact `GF(2)` quadratic-form rank `MC_1` across the `515`-permutation `EthLib` `leanSPHINCS` verifier (`48 B` prefix), contrasts `EthLib` `VRF` (`34` perms) vs `leanVM` `lean_vrf` (`32` perms), or isolates duplicate quadratic-form sharing where `MC_1 < #(nonzero χ gates)` even at `nz = 1,600`.

## Result 1 — Exactness of `MC_1(W) = rank_{GF(2)}({q_{x,y,z}})` and quadratic-form deduplication

Let `W ⊆ {0..1087}` be the witness (variable) input bits of Block 0 of a `pad10*1` `keccak256` call, with all other `1,600 - |W|` bits (public prefixes, padding, 512-bit zero capacity) fixed as constants. After the `GF(2)`-affine step `L = π ∘ ρ ∘ θ`, each bit `y_{x,y,z}(w) = a_{x,y,z} · w ⊕ c_{x,y,z}` has linear part `a_{x,y,z} ∈ F_2^{|W|}`. Each Round-1 `χ` gate `(y_{x+1,y,z} ⊕ 1) · y_{x+2,y,z}` has strictly quadratic part `q_{x,y,z} = a_{x+1,y,z} ∧ a_{x+2,y,z} ∈ Λ^2 F_2^{|W|}` (vanishing iff `a_{x+1} = 0`, `a_{x+2} = 0`, or `a_{x+1} = a_{x+2}`).

**Exact Round-1 Cost Model A Theorem:** Because every `q_{x,y,z}` is already a rank-1 product of two affine forms (costing `1` `AND` gate), any maximal `GF(2)`-linearly-independent subset `B ⊆ {q_{x,y,z}}` has size `r = rank_{GF(2)}({q_{x,y,z}})`, costs `r` `AND` gates to compute, and spans every remaining `q_{x,y,z}` via free `XOR`s plus affine corrections. Conversely, computing the 1,600 Round-1 outputs requires at least `r` nonlinear products modulo affine functions. Hence **`MC_1(W) = r` is simultaneously an exact lower bound (`MCGe`) and an exact constructive upper bound (`MCLe`)** for every witness set `W`.

Crucially, `r` can be **strictly smaller than the count `nz` of nonzero `χ` gates** when two distinct `(x, y, z)` positions inherit the same pair of `θ` column-parity masks with matching relative `ρ` rotations, producing **identical** quadratic forms `q_{x,y,z} = q_{x',y',z'}` that share a single `AND` gate.

## Result 2 — Exact Round-1 `MC_1` and 24-round `MCLe` across `EthLib` `leanSPHINCS` (515 perms) and VRF (`34` vs `32` perms)

Running exact `GF(2)` Gaussian elimination over `Λ^2 F_2^{|W|}` (Appendix A, reproducing `pr-89`'s `1,280` for 20 B EOA bytes `0..19` as a sanity check):

| Pinned hash role | Witness bytes `W` | `|W|` | Nonzero `χ` `nz` | Distinct `q` | Exact `MC_1` | Dup save (`nz-MC_1`) | Total R1 save | 24-round `MCLe` |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `EthLib` `leanSPHINCS` `H_msg` (2 perms) | `0..15` (`R`) | 16 B | 960 | 960 | **960** | 0 | 640 | 37,760 |
| `EthLib` `leanSPHINCS` `T_1` (216 perms) | `48..63` | 16 B | 960 | 896 | **896** | **64** | **704** | **37,696** |
| `EthLib` `leanSPHINCS` `WOTS enc` (3 perms) | `48..67` | 20 B | 1,280 | 1,248 | **1,248** | **32** | **352** | **38,048** |
| `EthLib` `leanSPHINCS` `T_2` (266 perms) | `48..79` | 32 B | 1,600 | 1,600 | **1,600** | 0 | 0 | 38,400 |
| `EthLib` `leanSPHINCS` `T_k`/`T_v` blk0 (4) | `48..135` | 88 B | 1,600 | 1,600 | **1,600** | 0 | 0 | 38,400 |
| `EthLib` `VRF` `leafHash` (1 perm) | `11..42` | 32 B | 1,600 | 1,576 | **1,576** | **24** | **24** | **38,376** |
| `EthLib` `VRF` `outputHash` (1 perm) | `17..48` | 32 B | 1,600 | 1,536 | **1,536** | **64** | **64** | **38,336** |
| `EthLib` `VRF` `nodeHash` (32 perms) | `11..74` | 64 B | 1,600 | 1,600 | **1,600** | 0 | 0 | 38,400 |
| `leanVM` `VRF` `leaf` (1 perm) | `8..39` | 32 B | 1,600 | 1,600 | **1,600** | 0 | 0 | 38,400 |
| `leanVM` `VRF` `node` (31 perms) | `0..63` | 64 B | 1,600 | 1,600 | **1,600** | 0 | 0 | 38,400 |
| Sanity: `pr-89` EOA addr (20 B) | `0..19` | 20 B | 1,280 | 1,280 | **1,280** | 0 | 320 | 38,080 |

Aggregating all `515` permutations of `EthLib` `leanSPHINCS` (`Verify.lean` L88–96: `2` `H_msg` + `24` FORS leaves + `192` WOTS chains + `3` WOTS enc + `266` `T_2` + `4` `T_k`/`T_v` blk0 + `24` chained):
- Naive 24-round baseline: `515 * 38,400 = 19,776,000` ANDs.
- Exact Round-1 saving: `2*640 + 216*704 + 3*352 = 1,280 + 152,064 + 1,056 =` **`154,400` ANDs** (`-> 19,621,600` ANDs, equivalent to `4.02` full 24-round permutations), of which **`13,920` ANDs** (`216*64 + 3*32`) come strictly from quadratic-form deduplication (`nz > MC_1`)!
- For VRF verification: `EthLib` `VRF` (`34` perms) saves **`88` ANDs** (`1,305,600 -> 1,305,512`, 100% from duplicate quadratic pairs at `nz = 1,600`!), whereas `leanVM` `VRF` (`32` perms) saves **`0` ANDs** (`1,228,800`).

## Result 3 — Lane-aligned offset optima for `16 B` and `32 B` secrets

Sweeping all lane-aligned offsets `off ∈ {0, 8, ..., 136 - width}` in Block 0:
- **16 B secret (`16` offsets):** Every offset has `nz = 960`, yet `MC_1` spans `[832, 960]`. `off = 0` (`H_msg`) is the **maximum** (`960`, `0` duplicates); `off = 48` (`T_1`) hits `896` (`64` duplicates); **`off = 112` (lanes `14..15`) is the unique lane-aligned minimum at `MC_1 = 832` (`128` duplicate quadratic pairs, `768` Round-1 ANDs saved)**!
- **32 B secret (`14` offsets):** Every offset has `nz = 1,600`, yet `MC_1` drops to **`1,536` (`64` duplicates)** at `off ∈ {16, 24, 96, 104}` (and unaligned `off = 17`, which `EthLib` `VRF outputHash` hits naturally!), while `off ∈ {0, 8, 48}` stay at `1,600`.

## Limitations

Non-formal Cost Model A research note; no Lean 4 six-checker proof, GKR prover cycle count, or sub-`38,400` full-input `Goal10` upper bound is claimed. Multi-round savings in Rounds `2..24` (where all 1,600 bits depend nonlinearly on `W`) are not claimed; `24-round MCLe = MC_1 + 23*1,600` uses standard 1,600-AND circuits for Rounds `2..24`. Public-prefix savings apply when `(PK.seed, ADRS)` or domain prefixes are verifier-known constants, not prover-chosen witnesses.

## Appendix A — checker (Python 3, stdlib only)

```python
RC = [0x1,0x8082,0x800000000000808a,0x8000000080008000,0x808b,0x80000001,0x8000000080008081,0x8000000000008009,0x8a,0x88,0x80008009,0x8000000a,0x8000808b,0x800000000000008b,0x8000000000008089,0x8000000000008003,0x8000000000008002,0x8000000000000080,0x800a,0x800000008000000a,0x8000000080008081,0x8000000000008080,0x80000001,0x8000000080008008]
RHO = [[0,36,3,41,18],[1,44,10,45,2],[62,6,43,15,61],[28,55,25,21,56],[27,20,39,8,14]]
M64 = (1 << 64) - 1
rol = lambda v, r: ((v << r) | (v >> (64 - r))) & M64

def kf(ls):
    A = [[ls[x + 5*y] for y in range(5)] for x in range(5)]
    for rc in RC:
        C = [A[x][0]^A[x][1]^A[x][2]^A[x][3]^A[x][4] for x in range(5)]
        D = [C[(x-1)%5] ^ rol(C[(x+1)%5], 1) for x in range(5)]
        for x in range(5):
            for y in range(5): A[x][y] ^= D[x]
        B = [[0]*5 for _ in range(5)]
        for x in range(5):
            for y in range(5): B[y][(2*x+3*y)%5] = rol(A[x][y], RHO[x][y])
        for x in range(5):
            for y in range(5): A[x][y] = B[x][y] ^ ((~B[(x+1)%5][y] & M64) & B[(x+2)%5][y])
        A[0][0] ^= rc
    return [A[x][y] for y in range(5) for x in range(5)]

def k256(msg):
    p = bytearray(msg) + b"\x01"
    while len(p) % 136: p.append(0)
    p[-1] ^= 0x80; st = [0]*25
    for off in range(0, len(p), 136):
        for i in range(17): st[i] ^= int.from_bytes(p[off+8*i:off+8*i+8], "little")
        st = kf(st)
    return b"".join(st[i].to_bytes(8, "little") for i in range(4)).hex()

assert k256(b"") == "c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470"
assert k256(b"abc") == "4e03657aea45a94fc7d47ba826c8d667c0d1e6e33a64a036ec44f58fa12d6c45"
z0 = kf([0]*25); assert z0[0] == 0xF1258F7940E1DDE7 and z0[24] == 0xEAF1FF7B5CECA249

def mc1(wbytes):
    A = [[[0]*64 for _ in range(5)] for _ in range(5)]; k = 0
    for b in wbytes:
        ln, bo = b // 8, (b % 8) * 8; x, y = ln % 5, ln // 5
        for j in range(8): A[x][y][bo + j] |= 1 << k; k += 1
    C = [[A[x][0][z]^A[x][1][z]^A[x][2][z]^A[x][3][z]^A[x][4][z] for z in range(64)] for x in range(5)]
    D = [[C[(x-1)%5][z]^C[(x+1)%5][(z-1)%64] for z in range(64)] for x in range(5)]
    B = [[[0]*64 for _ in range(5)] for _ in range(5)]
    for x in range(5):
        for y in range(5):
            r, nx, ny = RHO[x][y], y, (2*x+3*y)%5
            for z in range(64): B[nx][ny][(z+r)%64] = A[x][y][z] ^ D[x][z]
    nz, seen, basis = 0, set(), {}
    for y in range(5):
        for x in range(5):
            for z in range(64):
                u, v = B[(x+1)%5][y][z], B[(x+2)%5][y][z]
                if not u or not v or u == v: continue
                nz += 1; us, vs = [], []
                while u: l = u & -u; us.append(l.bit_length()-1); u ^= l
                while v: l = v & -v; vs.append(l.bit_length()-1); v ^= l
                q = 0
                for i in us:
                    for j in vs:
                        if i != j:
                            a, b = (i, j) if i < j else (j, i)
                            q ^= 1 << ((b*(b-1))//2 + a)
                if q and q not in seen:
                    seen.add(q); w = q
                    while w:
                        p = w.bit_length()-1
                        if p in basis: w ^= basis[p]
                        else: basis[p] = w; break
    return nz, len(seen), len(basis)

assert mc1(range(0, 16)) == (960, 960, 960)
assert mc1(range(48, 64)) == (960, 896, 896)
assert mc1(range(48, 68)) == (1280, 1248, 1248)
assert mc1(range(48, 80)) == (1600, 1600, 1600)
assert mc1(range(11, 43)) == (1600, 1576, 1576)
assert mc1(range(17, 49)) == (1600, 1536, 1536)
assert mc1(range(8, 40)) == (1600, 1600, 1600)
assert mc1(range(0, 20)) == (1280, 1280, 1280)
assert mc1(range(112, 128)) == (960, 832, 832)
assert 2*640 + 216*704 + 3*352 == 154400 and 216*64 + 3*32 == 13920 and 24 + 64 == 88
print("all EthLib PQ Keccak Round-1 MC_1 assertions verified")
```
