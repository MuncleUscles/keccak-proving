# The eighth-difference method saturates at 1,606: the degree ladder, a seven-gate witness, and the nine-direction obstruction

**Status: DRAFT — not submitted.** Prepared 2026-12-05 for `research/notes/eighth-diff-1606-saturation.md`
(with matching `research/submissions/eighth-diff-1606-saturation.json`).
Target: keccak-proving research note, `verification: "not-formal"`, dependency pr-42.

## 0. Summary

pr-42 proves that three rounds of Keccak-f[1600] need at least **1,606** binary AND gates
in the unrestricted XOR–AND model (the two-round analog is 1,602, pr-29). The known
upper bound is a 4,800-gate circuit (three 1,600-gate rounds), leaving a gap of
**3,194** gates. This note audits whether the eighth-difference method itself can
close any of that gap. It cannot. The bound decomposes as

    1,606 = 1,600 (rank) + 6 (free gates),

and **both components are maximal within the method**, while the probe order 8 is
maximal too:

1. **Rank 1,600 is maximal.** The probe recovers every one of the 1,600 output-mask
   coordinates (the identity matrix in pr-42's `allRows` / `outRank`), so its image
   is the whole 1,600-dimensional output space. There is no 1,601st coordinate to
   recover.
2. **Six free gates is maximal.** In the cost model, gate `k` has algebraic degree at
   most `k + 2` (Lemma 1: pr-42's `GateDegree.degree`). An eighth-difference probe
   annihilates degrees ≤ 7, i.e. exactly the first six gates. The seventh gate sits
   at degree 8, and Proposition 2 exhibits a legal seven-gate prefix on pr-42's own
   cube 0 whose seventh gate has eighth difference **1** while the first six have
   eighth difference **0**. So no degree-based argument can extend pr-42's
   `earlyZero` to a seventh gate.
3. **Probe order 8 is maximal.** Every nonzero linear combination of three-round
   output bits has algebraic degree **exactly 8** (Theorem 3: degree ≥ 8 by pr-42's
   recovery, degree ≤ 8 by the per-round doubling bound). A ninth finite difference
   of any degree-≤8 function is identically zero, so no probe with ≥ 9 directions
   can recover any mask coordinate.

Consequence: **the eighth-difference method saturates at 1,606.** The 3,194-gate gap
to the known 4,800-gate three-round upper bound is unreachable by more directions,
a finer count, or a better rank argument inside this method. Any improvement needs
a new probe family (§5). This note does not prove 1,607 false, does not show 1,606
achievable, and does not improve the 4,800 upper bound.

## 1. What pr-42 proves, and where the number 1,606 comes from

pr-42's selected theorem (`ThreeRoundBound.result`, artifact
`research/artifacts/three-round-keccak-1606.json`) states, for every choice of three
64-bit round constants `r s t`:

- `MCGe (triple r s t) 1606`: every program computing three Keccak rounds needs at
  least 1,606 binary AND gates.
- For each of the 1,600 mask coordinates `j`, 25 eight-dimensional input cubes
  whose 256-corner eighth differences recover the `j`-th coordinate of every
  output mask (`sample`, `allRows`, `outRank`).
- Any set of gate signals containing every gate with a nonzero eighth difference at
  the origin has at least 1,600 members.

The count (`countLate`) has exactly two ingredients:

- `earlyZero`: the first six chronological gates `g 0 … g 5` of any program have
  eighth-difference sum 0 — the probe annihilates them.
- `count`: the remaining gates, restricted by the probe, must span all 1,600 unit
  vectors, so at least 1,600 of them are needed.

Hence 1,606 = 1,600 + 6. The audit below checks each of the three knobs — rank,
free gates, probe order — for slack.

## 2. Lemma 1 — the degree ladder: gate k has degree at most k + 2

Work in pr-42's cost model: a program is a sequence of gates `G₀, G₁, …` where
`Gₖ = uₖ · vₖ` and `uₖ, vₖ` are affine (XOR) combinations, with **constant**
coefficients, of `1`, the input bits, and `G₀ … Gₖ₋₁` (pr-42's `AffineWire`,
reusing pr-16's gate model).

The ladder is pr-42's `GateDegree.degree` theorem (proved there by induction on the
gate index, peeling one chronological gate at a time and using Boolean idempotence
`G² = G` to collapse repeated factors): a product of `r` affine wires after `m`
AND gates has degree at most `m + r`. A gate is a product of two affine wires, so
`deg Gₖ ≤ k + 2`. The first cases show the mechanism:

- **k = 0.** `u₀, v₀` are affine in the inputs, so `deg G₀ ≤ 2`.
- **k = 1.** `u₁ = a + c·G₀`, `v₁ = b + d·G₀` with `a, b` affine and `c, d ∈ {0,1}`
  constants. Using `G₀² = G₀`, `G₁ = ab + (ad + bc + cd)·G₀`, so `deg G₁ ≤ 3`.
- **k = 6.** `deg G₆ ≤ 8`, with equality attainable (§3).

So the probe, which annihilates degrees ≤ 7, provably annihilates `G₀ … G₅` and
provably cannot be extended by degree alone: `G₆` sits exactly at degree 8, the
probe's order.

## 3. Proposition 2 — a seven-gate witness: the seventh gate survives the probe

The bound `deg G₆ ≤ 8` is tight, and the seventh gate's eighth difference can be
nonzero — on pr-42's own cube 0, not just in the abstract gate model. Cube 0's eight
input-bit positions (from pr-42's `sites`, `slot`, `position`) are:

| cube bit `t` | input bit (lane, bit) |
|---|---|
| 0 | (1, 40) |
| 1 | (2, 40) |
| 2 | (2, 41) |
| 3 | (3, 41) |
| 4 | (2, 42) |
| 5 | (3, 42) |
| 6 | (19, 0) |
| 7 | (15, 0) |

These eight (lane, bit) pairs are distinct, so on cube 0 each of these input bits
equals exactly one cube-bit variable `x_t` (pr-42's `choice`/`mask`: input bit
`(slot 0 t, position 0 t)` at cube point `p` is `p.testBit t`). The cube-to-input
map is injective affine (pr-42's `lifted` plus `linearStep` bijectivity, and the
eight distinct bits recover `p`), so its coordinate functions — the gate-input
bits — span all affine functions on the cube; hence each `x_t` is an affine
combination of gate-input bits, i.e. an affine wire. The legal seven-gate prefix

    G₀ = x₀·x₁
    G₁ = G₀·x₂
    G₂ = G₁·x₃
    G₃ = G₂·x₄
    G₄ = G₃·x₅
    G₅ = G₄·x₆
    G₆ = G₅·x₇

(`Gₖ` is legal: its operands are `x_{k+1}`, an affine wire, and `G_{k-1}`, a
previous gate.) The eighth difference is the XOR (sum mod 2) over the 256 cube
points:

| gate | monomial | # points = 1 | D₈ |
|---|---|---|---|
| `G₀ = x₀x₁` | degree 2 | 64 | **0** |
| `G₁` | degree 3 | 32 | **0** |
| `G₂` | degree 4 | 16 | **0** |
| `G₃` | degree 5 | 8 | **0** |
| `G₄` | degree 6 | 4 | **0** |
| `G₅` | degree 7 | 2 | **0** |
| `G₆ = x₀···x₇` | degree 8 | **1** (only `p = 255`) | **1** |

`G₆` is the indicator of the all-ones cube point, so its eighth difference is 1.
The counts are exact (a degree-`d` monomial in 8 variables is 1 on exactly
`2^(8-d)` points); they were also checked by brute force over all 256 cube points,
which additionally confirms `deg Gₖ = k+2` and that `D₈(G₆) = 1` while
`D₈(Gₖ) = 0` for `k ≤ 5`.

**Corollary.** No degree-based argument can extend pr-42's `earlyZero` to a seventh
gate: for *any* eight directions, the eighth difference annihilates degrees ≤ 7 and
no more in general, and the seventh gate attains degree 8 with nonzero eighth
difference. The "6" in `1,606 = 1,600 + 6` is forced by the degree ladder. Because
the witness sits on pr-42's own cube 0, this also rules out a cube-geometry-specific
degree argument for a seventh free gate on that cube.

## 4. Theorem 3 — nine directions see nothing: output degree is exactly 8

**Degree-exactness (corollary of pr-42, not new).** Every nonzero linear combination
of three-round output bits has algebraic degree exactly 8:

- Degree ≥ 8: if a weighted output signal had degree ≤ 7, its eighth difference
  would be 0 — but pr-42's recovery gives a nonzero eighth-difference sum for the
  identity matrix (`allRows`), so some output has degree ≥ 8.
- Degree ≤ 8: the per-round doubling bound — chi has degree 2, so three rounds have
  degree ≤ 2³ = 8 (Keccak-reference-3.0 §4, as cited in pr-42's prior art).

**Nine-direction obstruction.** Each finite difference drops the algebraic degree by
at least 1, so the ninth finite difference of any degree-≤8 function is identically
zero. Hence a probe with nine (or more) directions reads 0 on *every* output signal
and cannot recover any mask coordinate. The threshold is exact: `D₉(x₀···x₇) ≡ 0`
while `D₉(x₀···x₈) = 1` along nine directions — a ninth difference first sees
something at degree 9, and the outputs sit one below it, at degree 8.

So the probe order 8 is maximal: 7 directions cannot separate degree-8 outputs from
degree-7 gates (a seventh difference annihilates only degrees ≤ 6, leaving `G₅`
visible and breaking the count — it would give only 5 free gates, i.e. 1,605), and
9 directions see nothing at all.

## 5. Saturation, and what a better method would need

| component | value in pr-42 | maximum within the method | why |
|---|---|---|---|
| rank | 1,600 | 1,600 | all output coordinates recovered; no 1,601st exists |
| free gates | 6 | 6 | degree ladder + seven-gate witness (§2–3) |
| probe order | 8 | 8 | degree-8 outputs; 9th differences vanish (§4) |

Therefore **1,606 is the ceiling of the eighth-difference method**. The 3,194-gate
gap to the known 4,800-gate three-round upper bound cannot be closed by more
directions, a finer count, or a better rank argument inside this method.

A method that beats 1,606 would need a probe — a test functional `T` on signals —
that (a) vanishes on the first six gates of every program, (b) is nonzero on a
1,600-dimensional space of output signals, and (c) vanishes on the seventh gate too.
Since both the seventh gate and the outputs sit at degree 8, (c) would have to
distinguish them by something other than degree. Whether such a functional exists
is open. This is a direction for future work, not a claim of this note.

## 6. Limitations

- This note proves saturation **of the eighth-difference method** (pr-42's method).
  It does not prove that 1,607 is false, and does not rule out a stronger three-round
  bound proved by a different method.
- The seven-gate witness lives on pr-42's cube 0 with the eight input bits listed in
  §3. It shows no *degree-based* argument can force the seventh gate to vanish on
  that cube; the degree ladder itself is cube-independent, but a proof using Keccak
  structure beyond degree on other cubes is not ruled out.
- All computations are exact: the parity counts in §3 are hand-checkable; the
  brute-force check over the 256 cube points confirms them.
- The note does not show 1,606 achievable, does not improve the 4,800-gate upper
  bound, and says nothing about the full 24-round permutation beyond noting that
  pr-44's 1,606 bound uses the same degree argument and is subject to the same
  saturation.

## 7. Prior art

- pr-42, "Prove that three Keccak rounds require at least 1,606 binary AND gates"
  (credited): the construction whose method this note audits — the 25 cubes, the
  eighth-difference probes, and the `earlyZero` + `count` argument.
- pr-29, "Raise the unrestricted two-round Keccak AND lower bound to 1,602 using
  independent fourth differences" (credited): the two-round analog; the saturation
  audit in the companion note (PR #53) follows the same three-knob pattern.
- pr-16, "Prove the 1,600-AND lower bound for two consecutive Keccak rounds"
  (credited): the circuit semantics and gate model that pr-42 builds on.
- Keccak-reference-3.0 §4 (Bertoni, Daemen, Peeters, Van Assche): algebraic degree
  and the per-round doubling upper bound (degree ≤ 8 after three rounds).
- FIPS 202 (NIST): defines the 25-lane round mapping targeted by the track.
- Find–Boyar, "Multiplicative Complexity of Vector Valued Boolean Functions":
  the XOR–AND complexity framework (cited by pr-42).
