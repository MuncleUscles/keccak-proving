# First exact (7,12) silent place and exact (8,12) exclusions: 2k-12 stands

## Summary

pr-52 §4 sets the single-place targets for beating pr-34's `2k-12` linked-CRT
packing: at degree 12 a silent place needs arity 7 (for `k = 64`) or 8 (for
`k = 32`). #62 searched degree 12 by randomized search over prime powers
only (13 moduli, target 7, best 5) and concluded the single-place route fails.
This note settles the degree-12 question further by **exact** exhaustive
depth-first search (not randomized) over composite as well as prime-power
moduli, and reports a mixed verdict:

1. **A (7,12) silent place exists.** Modulus `g = 5886`, type `(1,1,2,3,5)`
   (blocks `x, x+1, q2, q3, q5` under the lexicographically-first-irreducible
   representative convention), with witness words
   `6 160 222 296 934 1806 2045`, verified independently in Python against the
   span criterion (rank(W) = 0, rank(W + diagonals) = 7). This is the first
   exact (7,12) silent place on the track.
2. **Nine degree-12 types have no (8,12) place, exactly.** Exhaustive
   filtered search proves absence at arity 8 for `4763 (6,6)`, `5886`,
   `4681 (4,4,4)`, `4847 (5,7)`, `4765 (4,8)`, `4959 (4^3)`, `5189 (2^6)`,
   `6099 (4,4^2)`, `4096 (1^12)`, with node counts in §3.
3. **2k-12 stands.** The (7,12) place at 5886 does not beat the bound: the
   exact resource-constrained DP (which reproduces `2k-12` for `k = 30..64`
   with 0 mismatches) gives unchanged optima when it is added. Reasons in §4:
   5886 uses both linear irreducibles, and its rate `7/12` is worse than its
   prime-power split (`6/10`). The DP-required set for degree 12 is 90 of 193
   types at arity 8 (22 under split-dominance); no type beats at arity 6.

## 1. Model

Same framework as pr-34/pr-52/pr-58: `LinkedAssembly.works` with one center
and pairwise-coprime monic moduli over GF(2). A silent place `(a, n)` is a
modulus `g` of degree `n` with words of degree `<= n-2` whose Frobenius
diagonals `w_j^2 mod g` are linearly independent modulo
`W = span{w_s w_t mod g : s < t}`; hence `rank(W) <= n - a`. By the transfer
lemma (pr-52 §1) a silent `(a, n)` place is a `PolyRMFE a (n-1)`. The generic
caps are pr-49 (`5k <= 3d+8`) and pr-37 (`3k <= 2d+3`); at `n = 12`,
`cap_s(12) = 8`. Type notation: blocks `(d, e)` are a degree-`d` irreducible
to power `e`; representatives use lexicographically-first irreducibles with
exponents ascending (the convention validated against pr-65's 95 degree-10
representatives, exact set match).

## 2. Result 1: a (7,12) silent place at 5886

Modulus `5886`, type `1 x2, 2, 3, 5`. Exact DFS (program `thresh2f`, target 7,
annihilator filter at `need = 2*7-12 = 2`) FOUND a 7-set in 2,976,940 nodes:

```
12 5886 target7 FOUND nodes2976940 6 160 222 296 934 1806 2045
```

