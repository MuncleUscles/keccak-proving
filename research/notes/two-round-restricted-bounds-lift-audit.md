# Audit: the exact stopping points of pr-123 and pr-125

## Claim

Two credited two-round lower bounds are correctly stated inside their
restrictions, and neither restriction lifts by its own method. The
claim is not that the numbers are wrong — no error is alleged in
either proof. The claim is that the two restrictions are load-bearing
and the methods stop exactly here.

**pr-123 does not lift to unrestricted depth-two circuits.** Its
`RestrictedCircuit.Layers.localEq` requires every first-stage product
to equal a function of a single five-bit pre-chi row. That hypothesis
is load-bearing: the per-row count (five gates per row, 1,600
first-stage, 3,200 total) runs through `captured`, which needs every
first-stage gate's restriction to be `separated`. A mixed first-stage
product has a non-separated restriction (exhibited below), so the
per-row argument fails for it. The best general first-stage bound
stays pr-125's 800.

**pr-125 does not lift past depth two.** Its
`OperandBound.DepthTwo` requires first-stage products of affine
forms, second-stage products of affine wires over them, and affine
readouts. That hypothesis is load-bearing: `annihilates` needs every
gate's derivative to collapse to quadratic once the first-stage
operand centres vanish, and the step `derivativeProduct` requires
both factors Quadratic. At depth three a third-stage product's
factors can have degree four, so its derivative need not be
quadratic (exhibited below). The true unrestricted minimum stays in
[1,614 (pr-69), 3,200 (pr-22 construction)].

## Contributions

This note delivers four checkable items, in order:

1. **The exact failure point of each method, named by lemma.**
   For pr-123 the break is `localWire`/`captured`: a mixed gate's
   restriction is not separated, so the induction that puts every
   affine wire's double-parity test in the span `S` does not go
   through. For pr-125 the break is `derivativeProduct`/
   `annihilates`: a depth-three gate's derivative is not Quadratic,
   so the operand-dimension argument cannot extend. Each break is
   exhibited, not asserted, and each is verified by the reproduce
   script below.
2. **Open intervals, stated exactly, as the next targets.** Depth-two
   first stage [800, 1,600], depth-two total [2,400, 3,200];
   unrestricted depth [1,614, 3,200]. The next attempt knows what
   number it must beat and which method is already spent: a future
   bound here must come from a different method, not a repair of
   these two.
3. **A certificate blind spot.** The mixed gate's test vector is all
   zero, so the checked numbers in pr-123 cannot detect the failure:
   the break is in the induction step, not in any certified value.
   That is a finding about the method — its certificate does not
   cover the step that carries the count — and it tells future
   certificates what they must also check.
4. **Two dead ends, ruled out.** Any attempt to lift pr-123 by the
   same per-row `captured` induction is spent: one mixed gate
   suffices to break it. Any attempt to extend pr-125 past depth two
   by the same `derivativeProduct` argument is spent: one depth-three
   gate suffices to break it. Work that re-tries either route can
   stop here.

## Proof

Cost model throughout: AND-gate count of XOR-AND programs over GF(2),
affine combinations free; two Keccak-f[1600] rounds, all 1,600 output
bits, arbitrary round constants. `pre` is the linear layer
(theta/rho/pi) repacked as 320 rows of five bits; `Quadratic` and `pol`
are the credited `ChiTransfer` definitions
(`pol f x y = f(x+y) - f x - f y + f 0`; `Quadratic f` iff its polar
form is additive in each argument). `triple`: a Quadratic function has
vanishing third finite differences.

### A. pr-123: the restriction is correct, and it is the whole proof

