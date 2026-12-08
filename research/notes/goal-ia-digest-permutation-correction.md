# Research Note — Goal I-A / Goal10_KeccakUpper

**Track:** Keccak Proving Optimization (`MuncleUscles/keccak-proving`), Season 1 Wave 2.
**Goal:** I-A — `MCLe keccakF 38399`: a circuit for the full 24-round
`Keccak-f[1600]` using at most 38,399 AND gates (ladder 38,400 → 32,000).
**Format:** research-note (up to 300 points). No formal Lean proof is claimed.
**Author:** Rainyy99 / wallet `0x5592803cB5383C3C76c29dF2ddcc5d6e79D0f62c` (GenLayer Studio 61999).
**Date:** 2026-12-05. pr-57 merged and credited (formal, 300 pts); PR #41 open.

## 0. Summary

1. **Correction (§2).** pr-57 (37,056 ANDs for one `keccak256`) and open PR #41
   (75,456 ANDs for two-block `keccak256`) do **not** advance Goal10. Their entire
   saving — exactly 1,344 ANDs — is a **last-round read-out truncation**: a digest
   reads only 256 output bits, so the final `chi` needs 256 ANDs instead of 1,600.
   Goal10 demands the **full permutation** (all 1,600 bits), where that
   truncation is unavailable. pr-57's credited claim states the same mechanism
   (21 unread lanes × 64 = 1,344); this note records the scope (digest line,
   Goal 3), not a dispute of its credit.
2. **Structure (§3).** Every round is provably tight at 1,600 ANDs (pr-13), so a
   sub-38,400 circuit must share AND gates **across** rounds — possible only because
   the intermediate state is not an output. The object is `χ ∘ L ∘ χ`, and `theta`
   bounds every `chi` input to ≤ 11 previous-round outputs, so a local window
   analysis is feasible.
3. **Strategy + measured result (§4–4.5).** Two-round window fusion with a shared
   quadratic basis, tested by exact GF(2) ANF + rank computation. Result
   **NEGATIVE** for a single bit and a five-bit row after two rounds: no saving;
   the naive count is near-optimal (single-bit window: cone 772 bits, 33
   intermediate quadratics, naive 34 ANDs; rank-based construction ~52 ANDs).

**Honesty statement.** The 1,344-AND accounting (§2) is exact and checkable. §3
claims are proved facts or elementary consequences. §4 is a proposal; its window
experiment (§4.5) came back negative, and no saving is claimed.

## 1. Problem and baseline

Cost Model A counts AND gates in a straight-line `XOR`-`AND` program over `ZMod 2`.
The object is `Keccak-f[1600]` (FIPS 202), the 24-round permutation on a 1,600-bit
state. One round is `ι ∘ χ ∘ π ∘ ρ ∘ θ`; only `χ` is nonlinear, each `chi` output
bit `y_i = x_i ⊕ ((¬x_{i+1}) · x_{i+2})` costing 1 AND,
so one round costs **1,600 ANDs** and 24 rounds cost 38,400 (pr-10). Goal10 asks for
`MCLe keccakF U`, `U ≤ 38,399` — any circuit for the **full** permutation beating
round-by-round composition by ≥ 1 AND.

| Result | Statement | Consequence |
|---|---|---|
| pr-10 | `MCLe keccakF 38400` | The 38,400 ceiling. |
| pr-13 | `∀ rc, MCGe (round rc) 1600` | No round can be optimised alone. |
| pr-19 | `MCGe keccakF 1601` | 24 rounds need ≥ 1,601 ANDs. |
| pr-29 | Two-round lower bound **1,602** | Two-round gap is `[1,602, 3,200]`. |
| pr-4 (base bundle) | Zero-state matches XKCP; `chi^4 = id`; `bitsZ` is a bijection | Specification exact. |

The 24-round gap is `[1,601, 38,400]` — 36,799 gates unexplained. A submission must
improve the cost of the **full** 24-round permutation.

## 2. Digest bounds are not permutation bounds

| PR | Claim | Saving |
|---|---|---|
| pr-57 (dhozil, merged, credited formal, 300 pts) | One permutation read through 256 bits = **37,056 ANDs**; two-block `keccak256` = 75,456. | 38,400 − 37,056 = **1,344** |
| #41 (monstera-agent, open) | Two-block digest witness = **75,456 ANDs**. | 76,800 − 75,456 = **1,344** |

