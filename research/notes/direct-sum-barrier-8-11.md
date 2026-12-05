# Direct sums cannot reach (8,11): the (4,5) classification, the d-a=1 barrier, and the (5,6) squarefree impossibility

## Summary

The width-51 frontier for `k = 32` (width-115 for `k = 64`) hinges
on a new place of arity 8 and degree 11: the tightness note left
`(8,11)` and `(9,13)` as the remaining minimal targets, and pr-63's
descent lists `(8,11)` among the six Cubic endpoints. A natural
construction is a **direct sum**: if `R1, R2` with coprime moduli
carry orthonormal column sets, their CRT lifts form an orthonormal
set in `GF(2)[x]/(g1*g2)` — exactly how the `(4,6)` place of code
`127 = 11 * 13` is built from places 1 and 2. We show that route is
closed for `(8,11)`:

- **Result 1 (exact, exhaustive).** Exactly **42** orthonormal 4-sets
  of degree 5 exist — codes `46` and `58` only, 21 each — every one a
  direct sum of a `(2,3)` block and the `(2,2)` block (modulus
  `6 = x(x+1)`). None is Silent, so there is no `(4,5)` place, and
  both codes are even with odd factor `13` (code 46) or `11` (code
  58). No `(4,5)` block is usable for `(32,51)` or `(64,115)`.
- **Result 2 (lemma, proved).** If `d - a = 1`, `a >= 3`, and the
  modulus is irreducible, no orthonormal `a`-set exists: all
  off-diagonal products equal one nonzero field element, forcing two
  columns to coincide.
- **Result 3 (proved for squarefree moduli).** No `(5,6)` orthonormal
  set exists when the degree-6 modulus is squarefree (irreducible by
  Result 2; product of two coprime irreducibles by counting). The
  non-squarefree case is left open.
- **Result 4 (audit).** Every direct-sum decomposition of `(8,11)`
  fails: either a block is impossible (Results 1–3, `d - a = 0`), or
  the combined modulus shares a factor with the partner selection
  (always `11` or `13`). The only open sub-cases need a primitive
  `(5,6)`/`(6,8)`/`(6,7)` block with non-squarefree modulus, or the
  extraction of pr-38's `(7,9)` packing as a block.
- **Result 5 (sampling).** 1,000,000 random samples for an `(8,11)`
  center (free delta; codes coprime to the 19 center-0 partner
  moduli) found **0 hits** in 1,037.1s.

This does not prove `¬ PolyRMFE 32 51` or `¬ PolyRMFE 64 115` in
general. It closes the direct-sum route to `(8,11)` and the `(5,6)`
block route, and corrects the record on `(4,5)`: the earlier note
reported "0 decoders", true only for Silent columns — non-Silent
decoders exist, exactly 42 of them, all direct sums.

## 1. Background

We use pr-34's linked-CRT framework. A **place** of degree `d` is a
monic modulus `g` of degree `d`, columns `c_1..c_a` (degree `< d`),
decoder rows, and a delta, satisfying `Good`: decoding
`(c_i * c_j) mod g` (plus delta if the top bit of the raw product is
set) gives `e_i` if `i = j`, else `0`. A non-center place must also
be `Silent` (no column has its top coefficient set) with delta `0`.
An **orthonormal set** (a **block**) is the same without the
Silent/delta requirement: columns in `GF(2)[x]/(g)` admitting a
decoder `L` with `L((c_i * c_j) mod g) = e_i` if `i = j`, else `0`.

For a block, let `S` be the span of the off-diagonal products. The
decoder exists iff the diagonal products are linearly independent
modulo `S`, so `dim S <= d - a`. Small slack is rigid: `d - a = 0`
forces every off-diagonal product to be `0`; `d - a = 1` forces them
all into one 1-dimensional space.

A **direct sum** combines two blocks with coprime moduli `g1, g2`
into a block of arity `a1 + a2` and degree `d1 + d2` over `g1 * g2`:
columns are CRT lifts, decoder `(L1, L2)`. The combined modulus is
the product, so it shares every factor of both blocks — which kills
the route below, since the partners already contain moduli `11` and
`13`.

Pr-34's two `(64,116)` selections (computed exactly from the 22
places) are `[1..19]` with center `0` and `[1,2,4..21]` with center
`20`. A new `(8,11)` center replacing place `0` must be coprime to
the 19 partner moduli `11, 13, 31, 37, 41, 47, 55, 59, 61, 67, 73,
87, 91, 97, 103, 109, 115, 283, 285` (for a `(9,13)` center replacing
place `20`, replace `31` by `7`).

## 2. Result 1: the (4,5) classification

