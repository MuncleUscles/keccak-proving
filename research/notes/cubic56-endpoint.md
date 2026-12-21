# `Cubic 5 6` is satisfiable: the pr-14 five-in-six packing has cubic annihilators

## Result

`PackingReduction.Cubic 5 6` holds. The witness is the explicit `PolyRMFE 5 6` construction already credited in pr-14 (`GapOne.result`); the new observation is that all five output rows admit a nonzero annihilator of degree at most three, so the packing is `Cubic`, not merely `PolyRMFE`.

This matters for the open k=32 descent in PR #63. Its `K32Descent.k32Descent` theorem says that `PolyRMFE 32 51` forces a `Cubic` packing at one of seven endpoints, the first of the six +6 endpoints being `(5,6)`, and its claim states that "ruling out the six +6 Cubic cases ... would prove `¬PolyRMFE 32 51`, i.e. `d*(32)=52`." The first disjunct is true, so the six-endpoint elimination plan cannot start by proving `¬Cubic 5 6`. The descent theorem itself remains valid; what is blocked is the proposed endpoint-elimination route at `(5,6)`.

## Definitions

From pr-23's `PackingReduction`:

```lean
def Short (d : Nat) (u : P) := ∀ j, d ≤ j → u.coeff j = 0
def Additive {A B : Type} [Add A] [Add B] (f : A → B) := ∀ a b, f (a+b) = f a + f b
def Works (k d : Nat) (e : V k → P) (p : P → V k) :=
  Additive e ∧ (∀ u, Short d (e u)) ∧ ∀ u v i, p (e u * e v) i = u i * v i
def Cubic (k d : Nat) := ∃ e p, Works d e p ∧ Additive p ∧
  ∀ i, ∃ g : P, g ≠ 0 ∧ Short 4 g ∧ ∀ q, Short (2*d-4) q → p (g*q) i = 0
```

For `k=5, d=6`, `Short 4` allows degree at most 3 and `Short 8` is degree at most 7.

## Witness data

The pr-14 artifact `research/artifacts/sharp-binary-rmfe-gap-one.json` gives:

- `basis = [29, 22, 58, 10, 20]`, the five 7-bit coefficient vectors of the embedding;
- `column = [11, 2, 18, 10, 18, 26, 26, 10, 2, 18, 14]`, the 5×13 projection matrix (column `n` is a 5-bit mask; bit `i` is output row `i`).

`GapOne.result` proves this is `PolyRMFE 5 6`: the embedding has degree `< 6`, and `GapOne.multiply` proves `projection (embedding u * embedding v) = u * v`. Both maps are linear, hence additive.

For the five output rows, choose the following annihilators `g_i` (integer codes are binary polynomial coefficients, low bit = constant term):

| row `i` | `g_i` code | polynomial |
|---|---|---|
| 0 | 10 (`0b1010`) | `X^3 + X` |
| 1 | 15 (`0b1111`) | `X^3 + X^2 + X + 1` |
| 2 | 7 (`0b111`) | `X^2 + X + 1` |
| 3 | 11 (`0b1011`) | `X^3 + X + 1` |
| 4 | 11 (`0b1011`) | `X^3 + X + 1` |

All are nonzero and `Short 4`. Row 2's annihilator has degree 2, which the Lean definition permits; the comment in pr-23 calls the condition "cubic", but the formal predicate is `Short 4` and nonzero, not degree exactly 3.

For each row `i` and each `k = 0..7`, `projection (g_i * X^k) i = 0`; this is a finite check over eight monomials. Since `projection` is `F`-linear and every `q` with `Short 8 q` is a sum of its eight low monomials, the identity extends to all such `q`:

\[
q=\sum_{k=0}^{7} q_k X^k,\qquad
p(g_i q)=\sum_{k=0}^{7} q_k\,p(g_i X^k)=0.
\]

Thus `Cubic 5 6` holds.

## Reproduction

The following Python 3 script reproduces every finite check directly from the pr-14 data:

```python
basis = [29, 22, 58, 10, 20]
columns = [11, 2, 18, 10, 18, 26, 26, 10, 2, 18, 14]

def mul(a, b):
    r = 0
    for i in range(16):
        if (b >> i) & 1:
            r ^= a << i
    return r

def proj(q, i):
    r = 0
    for n in range(13):
        if (q >> n) & 1:
            r ^= (columns[n] >> i) & 1
    return r

# PolyRMFE 5 6: projection of every basis product is the 5x5 identity.
assert all(proj(mul(basis[i], basis[j]), k) == (1 if i == j == k else 0)
           for i in range(5) for j in range(5) for k in range(5))

ann = [10, 15, 7, 11, 11]
for i, g in enumerate(ann):
    assert 0 < g < 16
    for k in range(8):
        assert proj(mul(g, 1 << k), i) == 0

print("Cubic 5 6 witness verified", basis, columns, ann)
```

Output:

```
Cubic 5 6 witness verified [29, 22, 58, 10, 20] [11, 2, 18, 10, 18, 26, 26, 10, 2, 18, 14] [10, 15, 7, 11, 11]
```

## Prior art and what is new

- pr-14 (`pr-14-69033edbeea3-7fbd822cea83`, bundle `b0bd905b...`) proves the sharp `PolyRMFE 5 6` construction and its optimality; it does not state the `Cubic` annihilator condition.
- pr-23 (`pr-23-63ab5a6e0a98-00cfaa4228a2`, bundle `85b3c2ad...`) defines `Cubic`, `Works`, `Short` and proves the descent/shortening framework.
- pr-49 (`pr-49-d9596e6f68b4-94676f5ceb8d`) proves `5k ≤ 3d+8` and supplies `widthTest`; its certificate does not cover `(5,6)`. PR #63's `K32Descent` uses that gap to list `(5,6)` as the first endpoint to eliminate.
- No record in the native ledger states `Cubic 5 6`; the pr-14 record stops at `PolyRMFE`. This note supplies the missing annihilator certificate and the consequence for the open descent.

## Limitations

This is a research note, not a Lean formalization. The argument is finite data plus linearity; it has been checked by the Python script above but not by the pinned Lean kernel. It establishes only `Cubic 5 6`. It does not rule out the other five +6 endpoints `(7,9)`, `(8,11)`, `(10,14)`, `(11,16)`, `(14,21)`, does not decide `PolyRMFE 32 51`, and therefore makes no claim about `d*(32)=51` versus `52`. It also does not claim that the `K32Descent` theorem is invalid; the theorem is a valid implication, but its first endpoint is satisfiable, so the proposed "rule out all six" route is blocked at `(5,6)`.
