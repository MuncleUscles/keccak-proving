# No silent place of modulus degree at most 8 breaks 2k-12: an exhaustive catalog for pr-34's linked-CRT framework

## Summary

pr-50 proved pr-34's linked-CRT packing tight at `k = 32` for its fixed
22 places. It left open one search: a new non-center place (`Good`,
`Silent`, `delta = 0`) whose `(arity, degree)` meets pr-50's §4
target table, such as a third `(2,3)`, a `(3,4)` or a `(4,6)`. This note
runs that search for **every** monic modulus `g` over GF(2) of degree
`n <= 8` (508 moduli, including reducible ones and prime powers). It
then solves the selection problem exactly.

1. **Catalog.** `a_max(g)` is the largest arity of a silent,
   `delta = 0` place with modulus `g`. For irreducible `g` the values
   are deg 1:0, 2:1, 3:2, 4:2, 5:3, 6:3, 7:3 (all 18 septics) and
   8:4 (all 30 octics). Each of pr-34's 20 non-center places attains
   `a_max` of its modulus.
2. **Superadditivity comes only from `x` and `x+1`.** In 55 reducible
   moduli of degree `<= 8`, the modulus beats its best coprime split.
   All 55 are divisible by `x` or `x+1`. Both centers, 6342 and 28086,
   contain `x(x+1)`. For linkable moduli, a composite place therefore
   never beats separate places.
3. **2k-12 stays optimal.** Fix either pr-34 center and allow any
   pairwise-coprime family of silent places of degree `<= 8` that are
   coprime to it. The minimum width is still exactly `2k - 12` for
   every `30 <= k <= 64`: 52 at `k = 32` and 116 at `k = 64`. No entry
   of pr-50's target table is realizable at degree `<= 8`.
4. **Transfer lemma and what remains.** A silent place `(a, n)` is a
   `PolyRMFE a (n-1)`. So credited pr-49 (`5k <= 3d+8`) and pr-37
   (`3k <= 2d+3`) cap `a`. For `n = 9..14`, a single extra place would
   need exactly the capped arity to reach 51 at `k = 32`. A threshold
   search over all 56 irreducible nonics finds no silent 5-set, which
   excludes the `(5,9)` place needed for 115 at `k = 64`.

The scope is pr-34's framework with its two centers. This is not a
statement about `PolyRMFE 32 51` in general. Any further improvement
must come from a new **center block** or an extremal silent place of
degree `>= 9`.

## 1. Model

In `LinkedAssembly.works`, place `i` has monic modulus `g i` of degree
`n_i`, an encoder `e i` and a projection `p i`. Moduli are pairwise
coprime, and the width is `sum n_i`. A non-center place has two
constraints:

- **Silent:** coefficient `n_i - 1` of every `e i u` is 0, so
  `cols < 2^(n_i-1)` and the encoder degree is `<= n_i - 2`.
- **`delta = 0`:** `rec` becomes `p i ((e i u * e i v) %ₘ g i) = u*v`.

`Good` checks this identity on basis pairs, with a linear
`project (row t)`.

**Decoder criterion.** Let `w_j = e(unit_j)`. The identity is bilinear
and symmetric. So a silent `delta = 0` place of arity `a` exists if and
only if some `w_1..w_a` of degree `<= n-2` satisfy, for every `j`:
`w_j^2 mod g` is not in the span of
`{w_s w_t mod g : s <= t, (s,t) != (j,j)}`.

- If the condition holds, row `j` of `p` is any functional that is 1
  on `w_j^2 mod g` and 0 on that span.
- If `p` exists, its row `j` is such a functional.

**Downward closure.** Removing a `w_s` only shrinks the spans. So
subsets of valid sets are valid. An exact branch-and-bound finds
`a_max`, and a place may drop channels, which justifies "arity `>= k`"
below.

**Transfer lemma.** Take `emb u = sum u_j w_j` (degree `< n-1`) and
`proj q = p(q mod g)`. Both are linear, and
`proj(emb u · emb v) = u*v`. So a silent `(a, n)` place is a
`PolyRMFE a (n-1)`.

## 2. Result 1: exact catalog, degree 2 to 8

Degree-1 moduli force the encoder degree to `<= -1`, so their arity
is 0. The table counts moduli by `a_max`, written as count×`a_max`.

