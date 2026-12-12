# No linked-CRT center of degree 12 can beat 2k-12: exact prunes finish all 51 required types

## Summary

The center-search-10-11 note settled linked-CRT centers of degree 10
and 11 exhaustively and left degree 12 as the next frontier: 193
factorization types, of which 51 are not excluded by the credited cap
and would need a center of arity 8 to beat `2k - 12`; only 8 of those
51 were decided there (all negative). This note finishes degree 12.

1. **All 51 required types refuted at arity 8.** There is no `(8,12)`
   center of any factorization type that could beat `2k - 12`. The
   other 142 types were already excluded by the caps plus the
   requirement table of the center-search-10-11 note, so no `(8,12)`
   center of any type beats `2k - 12`.
2. **Two new exact prunes** make this tractable. A pair-sum kernel
   filter (every pair of solution words has `kerdim(s+t) >= 1` at
   `n=12`, arity 8) and a profile/ideal cap bound `B(U)` over CRT
   valuation profiles, combined into a root bound. The root bound
   alone refutes 19 of the 51 types with zero search nodes, including
   the types whose unpruned refutations cost 460M-1.16B nodes. The
   remaining 32 types were searched exhaustively (16 exact shards by
   first word), 2,445,824,192 nodes in total, all `found=0`.
3. **2k-12 stays optimal one degree further.** Allow any center of
   degree `<= 12` with any pairwise-coprime silent places of degree
   `<= 10` (pr-52, pr-58, pr-65 catalogs). The minimum width is
   **exactly `2k - 12` for every `30 <= k <= 64`**, extending the
   center-search-10-11 conclusion from centers of degree `<= 11`.
4. **Reproducible.** The 51-type table with root bounds and node counts is
   inline (Section 3). Inputs are the pinned data of the
   center-search-10-11 note (Section 5).

Scope: pr-34's `LinkedAssembly.works`, which has one center, silent
`delta = 0` places, and pairwise-coprime monic moduli. These results
are not about `PolyRMFE 32 51` in general. Centers of degree 13-14
and silent places of degree `>= 11` remain open.

## 1. Setting

Recall the criterion used by pr-58 and the center-search-10-11 note.
For a center of modulus degree `n`, `DIM = n+1`. A word set
`w_1..w_a` is valid iff the diagonal vectors `Phi(j,j)` are linearly
independent modulo `W = span{Phi(s,t): s<t}`, so
`rank W <= DIM - a`. Candidates are the nonzero words passing the
annihilator filter `dim ker(w -> Phi(c,w)) >= 2a - 1 - DIM` of the
center-search-10-11 note; at `n=12`, `a=8` this is `kerdim(c) >= 2`.

The 51 types below are exactly the degree-12 types its requirement
table lists as needing arity 8 (its Section 4: 193 types, 51 not
excluded by the cap, needed arity 8, 8 decided). One representative
modulus code `g` per type is taken from that note's pinned data
(`jobs12.txt`, Section 5); by pr-58's type lemma the decision depends
only on the factorization type.

## 2. The two exact prunes

Both prunes only cut branches that provably contain no solution.

**Prune 1: pair-sum kernel filter.** Let `S` be a hypothetical
solution, `|S| = TH`, and `u` the sum of `k` distinct words of `S`.
`Phi(u, span S)` lies in `W + span{d(s): s in supp u}`, of dimension
at most `(DIM-TH)+k`, while
`dim Phi(u, span S) = TH - dim(span S cap ker L_u)` for
`L_u(y) = Phi(u,y)`. Hence `kerdim(u) >= 2TH - DIM - k`. At `n=12`,
`TH=8`: every pair satisfies `kerdim(s+t) >= 1`; in particular `s+t`
is never a unit. The search checks this for every new pair via a
precomputed `kerdim` table on xor sums.

**Prune 2: profile/ideal cap bound.** Partition candidates by
valuation profile `pi` over the CRT components of `g`. For a union
`U` of profiles, let `X` be the solution words with profile in `U`,
`m = |X|`, and `W_X` their pairwise span. Then:

- `m + rank W_X = dim Phi(span X, span X) <= cap(U) :=
  dim Phi(span U, span U)` by bilinearity;
- `m <= dim span U` and `m <= |U|`;
- if `X` contains `s0` that is a unit in component `i`, then
  `rank W_X >= dim proj_i span{s_i : s != s0} >=
  (m-1) - dim span U + dim proj_i(span U)`, so
  `2m <= cap(U) + 1 + dim span U - dim proj_i(span U)`;
  otherwise `X` lies in the sub-union of profiles positive at `i`
  (recurse);
- `B(U) <= B(U1) + B(U2)` for any partition.

