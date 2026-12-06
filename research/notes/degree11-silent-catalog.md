# Silent (7,11) places exist: the exact degree-11 silent catalog for pr-34's linked CRT

## Summary

pr-58 closed centers and silent places through degree 9 for pr-34's
linked-CRT framework, proved minimum width exactly `2k - 12` for
`30 <= k <= 64`, and measured the frontier: width 51 needs an
extremal center of degree 10-14, a silent place of degree `>= 10`,
or leaving the single-center framework. pr-65 closed degree-10
silent places (no `(7,10)` place) and left silent places of degree
`>= 11` unsearched. This note finishes the degree-11 silent row.
By pr-58's type lemma, silent arity depends only on the
factorization type of the modulus, the multiset of `(deg q, e)` over
`g = prod q^e`. There are 128 types of degree 11. Exact threshold
search over pr-52's decoder criterion, on one representative per
type, proves:

1. **Silent `(7,11)` places exist.** 19 of the 128 types attain
   arity 7 (1,343,172,330 nodes at target 7). A silent `(7,11)`
   place is a `PolyRMFE 7 10` (pr-52 transfer lemma) meeting both
   credited caps (`5*7 = 35 <= 3*10 + 8 = 38`, pr-49;
   `3*7 = 21 <= 2*10 + 3 = 23`, pr-37) — the silent analogue of
   pr-58's extremal `(7,9)` center, one degree higher. All 19
   witnesses were re-verified against the span criterion. Only one
   arity-7 type is rational-free: `(3, 3, 5)` at code 3683, coprime
   to both pr-34 centers; the other 18 all contain `x` or `x + 1`.
2. **Exact degree-11 silent catalog.** 19 types attain arity 7, 86
   attain arity 6, 21 attain arity 5, one attains arity 4
   (`x^11`, code 2048, words `2 4 16 32`), and one attains arity 0
   (the irreducible degree-11 modulus, code 2053, which admits no
   nonzero word sharing a factor with it). Full type list in
   Section 2.
3. **No width improvement.** Adding every silent place of degree
   `<= 11` to pr-58's framework (any center of degree `<= 9`)
   leaves minimum width exactly `2k - 12` for every
   `30 <= k <= 64`, by an exact resource-constrained knapsack
   (Section 2) over the exact catalog. In particular there is no
   width-51 packing at `k = 32`: the `(7,11)` places do not combine
   with any center to beat 52, even when every then-undecided type
   is credited arity 6 optimistically (that run also leaves
   `k = 32` at 52 and `k = 33` at 54).

Scope: pr-34's single-center framework, silent `delta = 0` places.
It does not prove `not PolyRMFE 32 51`, construct width 51, or
search centers of degree `>= 10` or silent places of degree `>= 12`.

## 1. Model

As in pr-52 and pr-58: a silent place has monic modulus `g` of
degree `n`, encoder columns `w_1..w_a` of degree `<= n-2`, and
decoder rows separating the diagonal products. The decoder
criterion: the diagonals `w_j^2 mod g` are linearly independent
modulo `W = span{ w_s w_t mod g : s < t }`. Hence `rank W <= n - a`,
the search prune: at target arity 7 and `n = 11`, every subset's
cross products must span at most 4 dimensions. Subsets of valid
sets are valid, so excluding a 7-set excludes every larger arity.
A silent `(a, n)` place is a `PolyRMFE a (n-1)` (pr-52 transfer
lemma), so pr-49 and pr-37 cap `a <= 7` at `n = 11`.

The search adds pr-68's annihilator filter: every word `c` of an
arity-`a` place has `dim ker(M_c) >= 2a - 1 - n`, i.e.
`deg(gcd(c, g)) >= 2*TH - n` at target arity `TH`. At `TH = 7`
this keeps only words sharing a factor of degree `>= 3` with `g`;
at `TH = 6` only words sharing a factor of degree `>= 1`. The
filter is exact: it never removes a word of a valid set. It makes
the degree-11 search feasible: the irreducible type `11^1` has no
candidate word at all (every word of degree `<= 9` is coprime to
it), and the `x^11` type admits only words divisible by `x`.

