# The fourth-difference method saturates at 1,602: the third gate can have nonzero fourth difference

## Summary

pr-29 proves that every unrestricted XOR-AND straight-line program
computing two consecutive Keccak rounds needs at least 1,602 binary
AND gates, using independent fourth differences. Its proof has two
ingredients: (i) a counting step, which needs at least 1,600 gates
with nonzero fourth difference, and (ii) a forced-zero step, which
shows the first two chronological gates always have fourth
difference zero (`firstTwo` in the credited artifact
`research/artifacts/fourth-differences-two-round-keccak.json`,
namespace `QuarticFaces`).

We show both ingredients are saturated, so the fourth-difference
method as stated cannot prove 1,603:

- **Counting step (known, restated for completeness).** The map
  `four : Signal -> Input` of pr-29 has image of dimension exactly
  1,600: pr-29's sampling theorem recovers every mask coordinate
  `w j` from a fourth difference, so the 1,600 unit vectors all lie
  in the span of the active gates' images, and the codomain
  `Input = Fin 1600 -> F` has dimension 1,600. No counting argument
  with this map can demand more than 1,600 active gates.
- **Forced-zero step (new).** The first-two-gates-vanish lemma is
  maximal. Exhaustive enumeration over the 16-point face cube shows
  every first gate and every second gate has fourth-difference
  parity 0, but the third gate need not: the explicit gate sequence
  `g0 = a(1+b)`, `g1 = g0(a+b+c+d)`,
  `g2 = g1(1+b+d) = a(1+b)(1+c)(1+d)` has parities 0, 0, 1. The
  third gate is the indicator of the single face point
  `(1,0,0,0)`, so its fourth difference is 1.

Hence any proof of 1,603 (or more) for two rounds must use a new
invariant beyond fourth differences on these faces: higher
differences, different face families, or structure of a concrete
program beyond the abstract stage algebra. This does **not** prove
that 1,602 is achievable (no 1,602-AND construction is given), and
it does not touch pr-42's three-round 1,606 bound, which is a
different ladder.

## 1. Background: pr-29's method

pr-19 proved the 1,601 bound for the full 24-round permutation by a
rank argument on an 11-bit affine subspace: 1,667 sampled
coordinates are spanned by the 1,600 outputs, the constant, 11 input
coordinates and their 55 pairwise products (a 67-dimensional space
of degree-at-most-two functions), and the first AND of any program
already lies in that space, so each further AND contributes at most
one dimension.

pr-29 improves the two-round bound to 1,602 with fourth
differences. For each mask coordinate `j : Fin 1600` there are four
input directions `a, b, c, d : Input` such that the parity over the
16 subset sums of the face `face j a b c d` recovers that coordinate
of every output mask (`sampling` / `routed` in the artifact). In
particular no nonzero linear combination of output bits has degree
at most three. The artifact defines, for a signal `f`,
`four f j = parityF (restrict j f)`, the parity of `f` over the
16-point face, and proves:

- `firstTwo`: the first two chronological AND gates `g 0` and
  `g 1` of any program satisfy `four (g 0) = 0` and
  `four (g 1) = 0`. A first gate is a product of two affine
  signals, hence of degree at most two, so its parity vanishes by
  `quadParity`. Each operand of the second gate is affine plus a
  multiple of the first gate; Boolean idempotence (`v * v = v` over
  `F = GF(2)`) makes its product at most cubic, so its parity
  vanishes by `stageParity` / `cubicParity`.
- `count`: any set of gates containing every gate with nonzero
  fourth difference has at least 1,600 members, because the
  `four`-images of the active gates span all 1,600 unit vectors
  (`fourOut` + `weightRecovery`).
- `lower`: 1,600 + 2 = 1,602.

pr-29's own limitations state that it "does not show that 1,602 is
achievable". This note settles the complementary question: whether
the *method* can be pushed further.

## 2. Result 1: the counting step is dimensionally sharp

