# Exact duplex cost of the pinned leanVM Keccak GKR transcript

For a successful call to `verify_keccak` at leanVM revision
[`d3228718`](https://github.com/leanEthereum/leanVM/tree/d3228718029c792de015f75f469624ba2ac8f080),
let `n = log_steps >= 4`, `D | 24` be positive, `S = 24 / D`,
`s = ceil(log2(S))`, `L = ceil(log2(25*S))`, `q = n - 4 + s`,
and `m = [S > 1]`. Let `r` be the entry occupancy of the transcript's
four-scalar buffer, from 0 through 4, with no saved grind challenge.
Write `g = [s + 5 > 8]`. The exact number of calls to Keccak-f[1600]
inside this verifier call is

    (s + 5) + g*[r = 4] + D*(24 + q) + m + 4 + (1 + m)*L + 15.

The exact number of proof field elements consumed is

    g + D*(84 + 2*q) + 72 + 2*(1 + m)*L + 2*m.

The returned transcript has four buffered elements and no saved challenge.
The formula is for checking the Keccak argument for all 24 rounds, split
into the pinned number of segments. It charges the verifier's transcript
permutations separately from the 24-round computation being proved.

## Derivation

In [transcript.rs](https://github.com/leanEthereum/leanVM/blob/d3228718029c792de015f75f469624ba2ac8f080/crates/verifier/src/transcript.rs),
each append to a full buffer first flushes it. Appending a grind nonce
then flushes once more and saves the challenge. Sampling consumes that
saved value or flushes once, even if there are no observations waiting.
Thus an ordinary sample after `k` appends costs one explicit flush plus
the number of overflows, and a grind/sample pair charges the nonce as an
append but makes only one explicit flush. The round messages with 2 or 3
transmitted coefficients fit in the buffer and have zero grinding bits.

In [keccak.rs](https://github.com/leanEthereum/leanVM/blob/d3228718029c792de015f75f469624ba2ac8f080/crates/verifier/src/keccak.rs),
the initial `s+5` challenges cost that many calls, plus one overflow
exactly when there is a grind and the buffer starts full. The initial
committed output value is read only when `m=1`. It makes the first
product message one element longer from the buffer's perspective:
47 scalars plus one grind nonce take 12 flushes when empty and 13
when that value is already buffered. Later layers start empty.
There are then `q` weighted sumcheck rounds transmitting two coefficients
each, 11 local rounds transmitting three each, and three openings
followed by the beta sample. These cost `q+11+1` additional permutations.
One layer consumes `47+1+2*q+33+3 = 84+2*q` proof elements.

After the layers, the optional output opening and the mandatory input
opening each take `L` rounds, with two observations before each sample.
The optional output word fits with the first two coefficients of the
four-round input-pack sumcheck. The input opening ends with a sample
and hence an empty buffer. Reading 64 final slices forces 15 overflows,
and leaves the last four slices buffered. No flush of those four occurs
inside this call. This boundary matters when adding the cost of the
remaining verifier.

For example, at `n=16,r=0`, one 24-round segment uses 893 permutations
and 2,674 proof elements. Two 12-round segments use 482 permutations and
1,418 proof elements. This comparison counts the GKR transcript only.
It excludes the distinct commitment and opening costs outside the call
and does not imply that changing segment depth improves total prover time.

## Reproduction

The following independent straight-line trace counts buffer state changes.
Check all divisors of 24, every entry occupancy, and representative batch
sizes using Python 3. The algebra above covers all supported batch widths.

```python
def trace(n, depth, pending):
    calls = reads = 0

    def append(count):
        nonlocal calls, reads, pending
        for _ in range(count):
            if pending == 4:
                calls += 1
                pending = 0
            pending += 1
            reads += 1

    def challenge(coefficients=0, grind=False):
        nonlocal calls, pending
        append(coefficients)
        if grind:
            append(1)
        calls += 1
        pending = 0

    segments = 24 // depth
    s = (segments - 1).bit_length()
    slots = (25 * segments - 1).bit_length()
    challenge(grind=s + 5 > 8)
    for _ in range(s + 4):
        challenge()
    if segments > 1:
        append(1)
    for _ in range(depth):
        challenge(47, True)
        for _ in range(n - 4 + s):
            challenge(2)
        for _ in range(11):
            challenge(3)
        challenge(3)
    if segments > 1:
        for _ in range(slots):
            challenge(2)
        append(1)
    for _ in range(4 + slots):
        challenge(2)
    append(64)
    return calls, reads, pending

for depth in (1, 2, 3, 4, 6, 8, 12, 24):
    segments = 24 // depth
    s = (segments - 1).bit_length()
    slots = (25 * segments - 1).bit_length()
    m = int(segments > 1)
    g = int(s + 5 > 8)
    for n in range(4, 33):
        q = n - 4 + s
        for r in range(5):
            expected = (
                s + 5 + g * (r == 4) + depth * (24 + q)
                + m + 4 + (1 + m) * slots + 15,
                g + depth * (84 + 2 * q) + 72 + 2 * (1 + m) * slots + 2 * m,
                4,
            )
            assert trace(n, depth, r) == expected
assert trace(16, 24, 0) == (893, 2674, 4)
assert trace(16, 12, 0) == (482, 1418, 4)
```

The count is an integration result. [PR #138](https://github.com/MuncleUscles/keccak-proving/pull/138)
formalizes completeness of a layer, [PR #142](https://github.com/MuncleUscles/keccak-proving/pull/142)
bounds errors at tau and beta, and [PR #96](https://github.com/MuncleUscles/keccak-proving/pull/96)
counts normalized cofactor errors. The present cost calculation uses the
same pinned verifier and leaves the transcript, degree bounds, grinding,
and randomness schedule intact. It does not prove a Fiat–Shamir security
theorem, cover prover nonce-search costs, or change the AND count of the
underlying Keccak permutation.