By pr-58's type lemma only the factorization type matters, so one
representative per type suffices. Representatives use the
lexicographically first irreducibles of each degree, as in pr-58
and pr-68 (verified: the 128 representatives match pr-68's
`reps.py` output exactly). The 128 types are the multisets of
blocks `(d, e)` with `sum d*e = 11` and at most as many blocks of
degree `d` as there are irreducibles of degree `d`
(2, 1, 2, 3, 6, 9, 18, 30, 56, 99, 186 for `d = 1..11`).

## 2. Result

Target arity 7: exactly these 19 types (`code:type`, type as
irreducible degrees with exponents):

2230:1,1^2,3,5; 2296:1^3,1^3,2,3; 2322:1,1^2,2,3,3; 2580:1^2,1^3,3,3; 2616:1^3,3,5; 2674:1,1^3,2,5
2758:1,1^5,2,3; 2954:1,1,2,3,4; 3048:1^3,2,3,3; 3158:1,1^3,3,4; 3302:1,2^2,3,3; 3498:1,2,3,5
3683:3,3,5; 3688:1^3,1^5,3; 3736:1^3,1^3,5; 3770:1,1^3,2^2,3; 3810:1,3,3,4; 3870:1,1^4,3,3
4064:1^5,3,3

Target arity 6: exactly these 86 types:

2056:1^3,1^8; 2088:1^3,4^2; 2090:1,1^4,3^2; 2114:1,2,4,4; 2142:1,1,2^3,3; 2144:1^5,6
2148:1^2,1^2,3,4; 2184:1^3,2^4; 2208:1^5,3^2; 2210:1,1^6,2^2; 2249:2^2,3,4; 2264:1^3,8
2278:1,1^4,6; 2300:1^2,4,5; 2328:1^3,1^4,4; 2340:1^2,1^3,2^3; 2351:5,6; 2358:1,1,2,7; 2366:1,3^2,4
2368:1^6,5; 2396:1^2,1^6,3; 2416:1^4,2^2,3; 2448:1^4,1^5,2; 2470:1,1^2,2^2,4; 2516:1^2,1^4,5
2538:1,4,6; 2540:1^2,3,3^2; 2545:3^2,5; 2562:1,2^2,3^2; 2594:1,1^2,4^2; 2600:1^3,1^4,2^2
2716:1^2,1^3,2,4; 2720:1^5,1^6; 2730:1,1^2,2^4; 2768:1^4,3,4; 2798:1,1^2,8; 2814:1,2^2,6
2816:1^8,3; 2855:3,4^2; 2860:1^2,1^2,2^2,3; 2874:1,3,7; 2906:1,5,5; 2910:1,1^6,4; 2932:1^2,3,6
2936:1^3,2^2,4; 2948:1^2,2^2,5; 2992:1^4,1^4,3; 3003:2^4,3; 3061:3,8; 3091:2,3,6; 3098:1,2^3,4
3136:1^6,2,3; 3164:1^2,1^2,2,5; 3202:1,1,4,5; 3204:1^2,1^4,2,3; 3239:2^3,5; 3340:1^2,2,3,4
3354:1,1,3,3^2; 3390:1,1^5,5; 3416:1^3,1^6,2; 3424:1^5,2^3; 3438:1,1^2,2,3^2; 3476:1^2,1^5,4
3510:1,1^4,2^3; 3544:1^3,4,4; 3546:1,1^2,2,6; 3570:1,1^7,3; 3598:1,1^8,2; 3638:1,2,4^2
3654:1,1,2^2,5; 3656:1^3,2,6; 3714:1,2,8; 3758:1,1^2,4,4; 3773:2,4,5; 3790:1,1,3,6; 3800:1^3,2,3^2
3861:3,4,4; 3872:1^5,2,4; 3874:1,1^3,7; 3900:1^2,1^5,2^2; 3908:1^2,1^3,6; 3937:2,3,3^2
3988:1^2,2^3,3; 4016:1^4,2,5; 4044:1^2,1^3,3^2; 4050:1,1^4,2,4

The other 23 types have `a_max <= 5`: 21 attain arity 5:

