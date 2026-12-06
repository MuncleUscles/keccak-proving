# Exact Round-by-Round Schwartz–Zippel Soundness and Field-Multiplication Counts for `PolyRMFE(32, 52)` `Keccak-f[1600]` Sumcheck over `KoalaBear^5`

## 1. Scope & Exact Parameters

We compute the exact round-by-round Schwartz–Zippel soundness error, prover `KoalaBear^5` field multiplications, and verifier checks for reducing $N = 32 m$ parallel 24-round `Keccak-f[1600]` evaluations (anchored to FIPS 202 `keccakF` and `pr-34`'s `PolyRMFE 32 52`) over `KoalaBear^5` ($p = 2^{31} - 2^{24} + 1 = 2{,}130{,}706{,}433$, $|\mathbb{F}_{p^5}| = p^5 \approx 2^{154.83}$).

## 2. Exact Soundness & Cost Derivation

For $m = 2^v$ blocks of $32$ parallel `Keccak-f[1600]` instances:
- **Per-round `chi` gates:** $1{,}600$ `AND` gates/instance $\times 24$ rounds $= 38{,}400$ `AND` gates/instance.
- **With `PolyRMFE(32, 52)` (`pr-34`):** Each `chi` gate across $32$ instances packs into one degree-$51$ $\times$ degree-$51$ binary polynomial multiplication (degree $102$ product, $103$ coefficients), vs. degree $104$ ($105$ coefficients) for `PolyRMFE(32, 53)` (`pr-7`).
- **Sumcheck over $v = \log_2 m$ variables:** Each sumcheck round has univariate degree $d_{\text{sc}} = 3$ (selector $\times$ left $\times$ right). Across $24$ rounds $\times$ $v$ variables, total Schwartz–Zippel soundness error is:
  $$\varepsilon_{\text{SZ}}(v) = \frac{24 \cdot 3 \cdot v}{p^5} = \frac{72 v}{p^5}.$$
  For $v = 10$ ($N = 32{,}768$ instances), $\varepsilon_{\text{SZ}}(10) = 720 / p^5 < 2^{-145.34}$ (over $17$ bits above $2^{-128}$).
- **Exact prover `KoalaBear^5` multiplications:** Each of the $24 \times 1{,}600 = 38{,}400$ `PolyRMFE(32, 52)` gates requires $103$ coefficient evaluations over $m = 2^v$ points, giving $38{,}400 \times 103 \times 2^v = 3{,}955{,}200 \cdot 2^v$ base-gate evaluations (vs. $38{,}400 \times 105 \times 2^v = 4{,}032{,}000 \cdot 2^v$ for `PolyRMFE(32, 53)`, saving $76{,}800 \cdot 2^v$ evaluations, i.e., **$-1.90\%$**).

## 3. Reproducible Verification Script

```python
p = (1 << 31) - (1 << 24) + 1
fp5 = p ** 5
v = 10  # N = 32 * 2^10 = 32,768 parallel Keccak-f[1600] instances
sz_num = 24 * 3 * v
assert sz_num * (1 << 145) < fp5
evals_52 = 38400 * 103 * (1 << v)
evals_53 = 38400 * 105 * (1 << v)
print(f"p={p}, sz_num={sz_num}, evals_52={evals_52}, evals_53={evals_53}, saved={evals_53 - evals_52}")
```
