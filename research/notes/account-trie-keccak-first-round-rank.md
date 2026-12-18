# A 36,736-AND Keccak-256 circuit for Ethereum account-trie paths

The Ethereum state trie hashes the 20 raw bytes of an address to obtain an account path. In the track’s binary straight-line model, its first complete Keccak round has multiplicative complexity **exactly 1,280**. Computing the remaining 23 rounds and reading the 256-bit digest gives an upper bound of **36,736 ANDs per account path**. The 320-gate saving applies to each of the 2¹⁶⁰ addresses. The computation includes Ethereum’s 0x01 delimiter and final 0x80 bit. [Ethereum state trie](https://ethereum.org/developers/docs/data-structures-and-encoding/patricia-merkle-trie/) · [geth account lookup](https://github.com/ethereum/go-ethereum/blob/91bc0a9482cbab7c2f05696eb73dd4b9a0fea5b1/trie/secure_trie.go#L108-L120)

## Upper and lower certificates

Fix the input length m in bytes. Load its 8m variable bits in little-endian lane order. Add padding at bit 8m and bit 1087 of the 1088-bit rate, with zero capacity. Through theta, rho and pi every signal is an affine form in the input bits. Each of the 1,600 chi outputs is an affine form plus one product of two affine forms. Iota adds constants. These are the transformations and rotation constants of the Keccak specification. [Keccak Team](https://keccak.team/keccak_specs_summary.html) · [Pinned one-block circuit and cost model](https://github.com/MuncleUscles/keccak-proving/blob/2206e8cd8c4634c0c73902d941996341e7c1cb86/research/artifacts/keccak256-and-bound.json)

Take Boolean functions modulo the vector space of affine functions. For these first-round outputs, the remainder is represented uniquely by coefficients of the square-free monomials xᵢxⱼ, i > j. For product (a₀ + u·x)(b₀ + v·x), the coefficient is uᵢvⱼ + uⱼvᵢ. The diagonal contributes linear terms because xᵢ² = xᵢ. Form the matrix Q of these coefficients, one row per output.

Any straight-line circuit with t ANDs has output span of dimension at most t in this quotient. Indeed, each output is an affine combination of the inputs and the t gate functions. This argument permits products of earlier nonlinear gates as well. Conversely, choose a row basis of Q from the original gate products. Compute each chosen product with one AND. Its affine correction is free. The row expansion of every output then supplies its exact value using XORs and constants. Hence the minimum cost of returning the complete first-round state equals rank(Q).

For a 20-byte address Q has 1,600 rows and 12,720 columns. There are 320 zero rows. Of the 1,280 nonzero rows, 1,184 have a monomial unique among these rows. After removing them, the remaining 96 all have such a monomial. The two eliminations certify independence. The code below also computes the rank twice, once from algebraic coefficients and once from second differences of the word-level Keccak round:

    Q[o,i,j] = round(0)[o] XOR round(eᵢ)[o] XOR round(eⱼ)[o] XOR round(eᵢ+eⱼ)[o].

Each round in this formula receives the same padded block outside the variable positions. The circuit compiler retains original affine factors for each selected product, the affine correction, and the XOR coefficients for all 1,600 output bits.

## Full 24 rounds and specialization by byte length

Follow the first round with 22 complete 1,600-AND rounds and the final round's 256 required chi products. The last theta/rho/pi and iota are included at zero AND cost. Thus an exact digest circuit uses at most **rank(Q) + 35,456** ANDs. PR 57 supplies the 1,344-gate final readout saving, taking the general one-block bound to 37,056. The additional saving here comes entirely from the first round. The full-digest counts are upper bounds. The first-round counts are exact. [PR 57](https://github.com/MuncleUscles/keccak-proving/pull/57)

| Address or other message length in bytes | First-round minimum | Full digest upper bound |
|---:|---:|---:|
| 8 | 128 | 35,584 |
| 16 | 960 | 36,416 |
| 20 | 1,280 | 36,736 |
| 24 through 135 | 1,600 | 37,056 |

For lengths 0 through 15 inclusive, the exact first-round ranks in order are 0, 0, 1, 13, 29, 45, 65, 96, 128, 227, 331, 435, 539, 643, 747, 851. From 16 to 24 bytes inclusive the rank is 960 + 80(m−16). Full rank at 24 proves saturation for every larger single-block length. Restricting any added variable to zero recovers exactly the earlier homogeneous quadratic coefficients since all padding changes are affine after multiplication of the affine factors. In particular, the 32-byte storage-trie key gets no first-round saving by this method.

This is a fixed-length padded digest result, with a separate circuit for each public byte length. It advances input specialization alongside the track’s digest circuit work. It does not settle Goal10 for all 1,600-bit permutation inputs, the unrestricted two-block ladder, the whole-digest minimum or an EVM gas record. The proof and replay are computational mathematics in Python. They have not been checked by the six Lean kernels.

## Reproduce

Extract the Python block to replay.py and run python3 replay.py. The standard-library check recompiles a circuit for every length 0–24, checks all 25 ranks using independent bit- and word-level implementations, and tests each circuit against ten complete word-level hashes. With PyCryptodome installed, python3 replay.py --oracle also checks all 250 digests against its Keccak-256 implementation.

```python
"""Rebuild the restricted Keccak XOR-AND circuits and two rank certificates."""
from random import Random

R = ((0,36,3,41,18),(1,44,10,45,2),(62,6,43,15,61),
     (28,55,25,21,56),(27,20,39,8,14))
RC = tuple(int(s,16) for s in """
1 8082 800000000000808a 8000000080008000 808b 80000001
8000000080008081 8000000000008009 8a 88 80008009 8000000a
8000808b 800000000000008b 8000000000008089 8000000000008003
8000000000008002 8000000000000080 800a 800000008000000a
8000000080008081 8000000000008080 80000001 8000000080008008""".split())
MASK = (1 << 64) - 1
def bits(v):
    while v:
        low = v & -v
        yield low.bit_length()-1
        v ^= low
def rotate(v,s):
    return ((v << s) | (v >> (64-s))) & MASK
def rnd(a,rc,read=25):
    c = [a[x]^a[x+5]^a[x+10]^a[x+15]^a[x+20] for x in range(5)]
    b = [0]*25
    for y in range(5):
        for x in range(5):
            v = a[x+5*y] ^ c[(x-1)%5] ^ rotate(c[(x+1)%5],1)
            b[y+5*((2*x+3*y)%5)] = rotate(v,R[x][y])
    out = [b[i]^((~b[5*(i//5)+(i+1)%5])&b[5*(i//5)+(i+2)%5])
           for i in range(read)]
    out[0] ^= rc
    return out
def bitid(x,y,z):
    return 64*(x+5*y)+(z%64)
def pad(length):
    return 1 << (8*length) | 1 << 1087
def compile_round(length):
    n = 8*length
    one = 1 << n
    padding = pad(length)
    def inp(x,y,z):
        i = bitid(x,y,z)
        return 1<<i if i<n else (one if (padding>>i)&1 else 0)
    b = [0]*1600
    for x in range(5):
        for y in range(5):
            for z in range(64):
                v = inp(x,y,z)
                for j in range(5):
                    v ^= inp((x-1)%5,j,z) ^ inp((x+1)%5,j,z-1)
                b[bitid(y,(2*x+3*y)%5,z+R[x][y])] = v
    piv, gates, out = {}, [], []
    for i,bi in enumerate(b):
        x,y,z = (i//64)%5,i//320,i%64
        a,bv = one^b[bitid((x+1)%5,y,z)], b[bitid((x+2)%5,y,z)]
        u,v = a&(one-1),bv&(one-1)
        affine = (u&v) ^ (v if a&one else 0) ^ (u if bv&one else 0)
        if a&bv&one:
            affine ^= one
        quad = 0
        for j in bits(u):
            for k in bits(v):
                if j!=k:
                    hi,lo = max(j,k),min(j,k)
                    quad ^= 1 << (hi*(hi-1)//2+lo)
        combo = 0
        while quad:
            p = quad.bit_length()-1
            if p not in piv:
                g = 1 << len(gates)
                gates.append((a,bv,affine))
                piv[p] = (quad,combo^g)
                combo = g
                break
            row,code = piv[p]
            quad ^= row
            combo ^= code
        out.append((bi^affine^(one if i==0 else 0),combo))
    return gates,out
def evaluate(length,message,circuit):
    x = int.from_bytes(message,"little") | 1 << (8*length)
    parity = lambda w: (w&x).bit_count()%2
    gates,out = circuit
    q = sum((((parity(a)&parity(b))^parity(c))<<i)
            for i,(a,b,c) in enumerate(gates))
    y = sum((parity(a)^((q&c).bit_count()%2))<<i for i,(a,c) in enumerate(out))
    state = [(y>>(64*j))&MASK for j in range(25)]
    for rc in RC[1:-1]:
        state = rnd(state,rc)
    return b"".join(v.to_bytes(8,"little") for v in rnd(state,RC[-1],4))
def column_rank(length):
    """Independent second differences, word-level operations only."""
    def first(m):
        s = m ^ pad(length)
        return sum(v<<(64*j) for j,v in enumerate(
            rnd([(s>>(64*i))&MASK for i in range(25)],RC[0])))
    n = length*8
    zero = first(0)
    single = [first(1<<i) for i in range(n)]
    piv = {}
    for i in range(n):
        for j in range(i):
            col = first((1<<i)|(1<<j))^single[i]^single[j]^zero
            while col:
                p = col.bit_length()-1
                if p not in piv:
                    piv[p]=col
                    break
                col ^= piv[p]
    return len(piv)
if __name__=="__main__":
    import argparse
    p=argparse.ArgumentParser()
    p.add_argument("--oracle",action="store_true")
    args=p.parse_args()
    expected=[0,0,1,13,29,45,65,96,128,227,331,435,539,643,747,851,
              960,1040,1120,1200,1280,1360,1440,1520,1600]
    rng=Random(8479)
    for length,target in enumerate(expected):
        circuit=compile_round(length)
        assert len(circuit[0])==column_rank(length)==target
        samples=[bytes(length),bytes([255])*length]+[rng.randbytes(length) for _ in range(8)]
        for m in samples:
            s=int.from_bytes(m,"little")^pad(length)
            state=[(s>>(64*i))&MASK for i in range(25)]
            for rc in RC:
                state=rnd(state,rc)
            digest=evaluate(length,m,circuit)
            assert digest==b"".join(v.to_bytes(8,"little") for v in state[:4])
            if args.oracle:
                from Crypto.Hash import keccak
                assert digest==keccak.new(digest_bits=256,data=m).digest()
        print(length,target,target+22*1600+256)
```