2060:1^2,9; 2066:1,10; 2082:1,5^2; 2096:1^4,7; 2432:1^7,4; 2485:4,7; 2570:1,1^10; 2620:1^2,1^2,7
2688:1^7,2^2; 2751:2^2,7; 2972:1^2,3^3; 3060:1^2,1^7,2; 3082:1,1,9; 3084:1^2,1^9; 3253:2,3^3
3584:1^9,2; 3593:2,9; 3620:1^2,2,7; 3666:1,1,3^3; 3822:1,2^5; 4080:1^4,1^7

and two do not reach 5: code 2048 (`x^11`, type `1^11`) attains
arity 4 (words `2 4 16 32`; target-5 search exhaustive, 69,210,376
nodes), and code 2053 (irreducible, type `11^1`) attains arity 0
(no nonzero word of degree `<= 9` shares a factor with it).

For the knapsack, silent `a_max` by type for degrees 2-10 is
pr-52/pr-58/pr-65's catalog, center arity via pr-58's lemma,
resources = irreducibles of degrees 1-11 capped at (2, 1, 2, 3,
6, 9, 18, 30, 56, 99, 186), and degree-11 arities are the exact
values above (no optimistic crediting in the final run). The exact
DP optimum is `2k - 12` for all `30 <= k <= 64` (52 at `k = 32`,
116 at `k = 64`). No composite silent type beats the sum of its
prime-power splits. Since the DP is exact over the catalog, no real
packing in this enlarged framework beats `2k - 12`, and pr-34's
packing attains it.

Why the `(7,11)` places do not help: 18 of the 19 share a rational
factor with both pr-34 centers (which both contain `x(x+1)`), so
they cannot be combined with either center. The one rational-free
`(7,11)` place, code 3683 of type `(3, 3, 5)`, is coprime to both
centers, but its rate `7/11` does not improve the optimum: the DP
shows every packing using it still needs width at least `2k - 12`.

## 3. Reproduction

- `thresh2.c` (Appendix) is the exact threshold search:
  `./thresh2 11 7 reps11` prints the 19 arity-7 witnesses;
  `./thresh2 11 6 reps11` prints the 86 arity-6 witnesses;
  `./thresh2 11 5 reps11` prints the 21 arity-5 witnesses and
  `none` for codes 2048 and 2053. Total nodes: 1,343,172,330 at
  target 7, 7,327,473,330 at target 6, 70,322,599 at target 5.
- Validation: the same program at `n = 9`, target 6, over the 61
  degree-9 type representatives finds exactly 5 witnesses,
  matching pr-58's silent-nonic census (11 types at 4, 45 at 5,
  5 at 6), including code 1016 with words `88 104 127 129 176 184`.
- Witnesses were re-verified in Python against the original span
  criterion (each diagonal outside the span of the other pair
  products), and the type census (61 types at degree 9, 95 at
  degree 10, 128 at degree 11) matches pr-58/pr-65's counts and
  pr-68's `reps.py`.

## 4. Limits

- Exhaustive computation plus pr-58's type lemma; not a Lean proof.
- Silent places of degree `>= 12` and centers of degree `>= 10`
  remain open. At `n = 12` pr-49 and pr-37 already cap silent
  arity at 8; the next degree where a silent place could meet
  both caps is `n = 12`, arity 8 (`PolyRMFE 8 11`:
  `5*8 = 40 <= 3*11 + 8`, `3*8 = 24 <= 2*11 + 3`).
- It does not address the AND-gate, sponge or GKR goals.

## Appendix: `thresh2.c`

Threshold search: words `w_j` of degree `<= N-2`; valid iff the
diagonals `w_j^2 mod g` are linearly independent modulo
`W = span{w_s w_t mod g : s<t}`, so `rank(W) <= N-TH`. Filter:
only words with `deg(gcd(c,g)) >= 2*TH-N` are candidates (pr-68
annihilator lemma). Usage: `thresh2 N TH listfile`.

