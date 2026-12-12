# Exact interactive sumcheck soundness with weighted challenges

This is a soundness component for ladder 4 (packed Keccak-f[1600] GKR). A challenge sampler that maps a fixed number of random bits into a field can assign different probabilities to different elements. The degree bound alone then gives a root count, while the relevant error is the probability mass of roots compatible with the Boolean sumcheck consistency check.

## Round bound

Fix a field F, a degree cap d, and a challenge distribution μ on F with finite support S. The round polynomial is committed before the verifier samples from μ. If the incoming claim differs from the honest claim by a nonzero Δ, then the difference polynomial e between the supplied and honest round polynomials has degree at most d and satisfies e(0)+e(1)=Δ. The outgoing discrepancy is e(r) for challenge r.

For R contained in S, let P_R(X) be the monic product of X−a for a in R. Call R admissible exactly when neither of the following exclusions applies:

- |R| exceeds d, or R contains both 0 and 1.
- |R| equals d and P_R(0)+P_R(1)=0.

The exact worst-case probability of turning a nonzero discrepancy into zero in this round is α = max μ(R) over admissible R, with the maximum of an empty collection taken as zero. To see the upper bound, take the roots in S of any feasible e. Their product divides e. If their number equals d, e is a nonzero scalar multiple of that product, and the consistency check requires that its sum at 0 and 1 be nonzero.

For the reverse inequality, if |R|=d, scale P_R by Δ divided by its sum at 0 and 1. If |R|<d, pick b in {0,1} outside R and multiply P_R by the linear polynomial equal to 1 at b and 0 at the other Boolean endpoint. Its sum at the endpoints is P_R(b), which is nonzero, so it can be scaled to Δ. Any extra roots can only increase the mass. If no R is admissible, every round message inconsistent with the honest claim fails the degree or sum check. This also covers cap zero in characteristic two.

For example, over F₅ with d=2, assign weights (4,4,1,1,0)/10 to 0 through 4. The two individually heaviest points have total mass 8/10, but they are the Boolean endpoints, so they cannot both be roots. The maximum admissible mass is 5/10, achieved by {0,2}. A bound formed from the two heaviest atoms misses this constraint.

## Composition

Use fixed round distributions μ_i and caps d_i, and draw a fresh challenge from each distribution after its message. Assume the honest round polynomials meet the caps and the terminal check evaluates the true polynomial exactly. From a wrong initial sum, acceptance requires the discrepancy to become zero in at least one round. Conditional on any history with a live nonzero discrepancy, the probability of making it zero that round is at most α_i. Early rejection only reduces acceptance. Accordingly the exact worst-case false-acceptance probability is

```text
1 - product(1 - α_i, i = 1..m).
```

For sharpness, the round construction attains α_i for every nonzero Δ, and once the discrepancy is zero the honest continuation passes. If a remaining round cannot encode a nonzero discrepancy, it rejects on that branch, with α_i=0. For uniform full-field sampling of size Q with 1 ≤ d_i < Q, one can choose d_i roots including 0 and excluding 1. Then α_i=d_i/Q and the product specializes to the usual sum-of-degrees bound with the overlap terms retained. For uniform draws in KoalaBear⁵, Q=(2³¹−2²⁴+1)⁵. A target of at least 128 bits of interactive soundness can be audited using the supplied degree schedule and actual sampler masses before any other GKR error terms are added.

## Reproduction

Run this small-field check. It enumerates every polynomial through degree two over F₅ and compares the exact maximum for every incoming discrepancy with the admissible-set formula. It then enumerates the two-round challenge pairs independently of the product formula.

```python
from itertools import combinations, product

p, d = 5, 2
weights = (4, 4, 1, 1, 0)
support = [x for x, weight in enumerate(weights) if weight]
admissible = [
    roots
    for size in range(d + 1)
    for roots in combinations(support, size)
    if not (0 in roots and 1 in roots)
    and (size < d or (
        (roots[0] * roots[1] +
         (1 - roots[0]) * (1 - roots[1])) % p != 0
    ))
]
bound = max(sum(weights[x] for x in roots) for roots in admissible)
for delta in range(1, p):
    feasible = (
        (a, b, c) for a, b, c in product(range(p), repeat=3)
        if (2*a + b + c) % p == delta
    )
    maximum = max(
        sum(w for x, w in enumerate(weights) if (a+b*x+c*x*x) % p == 0)
        for a, b, c in feasible
    )
    assert maximum == bound == 5
two_round = sum(
    weights[x] * weights[y]
    for x, y in product(range(p), repeat=2)
    if x in (0, 2) or y in (0, 2)
)
assert two_round == 75 == 100 - (10 - bound)**2
print("All nonzero discrepancies and the two-round product passed")
```

## Provenance and scope

[PR #88](https://github.com/MuncleUscles/keccak-proving/pull/88) treats the number of evaluation agreements for a single uniform challenge. The consistency-constrained weighted root criterion and exact adaptive composition above address a different question. The interactive protocol and its usual degree-based upper bound are described in [Thaler, §4.1](https://people.cs.georgetown.edu/jthaler/ProofsArgsAndZK.pdf#page=37). The calculation assumes fixed, independent interactive draws, checked degree caps, and an exact terminal evaluation. An instantiated Keccak GKR circuit and a Fiat–Shamir analysis require additional work.
