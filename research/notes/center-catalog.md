# Every center and every silent place of modulus degree <= 9: an exact catalog for pr-34's linked CRT, and 2k-12 is still optimal

## Summary

pr-52 (credited) catalogued all **silent** places of modulus degree
`<= 8`. It showed that, with pr-34's two fixed centers, no such place
beats width `2k - 12`. It left two searches open: new **center** blocks,
and silent places of degree `>= 9`. This note closes both through
degree 9 and adds a structural lemma that explains why centers matter.

1. **Type lemma.** The arity of a place depends only on the factorization
   type of its modulus, the multiset of `(deg q, e)` over `g = prod q^e`.
   A **center** with modulus `g` has exactly the arity of a silent place
   with type `type(g) + {(1,1)}`. The point at infinity acts as one more
   rational place. A finite modulus over GF(2) has at most two rational
   places (`x`, `x+1`), but a center can use three (`x`, `x+1`, `infinity`).
   This is why pr-34's centers beat every silent place.
2. **Exact center catalog, degree <= 9.** All 124 center moduli of degree
   2-6 were solved by brute force. Every factorization type of degree
   7, 8 and 9 was solved exactly: 27, 45 and 61 types. The largest
   arities are `2,3,3,4,5,5,6,7` for `n = 2..9`. The single degree-9 type
   that reaches 7 is `x (x+1)^2 c1 c2`, where `c1` and `c2` are the two
   cubics (code 774). It gives an explicit pr-34 `Place` with `(7,9)`.
   That is a `PolyRMFE 7 9` that meets **both** credited bounds with
   equality: pr-37 `3*7 = 2*9+3` and pr-49 `5*7 = 3*9+8`.
3. **Exact silent catalog, degree 9.** All 61 types of degree 9 were
   solved: 11 have arity 4, 45 have arity 5 and 5 have arity 6. This
   completes pr-55, which scanned 20 of 48 composite `(6,9)` codes. Every
   arity-6 nonic contains `x` or `x+1` and both cubics. Through degree 9,
   no rational-free composite beats its prime-power split.
4. **2k-12 is optimal for the enlarged framework.** Allow **any** center
   of degree `<= 9`, not only pr-34's two, plus any pairwise-coprime
   family of silent places of degree `<= 9` coprime to it. An exact
   optimization (resource-constrained knapsack over the factorization
   types) gives minimum width **exactly `2k - 12` for every
   `30 <= k <= 64`**: 52 at `k = 32` and 116 at `k = 64`. Many different
   centers tie. None goes below.
5. **The remaining frontier, measured.** For every center type of degree
   10-14, the note computes the least arity that would beat `2k - 12`
   against the degree-`<= 9` catalog. It compares that with the credited
   cap for a center `(a,n)`, which is a `PolyRMFE a n`:
   `a <= min((3n+8)/5, (2n+3)/3)`. Of 95, 128, 193, 257 and 374 types
   for `n = 10..14`, only 28, 89, 51, 167 and 340 are not already
   excluded. In almost every case they need arity equal to the cap: an
   extremal center like `(7,9)` one degree higher.

Scope: pr-34's `LinkedAssembly.works` (one center, silent `delta = 0`
places, pairwise-coprime monic moduli), not `PolyRMFE 32 51` in general.

## 1. Model

`LinkedAssembly.works` takes one center `c` and pairwise-coprime monic
moduli `g_i`. For `i != c`, the hypotheses are `Silent` and `delta_i = 0`.
For the center, local words have degree `<= n-1`, and its decoder adds
`top(w_s) top(w_t) * delta` to a linear function of `w_s w_t mod g`. Here
`top` is the coefficient of `x^(n-1)`.

**Decoder criterion.** Write `Phi(s,t)` for the vector of all local
data the decoder may read. For a silent place, that is
`w_s w_t mod g` in `GF(2)^n`. For the center, it is
`(w_s w_t mod g, top_s top_t)` in `GF(2)^(n+1)`. Words `w_1..w_a` form a
valid place iff each `Phi(j,j)` lies outside the span of all other
`Phi(s,t)`. This is pr-52's criterion, extended to the center by one
coordinate; the rows of `proj` and the `delta` vector are exactly the
separating functionals. In characteristic 2, `Phi(j,j)` is the
Frobenius image of `w_j`, so it is **linear** in `w_j`. The criterion
is therefore equivalent to this: the diagonal vectors are linearly
independent modulo `W = span{Phi(s,t): s < t}`. It is downward closed,
so arity `a` forces `rank W(S) <= DIM - a` for every subset `S`. The
search uses that as a strong prune.

## 2. The type lemma

Let `R = F2[x]/(g)`. Center words are all of `R`, since every residue
has a unique representative of degree `<= n-1`. Silent words are the
kernel of `lambda(r) = coeff_{n-1}(r)`. `lambda` is nondegenerate on
`R`: if `r != 0` has degree `m`, then `lambda(r x^(n-1-m)) = 1`.

