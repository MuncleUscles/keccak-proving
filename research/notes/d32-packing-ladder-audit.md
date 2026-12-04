# d*(32) packing ladder audit — keccak-proving, as of 2026-12-04

## 1. What d*(k) is

`d*(k)` is the least width `d` for which a binary polynomial reverse
multiplication-friendly embedding `PolyRMFE k d` exists: GF(2)-linear maps
`emb : (Fin k -> ZMod 2) -> Polynomial (ZMod 2)` of degree `< d` and
`proj` back, with `proj (emb u * emb v) = u * v` for the unreduced
polynomial product (keccak-proving README, config HEAD `c9c630f`, L42).
It is the cost driver for leanVM's Keccak-GKR prover, which packs 32
parallel Keccak instances into one carry-less polynomial multiplication
(leanVM issue #721, as cited in the provenance of credited pr-7 and
pr-34). The information-theoretic floor is `PolyRMFE k d -> k <= d`
(base bundle, README L91), so `d*(32) >= 32` trivially; the ladder is
about the real optimum, not the trivial floor.

## 2. The ladder: seven credited rungs, all dated 2026-12-04

All claim-comment timestamps below are from the native `pnp show`
records. The whole ladder from 53 down to the 50–52 window was built
in a single day.

| Rung | PR (points) | Claim-comment time (UTC) | Result | Effect on d* |
|---|---|---|---|---|
| Baseline | pr-7 (300/300) | 2026-12-04 00:19 | `PolyRMFE 32 53`: certifies the leanVM #721 construction (all binary irreducibles of degrees 1–5 plus the top coefficient); 1,024 ordered basis products kernel-checked | d*(32) <= 53 |
| Window | pr-20 (480/600) | 2026-12-04 06:11 | 16 channels need >= 21 coefficients even with an arbitrary decoder; `4k <= 3(d+1)` for linear encoders. Positive 16/24 and 15/23 witnesses verified | d*(32) >= 42 (derived below) |
| Shortening | pr-23 (500/500) | 2026-12-04 08:18 | Hankel-reader shortening: any 16/23 packing forces a cubic-reader packing at one of 14 smaller pairs (14/19 … 6/6); cubic-reader packings have at most 14 channels | Method rung, no direct d*(32) bound |
| Refutation | pr-24 (780/900) | 2026-12-04 09:04 | Refutes Goal8_Rmfe16Tight: `¬ PolyRMFE 16 23` for arbitrary GF(2)-linear maps; with pr-20's 16/24 witness, d*(16) = 24 exactly; 15 is the max channel count at width 23 | d*(16) = 24 (settled) |
| Upper bound | pr-34 (600/600) | 2026-12-04 15:48 | `PolyRMFE k (2k-12)` for every 30 <= k <= 64, via a linked block of two finite rational places and three even-degree places | d*(32) <= 52, d*(64) <= 116 |
| Lower bound | pr-35 (480/600) | 2026-12-04 16:27 | `5k <= 3d+10` for arbitrary binary linear encoders/decoders, reusing pr-24's fourteen cubic obstructions and pr-23's shortening | d*(32) >= 50, d*(64) >= 104 |
| Arbitrary decoder | pr-37 (600/600) | 2026-12-04 18:01 | `3k <= 2d+3` even for arbitrary (nonlinear) decoders, by a two-shift (X, X^2) argument; settles the 8-channel minimum at 11 and 7 as the max at width 9 | d*(32) >= 47 (arbitrary decoder) |

## 3. Low-k anchors (from the pnp list, titles only)

Two earlier credited results anchor the bottom of the ladder. pr-8
(600/600) establishes that three binary channels are the sharp
perfect-width limit — zero-overhead (`d = k`) packings exist only for
k <= 3, even with arbitrary product recovery maps. pr-14 (694/800)
determines the sharp one-extra-coefficient threshold, again even for
nonlinear decoders. Their full claims were not re-read for this note;
only their list titles and credited points are cited here.

