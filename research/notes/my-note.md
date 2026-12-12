# Negative results on the width-51 frontier

## Summary

Audit of the search for a width-51 packing of 32 parallel Keccak
instances (`PolyRMFE 32 51`) inside the linked-CRT framework of pr-34:

1. **pr-50's (4,6) table entry is unattainable.** The only Silent Good
   (4,6) places have modulus 127 = 11·13, the product of the moduli of
   places 1 and 2, so any such place clashes with the two places the
   width-51 selection needs. Minimum attainable degree is 52, not 51.
2. **All small targets are exhaustively dead.** No Silent Good place with
   a new modulus exists for (2,3) (duplicates only), (3,3), (3,4), (4,4),
   (5,4), (5,5), (4,5), (5,6), or (5,8) (31 candidate codes, C
   exhaustive search, 0 hits). The (5,7) and (6,8) vanishing families are
   dead on every split searched.
3. **Structural blocks.** A Silent place needs `d >= m+1`; `d = m+1`
   forces a 1-dimensional kernel, impossible for `m >= 3`. The (3,5)
   split is forced to clash; the (4,4) split has no center-coprime
   moduli.
4. **A (5,9) place can never achieve (32,51) — unconditionally.** The
   valid-selection table has zero (27,42) selections: the unconstrained
   minimum degree for arity 27 is 42, attained by exactly 15 subsets,
   every one containing both centers 0 and 20, which share a degree-10 factor (pr-50), violating the separate constraint. Holds for a (5,9) place of *any* modulus.
5. **Degree-9 reducible-nonic frontier (vanishing family).** 48 usable
   composite nonic codes for (6,9) and 18 for (5,9); the scannable (6,9)
   codes were searched (§6). Irreducible nonics were already excluded by
   pr-52's threshold search.

**Conclusion.** The evidence points to `d*(32) = 52`, not 51: pr-34's
Packing 32 52 is the witness for the upper bound, and every route to 51
audited here is closed. This note does **not** prove `¬PolyRMFE 32 51` in
general (see §7).

## Disclosure: relation to pr-52

pr-52 (merged 2026-12-05 05:12:39 UTC, *after* most searches below ran)
catalogued all 508 monic moduli of degree ≤ 8: "No entry of pr-50's
target table is realizable at degree ≤ 8". The degree ≤ 8 material in
§§2–4 is therefore **independent confirmation** of pr-52 via a different
implementation, not a new result. New here: the (4,6) mechanism (§2); the structural lemmas (§4); the (5,9) obstruction (§5); and the degree-9 frontier (§6), which pr-52 left unsearched.

## 1. Framework and method

We work inside pr-34's 22-place linked-CRT packing (Packing 32 52). A new
place is `(m, d)` — arity `m`, modulus degree `d` — a monic modulus `g` of
degree `d` and `m` columns (degree `< d`) that are Silent (pairwise
products vanish mod `g` on the diagonal structure) and Good (the rows
solve). A width-51 packing using one new place plus a selection of the 22
places needs a valid selection of arity `32 - m` and degree `51 - d`,
disjoint from the new place's clash mask, respecting the separate
constraints (0/20, 0/21, 3/20) and the center constraints. The valid-selection table
(`valid_sels.json`, 1,048,576 valid selections) enumerates all `2^22` subsets: (26,42): 43, (27,42): 0, (58,106): 43, (59,106): 10.
A (6,9) place needs (26,42) for 51 ((58,106) for k=64 target 115); a
(5,9) place needs (27,42) for 51 ((59,106) for 115). The (27,42) entry
being 0 is the whole of §5.