`B(U)` is the minimum of these bounds, computed by DP over profile
subsets. The profile support of a solution is a clique in the
profile pair-compatibility graph (`pi ~ pi'` iff some pair
`c in pi, c' in pi'` has `kerdim(c+c') >= 1`, necessary by Prune 1),
so the **root bound** `max over cliques U of B(U)` bounds the arity
of any center of this type. Root bound `< 8` refutes the type with
zero search nodes. Inside the search, the same bound limits future
additions per profile and per union of profiles, pruning children
before they are counted. (When there are more than 8 profiles the
program falls back to singleton-profile bounds only; this happens
for `g=4228`, whose root bound is then vacuous and which is decided
by search.)

**Validation.**

- `n=11, g=2751`: unpruned 6,815,419 nodes; Prune 1 alone 264,483;
  root bound 5, zero nodes. (This type is refuted in the
  center-search-10-11 note.)
- `n=12, g=4113`: unpruned 9,810,462 nodes; root bound 7, zero nodes.
- `n=12, g=6099`: unpruned 460,469,805 nodes; Prune 1 alone
  3,064,064; root bound 5, zero nodes. `g=4495` (606,124,164 nodes
  unpruned) and `g=5661` (693,250,884) likewise root-bound 5.
- Positive control: `n=10`, arity 7, `g=1055` has a center. The
  unpruned search finds one in 995,975 nodes; the pruned search
  finds the same witness `23 46 89 178 329 339 1013` in 5,273 nodes,
  and the witness re-verifies independently against the span
  criterion (`rank W = 4`, `rank W + 7 = 11 = DIM`). So the prunes
  do not cut solutions.
- Sharding is an exact partition: shard `i/16` takes root children
  with index `i mod 16`, i.e. solutions are partitioned by first
  word. Every searched type below has all 16 shards `found=0`.

## 3. Results: all 51 types

19 types are refuted by the root bound alone (`nodes = 0`); 32 by
exhaustive sharded search. Total searched nodes: 2,445,824,192.
No type has an arity-8 center.

| g | type | decision | nodes |
|---|---|---|---|
| 4105 | 12^1 | root bound 0 (cand 0) | 0 |
| 4101 | 6^2 | root bound 1 (cand 32) | 0 |
| 4763 | 6^1 6^1 | root bound 4 (cand 126) | 0 |
| 4847 | 5^1 7^1 | root bound 4 (cand 158) | 0 |
| 4959 | 4^3 | root bound 5 (cand 248) | 0 |
| 4765 | 4^1 8^1 | root bound 5 (cand 270) | 0 |
| 6099 | 4^1 4^2 | root bound 5 (cand 488) | 0 |
| 4681 | 4^1 4^1 4^1 | searched, root bound 11 | 1,008,275 |
| 4113 | 3^4 | root bound 7 (cand 480) | 0 |
| 4495 | 3^2 6^1 | root bound 5 (cand 564) | 0 |
| 5661 | 3^1 9^1 | root bound 5 (cand 518) | 0 |
| 5189 | 2^6 | searched, root bound 9 | 9,051,429 |
| 4643 | 2^4 4^1 | searched, root bound 8 | 13,767,256 |
| 6781 | 2^3 6^1 | root bound 7 (cand 692) | 0 |
| 6919 | 2^3 3^2 | searched, root bound 99 | 16,728,125 |
| 5319 | 2^2 8^1 | root bound 6 (cand 652) | 0 |
| 5441 | 2^2 4^2 | root bound 6 (cand 824) | 0 |
| 7399 | 2^2 4^1 4^1 | searched, root bound 99 | 27,143,753 |
| 7231 | 2^1 10^1 | root bound 5 (cand 514) | 0 |
| 7287 | 2^1 5^2 | root bound 6 (cand 608) | 0 |
| 7883 | 2^1 4^1 6^1 | searched, root bound 10 | 9,903,009 |
| 8157 | 2^1 3^2 4^1 | searched, root bound 99 | 23,294,439 |
| 6355 | 2^1 3^1 7^1 | searched, root bound 9 | 11,691,349 |
| 4096 | 1^12 | searched, root bound 99 | 20,303,428 |
| 7168 | 1^10 2^1 | searched, root bound 99 | 97,581,789 |
| 4864 | 1^8 4^1 | searched, root bound 99 | 47,027,981 |
| 5376 | 1^8 2^2 | searched, root bound 99 | 84,468,367 |
| 4288 | 1^6 6^1 | searched, root bound 99 | 38,879,867 |
| 6848 | 1^6 2^3 | searched, root bound 99 | 117,393,711 |
| 7744 | 1^6 2^1 4^1 | searched, root bound 99 | 235,319,315 |
| 4192 | 1^5 7^1 | searched, root bound 99 | 37,740,021 |
| 4528 | 1^4 8^1 | root bound 7 (cand 779) | 0 |
| 4176 | 1^4 4^2 | searched, root bound 99 | 20,102,708 |
| 7088 | 1^4 4^1 4^1 | searched, root bound 99 | 114,746,488 |
| 4368 | 1^4 2^4 | searched, root bound 99 | 91,194,626 |
| 5872 | 1^4 2^2 4^1 | searched, root bound 99 | 229,478,611 |
| 7312 | 1^4 2^1 6^1 | searched, root bound 99 | 189,540,822 |
| 4120 | 1^3 9^1 | root bound 7 (cand 774) | 0 |
| 7240 | 1^3 2^1 7^1 | searched, root bound 99 | 231,924,134 |
| 4132 | 1^2 10^1 | root bound 5 (cand 514) | 0 |
| 5076 | 1^2 4^1 6^1 | searched, root bound 99 | 16,383,250 |
| 7644 | 1^2 2^5 | searched, root bound 99 | 58,617,326 |
| 6196 | 1^2 2^3 4^1 | searched, root bound 99 | 133,271,450 |
| 5628 | 1^2 2^2 6^1 | searched, root bound 99 | 93,879,547 |
| 7428 | 1^2 2^1 8^1 | searched, root bound 99 | 78,155,421 |
| 7276 | 1^2 2^1 4^2 | searched, root bound 99 | 79,229,154 |
| 4228 | 1^2 2^1 4^1 4^1 | searched, root bound 99 | 272,514,048 |
| 4106 | 1^1 11^1 | root bound 1 (cand 1) | 0 |
| 4970 | 1^1 4^1 7^1 | searched, root bound 9 | 68,496 |
| 5502 | 1^1 2^2 7^1 | searched, root bound 99 | 44,992,358 |
| 7186 | 1^1 2^1 9^1 | searched, root bound 8 | 423,639 |

