# The 2k-12 linked-CRT packing is tight at k=64: the (0,20) coprimality obstruction to width 112


## Summary

The linked-CRT polynomial packing of pr-34 achieves width `2k-12` for
`30 <= k <= 64` (in particular `PolyRMFE 64 116`). We show that, within
pr-34's 22-place linked-CRT framework, every width below 116 for `k = 64`
is impossible, and we pinpoint the exact obstruction. The arithmetic
alone permits 112: an exhaustive subset-sum over the 22 places shows
the unconstrained minimum degree for arity 64 is 112, attained by
exactly 129 subsets. But every one of those 129 subsets contains both
place 0 and place 20, and the two place polynomials share a common
factor of degree 10 over GF(2), hence are not coprime. The CRT
linkage requires pairwise coprime moduli (pr-34's `allPairs` Bezout
check), so no valid selection can contain both. With the linkage
constraints enforced, the minimum degree for arity 64 is 116, attained
by exactly the two selections pr-34 uses. The 2k-12 bound is therefore
tight for this place set at `k = 64`. Any width-115 (or lower) packing
for `k = 64` must either introduce a new place meeting the parameters
tabulated in Section 4, or abandon the linked-CRT framework. This does
not prove `¬ PolyRMFE 64 115` in general; it proves tightness of the
pr-34 construction and gives the precise search target for breaking it.

This note is the `k = 64` analogue of pr-50, which proved the same
tightness at `k = 32` (unconstrained minimum 51, 56 subsets, constrained
minimum 52). The obstruction is the same pair of places, but the gap is
wider here (4, not 1) and the minimal family is larger (129 selections,
not 56).


## 1. Background

The Keccak track's Wave 2 goal asks for the sharp optimal RMFE width
`d*(64)`. After pr-34 (which beat leanVM issue 721's `(32,53)` with a
`2k-12` family, giving `PolyRMFE 32 52` and `PolyRMFE 64 116`), the
remaining question for `k = 64` is whether width 115 or below is
attainable, or whether `d*(64) = 116`. The track README lists beating
`2k-12` at `k = 64` (a verified `PolyRMFE 64 d` for `d <= 115`) as the
open upper-bound rung.

pr-34's construction (`LinkedRange`, namespace
`B_0cfb0ec2541b1d08cf4d9a01dca19b89f7eb7e55afd4e9173cacdcb47d19bd50`)
selects, for each `k`, a subset of 22 fixed "places". Each place `i`
contributes an arity `m(i)` (its number of columns) and a degree
`(t i).degree` (the degree of its modulus polynomial `g(i)`). A
selection is valid when the arities sum to `k`, the degrees sum to the
target width, a designated center (place 0 or place 20) is present,
only the center may be place 0 or 20, and every pair is "separate"
(pr-34's `separate`, which excludes exactly the pairs `(0,20)`,
`(0,21)`, `(3,20)`). The `separate` predicate encodes the pairs for
which pr-34's `allPairs` Bezout check succeeds; a pair fails it
exactly when the two place polynomials are not coprime, breaking the
CRT linkage.

The 22 places and their `(arity, degree)` pairs are:

| place | arity | degree | place | arity | degree |
|---|---|---|---|---|---|
| 0 | 8 | 12 | 11 | 3 | 6 |
| 1 | 2 | 3 | 12 | 3 | 6 |
| 2 | 2 | 3 | 13 | 3 | 6 |
| 3 | 2 | 4 | 14 | 3 | 6 |
| 4 | 3 | 5 | 15 | 3 | 6 |
| 5 | 3 | 5 | 16 | 3 | 6 |
| 6 | 3 | 5 | 17 | 3 | 6 |
| 7 | 3 | 5 | 18 | 4 | 8 |
| 8 | 3 | 5 | 19 | 4 | 8 |
| 9 | 3 | 5 | 20 | 9 | 14 |
| 10 | 3 | 6 | 21 | 1 | 2 |


## 2. Result 1: width 112 is arithmetically reachable, but only with places 0 and 20 together

Exhaustive subset-sum over the 22 places (exact integer arithmetic,
all 2^22 subsets) gives the unconstrained minimum total degree for
each arity. For arity 64 the unconstrained minimum is **112**, not
116. It is attained by exactly **129** subsets. Every one of those
129 subsets contains **both place 0 and place 20**. No subset of the
22 places sums to arity 64 and degree 112 without using both of them.

