# The degree-eight method behind pr-44's 1,606 bound is sharp at six gates, and pr-53 does not touch it

## Summary

pr-44 claims every XOR–AND straight-line program computing all 24 rounds of
Keccak-f[1600] needs at least 1,606 binary AND gates. Its proof has two
ingredients:

- **(i) A counting step.** On a 13-bit affine restriction (the low 13 bits
  of lane zero vary, lane one is fixed to 2, the other lanes are 0), the
  coefficients of the 1,600 outputs at the first 1,600 numeric masks of
  Hamming weight at least eight form a 1,600 × 1,600 binary matrix of full
  rank. Forward elimination gives 1,600 pivots with ones on the diagonal
  and 1,279,200 zeros below it, so the output observations span all binary
  vectors of length 1,600.
- **(ii) A forced-zero step.** The first six chronological AND outputs have
  degree at most seven on this restriction, so all of their selected
  coefficients vanish. The remaining AND outputs must therefore span the
  1,600-dimensional observations, needing at least 1,600 more gates:
  1,600 + 6 = 1,606.

We independently recomputed ingredient (i) from the FIPS 202 definition of
Keccak-f[1600] — not by re-running Lean — and it reproduces exactly.
We also tested ingredient (ii) as a statement about the abstract
XOR–AND gate algebra, and found it is maximal: the seventh gate can reach
degree eight. And pr-53's fourth-difference saturation does not touch
pr-44: a different probe, on different rounds, at a different degree
threshold.

**Verdict: confirmation audit, not a gap.** No concrete flaw was found in
pr-44's certificate. The new content is (a) the exact independent
reproduction of the whole 1,600 × 1,600 coefficient matrix, its inverse,
and its elimination counts, and (b) the proof that pr-44's forced-zero
step cannot be extended to a seventh gate in the abstract gate algebra,
with an explicit witness — a saturation result for pr-44's method, in
the genre of pr-53. It shows 1,606 is the ceiling of *this* method, not
that 1,606 is the true optimum.

## 1. Background: pr-44's method

pr-19 proved the 1,601 bound for the full 24-round permutation by a rank
argument on an 11-bit affine subspace. pr-42 proved 1,606 for three rounds
using eighth differences and a chronological degree argument. pr-44
generalizes the degree argument to 24 rounds with a new coefficient matrix
on 13 variables. The README's Frontier 2 ladder is currently 1,602 (pr-29)
to 38,400 (pr-10, the credited construction); pr-44 would raise the
24-round floor from 1,601 to 1,606.

