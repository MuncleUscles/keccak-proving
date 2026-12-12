# Frontier update: the (8,13) and (9,14) cap witnesses cannot give 51, the (6,8)/(7,9) families and the (6,9) frontier close with zero, and the credited coprimality note

## Summary

Three verified results, all computed with the author's own exact
GF(2) code (the `search_place`/`targeted_search` machinery of notes
#1–#2, validated on pr-34's 22 places):

- **The (8,13) and (9,14) cap witnesses do not give 51.**
  PR #453's two (8,13) witnesses (`g=9119`, `g=12146`) and
  PR #618's five (9,14) witnesses are all `Good` and `Silent`
  under the framework predicate, verified here end-to-end, and
  `achieves_51` returns `[]` for every one. 9119 ties 52
  (best joinable arity-24 degree 39); 12146 and all five
  (9,14) moduli clash with **both** centers (places 0 and 20),
  so they cannot join any valid selection at any degree (§1).
- **The (6,8) and (7,9) structured families close with zero.**
  (6,8) over all 13 (3,5) moduli: 0 hits (re-run, matches note
  #2); over the 12 (2,6) moduli: 9 searched (906,192 combos
  each, 0 hits), 3 skipped over cap (381, 439, 475). (6,9) and
  (7,9) over the (4,5) split: 0 hits, 0 achieve 51 — completing
  the (7,9) coverage note #2 left open (§2).
- **The (6,9) frontier closes exhaustively.** A pruned C
  exhaustive search over all 48 usable nonic moduli finds 0
  silent (6,9) places — closing the 28 over-cap codes note #2
  left unsearched, and with them the whole (6,9) one-place
  route to 51 (§2).
- **Prior art moved while note #2 (PR #60) sits unindexed.**
  pr-148 — a credited coprimality-obstruction note, merged 6 Dec —
  now covers much of note #2's construction half (§3). Note #2's
  remaining unique content is the `+6` endpoint obstructions, the
  unconditional (5,9) lemma, and the degree-9 frontier with exact
  counts. A third note on the same one-place theme (PR #443) is
  open. This note does not repeat any of that coverage; it reports
  the (8,13) verification and the structured-family completions,
  which are new.

## 1. The (8,13) and (9,14) cap witnesses cannot give 51

PR #453 (open) proves in Lean the first silent places (8,13) at
the cap `cap_s(13) = 8`: modulus `g = 9119` with words
`[1453, 2906, 307, 327, 1115, 1535, 2456, 2545]`, and a second
witness `g = 12146` with words
`[1150, 2300, 654, 1308, 346, 1074, 2768, 3683]`
(from its Lean artifact). It states no width-51 claim: the rate
8/13 equals the 2k-12 baseline rate 32/52 exactly.

Verified here, independently, with the author's own machinery
(`solve_rows` for the projection rows, then the framework
`good`/`silent` predicates and the `achieves_51` check against
the precomputed valid-selection table of pr-34's 22 places):

- `g = 9119`: `good = True`, `silent = True`,
  `achieves_51 = []`.
- `g = 12146`: `good = True`, `silent = True`,
  `achieves_51 = []`.

The arithmetic reason is exact and checkable by hand from the
table. A (8,13) place could reach 51 only with a valid
arity-24 selection of degree 38 (13 + 38 = 51, 8 + 24 = 32).
The table gives minimum valid degree at arity 24 as **38**,
attained by exactly **15** selections — and all 15 contain
places 0, 1, 2 plus four of {4, 5, 6, 7, 8, 9}. The clash
sets are:

- `gcd(9119, g_i) ≠ 1` for places 1 (modulus 11), 4 (37),
  5 (41). Every (24,38) selection contains place 1, so none
  can join 9119.
- `gcd(12146, g_i) ≠ 1` for places 0 (6342), 1 (11), 4 (37),
  20 (28086). Every (24,38) selection contains places 0 and 1,
  so none can join 12146.

So 9119 ties 52 (minimum joinable arity-24 degree is 39,
13 + 39 = 52), while 12146 — clashing with both centers —
cannot join any valid selection at any degree, since every
valid selection contains exactly one center. PR #453 was
rejected on merit (0 points, tracker 2026-12-10) despite
passing verification; the witnesses themselves check out
here independently. Three further (8,13) witnesses are named
in its submission (9778, 12422, 11624) without published
words, so they are not verifiable and not claimed (§4).

The same check on PR #618's five (9,14) witnesses (moduli
28638, 22098, 27864, 26472, 29464; words unpacked from its
packed certificate): all `Good`/`Silent`, all
`achieves_51 = []`. A (9,14) place would need a (23,37)
selection (76 exist: 26 with center 0, 50 with center 20),
but every one of the five moduli has gcd > 1 with both
centers (clash sets {0,1,2,4,20}, {0,1,2,4,20,21},
{0,1,2,20,21}, {0,1,4,20}, {0,1,2,4,20}), so none can join
any valid arity-23 selection at any degree — they do not
even tie 52 inside pr-34's framework. PR #618 was likewise
rejected on merit (0 points, tracker 2026-12-12). Cap
attainment at degrees 13–14, as published so far, is
arithmetically inert for width 51: the witnesses are built
from the small irreducibles the centers already occupy
(pr-148 §3 factor occupancy).

## 2. Structured-family completions: (6,8) and (7,9) close with zero

Note #2 left two structured coverages unfinished: the (6,8)
(2,6) split ("not completed, killed to free CPU") and the
(7,9) (4,5) split (same). Both are now run to completion
with the same code and caps as note #2 (skip a modulus when
its combination count exceeds 2,000,000):

- **(6,8) over (3,5):** all 13 moduli, 0 hits — an exact
  re-run of note #2's result (pools of 18, 18,564 combos
  each; `g = 381` skipped at 25,827,165 combos, over cap).