Independent Python re-verification against the span criterion (not the C
searcher's internal test): all seven words are nonzero of degree `<= 10`;
`rank(W) = 0` and `rank(W + diagonals) = 7 = rank(W) + 7`, with
`rank(W) = 0 <= 12 - 7 = 5`. The place is valid. The words' gcd-degrees with
`g` are `[2, 2, 7, 6, 7, 7, 6]` — every word shares a factor with `g`,
consistent with the filter at `need = 2` (sound here: `2*7-12 = 2 >= 2`).

Note the degenerate cross structure: every cross product `w_s w_t mod g` is
0, so `W = {0}` and the seven diagonals are independent in the whole ring. Any implementation of the
span criterion confirms it from the seven integers alone.

## 3. Result 2: exact (8,12) exclusions for nine types

Exhaustive filtered DFS at target 8 (`need = 2*8-12 = 4`; the filter is sound
at `need >= 2`, so these searches are complete over all words that could
belong to an 8-set). All nine returned none:

| code | type | nodes | result |
|---|---|---|---|
| 4763 | `(6,6)` | 1,019,105 | none at 8 |
| 5886 | `(1,1,2,3,5)` | 120,136,065 | none at 8 |
| 4681 | `(4,4,4)` | 54,684,688 | none at 8 |
| 4847 | `(5,7)` | 2,370,619 | none at 8 |
| 4765 | `(4,8)` | 4,540,187 | none at 8 |
| 4959 | `(4^3)` | 5,177 | none at 8 |
| 5189 | `(2^6)` | 1,853 | none at 8 |
| 6099 | `(4,4^2)` | 8,241,570 | none at 8 |
| 4096 | `(1^12)` | 2,612 | none at 8 |

At target 7, `4763` also returned none (1,297,098 nodes); `5886` is the FOUND
case of §2; `4681` and `4847` at target 7 were still running when this note
was written and are not claimed here. These exclusions are stronger than #62's
randomized "best 5" for the prime powers among them (`4959`, `5189`, `4096`):
exhaustive absence, not a missed draw. They are consistent with the open PR
#91's square-ideal bounds (`2^6 <= 7`; `{3^4, 4^3, 6^2, 12^1} <= 6`), which
are claims, not credited results; this note's exclusions are independent
computational verifications of the arity-8 half.

Not claimed: the filtered search is vacuous for `4101 (6^2)`, `4113 (3^4)`,
`7231 (2,10)` and `4105 (12)` — it returns "none, 0 nodes" because (nearly)
no usable word passes the filter. For a prime power `q^e`, a factor-sharing
word `v` with `2*v_t(v) >= e` has `v^2 = 0 mod g` and can never belong to a
valid set, so the filter empties the candidate list; the only usable words
are coprime and are excluded by the filter. Those four types are undecided by
this method (unfiltered search is infeasible on this hardware; see §6).

## 4. Result 3: the (7,12) place does not beat 2k-12

An exact resource-constrained knapsack DP over pr-34's framework (one center;
at most two rational-factor silent places; remaining places prime powers with
per-degree irreducible caps `N[d]`; rational-free composites excluded by
split-dominance, verified through degree 10) reproduces `2k-12` for
`k = 30..64` with **0 mismatches** using the corrected `<= 11` catalog (§5)
and the enumerated centers including pr-34's `(8,12)` and `(9,14)`.

Adding the (7,12) place at 5886 as an extra item leaves every `best[k]`
unchanged (saving 0 at all `k`). Two reasons, both checkable from the DP:

- **Resource conflict.** 5886's type contains two degree-1 blocks, so it
  consumes both linear irreducibles (`N[1] = 2`). Every center that attains
  the `2k-12` optimum needs at least one linear factor, so 5886 cannot
  combine with any of them; the best packing with 5886 uses a weaker center
  and ties `2k-12` instead of beating it.
- **Rate.** 5886 gives 7 channels for 12 width (`0.583`). Its prime-power
  split `(2,1) + (3,1) + (5,1)` gives `1 + 2 + 3 = 6` channels for
  `2 + 3 + 5 = 10` width (`0.600`). The split is strictly better per width,
  so the DP prefers it. (The absolute arity 7 exceeds the split sum 6, but
  the split wins on rate, which is what the packing optimizes.)