| deg | irreducible | reducible, coprime to `x(x+1)` | divisible by `x` or `x+1` |
|---|---|---|---|
| 2 | 1×1 | none | 3×1 |
| 3 | 2×2 | none | 6×2 |
| 4 | 3×2 | 1×2 | 12×2 |
| 5 | 6×3 | 2×3 | 24×3 |
| 6 | 9×3 | 6×3, 1×4 (code 127) | 33×3, 15×4 |
| 7 | 18×3 | 14×4 | 26×3, 70×4 |
| 8 | 30×4 | 21×4, 13×5 | 101×4, 91×5 |

pr-34's non-center places all attain `a_max` of their modulus:

- codes 11 and 13: `(2,3)`
- code 31: `(2,4)`
- codes 37, 41, 47, 55, 59, 61: `(3,5)`
- codes 67, 73, 87, 91, 97, 103, 109, 115: `(3,6)`
- codes 283 and 285: `(4,8)`
- code 7: `(1,2)`

An independent re-derivation found each place's decoder rows by brute
force over all `2^n` functionals.

**Composites.** `a_max(g)` was compared with the best sum over every
partition of `g`'s prime-power factors into at least two coprime
blocks. The 55 wins are all divisible by `x` or `x+1`. Examples:
`x(x+1)` gives 1 against 0, and `x(x^4+x+1)` (code 38) gives 3 against
2. Pooling rational channels is how pr-34's centers gain. The coprime
moduli are all matched by a split. The degree-6 arity-4 modulus
`127 = (x^3+x+1)(x^3+x^2+1)` is places 1 and 2 combined. `265 = 11·47`
and `271 = 13·59` are a cubic place plus a quintic place.

## 3. Result 2: the extended optimum is exactly 2k-12

The centers factor as:

- `6342 = x(x+1)(x^2+x+1)(x^4+x+1)(x^4+x^3+1)`
- `28086 = x(x+1)(x^4+x+1)(x^4+x^3+1)(x^4+x^3+x^2+x+1)`

So every linkable modulus is coprime to `x(x+1)`, and by Result 1 it
can be split into prime powers without loss. Fix the center: place 0,
`(8,12)`, or place 20, `(9,14)`. The problem becomes a group knapsack.
Each irreducible `q` that does not divide the center is used at most
once, as some `q^e` with `deg <= 8`. That choice has value
`a_max(q^e)` and cost `deg q^e`. The objective is to minimize the cost
subject to arity `>= k - arity(center)`.

Exact dynamic programming over `30 <= k <= 64` gives two results:

- pr-34's own non-center places reproduce `2k - 12` at every `k`.
- The full catalog gives **exactly `2k - 12` at every `k`**. It adds
  the 18 septics, the 28 unused octics, sextic 117, and all prime
  powers, and none of them helps either center.

pr-50's targets at degree `<= 8`:

- **A third `(2,3)`:** only two irreducible cubics exist.
- **`(3,4)`:** every quartic has `a_max = 2`.
- **`(4,<=6)`:** quintics stop at 3. The only coprime arity-4 sextic is
  127, which is places 1 and 2 combined.
- **`(5..8, ...)`:** the maximum at degree `<= 8` is 5, and every
  coprime arity-5 octic is matched by a split.

## 4. Result 3: degree 9-14 requirements

pr-34's 15-bit words allow `n <= 14`. For each `n`, the dynamic program
was rerun with one extra hypothetical coprime silent place `(a, n)`.
The table gives the least `a` that reaches width 51 at `k = 32` or 115
at `k = 64`. It also gives the cap from the transfer lemma with pr-49
and pr-37, using `d = n-1`.

| n | 9 | 10 | 11 | 12 | 13 | 14 |
|---|---|---|---|---|---|---|
| needed, k=32 | 6 | 7 | 7 | 8 | 8 | 9 |
| needed, k=64 | 5 | 6 | 6 | 7 | 7 | 8 |
| credited cap | 6 | 7 | 7 | 8 | 8 | 9 |

At `k = 32`, every row needs an extremal place that meets the cap.
No modulus of degree `<= 8` is extremal: the cap at `n = 8` is 5, and
coprime octics reach 5 only through a split. For the `(5,9)` target
at `k = 64`, a threshold search covered all 56 irreducible nonics,
with the incumbent seeded to 4 and the search proving no 5-set exists.
**None admits a silent 5-set.** Reducible nonics and degrees 10-14 were
not searched.