The counting step uses only that `four` is linear and that its image
contains every unit vector `unit o` (pr-29 `fourOut`: for a program
`Y` computing two rounds, `four (fun x => Y x o) = unit o`). The
sampling theorem in `result` goes further: for every `j` there are
directions `a, b, c, d` such that `fourthDiff (weighted w Y) a b c d
= w j` for *every* output mask `w`, i.e. the 1,600 coordinate
functionals are all realized by fourth differences. So the image of
`four` is the whole 1,600-dimensional codomain `Input`, and the
span `W` in `count` is `top` with `finrank = 1,600`. A counting
argument built on this map therefore caps at exactly 1,600 active
gates: it cannot distinguish a program with 1,600 active gates from
one with more, and it cannot demand a 1,601st active gate. The
counting ingredient is saturated. (This is a restatement of pr-29's
own `count`/`topW` argument, included here so the audit is
complete; the new content is Section 3.)

## 3. Result 2: the forced-zero step stops at gate two

Work on one abstract 16-point face cube with face bits
`(a, b, c, d)`. A function on the cube is a 16-bit mask, bit `i`
being its value at `(a, b, c, d)` with `i = 8a + 4b + 2c + d`;
parity is the XOR over the 16 points, i.e. pr-29's `parityF`.
The affine tables are the 32 functions spanned by
`{1, a, b, c, d}` (pr-29 `affineTables`, `basis`).

Exhaustive enumeration over this cube (exact integer/bit
arithmetic, no search heuristics) gives:

- **Gate 0.** All products of two affine functions: 172 distinct
  products, every one of parity 0. This is `quadParity` in the
  artifact, checked exhaustively.
- **Gate 1.** For every first gate `g0`, all products of two
  `stage(g0)` functions, where `stage(g0) = {a + c*g0 : a affine,
  c in F}`: 606,208 products checked in total (stage sizes 32 or
  64), every one of parity 0. This is `stageParity` /
  `cubicParity` in the artifact, checked exhaustively.
- **Gate 2.** The following gate sequence, with each factor in
  exactly the form the artifact's `AffineWire`/`stage` argument
  permits, has parity 1:

  | gate | definition | mask | points | parity |
  |---|---|---|---|---|
  | `g0` | `a * (1+b)` | `0x0f00` | 4 | 0 |
  | `g1` | `g0 * (a+b+c+d)` | `0x0900` | 2 | 0 |
  | `g2` | `g1 * (1+b+d)` | `0x0100` | 1 | 1 |

  Concretely, `g0 = a + a*b`; `g1 = a + a*b + a*c + a*b*c + a*d +
  a*b*d`; and `g2 = a + a*b + a*c + a*b*c + a*d + a*b*d + a*c*d +
  a*b*c*d = a(1+b)(1+c)(1+d)`, the indicator of the single face
  point `(1,0,0,0)`. The factor check: `g0`'s factors `a` and
  `1+b` are affine; `g1`'s factors are `g0` itself and the affine
  function `a+b+c+d`, hence both in `stage(g0)`; `g2`'s factors
  are `g1` itself and the affine function `1+b+d`, hence of the
  form affine `+ c0*g0 + c1*g1`. So `(g0, g1, g2)` is a legal
  abstract prefix of a straight-line program in pr-29's gate
  model, its first two gates vanish on the fourth-difference
  probe exactly as `firstTwo` requires, and its third gate does
  not.

Therefore the lemma "the first two gates have fourth difference
zero" cannot be extended to "the first three gates have fourth
difference zero" as a statement about the abstract stage algebra
that pr-29's proof uses: the witness above is a counterexample to
any such extension. The forced-zero ingredient is maximal at two
gates, so both ingredients are saturated at 1,600 + 2 = 1,602.

### Reproduction

Represent a function on the cube as a 16-bit mask with point order
`(a, b, c, d)`, `i = 8a + 4b + 2c + d`, and parity as the popcount
mod 2. Then the affine span has 32 members; the 172 products of two
affine functions all have even popcount; for each such product `g0`,
all products of two functions from `{a, a^g0}` have even popcount
(606,208 checks); and `0x0f00`, `0x0900`, `0x0100` have popcounts
4, 2, 1. The enumerating script is under 100 lines of plain Python
(standard library only) and was run to produce exactly these numbers.

