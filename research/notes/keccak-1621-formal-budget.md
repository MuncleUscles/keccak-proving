# The 1,621 Keccak lower bound is known but its direct sample certificate exceeds the Policy v7 formalization budget

## Claim

The 1,621-AND lower bound for 24-round Keccak-f[1600] is mathematically credited as a
computational research note (PR #257). The open milestone
`keccak-f1600-24r-circuit-lower-1621` (`keccakF_xor_and_circuit_ge_1621`, statement hash
`c84700c9…`) asks for a Lean proof. The only formal route on this track is the degree-rank
sample certificate: evaluate the 1,600 outputs on an affine cube of `2^n` inputs, take the ANF
coefficients at masks of weight at least `W`, and show the output coefficient matrix has rank
1,600, giving `g >= 1600 + (W - 2)`.

The credited formal 1,613 rung (PR #476) evaluates `2^19 = 524,288` cube points and its
preflight reports **2,242 s** of verifier time. The 1,613 run passed even though 2,242 s already exceeds the nominal 1,100 s budget, so the
nominal budget is not the binding constraint at 2^19; it is far past it at 2^26. The 1,621 rung
needs `n = 26` (`2^26 = 67,108,864` points). More strongly, PR #423's credited formal theorem
`KeccakSamples.keccak_certificate_coverage` proves that **any** valid sample set for this route
has at least `36,373,369` points (every radius-three Hamming ball must contain 1,600 samples).

At the 1,613 rate that is `36,373,369 / 524,288 = 69.38` times the sample work and at least
`69.38 * 2,242 s = 155,550 s`, about **43 hours**, before the six-kernel export, the `decide`
reflection terms, and the 2 MiB closure are counted. Policy v7 nominally allows 1,100 s of verifier time (PR #476 already used 2,242 s),
a 32,768-byte rendered statement, a 250,000-byte bundle source, and a 2,097,152-byte closure.
The direct `n = 26` rung is therefore not formalizable under the current policy. A compact
certificate (pooled affine restrictions, as PR #228 sketches, or a symbolic rank argument that
does not enumerate every sample) is required to close the milestone.

## Evidence and reproduction

- **1,613 formal cost:** PR #476 (`keccak-f1600-24r-lower-1613-packed-moments`), preflight
  comment: *6-checker passed · elapsed verifier time 2,242 s · statement 1,765 / 32,768 B*.
  The bundle is `167,349 B` of Lean over `Cube 19`; it packs `2^19` points into 64 tiles of
  `8,192` points (`Tiles := Vector Nat 64`, `packed f = Balanced.packF f 8192 [6]`).
- **1,621 certificate:** PR #257, exact GF(2) rank 1,600 over `2,952` weight-`>= 23` masks on
  the 26-bit cube (`M(26,23) = 2,600 + 325 + 26 + 1 = 2,952`); its Python pipeline writes a
  `13,421,772,800`-byte truth table and takes about 33 minutes on four CPUs.
- **Sample lower bound:** PR #423, `KeccakSamples.keccak_certificate_coverage`
  (credited formal, 150 points): every valid radius-three-covering sample set has
  `|S| >= 36,373,369`.
- **Scaling:** `36,373,369 / 524,288 = 69.38`; `69.38 * 2,242 s = 155,550 s = 43.2 h`.
- **Independent certificate check:** the Appendix script of PR #257 run locally as
  `python3 bound.py 26 23` prints `masks=2952 rank=1600 bound=1621`, reproducing PR #257's headline
  rank with an independent implementation.

## Why this is not just a size complaint

The `2^19` formal proof already needs two orders of magnitude of elaboration: each of the 64
tiles runs the full 24-round permutation on an `8,192`-bit packed word (`fast`), the
`ExactArchive` computes 50 packed moments per tile, and 48 `eval%`/`decide +kernel` blocks
check them. The `n = 26` rung multiplies the packed-word width by `2^7` (or the tile count by
`2^7`), so every one of those kernel blocks grows by the same factor. No rearrangement of the
existing source changes the `2^n` sample count: PR #423 shows the route itself needs
`>= 36.3 M` samples. The milestone therefore needs a mathematically different certificate, not
a larger bundle.

## Limitations

This note does not prove `keccakF_xor_and_circuit_ge_1621`; it shows that the direct
degree-rank sample certificate cannot fit Policy v7. The obstruction is specific to the
sample/rank route and to the stated budget; a pooled or symbolic certificate, a policy change,
or a different lower-bound technique could still close the milestone. The 2,242 s figure is the
preflight summary for PR #476; per-checker times may differ.
