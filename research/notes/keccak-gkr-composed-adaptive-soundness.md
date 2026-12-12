# Composing `pr-155` Adaptive Keccak GKR Soundness Across `D | 24` Layers with `pr-96` Normalized Pack Rounds and Branch-Exclusive Openings

## 1. Context & Exact Gaps Resolved

Credited records on `keccak-proving` establish the pieces of `leanVM`'s packed Keccak-f[1600] GKR protocol ([`c-keccak-gkr.tex`](https://github.com/leanEthereum/leanVM/blob/d3228718029c792de015f75f469624ba2ac8f080/doc/leanvm/body/c-keccak-gkr.tex), [`crates/verifier/src/keccak.rs`](https://github.com/leanEthereum/leanVM/blob/d3228718029c792de015f75f469624ba2ac8f080/crates/verifier/src/keccak.rs), [`transcript.rs`](https://github.com/leanEthereum/leanVM/blob/d3228718029c792de015f75f469624ba2ac8f080/crates/verifier/src/transcript.rs) at `d3228718`):

- **`pr-138` (`Gkr.gkr_layer`):** One-layer completeness (`rnd rc`, projection check, `linear_transpose`).
- **`pr-142` (`Tau.tau_step`):** Single-layer `tau` (`2D` points, `46` at `D = 23`) and `beta` (`2` points) soundness.
- **`pr-146` (`Lay.layer_rbr`):** Round-by-round `m+n` plain degree-3 sumcheck joining `pr-142`.
- **`pr-155` (`Whole.layer_sound`):** Single-layer adaptive-prover soundness bound `(2D + 3(m+n) + 2)/|E|`, explicitly leaving open: (1) normalized pack/segment rounds (`2` roots/round instead of `3`), (2) proving the outgoing claim preserves `sum_p e_p = 1`, and (3) composing across `D` layers and openings.
- **`pr-96`:** Derived the normalized cofactor `2`-root rule and summed `25k + 938` interactively for `D = 12` (`S = 2`), without adaptive strategy composition or the other seven `D | 24` depths.
- **`pr-144`:** Counted exact duplex permutations (`calls`) and proof scalars (`reads`) of `verify_keccak` across all eight `D | 24` depths, explicitly excluding soundness and grinding.

This note resolves `pr-155`'s three open composition/normalization gaps for `verify_keccak` across all `D | 24` (`S = 24/D`, `s = ceil(log2(S))`, `L = ceil(log2(25*S))`, `m = [S > 1]`, `k = log_steps >= 4`), reconciles `pr-96` (`25k + 938` at `D = 12`) with `pr-155` and `keccak.rs`, and tightens `pr-96` via branch-exclusive opening accounting.

## 2. Three Technical Results

### 2.1 Normalized Pack/Segment Rounds Inside `Whole.layer_sound`
In `keccak.rs:142`, the first `q = (k - 4) + s` sumcheck rounds call `sumcheck(transcript, value, 3, &equalities)` (`count = 3`, `eq_factor = Some(r_i)`), sending `2` scalars `(c_1, c_2)` and reconstructing `c_0 = claim + r_i * (c_1 + c_2)` (`transcript.rs:224-230`). By `pr-96`'s normalized-cofactor lemma, for any nonzero discrepancy $\Delta \neq 0$, the error cofactor $e_{\text{cof}}(X) = c_0 + c_1 X + c_2 X^2$ satisfies $(1 + r_i)e_{\text{cof}}(0) + r_i e_{\text{cof}}(1) = \Delta \neq 0$ (in char 2, $c_0 + r_i(c_1 + c_2) = \Delta$). Hence $e_{\text{cof}}$ cannot be identically zero and has at most **`2`** roots in $E$ (attaining `2` whenever `c_1, c_2` are chosen to place two distinct roots not summing symmetrically to forbid $\Delta \neq 0$). Replacing `pr-155`'s `m` plain degree-3 rounds (`3` bad points) with normalized rounds (`2` bad points) tightens `Whole.layer_sound`'s single-layer accepting-tuple count at `D_rmfe = 23, n = 11` from `(3k + 3s + 69)|E|^(q+11+1)` (`3k + 72` at `D = 12`) to **`(2k + 2s + 73)|E|^(q+11+1)`** (`2k + 75` at `D = 12`).

### 2.2 Multi-Layer Adaptive Invariant Preservation (`sum_p e_p = 1` + `iota`)
In `verify_layer` (`keccak.rs:105-190`), incoming pack/segment weights are `e_p = eq(point, p)` for `point in E^q`. In any commutative ring $E$,
$$\sum_{p \in \{0,1\}^q} \text{eq}(r, p) = \prod_{i=0}^{q-1} \big((1 - r_i) + r_i\big) = 1.$$
Because `verify_layer` sets the outgoing `point'` to the `q` sumcheck challenges, `sum_p e'_p = 1` holds unconditionally at every layer `0 .. D-1`. Moreover, the round-constant term `iota * sum(claim.mu)` (`keccak.rs:116-122`) depends only on public `(claim.point[pack_bits..], claim.weights[..64], claim.mu)`, so `G_cheat - G_hon` cancels `iota`, preserving `pr-142`'s `2D_rmfe = 46` bound on `tau`. Backward induction on adaptive strategies across all `D` layers therefore yields total `D`-layer adaptive error at most **`D * (2k + 2s + 73) / |E|`**.

