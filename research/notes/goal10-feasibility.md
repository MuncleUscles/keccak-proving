# Why Goal10 (`MCLe keccakF 38399`) has no sub-38,400 construction in sight: degree doubling, the pr-57 digest restriction, and what a refutation would require

## Summary

Goal10 asks for `MCLe keccakF 38399`: a straight-line program computing the
full 24-round Keccak-f[1600] permutation with at most 38,399 AND gates (XOR,
NOT and constants free) — exactly one AND fewer than the 38,400-AND
composition of pr-10. This note argues that no such circuit exists, or at
least that no route to one is visible, and pins down exactly what would be
needed to settle the question either way:

1. **pr-57 does not compete with Goal10.** Its 37,056-AND theorem is about
   the restricted keccak256 *digest*, which reads only lanes 0–3 of the
   final state. The full permutation must output all 25 lanes, so its last
   round alone needs all 1,600 ANDs. The readout-locality trick cannot
   extend to `keccakF`.
2. **Algebraic degree doubles every round, and each round's chi ANDs are
   fresh gates.** A chi AND in round `r+1` multiplies two degree-`2^r`
   functions; its product has exact degree `2^(r+1)` and equals no AND
   computed in any earlier round, nor any XOR-combination of earlier ANDs.
   So no AND can be reused across rounds, and the 38,400 composition cannot
   be beaten by sharing gates between rounds.
3. **The ledger agrees.** Lower bounds keep climbing toward the composition
   value, not away from it: 2 rounds >= 1,614 (pr-69), 3 rounds >= 1,606
   (pr-42), 24 rounds >= 1,606 (pr-44). The open gap is [1,606 .. 38,400],
   and the best known full-permutation upper bound is still pr-10's 38,400.
4. **What would settle it.** A refutation — proving `MCGe keccakF 38400` —
   needs the 24-round version of the rank/dimension argument, formalized.
   A construction would need a mechanism the degree argument rules out: a
   degree drop in some chi input, i.e. an exact algebraic relation among
   lanes. Section 5 states the precise missing lemma.

This is a written argument, not a Lean proof. Sections 2 and 4 rest on
credited records and elementary GF(2) algebra; Section 3 is a plausibility
case whose one gap is stated explicitly in Section 5.

## 1. Exact statements

Cost model A (pr-10, `research/artifacts/keccak-f1600-and-circuit.json`,
credited 600 points): an XOR-AND straight-line program (SLP) over GF(2);
XOR, NOT and constants are free; cost is the number of AND gates. `MCLe f n`
means such a program computing `f` with at most `n` ANDs; `MCGe f n` means
every such program needs at least `n` ANDs.

- **Goal10** (`Goal10_KeccakUpper`): `MCLe keccakF 38399` — the full
  24-round Keccak-f[1600] permutation in at most 38,399 ANDs.
- **Baseline, Goal2 (pr-10, credited):** `MCLe keccakF 38400` = 24 rounds
  x 1,600 ANDs. In each round, theta/rho/pi/iota are linear (free) and chi
  needs 1,600 ANDs: chi computes `y_i = x_i XOR ((NOT x_{i+1}) AND x_{i+2})`
  on each of 25 lanes x 64 bits.
- **Single-round optimality, Goal4 (pr-13, credited):** every SLP computing
  one full Keccak round needs >= 1,600 ANDs.

So Goal10 asks to save a single AND somewhere across 24 rounds — the
smallest possible improvement over the composition.

## 2. pr-57 is about the digest, not the permutation

pr-57 (credited 300/300) is titled "The last AND layer of a keccak round
costs 256 gates on the 4 lanes keccak256 reads, so one permutation read
through 256 bits costs 37,056, not 38,400". Its native record states the
read-out extension lemma exactly: for every wire program `w` with a
time-ordered AND layer of `k` gates, appending chi on lanes 0–3 only yields
a program with `ReadOut Fout (k + 256)`, where the added cost is exactly
256 = 4 x 64 AND gates, one per appended chi output bit; and "the 21 lanes
that keccak256's 256-bit squeeze never reads contribute no AND gates at all:
21 * 64 = 1,344 fewer than a full round". Applying the lemma to 23 rounds
(`k` = 1,600 x 23 = 36,800) gives 37,056 for one permutation read through
256 bits, against pr-10's 38,400. The same bundle machine-checks the
two-block keccak256 sponge at 75,456 = 2 x 38,400 - 1,344.

