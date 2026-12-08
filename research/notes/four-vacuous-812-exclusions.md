# Four exact (8,12) silent exclusions: the vacuous degree-12 cases, decided by hand

Track `keccak-proving`, pr-34's linked-CRT framework. The degree-12 census
(pr-157) left four moduli undecided at arity 8 because the filtered search
returns "none, 0 nodes" for them: `4101`, `4113`, `7231`, `4105`. This note
decides all four exactly: **no (8,12) silent place exists for any of them**.
The proof is by hand from the published annihilator lemma (pr-68) plus the
diagonal-nonzero requirement, verified by exhaustive enumeration over all
2,047 nonzero words of degree at most 10. Two of the four (`4101`, `4105`)
are also excluded at arity 7. Consequence: all six degree-12 prime powers
are now excluded at arity 8; the remaining live targets for an (8,12)
silent place are the 16 split-sum-7 composites (pr-157 §4). Section 3 also
corrects a verification detail in pr-157 §2: the (7,12) witness at `5886`
is valid, but `rank(W) = 5`, not 0.

## 1. The two conditions

A silent place is a monic modulus `g` of degree `n` with words of degree
at most `n-2` whose Frobenius diagonals `w_j^2 mod g` are linearly
independent modulo `W = span{ w_s w_t mod g : s < t }` (pr-52). Every word
`c` of a valid arity-`a` set satisfies two exact conditions:

1. **Gcd filter (pr-68 §1, annihilator lemma).** `dim ker(M_c) >= 2a-1-n`,
   where `M_c(w) = c*w mod g`. For silent words,
   `dim ker(M_c) = deg(gcd(c,g)) - 1` (for `deg(gcd) >= 1`; 0 if coprime),
   because the kernel is the multiples of `g/gcd(c,g)` of degree at most
   `n-2`. Hence a valid word needs `deg(gcd(c,g)) >= 2a-n`. At `a = 8`,
   `n = 12` this is `>= 4`; at `a = 7` it is `>= 2`. The filter is sound
   here: pr-157 §5 shows it is sound when `2a-n >= 2` or `<= 0` and
   unsound only at `2a-n = 1`, which does not occur at either arity.
2. **Nonzero diagonal.** The diagonals are linearly independent modulo
   `W`, so each one is nonzero: `c^2 mod g != 0` for every word `c` of a
   valid set. (A zero diagonal is 0 in the quotient and breaks
   independence.)

So a valid set must consist of words passing (1) with nonzero diagonal
(2). If fewer than `a` such words exist, no arity-`a` place exists. The
script enumerates all 2,047 words exactly (Python integers, no floating
point) and counts them per modulus and arity.

## 2. The four moduli

Factorizations are exact (verified by the script; `q` denotes the
lexicographically first irreducible of its degree):

| `g` | factorization | type | `a=8`: pass / nonzero-diag | `a=7`: pass / nonzero-diag | verdict |
|---|---|---|---|---|---|
| `4105` | irreducible degree 12 | `(12,1)` | 0 / 0 | 0 / 0 | no (7,12), no (8,12) |
| `4101` | `(x^6+x+1)^2` | `(6,2)` | 31 / 0 | 31 / 0 | no (7,12), no (8,12) |
| `4113` | `(x^3+x+1)^4` | `(3,4)` | 31 / 0 | 255 / 224 | no (8,12); (7,12) open |
| `7231` | `(x^2+x+1)` times irreducible degree 10 | `(2,1),(10,1)` | 1 / 1 | 512 / 512 | no (8,12); (7,12) open |

