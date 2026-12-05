# Independent audit of pr-69's 1,614-AND two-round bound: the 30x30 identity reproduces, the prefix argument checks, and the method does not lift to three rounds

## Summary

pr-69 proves that every unrestricted, time-ordered binary XOR-AND circuit
computing all 1,600 outputs of two complete Keccak-f[1600] rounds uses at
least 1,614 AND gates, improving the credited two-round floor of 1,602
(pr-29) by twelve. Its proof rests on two pillars: fifteen first-round
chi-row templates furnishing thirty probe directions whose fourth
differences on the masked two-round output form a 30-by-30 identity
matrix, and a prefix argument showing the first fourteen AND gates depend
on at most twenty-eight scalar linear forms, so their joint kernel
contains a direction the identity matrix detects.

I independently reproduced both pillars in plain Python (standard
library only), transcribing the Lean bundle's definitions rather than
re-running Lean: `blockOK` holds exhaustively (**750/750**, 25 lanes x
30 tests); the fourth-difference identity holds as three complete 30x30
matrices on the `normalized` two-round map (**2,700/2,700**) and as a
complete 30x30 matrix on the real FIPS 202 two-round function with probe
directions transformed by `mixL^-1` (**900/900**, Keccak implementation
validated against the Keccak-256 empty-string vector
`c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470`); the
masked-output selector holds (**12/12**); and the prefix arithmetic
checks (14 x 2 = 28 < 30).

No concrete flaw was found in pr-69. The audit also resolves an apparent
anomaly: pr-69's two-round bound of 1,614 is *higher* than pr-42's
three-round bound of 1,606. It is not a contradiction: a two-round bound
does not imply a three-round bound for unrestricted circuits (a
three-round circuit need not expose the two-round intermediate state),
and the two bounds come from different methods. I tested directly whether
pr-69's method lifts to three rounds: fourth differences of the
three-round map along the same probes are base-point dependent in
**2/10** sampled probe sets, so the constant identity-matrix argument
fails at three rounds as stated. A three-round extension would need
eighth differences (the three-round map has degree 8) and a new probe
design. This is a barrier result in the genre of pr-50/pr-52: it pins
down where pr-69's method stops.

## 1. Background: pr-69's claim and method

pr-69 (Edgars Nemse, assisted by Codex; credited 467 points, award 500)
states, for every pair of 64-bit round constants, in the credited MCGe
model with free affine operations and unrestricted sharing, that every
time-ordered binary XOR-AND circuit computing all 1,600 outputs of two
complete Keccak-f[1600] rounds uses at least 1,614 AND gates.

The proof (`TwoRoundRank.result`, bundle
`df398645310a31758055c019e13af0985e4ad83c94dc47b72ee17cd38a45f07e`) has
three layers. (1) **Row templates:** for each of the 25 lanes, fifteen
pairs (`choices l s`) from two explicit tables (regular; special for
rare lanes 9, 14, 16, 19, 21) yield thirty probe directions per output
bit. (2) **The identity matrix (`observe`/`selector`):** fourth
differences of the masked two-round output along four probe directions
(`A j i`, `B j i 1`, `B j i 2`, `axis j t`) equal 1 if `i = t` and 0
otherwise, for every output bit `j` and every nonzero output mask; the
finite check behind it is `blockOK`/`blockRows`, verified in Lean by
`decide`. (3) **The prefix argument (`prefixForms`/`witnessBound`):**
each AND gate has two affine operands, so the first fourteen gates
depend on at most 2 x 14 = 28 scalar linear forms; their joint kernel
on a 30-dimensional probe space is nontrivial, so some detected
direction escapes the prefix, forcing 1,600 further gates:
14 + 1,600 = 1,614.

The audit re-derives all three layers independently in Python, without
re-running Lean or reusing pr-69's Lean code: the index machinery, the
`normalized` map, and a from-spec FIPS 202 Keccak implementation are
transcribed from the bundle definitions and FIPS 202.