Why the saving exists for the digest and not for the permutation: the digest
reads only lanes 0–3 (256 bits) of the final state, so in the last round the
chi ANDs whose outputs feed only unread lanes can be omitted: 1,600 - 256 =
1,344 ANDs saved in the last round. The full permutation `keccakF` must
output all 25 lanes (1,600 bits), so its last round alone needs all 1,600
ANDs — single-round optimality (pr-13) applies to the full round, and no
lane is unread.

Consequences:

- pr-57's 37,056 < 38,399 does **not** imply Goal10. The two statements are
  about different functions (`F1`, the keccak256 digest, vs `keccakF`, the
  full permutation).
- The readout-locality trick is exhausted by the digest: it saves ANDs only
  in the last round and only for unread outputs. It cannot be iterated
  (there is no "second-to-last round" readout) and it cannot touch the
  first 23 rounds.
- No Goal10 submission exists in the ledger (`pnp list`, 35 records,
  checked 2026-12-05).

## 3. Degree doubling: every round's chi ANDs are fresh gates

Let `deg(f)` denote algebraic degree over GF(2), i.e. the degree of `f` as a
polynomial in the 1,600 input bits.

**Lemma (degree doubling).** Suppose every lane bit entering round `r+1`
has exact degree `2^r`. Then every lane bit leaving round `r+1` has exact
degree `2^(r+1)`.

*Proof sketch.* Chi computes `y_i = x_i XOR ((NOT x_{i+1}) AND x_{i+2})`.
With inputs of exact degree `d = 2^r`, the product term `(NOT x_{i+1}) AND
x_{i+2}` has exact degree `2d`: its top homogeneous part is the product of
the two inputs' top homogeneous parts, which is nonzero because the
polynomial ring over a field is a domain — there is no cancellation — and
`NOT` only adds a constant, which does not change the top part. Since
`2d > d`, XOR-ing with `x_i` (degree `d`) cannot cancel the degree-`2d`
part. Theta/rho/pi/iota are affine maps, so they preserve degree. Base case:
the input bits have degree 1. By induction, outputs after 24 rounds have
degree `2^24`.

**Corollary (fresh gates).** Consider a chi AND in round `r+1`. It computes
`(NOT a) AND b` where `a, b` are degree-`2^r` functions (the chi inputs
after theta/rho/pi). Its product has exact degree `2^(r+1)`. Any AND
computed in an earlier round `r' <= r` computes a product of degree at most
`2^(r'+1) <= 2^r < 2^(r+1)`, and any XOR-combination of earlier ANDs has
degree at most `2^r`. So the round-`(r+1)` product equals no earlier AND and
no XOR-combination of earlier ANDs: it needs its own gate. Within a round,
pr-13 already proves the 1,600 ANDs are all necessary. Hence all
24 x 1,600 = 38,400 ANDs are pairwise distinct, necessary gates — no
cross-round sharing is possible, and no gate can be saved by reuse.

**The gap, stated honestly.** The lemma's induction step assumes every lane
bit *entering* each round has exact degree `2^r`. Chi outputs have exact
degree given exact-degree inputs, but between chi and the next chi the state
passes through theta, which mixes lanes linearly: a linear combination of
degree-`2^r` functions could in principle have lower degree if the top
homogeneous parts cancel. The argument therefore rests on one unproven
lemma: **every chi input in every round has exact degree `2^r`.** This note
does not prove that lemma — it identifies it as the precise point where the
fresh-gates argument would need to be closed. A construction beating 38,400
would have to *exhibit* such a degree drop (or another reuse mechanism the
degree argument misses): the phenomenon the missing lemma rules out is
exactly the phenomenon a construction would need.

## 4. The ledger picture

Credited lower bounds on the AND cost of full Keccak rounds (all in
`pnp list`, 35 records):