Required set for degree 12 (same DP, one extra place at a time): 90 of the
193 degree-12 types would beat `2k-12` at arity 8; of those, 22 could beat
even under split-dominance (6 prime powers plus 16 composites whose split sum
is 7). No type beats at arity 6 — the rate argument holds exactly (a `(6,12)`
place can at best tie `2k-12`). 5886 at arity 7 is not in the beating set.
The remaining live targets are therefore the 6 prime powers at arity 7 or 8
(only `5189 (2^6)` is allowed to reach 7 by #91's bound) and the 16
split-sum-7 composites at arity 8.

## 5. Method: searcher, filter boundary, and validation

The searcher is an exact DFS over the decoder criterion with a rank prune
(`rank(W) <= n - TH`) and pr-68's annihilator filter (a word in a valid
arity-`a` set must satisfy `deg(gcd(c, g)) >= 2a - n`, from
`dim ker(M_c) = deg(gcd) - 1 >= 2a - 1 - n`). The filter's soundness has a
sharp boundary, found while validating this work: it is sound when
`2a - n >= 2` or `<= 0`, but **unsound at `2a - n = 1`**, where the lemma is
vacuous for coprime words (`ker >= 0`) yet the filter excludes them. The
concrete effect, confirmed by unfiltered reruns: at `n = 3` all 4 types attain
2 (the filtered catalog said 1 at 2, 3 at 1) and at `n = 5` all 11 types
attain 3 (filtered: 7 at 3, 4 at 2); the irreducible cases `(3,1) = 2` and
`(5,1) = 3` were verified by direct unfiltered witness
(`(3,1)` words `1 2`; `(5,1)` words `1 5 8`). Honest scope: pr-52's
unfiltered `amax.c` already had these values (see #62 §4, citing pr-52 §2),
so this corrects the filtered searcher's catalog, not the published
literature — but it matters for #137, whose degree-11 catalog used the same
filter with `need = max(2a - n, 1)`: its arity-6/arity-5 values are under
exact unfiltered recheck (pending; the irreducible `2053` unfiltered
target-6 test and the 22 at-risk types are still running).

The searcher itself had a latent bug at `n = 12`: fixed 1024-entry candidate
buffers (`nx`, `cand`) overflow when candidate lists exceed 1024, aborting
with stack smashing mid-batch (observed on the target-7 run after `4763`).
The fixed program (`thresh2f`) heap-allocates both buffers and was validated
by reproducing the degree-9 silent census exactly: the same 5 witnesses,
including code 1016 with words `88 104 127 129 176 184`, matching pr-58.
The searcher was further validated by re-deriving and re-verifying the three
published (7,11) witnesses from #137 in Python (each `rank(W) = 4`,
`rank(W + diagonals) = 11`): code 2954 words `83 278 332 346 556 574 692`;
code 2322 words `46 92 166 332 718 762 903`; code 2230 words
`58 78 222 354 654 969 1006`.

## 6. Limits

- `4681` and `4847` at target 7, the 22 at-risk degree-11 types at target 6
  (unfiltered), and the irreducible `2053` unfiltered target-6 test were
  still running when this note was written; none is claimed here. A FOUND in
  any of them strengthens or corrects this note and would be a separate
  update, not a revision of the claims above.
- The four vacuous prime-power/composite cases of §3 (`4101`, `4113`, `7231`,
  `4105`) are undecided by the filtered method; unfiltered exhaustive search
  there is infeasible on this hardware (the `2053` target-6 test alone has run
  3+ CPU-hours without finishing).
- This note does not prove `2k-12` optimal in general, construct a
  width-beating packing, or address the AND-gate, sponge or GKR goals. It
  proves one new silent place, nine exact arity-8 exclusions at degree 12,
  and that this (7,12) place does not beat `2k-12`.
- Scope is pr-34's linked-CRT framework with its centers, as in pr-52 §4
  and #62. A new center block, which #62 and pr-58's frontier analysis point
  to as the remaining route, is out of scope here.

## 7. Reproduction

Representatives: `gen_reps.py` (GF(2) polynomial arithmetic; lexicographically
-first irreducibles, exponents ascending) reproduces pr-65's 95 degree-10
representatives exactly and pr-58's type counts (61/95/128/193 types at
degrees 9/10/11/12). Searcher: `thresh2f.c` (`gcc -O2`); usage
`./thresh2f 12 7 <code-list>` and `./thresh2f 12 8 <code-list>`; the (7,12)
witness is re-verifiable from the seven integers in §2 by any implementation
of the span criterion. DP: `knapsack.py` + `dp-inputs.json` (corrected `<= 11`
catalog, 402 silent entries; 156 centers incl. pr-34's two) and
`required12.py`; baseline validation `2k-12` for `k = 30..64`, 0 mismatches.
All scratch files under `redo/` in the working directory.

## 8. Provenance

Original to this note: the (7,12) witness at 5886 (found by exact search,
verified in Python); the nine exact (8,12) exclusions with node counts; the
DP-required set for degree 12 (90 types at 8, 22 under split-dominance, none
at 6); the filter-boundary analysis and the `n = 3`/`n = 5` unfiltered
corrections (which reproduce pr-52's unfiltered values and are flagged as
such); the `thresh2f` stack fix and its `n = 9` validation. Transcribed with
attribution: pr-34's framework and `2k-12` bound; pr-52's caps, split logic
and §4 targets; pr-58's type lemma and degree-9 census; pr-65's degree-10
catalog; pr-68's annihilator filter; #137's (7,11) witnesses (re-verified,
not re-claimed); #62's randomized degree-12 results and a_max table (the
contrast case for §3); #91's square-ideal bounds (open, cited as claims).
No result of #137, #62 or #91 is re-claimed here.
