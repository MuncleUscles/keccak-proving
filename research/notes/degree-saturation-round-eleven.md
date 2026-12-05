# Algebraic degree saturates at round 11: the degree-doubling freshness argument covers 10 of 24 Keccak rounds

## Claim

Work in Cost Model A of the credited specification bundle: straight-line `XOR`-`AND`
programs over `ZMod 2` on the 1,600-bit Keccak state `F_2^1600`, where affine
combinations (`XOR`, `NOT`, constants) are free and every gate multiplies two
affine combinations of inputs and earlier gates. Write `deg_r` for the maximum
algebraic degree (in the ANF over the 1,600 input variables) of the 1,600 signals
after `r` complete `Keccak-f[1600]` rounds. Then

1. **Round bound.** For every `r >= 0`, `deg_r <= min(2^r, 1600)`; combining with
   (2) gives `deg_r <= min(2^r, 1599)` for every `r >= 1`.
2. **Permutation bound.** `keccakF` is a bijection of `F_2^1600`, so every one of
   its 1,600 coordinate functions has algebraic degree at most `1599`. The same
   holds for every `round rc` and for every `r`-round truncation.
3. **Saturation index.** Since `2^10 = 1024 <= 1599 < 2048 = 2^11`, the two bounds
   coincide only through round `10`; from round `11` on the degree bound is frozen
   at `1599` and no longer grows.

Consequently the "degree doubles every round, so each round's `chi` products are
fresh monomials" separation argument — the one used to argue that no `AND` gate of
a Keccak round can be reused by a later round — is available for rounds `1`–`10`
only. Rounds `11`–`24`, i.e. **14 of the 24 rounds**, lie outside its reach. Any
lower bound for those rounds must come from a rank or finite-Difference
certificate, not from degree bookkeeping.

## Why the numbers 10 and 11

| `r` | `2^r` | `min(2^r, 1599)` | degree argument informative? |
| --- | --- | --- | --- |
| 9 | 512 | 512 | yes |
| 10 | 1024 | 1024 | yes |
| 11 | 2048 | 1599 | **no** — truncation begins |
| 12 | 4096 | 1599 | no |
| 24 | 16,777,216 | 1599 | no |

`2^10 = 1024 <= 1599` and `2^11 = 2048 > 1599`: the first round whose predicted
degree exceeds the permutation ceiling is round `11`. This is exact arithmetic, not
an estimate.

## Proof of (1): round degree bound

Induction on `r`. For `r = 0` the input bits have degree `1 = 2^0`. A round is
`iota . chi . pi . rho . theta` with `theta`, `rho`, `pi` `GF(2)`-linear and `iota`
an additive constant, so those three steps map a signal of degree `<= d` to a signal
of degree `<= d`. The `chi` step is

```
y_i = x_i + (1 + x_{i+1}) * x_{i+2}
```

so each `chi` output is an affine combination of one input bit and one product of
two input signals of degree `<= d`; that product has degree `<= min(2d, 1600)`, and
`x^2 = x` forbids any exponent above `1`. Taking maxima gives
`deg_{r+1} <= min(2 * deg_r, 1600)`, and `2^r` doubles until it hits the ceiling.
∎

## Proof of (2): the ceiling is 1599, not 1600

Let `f : F_2^n -> F_2^n` be a bijection and `f_i` its `i`-th coordinate. The Möbius
coefficient of the top monomial `M = x_1 * ... * x_n` in the ANF of `f_i` is the
`XOR` of all `2^n` values of `f_i`:

```
a_[n] = sum_{x in F_2^n} f_i(x)   (mod 2).
```

Because `f` is a bijection, exactly `2^{n-1}` inputs `x` satisfy `f_i(x) = 1`, so
`a_[n] = 2^{n-1} mod 2 = 0` for `n >= 2`. Hence `deg f_i <= n - 1`. With `n = 1600`
every coordinate of `keccakF` has degree `<= 1599`. The argument uses only
bijectivity, so it applies to each round (each `round rc` is a permutation: `chi` is
involutive of order four, the other steps are invertible affine maps) and to every
`r`-round truncation, all of which are bijections. ∎

## Why this matters for the 24-round ladder

The track's ladder currently sits at `1,606 <= MC(keccakF)` (pr-44), `38,400` exact
for the full-trace interface (pr-109 / pr-110), and `1,600` exact per round
(pr-13). The *justification* that cross-round gate sharing is impossible has been
stated in degree terms: "a `chi` `AND` in round `r+1` computes a product of exact
degree `2^{r+1}` that equals no earlier `AND` and no `XOR`-combination of earlier
`AND`s, so no cross-round sharing is possible". Lemma (1)+(2) shows the premise
`deg = 2^{r+1}` is false for `r+1 >= 11`: `2^{r+1} > 1599`, and no Boolean function
of 1,600 variables has that degree. From round `11` onward the round-`r` signals and
the round-`r` gate outputs live in the *same* degree band `<= 1599`, so a degree
comparison can no longer certify that a gate output is new. A collision would have
to be excluded by a linear-algebra fact about the actual polynomial, which is exactly
what a rank certificate supplies and what degree bookkeeping cannot.

Two consequences, stated conservatively:

- **No credited number changes.** pr-13's `1,600` per round is a quadratic-rank
  dimension count inside one round; pr-109/pr-110's `38,400` is a `40,000 x 40,000`
  rank certificate over an explicit trace; pr-44's `1,606` is a difference/rank
  argument. None of them uses the saturated degree claim, so their statements stand.
- **The 38,400 lower bound for the final-state-only interface cannot be reached by
  degree counting.** Expressed as functions on `F_2^1600`, all 1,600 outputs of
  `keccakF` have degree `<= 1599`, and the span of functions of degree `<= 1599` has
  codimension `1` (only the point-indicator `x_1 * ... * x_1600` is excluded). So
  the degree filtration of the output space carries essentially no information, and
  any argument that the final-state interface still costs `38,400` must expose
  intermediate states or use a different invariant.

## Reproduction

```python
# Degree bookkeeping. Pure Python 3, standard library only.
N = 1600                      # Keccak-f[1600] state bits / variables
ceiling = N - 1               # permutation degree bound, Lemma 2
print("ceiling deg =", ceiling)
sat = 0
while 2 ** sat <= ceiling:
    sat += 1
print("first saturated round =", sat, "| 2^%d = %d > %d" % (sat, 2 ** sat, ceiling))
for r in range(0, 25):
    print(r, 2 ** r, min(2 ** r, ceiling), "informative" if 2 ** r <= ceiling else "saturated")
# Chi row shape check: 25 lanes x 64 bits = 1600 chi outputs, each a sum of one
# input bit and one product of two signals.
print("signals per round =", 25 * 64)
print("rounds outside the degree argument =", 24 - sat + 1)
```

The script prints `first saturated round = 11`, `2^11 = 2048 > 1599`, and
`rounds outside the degree argument = 14`.

## What this note does not do

It does not prove `¬ MCLe keccakF 38399`, does not improve any lower bound, and does
not show that cross-round sharing *is* possible at high rounds — only that the degree
argument does not exclude it there. The exact degree profile `deg_r` for `r >= 11`
(and whether it reaches `1599`) is left open; only the ceiling is proved.
