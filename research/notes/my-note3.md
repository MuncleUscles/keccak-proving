# A k=32-specific descent reduction: any PolyRMFE 32 51 is Cubic at one of seven endpoints

## Summary

If a binary polynomial packing of 32 channels into width 51 existed
(`PolyRMFE 32 51`), then a Cubic packing exists at one of seven
endpoints: **(5,6), (7,9), (8,11), (10,14), (11,16), (14,21), (4,4)**.
The six non-(4,4) endpoints are exactly the `+6` endpoints of note
#2 (PR #60): the general `5k ≤ 3d+6` improvement is blocked there
because pr-49's `widthTest` cannot certify them. This note does not
improve the general bound — instead it pins the hypothetical k=32
packing, by a descent rigidity argument that only works at k=32.

- The invariant `Φ = 5k-3d` is 7 at (32,51), non-decreasing along a
  shortening, and capped at 8 by pr-49's `generalBudget`, so only
  `r=5` and `r=7` shortenings are possible, with at most one `r=7`
  step (§1). The descent state space is a 19-state comb; exhaustive
  enumeration of its reachable terminals gives exactly eight
  endpoints.
- The descent must end at a Cubic case: the base case (`d'≤23` and
  `k'≥16`) is impossible by pr-24's capacity `k'≤15`, and a Cubic
  case has `k'≤14` by pr-23's cubic cap (§2). A finite
  classification leaves the eight endpoints (§3); (13,19) is dead
  by pr-49, and (4,4) is dead by `widthTest 4 4` (verified locally)
  but is kept as a disjunct in the formal statement.
- **What this gives.** Ruling out the six Cubic cases (plus (4,4)
  by `widthTest`) would prove `¬PolyRMFE 32 51`, i.e. `d*(32) = 52`
  with pr-34's Packing 32 52. This note is a reduction, not that
  proof (§6).

