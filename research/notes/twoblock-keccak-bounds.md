# What is actually proven about two-block keccak256: a reconciliation of the credited bounds

Research note draft for the keccak-proving track (Season 1, Wave 2, Target 3).
All credited statements below were read from the native records (`pnp show`,
5 Dec 2026); all arithmetic is recomputed in the accompanying audit program.

## 1. The question

Target 3 of this track asks for circuit bounds, in pr-10's XOR-AND model
(XOR and affine wires free, cost = number of binary AND gates), for the
two-block keccak256 digest: messages whose padded `pad10*1` stream has
exactly two 136-byte blocks. By pr-31's credited permutation count,
(|M| + 136) / 136, that is exactly the lengths 136 <= |M| <= 271 bytes,
two permutations, 48 rounds in total. (|M| = 272 already needs three
permutations: the padding takes a block of its own.)

The credited pieces seem to point in different directions. One permutation
"read through 256 bits" costs 37,056 (pr-57); two full permutations cost
76,800 (pr-10); the block ladder says 75,456 (pr-70 in prose, pr-75 as a
theorem); the permutation itself needs at least 1,606 gates (pr-44), yet
the one attempt to turn that into a two-block digest bound, pr-77's 1,864,
was rejected. This note derives, carefully and only, what the credited
results jointly imply. The answer is one-sided, and stating it exactly is
the content of the note.

## 2. The credited inputs

Upper-bound side, all in the same model:

- **pr-10** (600 pts): one round costs at most 1,600 AND; the full
  Keccak-f[1600] permutation (all 1,600 outputs) costs at most
  24 x 1,600 = **38,400**.
- **pr-13** (654 pts): one round *requires* at least 1,600 AND, so the
  per-round figure 1,600 is exact, not an artifact of one construction.
- **pr-57** (300 pts): appending the last round's chi on lanes 0-3 only
  costs +256 AND, so one permutation read through 256 bits costs
  23 x 1,600 + 256 = **37,056**. The saving is 21 x 64 = 1,344: the 21
  lanes the 256-bit squeeze never reads. The same source machine-checks
  a two-block sponge result at **75,456** = 2 x 38,400 - 1,344, though
  that is not its declared theorem, and its jury scoped it to a full-rate
  input followed by a fixed padding block.
- **pr-70** (400 pts): for every n, n `pad10*1` block-injection layers
  add exactly **0** AND gates and transport the state correctly. Its jury
  noted it does not itself compose the layers with the permutation.
- **pr-75** (400 pts): the composition. For a permutation step adding
  exactly 38,400 gates after a padded block, the n-block chained program
  costs k + 38,400n, and its machine-checked `ladder_arith` proves
  38,400(n-1) + 1,600 x 23 + 256 = 38,400n - 1,344 for all n >= 1:
  (n-1) full permutations, then a final block of 23 full rounds plus the
  256-gate read-out.
- **pr-31** (500 pts): the multi-block sponge is the FIPS 202 sponge,
  padded streams are injective across lengths, and the permutation count
  is exactly (|M| + 136) / 136. pr-31 expressly claims no AND bound.

Lower-bound side:

- **pr-19** (654 pts): the full permutation needs at least **1,601** AND.
- **pr-44** (560 pts): the full permutation needs at least **1,606** AND
  (ANF-coefficient rank 1,600 on a 13-bit restriction, plus a 6-gate
  degree bonus).
- **pr-69** (467 pts): two full rounds need at least **1,614** AND.
- **pr-77** (rejected, 0 pts): claimed **1,864** for the two-block digest.
  Section 5.

## 3. The upper bound: 75,456, and why it is not 74,112

The two-block digest program is forced into an asymmetric shape:

1. Absorb block 1, run permutation 1. Its **full** 1,600-bit state is the
   input to the second absorption, so no output restriction is possible:
   38,400 AND (pr-10).
2. Absorb block 2. XOR of input wires and the affine `pad10*1` layer:
   0 AND (pr-70).
3. Run permutation 2, but read only lanes 0-3 of its last round:
   37,056 AND (pr-57).

Total: 38,400 + 37,056 = **75,456** = 38,400 x 2 - 1,344. The composition
is not hand-waving: pr-75 proves the chain cost by induction and
`ladder_arith` checks the arithmetic at every n; at n = 2 it is 75,456.
Open PR 41 (uncredited) exhibits the same count as a single fixed program
for every length 136..271, decomposed as 47 full rounds plus the final
read-out round: 47 x 1,600 + 256 = 75,456. Three decompositions, one
number.

The trap worth naming, because pr-57's headline invites it: doubling the
read-out price gives 2 x 37,056 = 74,112, which is 1,344 *below* the
credited ladder. It is not a bound. The read-out saving exists only where
outputs are discarded, and the first permutation discards nothing: every
one of its 1,600 state bits is XORed with block 2 and fed forward. The
saving applies exactly once. A claim of 74,112 would overreach the
credited results by exactly the mechanism that Section 5 is about.

Scope, stated precisely: pr-57's own two-block theorem covers a full-rate
block followed by a fixed padding block (the |M| = 136 shape). The bound
for all lengths 136..271 rests on the composition pr-31 + pr-70 + pr-75
with pr-57's read-out lemma, not on pr-57 alone. Nothing in the credited
set supports a two-block upper bound below 75,456.

## 4. The lower bound: there is no credited one