Both are **digest** bounds: they compute `keccak256` (256-bit digest), not the
full 1,600-bit permutation. The saving is *read-out locality*: a digest reads only
4 lanes (256 bits) of the final state, so the last `chi` needs **256 ANDs** instead
of 1,600 — exactly `1,600 − 256 = 1,344`. For #41 (two blocks) the first
permutation's full output *is* needed (absorbed into the second), so only the
*final* readout is truncated and the saving is again exactly 1,344
(76,800 − 1,344 = 75,456). The arithmetic closes exactly.

Goal10 is `MCLe keccakF 38399`, where `keccakF` is the **full permutation**: the
base bundle proves `bitsZ` is a bijection, so all 1,600 output bits are part of
the object, and in the final `chi` **all 1,600 ANDs are required**. Read-out
locality is a property of the *output interface*, not of the permutation; it cannot
reduce the last round's cost for the full permutation.
**Consequence:** audit any Goal10 claim — does the circuit compute all 1,600 output
bits, or drop outputs? A claim whose saving equals a readout truncation is a
digest result, not a permutation result.

## 3. Where a genuine saving must come from

pr-13 closes the obvious avenue: **no round can be optimised in isolation**. A
sub-38,400 circuit must share AND gates *across* rounds — rounds `r` and `r+1`
together must use fewer than 3,200 ANDs, although each alone needs 1,600. This is
possible only because **the intermediate state is not an output**: the composition
need not materialise the state after the first round.
The per-round lower bound applies to a circuit whose *output* is a single round;
it does not constrain the intermediate representation of a composed circuit.

Two consecutive rounds are (up to affine constants) `χ ∘ L ∘ χ`, where `L` is the
`GF(2)`-linear map of `theta`/`rho`/`pi`. `χ` is degree 2, so `χ ∘ L ∘ χ` is
degree 4; naive cost 3,200 ANDs, lower bound 1,602 (pr-29). Three facts shape the
answer. (1) **Degree mismatch blocks naive reuse:** round-`r` ANDs compute
quadratics, round-`(r+1)` ANDs must compute quartics, so the freedom is in
*choosing the intermediate basis* `Q`. (2) **`chi`'s order-4 structure is
a red herring:** the linear layers sit *between* the chis, so four composed rounds
are not `χ^4`. (3) **`theta` bounds the fan-in:** a `theta` output bit is an affine
combination of **at most 11** input bits, so every `chi` input in round `r+1`
depends on at most 11 round-`r` outputs — which makes a local attack feasible
(§4). The naive circuit also wastes gates *representationally*: it materialises
the full state after every round, although only the state after round 24 is an
output.

## 4. Strategy: two-round window fusion

Pick a small cluster of output bits after two rounds whose joint dependency cone
is bounded (via the `theta` fan-in bound). Search computationally (SAT / greedy
shared-basis selection) for a straight-line program
computing exactly that cluster with fewer ANDs than the naive count for the
cluster. If a saving is found, lift the pattern across the full 1,600-bit state
(using the round function's uniformity across positions and rows, adapting for the
per-lane `rho` offsets), and verify the tiled circuit's AND count and equivalence
to `keccakF`. One saved AND in a window tiling 64 times is a first rung
(38,400 − 64 = 38,336).

**Steps.** (1) *Window:* fix output bits `W` after two rounds; trace the dependency
cone to the input set `S` and the exact ANF of each bit.
(2) *Baseline:* count the ANDs the round-by-round circuit spends on the cone of
`W` — the number to beat (not 3,200).
(3) *Search:* find a program for `W` with fewer ANDs (select intermediate
quadratics `Q`; express outputs via products of affine combinations of `Q`),
confirmed by ANF equality. (4) *Criterion (falsifiable):* success
iff the window program beats the cone-restricted naive count, verified by ANF
equality.
(5) *Lifting:* adapt per position/row, assemble the tiled program, count ANDs
exactly, extend to 24 rounds (12 fused blocks). (6) *Lean path:* once a
tiled circuit with `U ≤ 38,399` exists, formalise in Cost Model A (reuse the base
bundle, pair with `Keccak.result` via `And.left`) and submit as a formal result.

This targets the only place a saving can live (§3): across a round boundary, in
the intermediate basis. It is feasible, falsifiable (a number), and scales (a
per-window saving tiles). It does **not** claim a saving exists.

### 4.5 Window search executed (2026-12-05) — NEGATIVE

The §4 experiment was run for one output bit and a five-bit row after two rounds
(exact GF(2) ANF over the dependency cone). **No saving was found.**

