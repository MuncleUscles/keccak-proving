# Witnessing every Keccak round state does not save constraints: an exact 38,400 floor for rank-1 GF(2) systems

## Question and model

pr-10 builds full Keccak-f[1600] from 38,400 AND gates, and the track's lower bounds (pr-13, pr-19, pr-44, pr-69) are for *computing* circuits (Cost Model A). A proof system does not have to compute: it may treat chi's output bits as witnesses and only *check* them. Can such checking take fewer multiplications than computing, and so cut the cost of proving the same 24 rounds?

Model. A rank-1 constraint over GF(2) is `A(w)*B(w) = C(w)` with A, B, C affine in the bit vector `w` (an R1CS row). A system *cuts out* a relation when its common zero set is exactly that relation. In the **state-witness, transition-local** model the variables are the 25 states `s_0..s_24` of FIPS 202 (`s_r = Rnd(s_{r-1}, r-1)`, Rnd = iota.chi.pi.rho.theta, FIPS 202 sections 3.2.1-3.2.5 and 3.3; Keccak-f[1600] = Keccak-p[1600,24], section 3.4) and every constraint reads at most two consecutive states. Cost = number of constraints that are not the zero function. The round count and the permutation's input and output are unchanged; the relation cut out is exactly the 24-round graph, so any proof system that proves R1CS satisfiability over GF(2) keeps its soundness.

## Results

**Theorem 1 (one chi row, exhaustive).** Over the 10 bits `(x_0..x_4, y_0..y_4)` of one row (`y_i = x_i + (x_{i+1}+1) x_{i+2}`, FIPS 202 Algorithm 4), exactly 300 nonzero rank-1 functions vanish on the 32-point graph G; each is nonzero on 256 or 512 of the 1,024 points. No 1, 2, 3 or 4 of them cut out G; the standard five `(x_{i+1}+1) x_{i+2} = y_i + x_i` do. The minimum is 5.

**Lemma 2 (no cross-row constraint).** Let Γ be the graph of the full chi layer (320 rows, variables x, y in GF(2)^1600 each). Every rank-1 function vanishing on Γ is either the zero function or has A, B and C supported (up to constants) on the 10 variables of a single row.

Proof. (a) The 11 functions 1, x_0..x_4, y_0..y_4 are linearly independent on G (script: the 2,048 affine forms restrict to 2,048 distinct functions). Write Fun(G_ρ) = <1> ⊕ U_ρ ⊕ W_ρ with U_ρ spanned by the restricted coordinates. Γ is the product of the row graphs, so Fun(Γ) is the tensor product of the Fun(G_ρ), which splits into the corresponding direct sum of components. In a multilinear quadratic f, a cross monomial `z_i z_j` (i in row ρ, j in row σ ≠ ρ) lands in the component `U_ρ ⊗ U_σ ⊗ 1...`; every other monomial lands in a component with at most one non-constant factor. So `f|Γ = 0` forces every cross coefficient to vanish. (Two-row check in the script: quadratics vanishing on G×G have dimension 50 = 2·25.) (b) For `f = A·B + C` with linear parts a, b, the coefficient of `z_i z_j` is `a_i b_j + a_j b_i`. By (a) every 2×2 minor of the 2×N matrix [a; b] taken from two different rows is 0. Over GF(2) two nonzero columns are dependent only if equal, so if the nonzero columns touch two rows they are all equal, [a; b] has rank ≤ 1, and A·B is affine (`(u+α)(u+β) = (1+α+β)u + αβ` for a bit u). An affine function vanishing on Γ is zero by (a). Otherwise a and b live in one row ρ, and the `U_σ` components (σ ≠ ρ) of `f|Γ` come only from C, so C lives in row ρ too. ∎

**Theorem 3 (one round).** Any rank-1 system over (x, y) cutting out Γ has at least 1,600 nonzero constraints. Proof: by Lemma 2 each is local to one row. For a row ρ and any off-graph p in that row, the point that is p in row ρ and on the graph elsewhere satisfies every constraint of every other row, so the row-ρ constraints alone must cut out G; Theorem 1 gives 5 per row, 320·5 = 1,600. ∎