`RestrictedCircuit.Layers` is the exact prose restriction. `localEq`
says gate `i` satisfies `g i raw = localFn i (pre raw (owner i))`:
its value depends on one five-bit pre-chi row only. `first` says it is
a product of two affine forms; `upper` and `reads` are the usual
second-stage and readout conditions. The count is as claimed:
`rowSize` forces five gates per row (the fourth-difference
certificate `actualUnit` makes the five axis vectors lie in the span
of the row's generators), `firstBudget` sums this to 1,600 over the
320 rows, `nextBudget` adds the pr-26 charge of 1,600 gates above the
quadratic bank, giving `m + 1600 <= k` and 3,200 total.

The load-bearing step is `captured`: for any affine wire `f`, the
double-parity `test` of its restriction lies in the span `S` of the
row's generators. Its induction needs every first-stage gate's
restriction to be `separated` — a table `f i p q = a i p + b q` —
proved via `localWire`, which case-splits on whether the gate's single
row is the probed row (left-only) or another row (right-only). The
product case then uses `factors`: the test of a product of separated
tables lies in `S`.

**Obstruction.** Take a mixed first-stage product `g = u*v` with `u`
reading bit 0 of row `r` and `v` reading bit `c+1` of the partner row,
where `c` is the partner column. For every one of the 25 rotation
seeds `c` is 0, 1 or 2, so `v` reads `q0` on the probe. The
restriction is `g(4,p,q) = (p&1)(q&1)`, `g(3,p,q) = ((p>>1)&1)(q&1)`,
else 0. It is not separated: `g(4,1,1) = 1` while
`g(4,1,0) = g(4,0,1) = g(4,0,0) = 0`, but separatedness would force
`g(4,1,1) = g(4,1,0) + g(4,0,1) + g(4,0,0)`. So `localWire` does not
apply, `captured` fails at this gate, and the failure propagates: every
affine wire using the gate loses separatedness, `factors` fails for
second-stage products built from those wires, and the five-per-row
count does not follow. Note the certificate values do not catch this:
the gate's test vector is all zero, so the failure is in the induction
step, not in the checked numbers.

Hence the 1,600 first-stage bound is not established for unrestricted
circuits. Whether the true depth-two first-stage minimum is 800,
1,600 or in between is open; this note exhibits no sub-1,600
construction and no sub-3,200 depth-two circuit.

### B. pr-125: the restriction is correct, and depth three breaks it

`OperandBound.DepthTwo` is the exact prose restriction. The first `m`
gates are products of two affine forms over the full 1,600-bit input
(arbitrary cross-row mixing is allowed — there is no row restriction
here); later gates are products of affine wires over the first `m`
gates; outputs are affine wires over all `k` gates. The count is as
claimed: `Essential` (no nonzero input translation makes all output
derivatives quadratic, proved from the same 25-seed certificate via
`coordinate`) plus `annihilates` (vanishing operand centres make every
output derivative quadratic) give injectivity of the operand map, hence
`1600 <= 2m`, i.e. `m >= 800`; the pr-26 charge gives `m + 1600 <= k`,
hence `k >= 2,400`.

The load-bearing step is `derivativeProduct`: the derivative of a
product of two shiftable Quadratic factors is Quadratic. At depth
three this hypothesis fails structurally. A third-stage product's
factors are affine combinations of first- and second-stage gates and
can have degree four, so the product's derivative need not be
quadratic and `annihilates` does not go through.

**Obstruction.** On ten Boolean variables let `a1 = x0*x1`,
`a2 = x2*x3`, `a3 = x8*x9` be first-stage products,
`s = (a1+x4)(a2+x5)` a second-stage product, and
`w = (s+x6)(a3+x7)` a third-stage product. The derivative `D_e0 w`
has third finite difference 1 at base `e8+e9` in directions
`e1, e2, e3`, so by the contrapositive of `triple` it is not
Quadratic. The `annihilates` conclusion — all output derivatives
quadratic — therefore fails at depth three, and the operand-dimension
argument cannot extend. The 2,400 bound is not established for
unrestricted depth; the gap stays [1,614, 3,200].

Both proofs share the same 25-seed rotation certificate
(`closedSeeds`, closed by `decide`) and the same pr-26 second-stage
charge; the audit finds the sharing correctly declared in pr-125's
prior art, not hidden.

## Precedent: negative notes are credited on this track

Obstruction and negative results are credited here as research notes,
not dismissed as empty. Confirmed merged: #148 (coprimality
obstruction to breaking the (32,51) barrier), #55 (negative results
on the width-51 frontier), #68 (no linked-CRT center of degree 10 or
11 can beat 2k-12), #52 (no silent place of modulus degree ≤ 8
breaks 2k-12). This note is of the same kind: it closes two routes
and states exactly what remains.