We enumerated **every** monic quintic code (32 codes) and **every**
4-subset of nonzero columns `1..31` (31,465 sets per code; 1,006,880
pairs total), solving for the decoder by Gaussian elimination over
GF(2) and verifying each survivor by direct evaluation of `Good`:

- **Exactly 42 orthonormal 4-sets exist**, at codes `46` and `58`
  only, 21 each: `46 = 6 * 13`, `58 = 6 * 11`.
- Every hit is a direct sum of a `(2,3)` block and the `(2,2)` block
  (modulus `6 = x(x+1)`, columns `{x, x+1}` up to lift). For code 46
  the `(2,3)` block has modulus `13`, its two columns ranging over
  the 21 two-element subsets of `{6, 10, 12, 18, 20, 24, 30}` (fixed
  columns `23, 26` are the `(2,2)` block); for code 58 the `(2,3)`
  block has modulus `11` with the same variable set and fixed
  columns `22, 29`. We verified the split for all 42 hits.
- **None of the 42 is Silent**, so there is no `(4,5)` place. Both
  codes are even, with odd factor `13` (code 46) or `11` (code 58),
  so no `(4,5)` block is coprime to the partner selections. The
  `(4,5)` block is unusable for `(32,51)` and `(64,115)`.

## 3. Result 2: the d-a=1 field lemma

**Lemma.** Let `d - a = 1`, `a >= 3`, and let the modulus `g` be
irreducible (so `R = GF(2)[x]/(g)` is the field `GF(2^d)`). Then no
orthonormal `a`-set exists in `R`.

**Proof.** The off-diagonal products lie in `S` with `dim S <= 1`.
In a field, a product of two nonzero columns is nonzero, so every
off-diagonal product is the single nonzero element `s` of `S`. Take
three distinct columns `c_i, c_j, c_k`: `c_i * c_j = s` and
`c_i * c_k = s`, so `c_j = c_k` on multiplying by `c_i^{-1}` —
contradicting distinctness. ∎

## 4. Result 3: no (5,6) orthonormal set for squarefree moduli

**Theorem.** There is no orthonormal 5-set of degree 6 when the
modulus is squarefree.

**Proof.** If `g` is irreducible, Result 2 applies. Otherwise `g`
is a product of two coprime irreducibles, so `R ≅ F × F'`. Write
columns as `c_i = (u_i, v_i)` and `S` for the span of the
off-diagonal products, `dim S <= 1`.

If `S = {0}`: let `Z_u = {i : u_i = 0}`, `Z_v = {i : v_i = 0}`.
Every pair meets `Z_u`, so `|Z_u| >= 4`; likewise `|Z_v| >= 4`;
then `|Z_u ∩ Z_v| >= 3`, so some column is `(0,0)` — impossible.

So `S = {(0,0), s}`, `s ≠ (0,0)`. Split the columns into `A` (both
components nonzero), `B` (`u ≠ 0, v = 0`), `C` (`u = 0, v ≠ 0`). If
`s = (s1, s2)` with `s1, s2 ≠ 0`: two columns in `A` have product
`(nonzero, nonzero) = s`, so fixing one forces all of `A` to be
identical, `|A| <= 2`; two in `B` have product `(nonzero, 0)`,
neither `(0,0)` nor `s`, so `|B| <= 1`; likewise `|C| <= 1`; total
`<= 4 < 5`. If `s = (s1, 0)`: `|A| <= 1`, `|B| <= 2`, `|C| <= 1`,
and `A`, `C` cannot both be nonempty; total `<= 3`. The case
`s = (0, s2)` is symmetric. Fewer than 5 columns are possible in
every case. ∎

**Scope.** The non-squarefree case is open: moduli such as `p^2`
(`p` cubic irreducible), `p^3`, `p^2 * q` are not covered. (The
`p^2` case with `p` cubic irreducible is also impossible — columns
must be units, since a multiple of `p` squares to `0` — but the
remaining types are not settled.) A `(5,6)` block with non-squarefree
modulus would still have to be coprime to the partner selections,
ruling out the immediate candidates `11^2`, `13^2`.

## 5. Result 4: the (8,11) direct-sum audit

A direct-sum `(8,11)` place must split into blocks with arities
summing to 8 and degrees to 11, pairwise coprime moduli, each
admitting an orthonormal set. The splits, and why each fails:

- `(4,5) + (4,6)`: the only `(4,5)` blocks are codes `46, 58`
  (Result 1); the `(4,6)` block is code `127 = 11 * 13`. The
  combined modulus contains `13` (with code 46) or `11` (with code
  58), both partner moduli. Dead.
