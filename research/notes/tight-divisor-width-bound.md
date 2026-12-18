# A tight-divisor obstruction for 37 binary products in width 59

**Claim.** No binary linear encoder of width 59 and linear decoder recover 37 independent coordinate products from one ordinary, unreduced polynomial product. More generally, every such packing of dimension $k$ and width $d$ satisfies

$$7k \le 4d+22.$$

The previous constant was 23. At 65 channels the bound increases to 109. At 64 the bound is still 107, with two of five first shortenings excluded. [Previous width bound, PR 102](https://github.com/MuncleUscles/keccak-proving/pull/102)

## Divisibility on the encoded space

Work over the two-element field. Write $H_n$ for the binary homogeneous forms of total degree $n=d-1$ in $X,Y$. Sending a polynomial of degree at most $n$ to its degree-$n$ homogenization respects multiplication into $H_{2n}$. In particular $Y$ records the point at infinity.

Suppose a packing exists at $(37,59)$. Its encoder is injective, since decoding the square recovers every input bit. Its image $U\subseteq H_{58}$ has dimension 37. The coordinate functionals $b_i$ on $U$ are a basis of its dual. The product readers $f_i$ on $H_{116}$ satisfy $f_i(xy)=b_i(x)b_i(y)$ for $x,y\in U$.

For a nonzero homogeneous form $D$ of degree $t\le58$, let $K_D$ be the subspace of $U$ divisible by $D$, and let $h(D)=37-\dim K_D$. Dividing its inputs by $D$ gives a packing at $(37-h(D),59-t)$. Indeed, select a basis of the dual of $K_D$ from the restrictions of the original bits, use the selected bits as coordinates, and apply their original readers after multiplying products by $D^2$. A reader defined on a bounded product space extends linearly to all polynomials. Applying $5k\le3d+8$ to this smaller packing and using $5\cdot37=3\cdot59+8$ gives

$$3t\le5h(D). \tag{1}$$

Equality in the parent bound is essential. Equation (1) applies to arbitrary divisors, including gcds and lcms. [Unrestricted width bound, PR 49](https://github.com/MuncleUscles/keccak-proving/pull/49)

## Rank-five readers have pairwise coprime supports

For each reader let $r$ be the rank of the symmetric form $B(x,y)=f_i(xy)$ on the whole space $H_{58}$. PR 23 gives $r+2k\le2d+1$, hence $r\le45\le58$. Its annihilator lemma supplies a nonzero polynomial $g$ of degree at most $r$ such that the reader kills $gq$ for every polynomial $q$ of degree at most $116-r$. Let $A$ be the degree-$r$ homogenization of $g$, retaining any factor at infinity. The reader therefore kills all of $A H_{116-r}$. The radical of $B$ contains $A H_{58-r}$, which already has dimension $59-r$, so the radical equals this subspace. We call $A$ a support of the reader. [Annihilator, rank cap and shortening, PR 23](https://github.com/MuncleUscles/keccak-proving/pull/23)

Modulo this radical the ambient pairing is nondegenerate of dimension $r$. The image $W$ of $U$ has dimension $h(A)$. Its restricted pairing has rank one, since its pullback to $U$ is $b_i\otimes b_i$. Thus $\dim(W\cap W^\perp)\ge h(A)-1$, while $\dim W^\perp=r-h(A)$. Consequently

$$3r\le5h(A),\qquad 2h(A)\le r+1.$$

The only positive integer possibilities for $r$ are 1, 3 and 5. For rank five one must have $h(A)=3$.

Take two degree-five supports $A,B$. Unique factorization gives $K_A\cap K_B=K_{\mathrm{lcm}(A,B)}$, and $K_A+K_B\subseteq K_{\gcd(A,B)}$. The dimension formula for a sum and intersection gives

$$h(\gcd(A,B))+h(\mathrm{lcm}(A,B))\le h(A)+h(B)=6.$$

Their gcd and lcm have degrees summing to 10. Applying (1) to both gives the reverse inequality, so each attains (1) with equality. In particular $5h(\gcd(A,B))=3\deg\gcd(A,B)$. The gcd degree must be a multiple of five. Distinct degree-five supports therefore have gcd 1. Repeated occurrences of the same support are counted once.

## Counting the remaining channels

Partition the distinct degree-five supports into three groups.

| Count | Factorization type | Available places over the two-element field |
| --- | --- | --- |
| $p$ | Irreducible quintic | Six quintic places, so $p\le6$ |
| $a$ | Contains a linear factor | Three linear places, including infinity, so $a\le3$ |
| $b$ | Reducible without a linear factor | Must be quadratic times cubic. There is one quadratic place and there are two cubics, so $b\le1$ |

These bounds use pairwise coprimality. The counts follow by listing monic binary irreducibles of degrees 1, 2, 3, 5 (respectively 2, 1, 2, 6) and adding infinity in degree one.

Let $H$ be the product of all these distinct supports, with $m=p+a+b\le10$. Its degree is $5m\le50$. Because they are coprime, $K_H$ is the intersection of their divisibility subspaces, hence $h(H)\le3m$.

Now raise each of the three linear multiplicities in $H$ to at least two. Explicitly, take $T=\prod_R R^{\max(0,2-v_R(H))}$ over the three linear forms, and put $J=HT$. Each of the $a$ supports uses a different linear factor, giving $\deg T\le6-a$. We have $\deg J\le56\le58$. On inputs already divisible by $H$, requiring divisibility by $J$ costs at most $\deg T$ more dimensions. After dividing by $H$, this is the ambient codimension of multiples of $T$. Thus

$$37\le 3m+(6-a)+\dim K_J. \tag{2}$$

Every rank-five reader vanishes on products from $K_J$, since its support divides $J$. For ranks one and three, every linear factor of a support is absorbed with its full multiplicity by $J^2$. At most one non-linear factor $P$ remains, of degree $e=2$ or 3 and multiplicity one. If it divides $J$, the reader also vanishes. Otherwise the reader on $Ju,Jv\in K_J$ has the form

$$ f_i(J^2uv)=\lambda_i\big(u(P)v(P)\big), \qquad \lambda_i:\mathbb F_{2^e}\to\mathbb F_2 \text{ linear}. $$

To see this, use the affine chart $Y=1$ for the non-linear place $P$. For homogeneous $w$ of degree $2(58-\deg J)$, $w(P)=0$ implies $P\mid w$. Then the reader's full support divides $J^2w$, so its value is zero. The functional factors through the image of evaluation and extends linearly to the residue field. This accounts for the original degree limit even if the support had a factor at infinity.

A place is active if some such reader has nonzero $\lambda_i$. For an active place the pairing $(s,t)\mapsto\lambda_i(st)$ on its field is nondegenerate because multiplication by a nonzero field element is bijective. Its restriction to the image of $K_J$ under $Ju\mapsto u(P)$ has rank at most one, by pulling back along that surjection. The same orthogonal-complement inequality as above bounds the image dimension by $\lfloor(e+1)/2\rfloor$. The maps at active places are jointly injective on $K_J$. If all these evaluations vanish, every reader gives zero on the input square, and the original bits separate $U$.

The quadratic and the two cubics together contribute at most $1+2+2=5$ dimensions. When $b=1$, the quadratic and one cubic already divide $H$, leaving at most 2. Therefore $\dim K_J\le5-3b$. Substitution in (2) gives

$$37 \le 3(p+a+b)+(6-a)+(5-3b)=11+3p+2a\le35.$$

This contradiction rules out the packing.

## Propagating the improvement in width

For $k\le39$, PR 49 gives $3(7k-4d)\le k+32\le71$. If $7k-4d>22$, then $7k-4d=23$, so $k\ge37$ and $k\equiv1\pmod4$. This forces $k=37,d=59$, now excluded.

For $k>39$, if $2k\le d+1$, then $7k\le4d+22$ directly. Otherwise PR 102's rank-five capacity gives a reader of rank $r\ge6$. PR 23 shortens to width $d-r<d$ with at least $s\ge k-\lfloor(r+1)/2\rfloor$ channels. By strong induction on width $7s\le4(d-r)+22$. For even $r\ge6$ or odd $r\ge7$, $7\lfloor(r+1)/2\rfloor\le4r$. Adding proves the claim. The old and new width formulas differ by one coefficient when $k\equiv1\pmod4$. This changes the finite bound, while preserving its asymptotic slope. [Mixed-place capacity proof, PR 102](https://github.com/kimpers/keccak-proving/blob/3cc7545d55b74640251f32921017d19053f3a05c/research/notes/mixed-place-reader-bound.md)

## Why two branches at width 107 disappear

Under the previous bound $7k\le4d+23$, shortening $(64,107)$ can start at ranks 6, 7, 9, 11 or 13. This follows by combining $2k\le2s+r+1$ with the width bound on the child. The rank-six child is $(61,101)$ and the rank-thirteen child is $(57,94)$. Both attain equality in the previous bound. At equality, a shortening with $r\ge6$ must have $r=7$ and $s=k-4$. The two inequalities give $7r+7\ge8r$, so $r\le7$, and the even case $r=6$ loses at most three channels and cannot pay for six coefficients.

The rank-six route therefore visits $(57,94)$ one step later than the rank-thirteen route. Their shared path, with all pairs written as (channels, coefficients), is

```text
(57,94) → (53,87) → (49,80) → (45,73) → (41,66) → (37,59).
```

Each parent on that path has more than 39 channels and satisfies $2k>d+1$, as required for shortening. The impossible endpoint eliminates both routes. The remaining first children are $(60,100),(59,98),(58,96)$.

## Evidence and prior work

The gcd/lcm equality and support count extend PR 49's width bound. The reader and shortening lemmas are from PR 23. The residue-field compression and global induction follow PR 102. [PR 23](https://github.com/MuncleUscles/keccak-proving/pull/23) · [PR 49](https://github.com/MuncleUscles/keccak-proving/pull/49) · [PR 87](https://github.com/MuncleUscles/keccak-proving/pull/87) · [PR 102](https://github.com/MuncleUscles/keccak-proving/pull/102)

Local Lean worksheets verify the gcd/lcm codimension inequality for divisibility subspaces of a linear map, the integer deductions, and the global induction and branches given the shortening and exclusion hypotheses. Divisor shortening and residual-field separation are written proofs. The Python check below enumerates all 63 quintic forms and all 77,248 pairwise-coprime families (including the empty family). It independently returns a largest dimension budget of 35 and a largest trimmed divisor degree of 53.

```python
from collections import Counter
from math import comb

def div(x, f):
    q = 0
    while x.bit_length() >= f.bit_length():
        bit = 1 << (x.bit_length() - f.bit_length())
        q ^= bit
        x ^= f * bit
    return q, x

primes = []
for f in range(2, 64):
    if all(div(f, p)[1] for p in primes):
        primes.append(f)

# Key 1 denotes infinity. Each entry stores the primes a form uses
# and its multiplicities at the three rational places.
mixed = []
for x in range(1, 64):
    factors = {p for p in primes if div(x, p)[1] == 0}
    linear = Counter({1: 6-x.bit_length()})
    if linear[1]:
        factors.add(1)
    for p in (2, 3):
        y = x
        while div(y, p)[1] == 0:
            y = div(y, p)[0]
            linear[p] += 1
    if x not in primes or x < 32:
        mixed.append((factors, linear))

def budgets(i, used, linear, n):
    trim = sum(max(0, 2-linear[p]) for p in (1, 2, 3))
    residual = sum(weight for p, weight in [(7,1),(11,2),(13,2)] if p not in used)
    for j in range(7):
        yield 3*(n+j)+trim+residual, 5*(n+j)+trim, comb(6, j)
    for k in range(i, len(mixed)):
        factors, order = mixed[k]
        if used.isdisjoint(factors):
            yield from budgets(k+1, used | factors, linear+order, n+1)

rows = list(budgets(0, set(), Counter(), 0))
assert len(mixed) == 57
assert (max(r[0] for r in rows), max(r[1] for r in rows), sum(r[2] for r in rows)) == (35,53,77248)
```
