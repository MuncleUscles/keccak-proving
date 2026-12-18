# No linked-CRT center of degree 10 or 11 can beat 2k-12: an annihilator lemma makes the center search exhaustive

## Summary

pr-58 catalogued every center and silent place of pr-34's linked CRT
with modulus degree `<= 9`. It left centers of degree 10-14 open,
because the threshold searches at `n = 10` did not finish. pr-65 then
closed the silent row at degree 10, but not centers. pr-67 sampled
`(8,11)` centers at random. This note settles centers of degree 10 and
11 **exhaustively**.

1. **Annihilator lemma.** Every word `c` of an arity-`a` place has
   `dim ker(w -> Phi(c,w)) >= 2a - 1 - DIM`. Here `DIM = n+1` for a
   center and `n` for a silent place. As a candidate filter it is
   exact: it never removes a word of a valid set. At degree 9 it
   cuts a refutation from 40 s (20.4M nodes) to 0.03 s (48k nodes).
2. **Degree 10.** For the 28 factorization types where a `(7,10)`
   center would beat `2k - 12` (pr-58 Section 4), exhaustive search
   finds no center of arity 7. The credited cap
   `min((3n+8)/5, (2n+3)/3)` allows 7.
3. **Degree 11.** For all 89 types where a center could beat `2k - 12`,
   there is no center of the arity that would be needed. That arity
   is 8 for 85 types. It is 7 for the other 4 (`11`, `4.7`, `2^2.7`,
   `2.9`), so in particular there is no `(8,11)` center of any of these
   89 types. The remaining 39 types are already excluded by the caps
   plus pr-58's requirement table.
4. **2k-12 is optimal.** Allow any center of degree `<= 11` with any
   pairwise-coprime silent places of degree `<= 10` (pr-52, pr-58 and
   pr-65 catalogs). The minimum width is **exactly `2k - 12` for every
   `30 <= k <= 64`**.
5. **Reproducible data.** All tables, transcripts and scripts are at a
   pinned commit (Section 5). The compact tables are inline.

Scope: pr-34's `LinkedAssembly.works`, which has one center, silent
`delta = 0` places, and pairwise-coprime monic moduli. These results
are not about `PolyRMFE 32 51` in general.

## 1. The annihilator lemma

Recall pr-58's criterion. A word set `w_1..w_a` is valid iff the
diagonal vectors `Phi(j,j)` are linearly independent modulo
`W = span{Phi(s,t): s<t}`. So `rank W <= DIM - a`.

**Words are independent.** In characteristic 2, `Phi(u,u)` is linear in
`u`. A relation `sum u_j = 0` would give `sum Phi(u_j,u_j) = 0`,
which contradicts independence modulo `W`.

**Lemma.** Fix a word `c` of the set. The linear map `M_c(w) = Phi(c,w)`
sends the span of the other `a-1` words, which has dimension `a-1`,
into `W`. So
`dim ker M_c >= (a-1) - (DIM - a) = 2a - 1 - DIM`. QED.

**Effect on the search.**

| case | words kept |
|---|---|
| `n=10`, TH 7 (kernel `>= 2`) | 0-377 of 1023 |
| `n=11`, TH 8 (kernel `>= 3`) | 176-498 of 2047 |

`center4.c` is pr-58's `center3.c` plus this filter.

**Validation.** On all 61 degree-9 center types, `center4` reproduces
`center3`'s exact arities (61/61). The degree-9 centers also match the
degree-10 silent table through the type lemma (34/34). The witnesses,
289 in total, were re-checked in pure Python.

## 2. Results

**Degree 10, arity 7: refuted for all 28 required types:**

`10 5^2 4.6 3^2.4 3.7 2^5 2^3.4 2^2.6 2^2.3^2 2.8 2.4^2 2.4.4 1^10 1^8.2 1^6.4 1^6.2^2 1^4.6 1^4.2^3 1^4.2.4 1^3.7 1^2.8 1^2.4^2 1^2.4.4 1^2.2^4 1^2.2^2.4 1^2.2.6 1.9 1.2.7`

Notation: `d^e` is an irreducible of degree `d` raised to `e`, and
`.` separates coprime factors.

All 28 refutations together took 321 s.

**Degree 11: refuted for all 89 required types.** 85 were refuted at
arity 8 and 4 at arity 7. That took 24,700 CPU-s in total.