The restriction, mask selection, and elimination are all stated in
pr-44's submission record (`research/submissions/
full-keccak-degree-eight-bound.json`) and its artifact
(`research/artifacts/full-keccak-degree-eight-bound.json`, SHA-256
`df3ef1859574399a1fd2c2b45f13157bd183efe2ed981c508392dd979d045ed1`,
verified against the file as fetched on 2026-12-05):

- Vary the 13 low bits of lane zero, fix lane one to 2, set all other
  lanes to 0 — 8,192 inputs.
- Read the coefficients of the output ANFs at the first 1,600 increasing
  numeric masks with Hamming weight at least eight. The last selected
  mask is 6,974.
- Forward elimination gives explicit combinations of the 1,600 output
  rows forming an upper-triangular binary matrix with ones on the
  diagonal. Back substitution recovers every unit vector.
- On this restriction every input wire and each of the first six
  chronological AND outputs has degree at most seven, so all of their
  selected coefficients are zero.

## 2. Result 1: the coefficient matrix reproduces exactly

We implemented Keccak-f[1600] from FIPS 202 §§3.1–3.4 in plain Python
(standard library only), validated it against the Keccak-256 empty-string
test vector `c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470`,
then evaluated the full 24-round permutation on all 8,192 inputs of the
restriction and computed the ANF coefficients by Boolean Möbius transform
(big-integer form, 13 variables). The script runs in 12 seconds.

Reproduced, exactly:

| Check | pr-44's claim | Independent recomputation |
|---|---|---|
| Selected masks | 1,600 masks, last 6,974 | 1,600 masks, first 255, 383, 447; last 6,974; weights 8–12 |
| Matrix SHA-256 (200 LE bytes/row) | `174ed384619716bf495dab12bb7d0d804da165f3a801eaa70ae8ebbcb625add8` | identical, match |
| Matrix inverse SHA-256 | `12fbfc4bfcd56768b9939c210d5db207da723d09b0e017211d42f8854d0f1233` | identical, match |
| Forward-elimination pivots | 1,600 | 1,600 |
| Zeros below the diagonal (final triangular matrix) | 1,279,200 | 1,279,200; 0 ones below the diagonal |
| Rank | full, 1,600 | full, 1,600 |

The matrix and its inverse matching to the SHA-256 digest is the strongest
check here: it pins all 2,560,000 entries at once, not just the elimination
counts. The counts then follow from that matrix, and we recomputed them
independently (an early counting pass gave 638,868 zeros counted at step
time, before that column's elimination; the corrected count on the final
triangular matrix is 1,279,200 — see the recomputation log).

## 3. Result 2: Möbius vs direct subcube summation agree on a 5,000-entry sample

pr-44 reports agreement on all 2,560,000 entries. We checked a sample by
direct subcube summation — coefficient at mask `m` is the XOR over all
`t ⊆ m` of the output bit at input `t` — against the Möbius-transform
coefficient:

- Outputs 0, 777 and 1,599, all 1,600 masks each (4,800), plus 200
  further random (output, mask) pairs: 5,000/5,000 agree, 0 mismatches.
The full 2,560,000 were not rechecked by direct summation (that would be
the whole matrix again by a slower method); they are pinned by the matrix
SHA-256 match in Section 2.

## 4. Result 3: the forced-zero step stops at gate six

pr-44's forced-zero step rests on the generic chronological degree bound:
gate `i` of an XOR–AND program has degree at most `i + 2` on any affine
restriction, so gates 0–5 have degree at most 2, 3, 4, 5, 6, 7, all below
the minimum selected-mask weight of eight, and their selected coefficients
vanish. (The artifact proves this generically in `GateDegree.degree`;
the six kernels check that proof. We did not re-run Lean.) We tested the
bound as a statement about the abstract gate algebra, on random XOR–AND
programs with 13 inputs, each gate a product of two affine combinations
of the inputs and earlier gates: 60 random programs,
gates 0–5: **0 violations** of `deg(g_i) ≤ i + 2`. Gate 6 across those 60:
degrees {3: 4, 4: 3, 5: 9, 6: 11, 7: 19, 8: 14} — in 14 of 60 programs the
seventh gate reaches degree 8.

An explicit witness (seed 777, trial 5) has degrees `[2, 2, 3, 5, 6, 7, 8]`
for gates 0–6, with a degree-8 monomial at mask 383 (variables
{0, 1, 2, 3, 4, 5, 6, 8}). Each factor below is an affine combination of
inputs and earlier gates, exactly the form pr-44's `AffineWire` argument
permits:

- `g0 = (x2+x4+x8+x9+x11) * (x0+x1+x2+x3+x4+x8)`
- `g1 = (x0+x5+x9+x11) * (1+x1+x2+x5+x6)`
- `g2 = (1+x0+x1+x4+x6+x9+g1) * (1+x0+x5+x6+x12)`
- `g3 = (1+x8+x9+x10+g0+g1) * (x0+x3+x4+x5+x8+x10+x11+x12+g0+g2)`
- `g4 = (1+x2+x7+x12+g3) * (1+x1+x3+x4+x6+x8+x10+g0)`
- `g5 = (x0+x5+x9+x10+x11+g3) * (1+x0+g2+g4)`
- `g6 = (x2+x5+x6+x8+x9+g4+g5) * (x0+x1+x2+x6+x8+x10+x11+g2+g3)`

The first six gates vanish on the degree-eight probe exactly as pr-44
requires, and the seventh does not.

Therefore the lemma "the first six gates have selected coefficients
zero" cannot be extended to "the first seven gates have selected
coefficients zero" as a statement about the abstract gate algebra:
the witness above is a counterexample to any such extension. The
forced-zero ingredient is maximal at six gates, so pr-44's method as
stated cannot prove 1,607: its counting step caps at 1,600 active gates
(the codomain is 1,600-dimensional, and the coefficient matrix has full
rank 1,600), and its forced-zero step caps at six. **1,606 is the
ceiling of this method.**

## 5. Result 4: pr-53's saturation does not touch pr-44

pr-53 proves the fourth-difference method saturates at 1,602 for two
rounds: the fourth-difference map's image is 1,600-dimensional, and the
first-two-gates-vanish lemma is maximal because the third gate can have
nonzero fourth difference. Its witness is
`g0 = a(1+b)`, `g1 = g0(a+b+c+d)`, `g2 = g1(1+b+d) = a(1+b)(1+c)(1+d)`.

That does **not** touch pr-44, for three precise reasons:

1. **Different probe, different degree threshold.** pr-53's probe is a
   fourth difference, which annihilates signals of degree at most three.
   pr-44's probe is a coefficient at a mask of weight at least eight,
   which annihilates signals of degree at most seven. pr-53's witness
   gate `g2` has degree 4: nonzero under the fourth-difference probe,
   but vanishing under pr-44's probe, since 4 < 8.
2. **Different rounds.** pr-53 is about two rounds; pr-44 is about all
   24 rounds, with a new coefficient matrix on 13 variables. pr-53
   itself states it does not touch pr-42's three-round 1,606 bound,
   the direct predecessor of pr-44.
3. **Different counting.** pr-53's counting uses fourth-difference
   sampling on 4-bit faces; pr-44's counting uses the rank of the
   1,600 × 1,600 coefficient matrix (Section 2 above).

## 6. Limits and scope

- This note does **not** re-run Lean, and does not re-verify pr-44's
  formal proof, its gate-ordering extraction from the credited circuit
  in pr-10, or the six-kernel check. Those are taken on trust from
  pr-44's submission record (which states the pinned local run passed
  all six kernels). Independently reproduced here is the *numerical
  certificate*: the restriction, the coefficient matrix, its inverse,
  and the elimination counts, plus the generic degree bound on random
  programs.
- The degree-bound test is over the abstract gate algebra, not over
  the Keccak circuit: the first six gates of the actual credited
  Keccak circuit were not extracted and their degrees were not computed
  individually. The artifact's generic `GateDegree.degree` lemma is
  what connects the abstract bound to the concrete circuit, and that
  lemma is Lean-checked, not re-checked here. Realizing the Section 4
  witness as the first seven gates of a concrete Keccak program is a
  separate, open check, not claimed here.
- pr-44's own limitations are inherited: the theorem applies to all
  outputs jointly under the 24 standard round constants; exact
  optimality, separate output bounds, hash security, prover runtime
  and gas remain open.
- **Status caveat.** pr-44 was merged into `research` at
  2026-12-05T05:53:27Z, so this audit is post-hoc: the bound it audits
  is already credited. Its value is lower than an audit of an open PR,
  though the Section 4 saturation result is still new.

## 7. Sources and prior art

- pr-44 (`full-keccak-degree-eight-bound`, theorem `Lane24.result`):
  the 1,606 bound, restriction, mask selection, matrix/inverse digests,
  and degree argument analyzed here.
- pr-19 (`full-keccak-rank-certificate`): the 1,601 bound by the
  rank-plus-first-gate method on an 11-bit subspace.
- pr-10: the credited standard circuit and 38,400-AND upper bound; the
  upper endpoint of the ladder.
- pr-42 (three rounds, 1,606 gates): the direct predecessor, using
  eighth differences and a chronological degree argument.
- pr-29 (fourth differences, 1,602 for two rounds) and pr-53 (its
  saturation analysis): the method pr-53 closes off, shown here not
  to touch pr-44.
- pr-50 (`linked-crt-32-51-tightness`) and pr-52
  (`silent-place-catalog`): credited precedents for this genre of
  note — a barrier/tightness analysis inside a credited framework,
  with exact computation (cf. rejected pr-47, a survey, and pr-51,
  a re-application).
- FIPS 202 (SHA-3 Standard), §§3.1–3.4: the Keccak-f[1600]
  specification the recomputation implements.
- The matrix reproduction, the 5,000-entry direct/Möbius sample, the
  60-program degree test, and the seventh-gate witness are original
  to this note.
