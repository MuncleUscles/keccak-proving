# Every degree-11 type attains silent arity 5: witnesses for x^11 and the irreducible type, closing the arity-5 row

## Summary

The degree-11 silent catalog for pr-34's linked-CRT framework has 128
factorization types. Nineteen types attain arity 7 (kernel-verified
witnesses, `silent-711-places`), 86 attain arity 6, and 21 have
arity-5 witnesses. The exact arity of the remaining two types — the
prime power `x^11` (code 2048) and the irreducible type (code 2053) —
was left open, because the filtered catalog that first tabulated
degree 11 used the annihilator filter at `2a - n = 1`, where it is
unsound (pr-157, Section 5): it assigned `x^11` arity 4 and the
irreducible type arity 0.

This note closes the arity-5 row. Both remaining types attain silent
arity 5, with explicit encoder words and decoder masks verified
against pr-52's span criterion:

- `g = 2048 = x^11`, words `120 620 244 470 867`,
  masks `1588 1926 1819 549 1`; `rank(W) = 6`, `rank(W + diagonals) = 11`.
- `g = 2053` (irreducible), words `685 160 57 533 845`,
  masks `1100 113 893 813 1527`; `rank(W) = 6`, `rank(W + diagonals) = 11`.

Consequently **every one of the 128 degree-11 factorization types
attains silent arity at least 5**; 105 attain at least 6, and the
exact arity (5 or 6) of the 23 types listed in Section 3 remains
open. As a consistency check, an independent heuristic search
(simulated annealing on the span-criterion defect, Section 3)
reproduced the known boundary exactly: arity-6 witnesses for
precisely the 105 types already known to attain 6, and no arity-6
witness for any of the 23 open types, despite targeted longer runs.
That is evidence, not proof, that the 23 open types have exact
arity 5; no exclusion is claimed here.

## 1. Model

As in pr-34/pr-52/pr-58: a silent place `(a, n)` is a monic modulus
`g` of degree `n` over GF(2) with encoder words `w_1..w_a` of degree
`<= n - 2` whose Frobenius diagonals `w_j^2 mod g` are linearly
independent modulo `W = span{ w_s w_t mod g : s < t }`. Equivalently
`rank(W + diagonals) = rank(W) + a`. Decoder masks are parity
functionals (11-bit masks, dot product over GF(2)) vanishing on every
cross product and on all diagonals except their own. By pr-58's type
lemma, arity depends only on the factorization type of `g`;
representatives use lexicographically first irreducibles, as in
pr-58/pr-65. Codes are integers with bit `i` the coefficient of `x^i`.

## 2. The two witnesses

Both word sets were found by simulated annealing on the defect
`rank(W) + a - rank(W + diagonals)` at `a = 5` and then verified by
exact GF(2) linear algebra in independent Python (no third-party
code): all 10 cross products and 5 diagonals computed mod `g`, ranks
as stated in the summary, and each mask checked against all 15
products. The verification is a few lines and is reproduced in
Section 4.

Two remarks. First, the `x^11` witness is not an artifact of the
representative: substituting `x -> x + 1` maps the silent kernel
(words of degree `<= 9`) to itself and `x^11` to `(x+1)^11`, so the
other linear prime power `(x+1)^11` also attains arity 5, with words
`w_j(x+1)`. Second, arity 5 at degree 11 is dominated for width
purposes (a `(5,8)` silent place exists), so this does not move the
`2k - 12` bound; its value is catalog completeness: the arity-5 row
of the degree-11 census is now closed, and the only remaining
degree-11 question is the 5-vs-6 dichotomy for 23 types.

## 3. The 23 open types and the heuristic boundary check

The 23 types whose exact arity is open (5 attained, 6 neither found
nor excluded), with the best defect found by annealing at target
arity 6 (defect `= rank(W) + 6 - rank(W + diagonals)`; 0 would be a
witness):