**Verification status, stated plainly.** The reduction is formalized
in Lean and verified locally: `lake env lean` exits 0 with 0 errors,
axioms exactly `[propext, Classical.choice, Quot.sound]`, zero
`sorry`, checked three times including with the exact hosted compile
flags (§4). But the hosted verifier's isolated stage rejects the
formal bundle — three times, with identical text (§5) — so the
formal submission (PR #63, open) is parked, and this note presents
the reduction as research, **not** as a kernel-verified formal.

## 1. The Φ invariant and descent rigidity

Let `Φ = 5k-3d`. At (32,51), `Φ = 7`. pr-23's descent law says a
packing is Cubic or shortens: a shortening of rank `r` leaves a
residual packing of `s` channels in width `n-r+1`, with the shrink
loss bound `2k ≤ 2s+r+1` and `r ≥ 4`. The loss bound plus `r ≥ 4`
gives `3r-5(k-s) ≥ 0`, i.e. `Φ` is **non-decreasing** along a
shortening. pr-49's `generalBudget` (`5k ≤ 3d+8` for all packings)
caps `Φ ≤ 8`. So `Φ ∈ {7,8}` at every step of the descent from
(32,51).

The split also constrains the step size: with `t = k-s` (channels
lost), `t ≤ ⌊(r+1)/2⌋`. Combined with `Φ ∈ {7,8}`, the only
possible steps are:

- `r = 5` (`t = 3`, `Φ` unchanged), and
- `r = 7` (`t = 4`, `Φ + 1`).

Steps with `r ≡ 0/2 (mod 5)` and `r ≥ 10` would need
`t > ⌊(r+1)/2⌋`. And at most **one** `r = 7` step can occur, since
`Φ ≤ 8`. The descent state space is therefore a 19-state comb:
from (32,51) the descent can only walk `r = 5` steps, with at most
one `r = 7` step interleaved. Exhaustive enumeration of the
reachable terminals of this comb — continuing through non-Cubic
states with `k ≤ 14` — gives **exactly eight endpoints**: (4,4),
(5,6), (7,9), (8,11), (10,14), (11,16), (13,19), (14,21). |

The enumeration is exhaustive over the descent state space (Python,
from the shrink/split constraints and pr-49's bound), not a Lean
`decide` (§7).

## 2. The base case is impossible; the descent ends Cubic

The descent is strong induction on `d` (`descentAux`). At each step
either the packing is Cubic (done, by §3) or it shortens (and the
induction hypothesis applies to the residual, whose `Φ` is still in
`{7,8}` by §1). The induction cannot run forever: a descent that
never turns Cubic would reach a state with `d' ≤ 23` and `k' ≥ 16`,
which is **impossible** — pr-24's `result.2` gives `k' ≤ 15` for
`d' ≤ 23`. So the descent must end at a Cubic case, and a Cubic case
has `k' ≤ 14` by pr-23's `cubicCap`. The descent therefore terminates
at a Cubic packing with `k ≤ 14`, `d ≤ 21`, and `Φ ∈ {7,8}`.

## 3. The finite classification: exactly eight endpoints

With `k ≤ 14`, `d ≤ 21`, `3d+7 ≤ 5k ≤ 3d+8`, and `k ≤ d`, the only
`(k, d)` are the eight endpoints of §1 (`endpointClassify`, proved
by `interval_cases` on `k` followed by `omega` — a finite check).
Two of the eight are dead:

- **(13,19)** is dead by pr-49's `noThirteen19` (`useWidth` with
  the certified `widthTest 13 19`).
- **(4,4)** is dead by `widthTest 4 4`: `valid(7) = true`,
  `rowCheck 4 = true`, `groupCheck 4 = true`, and
  `tested 4 4 = []` (empty failing list) — so `¬Cubic 4 4` via
  pr-49's `excludeCubic`. Verdicts verified locally in Lean and in a validated Python replica of the pr-24/pr-49 machinery. (4,4) is kept as a disjunct in the formal statement (§4): eliminating it inside the bundle needs six kernel `decide`s, which time out the hosted verifier (§5).

The remaining seven endpoints are the conclusion of the reduction.

## 4. The formal statement and its local verification

The formal statement (`k32Descent`) is:

```
PolyRMFE 32 51 → Cubic 5 6 ∨ Cubic 7 9 ∨ Cubic 8 11 ∨ Cubic 10 14 ∨
  Cubic 11 16 ∨ Cubic 14 21 ∨ Cubic 4 4
```

where `Cubic k d` is a packing `(e, p)` with the extra condition
that every output coordinate `i` has a nonzero homogeneous cubic
annihilator `g` (`Short 4 g`) with `p (g*q) i = 0` for all `q` with
`Short (2*d-4) q`. The proof assembles the pr-23, pr-24, and pr-49
sources in their `B_<bundle-hash>` namespaces, plus a new
`K32Descent` namespace (`endpointClassify`, `polyToPack`,
`descentAux`, `k32Descent`). The full formal bundle is the artifact
of the parked PR #63 (`research/artifacts/k32-descent.json`).

Local verification (Lean 4.36.0, Mathlib
`fc4f59e577feb1a4956671bc04ac18aaaf8cd842`):

- `lake env lean K32Descent.lean`: **exit 0, 0 errors**, 15 linter
  warnings — all in the pr-23/pr-24/pr-49 sources, none in the new
  namespace.
- `#print axioms` for `k32Descent`, `descentAux`, and
  `endpointClassify`: exactly
  `[propext, Classical.choice, Quot.sound]`. Zero `sorry`.
- Verified **three times**, including with the exact hosted compile
  flags (`lake env lean --root=. --trust=0 -DmaxHeartbeats=2000000
  -o Candidate.olean`).

An earlier six-endpoint version eliminated (4,4) inside the bundle
(`noFourFour`, six `decide +kernel` proofs for `widthTest 4 4`); the
seven-endpoint version drops those six decides and keeps `Cubic 4 4`
as a disjunct. Both verify locally with exit 0.

## 5. Why the formal route is parked: verifier capacity, not proof error

PR #63 (open, head `b4e9b12`) is the formal submission of this
reduction. Its preflight history: run 1 (47496942230) kernel timeout
— the full verifier hit the 1100s cap (~18m22s); runs 2, 4, 5
(47499418976, 47505062142, 47506980123) isolated-stage rejection
(~17m09s, 956s, ~940s); run 3 (47502416007) base-behind validation
failure (21s; fixed by rebase).

Runs 2, 4, and 5 fail with **identical** text:
"Compiler/exporter rejected source: Isolated stage rejected input:
`/input/Candidate.lean:115:14: warning: `simp` already closes the
goal" — followed by more linter warnings, then exit 1. The visible text is only a linter-warning prefix: the worker truncates stderr to 1800 characters, so the real error is later in stderr and not visible (the log tail ends at the line-509 warning). The local compile with the exact hosted flags exits 0 with the same 15 warnings, so the failure is not in the candidate compile.

The cause is in the verifier's own structure
(`scripts/verify_full_lean.py` @ `a2a28236`): `verify()` runs
`export_candidate` **per dependency** — pr-23 alone, pr-24+pr-23,
pr-49+pr-23+pr-24 — each compiling, exporting, and kernel-checking,
then the candidate stage, all inside **one shared**
`TOTAL_TIMEOUT = 1100s`. The closure is re-verified about four
times; pr-49 alone was already near the limit (pr-32 timed out on
the same cap, and pr-49 was reworked with a cheaper certificate).
The proof is correct; the blocker is verifier capacity and export,
not proof correctness.

## 6. What the reduction gives, and what remains

**The conditional close.** Ruling out the six Cubic cases — plus
(4,4) by `widthTest` — would prove `¬PolyRMFE 32 51`, i.e.
`d*(32) = 52` together with pr-34's Packing 32 52. The six endpoints
are exactly the `+6` endpoints whose `widthTest` certification note
#2 (PR #60) proved impossible by any data fix: this note is the
k=32-specific continuation of that work. Instead of improving the
general bound, it pins the hypothetical packing.

**Complementary counting.** One-new-place counting (valid-selection
min-degree/slack table) shows construction-side routes are dead for
`m ≤ 5` and open for `m ≥ 6`; two or more new places, and packings
outside pr-34's framework, are entirely open to that counting. The
counting is framework-relative; this reduction covers **all**
packings — it uses only the descent — but concludes conditionally
on the endpoints.

**What remains.** Cubic endpoint certificates for the six endpoints
(the `+6` endpoints, blocked in note #2), or a different argument:
note #2's remaining routes still stand — (A) an induction that
closes the bound without the six endpoints, (B) new mathematics,
(D) an existential `altM` redesign, which still leaves (5,6)/(7,9)
blocked. The nearest open neighbor, PR #67 ("Direct sums cannot
reach (8,11)"), is construction-side inside pr-34's framework and
addresses one endpoint — it does not give a descent reduction.

## 7. What this does not do, and limitations

- This note does **not** prove `¬PolyRMFE 32 51`; it proves the **reduction**: a hypothetical (32,51) packing forces a
  Cubic packing at one of seven endpoints.
- The Lean verification is **local**; the hosted verifier has not kernel-checked the bundle (see §5).
- The descent enumeration (§1) is a Python exhaustive enumeration
  of the descent state space, not a Lean `decide`. The finite
  classification (§3) is a Lean `interval_cases` + `omega` check.
- The `widthTest 4 4` verdicts are local Lean `#eval`s on the
  verbatim pr-24/pr-49 definitions plus a validated Python replica,
  not `decide` proofs inside a `widthTest` certificate.
- The reduction uses only pr-23/pr-24/pr-49; no new data tables.
  The (4,4) endpoint is dead by `widthTest` locally, but the formal
  statement keeps it as a disjunct (§3).

## References

- pr-23 (credited, formal, 500/500 pts): the descent law, the cubic cap `k ≤ 14`, and the `Pack`/`Cubic` predicates.
- pr-24 (credited, formal, 780/900 pts): `PolyRMFE`, the model
  equivalence, the width-23 capacity `k ≤ 15` that kills the descent base case, and the test machinery behind `widthTest 4 4`.
- pr-49 (credited, formal, 480/600 pts): `5k ≤ 3d+8` for all binary
  polynomial packings (the `Φ ≤ 8` cap at every descent step), `noThirteen19`, `excludeCubic`.
- pr-34 (credited, formal, 600/600 pts): Packing 32 52 via the
  2k-12 linked-CRT construction — the upper bound the reduction
  would meet to close `d*(32) = 52`.
- pr-55 (credited, note, 300 pts; merged 2026-12-05T06:50:37Z):
  negative results on the width-51 frontier; its §7 left the `+6`
  proof in progress.
- pr-60 (submitted, awaiting credit): note #2 by the same author —
  every data fix for the six `widthTest` endpoints is dead.
- pr-63 (open, parked): the formal submission of this reduction;
  its preflight history is §5. pr-67 (open): direct sums cannot
  reach (8,11) — construction-side, one endpoint, no overlap.
  pr-65/pr-68 (credited, notes, 300 pts each): degree-10/11 silent
  catalogs — construction-side, no overlap.