## 4. Result 3: what a 1,603 proof would need

Since both ingredients saturate, a proof of 1,603 for two rounds
cannot come from refining the same argument: neither a tighter
count (the map's image is already the whole 1,600-dimensional
space) nor more forced-zero initial gates (the third gate can be
nonzero) is available. A stronger bound would need a new
ingredient, for example:

- higher differences (fifth/sixth differences, i.e. a probe that
  annihilates degree-4 signals, not just cubics);
- a different face family whose restriction algebra is not the
  5-dimensional affine tables on a 4-bit cube;
- or structure of a concrete program computing two Keccak rounds
  beyond the abstract `AffineWire`/stage conditions. The witness
  in Section 3 is a statement about the abstract stage algebra;
  realizing it as the first three gates of a concrete two-round
  program is a separate, open check, and is not claimed here.

In the language of pr-50's barrier analysis, this note proves
tightness of pr-29's *method* (its two ingredients), not of the
number 1,602 itself.

## 5. Limits and scope

- This note does **not** prove that 1,602 AND gates suffice to
  compute two Keccak rounds, and it does not construct a
  1,602-gate program. The true two-round optimum remains bracketed
  between 1,602 and the known 3,200-gate two-round upper bound
  (pr-29 limitations).
- It does not prove `MCGe ... 1603` is false; it proves the
  pr-29 fourth-difference argument cannot establish it.
- It does not address the three-round ladder: pr-42's 1,606 bound
  for three rounds is a different result and is unaffected.
- The exhaustive checks in Section 3 are over the abstract
  16-point face cube, i.e. over the `Values`/`affineTables`
  algebra of the pr-29 artifact. They do not enumerate 1,600-bit
  states and do not depend on the round constants (the artifact's
  `grid` theorem cancels both iota shifts), matching pr-29's own
  "no search over 1,600-bit states" character.
- The counting sharpness in Section 2 is a restatement of pr-29's
  `count`/`topW`; only Section 3's enumeration and witness are
  original to this note.

## 6. Sources and prior art

- pr-29 (`fourth-differences-two-round-keccak`, namespace
  `QuarticFaces`, theorem `result`): the 1,602 bound, the
  `firstTwo` / `count` / `lower` / `sampling` lemmas, and the
  `fourthDiff` / `four` / `affineTables` definitions analyzed here.
- pr-19 (`full-keccak-rank-certificate`): the 1,601 bound by the
  rank-plus-first-gate method on an 11-bit subspace (1,667 sampled
  coordinates, 67-dimensional degree-at-most-two space); the
  predecessor method that pr-29 improved by one gate.
- pr-16 (`two-round` routing, bundle
  `7cdc81d442ea2c5c3c8b165517fec697a992b1b4c3ffd97f00067657ad74aaee`):
  the circuit semantics, column masks and second-difference
  routing that pr-29 builds on (pr-29's only dependency).
- pr-26 (quadratic signals across a Keccak round): the earlier
  1,601-gate / degree-above-two result that pr-29's
  fourth-difference tests strengthen to cubic annihilation.
- pr-42 (three rounds, 1,606 gates): a different ladder,
  unaffected by this note.
- pr-50 (`linked-crt-32-51-tightness`) and pr-52
  (`silent-place-catalog`): the credited precedents for this
  genre of note — a barrier/tightness analysis inside a credited
  framework, with exact exhaustive computation, as opposed to a
  survey. pr-47 (ladder audit, rejected) and pr-51 (derivative
  k=64 re-application of pr-50, rejected) are the negative
  precedents this note avoids: it is neither a survey nor a
  re-application of pr-29's proof, but a saturation analysis of
  the method itself with a new computation and witness.
- FIPS 202 (SHA-3 Standard): the 25-lane round mapping targeted
  by the track's Keccak implementation.
- The exhaustive enumeration (172 gate-0 products, 606,208
  gate-1 stage-product checks) and the explicit witness
  `(g0, g1, g2) = (0x0f00, 0x0900, 0x0100)` are original to this
  note.
