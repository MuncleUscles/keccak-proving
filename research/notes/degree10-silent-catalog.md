# No silent (7,10) place: the degree-10 silent catalog for pr-34's linked CRT

## Summary

The center catalog (pr-58) closed centers and silent places through
modulus degree 9 for pr-34's linked-CRT framework, proved minimum
width exactly `2k - 12` for `30 <= k <= 64` in that enlarged
framework, and measured the remaining frontier: a width-51 packing
needs an extremal center of degree 10-14, a silent place of degree
`>= 10`, or leaving the single-center framework. It stated that
arity-7 threshold searches at `n = 10` did not finish.

This note finishes the degree-10 silent row. By pr-58's type lemma,
the arity of a silent place depends only on the factorization type
of its modulus, the multiset of `(deg q, e)` over `g = prod q^e`.
There are 95 types of degree 10. Exact threshold search over
pr-52's decoder criterion, on one representative modulus per type,
proves:

1. **No silent `(7, 10)` place exists.** All 95 types have
   `a_max <= 6` (1,810,581,370 search nodes at target arity 7).
   A silent `(7,10)` place would be a `PolyRMFE 7 9` meeting both
   credited caps with equality (`5*7 = 3*9 + 8`, pr-49;
   `3*7 = 2*9 + 3`, pr-37) — the silent analogue of pr-58's
   extremal `(7,9)` center. It does not exist: at degree 10 the
   silent cap is not met, although the center cap was met at every
   degree `<= 9`.
2. **Exact degree-10 silent catalog.** 38 of the 95 types attain arity 6 and 57 have `a_max <= 5`. All but four arity-6 types contain a rational factor; the exceptions are `(5,5)`, `(3,3,4)`, `(2^2,3,3)` and `(2,3,5)`. the full type list is in Section 2. All 38 witnesses were re-verified against the span criterion.
3. **No width improvement.** Adding every silent place of degree `<= 10` to pr-58's framework (any center of degree `<= 9`) leaves the minimum width exactly `2k - 12` for every `30 <= k <= 64`, by an exact resource-constrained knapsack that is optimistic where it matters (Section 2): degree-10 types without a 6-witness are credited arity 5, and irreducible resources of degree `>= 7` are unlimited. Even then no packing beats `2k - 12`.

Scope: pr-34's single-center framework, silent `delta = 0` places.
This does not prove `not PolyRMFE 32 51`, construct width 51, or
search centers of degree `>= 10` or silent places of degree
`>= 11`.

## 1. Model

As in pr-52 and pr-58: a silent place has monic modulus `g` of
degree `n`, encoder columns `w_1..w_a` of degree `<= n-2`, and
decoder rows separating the diagonal products. The decoder
criterion: the diagonals `w_j^2 mod g` are linearly independent
modulo `W = span{ w_s w_t mod g : s < t }`. In particular
`rank W <= n - a`, which is the search prune: at target arity 7
and `n = 10`, every subset's cross products must span at most 3
dimensions. Subsets of valid sets are valid, so excluding a 7-set
excludes every larger arity. A silent `(a, n)` place is a
`PolyRMFE a (n-1)` (pr-52 transfer lemma), so pr-49 and pr-37 cap
`a <= 7` at `n = 10`.

By pr-58's type lemma only the factorization type matters, so one
representative per type suffices. Representatives use the
lexicographically first irreducibles of each degree, as in pr-58.
The 95 types are the multisets of prime-power blocks `(d, e)` with
`sum d*e = 10` and at most as many blocks of degree `d` as there
are irreducibles of degree `d` (2, 1, 2, 3, 6, 9, 18, 30, 56, 99
for `d = 1..10`).

## 2. Result

Target arity 7: `none` for all 95 types. Target arity 6: witnesses for exactly these 38 types (representative code, factorization type by irreducible degrees with exponents):

