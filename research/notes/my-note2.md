# Obstructions to the 5k ≤ 3d+6 improvement: every data fix for pr-49's widthTest endpoints is dead

## Summary

pr-49 proves `5k ≤ 3d+8` for all binary polynomial packings, so
`d*(32) ≥ 51`. Improving it to `5k ≤ 3d+6` would give `d*(32) ≥ 52`
with pr-34's Packing 32 52, closing `d*(32) = 52`. The improvement
needs six new `widthTest` endpoints; five fail `tested` in Lean. This
note proves **every candidate data fix for those endpoints is dead**:

1. **The tight-limit fix is dead.** The maximum `extend` length for
   groups 4 and 5 is 2 at every `d` in 5..19 (3 at `d = 21`), so
   `limit(4) = limit(5) = 1` is invalid — `groupCheck` fails with it
   at every `d`. The authors' limit values are tight.
2. **The (14,21) endpoint can never be certified.** `valid(len)` is
   true through 37 and false for 38..45, so `valid(41) = false`; and
   `d = 21` also fails `rowCheck` and `groupCheck`. The columns data
   ends at moment 36.
3. **New `dualWords` are infeasible.** For every failing tag at
   `d = 11, 14, 16`, some slot word lies in the span of the others, so
   no separating vector exists and `fastSep` can never hold. Explicit
   witness at `d = 14` (§4).
4. **Some tags are unfixable by any data.** The (5,6) tags 16, 32, the
   (7,9) tag 48, and the (8,11) tags 49, 50, 52, 56 need a chosen set
   or `H` longer than the number of groups the tag has (§5).
5. **The chosenSet tweak is moot.** Putting group 3 last instead of
   excluding it re-tests all 13 endpoints with identical verdicts
   (§6).

**Conclusion.** The `+6` route as currently structured is closed:
no new `limit`, `dualWords`, or `chosenSet` data can certify the six
endpoints. The bound `5k ≤ 3d+8` stands. What remains is a different
proof — induction, new mathematics, or an `altM` redesign that still
leaves (5,6)/(7,9) blocked (§7). This note does **not** prove
`¬(5k ≤ 3d+6)` in general (see §8).

## 1. Framework and method

pr-49's `widthTest k d` is `valid (2*d-1) && rowCheck d &&
groupCheck d && tested k d`, where `tested` checks every tag with
`cost t ≥ k` passes via `ordinary` (needs `d-k < |S|` and `fastSep`
through `dualWords`) or `alternate` (needs `d-k < |H|` and `altM`).
The actual **data tables** are two: `limit g` (1 for `g < 4`, 2 for
`g ≥ 4`, a claim verified by `groupCheck`) and `dualWords d mask g`
(only `d ∈ {5,7,10,12,15}` — nothing for `d ∈ {6,9,11,14,16}`).
`groups`, `chosenSet`, and `cost` are **derived** from the tag bits,
not tables: `chosenSet` is the tag's groups minus 3, truncated to
`d-k+1`.

Method: an exact Python replica of pr-24's `CubicTables`/`CubicSeparation`
and pr-49's `WidthLadder` (`cubic_replica.py`, `dual_search.py`),
validated by reproducing **all 13 Lean `#eval` verdicts exactly** —
the seven pr-49 certified endpoints evaluate to `[]` and the six new
endpoints fail with the exact tag lists of §5. Key negative claims are
additionally verified by Lean `#eval` on the verbatim pr-24
definitions (`lean-check/GroundTruth.lean`, Lean 4.36.0, no imports):
`valid 41 = false`, `valid 37 = true`, `(extra 6 4 52).length = 2`,
`(extra 6 5 28).length = 2`, `groupCheck 6 = true`,
`groupCheckTight 6 = false`, and the XOR of §4 equals 5.

The six endpoints and their failing tags (unchanged throughout):

| endpoint | failing tags |
|---|---|
| (5,6) | [16, 32] |
| (7,9) | [48] |
| (8,11) | [23, 27, 29, 30, 39, 43, 45, 46, 49–62] (22 tags) |
| (10,14) | [55, 59, 61, 62] |
| (11,16) | [63] |
| (14,21) | [] (passes `tested`, fails `valid`/`rowCheck`/`groupCheck`) |

## 2. The tight-limit fix is dead

If `limit(4) = limit(5) = 1` were valid, `cost t = 3 + #groups(t)`
and (5,6), (7,9), (10,14), (11,16) would pass by exemption, leaving
only (8,11) tags 55, 59, 61, 62. But the limit is false. Maximum
`extend` length per group:

| d | g=0 | g=1 | g=2 | g=3 | g=4 | g=5 |
|---|---|---|---|---|---|---|
| 5..19 | 1 | 1 | 1 | 1 | **2** | **2** |
| 21 | 1 | 2 | 1 | 3 | 3 | 3 |

Groups 4 and 5 genuinely need length 2 at every `d ≤ 19`, so
`limit(4) = limit(5) = 1` makes `groupCheck` fail at every `d` —
and `widthTest` needs `groupCheck`. The authors' limits are tight
(for `g < 4` the max is 1, equal to the limit, at all `d ≤ 19`).
Witnesses with `|extra d g w| = 2`: `d=6`: `g=4, w=52, ex=[14,41]`,
`g=5, w=28, ex=[46,37]`; `d=9`: `g=4, w=116, ex=[334,233]`,
`g=5, w=92, ex=[302,229]`; `d=11`: `g=4, w=628, ex=[1870,1257]`,
`g=5, w=1628, ex=[1838,741]`. Lean: `groupCheckTight 6 = false`.

## 3. The valid() boundary and d = 21

