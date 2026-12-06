# Tight Padded-Batch Overhead Bounds and Optimal Power-of-Two Partitioning for 24-Round Keccak-f[1600] Proving

## 1. Problem Setup and Formal Definitions

We analyze committed-word memory and proof-instance overhead for proving $n \ge 1$ real Keccak-f[1600] permutations under the power-of-two batch padding model specified in `README.md` (with minimum padded batch size $B_{\min} = 512 = 2^9$ and depth parameter $d \mid 24$).

### 1.1 Parameters and State Accounting
- **Real batch size:** $n \in \mathbb{Z}_{\ge 1}$.
- **Minimum batch size:** $B_{\min} = 512 = 2^9$.
- **Single-batch padding operator:**
  $$P(n) := \max\!\left(512,\; 2^{\lceil \log_2 n \rceil}\right).$$
  Equivalently, $P(n) = 512$ for $1 \le n \le 512$, and for $n > 512$, writing $n = 2^k + r$ with unique integers $k \ge 9$ and $1 \le r \le 2^k$, we have $P(n) = 2^{k+1}$.
- **Round depth divisor:** $d \in \mathcal{D}_{24} := \{1, 2, 3, 4, 6, 8, 12, 24\}$, so the 24 rounds of Keccak-f[1600] are partitioned into $L(d) = 24 / d$ committed round checkpoints (layers).
- **Per-instance committed word count:** Each Keccak-f[1600] state consists of $25$ lanes of $64$ bits ($1600$ bits $= 50$ machine words of $32$ bits, or $25$ words of $64$ bits). Let $w_{\text{state}} > 0$ denote the committed words per full Keccak-f[1600] state layer, $w_{\text{aux}}(d) \ge 0$ denote per-checkpoint auxiliary witness words (e.g., $\chi$/$\theta$ intermediates), and $w_{\text{io}} \ge 0$ denote input/output boundary words. Then the committed words per padded permutation instance at depth $d$ are:
  $$W(d) := w_{\text{io}} + \frac{24}{d}\left(w_{\text{state}} + w_{\text{aux}}(d)\right) > 0.$$
  In particular, for a pure state-checkpoint model with $32$-bit words ($w_{\text{state}} = 50$, $w_{\text{aux}} = 0$, $w_{\text{io}} = 50$), $W(d) = 50(1 + 24/d)$, ranging from $W(24) = 100$ words to $W(1) = 1250$ words per padded instance.
- **Total committed words for a single padded batch:**
  $$T_{\text{single}}(n, d) := P(n) \cdot W(d), \qquad \text{and per real permutation: } \bar{T}_{\text{single}}(n, d) := \frac{P(n)}{n} \cdot W(d).$$

### 1.2 Machine-Size Precondition
Let $w_{\text{arch}} \in \{32, 64\}$ be the target pointer/index bit-width (`usize`), and let $M_{\max}$ be the maximum addressable committed-word budget. Computing $P(n)$ without `usize` overflow and allocating the witness buffer requires:
1. $n \le 2^{w_{\text{arch}} - 1}$ (so $2^{\lceil \log_2 n \rceil} \le 2^{w_{\text{arch}} - 1} < 2^{w_{\text{arch}}}$ does not wrap).
2. $P(n) \cdot W(d) \le M_{\max}$, which is equivalent to $n \le 2^{\lfloor \log_2(M_{\max} / W(d)) \rfloor}$ whenever $M_{\max} \ge 512 \cdot W(d)$.

---

## 2. Theorem 1: Tight Upper and Lower Bounds for a Single Padded Batch

**Theorem 1 (Exact Single-Batch Overhead Bounds).**
For every $d \in \mathcal{D}_{24}$ and every $n \ge 1$ satisfying the machine-size precondition:

1. **Sub-minimum regime ($1 \le n \le 512$):**
   $$\bar{T}_{\text{single}}(n, d) = \frac{512}{n} \cdot W(d),$$
   which satisfies the tight bounds
   $$W(d) \le \bar{T}_{\text{single}}(n, d) \le 512 \cdot W(d),$$
   attaining the lower bound uniquely at $n = 512$ and the upper bound uniquely at $n = 1$.

