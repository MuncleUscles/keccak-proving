# A mixed-factor reader bound for binary polynomial packing

For a binary polynomial packing of `k` coordinate products into input polynomials of width `d`, the following width bound holds:

```
7k ≤ 4d + 23.
```

In particular, 64 channels need **at least 107 coefficients**; 128 need at least 219. [PR 87](https://github.com/MuncleUscles/keccak-proving/pull/87) gives 105 and 217 from `7k ≤ 4d+30`. The new ingredient is a bound of **39 channels when every scalar reader has Hankel rank at most five**, rather than 47. A reader's annihilator can have both a quartic and a linear factor, for example. Restricting the input space *before* projecting to the quartic field makes the linear component vanish without also paying four observations for the quartic. The 32-channel interval [51,52] is unchanged; this does not construct a packing or settle the 64-channel minimum.

## Remove the small factors before charging for a field

Put `n=d−1`. An input is encoded as a binary polynomial `x` of degree at most `n`. Each scalar reader `f_i` is a linear functional on products of degree at most `2n` such that `f_i(xy)=b_i(x)b_i(y)` on the encoded input space `U`. The bit functionals `b_i` jointly distinguish inputs. This form includes a shortened code whose bit map is injective but no longer surjective. Its effective channel count is `dim U`.

Suppose every reader has Hankel rank `r_i ≤ 5`. If `d ≤ 39`, the claim `dim U ≤ 39` follows from the width alone, so assume `n ≥ 39`. Apply [PR 23's annihilator lemma](https://github.com/MuncleUscles/keccak-proving/pull/23) to each reader: a nonzero `g_i` of degree at most `r_i` satisfies `f_i(g_i q)=0` for every `deg q ≤ 2n−r_i`. One must check the degree limit even when `g_i` has degree strictly less than `r_i`.

Set `L = (X²+X)³(X²+X+1)` of degree 8. Let `U₀` be the joint kernel of the remainder map modulo `L` and the top three coefficient maps of `U`. This costs at most **11 dimensions**. Write `x=Lu` for `x∈U₀`; then `deg x ≤ n−3`. The irreducibles of degrees one and two divide `L²` with sufficient multiplicity for every polynomial of degree at most five supported on them. Every other `g_i` contains exactly one factor `P` of degree `e=3,4,5`, with multiplicity one; its remaining cofactor divides `L²`. These are statements about the degree of an individual annihilator, not a restriction on the encoder being CRT-based.

* If `g_i | L²`, its reader vanishes on all products in `U₀`. Indeed `xy` is a multiple of `g_i` of degree at most `2n−6`.
* Otherwise, for `x=Lu,y=Lv` in `U₀`, put `a=(uv mod P)`. The polynomial `xy−L²a` is divisible by `g_i`: its low cofactor divides `L²`, and `P` divides `uv−a`. Its degree is at most `max(2n−6, 16+4) ≤ 2n−5`. The quotient is therefore within the annihilator lemma's budget. Thus `f_i(xy)=λ_i((u mod P)(v mod P))`, where `λ_i(a)=f_i(L²a)` on the canonical representatives of the residue field `K_P`. This is an identity for every pair, not just for squares.

Call a place `P` active if some such `λ_i` is nonzero. For each active place, let `W_P` be the image of `U₀` under `Lu ↦ u mod P`. On `K_P` the symmetric pairing `B(a,b)=λ_i(ab)` of any representative active reader is nondegenerate: multiplication by a nonzero `a` is a bijection. On `W_P` its rank is at most one, because pulling it back along the surjection `U₀ → W_P` gives the outer product `b_i ⊗ b_i`. Rank is unchanged by pullback along a surjection. Since `dim W_P^⊥=e−dim W_P`,

```
2 dim W_P − e ≤ rank(B restricted to W_P) ≤ 1.
```

The maps to the active `W_P` jointly distinguish `U₀`. An input killed by them all has `f_i(x²)=0` for every reader (also for an inactive place); hence every `b_i(x)=0`, and `x=0`. No independence of these images is assumed. There are 2, 3 and 6 binary irreducibles of degrees 3, 4 and 5 respectively. Rank five therefore gives

```
dim U ≤ 11 + 2·2 + 3·2 + 6·3 = 39.
```

## Remove the rank hypothesis

Use induction on width; zero width permits no channels. We use the unconditional [PR 49](https://github.com/MuncleUscles/keccak-proving/pull/49) bound `5k ≤ 3d+8`. It applies to an injective bit map of rank `k` by selecting `k` independent output bits and using them as input coordinates. When `k ≤ 39`, take four times the PR 49 bound to obtain `3(7k−4d) ≤ k+32 ≤ 71`; integrality gives `7k−4d ≤ 23`.

For `k > 39`, the new bound on low-rank readers supplies a reader of rank `r ≥ 6`. If `2k ≤ d+1`, the claimed global inequality already holds. Otherwise [PR 23](https://github.com/MuncleUscles/keccak-proving/pull/23) gives `r+2k ≤ 2d+1`, so `r ≤ d−1` and its shortening lemma applies. At width `d−r` it retains `s ≥ k−⌊(r+1)/2⌋` independent bits. By induction `7s ≤ 4(d−r)+23`. For even `r ≥ 6` and odd `r ≥ 7`, `7⌊(r+1)/2⌋ ≤ 4r`; substitution proves the stated bound. At 64 channels the contradiction at width 106 is `448 > 447`.

## Reproduce the finite checks

The Python block checks the factor dichotomy for all 63 nonzero coefficient words, all 245 nonzero field functionals at the eleven large places, and the integer endpoints. The unbounded argument is the dimension and induction proof above, not the integer loop. This counts coefficients for ordinary unreduced multiplication over GF(2), not extension-field multiplications, runtime, circuit ANDs or gas. [PR 34](https://github.com/MuncleUscles/keccak-proving/pull/34) constructs width 116 for 64 channels.

```python
def mul(a,b):
    c = 0
    while b:
        if b & 1: c ^= a
        a <<= 1
        b >>= 1
    return c

def rem(a,g):
    while a and a.bit_length() >= g.bit_length():
        a ^= g << (a.bit_length()-g.bit_length())
    return a

def rank(rows):
    pivots = {}
    for v in rows:
        while v:
            j = v.bit_length()
            if j not in pivots:
                pivots[j] = v
                break
            v ^= pivots[j]
    return len(pivots)

L = mul(mul(mul(6,6),6),7)
L2 = mul(L,L)
places = [p for p in range(8,64) if all(rem(p,q) for q in range(2,1 << ((p.bit_length()-1)//2+1)))]
assert [sum(p.bit_length()==e+1 for p in places) for e in (3,4,5)] == [2,3,6]
for g in range(1,64):
    ps = [p for p in places if not rem(g,p)]
    assert (not ps and rem(L2,g)==0) or (len(ps)==1 and rem(mul(L2,ps[0]),g)==0)
checks = 0
for p in places:
    e = p.bit_length()-1
    for mask in range(1,1 << e):
        rows = [sum(((rem(1 << (i+j),p) & mask).bit_count()%2) << j for j in range(e)) for i in range(e)]
        assert rank(rows)==e
        checks += 1
assert checks == 2*7+3*15+6*31
cap = 11+sum(p.bit_length()//2 for p in places)
assert cap==39
assert max(7*k-4*((5*k-8+2)//3) for k in range(1,cap+1))==23
assert all(7*((r+1)//2)<=4*r for r in range(6,1024))
assert [(7*k-23+3)//4 for k in (64,128)]==[107,219]
print(len(places), 'places;', checks, 'pairings; rank-five capacity',cap,'; width bounds 107, 219')
```

## Formal proof and verification boundary

The full [Lean bundle at the immutable formal revision](https://github.com/kimpers/keccak-proving/blob/b0b8ab5f0a4dcd381e2453a77ee8b115afef8ce1/research/artifacts/mixed-place-reader-bound.json) selects `MixedWidth.width` and contains `RankFive.capacity`. SHA-256: `8bdf1a1e9c53bbd56bc9eed46c68a6d4213457f5cda54fa42a13de9273cf1c65`. All six serialized kernels accepted its candidate export locally (125,194,079 bytes; SHA-256 `9affe76afb27d5de0e4a7b27666b7c516a6a7f2978428364bf8956a1e1e2cd29`). The [hosted verification run](https://github.com/MuncleUscles/keccak-proving/actions/runs/47551270221) exhausted the shared 1,100-second limit during `leanchecker-paranoid`; it did **not** certify the full submission. The argument and executable finite checks above stand on their own as research-note evidence.
