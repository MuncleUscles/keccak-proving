# Coprimality obstruction to breaking the (32,51) barrier in the linked-CRT framework

## Summary

The credited tightness note for pr-34's linked-CRT construction shows that, with
pr-34's 22 places fixed, every arity-32 selection of width 51 must contain both
center places, and the minimum width under the framework's constraints is 52.
This note reports an independent computational investigation of whether adding
one more silent non-center place can break the (32,51) barrier inside the same
framework. The answer found here is negative for every parameter pair searched,
and the obstruction is structural: silent places at the tightness note's table
parameters exist only through zero-divisor structure on reducible moduli whose
irreducible factors are exactly the small irreducibles already used as moduli
of pr-34's existing places. Every such candidate place is therefore
non-coprime with places that all width-51 arithmetic selections require. The
in-framework barrier is blocked twice: arithmetically (the credited note) and
by coprimality/factor occupancy (this note).

## Baseline reproduction

All computations are exact GF(2) polynomial arithmetic in independent Python
(no third-party code). Reproducing pr-34 from its published data:

- All 22 places pass the framework's `Good` predicate; non-center places are
  quiet (silent with delta0).
- gcd of the two center moduli has degree 10.
- The unconstrained subset-sum minimum at arity 32 is width 51, attained by
  exactly 56 subsets, all containing both center places.
- The constrained minimum is 52, attained by exactly pr-34's two selections.

This matches the credited tightness note exactly, which validates the
reproduction before any new search is trusted.

## Factor occupancy of the existing places

Factoring the 22 moduli (polynomials written in integer bit form):

- Center place 0: 2·3·7·19·25 (product of five distinct irreducibles).
- Center place 20: 2·3·19·25·31.
- The other 20 places have irreducible moduli, and together they use **every**
  irreducible of degrees 2, 3, 4 and 5, plus 8 of the 9 irreducibles of
  degree 6 (only 117 is free), and the degree-8 irreducibles 283 and 285.

So the small-irreducible pool that a new place could draw on is already almost
fully occupied by existing places. Any new modulus sharing one of those
factors is non-coprime with the corresponding existing place and cannot join
a CRT selection with it.

## Search for an additional silent place

A candidate is a silent non-center place (parameters (d, w) = degree/width
pair from the tightness note's table) whose modulus is coprime to every place
in some width-51 arity-32 selection. Coverage:

Exhaustive over all moduli g and all column sets:
(3,4), (4,5), (5,6), (6,7), (7,8), (5,7) admit no silent places at all.
(2,3) admits 24 silent places, but the only moduli coprime to both centers
are 11 and 13 — already places 1 and 2 — so no width-51 selection results.

Exhaustive over linkable g (not divisible by x or x+1, which is necessary for
coprimality with either center):
(4,6) admits only g = 127 = 11·13, again built from existing places' moduli,
with 0 selections. (6,8) admits no silent places.

Zero-divisor families (g a product of 2 or 3 irreducibles, columns taken as
multiples of the factors — the only mechanism that produced silent places
anywhere in this search):
(5,8): all 12 (3,5)-split pairs and the triple g = 381 admit places, all with
0 selections. (6,9), (7,9), (7,10): complete, 0 usable places. (7,11): the
triple family finds 6 places, all of the form 11·13·(degree-5 irreducible),
0 selections. (8,11): complete zero-divisor families plus a greedy pass over
138 of 512 linkable g, 0 selections. (9,13), (8,12), (8,13), (9,14), (10,16):
partial zero-divisor coverage (662–3,180 pairs each), 0 selections.
Irreducible g at (5,8): 11 of 30 tested, 0 places.

## Relation to the credited catalogs

Credited work already catalogs silent places exhaustively up to modulus
degree 8 (pr-52), all center and silent places of degree at most 9 (pr-58),
and the exact degree-10 (7,10) catalog (pr-65); pr-55 records negative
results on the width-51 frontier including the (4,6) entry, and pr-68 rules
out linked-CRT centers of degree 10 or 11. This note does not repeat those
catalogs. Its searches target the zero-divisor pair and triple families at
parameters beyond them — (7,11) triples, (8,11), and partial (9,13), (8,12),
(8,13), (9,14), (10,16) — and its factor-occupancy analysis explains the
mechanism that blocks every candidate there. Where coverage overlaps the
catalogs ((2,3), (4,6), (6,8) and the small exhaustive pairs), results agree
with the credited records, which cross-validates the independent code.

## Conclusion

Silent places at the table parameters exist only via zero-divisor structure
on reducible g whose factors are exactly the small irreducibles already used
as existing places' moduli (11, 13, and the degree-5 set). Every candidate
found is non-coprime with places that all (32,51) arithmetic selections
require. Within pr-34's linked-CRT framework, the (32,51) barrier is thus
blocked twice: by the arithmetic subset-sum obstruction of the credited
tightness note, and independently by coprimality/factor occupancy.

## Limitations and unexplored space

This is a computational search result, not a proof. Unexplored: non-silent
center-place constructions; prime-power moduli; moduli with 4 or more
irreducible factors; full non-zero-divisor exhaustive search for (6,9),
(7,10), (7,11) and (9,13); the remaining irreducible g at (5,8). A
construction outside pr-34's linked-CRT framework is untouched by this note.

## Reproduction

Independent Python scripts (exact GF(2) arithmetic, standard library only)
reproduce the baseline, the factor occupancy table, and every search above;
result JSONs record the per-parameter outcomes. The baseline reproduction
(step 1) must match the credited tightness note before the search results are
read.
