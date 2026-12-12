# The 2k-12 linked-CRT packing is tight at k=32: the (0,20) coprimality obstruction to width 51

## Summary

The linked-CRT polynomial packing of pr-34 achieves width `2k-12` for
`30 <= k <= 64` (in particular `PolyRMFE 32 52`). We show that, within
pr-34's 22-place linked-CRT framework, width 51 for `k = 32` is
impossible, and we pinpoint the exact obstruction. The arithmetic
alone permits 51: an exhaustive subset-sum over the 22 places shows
the unconstrained minimum degree for arity 32 is 51, attained by
exactly 56 subsets. But every one of those 56 subsets contains both
place 0 and place 20, and the two place polynomials share a common
factor of degree 10 over GF(2), hence are not coprime. The CRT
linkage requires pairwise coprime moduli (pr-34's `allPairs` Bezout
check), so no valid selection can contain both. With the linkage
constraints enforced, the minimum degree for arity 32 is 52, attained
by exactly the two selections pr-34 uses. The 2k-12 bound is therefore
tight for this place set. Any width-51 packing for `k = 32` must
either introduce a new place meeting the parameters tabulated in
Section 4, or abandon the linked-CRT framework. This does not prove
`¬ PolyRMFE 32 51` in general; it proves tightness of the pr-34
construction and gives the precise search target for breaking it.

## 1. Background

The Keccak track's Wave 2 goal asks for the sharp optimal RMFE width
`d*(32)`. After pr-34 (which beat leanVM issue 721's `(32,53)` with a
`2k-12` family, giving `PolyRMFE 32 52` and `PolyRMFE 64 116`) and
pr-35 (which proved the unrestricted lower bound `¬ PolyRMFE 32 49`,
so `50 <= d*(32) <= 52`), the remaining question is whether width 51
or 50 is attainable, or whether `d*(32) = 52`.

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

## 2. Result 1: width 51 is arithmetically reachable, but only with places 0 and 20 together

Exhaustive subset-sum over the 22 places (exact integer arithmetic,
all 2^22 subsets) gives the unconstrained minimum total degree for
each arity. For arity 32 the unconstrained minimum is **51**, not 52.
It is attained by exactly **56** subsets. Every one of those 56
subsets contains **both place 0 and place 20**. No subset of the 22
places sums to arity 32 and degree 51 without using both of them.

Concretely, the 56 subsets fall into three families (up to the
interchangeable `(3,5)` places 4-9): those using places
`{0,1,2,3,20}` plus four `(3,5)` places; those using `{0,1,20,21}`
plus five `(3,5)` places (with either of places 1,2); and those using
`{0,20}` plus six `(3,5)` places. In every case places 0 and 20 are
both present. The two most efficient places by degree-per-arity are
place 0 (`12/8 = 1.5`) and place 20 (`14/9 ≈ 1.556`); reaching degree
51 at arity 32 requires both of them.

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

## 4. Result 3: tightness, and what a new place must satisfy

Enforcing the linkage constraints (a center in `{0, 20}`, only the
center may be 0 or 20, and all pairs separate), the minimum degree
for arity 32 is **52**, attained by exactly two subsets: the center-0
selection `(0,1,2,3,4,5,6,7,8,9)` and the center-20 selection
`(1,2,4,5,6,7,8,9,20,21)`. These are precisely the two selections
pr-34 uses. Hence no `(32,51)` packing exists within pr-34's
linked-CRT framework, and the `2k-12` bound is tight for its 22-place
set.

For a new place to break the barrier, suppose a 23rd place with
`(arity, degree) = (a, d)` is added, assumed coprime to the places it
links with and Silent with delta 0 (so it can join as a non-center
place). Then a constrained `(32,51)` selection becomes possible
exactly for the following `(a, d)` (the minimal ones in each arity;
larger `d` at the same `a` also works up to the listed bound, and
smaller `d` works even better):

| arity `a` | degree `d` giving width 51 (and better) |
|---|---|
| 1 | `d = 1` |
| 2 | `d = 2, 3` |
| 3 | `d = 3, 4` |
| 4 | `d = 4, 5, 6` |
| 5 | `d = 5, 6, 7, 8` |
| 6 | `d = 6, 7, 8, 9` |
| 7 | `d = 7, 8, 9, 10, 11` |
| 8 | `d = 8, 9, 10, 11, 12, 13` |
| 9 | `d = 9, 10, 11, 12, 13, 14` |
| 10 | `d = 10, 11, 12, 13, 14, 15, 16` |

The most concrete minimal targets are a third `(2,3)` place (places 1
and 2 already have `(2,3)`), a `(3,4)` place (the smallest arity-3
places currently have degree 5), an `(8,11)` place (improving on
place 0's `(8,12)`), or a `(9,13)` place (improving on place 20's
`(9,14)`). Any such place must additionally satisfy pr-34's `Good`
predicate (monic modulus, the local product/column condition, and the
projection identity) and be coprime to every place it is linked with;
those are the hard requirements, and finding such a place is the
remaining open search problem. Note the table assumes the new place is
coprime and Silent; if it is not, it cannot be used in the linkage
regardless of its `(a, d)`.

## 5. Limits and scope

- This note proves tightness of pr-34's linked-CRT construction for
  its 22-place set. It does **not** prove `¬ PolyRMFE 32 51` in
  general; a `(32,51)` packing might exist outside this framework
  (different places, a different linkage, or a non-CRT construction).
- It does not construct a `(32,51)` packing and does not settle
  `d*(32)`.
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

## 6. Sources and prior art

- pr-34 (`linked-polynomial-packing-width-family`, namespace
  `B_0cfb0ec2541b1d08cf4d9a01dca19b89f7eb7e55afd4e9173cacdcb47d19bd50`):
  the `2k-12` linked-CRT construction, the 22 places, the `Good` /
  `separate` / `allPairs` / `checked` predicates, and the two
  `(32,52)` selections used here.
- pr-35 (`compact-unrestricted-width-bound`): the `5k <= 3d+10`
  lower bound giving `50 <= d*(32) <= 52`, which frames the gap this
  note narrows to the construction level.
- pr-7 (`crt-rmfe-32-53`): the earlier `(32,53)` construction that
  pr-34 improved on.
- ethpq.org and the Keccak track README (Wave 2, `d*(32)` ladder):
  the statement that `50 <= d*(32) <= 52` after pr-34 and pr-35.
- The subset-sum enumeration, the GCD computation, and the
  new-place parameter table are original to this note.