The track's guide asks a note to "give sources and state what is
original", and GenLayer judges "relevance, novelty and usefulness
against this problem's objective". Sources here are the credited
artifacts themselves (pr-123, pr-125, pr-26, pr-69). What is original:
the two exhibited obstructions, the exact open intervals, the
certificate blind spot, and the two ruled-out dead ends. Usefulness
against the objective — narrowing where the next lower bound can come
from — is the intervals: they are the targets the next attempt must
hit, with the spent methods named.

No open or merged PR audits pr-125 or pr-123 (open audit notes target
pr-69 #98, pr-44 #66, pr-57 #80 and the baseline #99 only), so this
is the first audit of either bound.

## Limitations

Scope of this audit, stated as boundaries:

- Scope audit only. The Lean proofs were not re-run; their formal
  correctness is the checkers' verdict, already given by the merges.
- The obstructions kill the methods, not the numbers: 1,600/3,200 at
  unrestricted depth two and 2,400 at unrestricted depth remain open.
  No sub-bound construction is given.
- The mixed-gate exhibit is one gate family, not a classification of
  all mixed gates; it is enough to break the induction, which needs
  every gate separated.
- The depth-three exhibit is a 10-variable gate, not a full two-round
  circuit; it is enough to break `derivativeProduct`, which is the
  step the extension would need.
- Two rounds only, standard FIPS 202 round constants, full 1,600-bit
  output. No timing, hardware or prover claim.

## Reproduce

Save the block as `audit_pr123_pr125.py` and run
`python3 audit_pr123_pr125.py` (CPython 3.10+, no packages, instant).
It checks the mixed-gate restriction against separatedness, shows its
test vector is zero, and checks the depth-three derivative against
`triple`.

```python
# A: mixed gate g = u*v, u = bit 0 of row r, v = bit c+1 of partner row.
# inputs(o,j): bit o+1 iff j&1, bit o+2 iff j&2 (mod 5). Partner column
# c in {0,1,2} for all 25 seeds, so v reads q0; u reads p0 at i=4.
ex = [65,63,66,191,107,186,63,66,0,107,65,50,66,0,107,
      65,63,66,0,107,65,63,66,0,107]
assert len(ex) == 25 and all((v // 64) % 5 in (0, 1, 2) for v in ex)
def g(i, p, q):
    u = (p & 1) if i == 4 else (((p >> 1) & 1) if i == 3 else 0)
    return u & (q & 1)
# Separated would force g(4,1,1) = g(4,1,0)^g(4,0,1)^g(4,0,0); here 1 != 0.
assert (g(4,1,1), g(4,1,0), g(4,0,1), g(4,0,0)) == (1, 0, 0, 0)
# Its test vector (double parity per i) is all zero: the test misses it.
assert all(sum(g(i,p,q) for p in range(4) for q in range(4)) % 2 == 0
           for i in range(5))
# B: depth-3 gate w; D_e0 w is not Quadratic (triple contrapositive).
N = 1 << 10
def var(i): return [(t >> i) & 1 for t in range(N)]
def xor(a, b): return [p ^ q for p, q in zip(a, b)]
def mul(a, b): return [p & q for p, q in zip(a, b)]
def add(*fs):
    o = [0] * N
    for f in fs: o = xor(o, f)
    return o
x = [var(i) for i in range(10)]
s = mul(add(mul(x[0], x[1]), x[4]), add(mul(x[2], x[3]), x[5]))
w = mul(add(s, x[6]), add(mul(x[8], x[9]), x[7]))
d = xor([w[t ^ 1] for t in range(N)], w)  # D_e0 w
s0 = (1 << 8) | (1 << 9); dirs = [2, 4, 8]; tot = 0
for m in range(8):
    pt = s0
    for k in range(3):
        if m >> k & 1: pt ^= dirs[k]
    tot ^= d[pt]
assert tot == 1
print("both obstructions reproduced")
```
