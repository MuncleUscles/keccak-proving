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

#288 excludes collisions outside this subfield under its hypotheses. The executable count in the subfield is 43,808. The normalized evaluator has the same exceptional set when the denominator is nonzero, as established for the deployed weights by #271. The count concerns the existence of a colliding pair at a given challenge.

Lean verifies the elimination test, evaluation preservation under binary polynomial remainder, and collision equivalence for an evaluator that vanishes on shifted copies of the modulus and separates low-degree residues. Lean also checks the class tallies through degree 8 and the first 128 degree-16 candidates.

The exact-count theorem still requires the full degree-16 tally and a proof that the class partition covers the deployed verifier's subfield with the stated fiber sizes. The final statement must apply that count using the credited outside-subfield and normalization theorems.