**Theorem 4 (24 rounds).** In the state-witness, transition-local model, cutting out the graph of Keccak-f[1600] takes **exactly 38,400** rank-1 constraints.

Proof. Upper bound: the five row constraints per row and round, i.e. pr-10's circuit read as R1CS. Lower bound: a constraint reading one state only must vanish on all of GF(2)^1600 (every state occurs on a trace), so it is zero. Give each other constraint to the transition it reads. Every round is a permutation (chi is bijective; L = pi.rho.theta has rank 1,600 by the script, as also used in pr-13; iota is a translation). For `v ≠ Rnd_r(u)`, put `s_{r-1} = u`, `s_r = v`, run earlier states backward and later states forward: only transition r is wrong, every other transition's constraints hold, so a transition-r constraint must fail at (u, v). Hence transition r's constraints cut out the round graph. The affine change `x = L(s_{r-1})`, `y = s_r + RC_r` keeps constraints rank-1 and maps that graph onto Γ, so Theorem 3 gives 1,600 per round and 24·1,600 = 38,400. ∎

**Counting bound and what it misses.** A consistent system of k quadratics in V bits has at least 2^(V-2k) solutions (its indicator is a nonzero polynomial of degree ≤ 2k, and RM(2k, V) has minimum distance 2^(V-2k); van Lint, Introduction to Coding Theory, section 4.5). Per row (V = 10, 32 solutions) this only gives k ≥ 3. The gap from 3 to 5 is closed above by exhaustion and structure, not by counting.

## Meaning for the track