Concretely, the 129 subsets fall into four families (up to the
interchangeable `(3,5)` places 4-9, `(3,6)` places 10-17, and `(4,8)`
places 18-19):

- `{0,1,2,20}` plus six `(3,5)` places, seven `(3,6)` places, and one
  `(4,8)` place: 16 selections.
- `{0,1,2,3,20}` plus six `(3,5)` places, five `(3,6)` places, and
  both `(4,8)` places: 56 selections.
- `{0,1,2,3,20,21}` plus six `(3,5)` places, six `(3,6)` places, and
  one `(4,8)` place: 56 selections.
- `{0,1,2,20,21}` plus six `(3,5)` places and all eight `(3,6)`
  places: 1 selection.

In every case places 0 and 20 are both present. The two most efficient
places by degree-per-arity are place 0 (`12/8 = 1.5`) and place 20
(`14/9 ≈ 1.556`); reaching degree 112 at arity 64 requires both of
them. (For comparison, at `k = 32` the same two places force the
arithmetic minimum 51; here the gap they force is four degrees, not
one.)


## 3. Result 2: places 0 and 20 are not coprime (shared degree-10 factor)

The place polynomials are `g(i) = atom((t i).code)`, where `atom(x)`
is the GF(2) polynomial whose coefficients are the bits of `x`. For
place 0 the code is 6342; for place 20 it is 28086. Writing
polynomials by their exponent sets:

- `g(0) = x^12 + x^11 + x^7 + x^6 + x^2 + x` (exponents
  `{1,2,6,7,11,12}`, degree 12).
- `g(20) = x^14 + x^13 + x^11 + x^10 + x^8 + x^7 + x^5 + x^4 + x^2
  + x` (exponents `{1,2,4,5,7,8,10,11,13,14}`, degree 14).

Their greatest common divisor over GF(2), computed by the Euclidean
algorithm and verified by exact division, is

- `gcd(g(0), g(20)) = x^10 + x^8 + x^7 + x^4 + x^3 + x` (exponents
  `{1,3,4,7,8,10}`, degree 10).

The division is exact in both cases: `g(0) / gcd` has exponents
`{0,1,2}` (degree 2) and `g(20) / gcd` has exponents `{0,1,2,3,4}`
(degree 4), the two quotients are coprime, and multiplying back
reconstructs both polynomials. So `g(0)` and `g(20)` share a
nontrivial common factor of degree 10; they are not coprime.

Consequently the CRT linkage, which requires pairwise coprime moduli
and is certified in pr-34 by the `allPairs` Bezout check, cannot
contain both place 0 and place 20. This is exactly why pr-34's
`separate` predicate excludes the pair `(0,20)`: the Bezout identity
fails for it. The exclusion is not an artifact of the search; it is
forced by the shared factor.

For completeness, the only non-coprime pairs among the 22 places are
exactly `(0,20)`, `(0,21)`, and `(3,20)` — precisely the three pairs
pr-34's `separate` predicate excludes. So the pairwise-coprime
requirement and the `separate` predicate coincide on this place set,
and the linkage constraint used in the next section is exactly pr-34's.


## 4. Result 3: tightness, and what a new place must satisfy

Enforcing the linkage constraints (a center in `{0, 20}`, only the
center may be 0 or 20, and all pairs separate), the minimum degree
for arity 64 is **116**, attained by exactly two subsets: the center-0
selection `(0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19)` and
the center-20 selection
`(1,2,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21)`. These are
precisely the two selections pr-34 uses. Hence no `(64,115)` — and no
`(64,d)` for any `d <= 115` — packing exists within pr-34's
linked-CRT framework, and the `2k-12` bound is tight for its 22-place
set at `k = 64`.

For a new place to break the barrier, suppose a 23rd place with
`(arity, degree) = (a, d)` is added, assumed coprime to the places it
links with and Silent with delta 0 (so it can join as a non-center
place). Then a constrained `(64,115)` selection becomes possible
exactly for the following `(a, d)` (the minimal ones in each arity;
larger `d` at the same `a` also works up to the listed bound, and
smaller `d` works even better):

