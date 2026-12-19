# Randomized search finds no silent place of degree 10 or 12 breaking 2k-12: the single-place route fails one degree further

## Summary

pr-52 (credited) catalogued all silent places of modulus degree
`<= 8` and showed `2k - 12` stays optimal. pr-58 (credited Dec 5,
after this search began) closed the degree `<= 9` catalog exactly —
every center and every silent place — and proved `2k - 12` optimal
for any center of degree `<= 9`. The degree-9 half of this search is
therefore pr-58's result, not this note's: the `(5,9)` target is
excluded by pr-58's exact catalog, and this note does not repeat it.
What is new here is one degree further, with randomized evidence:

1. **Degree 10, full randomized sweep.** All 106 usable moduli
   (99 irreducible decics + 7 prime powers), 30 s each,
   6,904,830 attempts in total: **0 six-sets**. Best sizes are 5 on
   96 moduli and 4 on 10. The target from pr-52 §4 is 6.
2. **Degree 12, prime powers.** All 13 usable prime-power moduli,
   6,357–7,011 attempts each: **0 seven-sets**, all best 5. The
   target is 7. Only prime powers can beat the split logic (pr-52
   Result 2), so these 13 are the only degree-12 moduli that could
   help.
3. **The a_max lag.** Irreducible silent maxima are
   deg 2:1, 3:2, 4:2, 5:3, 6:3, 7:3, 8:4, 9:4 — growing about 1 per
   two degrees, while the pr-52 §4 targets need 6, 6, 7, 7, 8 at
   `n = 10..14`. The single-place route falls short by 1–2 at every
   degree, not just at 9.

This is **randomized negative evidence, not a proof of absence**:
only an exhaustive search proves absence, and exhaustive degree-10
search is measured infeasible on this hardware (first modulus
unfinished after 17 min CPU; full sweep ~12 h CPU). The remaining
route to `d*(64) <= 115` is a new **center block**, as pr-58's
frontier analysis also concludes.

## 1. Model

Same framework as pr-34/pr-52: `LinkedAssembly.works` with one
center and pairwise-coprime monic moduli `g_i` over GF(2). A
non-center place is `Silent` (encoder degree `<= n-2`) and
`delta = 0` (`p((e u * e v) % g) = u*v`). A silent place `(a, n)`
is a `PolyRMFE a (n-1)` (transfer lemma, pr-52 §1), so credited
pr-49 (`5k <= 3d+8`) and pr-37 (`3k <= 2d+3`) cap its arity.
pr-52 §4 gives the least arity a single extra coprime place needs
to reach width 115 at `k = 64` (and 51 at `k = 32`):

| n | 9 | 10 | 11 | 12 | 13 | 14 |
|---|---|---|---|---|---|---|
| needed, k=64 | 5 | 6 | 6 | 7 | 7 | 8 |
| needed, k=32 | 6 | 7 | 7 | 8 | 8 | 9 |
| credited cap | 6 | 7 | 7 | 8 | 8 | 9 |

A modulus is *usable* here if it is a prime power (irreducible or
`q^e`) coprime to at least one pr-34 center. Counts: `n = 9: 58`
(56 irreducible + 2 prime powers), `n = 10: 106` (99 + 7),
`n = 12: 348` (335 + 13 prime powers).

## 2. Result 1: degree 10, full randomized sweep

`rsearch.c` (Appendix) is a greedy randomized searcher over the
same decoder criterion as pr-52's `amax.c`: shuffle all candidate
words, take the first ones that keep the set valid, repeat until
the time budget expires. It shares the `valid()` core with `amax.c`
and was validated both ways:

- On `n = 8`, modulus 374 (known `a_max = 5`): FOUND a 5-set in
  443 attempts (a different witness than `amax`'s, same criterion).
- On `n = 9`, modulus 743 (known best 4): MISS, best 4, 63,152
  attempts in 20 s — consistent with the exhaustive result.

The sweep covered all 106 usable decics, 30 s each:

- **0 FOUND.** Best size 5 on 96 moduli, 4 on 10.
- 6,904,830 attempts in total (~65,000 per modulus).
- The 7 prime powers (`1041 = 37^2`, `1089 = 41^2`, `1109 = 47^2`,
  `1301 = 55^2`, `1349 = 59^2`, `1361 = 61^2`, `1911 = 7^5` with
  `7 = x^2+x+1`) were also started exhaustively with `pmax`
  (target 6). The first modulus was still unfinished after 17 min
  CPU, so the exhaustive check was abandoned: projected ~12 h CPU
  for the full sweep, ~2–4 h for the 7 prime powers alone. That is
  a measured bound, not a guess.

A MISS proves nothing; a FOUND would have been a construction. The
sweep is evidence that 6-sets are rare or absent at degree 10, not
a proof.

## 3. Result 2: degree-12 prime powers

A composite modulus of distinct irreducibles has `a_max` equal to
its best coprime split sum (pr-52 Result 2, degree `<= 8`; every
superadditive win is divisible by `x` or `x+1`, hence not linkable
to centers containing `x(x+1)`). A split-sum place equals the
separate places the selection problem already uses, so it cannot
improve `2k - 12`. Only **prime powers** `q^e` can beat the split
logic. Degree 12 has 13 usable prime powers; all were searched
randomized, target 7:

| code | best | attempts |
|---|---|---|
| 4101 | 5 | 6,620 |
| 4113 | 5 | 6,547 |
| 4161 | 5 | 6,813 |
| 4353 | 5 | 6,670 |
| 4373 | 5 | 7,011 |
| 4421 | 5 | 6,878 |
| 5121 | 5 | 6,680 |
| 5141 | 5 | 6,851 |
| 5189 | 5 | 6,951 |
| 5201 | 5 | 6,584 |
| 5381 | 5 | 6,580 |
| 5393 | 5 | 6,710 |
| 6483 | 5 | 6,357 |

**13 MISS, all best 5, 87,252 attempts in total.** Target 7, gap 2.
Degrees 11 and 13 have zero usable prime powers (all usable moduli
there are irreducible), so the same argument gives nothing further
to test at those degrees; degree 14 has 19 prime powers but was not
run (see §5).

## 4. Result 3: a_max lags the cap at every degree

Irreducible silent maxima (pr-52 §2 for degrees 2–8, reproduced
here byte-for-byte; degree 9 from pr-58's exact catalog, consistent
with this search's two exhaustive prime-power runs, both best 4):

| n | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|
| irreducible a_max | 1 | 2 | 2 | 3 | 3 | 3 | 4 | 4 |
| credited cap | 2 | 3 | 3 | 4 | 4 | 5 | 5 | 6 |
| needed, k=64 | — | — | — | — | — | — | — | 5 |

The maxima grow about 1 per two degrees and sit 1–2 below the cap
at every degree. Extrapolated, degrees 10–14 reach about 4–6,
against targets 6, 6, 7, 7, 8. The single-place route therefore
fails structurally, not by a narrow miss at one degree: the cap is
necessary, not sufficient. (A `(5,10)` place would not help anyway:
its ratio ties the marginal `(4,8)`/`(3,6)` places, and the exact
selection DP confirms pr-52 §4 targets are the minimum arities
giving a *strict* improvement.)

## 5. What remains, and limits

- **This note is randomized evidence, not a proof.** The degree-10
  and degree-12 claims are "not found in ~7M attempts", not
  "does not exist". Only the degree-9 target is settled exactly,
  by pr-58.
- **Exhaustive degree 10 is infeasible on this hardware.** First
  modulus unfinished after 17 min CPU; full sweep ~12 h CPU.
  Degree 14 was not run: the product table needs 256 MiB and only
  ~309 MiB was free, an OOM risk.
- **No center blocks were searched.** pr-58's §5 already measures
  that frontier: for center types of degree 10–14, most need arity
  equal to the cap. A new center block is a design problem, not a
  search problem, and is out of scope here.
- This does not prove `¬PolyRMFE 64 115` in general, construct a
  width-115 packing, or address the AND-gate, sponge or GKR goals.
- Scope is pr-34's linked-CRT framework with its two centers.

## 6. Reproduction

- `amax.c` is pr-52's appendix program verbatim. Run
  `./amax 2 8 > amax_2_8.txt` (~9 min on one core, 508 lines).
  sha256 `e6a8c0fbe8b2b11f997048fa7769e74ffb7f37f0f6907abd8633e5a962bc9da9`
  — reproduced here byte-for-byte, which validates the shared
  `valid()` core used by `pmax` and `rsearch`.
- `rsearch.c` (Appendix) compiles with `gcc -O2`. Usage:
  `./rsearch <n> <target> <seconds> <g1> [g2 ...]` with `g` as the
  integer code of the monic modulus. It prints `FOUND n g a ...`
  or `MISS n g best=<b> attempts=<k>` per modulus.
- The degree-10 modulus list is all 106 usable decics (99
  irreducible + 7 prime powers); the degree-12 list is the 13 prime
  powers in §3. The selection DP (`sel_dp.py`, 0/1 knapsack over
  pr-34's 22 places + linkage constraints) reproduces pr-34 exactly
  (52 at `k = 32`, 116 at `k = 64`) and confirms pr-52 §4: a
  `(5,9)` place gives 115 and a `(6,10)` place gives 114 at `k = 64`.
- All searches ran on one shared virtual core; per-modulus times
  are conservative.

## Appendix: `rsearch.c`

```c
// Randomized greedy search for a silent delta=0 place of arity >= target.
// Complements the exhaustive DFS: if a set of the target size exists with
// reasonable density, this finds it far faster than exhaustive proof of
// absence. If it finds nothing, that proves NOTHING (only the exhaustive
// search proves absence). Same decoder criterion as amax.c (pr-52).
// Usage: rsearch <n> <target> <seconds-per-modulus> <g1> [g2 ...]
// Prints "FOUND n g a w1..wa" on success, else "MISS n g best=<b> attempts=<k>".
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
typedef unsigned int u32;
static int n; static u32 g; static u32 *prod; static int NV;
static u32 mulmod(u32 a,u32 b){u32 r=0;for(int i=0;i<32;i++) if(b>>i&1) r^=a<<i;
  for(int i=31;i>=n;i--) if(r>>i&1) r^=g<<(i-n); return r;}
static int ins(u32 *B,u32 v){for(int i=n-1;i>=0;i--) if(v>>i&1){ if(!B[i]){B[i]=v;return 1;} v^=B[i];} return 0;}
static int valid(int *S,int a){
  for(int j=0;j<a;j++){u32 B[32];memset(B,0,sizeof B);
    for(int s=0;s<a;s++)for(int t=s;t<a;t++){ if(s==j&&t==j) continue; ins(B,prod[S[s]*NV+S[t]]);}
    if(!ins(B,prod[S[j]*NV+S[j]])) return 0;}
  return 1;}
int main(int argc,char**argv){
  n=atoi(argv[1]); int target=atoi(argv[2]); int secs=atoi(argv[3]);
  NV=1<<(n-1); prod=malloc(sizeof(u32)*NV*NV);
  int *pool=malloc(sizeof(int)*NV);
  for(int mi=4; mi<argc; mi++){
    g=(u32)strtoul(argv[mi],NULL,10);
    for(int x=0;x<NV;x++)for(int y=0;y<NV;y++) prod[x*NV+y]=mulmod(x,y);
    srand((unsigned)(time(NULL)^g^(mi*2654435761u)));
    int best=0; long attempts=0; int found=0;
    time_t t0=time(NULL);
    int S[64];
    while(time(NULL)-t0 < secs && !found){
      attempts++;
      int a=0;
      // greedy: shuffle all candidates, take first that keeps set valid
      for(int i=1;i<NV;i++) pool[i-1]=i;
      for(int i=NV-2;i>0;i--){int j=rand()%(i+1); int t=pool[i]; pool[i]=pool[j]; pool[j]=t;}
      for(int i=0;i<NV-1 && a<target;i++){
        S[a]=pool[i];
        if(valid(S,a+1)) a++;
      }
      if(a>best) best=a;
      if(a>=target){
        printf("FOUND %d %u %d",n,g,a);
        for(int i=0;i<a;i++) printf(" %d",S[i]);
        printf(" attempts=%ld\n",attempts); fflush(stdout);
        found=1;
      }
    }
    if(!found) printf("MISS %d %u best=%d attempts=%ld\n",n,g,best,attempts);
    fflush(stdout);
  }
  return 0;
}
```