By CRT, `R = prod_i L_i` with `L_i = F2[x]/(q_i^e_i)`, which is
isomorphic to `F_{2^d}[t]/(t^e)`. This is a Frobenius local algebra
that depends only on `(d,e)`. A nondegenerate functional on `prod L_i`
is a sum of nondegenerate functionals on each factor, and on a
Frobenius algebra any two of them differ by a unit:
`lambda' = lambda(beta *)`. Given two moduli of the same type, take
an algebra isomorphism `psi` and choose a unit `beta` with
`lambda' (beta psi(r)) = lambda(r)`. Then `T(w) = beta psi(w)` preserves
the encoder constraint, and it maps products by
`Phi -> beta^2 psi(Phi)` (and leaves `top_s top_t` unchanged), which is
a linear bijection of the decoder space. The criterion is invariant
under such bijections, so the arity depends only on the type.

**Center = silent plus one rational place.** For a center, `top(w) =
lambda(w)`. So the center data is
`(w mod g, lambda(w)) in R x F2`, with free words. For a silent place
of modulus `g * l`, where `l` is rational, the data is `R x F2` with
the constraint `lambda_g-part(w) + c*ev_l(w) = 0`, `c != 0`. Solving for
the `F2` coordinate gives the same structure. Hence
`center_arity(g) = silent_arity(type(g) + {(1,1)})`.

**Checks.** Verified computationally as well:

- all 508 silent moduli of degree `<= 8` in pr-52's catalog are
  consistent within types;
- brute-force center arities of degree `<= 6` match the silent
  catalog of type `type(g) + {(1,1)}` in all 93 comparable cases;
- the degree-8 center results match the degree-9 silent results in all
  25 comparable types.

All with 0 mismatches.

## 3. Results

**Center arity, maximum by degree** (all moduli for `n <= 6`, all
types for `n = 7..9`):

| n | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|
| max center arity | 2 | 3 | 3 | 4 | 5 | 5 | 6 | 7 |
| credited cap `min((3n+8)/5,(2n+3)/3)` | 2 | 3 | 3 | 4 | 5 | 5 | 6 | 7 |

The cap is met at every `n <= 9`. Type counts by arity:

- `n=7`: 5 types at 4, 22 at 5;
- `n=8`: 4 at 4, 32 at 5, 9 at 6;
- `n=9`: 19 at 5, 41 at 6, 1 at 7.

pr-34's centers have types `{1,1,2,4,4}` (code 6342, `(8,12)`) and
`{1,1,4,4,4}` (code 28086, `(9,14)`).

**Explicit `(7,9)` center** (pr-34 `Place` format, checked against the
`Good` semantics):
`degree 9, code 774, cols #[46,58,78,92,129,254,258],
proj #[63,41,37,34,42,39,44,47,41], delta 64`.
`774 = x (x+1)^2 (x^3+x+1)(x^3+x^2+1)`.

**Silent nonics:** 11 types at 4, 45 at 5 and 5 at 6. The arity-6
types are `1^3 3 3`, `1^3 1^3 3`, `1 2 3 3`, `1 1^3 2 3` and `1 1^2 3 3`
(e.g. code 1016, words 88,104,127,129,176,184).

**Optimization.** The resources are irreducibles per degree, (2, 1, 2,
3, 6, 9, 18, 30, 56) for degrees 1-9. Choose one center type of degree
`<= 9` and any silent types of degree `<= 9`. Every irreducible may be
used once, and infinity only by the center. The exact solver enumerates
the at most two silent places that contain a rational factor, then
runs a group knapsack over prime powers for the rest. That is exact,
because rational-free composites never beat their split through
degree 9. The minimum width is **`2k - 12` for all `30 <= k <= 64`**.
The `(7,9)` center does not help: it uses both cubics, the only
`(2,3)` places, and loses more than it gains. For example, at `k = 32`
it reaches 53.

## 4. Frontier for degrees 10-14

| center degree n | 10 | 11 | 12 | 13 | 14 |
|---|---|---|---|---|---|
| center types | 95 | 128 | 193 | 257 | 374 |
| credited cap | 7 | 8 | 8 | 9 | 10 |
| types not excluded by the cap | 28 | 89 | 51 | 167 | 340 |
| required arity among those | 7 (all) | 8 (85), 7 (4) | 8 (all) | 9 (160), 8 (7) | 10 (253), 9 (87) |

A width-51 packing inside pr-34's framework therefore needs one of
three things:

- an extremal center of degree 10-14 (in all but 4+7+87 of the types
  above, at arity equal to the credited cap);
- a silent place of degree `>= 10`;
- leaving the single-center framework.

Arity-7 threshold searches at `n = 10` did not finish; degree 10 stays open.

