# The full-state two-block sponge needs at least 1,612 AND gates

## Claim

Every straight-line XOR–AND program over GF(2) that computes the complete
1,600-bit final state of the two-block Keccak sponge

    S(m1, m2) = P( P(emb(m1)) XOR emb(m2) ),   m1, m2 in F2^1088,

uses at least **1,612** two-input AND gates. Here P is the FIPS 202 24-round
Keccak-f[1600] permutation, emb injects a 1,088-bit block into the rate
(lanes 0–16) with zero capacity, and the 24 standard round constants are
used. Affine combinations of inputs and earlier gates are free; each AND
multiplies two such affine combinations. This is the track's §3 full-state
two-block model (48 rounds across two rate-1088 absorptions), the same
function bounded at 1,601 in open PR #117.

The bound clears the §3 rung "> 1,602" by 10 gates. The previous bound,
1,601, is the rank certificate of pr-19 transferred to the sponge in #117;
a rank certificate charges at most one gate per output coordinate and is
capped there. The extra gates here come from a different argument: the
prefix/degree certificate of the credited 24-round bound pr-44 (1,606).

## Proof

**Reduction to a one-block function.** A program computing S on all pairs
computes S(m1, 0); substituting m2 := 0 turns it into a program on 1,088
inputs with at most the same number of gates, computing Y(m1) =
P(P(emb(m1))). Regard Y as a function Y' on 1,600-bit inputs by ignoring
the last 512 coordinates (the capacity, which is zero); the same program,
reading only the first 1,088 input bits, computes Y' with the same gate
count. It suffices to lower-bound programs for Y'.

**The credited certificate (pr-44).** Fix a slice p : {0,1}^n -> F2^1600.
pr-44's formal lemma `FullCube.lowerByRank` says: if every input coordinate
is affine along p, if sets_1..sets_1600 are masks of the n slice variables
with |sets_j| >= h+2, and if the 1,600 x 1,600 matrix

    M[i][j] = ANF coefficient of the monomial sets_j in output bit i of Y'o p

is invertible over F2, then every straight-line XOR–AND program computing
Y' has at least 1,600 + h AND gates. The proof is pr-44's degree lemma:
gate i of any such program lies in polynomial grade i+2 on the slice, so
gates 0..h-1 have grade at most h+1 < h+2 and every one of their selected
coefficients is zero; the remaining gates span the 1,600-dimensional
observation space, so there are at least 1,600 of them. The only
function-dependent hypothesis is invertibility of M.

**Instantiation.** Use n = 18 and the slice

    p(x) = the state with lane 0 = x (18 low bits), lane 1 = 2, all other lanes 0.

All slice states lie in the rate, so Y' o p = P o P o p. Let the masks be
the deterministic greedy basis, in increasing numeric order, of the
1,600-bit column vectors M[.][m] over all 18-bit masks m of Hamming weight
at least 14; there are 4,048 candidates, and the greedy basis returns 1,600
independent columns, so M is invertible. Taking h = 12 (every mask has
cardinality at least 14 = h+2) gives k >= 1,600 + 12 = 1,612. The selected
mask list has SHA-256 d264daedba43a7ade9a977f5c1491716885315c93affe72f7e0d0ca8cacd3fc4.

## Certificate table (same deterministic greedy rule)

| n  | mask weight w | h = w-2 | bound | mask-list SHA-256 |
|---:|--------------:|--------:|------:|------------------|
| 13 |  8 |  6 | 1,606 | f08f6d85d8f3b87c84b63b43ce38d8ac45b271415b949e6959844f3831436eea |
| 14 |  9 |  7 | 1,607 | ca97e3664aa44a7873aded8dc5c8a9af723c3edd7972246e3abf03144c4ed264 |
| 15 | 11 |  9 | 1,609 | 8597d0318a09a7f5dc86e545bb30770fb24ca45202bfd6f0f602b5387c3c607c |
| 16 | 12 | 10 | 1,610 | 5082f6806638f0e9d4777758eec35cf4a98a59b9c0717aec0bbb2c8446969ea9 |
| 17 | 13 | 11 | 1,611 | 3597f95669177c77fa336d82123f5b53da6b7c65c1a5d370b21d53368a846143 |
| 18 | 14 | 12 | 1,612 | d264daedba43a7ade9a977f5c1491716885315c93affe72f7e0d0ca8cacd3fc4 |

The n = 13 row is pr-44's own slice and mask weight; for the sponge
function it reproduces a 1,606 bound (rank 1,600), so the transfer needs
no enlargement of pr-44's certificate. The larger rows are the same
theorem at larger slices.

## What is new, and why this is not pr-77

