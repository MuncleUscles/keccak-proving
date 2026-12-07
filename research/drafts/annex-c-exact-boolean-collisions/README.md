# Annex C exact Boolean collision count

Pins: [leanVM encoder](https://github.com/leanEthereum/leanVM/blob/d3228718029c792de015f75f469624ba2ac8f080/formal/Statement/Verifier/Keccak.lean#L33-L37) and [Keccak #288](https://github.com/MuncleUscles/keccak-proving/pull/288).

Run: python annex_c_collision_count.py --cross-check

Degree | Irreducibles | Collision classes | Challenges
---|---:|---:|---:
1 | 2 | 2 | 2
2 | 1 | 1 | 2
4 | 3 | 3 | 12
8 | 30 | 30 | 240
16 | 4080 | 2722 | 43552

#288 excludes collisions outside this subfield under its hypotheses. The count in the subfield is 43,808. The normalized evaluator has the same exceptional set when the denominator is nonzero, as established for the deployed weights by #271. These claims concern existence of a colliding pair for a given challenge, with no implied bound for an arbitrary larger verifier transcript.

Formal proof obligations before submission:
- Connect the reduction modulo a minimal polynomial to evaluation of the actual binary masks.
- Certify the irreducible classes and the executable rank test in Lean.
- Use the credited outside-subfield and normalization theorems to transfer the exact count to the native claim.