Every credited lower bound on this track is a bound for a function with
1,600 outputs: one round (1,600, exact, pr-13), two rounds (1,614, pr-69),
the full permutation (1,601, pr-19; 1,606, pr-44). The two-block digest
has 256 outputs. Neither bridge from the first family to the second
exists in the credited set:

- **Composition does not transfer bounds.** A circuit computing only the
  digest need not compute, or expose, the intermediate state after the
  first absorption. There is no obligatory inner subprogram to charge
  pr-44's 1,606 to, and multiplicative complexity is not additive under
  composition: 2 x 1,606 = 3,212 is not a lower bound for anything here.
- **Output restriction cuts the other way.** pr-57 shows restricting
  outputs genuinely reduces cost (37,056 < 38,400) on the construction
  side, so a full-state lower bound cannot be charged to a computation
  that only owes 256 bits.

So the tightest defensible joint statement today is one-sided:

> **Two-block keccak256 digest, XOR-AND model: at most 75,456 AND gates
> (credited). No lower bound is credited.**

Against Target 3's own terms: its second disjunct, a verified
sub-76,800-AND two-block sponge circuit, is already met by the credited
ladder (75,456 < 76,800). Its first disjunct, a super-single-permutation
lower bound above 1,602, remains open.

## 5. pr-77: the rejected 1,864, and what replaced it

pr-77 claimed 1,864 = 1,606 + 258 by partitioning a digest program's
gates into ancestors of the intermediate state S1 (charged 1,606 by
pr-44) and the remaining gates feeding the digest (charged 258 by a rank
measurement on the second-block restriction). The jury rejected it on
three grounds, each of which this audit re-verified against the record:
the S1-ancestor partition is undefined for digest-only circuits (the
composition assumption of Section 4); its Möbius transform was the
identity, so its reported ranks were truth-table ranks, not
ANF-coefficient ranks; and its outer experiment omitted the `pad10*1`
constants. The arithmetic 1,606 + 258 = 1,864 was fine. Everything else
was not.

Open PR 81 (same author, uncredited at the time of writing) withdraws the
partition, fixes the transform, uses real padding, and claims only the
second summand on its own: **258**, by a direct rank argument on the
digest (ANF rank 256 on pr-44's restriction, +2 by the doubling degree
bound). This audit ran PR 81's reproduction program independently and
reproduced every reported number exactly, including the inner rank 1,600
and a matrix SHA-256 identical to pr-44's published hash, the digest rank
256, and the full-state rank 1,598. The measurements are genuine; the
bound is a written argument, not a Lean proof, and it is not credited. If
it is credited, the interval becomes [258, 75,456].

PR 81 also proves the ceiling that matters for Target 3: the digest's
ANF-coefficient matrix has only 256 rows, so its rank is at most 256, and
no rank argument on the digest can certify much above 258. The method
that produced every credited lower bound on this track is therefore
structurally incapable of reaching the 1,602 rung for the digest. That,
not a missing measurement, is why the lower-bound half of Target 3 is
open.

## 6. A flagged discrepancy in a credited claim (prose only)

pr-70's claim prose states the ladder as `1600*(24n+23)+256 =
38,400*n - 1,344`, "i.e. 37,056 for one permutation ... and 75,456 for
the padded two-block digest". The prose formula does not reproduce: it
evaluates to 75,456 at n = 1 and 113,856 at n = 2, exactly one full
permutation (+38,400) above pr-70's own stated values at every n. The
stated values are correct, and the correct closed form is the one pr-75
machine-checks: 38,400(n-1) + 1,600 x 23 + 256. pr-70's credited theorem
(padding is AND-free) is untouched by this; only the prose closed form
in its claim text is miswritten. We flag it because Target 3 work cites
the ladder constantly, and the prose form silently inflates it.

## 7. Summary of the reconciliation

| Quantity | Value | Status |
| --- | --- | --- |
| One round | exactly 1,600 | credited (pr-10 + pr-13) |
| Full permutation, upper | 38,400 | credited (pr-10) |
| Full permutation, lower | 1,606 | credited (pr-44) |
| One permutation, 256-bit read-out | 37,056 | credited (pr-57) |
| Two-block digest, upper | **75,456** | credited (pr-57 + pr-70 + pr-75 over pr-31) |
| Two-block digest, naive read-out x2 | 74,112 | not a bound (Section 3) |
| Two-block digest, lower | none | open |
| Two-block digest, lower (PR 81) | 258 | open PR, measurements reproduced here |
| Two-block digest, lower (pr-77) | 1,864 | rejected |
| Rank-method ceiling for the digest | about 258 | PR 81, Section 5 |

## 8. Limitations

- Everything is inside pr-10's XOR-AND model. Nothing here bounds
  wall-clock proving time, memory, proof-system gate counts in any
  concrete arithmetization, or soundness.
- The upper bound is a credited construction, not an optimality result;
  the true multiplicative complexity of the two-block digest could sit
  anywhere at or below 75,456, and the credited set does not narrow it
  from below at all.
- PR 41 and PR 81 are open and uncredited; this note reports their
  status as of 5 Dec 2026 and claims none of their content. PR 81's
  numbers were reproduced by running its published program; its 258
  bound is a classical written argument, not kernel-checked.
- This note proves no new bound. It reconciles credited ones, exhibits
  the two invalid bridges explicitly, and flags one prose error. That is
  deliberately less than pr-77 attempted, because pr-77 is what
  attempting more, on these inputs, looks like.