| arity `a` | degree `d` giving width 115 (and better) |
|---|---|
| 1 | `d = 1` |
| 2 | `d = 2, 3` |
| 3 | `d = 3, 4, 5` |
| 4 | `d = 4, 5, 6, 7` |
| 5 | `d = 5, 6, 7, 8, 9` |
| 6 | `d = 6, 7, 8, 9, 10, 11` |
| 7 | `d = 7, 8, 9, 10, 11, 12, 13` |
| 8 | `d = 8, 9, 10, 11, 12, 13, 14, 15` |
| 9 | `d = 9, 10, 11, 12, 13, 14, 15, 16, 17` |
| 10 | `d = 10, 11, 12, 13, 14, 15, 16, 17, 18, 19` |

In general a new place can break the barrier only when `d < 2a`
(degree less than twice the arity). The smallest such targets are
already ruled out by exhaustive `Good`-place search (Silent, delta 0,
projection solved by GF(2) Gaussian elimination and verified by the
exact `Good` check):

- `(a,1)` for any `a`: impossible — Silence forces every column to 0,
  which fails the diagonal projection identity.
- `(2,2)`: no `Good` place exists.
- `(2,3)`: 48 `Good` places exist, but every one shares a factor
  with an existing place code; none is coprime to both centers.
- `(3,3)` and `(3,4)` and `(4,4)`: no `Good` place exists.
- `(3,5)`: 5,916 `Good` places exist, but none has a fresh code that
  can join an arity-61 best linked selection (16 selections of degree
  110, 8 with center 0 and 8 with center 20); the only `(3,5)` codes
  coprime to both centers are the already-present code 37.

The most concrete remaining minimal targets are therefore an `(8,11)`
place (improving on place 0's `(8,12)`) or a `(9,13)` place (improving
on place 20's `(9,14)`). Any such place must additionally satisfy
pr-34's `Good` predicate and be coprime to every place it is linked
with; those are the hard requirements, and finding such a place is the
remaining open search problem. Note the table assumes the new place is
coprime and Silent; if it is not, it cannot be used in the linkage
regardless of its `(a, d)`.


## 5. Limits and scope

- This note proves tightness of pr-34's linked-CRT construction for
  its 22-place set at `k = 64`. It does **not** prove
  `¬ PolyRMFE 64 115` in general; a `(64,115)` packing might exist
  outside this framework (different places, a different linkage, or a
  non-CRT construction).
- It does not construct a `(64,115)` packing and does not settle
  `d*(64)`.
- The subset-sum and GCD computations are exact (integer arithmetic
  over the 22 places; Euclidean algorithm over GF(2) polynomials) and
  are reproducible from the place table in Section 1 and the codes
  6342 and 28086 in pr-34's `LinkedRange.places`. No probabilistic or
  heuristic search is involved; the subset enumeration covers all
  2^22 subsets and the GCD is verified by exact division and
  reconstruction.
- The conclusion is scoped to the linked-CRT framework of pr-34. It
  does not address the AND-gate goals, the multi-block sponge, or the
  GKR/sumcheck reduction.
- The new-place non-existence claims are exhaustive over the stated
  `(a,d)` and column ranges, with the projection solved exactly and
  verified by the `Good` check. Larger `(a,d)` targets were not
  exhaustively searched; they remain open.


## 6. Sources and prior art

- pr-34 (`linked-polynomial-packing-width-family`, namespace
  `B_0cfb0ec2541b1d08cf4d9a01dca19b89f7eb7e55afd4e9173cacdcb47d19bd50`):
  the `2k-12` linked-CRT construction, the 22 places, the `Good` /
  `separate` / `allPairs` / `checked` predicates, and the two
  `(64,116)` selections used here.
- pr-50 (`linked-crt-32-51-tightness`, merged 2026-12-05): the `k = 32`
  analogue of this note. It proved the `2k-12` packing tight at
  `k = 32` (unconstrained minimum 51 over 56 subsets, constrained
  minimum 52) by the same method — exhaustive subset-sum plus an exact
  GF(2) GCD. This note extends that method and its conclusion to
  `k = 64`, the largest Ethereum Keccak-GKR pack size, where the gap
  is four degrees rather than one and the minimal family has 129
  selections rather than 56. The `k = 64` computation, the four-family
  classification, the arity-61 selection analysis, and the `(3,5)`
  fresh-code check are original to this note.
- pr-35 (`compact-unrestricted-width-bound`): the `5k <= 3d+10`
  lower bound framing the `d*(k)` gap, which this note narrows at the
  construction level for `k = 64`.
- pr-7 (`crt-rmfe-32-53`): the earlier `(32,53)` construction that
  pr-34 improved to `(32,52)` (and `(64,116)`).
