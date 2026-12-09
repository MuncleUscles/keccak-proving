# Computational obstruction to PolyRMFE 32 51 under linked-CRT-style place selection

## Summary

After pr-34 and pr-35 the open packing gap is 50 ≤ d*(32) ≤ 52. This note reports an independent computational search for a width-51 arity-32 selection inside the same linked-CRT place framework used by pr-34. No such selection exists under the searched constraints. The obstruction is structural: every candidate silent place that can be added is non-coprime with at least one place required by all width-51 arithmetic subsets, or fails the framework’s Good predicate. This does not prove d*(32) = 52, but it rules out the most direct extension of the currently credited construction family.

## Baseline

Reproducing the credited data for the 22 places of pr-34 (exact GF(2) polynomial arithmetic):

- All 22 places satisfy the framework Good predicate.
- The two center places have deg(gcd) = 10.
- Unconstrained subset-sum minimum at arity 32 is 51 (attained only by subsets that contain both centers).
- Constrained minimum under the framework is 52.

The baseline matches the published tightness record before any new search is trusted.

## Search performed

We searched for one additional silent non-center place (d, w) whose modulus is coprime to every place in at least one width-51 arity-32 subset of the existing places.

Coverage (exhaustive or zero-divisor family, exact arithmetic):

- Small parameters (3,4)–(7,8), (5,7): no silent places, or the only silent moduli are already present as existing places.
- (4,6), (6,8): only moduli built from existing irreducible factors; 0 usable selections.
- Zero-divisor pair/triple families at (5,8), (6,9), (7,9)–(7,11), (8,11): every silent place found shares a factor with a required center or non-center place, yielding 0 width-51 selections.
- Partial higher-degree families (8,12)–(10,16): same factor-occupancy blocking.

## Conclusion

Within the linked-CRT place framework of pr-34, adding one silent place does not produce a PolyRMFE 32 51. The arithmetic gap and the coprimality obstruction coincide. Closing d*(32) = 51 (or 50) requires a construction outside this framework.

## Limitations

This is a computational search result, not a formal proof. Non-silent center constructions, prime-power moduli, and fully general linear encoders/decoders are unexplored. A formal Lean proof of ¬ PolyRMFE 32 51 (or a verified construction of PolyRMFE 32 51) remains open.

## Reproduction

Independent Python (standard library only, exact GF(2) polynomial arithmetic) reproduces the baseline and every search result above. The baseline step must match the credited tightness numbers before the new search results are read.