## 2. Result 1: the 30x30 identity pattern reproduces exhaustively

I transcribed `idx`, `nb`, `thetaSource`, `choices`, `pairPoint`,
`test`, and `mate` exactly as defined in the bundle (including the
FIPS 202 rho offsets, which the check itself cross-validates: a wrong
rho table would break the pattern), and evaluated `blockOK` for every
lane `l` in 0..24 and every test `i` in 0..29.

**Result: 750/750 checks pass.** For each lane and test, the three
`pairPoint` side conditions hold and `pairPoint p (test l t)` equals
`some a` exactly when `i = t`, `none` otherwise, for all 30 values of
`t`. This is the complete finite certificate behind `blockRows`,
reproduced outside Lean.

## 3. Result 2: the fourth-difference identity holds on the normalized map

The `observe` theorem concerns the `normalized` two-round signal map
(`chi o theta o chi`, with round constants added at the two chi stages),
not directly the FIPS round function. I implemented it by direct
transcription (`fullChi`, `thetaTerm`, `coords`) and computed fourth
differences at the origin along the four probe directions
`A j i`, `B j i 1`, `B j i 2`, `axis j t` for output bit `j`.

**Result: 2,700/2,700 pairs pass.** For three output bits (17, 818,
1445 — lanes 0, 12, 22), the full 30x30 matrix over `(i, t)` is exactly
the identity. The check used the standard Keccak round constants
(RC[0], RC[1]); spot checks with zero round constants agree. This
confirms `observe`, including the rotation lifting (`liftedResponse`).

## 4. Result 3: the identity holds for the real two-round function

The `result` theorem connects the `normalized` map to the actual round
function through the linear change of coordinates `mixL` (theta, rho,
pi), via `pair`/`linBits`/`roundAt`: the real two-round function equals
`Y o mixL`, and `witnessBound` is applied to it with axes transformed
by `L = mixL^-1`. So the correct statement for the real function is
that fourth differences along the `mixL^-1`-images of the probe
directions form the identity matrix.

I implemented FIPS 202 Keccak-f[1600] from the specification and
validated it against the Keccak-256 empty-string vector (**match**). I
inverted `mixL` over GF(2) by Gauss-Jordan elimination on its 1600x1600
matrix (rank 1600; inverse verified on all 190 probe directions used).

**Result: 900/900 pairs pass.** For output bit 818, the full 30x30
matrix over `(i, t)` is exactly the identity. Separately, the
masked-output selector (`selector`) was checked on the normalized map
for 12 random output masks: **12/12 pass.**

## 5. Result 4: the 1,614 vs 1,606 anomaly is not a contradiction, and the method does not lift to three rounds

pr-69's two-round bound (1,614) exceeds pr-42's three-round bound
(1,606). Two observations resolve the tension:

- **No monotonicity is implied.** A circuit computing three rounds
  need not compute the two-round intermediate state, so a lower bound
  for the two-round function does not transfer to the three-round
  function for unrestricted, shared circuits. The two bounds are
  different certificates from different methods, and neither subsumes
  the other. pr-69's own verdict says the same for the full 24-round
  bound: the two-round result "does not improve the credited
  full-24-round lower bound, and cannot be summed across unrestricted
  shared circuits."
- **The method provably does not lift as stated.** pr-69's identity
  argument needs fourth differences to be *constant* (independent of
  the base point), which holds for the two-round map because it has
  degree 4. The three-round map has degree 8 (chi has degree 2 per
  round), so its fourth differences have degree 4 and generally depend
  on the base point. I tested this directly: for 10 sampled probe sets
  `(j, i)` on the real three-round function, the fourth difference at
  base points 0, `e_0`, and `e_777` differs across base points in
  **2/10** sets (e.g. `j = 98, i = 2` gives 0, 0, 1; `j = 888, i = 13`
  gives 0, 1, 0), so the constant identity-matrix argument fails at
  three rounds. A three-round extension would need eighth differences
  and a new probe design — the same kind of barrier analysis as
  pr-50/pr-52, which pin down where a construction stops.