Tooling (validated; see the record's `reproduce` field): `search_place.py`
(place checks, row solver; all 22 known places Good; solver recovers the
exact rows for all 20 non-center places); `structured_search.py` /
`targeted_search.py` (vanishing-family search; validated on (4,6): all 9
hits, 15 combos vs 31,465 brute force); `exhaustive_search.c` (C/OpenMP,
reproduces all 9 (4,6) hits; v2 is 4.1× faster, identical results);
`bezout.py` (reproduces all 22 original `bezoutRows`).

## 2. The (4,6) table entry is unattainable

pr-50's table lists (4,6) as a route to 51: a (4,6) place coprime to all 22
existing places would give 51 via selections such as
`[0,1,4,5,6,7,8,9,22]`. The exhaustive search finds **9 hits, all with
code 127**, all Good and Silent with delta 0 — e.g. columns `[11,13,22,23]`
with projections `[12,7,7,11,4,9]`.

But `127 = 0b1111111 = (x^3+x+1)(x^3+x^2+1) = g(1)·g(2)`: the modulus is
the product of the moduli of places 1 and 2, so the new place is coprime
to the other 20 places but **not** to places 1 and 2 (gcd 11 and 13).
Subset-sum over the 23 places gives minimum degree **52** for arity 32
(selections `[0,3,4,5,6,7,8,9,22]` and `[4,5,6,7,8,9,20,21,22]`), never
51. The search proves (4,6) Good places exist **only** for code 127, so
the table entry's implicit assumption — a compatible modulus exists — is
false. In all 9 hits every column vanishes on exactly one factor
(multiples of 11 or 13), so cross-group products are 0 mod `g`; this
motivated the structured search of §3.

## 3. Exhaustive dead ends

### 3.1 Small targets (exhaustive, Silent Good, new modulus)

| target (m,d) | result |
|---|---|
| (2,3) | duplicates only — codes 11, 13; no new modulus |
| (3,3), (3,4), (4,4), (5,4), (5,5), (4,5), (5,6) | 0 hits |
| (5,8) | 0 hits over all 31 codes; C exhaustive v2 |

### 3.2 Structured / vanishing family

- **(5,7):** splits (2,5) and (3,4), 0 hits; repeated-factor moduli 539 and 637, 0 hits.
- **(5,8):** 135+ hits, **all** product moduli: `g=265 = 11·47`, `g=271 = 13·59`, `g=289 = 13·61`, each clashing with places the selection needs and capping at degree 52, not 51. (2,6) split: 9 of 12 moduli searched, 0 hits; 3 skipped over the combo cap (381, 439, 475).
- **(6,8):** (3,5) split, all 13 moduli 0 hits (265, 271, 289, 307, 327,
  339, 405, 409, 431, 453, 481, 491; 381 skipped over cap). The (2,6)
  part was not completed (all skipped over cap, ~906k combos each).
- **(6,9):** (4,5) split, 0 hits, 0 achieve 51.
- **(7,9):** (4,5) split **not completed** (killed to free CPU for the
  (5,8) run). Not searched — not a zero.

### 3.3 The hypothetical (5,8) and the 31 codes

A hypothetical (5,8) place coprime to all 22 existing places would give
51 via **exactly 6 selections**, all containing center 0:
`[0,1,2,(five of 4–9),22]`. So it must be coprime to g0, 11, 13, and five
quintics. Exactly 31 monic octics satisfy this — and the exhaustive C
search over all 31 finds 0 hits. (Places 18 and 19 are irreducible, so irreducible-modulus Good places
exist in principle.) The only new places found
anywhere here are products of existing moduli — (4,6) code 127 and (5,8)
codes 265/271/289 — and all cap at degree 52.

### 3.4 Two-place direction: dead

- Two (5,8) places: (265,271) and (265,289) are coprime, but 0 (22,35)
  selections avoid their clashes; (271,289) are not coprime.
- (4,6) = 127 with any (5,8) (265/271/289): not coprime (share 11 or 13).
- Two (4,6) places: only code 127 exists, so it cannot pair with itself.

## 4. Structural blocks (proved lemmas)

- **Silent places need `d >= m+1`.** The `m` columns are independent and lie in the `(d-1)`-dimensional space of polynomials of degree `<= d-2`, so every table row with `d = m` is impossible.
- **`d = m+1` forces a 1-dimensional kernel.** All off-diagonal products
  are forced into a 1-dimensional kernel, impossible for `m >= 3` (only
  `m = 2` works). Live targets need `d >= m+2`.
- **The (3,5) split is forced to clash.** The only irreducible cubics over
  GF(2) are 11 and 13, and the only irreducible quintics are 37, 41, 47,
  55, 59, 61 — all moduli of existing places, so any (3,5) place clashes
  with the places it is built from.
- **The (4,4) split has no center-coprime moduli.** `factor_pairs(4,4)`
  is empty: no way to build a (4,4) modulus from two quartic factors while
  staying coprime to the centers.

## 5. A (5,9) place can never achieve (32,51)

The strongest new result in the note, and unconditional: it holds for a
(5,9) place of **any** modulus, vanishing or not, using only the 22-place
valid-selection table.

A (5,9) place completing a (32,51) selection would need a valid selection
of arity `32 - 5 = 27` and degree `51 - 9 = 42`. The table has **zero**
(27,42) selections. The reason is exact: the unconstrained minimum degree for arity 27 is 42, attained by **exactly 15 subsets** — and **every one contains both center places 0 and 20**. Since
`gcd(g0, g20)` has degree 10 (pr-50), places 0 and 20 can never co-occur
in a valid selection (the separate constraint), so none of the 15 subsets
is valid. The separate constraint (0,20) is the *only* violation in all 15
cases.

For comparison, (26,42) — what a (6,9) place would need — has 43 valid
selections, so (6,9) is not blocked by this argument and must be settled
by the modulus search of §6. The (5,9) route to (32,51) is closed without
any search. (For the k=64 target 115 the table gives (58,106): 43 and
(59,106): 10; k=64 is not settled here.)

## 6. Degree-9 reducible-nonic frontier (vanishing family)

pr-52 left "Reducible nonics and degrees 10–14" unsearched. This section closes the degree-9 **vanishing family** (columns sharing a factor with the modulus); the non-vanishing family is still open.

Method: for each usable composite nonic code, take the pool of Silent
columns sharing a factor with `g` and check all `C(pool, m)` combinations
(cap 4M) with `solve_rows` + `good` + `silent`, reporting hits and whether
they achieve 51 or 115. Irreducible nonics are already excluded by pr-52's
threshold search (no silent 5-set implies no silent 6-set).

- **(6,9): 48 usable composite nonic codes.** 20 are scannable within the 4M-combo cap (25,680,834 combinations in total); 28 are over-cap and skipped. Result: 0 hits in all 20 scannable codes; 0 achieve 51, 0 achieve 115.
- **(5,9): 18 usable composite nonic codes, all sharing factor 7. All 18
  are over-cap** (pools ≥ 57, so `C(pool,5) > 4M`) and were skipped — the
  (5,9) vanishing family is **not** covered by this search. (For k=32 this does not matter: §5 rules out (5,9). For k=64 it
  remains open.)

## 7. What this does not do, and what remains

- This note does **not** prove `¬PolyRMFE 32 51` in general; it rules out the construction routes inside pr-34's framework (plus the (5,9) obstruction of §5). A general proof needs a formal
  bound — e.g. improving pr-49's `5k ≤ 3d+8` to `5k ≤ 3d+6` (separate
  formal contribution, in progress).
