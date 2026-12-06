# Exact arity 5 for every irreducible decic: the (5,10) places with witnesses

## Summary

PR #52 proved pr-34's linked-CRT packing tight at `k = 32` (exhaustive `a_max(g)` catalog to degree 8; exact group knapsack: minimum width `2k - 12` for `30 <= k <= 64`) and left open degrees 9-14. This note runs that search at degrees 9 and 10 by direct per-modulus computation. Since the computation, pr-58 (`center-catalog`) closed centers and silent places through degree 9 by type and proved `2k - 12` optimal in the enlarged framework, and `degree10-silent-catalog` finished the degree-10 silent row by type (no silent `(7,10)` place, no width improvement). Most results below independently confirm those two notes; the one value they left open is `a_max = 5` for irreducible decics, with a witness for each of the 99 (point 3).

1. **Degree 9, irreducible: all 56 nonics have `a_max = 4` exactly.** The exact value 4 is also in pr-58's type census (the irreducible type is among its 11 types at arity 4); this is an independent per-modulus confirmation, not a new result. The `(5,9)` place needed for 115 at `k = 64` is therefore excluded for irreducible moduli.

2. **Degree 9, prime powers: both cubic cubes have `a_max = 4`.** The cubes of the two irreducible cubics, 743 and 925, both have `a_max = 4` (witness `[1, 2, 8, 16]` each), also covered by pr-58's type census; confirmed here per-modulus. The non-linkable powers `x^9`, `(x+1)^9` were not finished (in pr-58's census; not coprime to either center, so they cannot affect the knapsack). A linkable `(5,9)` would have to be a prime power or a superadditive composite, and none is known at any degree `<= 8`, so `(5,9)` is excluded for every linkable prime-power nonic.

3. **Degree 10, irreducible: complete — all 99 decics have `a_max = 5` (new exact value).** All 99 were computed exactly. Witnesses are `code:a,b,c,d` for the set `[1,a,b,c,d]`:

1033:7,156,283,353; 1039:4,51,60,363; 1051:4,55,56,363; 1053:5,72,288,334; 1063:4,96,120,484;
1069:12,22,228,458; 1077:2,184,229,456; 1095:7,49,59,166; 1107:15,224,275,415; 1123:4,114,313,442;
1125:3,177,223,354; 1135:7,114,300,414; 1153:5,49,60,240; 1163:8,21,160,405; 1177:5,25,97,318;
1193:6,72,85,504; 1199:4,27,104,363; 1221:5,40,141,274; 1225:14,103,108,181; 1239:7,49,59,489;
1255:7,35,238,509; 1261:12,101,108,145; 1267:5,98,327,495; 1279:4,51,60,200; 1291:7,228,285,358;
1293:5,32,40,362; 1305:5,37,45,362; 1311:4,90,306,349; 1315:2,143,244,284; 1329:5,99,125,396;
1341:8,151,364,501; 1347:8,153,274,487; 1367:7,35,47,202; 1377:5,113,296,449; 1383:2,177,222,352;
1387:7,115,301,481; 1413:5,32,40,165; 1423:4,101,339,400; 1431:10,98,108,239; 1435:7,49,144,386;
1441:8,96,108,193; 1451:4,56,228,279; 1465:7,35,47,406; 1473:5,25,120,367; 1479:6,64,90,390;
1509:4,27,119,302; 1527:11,124,128,317; 1531:4,35,40,136; 1555:3,172,250,503; 1557:2,132,198,398;
1571:3,44,58,119; 1573:2,42,63,124; 1585:2,78,104,210; 1591:2,46,57,112; 1603:2,38,53,104;
1615:3,77,119,154; 1617:2,34,51,100; 1627:2,94,112,226; 1657:7,25,81,268; 1663:7,24,80,268;
1669:15,52,169,355; 1673:6,91,285,476; 1703:7,200,432,504; 1709:2,140,203,404; 1717:2,156,211,420;
1727:9,22,185,367; 1729:3,164,246,495; 1741:7,165,390,476; 1747:13,51,273,362; 1759:3,185,228,456;
1783:6,73,283,432; 1789:8,39,194,357; 1807:2,161,192,320; 1809:3,184,208,371; 1815:2,185,208,368;
1821:8,269,462,496; 1825:7,25,72,365; 1835:8,52,317,424; 1845:7,24,79,363; 1849:10,63,333,360;
1863:11,101,267,469; 1869:10,228,331,423; 1877:13,98,268,446; 1881:12,156,345,458;
1891:18,130,139,253; 1915:9,50,232,485; 1917:14,33,150,412; 1921:3,33,62,65; 1927:11,27,254,408;
1933:2,39,58,76; 1939:3,36,56,75; 1961:22,66,111,380; 1969:5,221,229,304; 1989:23,86,110,380;
2011:4,157,176,291; 2027:2,45,54,88; 2035:3,46,52,95; 2041:2,43,50,84; 2047:13,28,129,480