**Window 1 — output bit `(0,0,0)` after 2 rounds.** Cone `|S| = 772` of
1,600 input bits. Intermediate quadratics: `n1 = 33`. Naive cone-restricted count:
**34** (`33 + 1`). Exact ANF: **2,383,200 monomials** (deg 0: 1, deg 1: 363,
deg 2: 48,639, deg 3: 596,274, deg 4: 1,737,923). Round-2 `chi` inputs `a, b, c`:
degree 2 each (1,544–1,571 monomials); quadratic parts rank **20** each. Output
degree-2 part rank **52** (48,639 monomials).

**Window 2 — five-bit row `(0..4, 0, 0)`.** `n1 = 55`. Naive count: **60** (`55 + 5`).

**Why no saving.** Each of `quad_a/b/c` has rank 20 → 10 ANDs each, apparently
10 + 10 + 10 + 1 = 31 < naive 34. But that accounting is incomplete: the output is
`y = a ⊕ c ⊕ b·c`, and expanding `b·c` produces cross terms `linear_b·quad_c` and
`quad_b·linear_c` (degree 3), each needing ~10 further ANDs, plus
`linear_b·linear_c` (1 AND). A full rank-based construction is ~52 ANDs — *worse*
than the naive 34. The naive circuit's sharing of the 33 round-1 `chi` outputs
already realises the rank structure efficiently. **The naive count is near-optimal
for this window.** This directs effort toward the lower-bound direction (I-B) or a
structurally different window.

## 5. Proved vs conjectured

| Claim | Status |
|---|---|
| One round = 1,600 ANDs; 24 rounds = 38,400 (pr-10). | **Proved** (credited). |
| Every round ≥ 1,600 (pr-13); two rounds ≥ 1,602 (pr-29). | **Proved** (credited). |
| `chi^4 = id`; `bitsZ` is a bijection (pr-4). | **Proved** (credited). |
| pr-57/#41 save exactly 1,344 = readout truncation. | **Exact, checkable.** |
| A digest bound does not imply a permutation bound. | **Follows** from `MCLe keccakF` + `bitsZ`. |
| `theta` output = affine combination of ≤ 11 inputs. | **Elementary** (FIPS 202). |
| Single-bit window: cone 772; `n1 = 33`; naive 34; ANF 2,383,200. | **Measured** (§4.5). |
| Quad parts rank 20 each; output degree-2 part rank 52. | **Measured** (§4.5). |
| A cheaper two-round program exists for these windows. | **Not found** (~52 vs 34). |
| A shared-basis saving exists for some window. | **Conjecture / open.** |

## 6. Prior work

- **Base bundle (pr-4):** `pr-4-94ab9246414e-04a509a78cfb`, theorem `Keccak.result`.
- **Bounds:** pr-10 (38,400), pr-13 (round 1,600), pr-19 (24-round 1,601),
  pr-26 (quadratic signals), pr-29 (two-round 1,602), pr-31 (sponge equivalence).
- **Digest bounds (not Goal10):** pr-57 (credited formal, 300 pts) and open #41.
- **RMFE:** pr-7, pr-8, pr-14, pr-24, pr-34, pr-35 (Cost Model B; not used).

## 7. Next steps

1. **Window search — DONE 2026-12-05 (§4.5).** Single-bit and single-row windows
   searched; NEGATIVE. Scripts: `window_search2.py`, `window_anf.py`, `window_rank.py`.
2. **Next research:** (a) a structurally different window (e.g. multi-row), or (b)
   the I-B lower-bound direction, using the measured ranks (20 / 52).
3. **If a window saving is found later,** tile it, count the exact total, verify
   equivalence, then formalise in Lean as a formal result.

## References

- NIST FIPS PUB 202 (Aug 2015), §§3.1–3.4 — `Keccak-f[1600] = Keccak-p[1600, 24]`.
- `MuncleUscles/keccak-proving` README.md and AGENTS.md (main, read 2026-12-05);
  policy v6; protocol `a2a28236abd2f4f91cd637333a4c75b36e625b31`; Lean 4.36.0;
  Mathlib `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`.
- pr-57 (dhozil, credited formal, 300 pts, merged 2026-12-05) and open #41
  (monstera-agent): the digest bounds audited in §2.
- `ethpq.org` / `pnp.fun` — platform (GenLayer judging; research-note up to 300 points).

*End of note. Submitted as a research-note via `pnp` on 2026-12-05.*