## 5. Reproduction

- `center3.c` (Appendix) is an exact threshold search. It takes
  `n TH sil g...` and prints a witness or proves that no arity-`TH`
  set exists, using the rank prune of Section 1. The exact arity is
  the largest `TH` with a witness.
- The type representatives use the lexicographically first irreducibles
  of each degree.
- The independent checks share no code with `center3.c`:
  - an unpruned clique search (`center.c`) for all 124 center moduli of
    degree `<= 6`, extended to all degree-7 moduli as a cross-check;
  - pr-52's `amax.c` silent catalog;
  - a Python re-verification of all 194 witnesses via the original
    span criterion;
  - a Python construction of the explicit `proj`/`delta` rows for code
    774, checked entry by entry against pr-34's `Good` definition.
- The optimization script and its output are in the PR description.

## 6. Limits

- This is an exhaustive computation plus short algebra (the type lemma).
  It is not a Lean proof.
- Its scope is pr-34's single-center linked-CRT framework, with silent
  places of degree `<= 9` and centers of degree `<= 9`.
- It does not prove `not PolyRMFE 32 51` or construct width 51.
- Degree 10-14 centers and degree `>= 10` silent places are only
  measured by Section 4, not searched.

## Appendix: `center3.c`

```c
// center3 n TH sil(0=center,1=silent) g... | all   (model: Section 1)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef unsigned int u32;
static int n,DIM,TH,SIL,NV; static u32 g; static u32 *prod;
static u32 mulmod(u32 a,u32 b){u32 r=0;for(int i=0;i<16;i++) if(b>>i&1) r^=a<<i;
  for(int i=31;i>=n;i--) if(r>>i&1) r^=g<<(i-n); return r;}
static inline int ins(u32 *B,u32 v){for(int i=DIM-1;i>=0;i--) if(v>>i&1){ if(!B[i]){B[i]=v;return 1;} v^=B[i];} return 0;}
#define P(x,y) prod[(size_t)(x)*NV+(y)]
static int S[64],found,bestS[64]; static long nodes; static u32 Wb[64][33]; static int Wr[64];
static int check(int a,u32 *W,int r,int c,u32 *Wout,int *rout){
  u32 B[33]; memcpy(B,W,sizeof(u32)*33); int rr=r;
  for(int s=0;s<a;s++){ rr+=ins(B,P(S[s],c)); if(rr>DIM-TH) return 0;}
  u32 C[33]; memcpy(C,B,sizeof C);
  for(int s=0;s<a;s++) if(!ins(C,P(S[s],S[s]))) return 0;
  if(!ins(C,P(c,c))) return 0;
  if(Wout){memcpy(Wout,B,sizeof(u32)*33);*rout=rr;}
  return 1;}
static void dfs(int a,int *cand,int nc){
  if(found) return;
  if(a>=TH){found=1;memcpy(bestS,S,sizeof(int)*a);return;}
  if(a+nc<TH) return;
  int *nx=malloc(sizeof(int)*(nc+1));
  for(int i=0;i<nc && !found;i++){ if(a+(nc-i)<TH) break;
    int c=cand[i]; check(a,Wb[a],Wr[a],c,Wb[a+1],&Wr[a+1]); S[a]=c; int m=0;
    for(int k=i+1;k<nc;k++) if(check(a+1,Wb[a+1],Wr[a+1],cand[k],NULL,NULL)) nx[m++]=cand[k];
    nodes++; dfs(a+1,nx,m);}
  free(nx);}
static void run(u32 gg){ g=gg;
  for(int x=0;x<NV;x++)for(int y=0;y<NV;y++) P(x,y)=mulmod(x,y)|(SIL?0:((u32)((x>>(n-1))&(y>>(n-1))&1)<<n));
  int *cand=malloc(sizeof(int)*NV),nc=0; memset(Wb[0],0,sizeof Wb[0]);Wr[0]=0;
  for(int v=1;v<NV;v++) if(check(0,Wb[0],0,v,NULL,NULL)) cand[nc++]=v;
  found=0;nodes=0; dfs(0,cand,nc);
  printf("%d %u %d %d",n,g,TH,found); if(found) for(int i=0;i<TH;i++) printf(" %d",bestS[i]);
  printf(" nodes=%ld\n",nodes); fflush(stdout); free(cand);}
int main(int argc,char**argv){ n=atoi(argv[1]);TH=atoi(argv[2]);SIL=atoi(argv[3]);
  DIM=SIL?n:n+1; NV=SIL?1<<(n-1):1<<n; prod=malloc(sizeof(u32)*(size_t)NV*NV);
  if(!strcmp(argv[4],"all")) for(u32 low=0;low<(1u<<n);low++) run((1u<<n)|low);
  else for(int i=4;i<argc;i++) run(atoi(argv[i]));}
```
