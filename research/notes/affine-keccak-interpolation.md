# Interpolating internal products across Keccak branches

For **every** 136-byte prefix P, one circuit returns all 256 Ethereum
Keccak-256(P || byte) digests in **8,699,222** two-input bit ANDs.
This saves 417,514 over the 9,116,736 bound from PR 133. The main result
is a compiler for arbitrary finite subsets of affine translates. It can
share work even when every normalized product has a different operand pair.

## Specification and cost

Use Cost Model A of [PR 4](https://github.com/MuncleUscles/keccak-proving/pull/4),
bundle 8a00c8dfd27b18a1eb8d080ebb362bae321c16104fb26f43678faa2e6e214f53.
XOR, constants and fanout are free. The reference f is its Keccak.keccakF,
NIST FIPS 202 (August 2015) sections 3.1–3.4, all 24 rounds. Bit t of
lane (x,y) has index 64(x+5y)+t, least significant bit first. Write L
for theta then rho then pi. Each chi output equals its input plus the
second neighbor plus the product of the next two neighbors along x.
Iota adds the prescribed round constant to lane zero. All sums are XOR.

Fix s public 1600-bit directions D_j, offset C and a nonempty list Z of
distinct s-bit labels. Compute f(X+C+sum z_j D_j) for every z in Z with
one shared variable state X. Labels select **output branches at compile
time**. Define R(d) as the binary rank of the columns on Z obtained by
evaluating all squarefree label monomials of degree at most d, including 1.
On the full cube this is the sum of binomial(s,k) for k up to min(s,d),
by triangularity on subsets ordered by size.

**Bound.** At round r (1 through 24), pay at most R(2^r−2) per required
chi coordinate. Sum over all rounds with width 1600 throughout, or width
256 in the last round for digest readout.

**Proof.** Unroll the reference in Boolean polynomials in (X,z).
Pre-chi wires have joint degree at most 2^(r−1) by induction, since only
products can double degree. Given neighbor wires U,V, precompute h=U(0,z)
and k=V(0,z) by a public permutation trace. Every surviving term of U+h
and V+k contains a witness variable. Each factor therefore has label
degree at most 2^(r−1)−1. Their product lies in the indicated evaluation
space for every X. Choose independent pivot rows of its generator matrix.
Compute the product only there and extend by the fixed linear relations
to all rows. Add hV+kU+hk for UV. These corrections are affine in existing
wires because h,k are fixed per branch. Finish chi and iota as specified.
This proves equality inductively at every required bit and gives an
acyclic circuit since each paid gate uses only earlier layers.

## Smaller round-two spaces

Let Y=L(X), d_j=L(D_j). Between label zero and unit label j the first
chi output changes, modulo constants, by d_j[a]Y[b]+d_j[b]Y[a] at a
coordinate with neighbors a,b. This follows by expanding chi, and for a
general label the changes add modulo constants. Apply L to these forms.
At a second-round neighbor, normalization cancels every constant, leaving
a common function of X plus a linear form in Y whose coefficients are
linear functions of z. Take bases A,B of these coefficient columns on Z
for the two neighbors respectively. By distribution the normalized product
lies in the span of

    1, A, B, {u v : u in A, v in B}.

Use its rank separately per coordinate. This space lies inside degree two
and is constant on equal shift signatures. Thus its rank also cannot exceed
the number of distinct ordered signatures. Independence of Y bits is
unnecessary. This step exploits relations among different products beyond
the identical-factor reuse in PR 101.

## Complete Ethereum application

Following PRs 10, 31, 57 and 133, first compute X=f(P || 512 zero bits)
for 38,400 gates. XOR in each fixed-length suffix (0–135 bytes) from an
affine family, XOR 01 hex immediately after it and 80 hex at rate byte
135, with zero capacity offset. This is Ethereum padding including 81
when the delimiters coincide. Read the first 256 bits after f. PR 133
pays 40,000+35,456|Z| with first-round sharing. Here are gate counts
including both absorptions. Signatures sum the distinct ordered shifts
per coordinate in round two.

|Suffix family|Branches|Signatures|Round 2 gates|Round 3 gates|Total|
|---|---:|---:|---:|---:|---:|
|One byte|256|9,524|6,486|395,200|8,699,222|
|Dense 135 bytes below|256|409,600|59,200|395,200|8,751,936|

In the dense example every coordinate has 256 distinct signatures, yet
37 pivots suffice. Round three uses 247 pivots per coordinate in both
cases. These are constructive batch bounds. Single-instance optimality,
XOR costs and proof-system runtime remain open here.

Algebraic degree and relations among Keccak evaluations have a long
history, including [Boura, Canteaut and De Cannière, FSE 2011](https://www.iacr.org/archive/fse2011/67330258/67330258.pdf).
The new use here is to synthesize normalized internal products at a
rank-sized set of branches, then restore all branches before proceeding.
Each interpolation table depends only on public directions and labels.
The circuit may trade many affine operations for these gate savings.

## Replay

Run with Python 3.10+ and GNU Nettle, assertions enabled. Integers pack
branches. In each echelon column the lowest set bit supplies a pivot.
The conditional XOR in evaluate is linear replication of one residual
bit. The checker compares 2,528 complete digests including a sparse label
list against independent native permutation calls.

```python
import ctypes as ct
import ctypes.util
import itertools
import math
import random
from functools import reduce
from operator import xor

rho = [0,1,62,28,27,36,44,6,55,20,3,10,43,25,39,
       41,45,15,21,8,18,2,61,56,14]
rc = [int(x,16) for x in """
1 8082 800000000000808a 8000000080008000 808b 80000001
8000000080008081 8000000000008009 8a 88 80008009 8000000a
8000808b 800000000000008b 8000000000008089 8000000000008003
8000000000008002 8000000000000080 800a 800000008000000a
8000000080008081 8000000000008080 80000001 8000000080008008
""".split()]
bits = range(1600)
def ix(x,y,t):
    return 64*((x%5)+5*(y%5))+t%64
def linear(a):
    c = [[reduce(xor,(a[ix(x,y,t)] for y in range(5)))
          for t in range(64)] for x in range(5)]
    out = [0]*1600
    for y in range(5):
        for x in range(5):
            for t in range(64):
                out[ix(y,2*x+3*y,t+rho[x+5*y])] = (
                    a[ix(x,y,t)] ^ c[x-1][t] ^ c[(x+1)%5][t-1])
    return out
def nextbit(i,n):
    return (i//320)*320+(i+64*n)%320
def setbits(x):
    while x:
        b = x & -x
        yield b.bit_length()-1
        x ^= b

# Each column is a Boolean function on the requested list of selectors.
# Its least surviving bit is an evaluation pivot.
def basis(columns):
    pivots = {}
    for col in columns:
        while col:
            mask = col & -col
            if mask not in pivots:
                pivots[mask] = col
                break
            col ^= pivots[mask]
    return sorted(pivots.items())
def evaluate(u,v,plan):
    if plan is None:
        return u & v       # one gate for every selector
    result = 0
    for mask,col in plan:
        value = (u & mask) & (v & mask)    # exactly one live bit AND
        if (value ^ result) & mask:
            result ^= col                 # fan out one bit along a fixed mask
    return result
def monomials(z,degree,ones):
    yield ones
    for k in range(1,min(degree,len(z))+1):
        for group in itertools.combinations(z,k):
            yield reduce(int.__and__,group)

# Compute round-two normalized input shifts symbolically in Y, the
# common first pre-chi state. One integer represents a linear form in Y.
def shifts(direction):
    d = linear([(direction >> i)&1 for i in bits])
    forms = []
    for i in bits:
        a,b = nextbit(i,1),nextbit(i,2)
        forms.append((d[a]<<b) ^ (d[b]<<a))
    return linear(forms)
def columns(forms,z):
    coeff = {}
    for form,col in zip(forms,z):
        for j in setbits(form):
            coeff[j] = coeff.get(j,0)^col
    return [v for _,v in basis(coeff.values())]
def local_plans(directions,z,ones):
    changes = list(map(shifts,directions))
    cols = [columns([d[i] for d in changes],z) for i in bits]
    plans = []
    distinct = 0
    for i in bits:
        a,b = cols[nextbit(i,1)],cols[nextbit(i,2)]
        plans.append(basis([ones]+a+b+[u&v for u in a for v in b]))
        distinct += len({tuple((c>>j)&1 for c in a+b)
                         for j in range(ones.bit_length())})
    return plans,distinct

def step(state,constant,ones,r,plans):
    w = linear(state)
    out = []
    for i,plan in enumerate(plans):
        a,b = nextbit(i,1),nextbit(i,2)
        u,v = w[a],w[b]
        if constant is None:              # compile-time zero-state evaluation
            product = u & v
        else:
            h,k = constant[a],constant[b]
            product = evaluate(u^h,v^k,plan) ^ (h&v) ^ (k&u) ^ (h&k)
        out.append(w[i]^v^product^(ones if (rc[r]>>i)&1 else 0))
    return w,out

def pad(s):
    b = bytearray(136)
    b[:len(s)] = s
    b[len(s)] ^= 1
    b[-1] ^= 128
    return int.from_bytes(b,'little')
def compile_batch(directions,selectors,length):
    n = len(selectors)
    ones = (1<<n)-1
    z = [sum(((v>>j)&1)<<i for i,v in enumerate(selectors))
         for j in range(len(directions))]
    tails = [reduce(xor,(directions[j] for j in setbits(v)),0)
             .to_bytes(length,'little') for v in selectors]
    blocks = list(map(pad,tails))
    initial = [sum(((v>>j)&1)<<i for i,v in enumerate(blocks)) for j in bits]
    local,distinct = local_plans(directions,z,ones)
    free = initial
    layers = []
    counts = []
    for r in range(24):
        width = 256 if r==23 else 1600
        degree = (1<<(r+1))-2
        if r==1:
            plans = local
        elif degree < len(z):
            plans = [basis(monomials(z,degree,ones))]*width
        else:
            plans = [None]*width
        counts.append(sum(n if p is None else len(p) for p in plans))
        fixed,free = step(free,None,ones,r,plans)
        layers.append((fixed,plans))
    upper = 38400+sum(counts)
    print(length,n,'rounds 1..3',counts[:3],'distinct',distinct,
          'total',upper,'saved',40000+35456*n-upper)
    def run(shared):
        state = [initial[i]^(ones if (shared>>i)&1 else 0) for i in bits]
        for r,(fixed,plans) in enumerate(layers):
            _,state = step(state,fixed,ones,r,plans)
        return [sum(((v>>j)&1)<<i for i,v in enumerate(state))
                for j in range(n)]
    return run,blocks

# Independent native Keccak-f oracle. Prefix absorption is the usual
# complete 38,400-gate circuit. The checker delegates that common step.
perm = ct.CDLL(ctypes.util.find_library('nettle')).nettle_sha3_permute
perm.argtypes = [ct.POINTER(ct.c_uint64)]
perm.restype = None
def oracle(state):
    a = (ct.c_uint64*25)(*(state>>(64*i) for i in range(25)))
    perm(a)
    return sum(v<<(64*i) for i,v in enumerate(a))
mask = (1<<256)-1
assert (oracle(pad(b''))&mask).to_bytes(32,'little').hex() == (
    'c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470')
rng = random.Random(701)
byte = [1<<i for i in range(8)]
dense = [v | (rng.getrandbits(1072)<<8) for v in byte]
cases = [(byte[:1],range(2),1),(byte[:4],range(16),1),
         (byte,range(256),1),(dense,range(256),135),
         (dense,[i for i in range(256) if i%5 in (1,3)],135)]
checked = 0
for directions,selectors,length in cases:
    run,blocks = compile_batch(directions,selectors,length)
    for prefix in [0,(1<<1088)-1,rng.getrandbits(1088),rng.getrandbits(1088)]:
        shared = oracle(prefix)
        assert run(shared)==[oracle(shared^b)&mask for b in blocks]
        checked += len(blocks)
print('verified digests',checked)
```