| code | type |
|---|---|
| 1074 | 1, 1^2, 3, 4 |
| 1148 | 1^2, 1^3, 2, 3 |
| 1150 | 1, 4, 5 |
| 1184 | 1^5, 5 |
| 1198 | 1, 1^6, 3 |
| 1208 | 1^3, 2^2, 3 |
| 1224 | 1^3, 1^5, 2 |
| 1258 | 1, 1^4, 5 |
| 1290 | 1, 1^3, 3 x2 |
| 1308 | 1^2, 3, 5 |
| 1358 | 1, 1^3, 2, 4 |
| 1384 | 1^3, 3, 4 |
| 1430 | 1, 1^2, 2^2, 3 |
| 1434 | 1 x2, 4 x2 |
| 1453 | 5 x2 |
| 1474 | 1, 2^2, 5 |
| 1496 | 1^3, 1^4, 3 |
| 1524 | 1^2, 2, 3 x2 |
| 1548 | 1^2 x2, 3 x2 |
| 1560 | 1^3 x2, 2^2 |
| 1568 | 1^5, 2, 3 |
| 1582 | 1, 1^2, 2, 5 |
| 1602 | 1, 1^4, 2, 3 |
| 1632 | 1^5 x2 |
| 1651 | 2^2, 3 x2 |
| 1670 | 1, 2, 3, 4 |
| 1738 | 1, 1^5, 4 |
| 1749 | 2, 3, 5 |
| 1800 | 1^3 x2, 4 |
| 1806 | 1 x2, 2, 3 x2 |
| 1844 | 1^2, 1^5, 3 |
| 1868 | 1^2, 1^3, 5 |
| 1890 | 1 x2, 2^2, 4 |
| 1905 | 3 x2, 4 |
| 1938 | 1 x2, 3, 5 |
| 1950 | 1, 1^5, 2^2 |
| 2008 | 1^3, 2, 5 |
| 2032 | 1^4, 3 x2 |

The other 57 types have `a_max <= 5`. For the knapsack, silent `a_max` by type for degrees 2-9 was recomputed with the same program (distributions: degree 6: 14 types at 3, 6 at 4; degree 7: 5 at 3, 22 at 4; degree 8: 25 at 4, 20 at 5; degree 9: 11 at 4, 45 at 5, 5 at 6 — matching pr-58 where they overlap), center arity via pr-58's lemma `center_arity(g) = silent_arity(type(g) + {(1,1)})`, resources = irreducibles of degrees 1-6 capped at (2, 1, 2, 3, 6, 9), degree `>= 7` resources unlimited, degree-10 non-witness types credited arity 5. The exact DP optimum is `2k - 12` for all `30 <= k <= 64` (52 at `k = 32`, 116 at `k = 64`). Since the DP only overestimates what real packings can do, no real packing in this enlarged framework beats `2k - 12`, and pr-34's packing attains it.

## 3. Reproduction

- `thresh.c` (Appendix) is the exact threshold search:
  `./thresh 10 7 reps10` prints `none` for all 95 representative
  codes listed in the Appendix; `./thresh 10 6 reps10` prints the
  arity-6 witnesses.
- Validation: the same program at `n = 9`, target 6, over the 61
  degree-9 type representatives finds exactly 5 witnesses,
  matching pr-58's silent-nonic census (11 types at 4, 45 at 5,
  5 at 6), including code 1016 with words `88 104 127 129 176 184`.
- Witnesses were re-verified in Python against the original span
  criterion (each diagonal outside the span of the other pair
  products), and the type census (61 types at degree 9, 95 at
  degree 10) matches pr-58's counts.

## 4. Limits

- Exhaustive computation plus pr-58's type lemma; not a Lean proof.
- Silent places of degree `>= 11` and centers of degree `>= 10`
  remain open. At `n = 11` pr-49 and pr-37 already cap silent
  arity at 7; the next degree where a silent place could meet
  both caps is `n = 12`, arity 8 (`PolyRMFE 8 11`:
  `5*8 = 40 <= 3*11 + 8`, `3*8 = 24 <= 2*11 + 3`).
- It does not address the AND-gate, sponge or GKR goals.

## Appendix: `thresh.c`

