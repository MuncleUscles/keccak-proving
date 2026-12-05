# A 1,601-AND lower bound for the full-state two-block keccak256 sponge

## Summary

We prove the first multiplicative-complexity lower bound for a multi-block
Keccak sponge: the full-state two-block `keccak256` sponge (48 rounds,
`pad10*1`, rate 1088) requires at least **1,601 binary AND gates**, when the
first block is fixed to the zero block and the second block varies. The bound
is obtained by transferring pr-19's rank certificate for the single
permutation to the sponge: pr-19's 1,667 x 1,667 evaluation matrix stays
invertible after translating its 11-variable input subspace by the fixed
first-block state `s1 = keccakF(0)`. We verify this by exact GF(2) rank
computation (rank 1,667, reproduced below), and we reproduce pr-19's own
certificate (rank 1,667) with the same code as a sanity check. The bound is
1,601, not above 1,602: it matches the single-permutation bound, and the
rank computation shows the rank method cannot push the two-block sponge
past 1,601 for a generic first block (random first blocks give rank
1,665-1,667, i.e. bounds 1,599-1,601). The track's §3 target of a
strictly-greater-than-1,602 two-block lower bound therefore still needs a
genuinely new technique; this note establishes the 1,601 floor and
pinpoints exactly where the rank method stops.

## 1. Background

The Keccak track's Wave 2 goal (§3 of the README) asks for a multi-block
`pad10*1` `keccak256` lower bound `MCGe > 1,602` for the two-block sponge
(48 rounds), or a sub-76,800-AND two-block circuit. The nearest prior work
is:

- pr-31 (`keccak256-pad10-multiblock-sponge`, credited): the multi-block
  sponge equals the FIPS 202 sponge on `M || pad10*1`; it gives the sponge
  definition, the permutation count, and pad injectivity, but no lower
  bound for the sponge itself.
- pr-19 (`full-keccak-rank-certificate`, credited): the full 24-round
  permutation `keccakF` needs at least 1,601 AND gates, via a rank
  certificate (a 1,667 x 1,667 evaluation matrix shown invertible) plus a
  first-gate degree witness.
- pr-29 (credited): two rounds need at least 1,602 AND gates (fourth
  differences). pr-42 (credited): three rounds need at least 1,606.
- pr-41 (open PR): a 75,456-AND two-block digest witness — an *upper*
  bound for the two-block digest, not a lower bound.

No prior contribution gives any lower bound for a multi-block sponge. This
note supplies the first one (1,601, full-state output).

## 2. The function

Let `P = keccakF` be the 24-round Keccak-f[1600] permutation and let `emb`
embed a 1,088-bit block into the rate (lanes 0..16), capacity lanes 17..24
zero. The full-state two-block sponge is

```
S(m1, m2) = P( P(emb(m1)) XOR emb(m2) )
```

with `m1, m2` each 1,088 bits and output the full 1,600-bit state. Fix the
first block to zero, `m1 = 0`, and write `s1 = P(emb(0)) = P(0)`, a fixed
1,600-bit constant. The restricted function is

```
F0(m2) = P( s1 XOR emb(m2) )
```

`F0` is a restriction of `S` (fixing `m1 = 0`), so any circuit computing
`S` computes `F0`, hence `MC(S) >= MC(F0)`. It suffices to bound `F0`.

## 3. The transfer

pr-19's certificate works on an 11-variable affine subspace of the
permutation input: lane 0 holds the 11 variables (bits 0..10), lanes 1..24
are zero. Call this subspace `U`. On `U`, pr-19 evaluates `P` at 1,667
sample points (the 11-bit vectors defined by its `varMask` patterns, with
a one-bit correction at sample 1,663) and forms the 1,667 x 1,667 matrix
whose rows are the 67 low-degree monomials (`1`, the 11 variables, the 55
pairwise products) and the 1,600 output bits. The Lean proof shows this
matrix is invertible. Its `lower_of_tests` lemma then gives `MCGe P 1601`:
the span of the outputs modulo the degree-<=2 monomials has dimension
1,600, each AND gate after the first contributes at most one dimension,
and the first gate contributes nothing (its output is a product of two
affine functions, hence degree <= 2, hence inside the span of the 67 low
rows).

The same argument applies to `F0` provided the translated matrix is
invertible. The translation is: the input subspace for `F0` is
`s1 XOR U` (the same 11 variables in lane 0, all other lanes equal to the
corresponding lanes of the constant `s1`). The low rows (the 67 monomials
in the 11 variables) are unchanged; only the 1,600 output rows change
(they are now `P` evaluated at `sample XOR s1`). The `lower_of_tests`
argument is generic over the function being computed: it uses only the
circuit structure (first-gate degree, gate-span dimension count) and the
invertibility of the row matrix. So if the translated 1,667 x 1,667
matrix is invertible, `MCGe F0 1601` follows by the identical argument,
and hence `MCGe S 1601`.