`valid(len)` is true through `len = 37` (`d = 19`) and false for
`38..45`: the columns data (`columns`, pr-24) runs "through moment
36" by its own comment, so no length beyond 37 can validate. Hence
`valid(41) = false` and `widthTest 14 21` — which needs `valid(41)` —
is impossible. Worse, `d = 21` is triply dead: `rowCheck 21 = false`
and `groupCheck 21 = false` as well (groups 1, 3, 4, 5 exceed their
limits; first failing slots `(1887436,2)`, `(1273270,2)`,
`(1572864,3)`, `(994908,3)`). Any `+6` proof must not need `d = 21`
as a base case.

## 4. New dualWords are infeasible

`ordinary` needs `fastSep`, i.e. a separating vector for each
`g ∈ S` against the slot words of the other groups. The feasibility
test is exact linear algebra over GF(2): `fastSep` is possible only
if **no** slot word `w ∈ slots(d,g)` lies in the span of the other
groups' slot words. For every failing tag at `d = 11, 14, 16`
(including with the §6 chosenSet), some `w` does lie in that span —
at **every** `g ∈ S` for all 18 length-4 tags at `d = 11`, all 4 tags
at `d = 14`, and tag 63 at `d = 16`. So no `dualWords` entry for
`d ∈ {11,14,16}` can ever make `fastSep` hold.

Explicit witness (`d = 14`, `S = [0,1,2,4,5]`, `g = 0`, `w = 5`):
`5 = 13107 ^^^ 8192 ^^^ 2048 ^^^ 14964 ^^^ 7482 ^^^ 3741 ^^^ 11868
^^^ 9675 ^^^ 14706`, a XOR of nine words from the other groups'
slots. The checker is validated on the known-good table entries:
`fastSep` is true and the checker reports FEASIBLE for `d = 10`
mask 7, `d = 12` masks 23/51, `d = 7` masks 3/17 — so the
infeasibility verdicts are the checker's true negatives, not a bug.

## 5. Group-count obstructions: unfixable by any data

`ordinary` needs `d-k < |S|` and `alternate` needs `d-k < |H|`,
where `S` and `H` are subsets of the tag's groups. So a tag with
`n` groups can never satisfy a length gate above `n`, whatever data
is supplied:

- (5,6): tags 16 (`[4]`) and 32 (`[5]`) have 1 group, need `> 1`.
- (7,9): tag 48 (`[4,5]`) has 2 groups, need `> 2`.
- (8,11): tags 49, 50, 52, 56 have 3 groups, need `> 3`. (These four
  are `dualWords`-feasible with `|S| = 3` — the block is purely the
  length gate, not separation.)
- The other 18 (8,11) tags have 4 groups and fail §4 as well.

Only an exemption (dead by §2) or a redesign of what `S`/`H` range
over could fix these tags; no table extension can.

## 6. The chosenSet tweak is moot

The one `chosenSet` change available without a redesign — put group
3 **last** instead of excluding it, so `|S| = min(#groups, d-k+1)` —
was re-tested on all 13 endpoints: **identical verdicts**. It fixes
the length gate for tags containing group 3 (e.g. (10,14) tags 59,
61, 62 reach `|S| = 5`), but `fastSep` is infeasible for all of them
(§4), and it regresses nothing (the certified seven still pass).
`dualWords` for `d = 11` is therefore also pointless: (8,11) stays
failed on tags 49, 50, 52, 56 regardless.

## 7. What remains

The `+6` route as structured — six new `widthTest` endpoints under
pr-24/pr-49 data — is closed. The routes that remain are the ones
from the option analysis in pr-55's §7: **(A)** an induction that
closes the bound without the six endpoints; **(B)** new mathematics
(a different bound family); **(D)** an existential `altM` redesign,
which still leaves (5,6)/(7,9) blocked by §5 and is a significant
refactor of `chooseM`/`chooseSound`/`altBound`. The bound
`5k ≤ 3d+8` stands, and `d*(32) ∈ {51, 52}` is unchanged.

## 8. What this does not do, and limitations

- This note does **not** prove `¬(5k ≤ 3d+6)` in general; it proves
  the **data route** is closed: no `limit`, `dualWords`, or
  `chosenSet` data can certify the six endpoints.
- The `tested` verdicts and feasibility checks are computations in an
  exact Python replica, validated against Lean `#eval` on all 13
  endpoints; the three key negative claims are Lean `#eval`s on the
  verbatim definitions. They are not `decide` proofs inside a
  `widthTest` certificate — that would require the full pr-24/pr-49
  assembly, which evaluates the same verdicts.
- `dualWords` feasibility was checked for the failing tags' `S` sets
  only (the sets `ordinary` would use); other `(d, S)` pairs were not
  audited, since no endpoint needs them.

## References

- pr-24 (credited, formal, 780/900 pts): `CubicFinish`/`CubicTests`
  — the `limit`/`dualWords` tables, `valid`/`rowCheck`/`groupCheck`,
  and the `tested` machinery audited here.
- pr-34 (credited, formal, 600/600 pts): Packing 32 52 via the
  2k-12 linked-CRT construction — the upper bound the `+6` route
  would meet.
- pr-49 (credited, formal, 480/600 pts): `5k ≤ 3d+8` for all binary
  polynomial packings; its six new `widthTest` endpoints are the
  subject of this note.
- pr-55 (credited, note, 300 pts; merged 2026-12-05T06:50:37Z):
  negative results on the width-51 frontier; its §7 left the `+6`
  proof "in progress" — this note settles its data route.
- pr-50 (credited, note, 300 pts): the 2k-12 packing is tight at
  k=32. pr-52 (credited, note, 300 pts): moduli of degree ≤ 8.
  pr-58 (credited, note, 300 pts; merged 2026-12-05T07:13:00Z):
  every center and silent place of degree ≤ 9. pr-47 (rejected):
  d*(32) packing ladder audit, stating the closing condition.