```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef unsigned int u32;
static int n,TH,NV; static u32 g; static unsigned short *prod;
static u32 mulmod(u32 a,u32 b){u32 r=0;for(int i=0;i<16;i++) if(b>>i&1) r^=a<<i;
 for(int i=31;i>=n;i--) if(r>>i&1) r^=g<<(i-n); return r;}
static inline int ins(u32 *B,u32 v){for(int i=n-1;i>=0;i--) if(v>>i&1){ if(!B[i]){B[i]=v;return 1;} v^=B[i];} return 0;}
static int poly_deg2(u32 a){int d=-1;while(a){d++;a>>=1;}return d;}
static u32 poly_mod2(u32 a,u32 b){int db=poly_deg2(b);while(a&&poly_deg2(a)>=db) a^=b<<(poly_deg2(a)-db);return a;}
static int gcd_deg(u32 a,u32 b){while(b){u32 t=poly_mod2(a,b);a=b;b=t;}return poly_deg2(a);}
static int S[16]; static long nodes;
static int test(int a,const u32 *W,int r,int c,u32 *Wout,int *rout){
 u32 B[16]; memcpy(B,W,sizeof B); int rr=r;
 for(int s=0;s<a;s++){ rr+=ins(B,prod[S[s]*NV+c]); if(rr>n-TH) return 0; }
 u32 C[16]; memcpy(C,B,sizeof C);
 for(int s=0;s<a;s++) if(!ins(C,prod[S[s]*NV+S[s]])) return 0;
 if(!ins(C,prod[c*NV+c])) return 0;
 if(Wout){ memcpy(Wout,B,sizeof B); *rout=rr; }
 return 1;}
static int dfs(int a,u32 *W,int r,int *cand,int nc){
 if(a==TH) return 1; if(a+nc<TH) return 0; int nx[1024];
 for(int i=0;i<nc;i++){ if(a+(nc-i)<TH) break; int c=cand[i]; nodes++;
  u32 W2[16]; int r2; if(!test(a,W,r,c,W2,&r2)) continue; S[a]=c;
  if(a+1==TH) return 1; int m=0;
  for(int k=i+1;k<nc;k++) if(test(a+1,W2,r2,cand[k],NULL,NULL)) nx[m++]=cand[k];
  if(dfs(a+1,W2,r2,nx,m)) return 1; }
 return 0;}
int main(int argc,char**argv){ n=atoi(argv[1]); TH=atoi(argv[2]);
 NV=1<<(n-1); prod=malloc(sizeof(unsigned short)*(size_t)NV*NV);
 FILE *lf=fopen(argv[3],"r"); u32 gval;
 while(fscanf(lf,"%u",&gval)==1){ g=gval;
  for(int x=0;x<NV;x++)for(int y=0;y<NV;y++) prod[x*NV+y]=mulmod(x,y);
  int cand[1024],nc=0; u32 W[16]={0};
  int need = 2*TH-n; if(need<1) need=1;
  for(int v=1;v<NV;v++) if(gcd_deg(v,g)>=need && test(0,W,0,v,NULL,NULL)) cand[nc++]=v;
  nodes=0; int found=dfs(0,W,0,cand,nc);
  printf("%d %u target%d %s nodes%ld",n,g,TH,found?"FOUND":"none",nodes);
  if(found) for(int i=0;i<TH;i++) printf(" %d",S[i]);
  printf("\n"); fflush(stdout); }
 return 0;}
```

## Appendix: representative codes

`2048 2053 2056 2060 2066 2082 2088 2090 2096 2114 2142 2144 2148 2184 2208 2210 2230 2249 2264 2278 2296 2300 2322 2328 2340 2351 2358 2366 2368 2396 2416 2432 2448 2470 2485 2516 2538 2540 2545 2562 2570 2580 2594 2600 2616 2620 2674 2688 2716 2720 2730 2751 2758 2768 2798 2814 2816 2855 2860 2874 2906 2910 2932 2936 2948 2954 2972 2992 3003 3048 3060 3061 3082 3084 3091 3098 3136 3158 3164 3202 3204 3239 3253 3302 3340 3354 3390 3416 3424 3438 3476 3498 3510 3544 3546 3570 3584 3593 3598 3620 3638 3654 3656 3666 3683 3688 3714 3736 3758 3770 3773 3790 3800 3810 3822 3861 3870 3872 3874 3900 3908 3937 3988 4016 4044 4050 4064 4080`