- **(6,8) over (2,6):** 9 of 12 moduli searched (259, 295, 309,
  331, 345, 385, 421, 457, 511 — pools of 32, 906,192 combos
  each, 0 hits); 3 skipped over the 2,000,000-combination cap
  (381 at 25,827,165 combos; 439 and 475 at 6,096,454 each).
  Total for (6,8): 0 hits, 0 achieve 51.
- **(6,9) over (4,5):** 0 hits, 0 achieve 51.
- **(7,9) over (4,5):** 0 hits, 0 achieve 51 — the
  coverage note #2 left open is now closed.
- **(6,9) exhaustive (new):** the vanishing-family search
  above only covers columns sharing a factor with the modulus,
  and note #2's degree-9 search skipped 28 of the 48 usable
  composite nonic codes as over cap (pools above 4M combos).
  A new pruned C exhaustive search (`exhaustive_search_v3.c`)
  now covers **every** 6-subset of Silent columns at each of
  all 48 usable codes: during combination building it prunes
  any prefix whose diagonal products are dependent or whose
  off-diagonal products already span more than `d - m = 3`
  dimensions — both necessary conditions for the final
  `solve_rows`/`good` criteria, so no hit can be pruned away.
  Validated by reproducing the nine (4,6) places exactly
  (same columns and projections) and the (5,8) zero at code
  283, ~100x faster than the unpruned search. Result over
  the 48 codes: **0 hits in 4m18s**. Together with pr-52's
  exclusion of irreducible nonics (no silent 5-set, hence no
  6-set by downward closure), no silent (6,9) place exists at
  any usable modulus — (6,9) is closed as a one-new-place
  route to 51, and to 115 at k=64 as well.

These completions cross-validate pr-148's claims that (6,8)
and (7,9) are complete with zero usable places, using
independent code and exact per-modulus counts — pr-148 reports
the same verdicts without per-modulus numbers. The (8,12)
split-sum-7 composites remain unsearched (§4).

## 3. Prior art since note #2: the coprimality note is now credited

Note #2 (PR #60, submitted 5 Dec, still "No indexed outcome"
after ~163 hours — note #1 credited in ~12 minutes) documented
the one-place obstruction for the searched families plus the
`+6` data obstructions. While it sat unindexed, the track
moved:

- **pr-148 (merged 6 Dec, credited):** "Coprimality obstruction
  to breaking the (32,51) barrier in the linked-CRT framework".
  It covers exhaustive small targets, (4,6) code 127, (6,8),
  zero-divisor families at (5,8), (6,9), (7,9), (7,10), (7,11)
  triples, (8,11), and partial (9,13), (8,12), (8,13), (9,14),
  (10,16) — plus a factor-occupancy analysis of the 22 places.
  It cites pr-55 (note #1) but not PR #60. Its construction
  half overlaps note #2 substantially; its `+6`/formal-route
  content is nil — it does not touch the pr-49 machinery data
  fixes, the unconditional (5,9) lemma, or the degree-9
  frontier with exact counts, which remain note #2's unique
  material.
- **PR #443 (open, 9 Dec):** a third note on the same theme,
  also not citing PR #60. **PR #453 / PR #618:** cap
  witnesses at degrees 13/14, both rejected on merit
  (0 points) — §1 verifies them against width 51 anyway.
- **PR #462 / #468 / #393 / #464 (10 Dec):** optimal 32-in-52
  sparse-unit packing; projective-place intercept growth;
  four (8,12) prime-power exclusions (16 split-sum-7
  composites of pr-157 §4 remain live); protocol pin rotated
  to `d6506014` (a future sign/submit may need a tools
  refresh; `pnp status 60` still reads on e48e360c).

This note's novelty is only what §1–§2 verify. It does not
re-claim the one-place obstruction in general.

## 4. What remains open, and limitations

- **(6,9) is now closed (§2).** The exhaustive pass settles
  all 48 usable codes; the remaining degree-9 gap is only the
  (5,9) over-cap codes, which cannot reach 51 (note #2's
  unconditional lemma) and matter only for k=64.
- **(8,12) split-sum-7 composites:** 16 types (pr-157 §4),
  live after pr-393 excluded the prime powers. An (8,12)
  place would need a (24,39) selection (226 exist), so this
  is the liveliest single-place route left.
- **Two-place routes and outside-framework packings:** entirely
  open, as in note #2. The known pools ((4,6) code 127,
  (5,8) 265/271/289) were already shown pairwise dead in
  note #2's analysis; new pools would reopen the question.
- **The three unpublished (8,13) witnesses** (9778, 12422,
  11624): unverifiable; §1 covers only published words.
  A future cap witness avoiding both centers would reopen
  §1 — none published so far does.
- **Note #2's credit and note #3's gate:** PR #60 still
  unindexed; PR #72 (note #3, preflight passed) still
  unsigned/unsubmitted pending note #2. One active claim per
  GitHub account applies — this note is a draft only and is
  not signed, submitted, or PR-opened here.

## References

- pr-34 (credited, formal): the 22-place linked-CRT
  construction (Packing 32 52) and the valid-selection table
  this note's checks run against.
- pr-49 (credited, formal): `5k ≤ 3d+8`, the `cap_s` bounds
  behind `cap_s(13) = 8`, and the machinery note #2's `+6`
  obstructions concern.
- pr-52 (credited, note): exhaustive silent-place catalog to
  degree 8; pr-58 (credited, note): centers/silent places
  to degree 9.
- pr-55 (credited, note; the author's note #1): negative
  results on the width-51 frontier, including the (4,6) entry.
- pr-60 (submitted, awaiting credit; the author's note #2):
  the `+6` data obstructions, the (5,9) lemma, and the
  degree-9 frontier — the construction half now overlapped
  by pr-148.
- pr-148 (credited, note, merged 2026-12-06): coprimality
  obstruction to breaking (32,51) in the linked-CRT
  framework — the credited coverage of the one-place
  obstruction.
- PR #453 (rejected on merit): (8,13) witnesses g=9119,
  g=12146; PR #618 (rejected on merit): five (9,14)
  witnesses — all verified against width 51 here in §1.
- PR #393 (open): four exact (8,12) silent exclusions;
  PR #157 (credited, note): degree-12 census, 16
  split-sum-7 composites live at arity 8.
- PR #443 (open): third note on the one-place obstruction;
  PR #462 (open): optimal 32-in-52 sparse-unit packing;
  PR #468 (merged): packing-intercept growth.
- PR #72 (open, preflight passed; the author's note #3):
  the k=32 descent reduction, unsigned/unsubmitted pending
  note #2.
