# Exact Keccak first-round cost for two mutable bytes

For raw Keccak-256 with a public single-block template and two independently mutable bytes, the first-round AND cost depends on their positions. Among the 9,045 position pairs in a 135-byte template, 470 give an affine first round and 8 require 37 AND gates, the maximum. The zero-based pairs (0, 4) and (55, 98) attain the extremes. The adjacent pair (0, 1) costs one gate.

The [account-trie rank certificate](https://github.com/MuncleUscles/keccak-proving/blob/78560020c0847f3b5a6870de9d5e6321c5fa3fc4/research/notes/account-trie-keccak-first-round-rank.md) treats contiguous variable prefixes. We apply its quadratic rank argument to sparse supports. Theta, rho, pi and iota follow the [Keccak specification](https://keccak.team/keccak_specs_summary.html). Changing any fixed public byte or the public padding changes only the constants of the affine factors entering chi. Thus the homogeneous quadratic matrix, and its rank, are unchanged for any values of the other bytes and for any public byte length that contains the two positions in the same rate block.

For variable factor masks u and v, the coefficient in column (i,j) is u_i v_j XOR u_j v_i. Diagonal terms are linear on Boolean inputs. Modulo affine functions the outputs are precisely these quadratic rows. With t binary AND gates, every output belongs to the span of the affine functions and the t gate outputs. This proves rank <= t. Conversely, compute each original product selected by the row basis and recover all other rows with XOR, adding affine corrections. Rank is therefore the exact first-round multiplicative complexity.

Following this round with 22 ordinary rounds, then the [256-product digest readout](https://github.com/MuncleUscles/keccak-proving/pull/57), gives a digest upper bound of 35,456 plus the first-round rank. This is useful for comparing positions in a public template while holding the number of variable bits constant. It does not give a lower bound for the full digest, a multi-block result, or a Lean certificate.

Copy the following Python block into replay.py and run python replay.py. It enumerates all 9,045 pairs by binary elimination and prints their rank histogram and extremal witnesses.

```python
"""Count first-round chi products after fixed-length Keccak-256 padding."""
R = ((0,36,3,41,18),(1,44,10,45,2),(62,6,43,15,61),
     (28,55,25,21,56),(27,20,39,8,14))
MASK = (1 << 1600) - 1
CONST = 1 << 1600

def linear_prefix(n, variable=None):
    # Delimited suffix bits for raw Keccak are the first and last pad bits.
    if variable is None:
        variable = {i:i for i in range(n)}
    a = [[[1 << variable[64*(x+5*y)+z] if 64*(x+5*y)+z in variable
           else CONST if 64*(x+5*y)+z in (n,1087) else 0
           for z in range(64)] for y in range(5)] for x in range(5)]
    c = [[a[x][0][z]^a[x][1][z]^a[x][2][z]^a[x][3][z]^a[x][4][z]
          for z in range(64)] for x in range(5)]
    b = [[[0]*64 for _ in range(5)] for _ in range(5)]
    for x in range(5):
        for y in range(5):
            for z in range(64):
                b[y][(2*x+3*y)%5][(z+R[x][y])%64] = (
                    a[x][y][z]^c[(x-1)%5][z]^c[(x+1)%5][(z-1)%64])
    return b

"""Exact first-round AND ranks for sparse mutable bytes in a public template."""
from collections import Counter
from itertools import combinations


def bits(mask):
    while mask:
        low = mask & -mask
        yield low.bit_length()-1
        mask ^= low

def rank(offsets):
    positions = {8*byte+bit:8*k+bit
                 for k,byte in enumerate(offsets) for bit in range(8)}
    b = linear_prefix(1080, positions)
    dim = 8*len(offsets)
    mask = (1<<dim)-1
    pivots = {}
    for x in range(5):
        for y in range(5):
            for z in range(64):
                u,v = (b[(x+i)%5][y][z]&mask for i in (1,2))
                row = 0
                for i in bits(u):
                    for j in bits(v):
                        if i != j:
                            hi,lo = max(i,j), min(i,j)
                            row ^= 1 << (hi*(hi-1)//2+lo)
                while row:
                    col = row.bit_length()-1
                    if col not in pivots:
                        pivots[col] = row
                        break
                    row ^= pivots[col]
    return len(pivots)

if __name__ == '__main__':
    assert rank([0,1]) == 1
    results = [(rank(pair),pair) for pair in combinations(range(135),2)]
    counts = Counter(r for r,pair in results)
    print(sorted(counts.items()))
    print(min(results),max(results))
    assert len(results) == 9045 and counts[0] == 470 and counts[37] == 8 and max(counts) == 37
```