## 4. Current state

- **`50 <= d*(32) <= 52`** (pr-35 lower bound, pr-34 upper bound; README
  Frontier 1, L18–L19). Three candidates remain: 50, 51, 52.
- **`104 <= d*(64) <= 116`** (pr-35: `5*64 <= 3d+10` gives `d >= 104`;
  pr-34: `PolyRMFE 64 116`). This interval is derived arithmetic from
  the two credited claims, not itself a credited result; the gap at
  k = 64 is 12 wide, against 3 wide at k = 32.
- **Two decoder regimes.** The strongest bound that survives arbitrary
  (nonlinear) decoders is 47 (pr-37). The linear-decoder bound is 50
  (pr-35). The linearity assumption is therefore worth at least 3
  coefficients at k = 32. pr-20's `4k <= 3(d+1)` gives 42 at k = 32
  under arbitrary decoders, strictly weaker than pr-37's 47; the
  two-shift argument superseded it at this k.

## 5. What closes d*(32)

- **Upper rung (README L20):** construct `PolyRMFE 32 51` (d* <= 51)
  or beat `2k-12` at k = 64 (`PolyRMFE 64 d`, d <= 115). Constructing
  `PolyRMFE 32 50` would close d*(32) = 50 outright.
- **Lower rung (README L21):** prove `¬ PolyRMFE 32 51` — that alone
  closes d*(32) = 52. Proving `¬ PolyRMFE 32 50` narrows the window
  to {51, 52} but does **not** close it.
- **Precision flag on README L21.** The line reads "prove
  unconditionally `¬ PolyRMFE 32 50` or `¬ PolyRMFE 32 51` (closing
  d*(32) = 52 completely …)". Read literally, only the 51-refutation
  closes the ladder; the 50-refutation leaves 51 vs 52 open. This is
  a wording imprecision, not a mathematical error — but a future
  submission claiming closure from a 50-refutation alone would be
  over-claiming by one integer.
- **The demonstrated route for a lower rung** is pr-23/pr-24's:
  Hankel shortening to a finite list of smaller cases, then exclusion
  of each. Whether an analogous shortening reaches 32/50 or 32/51 is
  unproved; the cubic-reader classification was specific to the
  16-channel window, and pr-35's own novelty notes it "computes no
  new cubic classification" — it reused pr-24's table. A new lower
  bound needs new obstructions or a new potential, not a re-run of
  the same table.

## 6. Scope rules binding future rungs

- **Anti-micro-farming (README L22):** no single-integer k < 30
  packing PRs one channel count at a time; after pr-37/pr-38,
  small-k results merit credit only as a general infinite family or
  broad parameter range.
- **Discrepancy flagged:** the README cites "pr-37/pr-38", but the
  live `pnp list` fetched 2026-12-04 (total 22 items) contains no
  pr-38 — its IDs are 3, 4, 6, 7, 8, 10, 13, 14, 16, 19, 20, 22, 23,
  24, 26, 27, 29, 31, 34, 35, 37, 42. Either pr-38 is not yet
  indexed or the README cites a PR number that does not exist on
  this ledger as of this writing. Do not treat pr-38 as an established
  contribution until it appears in the list.
- **Stipulated formulas earn 0 (README L16):** any future rung must
  be an unconditional theorem on exact `PolyRMFE` widths, not a gas
  formula or an unproved `keep` wrapper.

## 7. What this note is not

No new theorem, no Lean proof, and no new bound. It is a dated
audit of seven credited formal results, with the derived intervals
in section 3 labelled as arithmetic from credited claims. As of
2026-12-04, 9 of the track's 10 Wave 1 goals are settled and the
d*(32) ladder stands at 50–52; later PRs may change every number
above. leanVM issue #721 is cited only as referenced in the
provenance of credited pr-7 and pr-34; it was not independently
fetched for this note.