2. **Power-of-two scaling regime ($n > 512$):**
   Write $n = 2^k + r$ with $k \ge 9$ and $1 \le r \le 2^k$. Then:
   $$W(d) \le \bar{T}_{\text{single}}(n, d) \le \left(2 - \frac{2}{2^k + 1}\right) W(d) < 2 \cdot W(d).$$
   - The lower bound $W(d)$ is attained if and only if $r = 2^k$ (i.e., $n = 2^{k+1}$ is an exact power of two).
   - The upper bound $\left(2 - \frac{2}{2^k + 1}\right) W(d)$ is attained if and only if $r = 1$ (i.e., $n = 2^k + 1$, a single-element overflow past a power of two).
   - As $k \to \infty$, $\sup_{n > 512} \frac{P(n)}{n} = 2$.

### Proof of Theorem 1
For $1 \le n \le 512$, $2^{\lceil \log_2 n \rceil} \le 512$, hence $P(n) = 512$ and $\bar{T}_{\text{single}}(n, d) = \frac{512}{n} W(d)$. Monotonicity in $n$ gives the exact endpoints at $n = 512$ and $n = 1$.

For $n > 512$, there exist unique integers $k \ge 9$ and $1 \le r \le 2^k$ such that $n = 2^k + r$. Since $2^k < n \le 2^{k+1}$, we have $\lceil \log_2 n \rceil = k + 1$ and $2^{k+1} \ge 1024 > 512$, so $P(n) = 2^{k+1}$. Therefore:
$$\frac{P(n)}{n} = \frac{2^{k+1}}{2^k + r}.$$
Since $r \mapsto \frac{2^{k+1}}{2^k + r}$ is strictly decreasing on $[1, 2^k]$:
- At $r = 2^k$: $\frac{2^{k+1}}{2^k + 2^k} = 1$.
- At $r = 1$: $\frac{2^{k+1}}{2^k + 1} = \frac{2(2^k + 1) - 2}{2^k + 1} = 2 - \frac{2}{2^k + 1} < 2$.
Multiplying by $W(d) > 0$ yields the claimed tight bounds. $\blacksquare$

---

## 3. Theorem 2: Optimal Partitioning into Power-of-Two Batches and Crossover

Suppose we may partition $n \ge 1$ real permutations into $m \ge 1$ separate proofs with allowed padded batch sizes $B_1, \dots, B_m \in \mathcal{B} := \{2^j : j \ge 9\}$ such that $\sum_{i=1}^m B_i \ge n$.

Let $C_{\text{proof}} \ge 0$ denote the fixed cost (in equivalent committed words) of each additional proof instance (e.g., GKR transcript, verifier recursion, or aggregation overhead). The total cost of a partition $(B_1, \dots, B_m)$ is:
$$\text{Cost}(B_1, \dots, B_m) := W(d) \sum_{i=1}^m B_i + (m - 1) C_{\text{proof}},$$
measured relative to the single-proof baseline $T_{\text{single}}(n, d) = W(d) P(n)$.

### 3.1 Lemma (Minimum Total Padded Instances)
**Lemma 1.** For every $n \ge 1$, the minimum total padded capacity over all valid partitions $\sum_{i=1}^m B_i \ge n$ with $B_i \in \mathcal{B}$ is:
$$S_{\min}(n) := \min \sum_{i=1}^m B_i = 512 \cdot \left\lceil \frac{n}{512} \right\rceil.$$
Moreover, among all partitions achieving $S_{\min}(n)$, the unique partition minimizing the number of proofs $m$ is given by the binary representation of $q := \lceil n / 512 \rceil$:
$$q = \sum_{i=1}^{m^*} 2^{e_i} \quad (0 \le e_1 < e_2 < \dots < e_{m^*}), \qquad B_i^* = 512 \cdot 2^{e_i} = 2^{e_i + 9},$$
which uses exactly $m^*(n) = \operatorname{popcount}(\lceil n / 512 \rceil)$ proofs.

**Proof.** Every $B_i \in \mathcal{B}$ is an integer multiple of $512$, so $\sum_{i=1}^m B_i$ is a multiple of $512$ that is at least $n$. The smallest such multiple is $512 \lceil n / 512 \rceil = 512 q$. For any partition with sum $512 q$, dividing by $512$ expresses $q$ as a sum of $m$ powers of two. By uniqueness of the binary representation and carry consolidation ($2^e + 2^e = 2^{e+1}$), any two equal powers can be merged to strictly reduce $m$ without changing the sum; hence the minimum number of terms is uniquely $\operatorname{popcount}(q)$. $\blacksquare$

