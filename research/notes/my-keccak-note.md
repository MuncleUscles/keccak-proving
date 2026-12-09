# Diagnostic: Limits of sequential single-k RMFE packing for Keccak channels

## Claim
Sequential single-integer constructions of GF(2)-linear reverse multiplication-friendly embeddings (PolyRMFE k d) for small k (k < 30) do not improve the known sharp bounds for the Ethereum-relevant pack sizes k=32 and k=64. After pr-34 and pr-35, the interesting frontier is the remaining gap 50 ≤ d*(32) ≤ 52. Isolated steps at small k are rejected under the anti-splitting rule.

## Why it matters
This note documents that further single-k micro-farming below k=30 is out of scope and will be rejected. It directs future work toward either:
- a general infinite-family lower bound, or
- a concrete improvement on the open interval for d*(32).

## Prior art examined
- pr-7: (32,53) construction
- pr-34: 2k-12 construction for 30 ≤ k ≤ 64
- pr-35: unrestricted lower bound ¬PolyRMFE 32 49
- Official anti-micro-farming rule in README

## Limitations
This is a diagnostic note only. It does not prove a new bound. It does not claim that d*(32) cannot be improved. It only records that the sequential single-k strategy is no longer viable for credit.