For this natural proving layout, nondeterminism buys nothing: checking chi with its outputs as witnesses costs exactly as many multiplications as computing it (pr-13's 1,600 per round), and the full permutation is pinned at 38,400, while in Cost Model A the 24-round value is still only known to lie in [1,606, 38,400] (pr-44, pr-10). Any sub-38,400 proving cost must therefore use auxiliary witness bits beyond the round states, constraints spanning three or more states, or a non-rank-1 constraint form.

## Limits

Not covered: auxiliary witness variables (with t extra bits per row the counting bound is only (5+t)/2, so the per-row value with auxiliaries is open in [3, 5]); constraints reading non-consecutive states; general degree-2 or higher-degree constraints (Plonkish custom gates, AIR); arithmetization over larger fields, where booleanity costs extra constraints. Theorem 1 is a computer search, run in two modes of the script below: with a coverage bound (127,551 nodes for k = 4) and as a plain exact branch on the least-covered point (`plain`, 6,378,343 nodes); both find no 4-constraint system. The other steps are proofs given here. Nothing here is a Lean proof or a timing claim.

## Reproduction (Python 3 standard library, about 30 s)

Save the block below as `r1cs_chi.py` and run `python3 r1cs_chi.py` (and `python3 r1cs_chi.py plain`, about 10 s). Expected output: 300 constraints with sizes [256, 512]; k = 1..4 False and k = 5 True; ideal dimensions 25 and 50; SHA3-256 equal to hashlib on three messages; rank of L 1600; floor 38400.

```python
import hashlib,itertools as it,sys
PL='plain' in sys.argv                                    # plain: no coverage bound
P=lambda v:bin(v).count('1')&1
def chi5(a):return sum((a>>i&1^(a>>(i+1)%5&1^1)&a>>(i+2)%5&1)<<i for i in range(5))
G=[x|chi5(x)<<5 for x in range(32)];GM=sum(1<<p for p in G);ALL=(1<<1024)-1
F=[(l,c) for l in range(1024) for c in(0,1)]
TT={f:sum(1<<p for p in range(1024) if P(f[0]&p)^f[1]) for f in F}
TG={f:sum(1<<j for j,p in enumerate(G) if P(f[0]&p)^f[1]) for f in F}
inv={TG[f]:f for f in F};assert len(inv)==2048          # [L1] affine forms stay distinct on G
Z=set()                                                   # zero sets of rank-1 A*B+C vanishing on G
for i,A in enumerate(F):
  for B in F[i:]:
    C=inv.get(TG[A]&TG[B])
    if C:
      t=TT[A]&TT[B]^TT[C]
      if t:Z.add(ALL^t)
Z=sorted(Z);E=[ALL^z for z in Z];U=ALL^GM
print('valid nonzero rank-1 constraints:',len(Z),sorted({e.bit_count() for e in E}))
def cover(k):                                             # exact branch and bound
  cov={q:[i for i,e in enumerate(E) if e>>q&1] for q in range(1024) if U>>q&1}
  od=sorted(cov,key=lambda q:len(cov[q]));n=[0]
  def r(u,d):
    n[0]+=1
    if not u:return True
    if d==k or not PL and sum(sorted(((e&u).bit_count() for e in E),reverse=1)[:k-d])<u.bit_count():return False
    q=next(q for q in od if u>>q&1)
    return any(r(u&~E[i],d+1) for i in cov[q])
  return r(U,0),n[0]
for k in range(1,6):print('k =',k,'cuts out the graph:',*cover(k))
S=ALL                                                     # standard system (x1+1)x2 = y0+x0, cyclic
for i in range(5):S&=ALL^(TT[(1<<(i+1)%5,1)]&TT[(1<<(i+2)%5,0)]^TT[(1<<5+i|1<<i,0)])
assert S==GM
def kd(nv,pts):                                           # dim of quadratics vanishing on pts
  ms=[()]+[(i,)for i in range(nv)]+list(it.combinations(range(nv),2));pv={};r=0
  for m in ms:
    v=sum(1<<j for j,p in enumerate(pts) if all(p>>a&1 for a in m))
    while v:
      h=v.bit_length()-1
      if h in pv:v^=pv[h]
      else:pv[h]=v;r+=1;break
  return len(ms)-r
print('quadratic ideal dims, 1 row / 2 rows:',kd(10,G),kd(20,[a|b<<10 for a in G for b in G]))
# FIPS 202 Keccak-f[1600]: lanes A[x+5y]; checked against hashlib, then rank of L=pi.rho.theta
M=2**64-1;rot=lambda v,r:(v<<r|v>>64-r)&M if r%64 else v
O=[0]*25;x,y=1,0
for t in range(24):O[x+5*y]=(t+1)*(t+2)//2%64;x,y=y,(2*x+3*y)%5
def rc(r):                                                # FIPS 202 Algorithm 5/6
  v=0
  for j in range(7):
    t=7*r+j;R=1
    for _ in range(t%255):
      R<<=1
      if R&256:R^=0x171
    v|=(R&1)<<(2**j-1)
  return v
def L(A):
  C=[A[x]^A[x+5]^A[x+10]^A[x+15]^A[x+20] for x in range(5)]
  T=[A[i]^C[(i-1)%5]^rot(C[(i+1)%5],1) for i in range(25)]
  return [rot(T[(x+3*y)%5+5*x],O[(x+3*y)%5+5*x]) for y in range(5) for x in range(5)]
def f(A):
  for r in range(24):
    A=L(A);A=[A[i]^(~A[(i+1)%5+i//5*5]&M&A[(i+2)%5+i//5*5]) for i in range(25)];A[0]^=rc(r)
  return A
def sha3(m):
  m=bytearray(m)+b'\x06';m+=bytes(-len(m)%136);m[-1]|=128;A=[0]*25
  for o in range(0,len(m),136):
    for i in range(17):A[i]^=int.from_bytes(m[o+8*i:o+8*i+8],'little')
    A=f(A)
  return b''.join(a.to_bytes(8,'little') for a in A[:4])
for m in(b'',b'abc',bytes(range(200))):assert sha3(m)==hashlib.sha3_256(m).digest()
pv={};r=0
for b in range(1600):
  A=[0]*25;A[b//64]=1<<b%64;v=sum(a<<64*i for i,a in enumerate(L(A)))
  while v:
    h=v.bit_length()-1
    if h in pv:v^=pv[h]
    else:pv[h]=v;r+=1;break
print('sha3-256 matches hashlib; rank of L:',r,'; floor 24*320*5 =',24*320*5)
```
