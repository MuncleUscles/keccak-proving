# Square-Ideal Obstruction for Silent Prime-Power Places in `pr-34` Linked CRT

## Summary

`pr-74` (`high-degree-frontier-relaxation`) showed that if silent prime-power places of degree $n \ge 11$ in `pr-34`'s `LinkedAssembly.works` framework attain the generic `pr-49`/`pr-37` arity cap `cap_s(n) = min(floor((3(n-1)+8)/5), floor((2(n-1)+3)/3))`, then the resource-relaxed minimum width drops below `2k - 12` (e.g., to `46` at `k = 32` and `94` at `k = 64`), isolating high-degree silent prime powers as a decisive open frontier.

This note proves an **unconditional algebraic upper bound** for every silent prime-power place `R = GF(2^d)[t]/(t^e)` (`n = d*e`, `delta = 0`, words in `ker(lambda)` of dimension `n - 1`) by combining `pr-68`'s Annihilator Lemma with the valuation-ideal structure of `R`:

1. **Irreducible moduli (`e = 1`, `R = GF(2^n)`):** Every nonzero word `c_1` is invertible in the field `GF(2^n)`, so multiplication by `c_1` is injective and `rank(W) >= a - 1`. Combined with `rank(W) <= n - a`, every silent place over an irreducible modulus satisfies **`a <= floor((n + 1) / 2)`**. In particular, for the unique degree-11 prime power (`11^1`), `a <= 6 < 7 = cap_s(11)` — unconditionally refuting `Silent (7, 11)` for all 186 degree-11 irreducibles without search.
2. **Proper prime-power local algebras (`e >= 2`, `R = GF(2^d)[t]/(t^e)`):** By `pr-68`'s Annihilator Lemma (`dim ker(M_c|_{ker(lambda)}) >= 2a - 1 - n`) and `dim ker(M_c|_R) = d * v_t(c)`, every word `c_j` must satisfy `v_t(c_j) >= v_0 := ceil(max(0, 2a - 1 - n) / d)`. Consequently, every diagonal `Phi(j, j) = c_j^2` lies in `(t^{2*v_0})`, forcing **`a <= d * max(0, e - 2 * v_0)`**.
3. **Strict beating of `cap_s(n)` for all `n = 11..14`:** This single algebraic inequality strictly rules out `cap_s(n)` for **every** prime power of degree `11..14` (`11^1 <= 6 < 7`, `2^6 <= 7 < 8`, `{3^4, 4^3, 6^2, 12^1} <= 6 < 8`, `13^1 <= 7 < 8`, `2^7 <= 8 < 9`, `{7^2, 14^1} <= 7 < 9`), and matches the exact published prime-power arities of `pr-52`/`pr-58`/`pr-65` on `15/17` cases for `n = 2..10` (with zero under-bounds across all `17/17`).

Scope: `pr-34`'s `LinkedAssembly.works` (`Silent` `delta = 0` places over `GF(2)[x]/(q^e)`). This does not bound composite silent places with multiple distinct irreducible factors (`>= 2` coprime components) or prove `not PolyRMFE 32 51` in general.

---

## 1. Proof of the Square-Ideal Obstruction

Let `g = q^e` where `q in GF(2)[x]` is monic irreducible of degree `d >= 1` and `e >= 1`, so `n = deg(g) = d * e`. By `pr-58`'s Type Lemma, `R = GF(2)[x]/(q^e)` is isomorphic to `GF(2^d)[t]/(t^e)`. Silent words lie in `ker(lambda)` (`deg <= n - 2`, dimension `n - 1`), and `Phi(s, t) = w_s * w_t mod g` in `R` (`DIM = n`).

By `pr-52`/`pr-58`, words `c_1, ..., c_a in ker(lambda)` form a valid silent place iff their Frobenius diagonals `Phi(j, j) = c_j^2` are linearly independent modulo `W = span{Phi(s, t) : s < t}`. In particular:
1. `rank(W) <= n - a`, and
2. `c_1^2, ..., c_a^2` must be linearly independent in `R` (a necessary condition even before quotienting by `W`).

**Case 1 (`e = 1`, field `R = GF(2^n)`):**
Since `c_1 != 0` and `R` is a field, the map `x -> c_1 * x` is injective on `R`. Because `c_2, ..., c_a` are linearly independent, `{c_1 * c_2, ..., c_1 * c_a}` is a set of `a - 1` linearly independent elements inside `W`. Hence `a - 1 <= rank(W) <= n - a`, giving `2a <= n + 1`, i.e., `a <= floor((n + 1) / 2)`.