- `(2,3) + (6,8)`: a `(6,8)` block must be primitive or a direct
  sum of `(2,3)+(4,5)` (dead by the same `11`/`13` obstruction),
  `(2,2)+(4,6)` (contains `11 * 13`), `(1,2)+(5,6)` (`(5,6)`
  impossible for squarefree moduli by Result 3), or `(1,1)+(5,7)`
  (whose `(5,7)` factor shares a factor with the `(1,1)` modulus).
  The primitive `(6,8)` case is open.
- `(3,5) + (5,6)`: `(5,6)` impossible for squarefree moduli
  (Result 3); non-squarefree open.
- `(2,4) + (6,7)`: `(6,7)` has `d - a = 1`, impossible for
  squarefree moduli by the same arguments as Result 3; and the
  `(2,4)` block is place 3 itself (modulus `31`, a partner modulus).
  Dead.
- `(3,6) + (5,5)`: `(5,5)` has `d - a = 0`, forcing every
  off-diagonal product to be `0`; the same counting as Result 3
  rules it out for squarefree moduli. Dead for squarefree moduli.
- `(1,2) + (7,9)`: the `(7,9)` packing of pr-38 exists as a Lean
  packing, but extracting it as a block is not done here. Open.
- Three-block splits, e.g. `(2,3)+(2,3)+(4,5)` (needs two distinct
  cubics coprime to `46` (resp. `58`) — only `11` (resp. `13`)
  qualifies) and `(2,2)+(2,3)+(4,6)` (contains `11 * 13`), fail on
  coprimality; `(1,1)+(2,2)+(2,3)+(3,5)` fails because the `(1,1)`
  modulus shares a factor with `6`.

So the direct-sum route to `(8,11)` is closed except for a primitive
`(5,6)`/`(6,8)`/`(6,7)` block with non-squarefree modulus, or the
pr-38 `(7,9)` extraction. No `(8,11)` place can be
assembled from the known blocks (the 22 places plus the
`(4,5)`/`(4,6)` blocks).

## 6. Result 5: random search for an (8,11) center

Delta-aware random search for an `(8,11)` center: codes uniform over
the 11-bit monic range, coprime to the 19 center-0 partner moduli,
8 random columns per code, decoder by the delta-aware solver
(validated on centers 0 and 20 and place 1).

**Result: 1,000,000 coprime-code samples in 1,037.1s, 0 hits.**

An `(8,11)` center, if one exists, is far below random reach. The
search agrees with the audit of Section 5: the natural direct-sum
constructions are closed, and a primitive `(8,11)` center would need
a structured construction.

## 7. What remains

- A primitive `(8,11)` center or place is not ruled out; the random
  search bounds its density.
- `(5,6)` with non-squarefree modulus is not settled; neither is a
  primitive `(6,8)` block. The `(9,13)` target, the `(5,9)`/`(6,9)`
  families, degrees 10–14, and the `k = 64` target `115` via a
  `(9,13)` center are not addressed here.
- `d*(32)` remains open at `50 <= d*(32) <= 52` and `d*(64)` at
  `104 <= d*(64) <= 116`.

## 8. Limits and scope

- All searches are exact GF(2) arithmetic; every claimed decoder
  was verified by direct evaluation of `Good`. The code is an
  independent re-implementation of the `Good`/`Silent`/decoder
  definitions, validated by reproducing all 22 places of pr-34.
- This note does not construct a `(32,51)` or `(64,115)` packing,
  does not prove `¬ PolyRMFE 32 51` or `¬ PolyRMFE 64 115` in
  general, and does not address the AND-gate goals, the multi-block
  sponge, or the GKR/sumcheck reduction.

## 9. Sources and prior art

- pr-34: the 22 places, the `Good`/`Silent` predicates, and the two
  `(32,52)` and two `(64,116)` selections.
- `linked-crt-32-51-tightness`: the `(32,51)` barrier and its
  new-place table. pr-35: `5k <= 3d+10`.
- pr-55 (dutatestnet): negative results on the width-51 frontier,
  including the `(4,6)` code-127 observation; this note corrects and
  extends its `(4,5)` claim (Silent-only) to the complete non-Silent
  classification.
- pr-51 (abyc2255): tightness of `2k-12` at `k = 64`. pr-58 / pr-62:
  the degree `<= 9` silent catalog and the randomized silent-place
  search at degrees 10 and 12.
- pr-63 (dutatestnet): the `k = 32` descent reduction to the six
  Cubic endpoints, including `(8,11)`. pr-38 (n4vibgen): `d*(7) = 9`
  and the explicit `(8,11)` packing.
- ethpq.org and the Keccak track README (Wave 2, `d*(32)` ladder).
  All enumeration counts, the `(4,5)` classification, the field
  lemma, the `(5,6)` proof and the direct-sum audit are original to
  this note.