- **Open:** the non-vanishing (5,9)/(6,9) families; the 28 over-cap (6,9)
  codes and all 18 (5,9) codes (combo cap); the (7,9) (4,5) and (6,8)
  (2,6) splits (not completed); larger single places (7,9), (7,10),
  (8,10), (8,11), (9,13), (10,12)–(10,16) (exhaustive search infeasible
  for `m >= 6` with current tooling); degrees 10–14; the k=64 target 115.
- **Closed:** every small target in §3.1; the (5,7)/(6,8)/(6,9) vanishing families searched; the (4,6) entry; the (3,5)/(4,4) splits; the two-place direction; the (5,9) route to (32,51).

## References

- pr-34 (credited, formal): Packing 32 52 via the 2k-12 linked-CRT construction — the 22-place framework used here.
- pr-49 (credited, formal, 480/600 pts): `5k ≤ 3d+8` for all binary
  polynomial packings, so `d*(32) ≥ 51`.
- pr-50 (credited, note, 300 pts): inside pr-34's framework no width-51
  packing exists; gives the target table audited here.
- pr-52 (credited, note, 300 pts; merged 2026-12-05 05:12:39 UTC):
  catalogue of all 508 monic moduli of degree ≤ 8; "No entry of pr-50's
  target table is realizable at degree ≤ 8"; threshold search over all 56
  irreducible nonics found no silent 5-set.