The prefix counting also checks: 14 prefix gates x 2 operands = 28
linear forms < 30 probe directions, so the joint kernel is nontrivial,
and `suffixBound` then forces 1,600 further gates. I verified the
arithmetic and the logical chain (`prefixForms` -> `witnessBound` ->
`suffixBound`) by reading the Lean source; the numerical certificates
above are the independently recomputed parts.

## 6. Reproduction method

All checks run in plain Python (standard library only), deterministic,
in about one minute. `idx(x, y, z) = 64*(x%5 + 5*(y%5)) + z%64`;
`nb(i, dx)` moves `dx` lanes in x at the same row and bit.
`thetaSource`, `choices` (regular/special 15-entry tables, rare lanes
9, 14, 16, 19, 21), `pairPoint`, `test`, `mate` are copied verbatim
from the bundle, with FIPS 202 rho offsets. `normalized` is
`fullChi(thetaTerm(fullChi(coords, r1)), r2)` with `fullChi` as
`out_i = s_i + s_{nb i 2} + s_{nb i 1} * s_{nb i 2} + r_i` over GF(2).
A fourth difference along `d1..d4` at the origin is the XOR of `f`
over their 16 subset sums. For the real function, directions are first
transformed by `mixL^-1` (Gauss-Jordan over GF(2) on the 1600x1600
`thetaTerm` matrix; rank 1600). Keccak-f[1600] is implemented from
FIPS 202 and validated against the Keccak-256 empty-string vector. The
three-round control uses the same fourth differences on the three-round
map at base points 0, `e_0`, `e_777`.

Expected output of a faithful reimplementation: keccak256('') MATCH;
blockOK 750/750; normalized 30x30 identity 2700/2700; real two-round
30x30 identity via mixL^-1 900/900; masked-output selector 12/12;
three-round control 2/10 base-dependent; prefix arithmetic
14 x 2 = 28 < 30.

## 7. Limits and scope

This note is a confirmation audit, not a gap: no concrete flaw was
found in pr-69. It does not re-run Lean and does not re-verify pr-69's
formal proof, its `pr-26` dependency, its gate-ordering extraction from
pr-10's circuit, or the six-kernel check; those are taken on trust from
pr-69's submission record. The Python reproduction checks the
*computational certificates*, not the Lean kernel verification. The
identity matrices are verified for sampled output bits (three bits on
the normalized map, one bit on the real function), not all 1,600; the
`blockOK` check is exhaustive over all 25 lanes, and the masked-output
check covers 12 random masks. The three-round control covers 10 sampled
probe sets. pr-69 is already merged and credited (467 points), so this
audit is post-hoc; its value is lower than an audit of an open PR,
though the Section 5 barrier result is still new. No prior contribution
audits pr-69. This audit improves no bound and does not resolve the
configured objective (24-round proving cost).

## 8. Sources and prior art

- pr-69, "Every unrestricted circuit for two full Keccak rounds
  requires at least 1,614 AND gates" (bundle
  `df398645310a31758055c019e13af0985e4ad83c94dc47b72ee17cd38a45f07e`,
  record `pr-69-e89cce226fc5-1eac7212c72d`): the object of this audit.
- pr-42, three-round bound of 1,606: the comparator for Section 5.
- pr-29, prior two-round floor of 1,602 that pr-69 improves by twelve.
- pr-26, pr-69's direct evidence dependency (the 1,601 floor); not
  re-verified here.
- pr-44, 24-round bound of 1,606 that pr-69 does not improve.
- pr-66, "The degree-eight method behind pr-44's 1,606 bound is sharp
  at six gates": the audit-note genre model for this note.
- FIPS 202 (NIST SHA-3 standard): defines the Keccak round and lane
  order; the Keccak implementation here is written from it and
  validated against the Keccak-256 empty-string vector.
- Find and Boyar, "Multiplicative Complexity of Vector Valued Boolean
  Functions" (NIST pub 919080): the XOR-AND framework.