| Rounds | Lower bound | Record |
| --- | --- | --- |
| 1 | 1,600 | pr-13 |
| 2 | 1,600 | pr-16 |
| 24 | 1,601 | pr-19 |
| 2 | 1,602 | pr-29 |
| 2 | 1,614 | pr-69 |
| 3 | 1,606 | pr-42 |
| 24 | 1,606 | pr-44 |

The lower bounds climb toward the composition value, not away from it, and
the best known full-permutation upper bound has not moved since pr-10's
38,400. No sub-composition construction is known at any scale — the track
README's equivalent "sub-3,200 2-round circuit" is equally open. From both
sides, the gap [1,606 .. 38,400] is wide open, but the trend is against
Goal10: lower bounds rise, the upper bound stands still.

## 5. What would settle Goal10

Two routes, and only two:

**(a) Refutation: prove `MCGe keccakF 38400`.** This needs the 24-round
version of the rank/dimension argument, formalized. The 2-round version took
pr-16/pr-19/pr-29 with finite-subspace certificates; scaling that
machinery to 24 rounds is a major research project. The natural first step
is the missing lemma of Section 3 (exact degree of every chi input in every
round): if it holds, the fresh-gates argument becomes a proof of
`MCGe keccakF 38400` when combined with pr-13's per-round optimality and
the degree accounting above.

**(b) Construction: a sub-38,400 circuit.** This would need a degree drop in
some chi input — an exact algebraic relation making some lane combination
lower-degree — or a sharing the degree argument misses. Any such
construction would itself be a major result: it would exhibit the first
cross-round AND reuse in Keccak and refute the missing lemma of Section 3.

Either way, this note's contribution is to close the "pr-57 already did it"
confusion, to give the degree argument in checkable form, and to state the
exact lemma that decides the question.

## 6. Limitations

- This note is **not** a Lean proof and does not prove `MCGe keccakF 38400`.
- The degree argument is pen-and-paper algebra over GF(2); the exact-degree
  lemma for chi inputs (Section 3) is unproven, and a construction exploiting
  a degree drop or algebraic relations among chi inputs is not ruled out.
- pr-57's scope is taken from its credited native record (statement
  `MCAtMost F1 37056`, read-out extension lemma, 300/300 credited); this
  note does not re-verify pr-57's Lean proof.
- The ledger and open-PR checks are as of 2026-12-05 (`pnp list`, 35
  records; 12 open PRs against `research`, none on Goal10 feasibility).

## References

- pr-10, "Construct a 38,400-AND straight-line circuit for the full
  Keccak-f[1600] permutation" (credited 600) —
  https://github.com/MuncleUscles/keccak-proving/pull/10
- pr-13, "Prove the exact 1,600-AND complexity of one Keccak round with
  sparse mixed-difference probes" (credited) —
  https://github.com/MuncleUscles/keccak-proving/pull/13
- pr-16, "Prove the 1,600-AND lower bound for two consecutive Keccak
  rounds" (credited) —
  https://github.com/MuncleUscles/keccak-proving/pull/16
- pr-19, "Prove that the full 24-round Keccak permutation requires at least
  1,601 binary AND gates" (credited) —
  https://github.com/MuncleUscles/keccak-proving/pull/19
- pr-29, "Raise the unrestricted two-round Keccak AND lower bound to 1,602
  using independent fourth differences" (credited) —
  https://github.com/MuncleUscles/keccak-proving/pull/29
- pr-42, "Prove that three Keccak rounds require at least 1,606 binary AND
  gates" (credited) —
  https://github.com/MuncleUscles/keccak-proving/pull/42
- pr-44, "All 24 rounds of Keccak-f[1600] need at least 1,606 binary AND
  gates" (credited) —
  https://github.com/MuncleUscles/keccak-proving/pull/44
- pr-57, "The last AND layer of a keccak round costs 256 gates on the 4
  lanes keccak256 reads, so one permutation read through 256 bits costs
  37,056, not 38,400" (credited 300/300) —
  https://github.com/MuncleUscles/keccak-proving/pull/57
- pr-69, "Every unrestricted circuit for two full Keccak rounds requires at
  least 1,614 AND gates" (credited) —
  https://github.com/MuncleUscles/keccak-proving/pull/69
- Keccak Proving Optimization track, README and AGENTS.md —
  https://github.com/MuncleUscles/keccak-proving