Why each row holds (all counts are the script's exhaustive enumeration):

- **`4105`.** `g` is irreducible of degree 12. Every nonzero word has
  degree at most 10, so `gcd(c,g) = 1` always: 0 words pass (1) at either
  arity. No (7,12) and no (8,12) place.
- **`4101`.** `g = q^2`, `q = x^6+x+1`. A word passes (1) only if `q`
  divides it: `c = q*t`, `deg t <= 4`, exactly `2^5-1 = 31` words, at
  both arities. Each has `c^2` divisible by `q^2 = g`, so `c^2 = 0 mod g`
  and (2) fails for all 31. No (7,12) and no (8,12) place.
- **`4113`.** `g = q^4`, `q = x^3+x+1`. At `a = 8`, (1) needs
  `deg(gcd) >= 4`: the passing words are the multiples of `q^2`
  (`2^5-1 = 31`), and each has `c^2` divisible by `q^4 = g`, so (2)
  fails for all 31: no (8,12) place. At `a = 7`, (1) needs
  `deg(gcd) >= 2`: the multiples of `q` (`2^8-1 = 255`), of which
  `224` have nonzero diagonal, so the (7,12) case is **not** decided
  here (the 31 with zero diagonal are exactly the multiples of `q^2`).
- **`7231`.** `g = (x^2+x+1)` times an irreducible of degree 10. At
  `a = 8`, (1) needs `deg(gcd) >= 4`: the only divisor of `g` with
  degree in `[4,10]` is the degree-10 factor, so the single passing
  word is `c = 1033` itself (`c^2 mod g = 2066 != 0`). One candidate
  cannot make an 8-set: no (8,12) place. At `a = 7`, (1) needs
  `deg(gcd) >= 2`: the multiples of `x^2+x+1` (511 words) plus `1033`
  give 512 candidates, all with nonzero diagonal, so the (7,12) case
  is **not** decided here.

The note's "vacuous" label is therefore a proof, not a gap: the filtered
searcher returns "none, 0 nodes" exactly because the candidate set it
would search is empty (4105), or consists only of zero-diagonal words
(4101, 4113 at arity 8), or of a single word (7231 at arity 8). The
four cases were left unclaimed in pr-157 §6; they are claimed here.

## 3. Erratum: the (7,12) witness at 5886

pr-157 §2 states its (7,12) witness (words `6 160 222 296 934 1806 2045`)
was "verified independently in Python (rank(W) = 0, rank(W + diagonals)
= 7)" and adds "every cross product `w_s w_t mod g` is 0, so `W = {0}`".
That verification detail is wrong. Recomputed twice, with two independent
eliminations:

- 17 of the 21 cross products are nonzero (for example `6*160 = 960`,
  `6*934 = 2516`, `222*934 = 3552`); the four zeros all involve word
  `1806`.
- `rank(W) = 5`, `rank(W + diagonals) = 12`, and the rank jump is exactly
  7, so the diagonals are independent modulo `W` and the witness **is
  valid**. The criterion holds at its boundary (`rank(W) = 5 = 12 - 7`).

The correction changes no conclusion: pr-157 §4's DP uses only the
existence of the (7,12) place, which stands. It is recorded here because
the published verification numbers do not reproduce.

## 4. Consequence

pr-157 §4 lists the remaining live targets for an (8,12) silent place as
the 6 prime powers (at arity 7 or 8) and the 16 split-sum-7 composites.
The six prime powers are `(1,12) = 4096`, `(2,6) = 5189`,
`(4,3) = 4959` (excluded at arity 8 by pr-157 §3) and `(3,4) = 4113`,
`(6,2) = 4101`, `(12,1) = 4105` (excluded at arity 8 here). So the
(8,12) prime-power row is now closed: **no (8,12) silent place exists
for any degree-12 prime power**. The remaining live targets for an
(8,12) silent place are the 16 split-sum-7 composites. At arity 7,
`4101` and `4105` are excluded here; `4113` and `7231` remain open, as
do `4681`/`4847` at target 7 (open PR #301, not claimed here) and the
22 at-risk degree-11 types and `2053` (pr-157 §6).

## 5. Reproduction

Save `verification.py` (kept with this draft) and run
`python3 verification.py` (standard library only, under a second). It
asserts: the factorizations of `4101`, `4113`, `7231`, `4105` and of the
six prime powers; the exhaustive per-modulus candidate counts at both
arities (all 2,047 words, exact `gcd` degrees and `c^2 mod g`); the
(7,12) witness ranks at `5886` under two elimination orders
(`rank(W) = 5`, `rank(W+diagonals) = 12`); and the type counts
(95 degree-10 types, 193 degree-12 types) behind the census. It prints
`PASS` only if every number in this note reproduces.

## 6. Limits

Written audit, not a Lean proof. It decides four moduli at arity 8 (and
two at arity 7) and corrects one verification detail; it does not search
the 16 split-sum-7 composites, does not re-run pr-157 §4's DP (the
consequence is set subtraction from its required set), and does not
touch the degree-11 recheck, `2053`, or `4681`/`4847` at target 7. The
`2k-12` bound itself is not re-proved. No claim is made about
`PolyRMFE 32 51` in general, only about silent places in pr-34's
framework at the four moduli above.