## 5. Reproduction

- `amax.c` (Appendix) is an exact clique-style branch-and-bound over
  the decoder criterion. Run `./amax 2 8 > amax_2_8.txt`. That takes
  about 9 minutes on one core and writes 508 lines of
  `n g a_max w_1..w_a`, with sha256
  `e6a8c0fbe8b2b11f997048fa7769e74ffb7f37f0f6907abd8633e5a962bc9da9`.
- The degree-9 run uses the same program with
  `best` initialized to 4. All 56 irreducible nonics print -1.
- The group-knapsack script and the independent Python cross-checks
  are in the PR description. The cross-checks share no code with
  `amax.c`:
  - pr-34's decoders;
  - plain subset enumeration of `a_max` for all 124 moduli of degree
    2-6;
  - re-verification of all 508 witnesses;
  - a separate branch-and-bound for irreducible septics and octics and
    coprime sextics.

  All agree, with 0 mismatches.

## 6. Limits

- This is an exhaustive computation plus short linear-algebra lemmas.
  It is not a Lean proof.
- It is scoped to pr-34's framework and its two centers. It does not
  prove `¬PolyRMFE 32 51` (`d*(32) ∈ {51,52}` after pr-49), construct
  width 51, or search new center blocks.
- Degree 9-14 non-center moduli are covered only by the credited caps
  and the irreducible-nonic threshold search.
- It does not address the AND-gate, sponge or GKR goals.

## Appendix: `amax.c`

```c
// Exhaustive max arity of a "silent, delta=0" linked-CRT place (pr-34 LinkedRange Good+Silent)
// For monic g of degree n over GF(2): find max a s.t. exist distinct w_1..w_a in polys of deg<=n-2
// with w_j^2 mod g NOT in span{ w_s w_t mod g : s<=t, (s,t)!=(j,j) } for every j.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef unsigned int u32;
static int n; static u32 g; static u32 *prod; static int NV;
static u32 mulmod(u32 a,u32 b){u32 r=0;for(int i=0;i<32;i++) if(b>>i&1) r^=a<<i; // deg<=2n-4
  for(int i=31;i>=n;i--) if(r>>i&1) r^=g<<(i-n); return r;}
// rank-insert into basis indexed by top bit
static int ins(u32 *B,u32 v){for(int i=n-1;i>=0;i--) if(v>>i&1){ if(!B[i]){B[i]=v;return 1;} v^=B[i];} return 0;}
static int valid(int *S,int a){ // check all j
  for(int j=0;j<a;j++){u32 B[32];memset(B,0,sizeof B);
    for(int s=0;s<a;s++)for(int t=s;t<a;t++){ if(s==j&&t==j) continue; ins(B,prod[S[s]*NV+S[t]]);}
    if(!ins(B,prod[S[j]*NV+S[j]])) return 0;}
  return 1;}
static int best; static int bestS[64]; static int S[64]; static long nodes;
static void dfs(int a,int *cand,int nc){
  if(a>best){best=a;memcpy(bestS,S,sizeof(int)*a);}
  if(a+nc<=best) return;
  int *nx=malloc(sizeof(int)*nc);
  for(int i=0;i<nc;i++){ if(a+(nc-i)<=best) break; S[a]=cand[i]; int m=0;
    for(int k2=i+1;k2<nc;k2++){S[a+1]=cand[k2]; if(valid(S,a+2)) nx[m++]=cand[k2];}
    nodes++; dfs(a+1,nx,m);}
  free(nx);}
int main(int argc,char**argv){ int nlo=atoi(argv[1]),nhi=atoi(argv[2]);
  for(n=nlo;n<=nhi;n++){ NV=1<<(n-1); prod=malloc(sizeof(u32)*NV*NV);
   for(u32 low=0;low<(1u<<n);low++){ g=(1u<<n)|low;
    for(int x=0;x<NV;x++)for(int y=0;y<NV;y++) prod[x*NV+y]=mulmod(x,y);
    int cand[1<<12],nc=0; for(int v=1;v<NV;v++){S[0]=v; if(valid(S,1)) cand[nc++]=v;}
    best=0;nodes=0; dfs(0,cand,nc);
    printf("%d %u %d",n,g,best); for(int i=0;i<best;i++) printf(" %d",bestS[i]); printf("\n"); fflush(stdout);}
   free(prod);}
}
```
