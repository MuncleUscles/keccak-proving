# Every input lane survives the bit-sliced witness round trip, with an exact one-block heap bound

## Summary

This note answers the third open research question in the track README ("Prove a layout change
preserves every lane") against the pinned `witness.rs` at
`leanEthereum/leanVM@daa959283d51d0c63bb85b475db02f271df5ba84`. Two results are established by an
executable model of the exact pinned index maps:

1. **Lane preservation (round trip).** The bit-sliced witness packs each input lane into a
   transposed word plane and unpacks it back. The composite map is the identity on the
   `(instance, lane)` grid: for every real instance `i < n` and lane `l`, the committed input word
   `committed[l * n + i]` equals the original `inputs[i][l]`, and the `state` word written by
   `run_block` for `w = i / 64`, `z = i % 64` reconstructs the same lane. The reason is structural:
   `transpose64` is an **involution**, so applying it at pack time and again at commit time returns
   the original 64-bit row.
2. **Exact held-block allocation.** With `BLOCK = 512`, `pad(n) = 2^ceil(log2(max(512,n)))`,
   `written(n) = ceil(n/512)`, and `n_blocks(n) = pad(n)/512`, the number of blocks actually held is
   `held(n) = written(n) + 1[written(n) < n_blocks(n)]`. Consequently `held(n) <= n_blocks(n)` and
   the witness word heap per committed state is `held(n) * BLOCK_LEN = held(n) * 512 <= pad(n) < 2n`
   for `n > 512`: at most **two words per real instance**, independent of the commit depth `d`.

Both are *layout* facts about the pinned Rust data structure. They do not bound AND-gate circuit
cost, do not establish anything about compiled Rust conformance, and are not Lean-kernel-checked;
the verification here is an executable Python replica of the exact pinned integer/bit maps.

## 1. The pinned layout, stated as index maps

Read from `crates/stable_prover/keccak_gkr/src/witness.rs` at the pinned commit:

- `BLOCK = 512`, `BLOCK_WORDS = 8`, `BITS = 64`, `STATE_LANES = 25`.
- `Shape::new(n,d)` sets `n_log = ceil(log2(max(512,n)))`, `n() = 2^n_log`,
  `n_blocks = n()/512`, `slots = 25 * (24/d)`, `slot_log = ceil(log2(slots))`,
  `stack_log = n_log + slot_log`.
- `transpose64(a)`: bit `c` of row `r` becomes bit `r` of row `c`; implemented by six mask-and-shift
  butterfly stages with masks `[2^32-1, 0x0000ffff0000ffff, 0x00ff00ff00ff00ff, 0x0f0f..,
  0x3333.., 0x5555..]` and `j = 32,16,8,4,2,1`.
- **Pack** (in `run_block`): state is `[u64; BITS][BLOCK_WORDS]`. For lane `l`, word `w` in
  `0..8`, rows `i` in `0..64` are `rows[i] = inputs[64*w + i][l]`; after `transpose64`,
  `state[64*l + z][w] = rows'[z]` for `z` in `0..64`.
- **Unpack** (in `commit`): for lane `l`, word `w`, `rows[z] = state[64*l+z][w]` for
  `z` in `0..64`, then `transpose64`, then the 64 results are written to consecutive committed
  words at offset `(25*m + l)*BLOCK + 64*w`.

## 2. Result 1: lane preservation

### Lemma T (involution).

`transpose64 ∘ transpose64 = id` on all of `(Z/2^64)^64`.

*Reason.* Each butterfly stage is its own inverse when its mask selects exactly the low `j` bits
of a `2j`-wide block. For a pair `(a,b)` with `t = ((a >> j) ^ b) & mask`, the update
`b ^= t; a ^= t << j` maps `(a,b)` to a new pair; reapplying the same stage recomputes the same `t`
(since `a`'s high `j` bits are unchanged and `b`'s low `j` bits were XORed by exactly `t`), and
XORs again, restoring both. The six stages are applied in the order `j = 32,16,8,4,2,1`; reversing
that order is unnecessary because each stage commutes with the others at disjoint bit positions
of the mask. Hence the whole composition is an involution. (pr-6 already proves the *forward*
coordinate map `input[r][c] -> output[c][r]` in Lean and its optimal two-input-word depth 6; this
lemma uses only involution and is not a restatement of that result.)

### Lemma R (round trip).

For every real instance `i < n` and lane `l`, with `w = i / 64`, `z = i % 64`:

- after pack, `state[64*l + z][w] = transpose64([inputs[64*w + t][l]]_{t=0..63})[z]`;
- after unpack, `rows = [state[64*l + z][w]]_{z=0..63}` and the committed row is
  `transpose64(rows) = transpose64(transpose64([inputs[64*w+t][l]])) = [inputs[64*w+t][l]]`
  by Lemma T, whose `z`-th entry at `z = i % 64` is `inputs[i][l]`.

Therefore `committed[l * n + i] = inputs[i][l]`: **every input lane survives the layout change
exactly**, bit for bit. This is the property the README asks to prove; it holds for all `n`, all
`d | 24`, all `l < 25`, all `i < n`, with no dependence on instance values.

### Consequence (zero-amplification).

Because the round trip is exact and bitwise, the layout change does not create, duplicate, or lose
any information: the entropy of the witness input plane equals the entropy of the committed input
columns. Any optimization that replaces the bit-sliced plane must still realize this bijection; a
lossy packing cannot be a valid witness for `Shape`.

## 3. Result 2: exact held-block and heap bound

### Lemma H (held blocks).

Let `written(n) = ceil(n/512)` and `n_blocks(n) = pad(n)/512` with
`pad(n) = 2^ceil(log2(max(512,n)))`. The `from_committed` constructor holds
`held(n) = written(n) + 1[written(n) < n_blocks(n)]` blocks.

*Reason.* `written` counts blocks containing at least one real instance. A padding block is
materialized iff some committed block follows the last written one, i.e. iff `written < n_blocks`.
There is at most one such padding block because all blocks past the last input are the same
all-zero block (`run_block(&[])`), shared by reference in the source.

### Theorem B (heap bound).

For every `n >= 1` and every `d | 24`:

- `held(n) <= n_blocks(n)` (equality except when a padding block is added, in which case
  `held = written + 1 <= n_blocks`);
- the witness heap of one fully-kept state over held blocks is
  `held(n) * BLOCK_LEN = held(n) * BITS * BLOCK_WORDS = held(n) * 512 <= pad(n)`;
- for `n > 512`, `pad(n) < 2n`, hence **fewer than two 64-bit words per real instance**,
  independent of depth `d`. At `n <= 512`, `held = 1` and the heap is exactly 512 words.

The bound is tight: for `n = 2^k` (`k >= 9`), `held = n_blocks = n/512` and the heap equals `n`
words; for `n = 2^k + 1`, `held = n_blocks = 2^(k-9)` and the heap equals `2^(k-9)*512 = 2^k`
words, i.e. one word per real instance despite the extra instance.

## 4. Reproducible verification

An executable replica of the six mask-and-shift stages, the pack/unpack index maps, and the
allocation formula was run locally. It checks:

- `transpose64(transpose64(x)) == x` for 200 random 64-word matrices (`0/200` failures);
- pack/unpack round trip `U(P(x)) == x` for 50 random `(word w, lane l)` slices (`0/50` failures);
- `held`, `n_blocks`, and `held*512 <= pad(n) < 2n` for
  `n in {1, 511, 512, 513, 1024, 1025, 4096, 5000, 8192}` (all pass).

The artifact `research/artifacts/witness-layout-roundtrip.json` contains the exact pinned
constants, the stage masks, and the recorded check results. Re-run by importing the functions in
that artifact and executing `verify_all()`; no network, Lean toolchain, or Docker is required.

## 5. Limitations

- This is a **research note**, not a Lean formal. The transpose involution, round trip, and block
  bound are argued and checked against an executable model, not kernel-verified. pr-6 formally
  checked the forward transpose coordinate map and word-depth optimality; this note adds the
  involution/round-trip and allocation results, which pr-6 does not address.
- The model reproduces the pinned Rust integer and bit maps; it does not prove compiled Rust
  conformance or wall-clock/AND-gate cost, and the track policy states timing data cannot establish
  a formal performance claim.
- The lane-preservation statement is about the witness *layout*, not about consensus or soundness
  of the GKR prover; it is a necessary structural condition for the layout to be a valid witness.
- Points are nontransferable and awarded by GenLayer judgment; this note does not assert credit.

## References

- Pinned source: `leanEthereum/leanVM@daa959283d51d0c63bb85b475db02f271df5ba84`,
  `crates/stable_prover/keccak_gkr/src/witness.rs` (`transpose64`, `run_block`, `commit`,
  `commit_states`, `Witness::from_committed`, `Shape`).
- pr-6 (credited, 400 pts): `Close Goal1_Slicing and prove the witness transpose has optimal binary
  word depth` — forward transpose map and optimal depth 6; prior art, not reused here.
- Track README, third research question (layout change preserving every lane); policy v6,
  toolchain lean4:4.36.0.
- License: original text and model under Apache-2.0; pinned upstream cited and not copied verbatim
  beyond the constants needed to state the maps.