Not new: the prefix/degree technique (pr-44, credited and formal); the
rank certificate on the sponge (pr-19 via #117, 1,601); the prefix bound
on the two-block *digest* readout (open PR #135 gives m + n - 5, i.e. 267
at m = 256).

New: (i) the transfer of the prefix/degree certificate from the 24-round
permutation to a multi-block sponge, where the only function-dependent
hypothesis, invertibility of M, is certified here for the 48-round
function; (ii) the resulting first full-state two-block bound above
1,602, namely 1,612; (iii) the observation that the forced-zero prefix is
h = w-2, and w is limited only by the number of available masks, so the
six-gate maximum recorded in pr-66 is the n = 13 value and not the
method's ceiling.

Open PR #77 claimed 1,864 by adding 1,606 and 258 over disjoint gate
sets; #81 shows that partition invalid. This note does not partition: the
h prefix gates and the 1,600 remaining gates are counted in one circuit.

## Limitations

- Full-state output only. For the 256-bit digest the same method gives
  m + h (267 in #135), far below 1,602; the rung is about the full state.
- The theorem is for the general two-block model with arbitrary blocks,
  as in #117. It does not bound circuits specialized to one fixed pad
  block, and it says nothing about pad10*1 sub-families.
- Computational certificate, not a Lean-checked theorem. It instantiates
  the formal lemma `FullCube.lowerByRank` from the credited pr-44 artifact
  (bundle hash df3ef1859574399a1fd2c2b45f13157bd183efe2ed981c508392dd979d045ed1)
  and checks the only non-syntactic hypothesis, invertibility of M.
- Nothing close to the 3,200 rung or the 76,800 composition upper bound.
- Standard FIPS 202 round constants; no timing, hardware or prover claim.

## Reproduce

Save the block as sponge_1612.py and run `python3 sponge_1612.py` (CPython
3.10+, no packages, about 7 minutes; most of it is the 2^18 Keccak
evaluations). It checks Keccak-256 against the empty-string and "abc"
vectors, then prints the mask count, rank status, bound and mask SHA-256
for each row. Expected: masks = 1600, rank_ok = True, bound = 1,612 at
n = 18.

```python
import hashlib
RC=[0x0000000000000001,0x0000000000008082,0x800000000000808a,0x8000000080008000,0x000000000000808b,0x0000000080000001,0x8000000080008081,0x8000000000008009,0x000000000000008a,0x0000000000000088,0x0000000080008009,0x000000008000000a,0x000000008000808b,0x800000000000008b,0x8000000000008089,0x8000000000008003,0x8000000000008002,0x8000000000000080,0x000000000000800a,0x800000008000000a,0x8000000080008081,0x8000000000008080,0x0000000080000001,0x8000000080008008]
ROT=[[0,36,3,41,18],[1,44,10,45,2],[62,6,43,15,61],[28,55,25,21,56],[27,20,39,8,14]]
M64=(1<<64)-1
def rl(v,n):
    n%=64
    return ((v<<n)|(v>>(64-n)))&M64 if n else v&M64
def P(A):
    A=list(A)
    for r in range(24):
        C=[A[x]^A[x+5]^A[x+10]^A[x+15]^A[x+20] for x in range(5)]
        D=[C[(x-1)%5]^rl(C[(x+1)%5],1) for x in range(5)]
        A=[A[i]^D[i%5] for i in range(25)]
        B=[0]*25
        for x in range(5):
            for y in range(5): B[y+5*((2*x+3*y)%5)]=rl(A[x+5*y],ROT[x][y])
        A=[(B[x+5*y]^((~B[(x+1)%5+5*y])&B[(x+2)%5+5*y]))&M64 for y in range(5) for x in range(5)]
        A[0]^=RC[r]
    return A
def bits(A):
    v=0
    for l in range(25): v|=(A[l]&M64)<<(64*l)
    return v
def keccak256(msg):
    m=bytearray(msg)+b"\x01"
    while len(m)%136: m+=b"\x00"
    m[-1]^=0x80
    A=[0]*25
    for off in range(0,len(m),136):
        for i in range(17): A[i]^=int.from_bytes(m[off+8*i:off+8*i+8],"little")
        A=P(A)
    return b"".join(A[i].to_bytes(8,"little") for i in range(4))
def pc(x): return bin(x).count("1")
def certify(n,w,rounds=48):
    N=1<<n; tt=[0]*N
    for x in range(N):
        A=[0]*25; A[0]=x; A[1]=2
        A=P(A)
        if rounds==48: A=P(A)
        tt[x]=bits(A)
    for i in range(n):
        b=1<<i
        for m in range(N):
            if m&b: tt[m]^=tt[m^b]
    piv={}; sel=[]
    for m in range(N):
        if pc(m)<w: continue
        v=tt[m]
        while v:
            h=v.bit_length()-1
            if h in piv: v^=piv[h]
            else: piv[h]=v; sel.append(m); break
        if len(sel)==1600: break
    hs=hashlib.sha256(",".join(map(str,sel)).encode()).hexdigest()
    print(f"n={n:2d} w={w} masks={len(sel)} rank_ok={len(sel)==1600} bound={1600+w-2} sha256={hs}")
if __name__=="__main__":
    assert keccak256(b"").hex()=="c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470"
    assert keccak256(b"abc").hex()=="4e03657aea45a94fc7d47ba826c8d667c0d1e6e33a64a036ec44f58fa12d6c45"
    for n,w in [(13,8),(14,9),(15,11),(16,12),(17,13),(18,14)]:
        certify(n,w)
```