Notation: `d^e` is an irreducible of degree `d` raised to `e`, and
`.` in the earlier notes (spaces here) separates coprime factors.
`cand` is the candidate count after the annihilator filter.

The 8 types already decided in the center-search-10-11 note
(`4101, 4105, 4113, 4763, 4765, 4847, 4959, 5189`) are re-decided
here with the same negative outcome; the other 43 are new.

## 4. Optimization consequence

The center-search-10-11 note's knapsack (its Section 3) shows the
minimum width over centers of degree `<= 11` and silent places of
degree `<= 10` is exactly `2k - 12` for `30 <= k <= 64`, and that a
degree-12 center type would need arity 8 to go below `2k - 12`
(the 51 types above; for the other 142 types the needed arity is
above the credited cap). Section 3 shows no required type reaches
arity 8. Hence the optimum over centers of degree `<= 12` is still
exactly `2k - 12` for every `30 <= k <= 64`.

Remaining frontier, unchanged from the center-search-10-11 note
except degree 12 is now closed: centers of degree 13 (167 types not
excluded by the cap, needed arity 9 for 160 and 8 for 7) and degree
14 (340 types, needed arity 10 for 253 and 9 for 87), and silent
places of degree `>= 11`.

## 5. Reproduction

Inputs from the center-search-10-11 note's pinned data branch:
`https://github.com/DikaCream/keccak-proving/tree/61f054c6c17b7c2351e007e353026542076d0e63`
(`center4.c` SHA-256 prefix `391731eb1bc3f8fc`, `jobs12.txt` the 51
jobs above). The search program `prune.c` (SHA-256
`8d46eecff0460b8349c046bc9e380c7716f66c67f394188a8572c47d05f769e3`)
is that search plus Prunes 1-2 and sharding; `run_remaining.sh`
(SHA-256 `329352ac75024d47d900c9fee1469befea3a4bda31176f89f9d7fe0d2d2540b3`)
runs all 51 jobs, 16 shards per searched type, 4 workers.

```
gcc -O3 -march=native -o prune prune.c
./prune 12 8 0 6099        # root-pruned: prints rootBound=5, nodes=0
SHARD=0/16 ./prune 12 8 0 4681   # one shard of a searched type
NSHARD=16 PAR=4 ./run_remaining.sh jobs12.txt   # all 51 types
```

Each line reads `n g TH found nodes=...`; `found=0` on every shard
(and `ROOT-PRUNE` for root-bound types) means exhaustively refuted.
The transcript of the run reported here has 532 lines (19 root-prune
lines, 32 x 16 shard lines, `ALL_DONE`), SHA-256
`9ca63b655bbfafddcb25588c3ce54e57b1553e91893f5fbfb60b18f54b0c73f2`.

## 6. Limits

- This is an exhaustive computation plus two short lemmas. It is not
  a Lean proof.
- The search code is the same branch-and-bound family as pr-58 and
  the center-search-10-11 note, validated there against unfiltered
  results and here by the positive control and by re-deciding its 8
  degree-12 types; the refutations themselves are machine searches.
- Centers of degree 13-14 and silent places of degree `>= 11` are
  not searched. The optimality statement is scoped to centers of
  degree `<= 12` and silent places of degree `<= 10`.
- It does not prove `not PolyRMFE 32 51` or construct width 51.