**Case 2 (`e >= 2`, local algebra `R = GF(2^d)[t]/(t^e)`):**
By `pr-68`'s Annihilator Lemma (Section 1 of `center-search-10-11`), for each `j in {1, ..., a}`, the linear map `M_{c_j}(w) = c_j * w` restricted to `span{c_i : i != j} subset ker(lambda)` maps an `(a - 1)`-dimensional space into `W` (`rank W <= n - a`), so:
`dim ker(M_{c_j}|_{ker(lambda)}) >= (a - 1) - (n - a) = 2a - 1 - n`.

On the full ring `R = GF(2^d)[t]/(t^e)`, every nonzero element `c` can be written uniquely as `c = t^v * u` for `v = v_t(c) in {0, ..., e - 1}` and a unit `u`. Thus `c * w = 0` in `R` iff `t^{e - v} | w`, so `dim_{GF(2)} ker(M_c|_R) = d * v_t(c)`. Since `ker(M_{c_j}|_{ker(lambda)}) subset ker(M_{c_j}|_R)`:
`d * v_t(c_j) >= max(0, 2a - 1 - n)  =>  v_t(c_j) >= ceil(max(0, 2a - 1 - n) / d) =: v_0`.

Hence every `c_j` belongs to the ideal `(t^{v_0}) subset R`, so every diagonal `Phi(j, j) = c_j^2` belongs to `(t^{2 * v_0})`. Because the `a` diagonals `c_1^2, ..., c_a^2` must be linearly independent in `R`:
`a <= dim_{GF(2)} (t^{2 * v_0}) = d * max(0, e - 2 * v_0)`. QED.

---

## 2. Verification Against `n = 2..10` and New Bounds for `n = 11..14`

```python
import math

def cap_s(n):
    return min((3 * (n - 1) + 8) // 5, (2 * (n - 1) + 3) // 3)

def max_arity_pp(d, e):
    n = d * e
    if e == 1:
        return min(cap_s(n), (n + 1) // 2)
    for a in range(cap_s(n), 0, -1):
        req_ker = max(0, 2 * a - 1 - n)
        v0 = math.ceil(req_ker / d) if req_ker > 0 else 0
        if a <= d * max(0, e - 2 * v0):
            return a
    return 0

# Validation against exact pr-52/pr-58/pr-65 prime-power silent arities (n=2..10):
known = [
    (2,1,1),(3,1,2),(2,2,2),(4,1,2),(5,1,3),(2,3,3),(3,2,3),(6,1,3),
    (7,1,4),(2,4,4),(4,2,4),(8,1,4),(3,3,5),(9,1,4),(2,5,5),(5,2,5),(10,1,5)
]
assert all(k_ar <= max_arity_pp(d, e) for d, e, k_ar in known)

# New bounds for n=11..14:
for n in range(11, 15):
    for d in range(2, n + 1):
        if n % d == 0:
            e = n // d
            b = max_arity_pp(d, e)
            assert b < cap_s(n)
            print(f"n={n} ({d}^{e}): cap_s={cap_s(n)} -> bound={b}")
```

### Results Table (`n = 11..14`)

| Degree `n` | Prime Power `d^e` | Generic Cap `cap_s(n)` | Square-Ideal Bound | Ratio `n / bound` |
|---|---|---|---|---|
| 11 | `11^1` (all 186 irreds) | 7 | **6** | 1.833 |
| 12 | `2^6` | 8 | **7** | 1.714 |
| 12 | `3^4`, `4^3`, `6^2`, `12^1` | 8 | **6** | 2.000 |
| 13 | `13^1` | 8 | **7** | 1.857 |
| 14 | `2^7` | 9 | **8** | 1.750 |
| 14 | `7^2`, `14^1` | 9 | **7** | 2.000 |

Across `n = 11..34`, no prime power achieves `n / bound < 1.636` (the minimum is `3^6` at `18 / 11 = 1.636`), strictly worse than `pr-34`'s `1.50` rate blocks `(3,2)` and `(6,4)`.

---

## 3. Limitations

- This note bounds **prime-power** silent places `GF(2)[x]/(q^e)` in `pr-34`'s `LinkedAssembly.works` (`Silent`, `delta = 0`) framework.
- Composite silent places with two or more distinct irreducible factors (e.g., `2.9` or `3.8` at `n = 11`) are not prime powers and are outside this theorem's scope.
- This is a mathematical research note, not a Lean 4 formalization, and does not prove `not PolyRMFE 32 51` in general.