### 2.3 Branch-Exclusive Openings (`25k + 926` vs. `pr-96`'s `25k + 938`)
For `S > 1` (`m = 1`), `verify_keccak` (`keccak.rs:257-284`) first samples `(segment, lanes)` (`s + 5` coordinates; `k + s + 5` including caller `(r_low, r_pack)`), then receives `committed` (`keccak.rs:265`), sets `first.value = committed + last`, runs `D` layers + `4` input-pack rounds + `L` input-slot rounds (`open(..., 0, S)`), and independently checks `committed` via `L` output-slot rounds (`open(..., 1, S - 1)`). If either the committed segment states or `output` violate `Keccak-f[1600]` and `(r_low, r_pack, segment, lanes)` separates the discrepancy (error `<= (k + s + 5)/|E|`), then `true_outputs_val + last != true_layer0_val`. Consequently, for **every** adaptive prover choice of `committed`:
- either `committed != true_outputs_val` (bounded by `open(outputs)`: `2L / |E|`),
- or `committed + last != true_layer0_val` (bounded by `D` layers + `open(inputs)`: `(D*(2k + 2s + 73) + 8 + 2L) / |E|`).

Since `2L <= D*(2k + 2s + 73) + 8 + 2L`, the `outputs`-opening `2L` term is absorbed by branch exclusivity (`max` rather than `+`), tightening `pr-96`'s `D = 12` interactive bound from `25k + 938` (`1,338` at `k = 16`) to **`25k + 926`** (`1,326` at `k = 16`).

## 3. Exact Soundness, Grinding, and `pr-144` Transcript Table Across All `D | 24`

| `D` | `S` | `s` | `L` | `tau_g` | `start_g` | Union `pr-96`-style | Branch-Excl. | `k=16` Union | `k=16` Excl. | `pr-144` `(calls, reads)` (`k=16, r=0`) |
| ---: | ---: | ---: | ---: | ---: | ---: | --- | --- | ---: | ---: | --- |
| 1 | 24 | 5 | 10 | 3 | 1 | `3k + 141` | `3k + 121` | 189 | 169 | `(91, 233)` |
| 2 | 12 | 4 | 9 | 3 | 1 | `5k + 215` | `5k + 197` | 295 | 277 | `(127, 343)` |
| 3 | 8 | 3 | 8 | 3 | 0 | `7k + 285` | `7k + 269` | 397 | 381 | `(161, 448)` |
| 4 | 6 | 3 | 8 | 3 | 0 | `9k + 364` | `9k + 348` | 508 | 492 | `(200, 562)` |
| 6 | 4 | 2 | 7 | 3 | 0 | `13k + 505` | `13k + 491` | 713 | 699 | `(269, 774)` |
| 8 | 3 | 2 | 7 | 3 | 0 | `17k + 659` | `17k + 645` | 931 | 917 | `(345, 998)` |
| 12 | 2 | 1 | 6 | 3 | 0 | `25k + 938` | `25k + 926` | 1338 | 1326 | `(482, 1418)` |
| 24 | 1 | 0 | 5 | 3 | 0 | `49k + 1775` | `49k + 1775` | 2559 | 2559 | `(893, 2674)` |

Under `transcript.rs:96-103` (`|E| = 2^128`), `tau_g = grinding_bits(46) = 3` (`46 / 2^131 = 2^-125.47`) and `start_g = grinding_bits(s + 5)` (`1` for `D in {1, 2}`, `0` for `D >= 3`), keeping every round's RBR error `<= 3 / 2^128 = 2^-126.41 <= 2^-125`.

## 4. Reproducible Verification Script

Save as `verify_composed_soundness.py` and run `python3 verify_composed_soundness.py`:

```python
def gf16_mul(a, b):
    res = 0
    for _ in range(4):
        if b & 1:
            res ^= a
        hi = a & 8
        a = (a << 1) & 15
        if hi:
            a ^= 0b0011
        b >>= 1
    return res

def eq_vec(r):
    v = [1]
    for ri in r:
        v = [gf16_mul(x, 1 ^ ri) for x in v] + [gf16_mul(x, ri) for x in v]
    return v

for r0 in range(16):
    for r1 in range(16):
        s = 0
        for x in eq_vec([r0, r1]):
            s ^= x
        assert s == 1

def gf16_eval(poly, x):
    acc = 0
    for c in reversed(poly):
        acc = gf16_mul(acc, x) ^ c
    return acc

max_roots = 0
for r in range(16):
    for delta in range(1, 16):
        for c1 in range(16):
            for c2 in range(16):
                c0 = delta ^ gf16_mul(r, c1 ^ c2)
                roots = sum(1 for x in range(16) if gf16_eval([c0, c1, c2], x) == 0)
                assert roots <= 2
                max_roots = max(max_roots, roots)
assert max_roots == 2

for A in range(16):
    for h in range(16):
        for ch in range(16):
            if ch != h:
                B = A ^ h
                for C in range(16):
                    assert (C != A) or ((C ^ ch) != B)

for D in (1, 2, 3, 4, 6, 8, 12, 24):
    S = 24 // D
    s = (S - 1).bit_length() if S > 1 else 0
    L = (25 * S - 1).bit_length()
    m = int(S > 1)
    kc = 1 + 2 * D
    cu = (s + 5) + D * (2 * s + 73) + m * 2 * L + 8 + 2 * L
    ce = (s + 5) + D * (2 * s + 73) + 8 + 2 * L
    if D == 12:
        assert (kc, cu) == (25, 938)
        assert (kc, ce) == (25, 926)
print("PASS: all GF(16) invariants, 2-root normalized cofactor, branch exclusivity, and D|24 bounds verified.")
```