## 4. The computation

We replicate pr-19's certificate exactly in Python (bit-exact Keccak-f[1600],
verified against the four known-answer tests of pr-31) and compute the GF(2)
rank of the 1,667 x 1,667 matrix in both the untranslated and the translated
case.

Sample construction (exactly pr-19's `varMask`/`inputLane`): for variable
`i` in 0..10, `step = 2^i`,

```
ordinary(i) = ( ((2^2048 - 1) / (2^step + 1)) << step ) mod 2^1667
varMask(i)  = ordinary(i)  if bit i of 1663 == bit i of 1667
              ordinary(i) XOR 2^1663  otherwise
```

Sample `u` (0 <= u < 1667) has variable `i` equal to bit `u` of
`varMask(i)`; its input state has lane 0 equal to the resulting 11-bit
vector and lanes 1..24 zero. The translated sample is that state XOR `s1`.

Results (exact GF(2) rank of the 1,667 x 1,667 matrix, rows = 67 low rows +
1,600 output rows, columns = 1,667 samples):

| case | rank | implied bound |
|---|---|---|
| untranslated (pr-19 reproduction) | 1,667 (full) | 1,601 (reproduces pr-19) |
| translated, `m1 = 0` (`s1 = P(0)`) | 1,667 (full) | **1,601 for `F0`, hence for `S`** |
| translated, random first block #1 | 1,665 | 1,599 |
| translated, random first block #2 | 1,667 | 1,601 |
| translated, random first block #3 | 1,666 | 1,600 |
| translated, random full state | 1,666 | 1,600 |

The untranslated reproduction confirms the method (it recovers pr-19's
invertible matrix exactly). The `m1 = 0` translation is also full rank, so
the certificate transfers and `MC(S) >= 1,601`. The random-translation rows
show the rank is sensitive to the first block: it varies over 1,665-1,667,
so the rank method yields 1,599-1,601 depending on the fixed first block,
and 1,601 is the best it gives. This is consistent with the analysis that
difference-based methods saturate on the 48-round sponge (its degree
explodes past any fixed difference order) and that the output-dimension
rank caps at 1,600 for full-state output.

## 5. What is original

pr-19 proved the rank bound for the single permutation; pr-31 defined the
multi-block sponge but proved no lower bound for it. No prior contribution
applied a rank certificate to the sponge, and the transfer was not
automatic: translating the input subspace by a fixed state changes every
output row, and the matrix could have lost rank (as the random-translation
rows show it does for other first blocks). The new content is (a) the
identification that the transfer is possible for the zero first block,
(b) the exact rank verification (1,667) that makes the transfer rigorous,
and (c) the measured sensitivity (1,665-1,667) that pins down the limit of
the rank method for the sponge. The proof reuses pr-19's `lower_of_tests`
argument (cited as a dependency) and pr-31's sponge definition; the rank
computation is ours.

## 6. Limitations

- The bound is 1,601, equal to the single-permutation bound. It does not
  reach the §3 target of strictly above 1,602, and it does not separate
  the two-block sponge from the single permutation.
- The bound is proved for the first block fixed to zero. For a generic
  fixed first block the same method gives 1,599-1,601 (see the table); the
  clean 1,601 statement is for `m1 = 0`.
- The bound is for full-state output (1,600 bits). It says nothing about
  the 256-bit squeezed digest, whose output-dimension rank is at most 256.
- The rank computation is exact but computational (Python, GF(2) rank of
  a 1,667 x 1,667 matrix); it is not a Lean formalization. A formal Lean
  artifact would redo pr-19's packed machinery with the translated input;
  that is left as follow-up work.
- This does not address the §3 upper-bound target (sub-76,800-AND
  two-block circuit) or the GKR/sumcheck reduction (§4).

## Appendix: reproduction

The computation uses a bit-exact Python Keccak-f[1600] (round constants,
rho offsets, theta/rho/pi/chi/iota; verified against pr-31's four
known-answer tests for the empty, 135-, 136- and 272-byte inputs). The
matrix is built as in Section 4 (67 low rows + 1,600 output rows, one
column per sample) and its GF(2) rank is computed by Gaussian elimination
on Python integers (bit-packed rows). Running the same script with the
translation disabled reproduces pr-19's rank 1,667; enabling the
translation by `s1 = keccakF(0)` gives rank 1,667 for the two-block
sponge with first block zero.