```c
// Exact threshold search for silent places (decoder criterion, rank prune).
// Usage: thresh N TH listfile   (listfile: one modulus code per line)
// Criterion: words w_j deg<=N-2; valid iff diagonals w_j^2 mod g are linearly
// independent modulo W=span{w_s w_t mod g : s<t}. Hence rank(W)<=N-TH.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef unsigned int u32;
static int n,TH,NV; static u32 g; static unsigned short *prod;
static u32 mulmod(u32 a,u32 b){u32 r=0;for(int i=0;i<16;i++) if(b>>i&1) r^=a<<i;
  for(int i=31;i>=n;i--) if(r>>i&1) r^=g<<(i-n); return r;}
static inline int ins(u32 *B,u32 v){for(int i=n-1;i>=0;i--) if(v>>i&1){ if(!B[i]){B[i]=v;return 1;} v^=B[i];} return 0;}
static int S[16]; static long nodes;
// state: basis of W for S[0..a), rank r. Test candidate c; fill child if ok.
static int test(int a,const u32 *W,int r,int c,u32 *Wout,int *rout){
  u32 B[16]; memcpy(B,W,sizeof B); int rr=r;
  for(int s=0;s<a;s++){ rr+=ins(B,prod[S[s]*NV+c]); if(rr>n-TH) return 0; }
  u32 C[16]; memcpy(C,B,sizeof C);
  for(int s=0;s<a;s++) if(!ins(C,prod[S[s]*NV+S[s]])) return 0;
  if(!ins(C,prod[c*NV+c])) return 0;
  if(Wout){ memcpy(Wout,B,sizeof B); *rout=rr; }
  return 1;
}
static int dfs(int a,u32 *W,int r,int *cand,int nc){
  if(a==TH) return 1;
  if(a+nc<TH) return 0;
  int nx[1024];
  for(int i=0;i<nc;i++){
    if(a+(nc-i)<TH) break;
    int c=cand[i]; nodes++;
    u32 W2[16]; int r2;
    if(!test(a,W,r,c,W2,&r2)) continue;
    S[a]=c;
    if(a+1==TH) return 1;
    int m=0;
    for(int k=i+1;k<nc;k++) if(test(a+1,W2,r2,cand[k],NULL,NULL)) nx[m++]=cand[k];
    if(dfs(a+1,W2,r2,nx,m)) return 1;
  }
  return 0;
}
int main(int argc,char**argv){
  n=atoi(argv[1]); TH=atoi(argv[2]);
  NV=1<<(n-1); prod=malloc(sizeof(unsigned short)*(size_t)NV*NV);
  FILE *lf=fopen(argv[3],"r"); u32 gval;
  while(fscanf(lf,"%u",&gval)==1){ g=gval;
    for(int x=0;x<NV;x++)for(int y=0;y<NV;y++) prod[x*NV+y]=mulmod(x,y);
    int cand[1024],nc=0; u32 W[16]={0};
    for(int v=1;v<NV;v++) if(test(0,W,0,v,NULL,NULL)) cand[nc++]=v;
    nodes=0;
    int found=dfs(0,W,0,cand,nc);
    printf("%d %u target%d %s nodes%ld",n,g,TH,found?"FOUND":"none",nodes);
    if(found) for(int i=0;i<TH;i++) printf(" %d",S[i]);
    printf("\n"); fflush(stdout);
  }
  return 0;}
```

## Appendix: representative codes

`1033 1041 1453 1269 1183 1437 1905 1911 1549 1407 1281 1651 1857 1819 1057 1749 1024 1792 1408 1216 1344 1184 1568 1632 1072 1104 2032 1712 1936 1360 1904 1048 1384 1208 2008 2040 1224 1496 1800 1560 1132 1044 1772 1308 1092 1468 1828 1900 1524 1028 1708 1844 1164 1300 1868 1148 1340 1348 1548 1820 1652 1030 1150 1486 1466 1270 1994 1474 1810 1670 1542 1530 1198 1738 1950 1258 1602 1954 2022 1290 1170 1358 1310 1074 1430 1582 1626 1566 1434 1938 1638 1890 1206 1242 1806`