### 3.2 Theorem 2 (Exact Partitioning Crossover)
**Theorem 2 (Single Batch vs. Multi-Batch Crossover).**
A partition $(B_1, \dots, B_m)$ with $m \ge 2$ strictly beats a single padded batch $P(n)$ if and only if:
$$\left(P(n) - \sum_{i=1}^m B_i\right) W(d) > (m - 1) C_{\text{proof}}.$$
In particular, for $n = 2^k + r$ with $k \ge 9$ and $1 \le r \le 2^k$:

1. **Zero-overhead optimal savings ($C_{\text{proof}} = 0$):**
   The optimal partition $(B_1^*, \dots, B_{m^*}^*)$ saves exactly
   $$\Delta_{\max}(n) = 2^{k+1} - 512 \left\lceil \frac{2^k + r}{512} \right\rceil$$
   padded instances, achieving total committed words $512 \lceil n / 512 \rceil W(d) \le (n + 511) W(d)$ and reducing worst-case per-permutation overhead from $< 2 W(d)$ down to $\le \left(1 + \frac{511}{n}\right) W(d)$.

2. **Exact 2-batch crossover ($m = 2$):**
   Splitting $n = 2^k + r$ into two batches $(2^k, P(r))$ saves $\Delta_2(n) = 2^k - P(r)$ padded instances. This 2-batch split is strictly better than a single batch if and only if:
   $$r \le 2^{k-1} \quad \text{and} \quad \left(2^k - P(r)\right) W(d) > C_{\text{proof}}.$$
   Since $P(r) = 512$ for $1 \le r \le 512$, the maximum 2-batch savings for a given $k \ge 10$ is $(2^k - 512) W(d)$, so a 2-batch split can beat a single batch for at least one $n \in (2^k, 2^{k+1}]$ if and only if:
   $$\frac{C_{\text{proof}}}{W(d)} < 2^k - 512.$$

**Proof.** Comparing $\text{Cost}(B_1, \dots, B_m) < T_{\text{single}}(n, d)$ directly yields $(P(n) - \sum B_i) W(d) > (m - 1) C_{\text{proof}}$. For $m = 2$ with $B_1 = 2^k$ and $B_2 = P(r)$, we have $P(n) - (B_1 + B_2) = 2^{k+1} - 2^k - P(r) = 2^k - P(r)$. If $r > 2^{k-1}$, then $P(r) = 2^k$, giving zero savings. If $r \le 2^{k-1}$, then $P(r) \le 2^{k-1}$ (for $k \ge 10$), and the maximum savings over $r \ge 1$ occurs when $P(r)$ is minimized, namely $P(r) = 512$ for $1 \le r \le 512$, yielding $\Delta_2(n) = 2^k - 512$. $\blacksquare$

---

## 4. Concrete 24-Round Keccak-f[1600] Accounting Examples

Using the pure 32-bit state-checkpoint baseline $W(d) = 50(1 + 24/d)$ words per padded instance:

| Depth $d$ | Layers $24/d$ | $W(d)$ (32-bit words) | $n=513$ single $P(n)/n$ | $n=1025$ single $P(n)/n$ | $n=1025$ 2-batch $(1024, 512)$ savings |
|---:|---:|---:|---:|---:|---:|
| 1 | 24 | 1250 | 1.9961 | 1.9980 | $512 \times 1250 = 640{,}000$ words |
| 2 | 12 | 650 | 1.9961 | 1.9980 | $512 \times 650 = 332{,}800$ words |
| 4 | 6 | 350 | 1.9961 | 1.9980 | $512 \times 350 = 179{,}200$ words |
| 6 | 4 | 250 | 1.9961 | 1.9980 | $512 \times 250 = 128{,}000$ words |
| 8 | 3 | 200 | 1.9961 | 1.9980 | $512 \times 200 = 102{,}400$ words |
| 12 | 2 | 150 | 1.9961 | 1.9980 | $512 \times 150 = 76{,}800$ words |
| 24 | 1 | 100 | 1.9961 | 1.9980 | $512 \times 100 = 51{,}200$ words |

For $n = 2049$ ($k = 11, r = 1$):
- Single batch: $P(2049) = 4096$ instances ($99.90\%$ padding waste).
- 2-batch split $(2048, 512)$: $2560$ instances, saving $1536$ padded instances ($1{,}920{,}000$ words at $d = 1$, or $153{,}600$ words at $d = 24$), beating a single batch whenever $C_{\text{proof}} < 1536 \cdot W(d)$.