| code | type | best defect | code | type | best defect |
|---|---|---|---|---|---|
| 2048 | 1^11 | 2 | 2620 | 1^2,1^2,7 | 1 |
| 2053 | 11 | 2 | 2688 | 1^7,2^2 | 1 |
| 2060 | 1^2,9 | 1 | 2751 | 2^2,7 | 1 |
| 2066 | 1,10 | 2 | 2972 | 1^2,3^3 | 2 |
| 2082 | 1,5^2 | 2 | 3060 | 1^2,1^7,2 | 1 |
| 2096 | 1^4,7 | 1 | 3082 | 1,1,9 | 1 |
| 2432 | 1^7,4 | 1 | 3084 | 1^2,1^9 | 1 |
| 2485 | 4,7 | 1 | 3253 | 2,3^3 | 2 |
| 2570 | 1,1^10 | 1 | 3584 | 1^9,2 | 1 |
|  |  |  | 3593 | 2,9 | 1 |
|  |  |  | 3620 | 1^2,2,7 | 1 |
|  |  |  | 3666 | 1,1,3^3 | 1 |
|  |  |  | 3822 | 1,2^5 | 1 |
|  |  |  | 4080 | 1^4,1^7 | 1 |

Method: for each of the 128 representatives, simulated annealing
over 6-subsets of the 1023 nonzero silent words, energy
`16 * defect + rank(W)`, 12 restarts of 150,000 single-word
replacements each. It found arity-6 witnesses for exactly 105 types
— the 86 arity-6 and 19 arity-7 types already known — and none for
the 23 above. Longer targeted runs on the 23 (60 restarts of
400,000 steps, and a second energy weighting `4 * defect + rank(W)`)
also found none; 16 of the 23 reach defect 1, so they are near
misses, not obviously excluded. Exact unfiltered exclusion at
target 6 remains infeasible by DFS (valid 4-subsets are ~50% of
random 4-subsets at codes 2048 and 2053, so the valid-subset tree
is enormous; pr-157 reports 3+ CPU-hours unfinished for 2053).

## 4. Reproduction

```python
def deg(p): return p.bit_length() - 1
def pmul(a, b):
    r = 0
    while b:
        if b & 1: r ^= a
        a <<= 1; b >>= 1
    return r
def pmod(a, g):
    while a and deg(a) >= deg(g): a ^= g << (deg(a) - deg(g))
    return a
def rank(vs):
    basis = [0] * 16; r = 0
    for v in vs:
        x = v
        while x:
            hb = deg(x)
            if basis[hb]: x ^= basis[hb]
            else: basis[hb] = x; r += 1; break
    return r
def check(g, words, masks):
    cross = [pmod(pmul(words[i], words[j]), g)
             for i in range(len(words)) for j in range(i + 1, len(words))]
    diag = [pmod(pmul(w, w), g) for w in words]
    assert rank(cross + diag) == rank(cross) + len(words)
    for j, m in enumerate(masks):
        assert all(bin(m & c).count('1') % 2 == 0 for c in cross)
        assert all((bin(m & d).count('1') % 2) == (k == j)
                   for k, d in enumerate(diag))
    print(g, 'ok, rankW', rank(cross))
check(2048, [120, 620, 244, 470, 867], [1588, 1926, 1819, 549, 1])
check(2053, [685, 160, 57, 533, 845], [1100, 113, 893, 813, 1527])
```

## 5. Limits

This note does not determine the exact arity of the 23 open types,
does not exclude arity 6 for any of them, and does not improve the
`2k - 12` width bound (arity-5 places at degree 11 are dominated).
The heuristic boundary reproduction is a consistency check, not an
exact catalog: the 105 arity-6 witnesses it found are not listed
because they duplicate known results, and its failure on the 23 is
not an exclusion. Scope is pr-34's single-center linked-CRT
framework, silent `delta = 0` places.

## 6. Provenance

Original to this note: the two arity-5 witnesses with decoder masks
(found by annealing, verified exactly), the closure of the degree-11
arity-5 row, and the independent heuristic boundary reproduction
with the defect table. Transcribed with attribution: pr-34's
framework; pr-52's decoder criterion; pr-58's type lemma and
representative convention; the 19 arity-7 types and 86/21/23 census
split from the `silent-711-places` submission and PR #137 (whose
exact-catalog claims were rejected for the filter error); the
filter-boundary analysis from pr-157. No result of those works is
re-claimed here.