These are the first irreducible places of arity 5 (degree 8 stops at 4). The exact value 5 is new: the `degree10-silent-catalog` note bounds the irreducible type at `a_max <= 5` but exhibits no 5-set for it. They do **not** meet the pr-50 targets: `(6,10)` (115 at `k = 64`) and `(7,10)` (51 at `k = 32`) are **excluded for irreducible decics**, an instance of that note's all-type result, confirmed here per-modulus. The search is slow because `a_max = 5` forces enumeration of all 5-sets; it took two driver sessions (the first was killed, the rest resumed and finished).

4. **2k-12 stays optimal (confirmation).** Re-running the exact group knapsack with the new places, the minimum width over both pr-34 centers is still exactly `2k - 12` for every `30 <= k <= 64` (52 at `k = 32`, 116 at `k = 64`). This confirms pr-58 and the `degree10-silent-catalog` note, not a new result. A `(5,10)` is dominated by the existing `(5,8)`.

5. **Center blocks: the pooling gain is not universal.** The two pr-34 centers gain `+3` over their factor split sum (6342: split 5, actual 8; 28086: split 6, actual 9). (PR #52 §2 counted the `x` and `x+1` factors as 1 each; their `a_max` is 0.) Small composites containing `x(x+1)` gain less: `g = 120` (degree 6, split 4) has `c_max = 4` (gain 0); `g = 60` and `g = 40` (degree 5, split 3) have `c_max = 4` (gain +1). These arities are already in pr-58's brute-force center catalog; the observation that the gain is not a constant `+3` is a corollary of pr-58's data. No new center block beating the current centers was found; a full center search at degrees 9-14 was not completed (see Limits). A candidate center's `c_max` must be computed directly.

6. **Alternating-relations lemma (new).** A basis of a subspace `W` is valid iff every quadratic relation in `ker(mu: Sym^2(W) -> F_2[x]/(g))` is alternating (zero diagonal coefficients in every basis). Validity is therefore a property of `W`, not of the basis, and it is hereditary: subspaces of a good `W` are good (proof sketch in §1). This reframes the search as a subspace problem.

Scope: pr-34's framework with its two centers only.

## 1. Model

Same as PR #52 §1. A silent `delta = 0` place of arity `a` with modulus `g` of degree `n` exists iff some `w_1..w_a` of degree `<= n-2` satisfy, for every `j`: `w_j^2 mod g` is not in the span of `{w_s w_t mod g : s <= t, (s,t) != (j,j)}`. Downward closure holds, so an exact branch-and-bound finds `a_max`. A silent `(a,n)` place is a `PolyRMFE a (n-1)` (transfer lemma).

**Scaling symmetry (irreducible `g`).** If `g` is irreducible, the nonzero residues form a group, so any valid set scales to contain `w_1 = 1`; the search may fix `w_1 = 1`. This makes the degree 9-10 irreducible search feasible. It does **not** apply to the center (Good) search, whose augmented criterion is not preserved by scaling.

**Augmented Good criterion (centers).** A set of cols of degree `<= n-1` is Good iff for every `j`, the augmented vector `(w_j^2 mod g, topbit(w_j^2))` lies outside the span of the other augmented pair products in `F_2^(n+1)`. Verified against all 22 pr-34 places.

**Alternating-relations lemma.** Let `W` be the span of `{w_j}` and `mu: Sym^2(W) -> F_2[x]/(g)` the multiplication map. A relation is a coefficient vector `c_{st}` with `sum c_{st} w_s w_t = 0` in the quotient; it is alternating when all `c_{jj} = 0`. The basis is valid iff no relation has `c_{jj} != 0` for any `j`. The relations are `ker(mu)`, which depends only on `W`, and the alternating property is basis-independent. Hence validity is a property of `W`; subspaces of a good `W` are good (restrict the relations).

## 2. Result 1: degree 9, exact

All 56 irreducible nonics have `a_max = 4` (distribution: 56 x 4; none `>= 5`, none `<= 3`). PR #52 §4 proved only that no 5-set exists; the exact value 4 is also in pr-58's type census and is confirmed here per-modulus with explicit witnesses.

The cubic cubes 743 and 925 both have `a_max = 4`, witness `[1, 2, 8, 16]`. The non-linkable prime powers `x^9` (512) and `(x+1)^9` (771) were not finished; not coprime to either center, they cannot affect the knapsack.

## 3. Result 2: degree 10, complete — the (5,10) places

All ninety-nine irreducible decics computed exactly, all `a_max = 5` (witnesses in the Summary). These are the first irreducible arity-5 places. They do not meet the `(6,10)` target (k=64) or the `(7,10)` target (k=32): those targets are **excluded for irreducible decics** — no irreducible decic has `a_max >= 6` (an instance of the `degree10-silent-catalog` all-type result; the new part here is the exact value 5 with witnesses).

The exact search at degree 10 is slow: `a_max = 5` forces enumeration of all 5-sets to prove no 6-set exists. The degree-10 prime powers and degrees 11-14 were not finished; the `(6,11)`, `(7,13)` and `(8,14)` targets remain open (pr-157 settled `(7,12)` and excluded `(8,12)` for nine types).

## 4. Result 3: the extended optimum is exactly 2k-12

Re-running the exact group knapsack (same DP as PR #52 §3, with the degree 9-10 options added) over both centers gives, for every `30 <= k <= 64`, a minimum width of exactly `2k - 12` (52 at `k = 32`, 116 at `k = 64`). The new places do not help: a `(5,10)` is dominated by the existing `(5,8)`, and no `(6,10)` or higher target place exists among irreducible decics.

## 5. Reproduction

- `amax.c` (PR #52 Appendix) reproduces the degree `<= 8` catalog byte-for-byte: `./amax 2 8 > amax_2_8.txt`, 508 lines, sha256 `e6a8c0fbe8b2b11f997048fa7769e74ffb7f37f0f6907abd8633e5a962bc9da9`, exactly PR #52's published hash.
- `amax2.c` adds `--fix-one` (exact for irreducible `g`; 0 mismatches on all 69 irreducible moduli of degrees 2-8) and `--threshold T` (seed best at `T-1`, stop on a `T`-set). Degree 9: `./run_irr.sh 9`, 56/56 done. Degree 10: `./run_irr.sh 10`, 99/99 done (all `a_max = 5`). The driver was killed twice by SIGTERM and resumed with `./run_irr_resume.sh 10`, which recomputes only unfinished moduli.
- `cmax.c` is the Good-arity (center) search using the augmented product in `F_2^(n+1)`, verified against all 22 pr-34 places. `knapsack.py` is the exact group-knapsack DP (same model as PR #52 §3), extended to degrees 9-10. `validate.py` / `validate2.py` are independent Python cross-checks sharing no code with `amax.c`.
- The catalog JSON and text (`catalog_deg9_10.json`, `catalog_deg9.txt`, sha256 `7e3a6c4c0211e027e35096c34b060c2f5bec4b239fc93e5e4551ab28ba44483c`) contain every computed row with its witness. Independent checks on the completed 665-row catalog: the §2 table matches PR #52, all 665 witnesses re-verify (0 bad), 55 superadditive cases (all divisible by `x` or `x+1`), and pr-34's 20 non-center places all attain `a_max`.

## 6. Limits

- This is an exhaustive computation plus short linear-algebra lemmas, not a Lean proof. It is scoped to pr-34's framework and its two centers; it does not prove `¬PolyRMFE 32 51`, construct width 51, or address the AND-gate, sponge or GKR goals.
- The degree-10 prime powers and degrees 11-14 were not searched, so the `(6,11)`, `(7,13)` and `(8,14)` targets are neither found nor excluded (pr-157 settled `(7,12)` and excluded `(8,12)` for nine types).
- The non-linkable prime powers `x^9`, `(x+1)^9` were not finished; the `(5,9)` exclusion is complete for irreducible nonics and both cubic cubes, but not for them (they cannot affect the knapsack).
- The center search is partial (small candidates only); a full search at degrees 9-14 was not completed.
- The brute-force cross-check of `a_max` (degrees 2-6) was not re-run here; the byte-identical sha256 of the degree `<= 8` catalog is the reproduction evidence, with the independent table/witness/superadditivity checks.
- Prior-art scope: the degree-9 exact values, center arities `<= 6`, the `(6,10)`/`(7,10)` exclusions and the `2k-12` optimum are already in pr-58 and the `degree10-silent-catalog` note, and the degree-12 row is in pr-157; this note confirms them independently and adds only the exact `a_max = 5` for irreducible decics (with witnesses), the alternating-relations lemma and the fix-one method.