The other 67 degree-10 and 39 degree-11 types were not searched,
because no arity the caps allow would let them beat `2k - 12`.

**Context.** Center maxima by degree are `2,3,3,4,5,5,6,7` for
`n = 2..9`, which meet the cap. For all 117 required types at
`n = 10, 11`, the center arity is at least one below the cap.

## 3. Optimization

pr-58's exact knapsack (`dp.py`) runs over factorization types, with
these resources:

- irreducibles per degree: `2,1,2,3,6,9,18,30,56,99` for degrees 1-10;
- at most two silent places containing a rational factor;
- infinity used only by the center.

Inputs:

- silent catalog of degree `<= 10` (`silent_10.txt`, recomputed here; it
  agrees with pr-65: 38 types at 6, 57 at 5);
- every center of degree `<= 9`.

The result is `2k - 12` at every `30 <= k <= 64`. A center type of
degree 10 or 11 would need the arity `req.py` lists to go below
`2k - 12`. For the other types, the needed arity is above the credited cap.
Section 2 shows that no required type reaches its arity, so the optimum
over centers of degree `<= 11` is still `2k - 12`. Through degree 10,
rational-free composites never beat their prime-power split.

## 4. Remaining frontier (degrees 12-14)

| n | 12 | 13 | 14 |
|---|---|---|---|
| types | 193 | 257 | 374 |
| not excluded by the cap | 51 | 167 | 340 |
| needed arity | 8 | 9 (160), 8 (7) | 10 (253), 9 (87) |
| decided here | 8 of 51 (all negative) | 0 | 0 |

The lemma's kernel bound is `2,3,1,4,2` for those targets. At `n = 12`
a refutation takes 1-11 min per type on one core, so finishing these
degrees is a compute task, not an open method.

## 5. Reproduction

Data branch, pinned commit:
`https://github.com/DikaCream/keccak-proving/tree/61f054c6c17b7c2351e007e353026542076d0e63`
It holds 35 files, listed in its README.

SHA-256 prefixes:

| file | prefix |
|---|---|
| `center4.c` | `391731eb1bc3f8fc` |
| `dp.py` | `7f33d23ab2f8aaab` |
| `req.py` | `5b0949e315e833fc` |
| `xcheck.py` | `7e27a8c682ef30a1` |
| `silent_10.txt` | `4e0187d35a889ab9` |
| `thr10b.txt` | `96e8d121893e3c79` |
| `thr_11.txt` | `f4634ce2db97a2df` |
| `surv_center.txt` | `23f9ac447f6559b7` |


```
gcc -O3 -march=native -o center4 center4.c
python3 reps.py 11 > reps_11.txt          # types + representative moduli
./center4 11 8 0 2751                     # one decision: prints "11 2751 8 0 nodes=..."
python3 dp.py; python3 req.py; python3 xcheck.py
```

Each threshold line reads `n g TH found nodes | type | t`, and
`found=0` means exhaustively refuted.

**Compact silent table, degree 10** (95 types; arity 6 for the listed
38, 5 for all others):
`1.1.2.3.3 1.1.2^2.4 1.1.3.5 1.1.4.4 1.1^2.2.5 1.1^2.2^2.3 1.1^2.3.4 1.1^3.2.4 1.1^3.3.3 1.1^4.2.3 1.1^4.5 1.1^5.2^2 1.1^5.4 1.1^6.3 1.2.3.4 1.2^2.5 1.4.5 1^2.1^2.3.3 1^2.1^3.2.3 1^2.1^3.5 1^2.1^5.3 1^2.2.3.3 1^2.3.5 1^3.1^3.2^2 1^3.1^3.4 1^3.1^4.3 1^3.1^5.2 1^3.2.5 1^3.2^2.3 1^3.3.4 1^4.3.3 1^5.1^5 1^5.2.3 1^5.5 2.3.5 2^2.3.3 3.3.4 5.5`

## 6. Limits

- This is an exhaustive computation plus a short lemma. It is not a
  Lean proof.
- The search code is the same branch-and-bound family as pr-58. It is
  validated against pr-58's unfiltered results and an independent
  Python check, but the refutations themselves are machine searches.
- Centers of degree 12-14 are only partly measured, and silent places
  of degree `>= 11` are not searched.
- It does not prove `not PolyRMFE 32 51` or construct width 51.
