# Single-Column Keccak-256 Witness Alignment (`2|V|` First-Round ANDs) and Complete 316-Call `SPHINCS-` 3,204 B Circuit Bounds

**Track:** `keccak-proving` (Cost Model A `MCLe` / `XOR`-`AND` over `GF(2)`, non-formal `research-note`)
**Pinned references:** FIPS 202 `Keccak-f[1600]` (`keccak-proving` `research@5799800`), credited PR #57, PR #89, PR #106, PR #152 (`keccak-address-derivation`), and `pq-evm-blueprints` credited PR #120 (`W3D.SphincsMinus3204YulVerifier`, 3,204 B / 316-hash `SPHINCS-`).

## 1. Executive Summary

Prior `keccak-proving` first-round rank work studied **contiguous** witness windows: whole preimages (PR #89: 24 B saturates `1,600`), 32-byte preimage windows (PR #106: 29 B saturates), and 32-byte windows across one-block offsets (PR #152: min `1,534`, saturation at 55 B). In Ethereum post-quantum hash signatures (`SPHINCS-` 3,204 B, `leanSPHINCS`, `leanXMSS`), `Th(pkSeed || ADRS || x)` hashes fixed prefixes alongside 16-byte or non-contiguous `16+16`-byte witnesses. Auditing non-contiguous and column-aligned layouts establishes four exact results, each verified by a 24-round `XOR`-`AND` compiler replayed bit-for-bit against `eth_hash.auto.keccak` (`160/160` trials):

1. **Exact Single-Column Law (`128*k` ANDs for `k` rate lanes; `2|V|` byte-aligned).** When all witnessed bits lie in one Keccak column `x_0`, `pi` maps `(x_0-1, x_0, x_0+1)` to adjacent positions `(x'-1, x', x'+1)` in each `chi` row while `x_0 +/- 2` stay constant. Thus `k in {1,2,3,4}` rate lanes (`8,16,24,32 B`) cost **exactly `128, 256, 384, 512` first-round ANDs** (`320` for 20 B; `640` for 5 lanes = 40 B in raw `Keccak-f[1600]`). A 32-byte witness in `col 0` (`{0,5,10,15}`) or `col 1` (`{1,6,11,16}`) drops from `1,600` (packed) and `1,534` (PR #152 min) to **`512` ANDs** (`-1,088`, `3.125x`).
2. **Exhaustive 16 B and `16 B + 16 B` classification.** All `121` contiguous 16 B offsets span `[832, 1047]` (min `832` at `o=112`); all `136` 2-lane pairs take six values `{256(21), 512(12), 576(45), 832(4), 896(33), 960(21)}`; all `105` contiguous two-node `16B+16B` lane pairs take four values `{896(6), 960(12), 1536(30), 1600(57)}`.
3. **Padding inversion & `pad10*1` cliff in credited `pq-evm-blueprints#120`.** Right-padding two 16 B children to 32 B (`[64..79] U [96..111]`) shares column 3 and scores **`1,536`**, beating packed `[64..95]` (`1,600`) by `64` ANDs across `157` calls; meanwhile `wp` (`1,088 B = 8*136` exact) hits the `pad10*1` cliff, forcing a **9th permutation** (`+38,400` ANDs for 0 data bytes).
4. **316-call `SPHINCS-` 3,204 B ledger.** Composing exact first rounds, `22*1,600` middle rounds, and exact readouts (citing open PR #165) cuts total ANDs from `12,518,400` (naive) and `12,093,696` (PR #57) to **`11,942,925`** (unmodified Yul #120, public `m`), **`11,630,605`** (contiguous-optimal + packed `fp`/`wp`, 321 perms), and **`11,479,533`** (single-column lane-scheduled, 321 perms, **`-1,038,867` = `-8.30%`** per sig).

## 2. Exact Single-Column Algebraic Theorem (`128 * k` ANDs)

Let `S` be a nonempty subset of rate lanes `{0, ..., 16}` (where lane `l = 5y + x`, `0 <= x < 5`, `0 <= y < 4`, with `x in {0, 1}` when `y = 3`) whose witnessed bits all lie in a **single column `x_0`**: every witnessed bit sits in `{(x_0, y, z) : (x_0, y) in S}`.

**Proof of the `128 * |S|` lane law (and `2|V|` byte law).**
1. **Theta diffusion:** Since all variable bits lie in column `x_0`, the column parities satisfy `C[x, z] = 0` (modulo constants) for every `x != x_0`, while `C[x_0, z] = XOR_{y : (x_0,y) in S} A[x_0, y, z]`. Thus after `theta`:
   - Every lane in column `x_0` carries only its own variables: `T[x_0, y, z] = A[x_0, y, z]` (zero if `(x_0, y) not in S`).
   - All five lanes in column `x_0 - 1` carry `C[x_0, z - 1]`, and all five lanes in column `x_0 + 1` carry `C[x_0, z]`.
   - All ten lanes in columns `x_0 - 2` and `x_0 + 2` are **identically constant** (degree `0`).
2. **Exact `pi` adjacency:** `pi` maps `(x, y) -> (x', y') = (y, 2x + 3y mod 5)`. Fixing any output `chi` row `y'`, solve `2x + 3y = y' (mod 5)` for the three active columns:
   - Column `x_0` lands at `x' = y_0` where `3 y_0 = y' - 2 x_0 (mod 5)`.
   - Column `x_0 - 1` satisfies `3 y_- = y' - 2(x_0 - 1) = 3 y_0 + 2 (mod 5)`, so `y_- = y_0 - 1 = x' - 1 (mod 5)` (since `3 * (-1) = 2 mod 5`).
   - Column `x_0 + 1` satisfies `3 y_+ = 3 y_0 - 2 (mod 5)`, so `y_+ = y_0 + 1 = x' + 1 (mod 5)`.
   - The two identically constant columns `x_0 +/- 2` land at `x' +/- 2 (mod 5)`.
3. **Chi product collapse:** In row `y'`, every `chi` product `B[u+1, y', z] * B[u+2, y', z]` with `{u+1, u+2}` containing `x' - 2` or `x' + 2` has a constant factor and produces **0 nonlinear AND gates**. Only the two products `(x'-1, x')` and `(x', x'+1)` can be quadratic. Both multiply by `B[x', y', z] = rot(A[x_0, y_0, .], r_{x_0, y_0})[z]`:
   - If `(x_0, y_0) not in S`, `B[x', y', z]` is constant, so **all `320` bits in row `y'` cost `0` ANDs**.
   - If `(x_0, y_0) in S`, row `y'` yields at most `2 * |V_{y_0}|` quadratic products (`2 * 64 = 128` for a full witnessed lane, `2 * 32 = 64` for a 4-byte witness). Distinct lanes `(x_0, y_0) in S` map to distinct rows `y'`, so their monomials involve disjoint pairs with variables from `(x_0, y_0)` and are linearly independent whenever `|V| >= 2` bits (for all `k in {1,2,3,4}` full lanes in `col 0` or `col 1`, exact rank `= 128 * k`: `128, 256, 384, 512`; for 20 bytes in `col 0`, `2 * 160 = 320`; for all 5 lanes of `col 0` in raw `Keccak-f[1600]`, `640`).

## 3. Exhaustive 16 B and Two-Node `16 B + 16 B` Lane Classification

Because Ethereum Keccak-256 has rate `136 B = 17` lanes (`col 0` and `col 1` have 4 rate lanes each; `col 2, 3, 4` have 3 each), a 16-byte hash fits in 2 lanes and a 32-byte two-node hash (`left || right`) fits in 4 lanes. Exhaustive GF(2) rank evaluation across all `17` 1-lane, `136` 2-lane, `121` contiguous 16-byte, and `105` contiguous two-node `16 B + 16 B` lane-aligned placements gives:

| Witness family | Exhaustive count | Exact first-round AND spectrum (count) | Min / Max |
| --- | ---: | --- | ---: |
| 1-lane (8 B), all rate lanes `0..16` | 17 | `128` (17) | `128 / 128` |
| 2-lane (16 B), all `C(17,2)` pairs | 136 | `256` (21), `512` (12), `576` (45), `832` (4), `896` (33), `960` (21) | `256 / 960` |
| Contiguous 16 B (`o..o+15`, `o = 0..120`) | 121 | 58 distinct values; unique min `832` at `o=112`, max `1,047` at `o=60` | `832 / 1,047` |
| Two contiguous 16 B nodes (`(l1,l1+1)+(l2,l2+1)`) | 105 | `896` (6), `960` (12), `1,536` (30), `1,600` (57) | `896 / 1,600` |
| Single-column 32 B (`{0,5,10,15}`, `{1,6,11,16}`) | 2 | `512` (2) | `512 / 512` |

**Concrete Ethereum PQ tweakable-hash placements (`pkSeed` & `ADRS` fixed, compiled and oracle-checked 20/20 trials each against `eth_hash.auto.keccak`):**

| Layout (single-block Keccak-256) | Witness bytes | Exact R1 ANDs | Readout `m` | Total 24-rd ANDs | vs. `37,056` (PR #57) |
| --- | --- | ---: | ---: | ---: | ---: |
| `SPHINCS-` Yul #120 single-node `Th` | `[64..79]` | `960` | `128` | `36,288` | `-768` |
| Compact `pk16+adrs22` (FIPS 205) 1-node | `[38..53]` | `959` | `128` | `36,287` | `-769` |
| Compact `pk16+adrs32` 1-node | `[48..63]` | `896` | `128` | `36,224` | `-832` |
| Optimal contiguous 16 B (`o=112`) | `[112..127]` | `832` | `128` | `36,160` | `-896` |
| **Single-column 16 B (`{0,5}`)** | `[0..7]U[40..47]` | **`256`** | `128` | **`35,584`** | **`-1,472`** |
| Packed 2-node `[64..95]` (no zero pad) | `[64..95]` | `1,600` | `128` | `36,928` | `-128` |
| `SPHINCS-` Yul #120 padded 2-node `Th` | `[64..79]U[96..111]` | `1,536` | `128` | `36,864` | `-192` |
| Optimal contiguous 2-node `(1,2)+(6,7)` | `[8..23]U[48..63]` | `896` | `128` | `36,224` | `-832` |
| **Single-column 32 B (`{0,5,10,15}`)** | `[0..7]U[40..47]U[80..87]U[120..127]` | **`512`** | `128` (`256`) | **`35,840`** (`35,968`) | **`-1,216`** (`-1,088`) |
| `SPHINCS-` Yul #120 `digest` (`fp+ctr`) | `[64..79]U[124..127]` | `1,248` | `128` (`256`) | `36,576` (`36,704`) | `-480` (`-352`) |
| **Single-column 20 B `digest`** | `[0..7]U[40..47]U[80..83]` | **`320`** | `128` | **`35,648`** | **`-1,408`** |

**Why Yul #120's zero padding beats packed two-node hashing:** In `pq-evm-blueprints#120`, right-padding each 16-byte child to 32 bytes places `left` at lanes `(8,9)` (cols `3,4`) and `right` at lanes `(12,13)` (cols `2,3`), hitting only 3 columns `{2,3,4}` (rank `1,536`). Packing `[64..95]` occupies lanes `(8,9,10,11)` (cols `3,4,0,1`), saturating at `1,600`. Placing both contiguous 16-byte children in the **same two columns** `(1,2)+(6,7)` drops rank to `896`, and interleaving into a **single column** `{0,5,10,15}` (placing `pkSeed`/`ADRS` in the remaining 13 rate lanes = `104 B`, preserving full domain separation and 128-bit security) hits the exact **`512`-AND** floor.

## 4. Complete 316-Call `SPHINCS-` 3,204 B Circuit Audit (`pq-evm-blueprints#120`)

The credited 3,204 B `SPHINCS-` verifier (`n=16, h=13, d=1, k=10, a=16, z=16, w=16, l=32, T=335`) executes **316 Keccak-256 calls**:
- `1` `msg` (`128 B`, 1 perm; `R` at `[0..15]` witnessed -> R1 `960` for public `m` or `1,600` for witnessed `m`; `173`-bit readout: `md_0..9` = 160 b + `leaf` = 13 b).
- `155` single-node `Th` (`9` FORS leaves + `1` `sk9` + `145` WOTS+C chains; `96 B`, 1 perm, `T16` 128 b readout).
- `157` two-node `Th` (`144` FORS `up` + `13` Merkle `up`; `128 B`, 1 perm, `T16` 128 b readout).
- `1` `digest` (`128 B`, 1 perm; `fp[64..79]` + `ctr[124..127]`, R1 `1,248`; 128 b nibble readout).
- `1` `fp` (Yul #120: `64 + 10*32 = 384 B` -> **3 perms**, block-1 padded R1 `1,536`; packed `64 + 10*16 = 224 B` -> **2 perms**).
- `1` `wp` (Yul #120: `64 + 32*32 = 1,088 B = 8 * 136` **exact** -> `pad10*1` forces a **9th perm** (`+38,400` ANDs for zero payload bytes!), block-1 padded R1 `1,536`; packed `64 + 32*16 = 576 B` -> **5 perms**).

| `SPHINCS-` 3,204 B circuit architecture (all 316 Keccak calls) | Perms | Total ANDs / sig | Saved vs. naive | Reduction |
| --- | ---: | ---: | ---: | ---: |
| Full-permutation baseline (`326 * 38,400`) | 326 | `12,518,400` | `0` | `0.00%` |
| PR #57 256-bit readout baseline (`316*37,056 + 10*38,400`) | 326 | `12,093,696` | `424,704` | `3.39%` |
| Unmodified Yul #120 (exact R1 + readout, witnessed `m`) | 326 | `11,943,565` | `574,835` | `4.59%` |
| Unmodified Yul #120 (exact R1 + readout, public `m`) | 326 | `11,942,925` | `575,475` | `4.60%` |
| Contiguous-optimal `Th` (`832`/`896`) + packed `fp`/`wp` | 321 | `11,630,605` | `887,795` | `7.09%` |
| **Single-column lane-scheduled (`256`/`512`/`320`) + packed `fp`/`wp`** | **321** | **`11,479,533`** | **`1,038,867`** | **`8.30%`** |

Removing the `1,088 B` `pad10*1` cliff on `wp` (4 perms) and packing `fp` (1 perm) saves `192,000` ANDs; single-column alignment on the 314 single-block calls saves a further `271,392` ANDs over specialized Yul #120 (`463,392` combined; `1,038,867` over naive, or **`66.5M` ANDs saved per 64-sig EIP-8288 batch**).

## 5. Reproducibility & Limitations

All ranks, distributions, and the 24-round `XOR`-`AND` compiler (`160/160` bit-exact checks vs. `eth_hash.auto.keccak`, FIPS 202 `RHO`/`RC`) run in `< 3 s` in Python 3. **Limitations:** Non-formal Cost Model A note (no Lean 4.36 proof); rounds 2..23 use `1,600` AND/round (`Goal10` open); `m`-bit readouts cite open PR #165; single-column lane scheduling requires protocol-level input-layout agreement; wall-clock prover time and EVM gas are outside Cost Model A.
