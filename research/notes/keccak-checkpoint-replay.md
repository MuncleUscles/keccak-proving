# Exact replay cost for checkpoint-limited Keccak-256 prefix tries

## Setting and result

This note counts the full Keccak-f[1600] instances needed to check a fixed batch of padded Keccak-256 messages when a verifier or trace generator evaluates whole child subtrees in order and has limited capacity to retain intermediate sponge states. The absorb step is the Ethereum Keccak-256 variant of the FIPS 202 sponge: rate 1088 bits, capacity 512 bits, suffix byte 0x01 for byte-aligned inputs, and pad10*1. Each edge absorbs one padded block into its parent's 1600-bit state, then applies all 24 rounds. A digest is the low 256 bits of the terminal state under the specification's byte encoding. The root state is zero and always available.

The bounded quantity is the number of materialized full permutations, including replay. The memory budget is one working state plus s additional live, full-state ancestor checkpoints. Immutable block labels, control metadata, the all-zero root, and emitted digests do not use these slots. The program may emit a digest at an internal terminal before processing descendants. Terminal flags therefore have no effect on the permutation count.

In this model a complete binary trie of depth four costs 64, 36, 32 and 30 permutations with zero, one, two and three checkpoint slots respectively. With the direct 24-round XOR/AND template this corresponds to 2,457,600, 1,382,400, 1,228,800 and 1,152,000 AND gates. One slot eliminates 28 of the 34 extra permutations above one per distinct nonempty prefix. This is an exact optimum within the ordered, nested replay model defined below.

## Model and recurrence

At node v, the full state is already in the working register. The nearest available strict ancestor is d edges away, and s checkpoint slots are currently free. Set d = 0 for the permanent root. Ancestor checkpoints held by callers remain live until the delegated subtree returns. At each child boundary the traversal can retain v for the next child detour, or it can release v and replay the path from the nearest live ancestor after the detour, if there is another child. Each child subtree is evaluated to completion before the next one starts; a checkpoint inside a completed subtree is not subsequently reused.

Let C(v,d,s) be the cost from this state, with zero cost at a leaf. In all cases, entering a child costs one permutation. The last child adds C(child,d+1,s), since there is no return to v. At a nonlast child, keeping v adds C(child,1,s-1) if there is a free slot and v is not the permanent root. Otherwise, or if it is cheaper, releasing v adds C(child,d+1,s)+d. At the root, releasing it adds no replay cost. Sum these per-child minima and the child-entry permutations.

The two detours exhaust the allowed choices at each nonlast-child boundary. When v remains live its state can be restored without a permutation. When it does not, the only available restart state on the root-to-v path is v's nearest live ancestor or a less recent one. Reaching v by replay from that nearest ancestor takes exactly d edge applications. The last child can inherit the slot because no continuation needs v. The state after any such replay equals the original prefix state by induction along the deterministic block transitions. The detour outcomes therefore have identical state and slot configuration before the next child. Induction on subtree height proves both a lower bound over these schedules and a matching schedule selected by the recurrence.

For a concrete family with the complete binary trie above, take all 16 messages formed by concatenating 136-byte blocks each filled with byte b1, b2 and b3, followed by one byte b4, for b1,...,b4 in {0,1}. Each padded message has four blocks. The fourth starts with b4, then 0x01, followed by zeros and the final 0x80 byte. It follows that there are two independent children at each level, 16 terminals and 30 nonempty prefixes.

## Evidence and comparison

[PR 31](https://github.com/MuncleUscles/keccak-proving/pull/31) establishes padded-stream conformance. [PR 163](https://github.com/MuncleUscles/keccak-proving/pull/163) obtains one permutation per distinct nonempty prefix by caching full states. The [merged PR 206 note at af6f7a90](https://github.com/MuncleUscles/keccak-proving/blob/af6f7a90e613b45ba33c77078279fcaca8505699/research/notes/keccak-prefix-trie-and-bounds.md) analyzes gate sharing across fixed children and final digest readout under unrestricted materialization. This contribution adds a free-slot parameter and exact recomputation costs for bounded nested traversal. For equal-length depth-four inputs the unlimited-checkpoint count reproduces the PR 163 baseline of 30.

The gate conversion uses one binary AND per chi output bit in each of 24 rounds. XOR, complement and bit permutation are free in that gate model. The reported gate totals count a literal full-round instance for each replay. They do not claim general multiplicative-complexity lower bounds, apply PR 206's fixed-block gate sharing, or count a terminal-only optimized readout. The model also excludes interleaved traversal, off-chip checkpoints, reusing proofs of earlier instances, streamed partial states, and additional proof-system costs. The same schedule verifies the same digests without a change in the sponge security assumptions. The savings apply where full-instance traces are actually constructed again on replay.

## Reproduction

Copy the following into a file and run it with Python 3. It compares the recurrence to the minimum over all legal schedule costs on 183 ordered binary/unary trie shapes of depth at most three, with four slot budgets. It then prints the exact depth-four counts above.

```python
"""Count permutations of an ordered prefix-trie traversal with checkpoint slots."""

from functools import cache
from itertools import product


@cache
def cost(children, depth, slots):
    # The node is already in the working register. The permanent root, or
    # nearest live checkpoint, is depth edges behind that register.
    if not children:
        return 0
    total = 1 + cost(children[-1], depth + 1, slots)
    for child in children[:-1]:
        replay = depth + cost(child, depth + 1, slots)
        if slots and depth:
            replay = min(replay, cost(child, 1, slots - 1))
        total += 1 + replay
    return total


def enumerate_schedules(children, depth, slots):
    if not children:
        return {0}
    choices = []
    for index, child in enumerate(children):
        work = enumerate_schedules(child, depth + 1, slots)
        if index == len(children) - 1:
            choices.append({1 + steps for steps in work})
            continue
        work = {1 + depth + steps for steps in work}
        if slots and depth:
            work.update(1 + steps for steps in enumerate_schedules(child, 1, slots - 1))
        choices.append(work)
    return {sum(schedule) for schedule in product(*choices)}


def tries(max_depth):
    if max_depth == 0:
        return [()]
    subtrees = tries(max_depth - 1)
    return [()] + list(product(subtrees, repeat=1)) + list(product(subtrees, repeat=2))


if __name__ == "__main__":
    models = tries(3)
    for model in models:
        for slots in range(4):
            assert cost(model, 0, slots) == min(enumerate_schedules(model, 0, slots))

    full = ()
    for _ in range(4):
        full = (full, full)
    print(f"Checked {len(models) * 4} trie/slot pairs against schedule enumeration")
    for slots in range(4):
        permutations = cost(full, 0, slots)
        print(slots, permutations, permutations * 38_400)
```
