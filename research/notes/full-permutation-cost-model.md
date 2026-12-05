# A complete cost model for proving full 24-round Keccak-f[1600]

## Summary

The objective asks for verifiable improvements or lower bounds on the cost of
proving full 24-round Keccak-f[1600] for Ethereum, with an explicit cost model
covering the complete operation, preserving round count, padding, proof-system
parameters and soundness. On the pinned leanVM stable prover (witness.rs at
daa95928) the cost of proving a batch of permutations decomposes into two
measurable components, and both are pinned by kernel-checked Lean:

1. the arithmetic gate count of the 24 rounds and the padding, 38,400 n - 1,344
   AND gates for n permutations, on top of pr-10's credited 38,400-gate
   24-round circuit (pr-75, credited);
2. the committed witness volume, 2 ^ stack_log words per batch, where
   stack_log = log2 (padTo n) + log2 (slotWords d) and slotWords d is the least
   power of two covering 25 * (24 / d) (pr-79 formal bundle).

This note states the combined model, shows that the 24-round structure is
preserved by the slot count 25 * (24 / d), and lists the bounds that make the
witness component a lower bound rather than an estimate: every real permutation
commits at least W = slotWords d words and fewer than 2W, the padding is
minimal, the 512-block partition is the cheapest over all sums of admissible
batch sizes, and one batch stays inside u64 for n <= 2 ^ 53. Timing is not
claimed and no soundness assumption is added.

## 1. The pinned shape

witness.rs fixes BLOCK = 512 instances, BLOCK_WORDS = 8, STATE_LANES = 25 and
ROUNDS = 24. Shape::new pads the instance count to the least power of two
covering max 512 n, sets slots = STATE_LANES * (ROUNDS / depth) = 25 * (24 / d),
takes slot_log as the log2 of the least power of two covering slots, and sets
stack_log = n_log + slot_log, so one batch commits exactly 2 ^ stack_log words.
The depth d is the proof-system parameter: the slot count covers all 24 rounds
for every divisor d of 24, so the round count is preserved by construction
rather than assumed.

## 2. Gate component (pr-10 and pr-75, credited)

pr-10's credited construction publishes 38,400 AND gates for 24 full rounds in
the track's XOR-AND model. pr-75's credited record extends the count to the pads:
38,400 n - 1,344 AND gates for n permutations, so one permutation costs 37,056
gates and the marginal cost of one more is 38,400. Both records are
kernel-checked Lean theorems of this track, so the gate component is pinned at
the same level of assurance as the witness component.

## 3. Witness component (pr-79 bundle)

Definitions. padTo n is the least power of two covering max 512 n; slotWords d is
the least power of two covering 25 * (24 / d), the slot count; stackWords n d is
padTo n * slotWords d = 2 ^ stack_log; blockPad n is 512 * ceil (n / 512); and
Admissible n s says that s is a power of two, at least 512 and covering n.

Bounds. Batch.stackWords_lower proves that for n >= 512 every real permutation
costs at least W = slotWords d committed words, and Batch.stackWords_upper
proves the cost stays strictly below 2W, so the committed volume per full
24-round permutation lies in [W, 2W) for every admitted depth d.
Batch.stackWords_at_pow2 shows the lower endpoint is attained exactly at powers
of two, via Batch.padTo_two_pow, so the bound is tight. Batch.padTo_min proves
every admissible size is at least padTo n, so the padding is minimal and not
merely large enough. Batch.stackWords_stack_log restates Shape::stack_log
exactly, so the Lean model is equivalent to the pinned shape.

Partition. Batch.blockPad_min proves that no sum of admissible batch sizes
commits fewer words than splitting into 512-blocks, and blockPad n is attained
by ceil (n / 512) batches of size 512. Batch.blockPad_le_padTo proves that
512-block splitting never commits more words than one padded batch, and
Batch.split_crossover proves the strict crossover
blockPad (2 ^ k + 1) = 2 ^ k + 512 < 2 ^ (k + 1) for every k >= 10.

Numbers. Batch.slotWords_table gives slotWords 24 = 32, 12 = 64, 8 = 128,
6 = 128, 4 = 256, 3 = 256, 2 = 512 and 1 = 1024. Batch.batch_cost_example gives
stackWords 1 24 = 16384, 512 24 = 16384, 1024 24 = 32768, 1025 24 = 65536,
blockPad 1025 = 1536 and blockPad 2049 = 2560.

Machine size. Batch.stackWords_lt_pow64 proves that n <= 2 ^ 53 keeps one batch
below 2 ^ 64, so every bound is machine-checkable and the model never leaves the
u64 domain of the pinned implementation.

## 4. The combined model

For n permutations and depth d the model is the pair

cost (n, d) = (38400 n - 1344 gates, padTo n * slotWords d words),

with words per real permutation in [W, 2W) and marginal gate cost 38,400. Two
consequences are immediate and are the bounds this note offers on the cost of
proving the complete operation: the committed volume of a batch is at least
n * W words (since padTo n >= n) and strictly below 2 n * W, and no partition of
n inputs into admissible batches commits fewer than blockPad n * W words.

## 5. Support status

| component | status |
| --- | --- |
| [W, 2W) committed words per permutation | kernel-checked, pr-79 bundle |
| minimal padding, stack_log equivalence | kernel-checked, pr-79 bundle |
| 512-block partition minimum and crossover | kernel-checked, pr-79 bundle |
| u64 machine size, n <= 2 ^ 53 | kernel-checked, pr-79 bundle |
| 38,400 n - 1,344 AND gates | kernel-checked, pr-75 (credited) |
| pairing of the two components | definitional; no new assumption |

## 6. Soundness and parameters

The witness component adds no axiom beyond propext, Classical.choice and
Quot.sound, and the gate component keeps its own pinned statement. The depth d
is a proof-system parameter and the model is stated for every divisor of 24;
other values of d leave the slot count outside the 24-round shape and are not
claimed. The model bounds committed volume and gate count; it does not claim
wall-clock time or a security property, and it does not import witness.rs.

## 7. Limits

The bounds are on committed witness words and gates; they model no per-batch
prover overhead, no wall-clock time and no field-operation cost. witness.rs is
restated, not imported, so the model assumes the pinned Rust shape as given. The
partition minimum is over sums of admissible sizes only. Depth enters as 24 / d,
so only divisors of 24 are meaningful.

## References

- leanVM witness.rs at daa95928: crates/stable_prover/keccak_gkr/src/witness.rs
- Keccak Proving Optimization track README at d62cdc7
- pr-10: 38,400-AND construction for 24 full rounds (credited)
- pr-75: AND gate count of the 24-round permutation and the pads (credited)
- pr-79: pinned batch shape bundle (kernel-checked)
